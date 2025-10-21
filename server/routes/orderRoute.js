const express = require('express');
const fetch = require('node-fetch'); // or global fetch if available
const router = express.Router();

/**
 * POST /order
 * body: { ingredients: ["turmeric powder", "milk", ...], perIngredient: 3 }
 * returns: { results: [{ ingredient, suggestions: [{title, price, image, productUrl, store}] }] }
 */
router.post('/', async (req, res) => {
  try {
    const ingredients = Array.isArray(req.body.ingredients) ? req.body.ingredients : [];
    const perIngredient = Math.max(1, Math.min(10, parseInt(req.body.perIngredient || 3)));

    if (!ingredients.length) {
      return res.status(400).json({ error: 'Missing ingredients array' });
    }

    // Call your local /search endpoint for each ingredient (you can replace baseURL if needed)
    const baseSearchUrl = process.env.SEARCH_BASE_URL || 'http://localhost:3000/search';

    // Do them in parallel but limit concurrency to avoid rate limits (simple concurrency control)
    const concurrency = 4;
    const results = [];
    const queue = [...ingredients];

    async function doSearch(ingredient) {
      const url = `${baseSearchUrl}?q=${encodeURIComponent(ingredient)}&num=${perIngredient}`;
      const resp = await fetch(url, { method: 'GET' });
      const data = await resp.json();

      // Normalise items to expected shape
      const suggestions = (data.items || []).slice(0, perIngredient).map(it => ({
        title: it.title || it.name || null,
        price: it.price || it.offer_price || null,
        image: it.image || it.thumbnail || null,
        productUrl: it.link || it.productUrl || it.url || null,
        store: data.source || it.source || 'retailer'
      }));

      return { ingredient, suggestions };
    }

    // worker loop
    const workers = Array.from({ length: Math.min(concurrency, queue.length) }).map(async () => {
      const out = [];
      while (queue.length) {
        const ingredient = queue.shift();
        try {
          const r = await doSearch(ingredient);
          out.push(r);
        } catch (err) {
          out.push({ ingredient, error: err.message || 'search_failed', suggestions: [] });
        }
      }
      return out;
    });

    const workerResults = await Promise.all(workers);
    workerResults.forEach(w => results.push(...w));

    res.json({ results });
  } catch (err) {
    console.error('order route error', err);
    res.status(500).json({ error: 'internal_server_error' });
  }
});

module.exports = router;
