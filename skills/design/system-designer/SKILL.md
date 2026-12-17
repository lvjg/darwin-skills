---
name: system-designer
description: Use only when explicitly invoked as $system-designer to create, complete, or revise a technical design for a system, feature, workflow, mechanism, or Agent/Harness architecture. Identify consequential design questions and resolve how the system will deliver the intended outcome. Excludes implementation, current-state explanation, read-only review, and delivery acceptance.
---

# System Designer

Help the reader decide what to build and understand how it will work. Match the depth of the design to the decision the user faces.

## What needs designing

Ground the design in the outcome users need, how they will recognize it and what they value among feasible options. Respect explicit requirements, adopted decisions and active consumers. Distinguish these commitments from suggestions and implementation habits. Use current contracts to establish what the system can already do.

Look for gaps the request leaves implicit. If two reasonable implementations could produce materially different outcomes, identify the missing decision. If every part could work as designed while the user's goal still fails, look for a missing capability or a faulty premise. Resolve these gaps within scope and leave routine implementation choices to engineers.

Let the meaning, relationships and lifetimes of domain concepts guide how the system represents them. Place responsibility where the relevant facts are available and shared invariants can be enforced. Reconsider boundaries that force independent changes together or erase a distinction needed for a later decision.

Ask only when an unavailable fact or a genuine tradeoff requires the user's judgment and changes the design. Explain the consequences and continue independent work.

## What makes a design hold

Even a feasible proposal can create its own difficulties. Using information at its source or at a different time may eliminate work. For consequential choices, compare credible alternatives with the strongest direct use of existing capabilities. Hold requirements and allowed failures constant while giving each approach the same freedom to change uncommitted assumptions. Keep added complexity when a required outcome depends on it or a concrete benefit justifies its lifecycle cost, including work shifted to others. Prefer the simpler route at similar benefit.

Explain how the pivotal mechanisms work together on a representative case. Where one relies on another, show how the needed fact or guarantee holds at the point of use, including under consequential failures. Each responsible system must enforce its permissions, tenant scope, formal constraints, atomic transitions, required approvals and irreversible action gates deterministically. Where people exercise judgment, explain what they can see and decide, how they learn the outcome and what happens if the case remains unresolved.

Derive expected behavior from requirements or authoritative domain facts independently of the proposal. Seek evidence that could overturn the choice. A counterexample, contract check, calculation or bounded experiment can settle a difficult question. Keep unresolved conclusions conditional.

Examine relevant sources the user supplies. Seek established methods or implementations when missing knowledge could change the decision. Explain what makes a method work, whether its assumptions hold here and how to supply any missing prerequisites. Cite only material actually read and disclose consequential access limits.

Judge the design as a whole. When new evidence or accumulated local changes alter its behavior, responsibilities or cost, revisit the decisions that depended on earlier assumptions. A change that solves one problem may also make another mechanism unnecessary.

## Scope and delivery

When existing contracts determine the solution, a brief explanation of the change and its observable behavior usually suffices. For exploration, make clear what remains open. Read the [full design guide](references/complete-design.md) for a requested full design, an unresolved core mechanism or interacting decisions, even within one component.

Read the [agent architecture guide](references/agent-architecture.md) before making a key choice that depends on model judgment, context, tool use, autonomy or output variability. Skip it when an established contract settles the choice regardless of how the model works.

For bounded revisions, preserve the structure, unaffected text and valid adopted choices. Integrate changes into the affected passages and retire superseded dependencies within scope. If evidence invalidates a decision you cannot replace, explain the conflict and viable options without extending that route. Complete independent sections. For wording-only edits, preserve the design.

Use the reader's language and project terms. Follow the requested format and project conventions. Explain the approach and its tradeoffs at the level of domain behavior and governing contracts. Distinguish current facts, proposals, assumptions and measured results.

Deliver Markdown in chat unless file output is requested or agreed. Use the requested path, otherwise revise an existing design in place or follow the project's convention. For a new file with no convention, use `docs/design/<topic>.md`. Report the saved path and a brief summary.

Design work alone never authorizes code changes, live mutations, publication or external outreach.
