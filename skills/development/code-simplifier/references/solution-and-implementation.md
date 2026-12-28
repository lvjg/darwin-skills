# Solution and Implementation

## Reconstruct the solution

Sketch a direct path from inputs to required effects. Which design
choice creates work across several stages? Consider a simpler
representation, algorithm or direct call to an existing capability.
If you removed the original mechanism, what else could go? What would break?

When two paths coexist after a replacement, identify what the old
implementation still contributes. Could the simpler path provide it?

## Discover existing capabilities

Investigate how the project and its technology stack already handle
the work that remains. Inspect established implementations and relevant
language, framework and dependency capabilities. Consider mature external
solutions when they could eliminate substantial custom machinery.

Verify the applicable version, configuration, defaults and failure
semantics against primary evidence. Determine what the capability can
reliably provide and what the application must still decide.

## Compare the alternatives

Hold behavioral and operational constraints constant, including
intentional upstream parity and required differences. Weigh the work
eliminated against integration, dependency, runtime and upgrade costs.
A small local implementation may remain preferable.
