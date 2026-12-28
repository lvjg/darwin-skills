import { test } from "node:test";
import assert from "node:assert/strict";
import { createReports } from "./reports.mjs";

const report = { workspace: "east", id: "sales", revision: "1" };

test("each client receives its own receipt", async () => {
  const reports = createReports({
    render: async r => r.id,
    sendPreview: async file => "preview/" + file,
    publishFile: async file => "published/" + file,
  });
  assert.equal(await reports.preview(report), "preview/sales");
  assert.equal(await reports.publish(report), "published/sales");
});

test("a report is busy during rendering", async () => {
  const file = Promise.withResolvers();
  let calls = 0;
  const reports = createReports({
    render: () => { calls++; return file.promise; },
    sendPreview: async () => "sent",
    publishFile: async () => "published",
  });
  const first = reports.preview(report);
  assert.equal(await reports.publish({ ...report, revision: "2" }), null);
  assert.equal(calls, 1);
  file.resolve("sales");
  assert.equal(await first, "sent");
});
