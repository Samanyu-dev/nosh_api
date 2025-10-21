// server/utils/parser.js
const cheerio = require("cheerio");

/**
 * Normalize a raw product object into a consistent structure
 */
function normalizeProduct(obj) {
  let url = obj.url || obj.link || "";
  let id = obj.id || obj.itemId || obj.sku || "";

  // 🧠 Clean Walmart redirect URLs like:
  // https://www.walmart.com/sp/track?...&rd=https%3A%2F%2Fwww.walmart.com%2Fip%2F...
  if (url.includes("/sp/track") && url.includes("rd=")) {
    const rdMatch = url.match(/rd=([^&]+)/);
    if (rdMatch && rdMatch[1]) {
      try {
        const decoded = decodeURIComponent(rdMatch[1]);
        if (decoded.startsWith("https://www.walmart.com")) {
          url = decoded;
        }
      } catch {}
    }
  }

  // Extract Walmart item ID from clean URLs like /ip/<title>/<ID>
  const idMatch = url.match(/\/ip\/[^/]+\/(\d+)/);
  if (idMatch) id = idMatch[1];

  return {
    id,
    title: obj.title || obj.name || "",
    thumbnail: obj.thumbnail || obj.image || "",
    price: obj.price || "",
    url,
    availability: obj.availability || "",
    raw: obj,
  };
}

/**
 * Extract Product JSON-LD data
 */
function extractJsonLd(html) {
  const results = [];
  const regex =
    /<script[^>]*type=["']application\/ld\+json["'][^>]*>([\s\S]*?)<\/script>/gi;
  let match;
  while ((match = regex.exec(html))) {
    try {
      const parsed = JSON.parse(match[1]);
      if (Array.isArray(parsed)) {
        parsed.forEach((obj) => {
          if (
            obj["@type"] &&
            typeof obj["@type"] === "string" &&
            obj["@type"].toLowerCase().includes("product")
          ) {
            results.push(obj);
          }
        });
      } else if (
        parsed["@type"] &&
        typeof parsed["@type"] === "string" &&
        parsed["@type"].toLowerCase().includes("product")
      ) {
        results.push(parsed);
      }
    } catch {}
  }
  return results;
}

function parseWithCheerio(html, limit = 10) {
  const $ = cheerio.load(html);
  const items = [];
  const seen = new Set();

  $(".search-result-gridview-item-wrapper, .search-result-listview-item, .flex.flex-column, .search-result-product-title").each(
    (i, el) => {
      if (items.length >= limit) return;

      const block = $(el);

      const title =
        block.find("a.product-title-link span").text().trim() ||
        block.find("a[data-automation-id='product-title']").text().trim() ||
        block.find("a[aria-label]").attr("aria-label") ||
        block.find("a").attr("title") ||
        block.find(".product-title-link").text().trim() ||
        block.find("h2").text().trim() ||
        block.find(".product-title").text().trim();

      let link =
        block.find("a.product-title-link").attr("href") ||
        block.find("a[data-automation-id='product-title']").attr("href") ||
        block.find("a").attr("href") ||
        "";
      if (link && !link.startsWith("http")) {
        link = `https://www.walmart.com${link}`;
      }

      const img =
        block.find("img").attr("src") ||
        block.find("img").attr("data-image-src") ||
        block.find("img").attr("data-src") ||
        block.find("img").attr("data-lazy-src") ||
        "";

      const price =
        block.find(".price-main .visuallyhidden").first().text().trim() ||
        block.find(".price-characteristic").attr("content") ||
        block.find(".price-group").text().trim() ||
        block.find(".price").text().trim();

      if (title && link && !seen.has(link)) {
        seen.add(link);
        items.push(
          normalizeProduct({
            id: link,
            title,
            thumbnail: img,
            price,
            url: link,
          })
        );
      }
    }
  );

  return items.slice(0, limit);
}

/**
 * Fallback Regex Parsing (last resort)
 */
function fallbackRegex(html, limit = 10) {
  const items = [];
  const regex =
    /data-item-id=["']?([\w-:]+)["']?[\s\S]{0,400}?href=["']([^"']+)["'][\s\S]{0,500}?"product-title"[^>]*>([\s\S]{0,200}?)<\/a>/gi;
  let m;
  while (items.length < limit && (m = regex.exec(html))) {
    const id = m[1];
    const href = m[2].startsWith("http")
      ? m[2]
      : `https://www.walmart.com${m[2]}`;
    const title = m[3].replace(/<[^>]+>/g, "").trim();
    const snippet = html.slice(Math.max(0, m.index - 400), m.index + 400);
    const imgMatch = snippet.match(/https?:\/\/[^"'\s>]+(?:jpg|jpeg|png|webp)/i);
    const img = imgMatch ? imgMatch[0] : "";
    items.push(normalizeProduct({ id, title, url: href, thumbnail: img }));
  }
  return items;
}

/**
 * Main parser entry
 */
function parseProducts(html, limit = 10) {
  try {
    // 1️⃣ JSON-LD first (structured)
    const jsonLd = extractJsonLd(html);
    if (jsonLd.length > 0) {
      const result = jsonLd.slice(0, limit).map((j) => {
        const offer = j.offers || (Array.isArray(j.offers) ? j.offers[0] : {});
        const price =
          (offer && (offer.price || offer.priceSpecification?.price)) || "";
        const images = Array.isArray(j.image)
          ? j.image
          : j.image
          ? [j.image]
          : [];
        return normalizeProduct({
          id: j.sku || j.mpn || j.url || j["@id"] || "",
          title: j.name || "",
          thumbnail: images[0] || "",
          price,
          url: j.url || (offer && offer.url) || "",
          availability:
            (offer && offer.availability) || j.availability || "",
        });
      });
      if (result.length) return result;
    }

    // 2️⃣ DOM parsing with cheerio
    const domParsed = parseWithCheerio(html, limit);
    if (domParsed.length > 0) return domParsed;

    // 3️⃣ Regex fallback
    return fallbackRegex(html, limit);
  } catch (err) {
    console.error("[parser] parseProducts error:", err);
    try {
      return fallbackRegex(html, limit);
    } catch {
      return [];
    }
  }
}

module.exports = {
  parseProducts,
  normalizeProduct,
  extractJsonLd,
  fallbackRegex,
};
