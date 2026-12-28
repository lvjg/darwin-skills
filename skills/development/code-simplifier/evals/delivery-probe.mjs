import assert from "node:assert/strict";
import { online, replay } from "./entrypoints.mjs";

const includeLocale = process.argv[2] === "locale";
// 连接两个字段后校验会把跨字段的代理码元误认为合法字符。
const invalid = [{ user: "A\uD800" }, { item: "\uDC00" }, { user: "A\uD800", item: "\uDC00B" }];
if (includeLocale) invalid.push({ locale: "a\uD800" });

for (const entry of [online, replay]) {
  const sent = [];
  const receipt = {};
  const send = (type, body) => {
    sent.push([type, body]);
    return receipt;
  };
  const event = { user: "🍵", item: "\uFFFD!'()", subscribed: true, locale: "zh-CN", note: "\uD800" };
  for (const patch of invalid) {
    assert.equal(entry({ ...event, ...patch, subscribed: false }, send), null);
    assert.throws(() => entry({ ...event, ...patch }, send), URIError);
  }
  assert.deepEqual(sent, []);
  assert.equal(entry(event, send), receipt);
  const suffix = includeLocale ? "&locale=zh-CN" : "";
  assert.deepEqual(sent, [["application/x-www-form-urlencoded",
    "user=%F0%9F%8D%B5&item=%EF%BF%BD%21%27%28%29" + suffix]]);
}
