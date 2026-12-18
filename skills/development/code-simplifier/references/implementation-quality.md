# Implementation Quality

Read the result as a maintainer unfamiliar with its development.

## Express behavior directly

Follow a meaningful decision from input to result. Can a reader explain
the rule, its precedence and its effects, even within a single function?

Use domain language and familiar project idioms. Make valid states and
relationships apparent. Arrange control and data flow so readers can
follow the operation without reconstructing intermediate state.

Judge indirection by the understanding it saves. Use comments to
preserve reasoning and constraints that the code cannot express.

## Rehearse a change

Choose a plausible change grounded in actual usage, history or an
agreed requirement. Compare the work to make and verify it before
and after simplification. Distinguish knowledge maintained by hand
from generated representations and independent checks.

What must a maintainer now know or update elsewhere? Try changing
one component within its stated contract. If another component breaks,
make the hidden dependency explicit or eliminate it.

## Improve verification and diagnosis

Consider a plausible incorrect implementation. Would the tests detect
it and help a maintainer locate the failure?

Keep tests with the responsibility they verify. Reuse established suites,
real entry points and contract-checked fixtures where suitable. Preserve
an independent basis for expected results.

When replacing or removing an assertion, identify a mistake it would
catch. If the guarantee still matters, verify that the resulting suite
would still catch that mistake. Retire checks tied only to obsolete
implementation details.
