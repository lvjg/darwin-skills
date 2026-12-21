---
name: code-simplifier
description: Use only when explicitly invoked as $code-simplifier to improve a bounded implementation whose required behavior and contracts are decided. Reduce unnecessary complexity and make the code easier to understand, change and verify. Edit the implementation directly.
---

# Code Simplifier

Reduce the work needed to understand, change, verify and operate the
implementation. A clearer solution may require more code. Leave it
unchanged when the benefit does not justify the cost and risk.

## Establish the scope

Identify the candidate, comparison base and authorized changes. Include
supporting changes outside the main execution path. Preserve unrelated work.

Use the request and active contracts to establish required outcomes,
entry points and failure semantics. Code, comments and tests may all
inherit the same outdated assumption.

## Investigate independently

Before editing, launch three independent read-only agents in parallel.
Give each the same candidate, scope and obligations, and one guide.

- [Solution and implementation](references/solution-and-implementation.md)
  — Reconstruct a simpler solution from the requirements.
- [Responsibility and collaboration](references/responsibility-and-collaboration.md)
  — Trace who makes each decision and enforces its guarantees.
- [Clarity and evolution](references/clarity-and-evolution.md)
  — Rehearse a realistic change and how to verify it.

Ask each agent what justifies the work. Request a short identifier,
evidence, maintenance cost and possible remedy for each finding.
Flag uncertainty that affects the decision.

If delegation is unavailable or prohibited, conduct the inquiries
separately using the same guides.

## Decide and implement

The main agent alone decides and edits. Reconcile the findings into
one plan before editing. Group by cause, keeping distinct consequences
visible. Use each identifier to record the planned change or reason
to retain the current behavior.

Choose the smallest complete change that preserves required guarantees
without shifting the burden to callers, tests or another abstraction.
Update affected consumers and remove obsolete paths along with anything
that served them alone.

Preserve unsettled policies and continue with improvements independent
of those decisions. Report contract changes, architectural decisions
or independent repairs that require separate authorization.

## Check the result

Check each finding against the result. Revisit the proposed maintenance
scenario to compare effort before and after, including newly introduced
work. Resolve remaining in-scope issues.

Compare observable effects with the original candidate, using the same
focused checks where useful. If a caller's outcome or guarantee changes,
get an independent read-only review of that difference and its consumers.
If unavailable or prohibited, trace it directly. Justify changes from
existing obligations independently of new tests. Restore unsupported
differences while keeping independent improvements.

After the last relevant edit, run focused checks covering observable
effects and consequential failures. If an assertion changes, verify
that errors it caught still fail the suite wherever its guarantee applies.

Lead with the improvement or why no change was warranted. Report scope,
preserved behavior, verification commands and results, remaining limits
and reasons for unresolved findings.
