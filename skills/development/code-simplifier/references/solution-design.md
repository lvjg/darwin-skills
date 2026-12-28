# Solution Design

Trace the required outcome across entry points and consumers.
Give the main agent an implementable design. Show the control flow,
who makes each decision and what work disappears.

## Eliminate work

Sketch the direct path from inputs to required effects. If callers
used the underlying capability directly, what else could go?
What would break?
Separate the effects of multipurpose mechanisms. Given upstream
guarantees, which effects still need an implementation, and when?
Look for a representation, algorithm or direct call that eliminates
whole stages.

Consider project, language and framework capabilities, including
mature libraries for substantial custom work. Verify relevant versions,
configuration, defaults and failure semantics against primary evidence.
Preserve required upstream parity and local differences. Compare
integration, runtime and upgrade costs with a direct local solution.

## Choose what belongs together

Look for the same decision expressed in different forms. When a
rule changes, what must maintainers remember to update together?
Use examples grounded in usage, history or requirements. Can one
owner enforce the rule so all its effects follow automatically?
Keep independent policies separate. Localize differences in authority,
failure handling or execution order to the parts that require them.
