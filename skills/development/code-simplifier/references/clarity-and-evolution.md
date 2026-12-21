# Clarity and Evolution

Read the candidate as a maintainer unfamiliar with its development.

## Express behavior directly

Follow a meaningful decision from input to result. Can a reader explain
the rule, its precedence and its effects, even within a single function?

Look for ways to express valid states and relationships through domain
language and familiar project idioms. Can readers follow control and
data flow without reconstructing intermediate state?

Judge indirection by the understanding it saves. Use comments to
preserve reasoning and constraints that the code cannot express.

## Rehearse a change

Return one change scenario grounded in usage, history or an agreed
requirement. Trace what a maintainer must discover, remember and update.
Distinguish knowledge maintained by hand from generated representations
and independent checks.

Imagine changing one component within its stated contract. What else
would silently break? Identify the hidden dependency and how to make
the change more local and predictable.

## Improve verification and diagnosis

Consider a plausible incorrect implementation. Would the tests detect
it and help a maintainer locate the failure? Which checks protect a
lasting guarantee and which depend only on the current implementation?

Keep tests with the responsibility they verify. Reuse established suites,
real entry points and contract-checked fixtures where suitable. Preserve
an independent basis for expected results.
