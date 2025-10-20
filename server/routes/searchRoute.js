require('dotenv').config(); // load .env locally
const express = require('express');
const fs = require('fs');
const path = require('path');
const { parseProducts } = require('../utils/parser');
const cache = require('../utils/cache');

const router = express.Router();

// ensure logs dir exists
const LOG_DIR = path.join(process.cwd(), 'logs');
if (!fs.existsSync(LOG_DIR)) {
  try { fs.mkdirSync(LOG_DIR, { recursive: true }); } catch (e) { /* ignore */ }
}

async function sleep(ms) { return new Promise(r => setTimeout(r, ms)); }

// helper: ensure fetch is available (Node 18+ has global fetch)
async function getFetch() {
  if (typeof fetch !== 'undefined') return fetch;
  // dynamic import for environments where node-fetch is still required
  try {
    const m = await import('node-fetch');
    return m.default || m;
  } catch (e) {
    throw new Error('fetch is not available and node-fetch dynamic import failed');
  }
}

function looksLikeCaptcha(html) {
  if (!html) return true;
  const s = html.slice(0, 5000).toLowerCase();
  return s.includes('captcha') || s.includes('recaptcha') || s.includes('are you a human') || s.includes('please verify') || s.includes('are you human');
}

router.get('/', async (req, res) => {
  try {
    const SCRAPINGBEE_KEY = process.env.SCRAPINGBEE_KEY;
    console.log('DEBUG: SCRAPINGBEE_KEY in route =', SCRAPINGBEE_KEY ? 'SET' : 'NOT SET');
    if (!SCRAPINGBEE_KEY) {
      console.warn('⚠️ SCRAPINGBEE_KEY not set; /search will fail until env is configured.');
      return res.status(500).json({ error: 'server_misconfigured', message: 'SCRAPINGBEE_KEY is not set on the server.' });
    }

    const q = (req.query.q || '').trim();
    const num = Math.max(1, Math.min(50, parseInt(req.query.num || '10', 10)));
    if (!q) return res.status(400).json({ error: 'Missing query parameter q' });

    const cacheKey = `search:${q.toLowerCase()}:${num}`;
    const cached = cache.get(cacheKey);
    if (cached) return res.json({ source: 'cache', query: q, count: cached.length, items: cached });

    const targetUrl = `https://www.walmart.com/search?q=${encodeURIComponent(q)}`;

    // Default params - stealth_proxy true (works best for Walmart per your tests)
    const beeParamsBase = {
      api_key: SCRAPINGBEE_KEY,
      url: targetUrl,
      stealth_proxy: 'true',
      block_resources: 'false',
      // premium_proxy: 'true', // uncomment if you have premium credits and want the premium proxy
      // js_scenario: JSON.stringify({ wait_for: '[data-item-id]' }),
    };

    const beeParams = new URLSearchParams(beeParamsBase);
    const beeUrl = `https://app.scrapingbee.com/api/v1/?${beeParams.toString()}`;

    // helpful headers (makes the request look more browser-like)
    const headers = {
      'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36',
      'Accept-Language': 'en-US,en;q=0.9',
      'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    };

    const fetchFn = await getFetch();

    // simple retry/backoff
    let attempt = 0, maxAttempts = 3, resp, bodyText;
    while (attempt < maxAttempts) {
      attempt++;
      try {
        resp = await fetchFn(beeUrl, { headers, timeout: 20000 });
      } catch (fetchErr) {
        console.error(`Fetch attempt ${attempt} failed:`, fetchErr?.message || fetchErr);
        if (attempt < maxAttempts) await sleep(500 * attempt);
        else throw fetchErr;
      }

      if (!resp) continue;

      bodyText = await resp.text();

      // Quick detect of CAPTCHA or error in returned HTML
      const lower = (bodyText || '').toLowerCase();
      if (!resp.ok || looksLikeCaptcha(bodyText) || resp.status >= 400) {
        console.warn(`ScrapingBee responded (status=${resp.status}) on attempt ${attempt}.`);
        console.log('=== partial response body snippet ===');
        console.log((bodyText || '').slice(0, 2000)); // log first 2k chars for diagnosis

        // Save debug HTML for offline inspection
        try {
          const fname = path.join(LOG_DIR, `scrapingbee-debug-${Date.now()}-a${attempt}.html`);
          fs.writeFileSync(fname, bodyText || '');
          console.log('Saved debugging HTML ->', fname);
        } catch (e) {
          console.warn('Failed to write debug HTML:', e?.message || e);
        }

        // if it's a server error or captcha, retry (unless last attempt)
        if (attempt < maxAttempts) {
          await sleep(1000 * attempt); // exponential-ish backoff
          continue;
        } else {
          // Last attempt failed — return body to caller for diagnosis
          return res.status(502).json({
            error: 'scrapingbee_error',
            status: resp.status,
            bodySnippet: (bodyText || '').slice(0, 5000),
            help: 'ScrapingBee returned error or CAPTCHA. Consider premium_proxy or a Playwright fallback.'
          });
        }
      }

      // success — resp.ok and body probably valid
      break;
    }

    // parse products from the HTML we received
    let items;
    try {
      items = parseProducts(bodyText, num);
    } catch (parseErr) {
      console.error('parseProducts failed:', parseErr);
      // save the HTML so you can debug parsing
      try {
        const fname = path.join(LOG_DIR, `scrapingbee-parse-failure-${Date.now()}.html`);
        fs.writeFileSync(fname, bodyText || '');
        console.log('Saved HTML for parse failure ->', fname);
      } catch (e) { /* ignore */ }

      return res.status(500).json({ error: 'parse_error', message: String(parseErr) });
    }

    cache.set(cacheKey, items);

    return res.json({ source: 'scrapingbee', query: q, count: items.length, items });

  } catch (err) {
    console.error('Search route error:', err);
    return res.status(500).json({ error: 'internal_error', message: String(err) });
  }
});

module.exports = router;
