# Architecture and Design Decisions

## Follow the design into the code

Reconstruct the implemented responsibilities, dependency directions, data model and control flow. For each binding decision, locate the code that enforces it. Check whether a caller or adapter took over business rules, state transitions or authority checks from their designated owner. Look for omitted failure paths and implementation details that escaped their intended boundary.

For a pinned port, check surprising behavior against the specified upstream version, protocol and compatibility ledger. Identify intentional differences and the exact parity claim any missing source prevents you from verifying.

## Test the design against the implementation

Use call paths, types, transaction boundaries and dependency guarantees to challenge the design's premises. For example, determine whether a dependency can promise the effect a caller reports at the moment it returns.

When authority is split, dependencies cycle or workarounds accumulate, identify which decision or guarantee is affected. Distinguish code that departs from a workable decision from a decision that the actual system cannot support. Where the approach was left open, evaluate whether the chosen owner can enforce the required invariant.
