// scrapingbee-test.js
require('dotenv').config();
const fs = require('fs');
const path = require('path');

const KEY = process.env.SCRAPINGBEE_KEY;
if (!KEY) {
  console.error('SCRAPINGBEE_KEY not set in .env');
  process.exit(1);
}

const combos = [
  { stealth_proxy: 'true', block_resources: 'false' },
  { stealth_proxy: 'false', block_resources: 'true' },
  { stealth_proxy: 'true', block_resources: 'true' },
  { stealth_proxy: 'false', block_resources: 'false' },
  // uncomment premium_proxy if you have credits:
  // { premium_proxy: 'true', stealth_proxy: 'true', block_resources: 'false' },
];

const targetUrl = 'https://www.walmart.com/search?q=' + encodeURIComponent('turmeric powder');

async function run() {
  for (let i = 0; i < combos.length; i++) {
    const params = new URLSearchParams({
      api_key: KEY,
      url: targetUrl,
      ...combos[i]
    });

    const url = `https://app.scrapingbee.com/api/v1/?${params.toString()}`;
    console.log('Trying:', combos[i]);
    try {
      const res = await fetch(url, {
        headers: {
          'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Safari/537.36',
          'Accept-Language': 'en-US,en;q=0.9'
        },
        timeout: 20000
      });
      const text = await res.text();
      const fname = path.join(__dirname, `scrapingbee-response-${i}.html`);
      fs.writeFileSync(fname, text);
      console.log(`Saved response ${i} (status=${res.status}) -> ${fname}`);
      // quick detect
      const l = text.slice(0,2000).toLowerCase();
      if (l.includes('captcha') || l.includes('are you human') || l.includes('recaptcha')) {
        console.warn('Likely CAPTCHA detected in response', fname);
      }
    } catch (e) {
      console.error('Fetch error for combo', combos[i], e.message);
    }
  }
}
run();
