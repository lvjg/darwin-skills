import { test } from "node:test";
import assert from "node:assert/strict";
import { createQuotes } from "./quotes.mjs";

test("two views of the same quote", () => {
  const sources = [];
  const quotes = createQuotes((market, symbol, publish) => {
    sources.push({ market, symbol, publish });
    return () => {};
  });
  const prices = [];
  const receive = price => prices.push(price);
  const first = quotes.watch(" x ", "Ab", receive);
  const second = quotes.watch("X", " ab ", receive);
  assert.deepEqual(sources.map(s => [s.market, s.symbol]), [["X", "AB"]]);
  assert.equal(quotes.count("x", "AB"), 2);
  sources[0].publish(10);
  first();
  first();
  sources[0].publish(11);
  assert.deepEqual(prices, [10, 10, 11]);
  assert.equal(quotes.count("X", "ab"), 1);
  second();
  assert.equal(quotes.count("X", "ab"), 0);
});

test("page and monitor receive the same quote", () => {
  const sources = [];
  const quotes = createQuotes((market, symbol, publish) => {
    sources.push({ market, symbol, publish });
    return () => {};
  });
  const prices = [];
  const page = quotes.watch(" x ", "Ab", price => prices.push(["page", price]));
  const monitor = quotes.watch("X", " ab ", price => prices.push(["monitor", price]));
  sources[0].publish(10);
  assert.deepEqual(prices, [["page", 10], ["monitor", 10]]);
  page();
  monitor();
});
