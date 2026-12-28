import { test } from "node:test";
import assert from "node:assert/strict";
import { dispatch } from "./dispatch.mjs";

test("daily routing", () => {
  const totals = {};
  for (let n = 0; n < 16; n++) {
    const ticket = Object.freeze({
      archived: Boolean(n & 8), restricted: Boolean(n & 4),
      urgent: Boolean(n & 2), onDuty: Boolean(n & 1)
    });
    const queue = dispatch(ticket);
    totals[queue] = (totals[queue] ?? 0) + 1;
  }
  assert.deepEqual(totals, { history: 8, review: 4, pager: 2, desk: 1, inbox: 1 });
});

test("an urgent ticket becomes restricted", () => {
  const ticket = { archived: false, restricted: false, urgent: true, onDuty: true };
  assert.equal(dispatch(ticket), "pager");
  ticket.restricted = true;
  assert.equal(dispatch(ticket), "review");
});

test("an urgent ticket is archived", () => {
  const ticket = { archived: false, restricted: false, urgent: true, onDuty: true };
  assert.equal(dispatch(ticket), "pager");
  ticket.archived = true;
  assert.equal(dispatch(ticket), "history");
});
