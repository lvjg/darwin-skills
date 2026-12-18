# Solution and Reuse

## Reconstruct the solution

Start from current requirements. What simpler representation, algorithm
or execution path would you choose if designing this today?

Imagine removing a mechanism and routing callers directly to the
underlying capability. What would break? Which supporting work would
lose its purpose?

Where a new approach has replaced an earlier one, compare the two paths
against the same outcomes. Identify any remaining contribution unique
to the old path and whether the simpler solution can provide it.

## Discover existing capabilities

Investigate how the project and its technology stack already handle
the work that remains. Inspect established implementations and relevant
language, framework and dependency capabilities. Consider mature external
solutions when they could eliminate substantial custom machinery.

Verify the applicable version, configuration, defaults and failure
semantics against primary evidence. Determine what the capability can
reliably provide and what the application must still decide.

## Compare the alternatives

Consider direct use of the capability while preserving required
differences and intentional upstream parity. Weigh the work eliminated
against integration, dependency, runtime and upgrade costs. A small
local implementation may remain preferable.
