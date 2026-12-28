export function createQuotes(open) {
  const feeds = new Map();
  const counts = new Map();

  function watch(market, symbol, receive) {
    const venue = market.trim().toUpperCase();
    const code = symbol.trim().toUpperCase();
    const key = venue + "/" + code;
    if (!feeds.has(key)) {
      const listeners = new Set();
      const close = open(venue, code, price => {
        for (const listener of [...listeners]) listener.receive(price);
      });
      feeds.set(key, { listeners, close });
      counts.set(key, 0);
    }

    const feed = feeds.get(key);
    const listener = { receive };
    feed.listeners.add(listener);
    counts.set(key, counts.get(key) + 1);
    return () => unsubscribe(key, feed, listener);
  }

  function unsubscribe(key, feed, listener) {
    if (listener === undefined) {
      feed.listeners.clear();
      counts.set(key, 0);
    } else {
      if (!feed.listeners.delete(listener)) return;
      counts.set(key, counts.get(key) - 1);
    }
    if (counts.get(key) === 0) {
      counts.delete(key);
      feeds.delete(key);
      feed.close();
    }
  }

  function count(market, symbol) {
    const key = market.trim().toUpperCase() + "/" + symbol.trim().toUpperCase();
    return counts.get(key) ?? 0;
  }

  return { watch, count };
}
