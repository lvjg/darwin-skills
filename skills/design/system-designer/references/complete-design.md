# Complete Design

Use these checks to develop the solution. Choose the relevant ones by the decisions at stake. Keep the analysis separate from the document structure.

## Develop the strategy

Model the domain's actors or objects, relevant state, governing transformations or invariants, and open premises in whatever form clarifies them (narrative, flow, state relation, or dependency graph) without assuming a new module, schema, or store. Test the model on a representative case. If it cannot explain the target outcome, current difficulty, and shaping constraints, correct the model or verify the missing fact before committing downstream, and mark conclusions that depend on unresolved premises.

## Locate pivotal choices

Outline how the end-to-end result is produced and isolate the **pivotal choices**: difficult transformations, scarce-resource or conflict arbitrations, and cross-part interactions that materially affect behavior, quality, or lifecycle cost. Pivotal choices need not match module boundaries; keep routine parameters subordinate.

Order work by dependency and blast radius. Resolve premises and choices that could invalidate the overall direction before detailing dependents, revising the direction as evidence emerges. Give a local design enough surrounding context to fix its inputs, effects, and adjacent contracts without redesigning unrelated components.

For each pivotal mechanism, show how inputs become results. Explain how the relevant facts are represented, how decisions are made, and what happens when constraints conflict or the goal is infeasible. Identify the runtime consumer of each newly stored or validated construct. A list of owners or interfaces leaves the strategy unresolved.

## Test the design

- **Weigh tradeoffs and sensitivity**: Compare viable options under equal constraints and equal freedom to change non-obligatory parts. Discard options that violate hard requirements; if none works, widen the candidate space or revisit constraints rather than picking the least broken option. Judge viable choices by concrete benefit, workload and tail-error shape (not averages alone), reversibility, and lifecycle cost across users, builders, operators, and maintainers. Prefer the simpler option at similar benefit, and state the condition that would flip a close call without inventing numeric scores.
- **Close ownership, failure, and end-to-end budgets**: Trace execution from trigger through available information, decisions, and effects to the visible outcome. Keep each rule, state transition, and effect at the single boundary owning its invariant, reuse existing capabilities where they satisfy an obligation, and try local boundary adaptation before changing an external owner's contract. At the boundaries in scope, check what could change the design:
  - multi-input or multi-representation precedence, combination, conflict rejection, and atomic effective outcome;
  - which object a state change targets, which conditions must hold atomically with the write, and what competing callers observe;
  - state lifecycle, non-retryable failure, retry, and recovery from **uncertain external effects** (timeouts, lost responses, or restarts after a side effect may have committed);
  - **end-to-end budgets**: response SLA vs. synchronous downstream timeouts and fan-out, retry windows vs. deduplication/idempotency TTLs, token or signed-URL expiry vs. consumption time, and input scale vs. payload, memory, or context limits.
  If composition merely relocates delay, polling, data loss, contention, or manual cleanup, revise the design.
- **Point-in-time witness falsification**: Stress-test the design from the standpoint of actual users, dependencies, failure modes, and maintainers rather than a fixed role checklist. Trace a **discriminating case**—scarce-resource contention, colliding hard constraints, concurrent same-revision writes, timeout/restart with uncertain effects, or ambiguous updates—using **only information available at each step**, supplying any missing strategy or reframing instead of stacking patches.
- **Bounded verification and open premises**: Check uncertain claims with bounded calculations, contract checks, or in-scope local probes (formal validity alone never proves domain fidelity). Re-verify only parts touched by revisions, and keep unresolved premises explicitly conditional rather than parked behind a named owner.

## Present the design

Use this outline for a full design at the requested scope. Follow a user-specified structure or project template first. Localize headings to the reader's language. Open with the chosen approach, target outcome, and any condition that could change the decision.

Present the three core sections first in this exact order:

1. **Background and Goals**: Starting situation (state starting conditions on greenfield work; technology preference alone is never a need), core problem or opportunity, target outcome and observable completion criteria, shaping constraints, explicit **non-goals / scope boundaries**, and decision-relevant current-vs-proposed differences.
2. **Overall Solution**: Explain the operating idea and why it fits. A reader who stops here should understand how the solution gets from a representative input to a usable result. In connected prose, show how the available information shapes the options, how constraints rule options out, how the system chooses or escalates, and what the recipient sees and can do. A diagram can supplement this explanation.
   - Point to the key designs for pivotal decisions. Identify contracts relied on or changed, dependent updates, and the impact of missing prerequisites.
   - For multi-module or staged designs, close with a brief summary of responsibilities and shared contracts.
3. **Key Designs**: Explain each consequential mechanism in its own subsection. Put detailed worked examples, calculations, tables, schemas and pseudocode here when they help readers verify the strategy. Check examples before relying on their conclusions elsewhere.
   - Cover the operational rule, state, contracts, and recovery from failures or uncertain effects that change behavior.
   - Give the rationale, strongest viable alternative, tradeoffs, relevant source adaptations, and what could reverse the choice. Settle routine details without manufacturing comparisons.

Finish after the key designs unless the reader needs additional information to act. Keep each risk or tradeoff next to the decision it affects. Use the following sections in this relative order only for distinct remaining material. Refer back to the relevant design instead of recapping it.

- **Validation and Acceptance** *(include when nontrivial)*: Discriminating checks, calculations, bounded probes, or behavioral evals covering risky assumptions, boundary/failure recovery, and domain fidelity vs. structural validity. Separate verified facts from proposed checks.
- **Rollout, Migration, and Operations** *(include only for live replacement, state/contract evolution, uncertain external effects, or ongoing operational risk; omit on stateless greenfield local designs)*: Coexistence or cutover order, rollback boundary or forward recovery past irreversible steps, **explicit owner and removal condition** for any temporary compatibility or migration path, and essential signals, reconciliation hooks, or cost/capacity guardrails.
- **Risks and Open Decisions** *(include only when unresolved premises, external contract gates, or residual risks affect next steps)*: Open item, dependent design branch, and the evidence or owner decision that settles it.
- **Revision History** *(for cross-version document iterations or when established/requested; omit on initial drafts and chat replies unless requested)*: Preserve existing records and placement. Log concise cross-version entries (outside bounded passage edits) with verified metadata covering what changed, why, and affected mechanisms or contracts—never inventing versions, dates, authors, or approvals, and never substituting changelog notes for updating the main text.
- **Appendix** *(optional — always last, after Revision History when both appear)*: External/wire schemas, complete DSL/config examples, verbatim prompt or tool templates, exhaustive state/check matrices, or read-source indexes needed for completeness without cluttering *Overall Solution* or *Key Designs*.
