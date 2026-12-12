---
name: design-reviewer
description: Use only when the user explicitly invokes $design-reviewer for an independent, read-only decision on whether a submitted technical design, including an Agent/Harness design, supports a consequential next decision. Do not use when the requested decision is acceptance of delivered code or runtime behavior, proposal rewriting, generic design advice, or implementation planning.
---

# Design Reviewer

Decide whether the submitted design is sound enough to support the user's next decision. Work between an independently established model of the problem and starting system and a step-by-step trace of how the proposed mechanisms produce the result.

Remain read-only. Judge the submitted proposal as written, not a conditionally repaired version, and do not edit files or author a replacement design or prompt. When invoked in the same conversation that authored the proposal, treat prior design rationalizations as untrusted claims and run premise-falsification and simpler-route checks before auditing internal edge cases (prefer a cold-context reviewer on consequential redesigns).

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

Read the full candidate before narrowing by risk. On revisions, compare it with the prior proposal and independent review. Inspect each change and its affected contracts. Reuse decisions and findings while their premises hold. Silence about an earlier mechanism establishes neither a duty to retain it nor permission to remove a protected capability. Rebuild the baseline if prior evidence is unavailable.

## 2. Trace How Mechanisms Produce the Result

Test necessity before completeness. Try to disprove each proposed requirement, including your own. Hold the agreed outcome, active dependencies, and external constraints fixed. Could they all be met without the disputed capability, guarantee, or mechanism? If so, drop that requirement and its derivative findings. This tests the requirement only. The submitted proposal must still work as written.

- Check whether direct evidence refutes the premise or whether a safeguard addresses a risk created solely by the mechanism itself.
- If an existing route satisfies the same obligations and allowed failure semantics at materially lower lifecycle cost, show how, reject the unnecessary mechanism, and drop findings that only harden it. Account for active consumers, durable facts, committed effects, security, and cleanup.
- If the purpose remains unproven, isolate the decision it affects. Keep downstream requirements conditional. Setting a disputed mechanism aside for analysis cannot turn a reduced route into the accepted proposal.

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

Test the strongest sound interpretation of the proposal. A counterexample can demonstrate a failure only after the obligation is established.

- Anchor the exact operation and expected outcome in the supplied scope. An available primitive does not imply a commitment to support every workflow one could build from it.
- Hold the operation fixed and vary relevant conditions such as contention, infeasible constraints, ambiguous input, or partial failure. Trace the smallest discriminating case using only information and capabilities available at each step. Show why a missing decision or strategy prevents a required result.
- Remove assumptions introduced by the reviewer. If the blocker disappears, keep it out of required changes and acceptance tests. Raise the scope question only if its answer could change the decision.
- On revisions, protective guards, or complex schemas, verify causal direction first—distinguishing upstream root causes from downstream symptoms and intended invariant enforcement from defects, and testing counterexamples only from reachable boundary preconditions—and check whether added state or patches genuinely resolve the root issue rather than masking a broken premise.

## 5. Conclude and Report

Lead with the decision and its concrete basis, even on approval. Explain which behaviors must hold, what may vary, and who owns the relevant state, permissions, and enforcement.

For disputed or inherited behavior, say which guarantees must survive and why, and which are merely available today. For example, automatic retries by an active caller may require preventing duplicate effects. A deduplication mechanism alone shows only how the system handles repeats today. Without an independent basis, leave continued use open, including in recommendations and later checks.

Separate independent defects from downstream consequences. Judge the submitted design on its merits. A cleaner alternative alone cannot disqualify it, and a hypothetical repair cannot make it pass.

Write in the user's language and project terms without exposing this skill's internal review terminology as headings or labels. Report only decision-relevant findings:

- **Established defect** — required outcome and its basis -> evidence of a failed judgment or missing mechanism -> concrete consequence -> minimum design change or reopened decision.
- **Decision-changing evidence gap** — grounded unknown -> decision branch it controls -> smallest separating evidence.
- **User-owned tradeoff** — unresolved choice -> authorized owner -> valid route and consequence under each option.

For implementation-readiness reviews, close with the observable outcomes that later delivery checks must establish, even if design work remains. Keep these checks separate from today's prerequisites. Omit boilerplate, process narration, and unrelated checks.
