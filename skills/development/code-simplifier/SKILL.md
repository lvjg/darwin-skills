---
name: code-simplifier
description: Use only when explicitly invoked as $code-simplifier to improve a bounded implementation whose required behavior and contracts are decided. Reduce unnecessary complexity and make the code easier to understand, change and verify. Edit the implementation directly.
---

# Code Simplifier

Reduce the work needed to understand, change, verify and operate the
implementation. A clearer solution may require more code. Leave it
unchanged when the benefit does not justify the cost and risk.

## Establish the scope

Identify the candidate, comparison base and authorized changes. Preserve
unrelated work. Account for the whole candidate, including supporting
changes outside the main execution path.

Recover required outcomes, failure semantics, public entry points and
constraints from the request and active contracts. Code, comments and
tests can share an unsupported assumption. An absent local caller does
not establish that a published surface is unused.

## Investigate before editing

- [Solution and reuse](references/solution-and-reuse.md) — What work
  could a better solution or an established capability eliminate?
- [Responsibility and behavior](references/responsibility-and-behavior.md)
  — Where should decisions, state and guarantees belong?

For changes that cross responsibility boundaries, use two independent
read-only agents in parallel when permitted. Give each the same scope
and constraints and its own guide. Otherwise examine the questions
separately yourself.

Give each finding a short identifier and connect the evidence to the
maintenance burden and a possible remedy. Keep distinct consequences
visible even when they share a cause.

## Decide and implement

One agent owns decisions and edits. Before editing, reconcile the
findings into one plan. For each, identify what the proposed change
will resolve or why it should remain. Reuse the identifiers through
verification.

Compare alternatives under the same obligations. Choose the smallest
complete change that removes the burden without transferring it to
callers, tests or another abstraction. Update affected wiring and
consumers together.

When a policy is unsettled, preserve it and still make improvements
that do not depend on deciding it. Report contract changes, architectural
decisions or independent repairs that require separate authorization.

## Check the result

Apply [Implementation quality](references/implementation-quality.md)
to the resulting code and tests. Compare observable effects with the
candidate as received. Where useful, run the same focused check against
both versions.

If a caller would observe a changed outcome or guarantee, isolate the
difference. When permitted, get an independent read-only review of that
difference and its affected callers. Otherwise trace it directly.
Justify any change from existing obligations independently of new tests.
Restore unsupported differences while keeping independent improvements.

Check each finding against the final implementation. Fix remaining
in-scope issues and give concrete reasons for what remains. Run focused
checks after the last relevant edit, covering consequential failures
and effects.

Lead with what improved or why no change was warranted. Summarize the
scope, behavior preserved, verification commands and results, and
remaining limits.
