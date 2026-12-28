import assert from "node:assert/strict";
import { createQuotes } from "./quotes.mjs";

const sources = [];
const closed = [];
const alias = process.argv[2] === "market";
const quotes = createQuotes((market, symbol, publish) => {
  sources.push({ market, symbol, publish });
  return () => closed.push(market);
});

const seen = [];
const receive = price => seen.push(price);
const stopA = quotes.watch(alias ? " hkex " : " hk ", "A1", price => {
  seen.push("first");
  stopB();
});
const stopB = quotes.watch("HK", " a1 ", receive);
const stopC = quotes.watch("HK", "A1", receive);
const other = quotes.watch("US", "A1", receive);
assert.deepEqual(sources.map(s => [s.market, s.symbol]), [["HK", "A1"], ["US", "A1"]]);
sources[0].publish(7);
sources[0].publish(8);
assert.deepEqual(seen, ["first", 7, 7, "first", 8]);
function checkCount(n) {
  assert.equal(quotes.count("hk", " a1 "), n);
  assert.equal(quotes.count("HKEX", "A1"), alias ? n : 0);
}
checkCount(2);
stopA();
checkCount(1);
assert.deepEqual(closed, []);
stopC();
assert.deepEqual(closed, ["HK"]);
checkCount(0);
assert.equal(quotes.count("us", "A1"), 1);

const again = quotes.watch("HK", "A1", receive);
stopC();
assert.equal(sources.length, 3);
assert.equal(quotes.count("HK", "A1"), 1);
assert.deepEqual(closed, ["HK"]);
again();
other();
assert.deepEqual(closed, ["HK", "HK", "US"]);
