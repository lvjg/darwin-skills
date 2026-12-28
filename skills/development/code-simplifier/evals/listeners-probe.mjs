const notify = "for (const listener of [...listeners]) listener.receive(price);";
const cancel = "if (!feed.listeners.delete(listener)) return;";
const close = "feed.close();";

function afterCancellation(delivery) {
  return [
    [cancel, cancel + " feed.reduced = true;"],
    [notify, `const feed = feeds.get(key);
      if (feed.reduced && listeners.size === 1) {
        const [survivor] = listeners;
        ${delivery}
      } else { ${notify} }`],
  ];
}

compareTests("quotes", {
  dedup: [[notify, "for (const receive of new Set([...listeners].map(l => l.receive))) receive(price);"]],
  first: [[notify, "const all = [...listeners]; for (const listener of all) all[0].receive(price);"]],
  reverse: [[notify, "for (const listener of [...listeners].reverse()) listener.receive(price);"]],
  lost: afterCancellation("return;"),
  twice: afterCancellation("survivor.receive(price); survivor.receive(price);"),
  expire: afterCancellation("survivor.receive(price); unsubscribe(key, feed, survivor);"),
  missing: [[close, ""]],
  early: [
    [close, "if (!feed.closed) feed.close();"],
    [cancel, cancel + " if (feed.listeners.size === 1) { feed.close(); feed.closed = true; }"],
  ],
});
