# Agents, Models and Evaluation

## Authority and capabilities

Trace identity, permissions, tenant boundaries, schemas, state transitions, sandbox limits and approval requirements to deterministic enforcement before effects. Use harness-authenticated identity. Prompt guidance may complement enforcement but cannot supply it. Verify that untrusted inputs and tool results cannot gain instruction authority, cause unvalidated actions or expose protected data.

Compare active tool schemas, descriptions and co-loaded instructions with actual capabilities. Check for ambiguous selection, stale options, missing recovery information and promises of unavailable approval or notification. Verify that recipients can distinguish ordinary results from partial, empty, truncated, failed or rate-limited responses without seeing unrelated internal data.

## Execution and recovery

Follow a tool request through validation, execution, acknowledgement and confirmed effect. Trace unknown outcomes through retry or recovery without assuming a timeout means nothing happened. Check that invalid calls are recoverable and cancellation preserves required cleanup and durability.

Where loops or delegation are involved, trace code-enforced bounds through retries and child tasks. Distinguish completion from exhaustion, interruption and empty model replies. Check that children start after prerequisite state commits, auxiliary calls cannot corrupt the main loop, and repeated hooks or resume cannot duplicate effects or overwrite work.

For history, memory or compaction changes, trace message authority, constraints, permissions, unresolved work and tool call/result pairing through truncation, retry and resume. Check that pruning leaves enough room for fixed request overhead and cannot resurrect discarded state or orphan pending work. Verify provider-specific history, reasoning and cache assumptions against the active configuration.

## Choices and claims

Identify where judgment is needed. Compare deterministic computation and native provider capabilities with extra model calls, parsers or retries. For orchestration, identify the independent evidence, isolation or capability each pass contributes. Compare quality, cost and data exposure with a simpler path that preserves safety and permission checks. Model tier alone cannot establish redundancy.

Match evidence to the claim. For tuning, latency or cost claims, check relevant limits, failure rates and billing classes. For comparative claims, check representative outcomes against baseline variability. Include retries and delegated work when comparing cost per completed task.

When reviewing evaluations, check that inputs and grading criteria are isolated, the judge accepts equivalent solutions and the evidence distinguishes real outcomes from self-report, intermediate steps or human intervention. Test whether important failures, including those covered by a removed guard, would still be detected.
