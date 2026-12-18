---
name: diagnose-bug
description: Find the cause of a bug without fixing it, with a command that reproduces it. For slowness, audit-performance. Use when scope-change classifies a BUG with unknown cause or a diagnosis is requested.
---

# Diagnose bug

The question: **what is the proven cause of this failure?** The diagnosis is delivered; the fix belongs to `implement-task`.

Method adapted from `diagnosing-bugs` in [mattpocock/skills](https://github.com/mattpocock/skills) (MIT).

## Steps

1. **Build the red.** Load the skills in `## Skills` of `.cazul/project.md` whose `When` covers the bug's area. Before reading code to theorize, get a command that reproduces the exact symptom that was reported. In order of preference: a test at the interface that reaches the bug, an HTTP request, a CLI with a fixture, a replay of a captured payload, a minimal harness. It must run, be deterministic and fast, and run without a human. If it is intermittent, raise the reproduction rate until it can be debugged. If it cannot be reproduced, stop, say what you tried and ask for access to the environment, a captured artifact (log, HAR, payload) or permission to instrument.
2. **Confirm and narrow.** Make sure it is the reported failure and not a neighbor. Remove inputs, data and steps one at a time, until every remaining element is necessary for the red.
3. **Hypotheses.** If the red and the code already show the cause, prove it with the red and say which alternatives you discarded and with what. If not (when the code to read spans several components, delegate that reading to the researcher, skill `delegate-work`, «Research»; probes stay with you), write 3 to 5, ordered, each with its prediction («if the cause is X, changing Y makes it go away»), and show them to the human before testing them; if there is no answer, continue in your order. The red and the first probe go in separate runs.
4. **Instrument.** One probe per prediction, one variable at a time. Debugger first; otherwise, temporary logs at the boundaries with a unique marker (`[DEBUG-a4f2]`) so they can be removed with a search at the end.
5. **Close the diagnosis.** Confirmed cause, what each hypothesis or alternative ruled out, the red command with its output, and the interface for the regression test. If there is no interface that reproduces the real pattern of the bug, that is the finding. Leave the command, its output and the reproduction test code in the plan's `log.md` or `bug-analysis.md` (skill `workflow-conventions`), or in the chat if the risk is low. Go back to `scope-change` to scope the fix.
6. **Clean up.** Remove the probes and disposable harnesses with a grep for the marker; `git status` must end up the same as at the start. The test or the red command stays for `implement-task`, which rewrites the test as its first red.

## Constraints

- Do not fix the bug: the fix goes through `implement-task` with the authorized scope.
- Only temporary, labeled changes; no dependencies, configuration or shared data without permission.
- Hide secrets in everything you show (`<REDACTED>`).
