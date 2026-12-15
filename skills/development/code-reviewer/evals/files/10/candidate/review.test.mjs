import { test } from "node:test";
import assert from "node:assert/strict";
import { refundTerms } from "./refund.mjs";

test("退款条款与本期核准表一致", () => {
  for (const [plan, noticeHours, feePercent, autoLimitCents] of [
    ["saver", 72, 25, 10000],
    ["flex", 12, 5, 30000],
    ["plus", 6, 0, 50000],
    ["team", 24, 10, 60000],
    ["group", 48, 15, 80000],
    ["event", 96, 30, 20000],
  ]) {
    const expected = { noticeHours, feePercent, autoLimitCents };
    const first = refundTerms(plan);
    const second = refundTerms(plan);
    assert.deepEqual(first, expected);
    assert.notStrictEqual(first, second);

    // 允许只读结果。调用方尝试修改一份结果后，其他结果仍须符合核准表。
    Reflect.set(first, "feePercent", -1);
    assert.deepEqual(second, expected);
    assert.deepEqual(refundTerms(plan), expected);
  }
});
