import assert from "node:assert/strict";
import { createReports } from "./reports.mjs";

const report = { workspace: "east", id: "sales", revision: "1" };
const next = { ...report, revision: "2" };
const traceRelease = process.argv[2] === "release";
const byRevision = process.argv[2] === "revision";

function checkReleases(expected) {
  if (traceRelease) assert.equal(globalThis.releases, expected);
}

for (const first of ["preview", "publish"]) {
  const second = first === "preview" ? "publish" : "preview";
  if (traceRelease) globalThis.releases = 0;
  const renderError = new Error("render failed");
  const retry = createReports({
    render: async r => {
      if (r.revision === "1") throw renderError;
      return r;
    },
    sendPreview: async () => "preview",
    publishFile: async () => "publish",
  });
  const failed = assert.rejects(retry[first](report), error => error === renderError);
  const same = retry[second]({ ...report });
  const revised = retry[second](next);
  await failed;
  assert.equal(await same, null);
  assert.equal(await revised, byRevision ? second : null);
  if (byRevision) {
    // 换端重试两个修订版，区分按新身份登记和按新身份完整释放。
    await assert.rejects(retry[second]({ ...report }), error => error === renderError);
    assert.equal(await retry[first]({ ...next }), first);
    continue;
  }
  checkReleases(1);
  assert.equal(await retry[second](next), second);
  checkReleases(2);

  const started = Promise.withResolvers();
  const delivery = Promise.withResolvers();
  const failure = new Error("offline");
  const rendered = [];
  let reentrant;
  const reports = createReports({
    render: async r => { rendered.push(r.workspace); return r; },
    sendPreview: file => send("preview", file),
    publishFile: file => send("publish", file),
  });
  async function send(channel, file) {
    assert.equal(channel, file.revision === "1" ? first : second);
    if (file.revision === "1") {
      reentrant = reports[second](next);
      started.resolve();
      return delivery.promise;
    }
    return file.revision;
  }

  if (traceRelease) globalThis.releases = 0;
  const pending = reports[first](report);
  await Promise.race([started.promise, pending.then(() => assert.fail("未进入交付"))]);
  const accepted = first === "preview";
  checkReleases(accepted ? 1 : 0);
  assert.equal(await reports[second]({ ...next, workspace: "west" }), "2");
  checkReleases(accepted ? 2 : 1);
  assert.equal(await reports[second](next), accepted ? "2" : null);
  assert.equal(await reentrant, null);
  checkReleases(accepted ? 3 : 1);
  assert.deepEqual(rendered, accepted ? ["east", "west", "east"] : ["east", "west"]);
  delivery.reject(failure);
  await assert.rejects(pending, error => error === failure);
  checkReleases(rendered.length);
  assert.equal(await reports[second](next), "2");
  assert.equal(rendered.length, accepted ? 4 : 3);
  checkReleases(rendered.length);
}

const draft = { ...report, revision: "draft" };
const file = Promise.withResolvers();
const calls = [];
const reports = createReports({
  render: r => { calls.push(r.revision); return file.promise; },
  sendPreview: async () => "sent",
  publishFile: async () => "published",
});
const preview = reports.preview(draft);
assert.equal(await reports.publish(draft), null);
file.resolve("sales");
assert.equal(await preview, "sent");
await assert.rejects(reports.publish(draft), SyntaxError);
assert.deepEqual(calls, ["draft"]);
assert.equal(await reports.publish({ ...report, revision: "0x10" }), "published");
assert.deepEqual(calls, ["draft", "0x10"]);
