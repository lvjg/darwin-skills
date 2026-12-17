# Complete Design

A design is complete for the decision at hand when the reader can judge the approach and the people carrying it forward can do so without inventing its central strategy. A choice deserves detail when getting it wrong would change the outcome, invalidate another choice or force substantial rework.

## How the system produces the result

Use a case where plausible approaches lead to different outcomes or costs. Show how the system reaches its decision with the information available at the time. A local choice can silently rule out a valid result elsewhere. Explain which options must remain open until the relevant constraints are known. For a close call, identify the premise that would reverse the choice.

Where several inputs govern the same state or compete for a resource, explain how the owner resolves conflicts, what takes effect atomically and what other callers observe. Account for cases where no result is feasible. If no approach satisfies the hard requirements, identify the conflict and what the responsible owner would need to reconsider. Trace new stored facts and validation results to the consumers whose behavior they change.

Test a guarantee where and when it is owed. A service may be able to reply while still unsure whether a change took effect. That differs from a known result whose reply was lost. Tracking an attempt may support recovery without establishing the promised result. If a fallback weakens a guarantee, state exactly what is lost and leave that change to the contract owner.

A mechanism can meet its own limits while breaking an end-to-end promise. Retries can outlive deduplication, links can expire before use, and fan-out or large inputs can exhaust a shared budget. Use relevant bounds or measurements to show whether the combined path works, including consequential tail behavior. Explain what evidence could distinguish success from a plausible failure, especially when a structurally valid result could be wrong.

## How the design changes over time

When a boundary is consequential, follow a credible change through it. Identify where the underlying decision changes and which consumers must adapt. Repeating the same decision in several places creates a coordination cost. Multiple outputs derived from one authoritative decision may serve distinct needs.

Consider local adaptation before changing a shared contract. For a live replacement, account for how existing data and mixed versions behave through cutover. Explain how the responsible team will detect and recover from material failures, including when rollback ceases to be safe. Give temporary paths an owner and a removal condition.

## Writing for the decision

Background and goals, the overall solution and key design choices make a useful default outline. Organize the material around the problem when another form communicates it better. Readers should be able to follow the whole design, see why the important choices fit and understand any conditions on the recommendation.

Keep evidence and tradeoffs close to the choices they inform. Use examples, diagrams or precise technical detail where they clarify a difficult mechanism. Preserve existing revision records and document consequential changes across versions with verified facts, respecting the scope of a bounded edit.
