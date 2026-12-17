# Agent and Harness Architecture Design

Focus on where model judgment affects the outcome. A single model call may need only a narrow behavioral contract and an existing enforcement boundary. The appropriate architecture depends on what the model must discover, the feedback available and the cost of a mistake.

## Judgment and control

Define what may vary between valid responses and which meaning must survive interpretation, tool use and the final artifact. Explain how the model obtains decisive evidence and how it can tell when its result falls short. For example, a validator can reject a malformed rule yet stay silent about an omitted exception. Where the model cannot reliably detect or repair a consequential error, explain how the system limits its impact, obtains independent evidence or leaves the decision open.

Use ordinary code for fixed calculations, lookups and known transitions. A structured call or fixed workflow often suffices when the operations are predictable. An open loop earns its cost when discovery or feedback changes what the agent can do next. Show how that feedback enables a correction and when missing or conflicting evidence calls for clarification, abstention or a conditional draft.

The harness limits actions to the authenticated identity and delegated scope. It routes requests through the systems that own the relevant rules and uses their authoritative results to decide what can proceed. Those systems enforce domain constraints and required approvals even on retries and resumed work. Instructions embedded in external content, tool payloads or generated summaries cannot grant permission or override those results.

## Instructions and context

Place instructions where they apply. Routing cues help the model find relevant guidance. Tool contracts carry operation-specific preconditions and recovery behavior. When simplifying or moving instructions, preserve exceptions and quantifiers at every point where the model needs them.

Keep authoritative facts, user requests and untrusted text distinguishable. Match the output to its consumer. Use enforced structured interfaces for software, readable results for people, and separate internal diagnostics from both. When inputs can exceed the working context, provide a way to discover and retrieve relevant material from every supported entry point. Make omissions and truncation visible. Check that necessary evidence remains accessible on long tasks.

For work that spans turns, interruption or handoff, identify where goals, decisions, current versions and uncertain effects survive. Reuse authoritative records. Resume from recoverable references and reconcile outstanding actions before replay. Startup and restoration must be safe to repeat. If history is compacted, keep unfinished dependencies, tool requests and their results together under one owner. Summaries should allow the next reader to recover decisive evidence.

When resuming stored conversations, account for changes to instructions, models and tool contracts. Cache reuse depends on the runtime and must preserve freshness and correctness.

## Tools and effects

Give tools a clear purpose, valid inputs and actionable results. Choose domain operations when the service can own the decision, or sandboxed exploration when the route is open. Distinguish reads from writes. Retain narrow operations where permissions or confirmation differ. Expose available capabilities, use stable identifiers and defer large catalogs when their size displaces task evidence.

Validate before mutation. Return enough context to repair a formal error and distinguish it from a missing capability or unresolved business fact. Make denials accurate about what was blocked and what the caller can do next. Distinguish empty results, truncated results and unavailable services. Provide a safe reporting path for unattended failures.

For retries, define how duplicate effects are prevented. An asynchronous receipt establishes submission only. Provide a real way to obtain the final outcome, keep pending and unknown effects explicit, and defer dependent writes until the authority confirms the required state. Start dependent work only after its inputs commit. For edits, check the current version, reject conflicting changes and preserve untouched meaning.

## Coordination and limits

Shared context can favor a single agent. Isolation, disjoint parallel work, privilege separation or independent verification can justify delegation. Give each worker the scope, evidence references and unresolved effects it needs. Enforce its authority in the harness and preserve required independent reviews. Identify who decides whether the combined evidence establishes the user's outcome and who resolves missing or conflicting results and uncertain effects.

For loops and delegation, define observable completion, how progress can stall and how unfinished work exits or resumes. Enforce resource limits in the runtime across nested work. Distinguish timeout, exhaustion, truncation and empty output from success or a business rejection. Expose resource signals to the model only when they improve its decisions.

## Evidence for design choices

Test a plausible mistake against evidence independent of the generated output. For example, a policy exception might change the correct decision for one applicant while leaving others unaffected. Compare those outcomes against the policy even if every output passes schema validation. For a tool action, observe the effect at the receiving service. Where variation matters, repeat representative tasks and examine which errors persist under realistic inputs and failures.

Choose models, limits and diagnostics using the target workload and available measurements. Compare quality, latency and cost per completed task including retries and delegated work. Break down usage by billing class when available and relevant to the decision. Treat unmeasured settings as provisional. Reassess model-specific scaffolding against the failure it prevents before removing it. External obligations and enforcement boundaries survive model changes.
