# Integration and Lifecycle

## Trace both ends

Search beyond the diff for production registration, configuration, producers, consumers and exhaustive switches. Confirm that changed handlers, tools, helpers and build artifacts reach active entrypoints.

Compare schemas and runtime behavior across adapters, decoders and callers. Check variants, limits, nullability, return values and error semantics. Follow a valid write through the next read, especially where a downstream rejection could follow a committed effect.

## Check other routes and versions

Trace paired operations such as allocate and release or create and clean up through errors, early returns and cancellation. Check sibling routes such as batch, replay, webhooks and administration for lost authorization, tenant isolation, boundary conditions or retry guarantees.

For replacements, verify active callers reach the new path. Identify any remaining dependency on the old path, who owns it and when it can be retired. For applicable upgrade and rollback paths, check historical data with new readers, new writes with supported old readers, and published schemas against runtime validators.
