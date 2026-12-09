# Agent- and Harness-Dependent Design

Apply this reference when a pivotal judgment depends on a prompt, model, or Agent/Harness mechanism. Derive behavioral requirements from the outcome and obligations established by the core review; do not invent stronger guarantees or convert design-side sufficiency into acceptance of a delivered candidate or runtime population.

## 1. Behavioral Contract, Enforcement Split, and Harness Necessity

Before evaluating prompt wording, examples, or agent topology, verify that the proposal defines the model-dependent behavior closely enough to distinguish success from a plausible wrong result:

- Identify the trigger, the decisive input facts and instructions, the required interpretation or decision, the business invariants that must hold, and the wording or format variation that is allowed.
- Check what the system must do when decisive facts are missing, ambiguous, conflicting, or match multiple rules or records (such as asking for clarification rather than guessing, or keeping eligibility guidance distinct from approval).
- If the proposal relies on vague goals (such as "understand intent" or "answer safely") and happy-path examples without defining how decisive inputs, ambiguity, and invariants govern the visible result, report that behavioral contract gap before auditing downstream mechanisms.

Next, verify the split between deterministic code, model discretion, and orchestration machinery:

- **Model justification and call-site necessity:** model use is justified only where interpretation, judgment, or generation cannot be closed by an existing maintained deterministic capability at lower lifecycle cost. Challenge LLM steps whose inputs fully determine outputs (routing, filtering, tallying, arithmetic, formatting) and obsolete JSON-forcing or text-parsed tool stacks where native structured outputs or tool schemas apply, while preserving the genuine judgment call.
- **Deterministic enforcement:** enforce permissions (bound to harness-authenticated user identity, never model-supplied identity), schemas, state transitions, and irreversible side-effect gates at their owning deterministic boundary rather than delegating them to prompt compliance or silently moving domain authority into the Harness.
- **Minimal orchestration and reviewer necessity:** do not require—and do not accept without demonstrated need—planning/think tools (unless displayed to users in the UI), context-reset sprints, reflection passes, memory stores, retries, rubric evaluators, step-level quality reviewers at or below lead tier, redundant filter/team-split specialists, or full-conversation handoffs unless an established obligation and demonstrated structural constraint require them. Keep written-policy safety, security, or permission reviewers in place at their boundary; flag a claimed safety reviewer whose design names no concrete policy.

## 2. Context Continuity, Control Boundaries, and Action Governance

A generated explanation, classification, recommendation, summary, or plan may itself be the promised consumer-visible result; do not invent an external side effect or execution chain when the required result is the output itself.

Connect and challenge only the links on which the claim depends:

- **Context provenance, stability, and capacity bounds:** check where decisive facts come from, how instructions and untrusted tool or document inputs stay structurally separated and prioritized, whether full-catalog/document injection fits context, latency, and token budgets, and whether designs that rewrite prompts, tools, models, or earlier history mid-session—or rely on periodic turn-cadence reminder re-injection—break caching, reasoning continuity, or stored-session resumption.
- **Compaction, state continuity, and lifecycle bounds:** verify what prevents untrusted content, context compaction, silent truncation, stale memory, or intermediate generated artifacts (plans, reflections, rubric scores) from dropping or overriding authoritative facts and unfinished context across turns, causing thrashing compaction near fixed request overhead, or breaking single compaction ownership, message/reasoning/tool-call pairing, repeatable startup/resume restoration, or in-flight child join bounds.
- **Model-visible resource signals vs. Runtime controls:** verify that the design separates signals the model should plan around (telling it compaction is active rather than exposing a remaining-context countdown; resumable task budgets when planning around cost or time) from independent Runtime hard caps (turns, timeouts, spend, and cross-loop delegation ceilings).
- **Action authority, completion semantics, and unknown effects:** when the model selects a tool or action, verify deterministic authority and input validation, policy-accurate guard denial wording, true completion paths that keep invocation, task identifier, acknowledgement, callback, or receipt distinct from verified completion, and safe clarification, refusal, recovery, or stop on timeout, partial completion, or unknown external effects.

## 3. Calibration, Observability, and Discriminating Validation

For each model-dependent pivotal claim, verify that the proposal specifies validation capable of separating the intended behavior from a plausible failure:

`design claim -> plausible wrong behavior -> discriminating scenario -> oracle and observation boundary -> evidence needed for the named decision`

- **Measured-knob discipline and observability:** when a pivotal claim or release/migration decision depends on effort, `max_tokens`, turn/time/spend caps, timeouts, task budgets, or compaction triggers—or when the design locks guessed values as final without a target-model measurement plan—treat those unmeasured choices as a `Decision-changing evidence gap` rather than arguing guessed numbers (on greenfield designs entering implementation, provisional starting values paired with a concrete measurement plan suffice). Where cost, latency, or convergence claims are pivotal, verify the design plans billing-class token accounting (uncached input, cache write, cache read, output), tool error rates, and distinct terminal-state tracking (`capped`, `timed out`, `truncated`, `empty reply`).
- **Matched validation rigor and offline probes:** match validation to the claim—static checks establish wiring and omissions; one controlled run proves only that scenario; a controlled contrast tests factor sensitivity; repeated runs over representative full-length tasks establish baseline variance and reliability rates; authoritative state or rendered output proves external effects or client presentation. When a pivotal mechanism depends on target-model decoding or compliance limits (such as empty-text termination, negative phrase bans, or inline markup), require a cheap offline probe on the target model before authorizing runtime machinery.
- **Ablation and anti-gaming discipline:** separate behavioral experiments from broad structural refactors, forbid relying on model self-report, and require adding the prevented failure mode before testing any guard removal. Audit evaluation fixtures for state isolation, valid inputs, tool-trace evidence, and anti-gaming checks (inspecting transcripts or perturbing fixed eval conditions), split deterministic hard invariants (100%) from probabilistic metrics, and evaluate total cost per completed task alongside quality.

Happy-path fluency, helpfulness ratings, or runs that converged only after human reminders cannot validate ambiguity handling, autonomous reliability, or safety invariants. Existing runtime evidence is required now only when the user's named decision cannot safely defer it.

Feed the result back into the core review's finding categories (`Established defect`, `Decision-changing evidence gap`, or `User-owned tradeoff`) with the concrete consequence and minimum contract, enforcement, or validation change required.
