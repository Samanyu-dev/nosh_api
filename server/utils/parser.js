function normalizeProduct(obj) {
  return {
    id: obj.id || obj.itemId || obj.sku || obj.link || '',
    title: obj.title || obj.name || '',
    thumbnail: obj.thumbnail || obj.image || '',
    price: obj.price || '',
    url: obj.url || '',
    availability: obj.availability || '',
    raw: obj,
  };
}
// IF YOU DONT UNDERSTAND TEXT ME :)
function extractJsonLd(html) {
  const results = [];
  const regex = /<script[^>]*type=["']application\/ld\+json["'][^>]*>([\s\S]*?)<\/script>/gi;
  let match;
  while ((match = regex.exec(html))) {
    try {
      const parsed = JSON.parse(match[1]);
      if (Array.isArray(parsed)) {
        parsed.forEach((obj) => {
          if (obj['@type'] && obj['@type'].toLowerCase().includes('product')) {
            results.push(obj);
          }
        });
      } else if (parsed['@type'] && parsed['@type'].toLowerCase().includes('product')) {
        results.push(parsed);
      }
    } catch {}
  }
  return results;
}

function fallbackRegex(html, limit = 10) {
  const items = [];
  const regex = /data-item-id=["']?([\w-:]+)["']?[\s\S]{0,400}?href=["']([^"']+)["'][\s\S]{0,500}?"product-title"[^>]*>([\s\S]{0,200}?)<\/a>/gi;
  let m;
  while (items.length < limit && (m = regex.exec(html))) {
    const id = m[1];
    const href = m[2].startsWith('http') ? m[2] : `https://www.walmart.com${m[2]}`;
    const title = m[3].replace(/<[^>]+>/g, '').trim();
    const snippet = html.slice(Math.max(0, m.index - 400), m.index + 400);
    const imgMatch = snippet.match(/https?:\/\/[^"'\s>]+(?:jpg|jpeg|png|webp)/i);
    const img = imgMatch ? imgMatch[0] : '';
    items.push(normalizeProduct({ id, title, url: href, thumbnail: img }));
  }
  return items;
}

function parseProducts(html, limit = 10) {
  const jsonLd = extractJsonLd(html);
  if (jsonLd.length > 0) {
    return jsonLd.slice(0, limit).map((j) => {
      const offer = j.offers || {};
      return normalizeProduct({
        id: j.sku || j.mpn || j.url || '',
        title: j.name || '',
        thumbnail: Array.isArray(j.image) ? j.image[0] : j.image || '',
        price: offer.price || '',
        url: j.url || '',
        availability: offer.availability || '',
      });
    });
  }
  return fallbackRegex(html, limit);
}

module.exports = { parseProducts };
