---
name: archive-and-purge
description: Design, implement and test archiving, purging and restoring of old data in transactional tables. It never authorizes a delete. Use when old rows must be moved out or removed in bulk.
---

# Archive and purge

The rules are stack-agnostic; the stack's own skill says which API implements each. The [method table](assets/delete-methods.md) is the one exception: its rows are reference by product, read on the date it states, not rules. Deleting data is **Critical** by default: an error loses data for good (skill `workflow-conventions`, risk).

## Steps

1. **Inventory the aggregate** before designing any statement. List what the delete touches and what it skips:
   - root, children, heavy content (JSON, blobs, files outside the database), self-referencing hierarchies, polymorphic references, lookup tables;
   - indexes, triggers, `ON DELETE` actions and cascades, and ORM-level cascades (they can differ from the database ones). A database cascade on a table that grows is a finding: the delete behavior is a decision (skill `domain-modeling-conventions`, step 3);
   - who else writes these tables.

   Deleting the header does not keep the rest. Write the result as an **entity map**: table, parent, relation, delete action (database / ORM / none), heavy content, owner. Then define the **units** processed:

   | Relation between the tables | Unit | Execution |
   |---|---|---|
   | Children of a root by foreign key (order → lines → shipments) | One aggregate: they go together | Same transaction, leaves to root |
   | Independent: no key, nobody needs them together (logs, snapshots) | Each table | May run on its own |
   | Referenced by ID, no foreign key | Decide with the human | If one cannot be orphaned, it is an aggregate |

   A child may be purged before its parent; the parent never before its children, unless a cascade is agreed (skill `domain-modeling-conventions`, step 3).
2. **Agree on the policy** with the human. None of this is inferred (skill `coordinator`, «Interview»):

   | Topic | Question |
   |---|---|
   | Unit | What is archived or deleted whole? Who depends on it? |
   | Eligibility | Which states are archivable, which block? Legal hold or pending support? |
   | Retention | How long in transactional, how long in history? Counted from which date? |
   | Cutoff | UTC or business zone? `<` or `<=`? The scheduler's zone is not the data's |
   | Restore | Needed? Collisions, outdated lookups, jobs that run again? |
   | Partial history | A copy already exists but is incomplete or different: reject, reconcile or complete? |
   | Topology | One instance or several? Restart after accepting a command? |
   | Volume | Aggregates, children and bytes; available window; CPU, transaction log and backup limits |

   The two retentions do not add up: a skipped run or an omission lengthens the life of the data.
3. **Choose the delete method** per unit with the [method table](assets/delete-methods.md): what each tool skips (cascades, triggers, ORM events, change tracking), its locking and its batching limits. Confirm with the tool's official documentation for the installed version.
4. **Propose** with skill `scope-change`: a plan with criteria for preservation, eligibility, selective purge, failures, concurrency and security. An ADR if storage, durability or coordination across instances is decided. Until approved: no writes, DDL, migrations or purges.
5. **Select in batches.** A batch is a number of **aggregates**, not rows. Measure the size (skill `benchmark-performance`); do not copy one.
   - **Archive:** keyset with a watermark: filter by cutoff and `id > last selected id`, order by id, take the batch size. Advance to the highest *selected* ID even if the whole batch was skipped.
   - **Purge:** ask again for the first expired ones in each batch; never an offset, it skips rows as they are deleted. If there are candidates but none was deleted, stop: it is a loop.
   - Fix the cutoff at the start of the run. Omissions: a count by reason and a bounded sample, not every ID in memory.
6. **One transaction per batch** (if the storage allows it):
   1. Check eligibility, protected against concurrent changes under the agreed isolation.
   2. Open the transaction.
   3. Copy in foreign-key order, with parameterized statements.
   4. Rebuild hierarchies that need a second pass.
   5. Verify the copy (step 7).
   6. Delete the source, leaves to root.
   7. Commit. On any error, roll back the batch and stop per the policy.

   Pauses outside the transaction. Pass the cancellation signal to queries, commands and waits. A bulk delete that runs outside the ORM's unit of work may commit on its own (step 3): open the transaction explicitly. If history and source live in different stores there is no atomicity: agree on a protocol, retries and reconciliation (skill `resilience-recovery`).
7. **Verify the copy** with a chosen and tested guarantee:

   | Level | Checks | Does not guarantee |
   |---|---|---|
   | Header IDs | They exist | The rest of the aggregate |
   | Child IDs | The keys are there | Equal columns or no extras |
   | Counts per table | Same numbers | That each row is associated correctly |
   | Deterministic comparison | Chosen columns and relations | The excluded fields |

8. **Coordinate the run.** Schedule, scope per run, cancellation and health: skill `background-jobs-conventions`. Rerun, owner and half-done batches: skill `resilience-recovery`. What is specific to deleting data:
   - Archive, purge and restore exclude each other; that does not exclude the business's other writers.
   - A manual trigger: access control and audit as in skill `background-jobs-conventions`, step 8; here, also the run ID in the response and the log. «Accepted» is not «finished».
   - Units one after another by default: they share locks, log and CPU. In parallel only with measurement; archive and purge of the same unit never at once.
   - Configuration, validated at startup: `BatchSize > 0`, valid retention, cron and zone. Define whether `Enabled` also turns off manual runs. One section per operation with its units, and the table lists no tables:

     | Setting | Per | Notes |
     |---|---|---|
     | `Enabled`, `Cron`, `TimeZone` | operation | Defined in `background-jobs-conventions` |
     | `RetentionDays` | unit | Counted from the date agreed in step 2 |
     | `BatchSize`, `DelayBetweenBatches`, `CommandTimeout` | unit | Measured, never copied from another project |

   - Logs and alerts at every stage (skill `logging-conventions`); a failing alert does not hide the original error.
9. **Test** with skill `testing-conventions`. End to end against the **real engine** (the same product as production) in a disposable database; a mock does not prove SQL, locks or cascades.

   | What | Cases |
   |---|---|
   | Cutoff | Before, exactly equal and after; time zone |
   | Aggregate | All children, hierarchies, heavy content, foreign keys |
   | Eligibility | Each archivable and each blocking state |
   | Transaction | Failure in copy, verification or delete rolls back only that batch |
   | Rerun | No duplicates or deletes after an interruption |
   | Purge | Only expired; authorized cascades; bounded orphans |
   | No progress | Candidates with no deletes ends, does not loop |
   | Concurrency | Simultaneous jobs, business writers, several instances |
   | Configuration | `BatchSize` 0 or negative, invalid cron or zone |
   | Cancellation | During pause, query and batch; no dangling transaction |
   | Restore | Collisions, lookups, second restore, archive again |

## False guarantees

- A bulk delete that bypasses the ORM does not group several statements in a transaction and does not run the ORM's cascades or events.
- `INSERT … SELECT … WHERE NOT EXISTS` avoids duplicating a key; it does not ensure the existing copy is equal or complete.
- A process-local lock or an in-memory queue does not protect or survive across processes (skill `background-jobs-conventions`, step 4).

## Tools

The official documentation of the real engine, ORM and provider, in the installed version (skill `coordinator`, «Tools»). The sources for each method are cited in the [method table](assets/delete-methods.md).

## Constraints

- Designing or approving this does not authorize running it (skill `verify-running-app`, step 4): each destructive run against an external or production database needs specific permission.
- Do not keep deleting after a failed verification to «complete» the run.
- Do not copy retentions, batch sizes, cron or states from another project.
- Do not add retries or compensating deletes that were not agreed.
