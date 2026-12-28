# Independent Improvements

Look across the candidate, including tests and supporting code.
Identify each independent burden and the smallest change that
removes it. Report the evidence even when the remedy is unclear.

## What still justifies this work?

Which state can be derived from authoritative facts? Who can enforce
each rule and make the necessary transitions atomic? Look for hidden
dependencies that force unrelated changes. Can internal contracts
be narrowed to what callers actually use? Require a contract or a
reachable, consequential failure to justify extra protection.

Check callers, persisted data and supported versions. Preserve public
contracts while external use is uncertain. What does the historical
implementation still provide that its replacement cannot? Check who
owns temporary support and whether its removal condition is met.

## Make behavior easy to read

Can a reader see valid states, precedence and effects without
reconstructing intermediate state? Consider simpler data structures,
existing operations or inlining steps that change together. Prefer
domain names and project idioms. Reserve comments for reasoning
the code cannot express.
