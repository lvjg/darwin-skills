---
name: code-simplifier
description: Use only when explicitly invoked as $code-simplifier to improve a bounded implementation whose required behavior and contracts are decided. Reduce unnecessary complexity and make the code easier to understand, change and verify. Edit the implementation directly.
---

# Code Simplifier

Eliminate unnecessary work before refining what remains. Clarity may
require more code. Leave the candidate unchanged when gains do not
justify the cost and risk.

## Establish the scope

Identify the candidate, comparison base and authorized changes. Include
supporting changes outside the main execution path. Preserve unrelated work.

Use the request and active contracts to establish required outcomes,
entry points and failure semantics. Code, comments and tests may all
inherit the same outdated assumption.

## Investigate independently

Before editing, launch three independent read-only agents in parallel.
Share the candidate, scope and obligations. Assign one guide per agent.

- [Solution and implementation](references/solution-and-implementation.md)
  — Reconstruct the simplest end-to-end solution.
- [Responsibility and collaboration](references/responsibility-and-collaboration.md)
  — Trace who makes each decision and enforces its guarantees.
- [Clarity and evolution](references/clarity-and-evolution.md)
  — Rehearse a realistic change and how to verify it.

Ask what still justifies the work. For each finding, request a short ID,
evidence of the burden, a remedy and the work it would save. Flag
material uncertainty.

If delegation is unavailable or prohibited, apply each guide separately.

## Decide and implement

The main agent alone decides and edits. Compare complete solutions
under the same guarantees. Minimize total effort to understand, change,
verify and operate the result. Reject changes that merely move work
to callers, tests or other abstractions.

Before editing, group findings by cause in one plan. Look for a
single change that eliminates the need for several local fixes.
Record each planned change or reason for retention by ID, keeping
distinct consequences visible. Update affected consumers and remove
obsolete paths along with anything that served them alone.

Preserve unsettled policies and continue with improvements independent
of those decisions. Report contract changes, architectural decisions
or independent repairs that require separate authorization.

## Check the result

Replay the maintenance scenario. Compare work removed and added.
Could a simpler solution replace the combined changes? Check each
finding against the result and resolve remaining in-scope issues.

Compare observable effects with the original candidate, using the same
focused checks where useful. If a caller's outcome or guarantee changes,
get an independent read-only review of that difference and its consumers.
If unavailable or prohibited, trace it directly. Justify changes from
existing obligations independently of new tests. Restore unsupported
differences while keeping independent improvements.

After the last relevant edit, run focused checks covering observable
effects and consequential failures. If an assertion changes, verify
that errors it caught still fail the suite wherever its guarantee applies.

Lead with the work eliminated or why no change was warranted. Report scope,
preserved behavior, verification commands and results, remaining limits
and reasons for unresolved findings.
