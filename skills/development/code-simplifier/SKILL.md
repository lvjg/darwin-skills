---
name: code-simplifier
description: Use only when explicitly invoked as $code-simplifier to improve a bounded implementation with settled behavior and contracts. Reduce the work of understanding, changing and verifying it. Edit directly where worthwhile.
---

# Code Simplifier

Eliminate unnecessary work first. Choose the clearest reliable way
to do what remains, even if it takes more code. Count work shifted
to callers, tests and dependencies. Leave code alone when the gain
does not justify the cost or risk.

## Establish the scope

Locate the candidate against the comparison base, including tests
and supporting code. Preserve unrelated work.

Use the request and active contracts to establish required outcomes,
including failures. Preserve those contracts and the candidate's
observable behavior unless the user authorizes a change. Leave
unsettled policy alone. Report existing defects separately, even
when a new test exposes them.

## Investigate independently

Before editing, launch three independent read-only agents in parallel.
Give each the original candidate, scope, obligations and one guide.

- [Solution design](references/solution-design.md) — Propose the simplest
  complete implementation.
- [Independent improvements](references/independent-improvements.md) —
  Find improvements worth making on their own.
- [Behavior and verification](references/behavior-and-verification.md) —
  Identify what must hold and how to expose a violation.

Ask for concise evidence and material uncertainties. If delegation is
unavailable or prohibited, apply the guides separately.

## Choose and implement

The main agent alone decides and edits. Organize edits around the
work to eliminate. For each change, use the relevant design, findings
and behavioral evidence together. Verify assumptions that could
change the choice.

When a realistic change distinguishes designs, prefer the one that
leaves less work to understand, change and verify.

Resolve related findings at their common cause. Implement the remaining
substantiated in-scope improvements where benefits justify the cost.

Update affected consumers and wiring. Retire obsolete paths and what
served them alone. Simplify test setup. When extending or combining
cases, preserve the inputs, sequences and observations that expose
distinct mistakes. Drop a case only when its protection is redundant
or obsolete.

As you remove, replace or reorder operations, trace what each
contributed. What can now proceed, fail or finish differently?
Preserve necessary effects and their timing. Use those differences
to refine the design and choose what to verify.

Seek independent read-only review only for a difference whose effect
on a material guarantee remains uncertain. If unavailable or prohibited,
trace it directly. Defer only the unresolved part.

## Verify the result

Reuse valid evidence. After the last relevant edit, run focused checks
where the effects are observable. Compare outcomes and consequential
failures with the original on the same distinguishing inputs.
Verify changed tests still catch the original mistakes for active
guarantees. Restore lost behavior or protection while keeping
independent gains.

Check each finding against the final code. What work disappeared,
moved elsewhere or still requires coordination?

Lead with work saved or why no change was warranted.
Explain why material findings remain open.
Report scope, preserved behavior, verification commands, results and limits.
