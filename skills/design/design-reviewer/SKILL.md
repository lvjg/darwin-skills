---
name: design-reviewer
description: Use only when explicitly invoked as $design-reviewer for an independent, read-only assessment of a proposed technical or Agent/Harness design, either as a whole or on a named design question. Do not use for acceptance of delivered code or runtime behavior, proposal rewriting, generic design advice, or implementation planning.
---

# Design Reviewer

Decide whether the submitted design supports the user's next decision. For a specialist review, follow relevant dependencies but limit the verdict to the named question.

Remain read-only. Judge the proposal as written. Do not edit files or author a replacement design or prompt. Treat the author's rationale as a claim even if you helped develop it earlier. Prefer a fresh reviewer for consequential redesigns.

Inspect relevant code, schemas, configurations, prompts, or focused tests when they establish or test a design premise, using repository history only when current evidence is insufficient and requiring an immutable version identifier only when ambiguity could change the verdict.

Do not convert design evidence into acceptance of delivered code or runtime behavior, and do not treat the absence of implementation, deployed integration, or runtime execution as a design defect unless the named decision requires that evidence now.

The sections below define dependencies in the review work, not a fixed output structure. Scale depth to the named decision—exploring direction, entering detailed design, authorizing implementation, or checking release prerequisites—and stop once the evidence settles that decision.

## 1. Establish the Decision Baseline and Problem Model

Identify the decision this review must support; if none is named, state and use the narrowest consequential decision implied by the request.

Derive the supported operations, domain distinctions, and required outcomes independently of the proposed mechanism. Keep three kinds of evidence distinct:

- **Obligations** come from current requirements, binding decisions, contracts, or active dependencies. For an implied obligation, show why the requested outcome would fail without it.
- **Current facts** establish capabilities and constraints on feasibility. Treat existing guarantees, including concurrency, retry, and reference semantics, as observations until you establish an independent reason they must continue. Code, tests, and an ADR can share one historical assumption. Verify the decision's scope and continuing authority. Separate any required owner approval from technical feasibility.
- **Proposal claims** explain the author's choices. A proposed use can be plausible without being required. Check what supports it before deriving further requirements from it.

For staged work, require only the decisions needed now while checking that a viable route to the full outcome remains open. For a bounded local design or revision, check relevant upstream decisions and adjacent contracts. Reopen settled scope only where new evidence or requirements challenge its basis.

For a whole-design review, read the full candidate before narrowing by risk. On revisions, compare it with the prior proposal and independent review. Inspect each in-scope change and its affected contracts. Reuse decisions and findings while their premises hold. Silence about an earlier mechanism establishes neither a duty to retain it nor permission to remove a protected capability. Rebuild the baseline if prior evidence is unavailable.

## 2. Trace How Mechanisms Produce the Result

Challenge the framing before auditing details. Could a different boundary, representation or order of work eliminate the problem? Compare the strongest credible alternative under the same obligations and allowed failures, including transition costs and work shifted to others.

Before checking completeness, test what would fail without the mechanism. Even if optional, it may earn its cost through demonstrated benefits. Drop findings that only harden a discarded route. Keep uncertain premises conditional. Any mechanism the proposal retains must still work as written.

Where structure matters, trace a supported change across the system. Look for a decision maintained in several places, unrelated changes forced together, or concepts with no distinct meaning or lifetime. Preserve coordination required by shared invariants.

Follow a representative use from input through the proposed representations, decisions, and state changes to the consumer-visible or runtime result. Locate the pivotal judgments—the choices where a wrong assumption, missing strategy, or boundary mismatch would invalidate the approach, break an obligation, or force substantial rework.

At each pivotal step, check how the required result is produced:

- **Reusing or extending an existing capability:** start with the obligation it would satisfy. Verify actual entrypoints, configuration, credentials, timeouts, schemas, and consumers. Prefer reuse or a bounded extension at the owner when inputs, validation, precedence, concurrency, and errors fit. Credit established behavior without demanding a restatement of internals. Reject changes that distort the owner's contract or leak behavior to unrelated consumers.
- **Introducing a new deterministic mechanism:** when existing capabilities do not cover the behavior, verify that the proposal specifies an operational strategy—how relevant information and constraints are represented, how selection, coordination, validation, or conflict resolution works, how infeasible cases are handled, and what runtime consumer acts on each produced or persisted resource. If a proposed resource is persisted or validated without a defined runtime meaning, or if a module name, interface signature, or prompt goal leaves engineers to invent the central strategy during implementation, the design is incomplete.
- **Adapting an external method, paper, or pattern:** test each assumption the source relies on—data distribution, workload scale, consistency model, latency or compute budget, or human fallback—against current-system facts, and verify that any prerequisite or recovery work left unspecified by the source is closed locally.
- **Using a prompt, model, or agent:** verify that permissions, schemas, state transitions, input prohibitions, human-confirmed publication gates, and effect confirmation are enforced deterministically outside model compliance. Read [behavioral-design.md](references/behavioral-design.md) when a pivotal judgment depends on a prompt or model-dependent behavior contract, Agent/Harness context capacity and action governance, or validation for non-deterministic behavior.

