# Implementation Quality

## What work is necessary?

Identify the responsibility each mechanism serves. For added abstractions, state, dependencies, configuration or compatibility paths, ask what would break if callers used the existing owner directly. Check actual consumers, public commitments, stored data and isolation guarantees.

Look for maintained capabilities in the repository, framework and installed dependencies. Compare inputs, limits, locking and execution order, results, failure policies, runtime compatibility and operating cost. Check whether a fallback or defensive check handles a real failure at its owner or conceals a broken invariant. Trace limits and overrides to the guarantee, measurement or dependency default they affect.

## How clearly is it organized?

Follow a real decision from input to effect, including a consequential failure. Can a reader locate the rule and understand it from the names, data and control flow? Watch for hidden mutation, repeated conversions or layers that force readers to reconstruct the sequence.

Check what the model and API express and what callers must remember. Trace contradictory states, positional arguments and implicit ordering to actual use. Credit guarantees already supplied by trusted boundaries. Check whether the owning tests can isolate the decision and whether diagnostics reveal what failed and what took effect.

Keep one rule together where it changes for one reason. Preserve genuine differences in authority, failure handling and lifecycle. An effective boundary hides details or limits the impact of change.

## What does the change cost?

Walk through a maintenance task grounded in actual usage, history or an agreed change. Compare the base and candidate. Locate the authored source, the decisions people must repeat, and the checks needed to confirm the result. Distinguish human coordination from generated outputs and independent verification. When history is unavailable, limit attribution to what the supplied change establishes.

Test a simpler arrangement against the same requirements. Preserve ordering, compatibility, recovery and operational guarantees. Account for work removed, retained or shifted to callers, tooling, migrations and tests. Explain how often the extra work occurs or what a mistake would cost. Length and unfamiliar syntax alone tell you little about that burden.
