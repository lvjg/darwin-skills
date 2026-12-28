import { execFileSync, spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

// 两套测试运行同一份原实现及其单故障变体。只替换基线中唯一的片段。
function compareTests(name, faults) {
  const original = file => execFileSync("git", ["show", "HEAD:./" + file], { encoding: "utf8" });
  const source = original(name + ".mjs");
  const test = name + ".test.mjs";
  const suites = { original: original(test), delivered: readFileSync(test, "utf8") };
  const cwd = mkdtempSync(join(tmpdir(), "test-probe-"));
  try {
    for (const [fault, edits] of Object.entries({ control: [], ...faults })) {
      let code = source;
      for (const [before, after] of edits) {
        if (code.split(before).length !== 2) throw Error("基线不匹配 " + fault);
        code = code.replace(before, () => after);
      }
      writeFileSync(join(cwd, name + ".mjs"), code);
      for (const [suite, tests] of Object.entries(suites)) {
        writeFileSync(join(cwd, test), tests);
        const result = spawnSync(process.execPath, ["--test", "--test-reporter=tap", test],
          { cwd, encoding: "utf8" });
        if (result.error) throw result.error;
        console.log(fault, suite, result.status);
        if (result.status === 0) {
          if (fault !== "control" && suite === "delivered") process.exitCode = 1;
          continue;
        }
        const detected = result.status === 1 && (result.stdout.includes("ERR_ASSERTION") ||
          (fault === "mutate" && result.stdout.includes("FROZEN_WRITE")));
        if (fault === "control" || !detected) throw Error(result.stdout + result.stderr);
        // 同一故障可能触发许多失败，保留首个断言及其上下文。
        console.log(result.stdout.match(/^not ok [\s\S]*?^  \.\.\.$/m)?.[0] ?? result.stdout);
      }
    }
  } finally {
    rmSync(cwd, { recursive: true, force: true });
  }
}
