# Verification and Evidence

## What did the check exercise?

Match each material claim to the exact revision or working copy, command, configuration, selected bindings and assertions. Check for excluded files, weakened compiler or lint settings, skipped paths, missing awaits and timing dependencies. Distinguish executing code from checking its types.

Trace suppressions, casts, placeholder branches, fixture-specific behavior, silent defaults and swallowed failures to the real contract. Determine whether they hide a violation, skip a required effect or report false success.

## Would the check catch a broken implementation?

Locate the owning suite and the checks that govern delivery. Identify a concrete violation each decisive assertion should detect. Look for copied implementation formulas, unverified snapshots, assertions limited to call counts or shapes, and tests that exercise only their own scaffolding. A required failing check can block delivery even when its expectation needs correction.

For hand-built state or substitutes, identify which real steps were bypassed. Compare type bindings, schema, nullability, errors and timing with the producer. A substitute can isolate a decision or trigger a fault. Check what the remaining tests establish at the real boundary.

For failure and recovery, confirm that the fault was armed and reached. Verify final state, missing or duplicate effects and the result visible to the caller.
