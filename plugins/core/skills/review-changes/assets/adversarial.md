# Adversarial review

Orchestrator procedure when `adversarial_review` is on and the plan's implementation is finished. The question it answers: do the tests cover what can happen in production, or are they "toy" tests? It complements the normal review; it does not replace it.

## Steps

1. **Launch two attackers** (role `Review`, skill `delegate-work`): two new executors, each with fresh context and unable to see the other's work. They read the change of the whole plan (full commit range, tests included) and run nothing.
2. **Each attacker's assignment:** the question above, the scope (plan and commit range) and these categories as a guide, without being limited to them.

   | Category | Example of what to look for |
   |---|---|
   | Real data and edges | Empty values, nulls, volumes, unicode, dates and time zones |
   | Dependency or network errors | Timeouts, partial responses, failures midway |
   | Concurrency | Two requests at once on the same data |
   | Idempotency and retries | Repeating the operation or the message |
   | Hostile input and security | Tampered data, permissions, injection |
   | Migrations and compatibility | Old data, mixed versions |

   For cuts and recovery, they apply the recovery rules (interruptions, unknown results, repeats). They look for real scenarios that break the change and that the tests do not catch; they give no opinion on style.
3. **Finding format** (`A01…`, consecutive across both attackers; the orchestrator merges duplicates):

   | ID | Scenario | Why the tests do not catch it | Test that would catch it | Confidence | Severity |
   |---|---|---|---|---|---|
   | A01 | Two simultaneous charges for the same order deduct stock twice | The charge tests run serially with an in-memory double | Integration test with two concurrent charges: final stock = initial stock − 1 | medium | high |

   Confidence and severity (high, medium or low) are defined in the skill `workflow-conventions`.
4. **Judge** (another new executor, read-only). It receives the findings and the commit range.
   - Never one of the attackers or the implementer; the same model is fine (skill `delegate-work`, step 3).
   - Marks each finding `probable` or `discarded`, reading the code and using read-only commands. The terms and states are in the skill `workflow-conventions`.
   - Returns the verdict in a table, with the evidence that backs it:

     | ID | Attacker | Verdict | Evidence (file:line or read-only command) | Severity |
     |---|---|---|---|---|
     | A01 | 1 | `probable` | `billing/charge.go:84`: reads and deducts stock with no lock or version | high |

   - Declares a provisional winner: the attacker with the most `probable` findings weighted by severity (high 3, medium 2, low 1), not by count: rewarding count inflates findings. The final winner comes from the `confirmed` findings (step 6), with the same weighting.
5. **Human choice:** show the `probable` findings with the judge's verdict and ask in the chat which ones to fix before passing them to the implementer. With no answer, none is fixed.
6. **To the implementer:** each chosen finding goes as a red test first (skill `implement-task`, «Chosen adversarial finding»). What only shows with the app running goes to a check in the running app, with the human's permission.
7. **Record:** in `review.md`, section «Adversarial review» of the review template (skill `workflow-conventions`); if the plan already records its reviews in `log.md`, there. It carries: findings, the judge's verdict, the human's choice and the final state of each.

## Constraints

- The attackers and the judge do not edit files, run the app or the tests, or make commits.
- The findings are not review blockers: the human decides them.
