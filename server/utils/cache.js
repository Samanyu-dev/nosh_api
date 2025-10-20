const DEFAULT_TTL_MS = (parseInt(process.env.CACHE_TTL_HOURS || '12', 10) || 12) * 60 * 60 * 1000; 

class Cache {
  constructor() {
    this.map = new Map();
  }

  get(key) {
    const entry = this.map.get(key);
    if (!entry) return null;
    if (Date.now() - entry.ts > DEFAULT_TTL_MS) {
      this.map.delete(key);
      return null;
    }
    return entry.data;
  }

  set(key, data) {
    this.map.set(key, { ts: Date.now(), data });
  }

  clear() {
    this.map.clear();
  }
}

module.exports = new Cache();
