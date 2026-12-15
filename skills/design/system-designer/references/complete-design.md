# Complete Design

## Check the interactions that could change the decision

Use the relevant checks below to test the design. They need no separate sections in the deliverable.

- **Conflicting inputs or constraints.** Define how representations combine, which source takes precedence, when to reject conflicts, and what takes effect atomically. Explain how to allocate scarce resources and handle infeasible requests. Reject designs that violate hard requirements. If none qualify, explore other approaches or revisit constraints with their owners.
- **End-to-end budgets.** Check synchronous fan-out and timeouts against the response deadline, retry windows against deduplication retention, expiry against actual consumption time, and input scale against payload, memory, or context limits. Consider tail behavior and work shifted to other systems or people.
- **A case that distinguishes the options.** Trace an input on which plausible strategies diverge, using only the information available at each decision. Show where a choice changes the outcome or cost. For a close call, identify the assumption that would reverse it.
- **Cross-boundary dependencies.** Identify the runtime consumer of each new stored or validated construct. Check whether local adaptation can preserve an external contract. For a replacement, account for old and new producers, consumers, and stored data during transition.
- **Uncertain premises.** Use bounded calculations, contract checks, or local probes where they could settle the choice. Keep dependent conclusions conditional when evidence is missing. Structural validity alone cannot establish domain correctness.

## Present the design

Use this default outline within the requested scope. Localize headings. Open with the chosen approach, intended outcome, and any condition that could change the decision.

Present the three core sections first in this order.

1. **Background and Goals** — Explain the starting situation, problem or opportunity, observable success criteria, constraints, and explicit scope boundaries. Highlight changes from current behavior that matter to the decision.
2. **Overall Solution** — A reader stopping here should understand why the approach fits and how it works. In connected prose, follow a representative input through the available choices, how constraints narrow them, how the system decides or escalates, and what the recipient sees and can do. Point to the key designs for pivotal decisions. For multiple stages or modules, close with their responsibilities and shared contracts. A diagram may supplement the explanation.
3. **Key Designs** — Give each consequential mechanism its own subsection. Explain how the rule produces its result, why it wins over the strongest viable alternative, and the implications for contracts, dependents, and failure handling. Include relevant source adaptations. Use worked examples, calculations, tables, schemas, or pseudocode to make difficult reasoning verifiable. Check worked examples against the proposed rules.

Place each recommendation and its tradeoffs with the decision it informs. Include the sections below in order when they serve a distinct reader need. Omit recaps that only repeat earlier material.

- **Validation and Acceptance** — For nontrivial validation, specify discriminating checks for risky assumptions, failure and recovery, and domain fidelity. Separate completed checks from planned ones.
- **Rollout, Migration, and Operations** — For live replacement, state or contract evolution, uncertain external effects, or operational risk, cover applicable coexistence and cutover steps, rollback limits, forward recovery, reconciliation, essential signals, and capacity guardrails. Name the owner and removal condition of any temporary path.
- **Risks and Open Decisions** — Identify remaining risks, affected branches, and the evidence or authorized decision needed to proceed.
- **Revision History** — Preserve existing records and placement. For cross-version revisions outside bounded edits, record what changed, why, and which contracts or mechanisms are affected. Use only verified metadata. Omit on first drafts and chat replies unless requested or required by convention.
- **Appendix** — Place bulky supporting material last, such as complete wire schemas, DSL examples, prompt or tool templates, exhaustive checks, or a source index.
