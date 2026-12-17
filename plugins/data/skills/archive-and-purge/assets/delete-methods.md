# Delete methods

Pick the method per unit (skill `archive-and-purge`, step 3). The rows by product are reference, not rules: each was read in the tool's official documentation on 2026-12-05; check the version you use, and prefer the stack's own skill. «Not verified» marks what the page did not state.

## Table (reference by product)

| Method | Fits when | Skips | Batching and locking |
|---|---|---|---|
| **EF Core `ExecuteDelete`** | Expired rows selectable by a filter; no entity needs to be loaded | Change tracker (a tracked copy stays stale); `SaveChanges` concurrency control; no implicit transaction, so each call commits on its own; one table per call; relational providers only. Cascades: those of the database foreign keys; ORM cascade behavior not verified | One round trip per call and no batching of calls: loop with a keyset filter and open a transaction explicitly to group calls. Returns the rows affected |
| **Hibernate / JPA bulk HQL `DELETE`** | Same, in a JPA stack | One entity in `FROM`, no joins (subqueries allowed in `WHERE`); one bulk operation can run several statements (joined inheritance). Persistence context, ORM cascades, lifecycle callbacks and second-level cache: **not verified** (the page read does not say) | `executeUpdate()` returns affected entities, not necessarily rows. Batch with a keyset filter; flush and clear the session if entities were loaded |
| **Django `QuerySet.delete`** | Small or medium sets; model rules (`on_delete`) must hold | Model `delete()` is not called. Emulates cascades in Python (`on_delete`) and sends `pre_delete` / `post_delete` for every object; with `DB_*` actions the database cascades and no signals are sent. Fast path (no object loaded) only with no cascades and no signal receivers. Not allowed on a sliced queryset | For batches, filter by key ranges, not slices. Transactions: not covered by the page |
| **Prisma `deleteMany`** | Filter-based delete in a Prisma stack | Referential actions are enforced by database foreign keys, or by Prisma Client if `relationMode = "prisma"` (then no database constraints exist). How `deleteMany` interacts with them: not verified | Optional `limit` caps the rows per call; it is described as running in a transaction. Returns the count. Use a keyset filter for stable batches |
| **Raw SQL batched, SQL Server** | Large tables, a fixed unit, the engine is known | Triggers still fire; fails whole if one row violates a constraint or trigger. ORM events and change tracking not involved | `DELETE TOP (n)` picks rows in no order: for chronological order use a subselect with `ORDER BY` on a key. Fully logged. Row locks held to the end of the transaction; keep batches short and outside long transactions. A heap may keep empty pages (`TABLOCK` or rebuild) |
| **Raw SQL batched, PostgreSQL** | Same, in PostgreSQL | No `LIMIT` on `DELETE`; triggers and `ON DELETE` actions fire; rows to delete in child tables if inheritance is used (`ONLY` avoids it) | Batch with a CTE that selects `ctid` with `FOR UPDATE` and `LIMIT`, then deletes by `ctid`; repeat until 0 rows. Deleted rows stay as dead tuples until vacuum |
| **Drop or detach a partition** | Data partitioned by the retention key (usually time); the unit is a whole partition | No per-row work, so no per-row deletes happen (trigger and foreign key behavior: not verified; test it) | PostgreSQL: `DROP TABLE` or `DETACH PARTITION` take an exclusive lock on the parent; `DETACH ... CONCURRENTLY` takes a lighter lock (restrictions in the `ALTER TABLE` reference). Detach keeps the data as a table you can archive. Avoids the vacuum cost of a bulk delete |
| **SQL Server partition truncate or switch** | Same, in SQL Server | `TRUNCATE ... WITH (PARTITIONS (...))` needs aligned table and indexes (SQL Server 2016+). Switching a partition out to an archive table is named by the page as an option; its prerequisites were **not verified** | Truncate locks the table (schema lock) and logs only page deallocations; space may free later |
| **`TRUNCATE`** | The whole table must go, not an expired subset | Row-delete triggers do not fire (PostgreSQL fires `ON TRUNCATE` triggers). SQL Server: not allowed on a table referenced by a foreign key, in an indexed view, in replication or system-versioned; resets identity. PostgreSQL: fails if other tables reference it, `CASCADE` truncates them too; resets sequences only with `RESTART IDENTITY`; not MVCC-safe | PostgreSQL takes an `ACCESS EXCLUSIVE` lock: use `DELETE` if concurrent access is needed. Rollback works inside a transaction in both |
| **Soft delete** (flag or timestamp) | Restore must be instant, or other systems read the rows; not for freeing space or meeting an erasure duty | The row, its indexes and storage stay; every read must filter it out (a missed query leaks deleted data) | It is an update, not a delete: it does not reduce volume. Combine with a later purge. No single official source: it is a pattern; Hibernate documents a soft delete mapping (`@SoftDelete`, section seen in the guide's contents, not read) |

## When to choose

1. The whole table or whole partitions expire: truncate or detach/drop a partition. It is the cheapest, and the lock is the cost.
2. A filtered subset, large: raw SQL in batches, with a keyset filter, the transaction per batch and pauses between batches.
3. A modest subset where model rules, events or ORM cascades must run: the ORM's per-entity path, in batches.
4. Needs to be undone quickly: soft delete first, purge after the agreed delay.

Whichever you choose, the unit, order and verification follow skill `archive-and-purge`; recovery from interruptions, skill `resilience-recovery`.

## Sources

- EF Core `ExecuteUpdate` and `ExecuteDelete`: https://learn.microsoft.com/en-us/ef/core/saving/execute-insert-update-delete
- Hibernate 5.2 user guide, batching (bulk HQL/JPQL `UPDATE` and `DELETE`): https://docs.hibernate.org/orm/5.2/userguide/html_single/chapters/batch/Batching.html. The 6.6 batching page was not reachable (404) and the 6.6 single-page guide was read only in part; confirm for your version.
- Hibernate 6.6 user guide (soft delete mapping, 3.12, in its contents): https://docs.hibernate.org/orm/6.6/userguide/html_single/Hibernate_User_Guide.html
- Django `QuerySet.delete()`: https://docs.djangoproject.com/en/stable/ref/models/querysets/#delete
- Prisma Client `deleteMany`: https://www.prisma.io/docs/orm/reference/prisma-client-reference#deletemany
- Prisma referential actions: https://www.prisma.io/docs/orm/prisma-schema/data-model/relations/referential-actions
- SQL Server `DELETE`: https://learn.microsoft.com/en-us/sql/t-sql/statements/delete-transact-sql
- SQL Server `TRUNCATE TABLE`: https://learn.microsoft.com/en-us/sql/t-sql/statements/truncate-table-transact-sql
- SQL Server partitioned tables and indexes: https://learn.microsoft.com/en-us/sql/relational-databases/partitions/partitioned-tables-and-indexes
- PostgreSQL `DELETE`: https://www.postgresql.org/docs/current/sql-delete.html
- PostgreSQL `TRUNCATE`: https://www.postgresql.org/docs/current/sql-truncate.html
- PostgreSQL partitioning (drop and detach): https://www.postgresql.org/docs/current/ddl-partitioning.html
