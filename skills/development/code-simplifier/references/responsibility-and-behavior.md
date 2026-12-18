# Responsibility and Behavior

## Trace the obligations

Trace operations from actual entry points to observable effects,
including failure and partial completion. Where one mechanism serves
several purposes, determine which guarantees each caller relies on.

For compatibility, establish what active consumers, persisted data and
supported versions still require. Preserve a published contract while
external use remains uncertain. Identify how much of the implementation
it actually requires. For temporary support, identify the owner and
check whether the removal condition has been met.

## Establish the guarantees

Trace each guarantee to its source. Which paths receive it, and does
it still hold when relied upon? Require a binding obligation or reachable
failure to justify protection. Identify what each layer independently
prevents, especially across changes in trust, state or concurrency.

Follow failures to their final outcome. Determine who has enough
information to reject, recover or continue without concealing a
violated contract.

## Align responsibilities

Trace each fact to its authoritative source and identify who may change
it. Distinguish derived values from independently maintained state.

Give each shared decision one owner with the authority and means to
enforce it. Keep policies separate when authority, failure semantics
or execution order differ.

Place state transitions where their constraints can be enforced
atomically when required. Preserve isolation and lifecycle guarantees.

Narrow internal interfaces to the operations their callers need.
Where the owner can enforce a rule, avoid making callers coordinate
internal state or remember a sequence of steps.
