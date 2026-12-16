# Implementation Quality

Read the resulting code as a maintainer unfamiliar with its development.
Identify what a reader must reconstruct, remember or coordinate to
understand and safely change it.

## Express behavior directly

Follow a meaningful decision from input to result. Consider how easily
a reader can explain the rule, its precedence and its effects, even
within a single function.

Use domain language and familiar project idioms. Choose representations
that make valid states and relationships apparent. Arrange control flow
and data flow so that readers can follow the operation without mentally
reconstructing intermediate state.

Judge indirection by the understanding it saves. Use comments to
preserve reasoning and constraints that the code cannot express.

## Reduce maintenance effort

Walk through a change grounded in actual usage, relevant history or
an agreed requirement. Locate the source that maintainers edit and
follow the work needed to make and verify the change.

Look for new obligations the simplification placed on maintainers.
Can a caller follow the interface as written and still break a guarantee?

Distinguish manually maintained knowledge from generated representations
and independent verification. Improve the source where the maintenance
work occurs.

## Improve verification and diagnosis

Consider a plausible incorrect implementation. Determine whether the
tests would detect it and whether a maintainer could locate the failure.

Keep tests with the responsibility they verify. Reuse established suites,
real entry points and contract-checked fixtures where suitable. Preserve
an independent basis for expected results.

When replacing or removing an assertion, identify a mistake it would
catch. If the guarantee still matters, verify that the resulting suite
would still catch that mistake. Retire checks tied only to obsolete
implementation details.
