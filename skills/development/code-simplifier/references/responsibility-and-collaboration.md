# Responsibility and Collaboration

## Trace the operation

Follow decisions and state changes from actual entry points to
observable effects, including failure and partial completion.
Trace facts to their authoritative sources. Who may change them?
Does the component making each decision have the authority and
means to enforce it?

## Establish the guarantees

When a mechanism serves several purposes, identify what each consumer
relies on. Trace each guarantee to its source. Does it still hold on
every relevant path when used?

Require a binding obligation or reachable consequential failure to
justify protection. Identify what each layer independently prevents,
especially across changes in trust, state or concurrency.

Follow failures to their final outcome. Determine who has enough
information to reject, recover or continue without concealing a
violated contract.

## Align responsibilities

Which state must be independent and which can be derived? Could a
simpler representation rule out invalid states and avoid synchronization?

Give each shared decision one authoritative owner. Keep policies
separate when authority, failure semantics or execution order differ.

Place state transitions where their constraints can be enforced
atomically when required. Preserve isolation and lifecycle guarantees.

Which internal contracts could be narrowed to what callers need?
Which remaining coordination belongs with the owner?

## Establish compatibility obligations

Determine what active consumers, persisted data and supported versions
still require. Distinguish the published contract from its historical
implementation. Preserve the contract while external use is uncertain.
For temporary support, identify the owner and check whether the removal
condition has been met.
