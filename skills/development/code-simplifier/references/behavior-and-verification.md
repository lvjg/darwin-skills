# Behavior and Verification

Give concrete inputs and observable outcomes the main agent can reuse.
Distinguish current behavior from requirements. Code, comments and
tests can share an outdated assumption.

## Trace the guarantee

Follow real entry points through failure and partial completion.
What else can a call reject or change? Check upstream guarantees
on each path at the point of use. What does each layer independently
prevent across trust, state and concurrency boundaries? Trace who
can reject, recover or continue.

## Preserve the evidence

Which mistake would one case catch that a similar case misses?
Trace the distinguishing input or sequence to the observation that
exposes it, even when return values match.

What could still fail undetected? Propose the smallest check that
exposes and locates the failure at the point of effect. Derive
expectations independently of the implementation. Prefer the
owning suite, real entry points and contract-checked fixtures.
