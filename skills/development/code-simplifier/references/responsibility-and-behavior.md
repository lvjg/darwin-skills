# Responsibility and Behavior

Determine who should own each decision, state and guarantee, and
what other code can safely rely on.

## Trace the behavior

Follow meaningful operations from actual entry points to observable
effects. Include consequential failures and partial completion.

Identify who owns the relevant facts, has authority to change them
and can enforce the required constraints. Compare that ownership with
where the implementation makes decisions and coordinates effects.

Where callers must understand internal state or execution sequences,
determine whether that knowledge belongs behind the boundary.

## Establish the guarantees

Trace uncertainty to its source. Determine where each guarantee is
established, which paths receive it and whether it remains valid
when relied upon.

Require a binding obligation or reachable failure to justify protective
behavior. When several layers protect the same condition, identify what
each independently prevents.

Consider whether an authoritative boundary or a better state model
could establish the guarantee once. Preserve necessary protection
against changes in trust, state or concurrent execution.

Follow failure handling to its final outcome. Determine who has enough
information to reject, recover or continue without concealing a
violated contract.

## Align responsibilities

Give a shared decision one authoritative definition while preserving
required entry points. Keep independent policies separate, including
differences in authority, failure semantics and execution order.

Place state transitions and their constraints where they can be
enforced atomically when required. Preserve isolation and lifecycle
guarantees across affected paths.

Trace compatibility obligations to actual consumers, persisted data
and supported versions. Temporary compatibility needs an owner and
a removal condition. Retire it when its obligations have ended.
