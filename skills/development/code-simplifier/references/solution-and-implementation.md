# Solution and Implementation

## Reconstruct the solution

Start from current requirements. What simpler representation, algorithm
or execution path would you choose if designing this today?

Imagine removing a mechanism and routing callers directly to the
underlying capability. What would break? Which supporting work would
lose its purpose?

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