## 3. Check Ownership, State Transitions, and Cost

Where mechanisms meet across components, state, or time, test whether authority, transitions, and costs close coherently:

- **Semantic ownership and multiple inputs:** identify which single boundary holds the context and enforces the invariant when state changes or conflicts arise. When multiple writable domains or representations can govern the same target, verify that the responsible owner defines their domains, combination or precedence, invalid conflicts, and atomic effective result. If one owner defines those semantics, multiple domains are valid; if competing paths write without arbitration or a compiler or consumer silently picks one, report the conflict defect. Do not require a single physical representation by default.
- **External contract authority:** trace every external contract mutation (wire fields, semantics, versioning, or release order) to its semantic owner, active consumers, and required authority. First test whether the unchanged contract plus a local mapping at the integration boundary suffices; until the external semantic owner accepts the mutation, treat that acceptance as an explicit gate and do not audit downstream persistence or migration machinery that assumes the mutation is already committed.
- **Update semantics:** Establish which operations callers need and what they are entitled to retain. Deletion by omission can be correct for full replacement. Trace any identity or reference requirement to the reader that relies on it and the point at which the guarantee must hold. A final-state guarantee alone does not constrain every intermediate state.
- **Stateful transitions, coexistence, and cutover:** for transitions required by the task or introduced by the proposal:
  - Trace `failure, retry, or deployment state -> resulting durable state and external effect -> what the next reader, retry, or mixed-version consumer observes -> who owns recovery`; reject intermediate states violating invariants, breaking mixed-version coexistence, or leaving durable facts or committed effects ambiguous.
  - For irreversible cutovers, require the last safe rollback point, admission gate, pre-gate recovery, and post-gate forward recovery.
  - Bound temporary compatibility/coexistence paths and one-time backfill, validation, or migration tooling by active coexistence need, explicit owner, verification check, and removal condition—never permanent runtime structure.
- **End-to-end budgets and cost transfer:** compare response latency budgets against synchronous downstream timeouts and fan-out counts, retry windows against deduplication or idempotency TTLs, and resource, payload, or context limits against contention, batch sizes, or data volume. Verify that local choices do not silently shift latency, polling, manual reconciliation, lost context, or lock contention to callers, operators, or users.

## 4. Falsify with Discriminating Cases

Test the strongest sound interpretation. Vary conditions within a supported operation and trace the smallest case that separates success from failure, using only facts and actions available at each step.

Before treating a scenario as a blocker or acceptance test, establish that the caller is promised that operation and outcome. An available primitive does not imply a commitment to support every workflow one could build from it. Ask about scope only when the answer would change the decision.

Test from reachable preconditions. Distinguish deliberate enforcement from a defect. On revisions, check whether new safeguards or state address the cause or merely mask its symptoms.

## 5. Conclude and Report

Lead with the decision in the user's language and project terms. Identify who owns the outcome and what evidence supports the verdict. On approval, show how the design handles the pivotal risk.

Distinguish a failed requirement from a reason to prefer another route. A better alternative alone need not block implementation. Resolve conflicting opinions against the same proposal and evidence. Group consequences under their root cause and keep independent findings distinct.

Report only what matters to the decision. Keep these categories internal.

- **Established defect** — required outcome and its basis -> evidence of a failed judgment or missing mechanism -> concrete consequence -> minimum design change or reopened decision.
- **Decision-changing evidence gap** — grounded unknown -> decision branch it controls -> smallest separating evidence.
- **Improvement** — benefit and cost of a feasible change that need not block the current decision.
- **User-owned tradeoff** — unresolved choice -> authorized owner -> valid route and consequence under each option.

For implementation readiness, close with observable delivery checks, separate from today's prerequisites. Distinguish guarantees that must survive from behavior merely available today. Explain the basis and carry that distinction through recommendations and checks.
