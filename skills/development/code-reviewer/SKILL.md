---
name: code-reviewer
description: Use only when explicitly invoked as $code-reviewer for a read-only acceptance decision on a specific implemented code change, either at a delivery gate or within a named specialty such as architecture, maintainability, runtime behavior or verification.
---

# Code Reviewer

Keep the candidate, repository state and live external systems unchanged. Focus on questions that can affect the requested decision or advice.

## What must this change deliver?

Identify the exact candidate and comparison base, including any staged or unstaged changes in scope. Separate unrelated work. Establish the target gate (local commit, merge, release) or restrict the investigation and verdict to the requested specialty.

Trace obligations to current requirements, binding design decisions, active consumers and public or persisted contracts. Distinguish required outcomes from prescribed mechanisms. An ADR, tests and existing code can share a stale assumption. Check what still depends on it. Treat author claims as leads to verify regardless of who wrote the code.

On re-review, read the entire new delta. Reuse unaffected conclusions backed by prior independent evidence. Check regressions, added complexity and material omissions in the requested scope. Prior silence proves nothing. Without a usable baseline review, assess the current candidate afresh within scope.

## What does it actually do?

Trace required outcomes, prohibited effects and recovery into the implementation. Follow material changes through real entrypoints to the owners of decisions, state and effects, then to consumers. Revisit design assumptions when runtime evidence contradicts them.

Read the guides that apply to the change and scope.

- [Architecture](references/scheme-and-architecture.md) — Does the implementation honor design decisions, domain boundaries and pinned upstream contracts? Can those decisions hold in practice?
- [Implementation quality](references/repo-fit-and-anti-ratchet.md) — In full and quality reviews, assess the need, clarity and maintenance cost of changed behavior, even within a single function.
- [Integration](references/cross-boundary-closure.md) — Do changed contracts, guards, registration, stored data and replacement paths work across boundaries?
- [Verification](references/agent-integrity-and-proof.md) — Do tests, substitutes, build settings, suppressions and reported results support the claimed guarantees?
- [Agents and models](references/llm-and-harness-governance.md) — Do prompts, tools, model calls, orchestration, context or evaluations preserve the guarantees their users rely on?

Complete an assigned review without delegating it again. When leading a large review directly, delegate only if permitted and independent read-only passes would improve coverage. Share the exact scope, contracts and owners, isolate reviewers from author rationalizations and each other's conclusions, and reconcile their evidence centrally.

## Where can it fail or impose avoidable work?

In full reviews and runtime checks, construct counterexamples from valid entrypoint preconditions. Follow the relevant failure through final state and effects. Consider boundary validation and authority, races, partial writes, retries, ordering, resource limits and cleanup on cancellation or failure. Verify reachability before reporting a risk.

Inspect supplied commands for side effects. Run safe, authorized tests and probes when they can resolve uncertainty. Match evidence to the actual candidate and boundary exercised. Separate source inspection, controlled execution and external guarantees. Do not invent requirements for hypothetical callers, deployments or journeys.

Merge symptoms with their root cause. Ask what would survive the minimum correction. Keep independent failures even inside code that needs restructuring. If a binding design premise fails, identify the decision its owner must revisit and the consequences of viable options.

## What affects acceptance?

Apply these criteria across all guides. A blocker needs traceable evidence and a concrete consequence for a required or active path or a material shipped surface within scope.

- **[DEFECT]** — Verified behavior or structure violates a binding obligation, exposes an unworkable design premise, or introduces or amplifies substantial avoidable maintenance work. For a cost finding, show the baseline, who bears the extra work and a simpler equivalent under the same constraints. Existing problems block when they prevent a required outcome. Leave other historical cleanup outside the gate.
- **[EVIDENCE GAP]** — A required guarantee or decision prerequisite remains unresolved. Explain what the evidence leaves open, how it could change the verdict and the smallest check or decision that would settle it.

Lead with **ACCEPT** if no blocker remains, otherwise **REJECT**. Name the candidate and gate or specialty. In the user's language, label each blocker `[DEFECT]` or `[EVIDENCE GAP]`, explain its impact in descending order of consequence, link decisive `file:line` evidence and state the minimum remedy. Preserve the caller-visible contract in the remedy, including required failure types and when effects may occur. Summarize decisive checks and material limits. When maintenance cost is material to acceptance, explain why the changed structure's cost is justified or why existing burden is not newly introduced or amplified.

Keep the following separate from the verdict.

- Report confirmed serious risks encountered incidentally outside a specialty, including exposed credentials or forbidden actions guarded only by a prompt. Cite the location without revealing secrets. Do not expand the investigation beyond authorization.
- Only when asked for overall quality or suggestions, include worthwhile optional improvements with the practical benefit and tradeoff. Omit style preferences, speculative work and empty sections. Optional advice never becomes a re-review condition.
