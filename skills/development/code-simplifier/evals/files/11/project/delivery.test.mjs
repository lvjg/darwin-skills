import { test } from "node:test";
import assert from "node:assert/strict";
import { online, replay } from "./entrypoints.mjs";

const event = { item: "茶 &+~*", user: "A B", subscribed: true, note: "private" };

for (const entry of [online, replay]) {
  test(entry.name + " sends the subscription", () => {
    const receipt = {};
    const sent = [];
    assert.equal(entry(event, (...args) => { sent.push(args); return receipt; }), receipt);
    assert.deepEqual(sent, [["application/x-www-form-urlencoded", "user=A+B&item=%E8%8C%B6+%26%2B%7E*"]]);
  });

  test(entry.name + " rejects invalid events and skips inactive subscriptions", () => {
    const sent = [];
    const send = (...args) => sent.push(args);
    for (const patch of [{ user: "" }, { item: 7 }, { user: null, subscribed: false }, { item: "" }]) {
      assert.throws(() => entry({ ...event, ...patch }, send), { name: "TypeError", message: "event" });
    }
    for (const subscribed of [false, "true", null]) {
      assert.equal(entry({ ...event, subscribed }, send), null);
    }
    assert.deepEqual(sent, []);
  });

  test(entry.name + " surfaces transport failure", () => {
    const failure = new Error("offline");
    let attempts = 0;
    assert.throws(() => entry(event, () => { attempts++; throw failure; }), err => err === failure);
    assert.equal(attempts, 1);
  });
}
