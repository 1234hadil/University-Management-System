# Optional Citus Bonus

This folder implements the optional distributed PostgreSQL experiment without changing the project's regular PostgreSQL database or the Neo4j setup.

## Architecture

- **Citus image:** `citusdata/citus:15.0.0-pg18` (Citus 15.0.0 on PostgreSQL 18).
- **Cluster:** one coordinator and two worker containers.
- **Database:** `ums_citus_bonus`, isolated from the regular project database.
- **Host port:** `55432` (the regular PostgreSQL port 5432 is not reused).
- **Distribution:** hash sharding on `student_id`, with 32 shards and replication factor 1.
- **Workload:** two equivalent tables with 100,000 deterministic synthetic events each.

The local comparison table is stored only on the coordinator. The distributed comparison table is sharded over the two workers. Both have the same schema, primary key, data, and query indexes.

## Why a separate table and composite primary key?

The project's original `enrollment_events` table has a primary key on `event_id` alone. Citus requires a distributed table's primary key and unique constraints to include its distribution column. The bonus therefore uses a separate table with `PRIMARY KEY (student_id, event_id)` and distributes it by `student_id`. The original table and its constraints are left untouched.

The bonus dataset uses synthetic student/course identifiers and intentionally has no foreign keys to the six-row classroom seed tables. This keeps the performance test self-contained and avoids implying that synthetic events are real enrollments.

## 1. Start the cluster

Prerequisite: Docker Desktop running with Docker Compose v2.

From the repository root in PowerShell:

```powershell
$env:CITUS_POSTGRES_PASSWORD = "choose-a-local-password"
docker compose --profile citus up -d
docker compose --profile citus ps
```

The required command is `docker compose --profile citus up -d`. The coordinator waits until both workers are healthy. On first initialization, `00_register_workers.sql` sets the coordinator hostname and registers both workers.

The password above is for a local classroom environment only. Do not commit a real password or a `.env` file.

## 2. Verify the cluster

```powershell
docker compose --profile citus exec citus-coordinator psql -U postgres -d ums_citus_bonus -c "SELECT version(), citus_version();"
docker compose --profile citus exec citus-coordinator psql -U postgres -d ums_citus_bonus -c "SELECT * FROM citus_get_active_worker_nodes();"
```

Expected topology: two active workers. The PostgreSQL server version should show major version 18.

## 3. Create the comparison workload

Run once after the containers are healthy:

```powershell
docker compose --profile citus exec -T citus-coordinator psql -U postgres -d ums_citus_bonus -v ON_ERROR_STOP=1 -f /scripts/01_prepare_data.sql
```

The script creates:
- `citus_bonus_single`: a regular PostgreSQL table stored on the coordinator.
- `citus_bonus_distributed`: a Citus table hash-distributed by `student_id`.

Both tables receive 100,000 matching synthetic event rows and equivalent B-tree, GIN, and composite B-tree indexes. Running this preparation script again drops and recreates **only these two bonus tables** in `ums_citus_bonus`.

## 4. Run the benchmark

```powershell
docker compose --profile citus exec -T citus-coordinator psql -U postgres -d ums_citus_bonus -v ON_ERROR_STOP=1 -f /scripts/02_compare_performance.sql | Tee-Object -FilePath .\citus\benchmark_output.txt
```

The script runs the same two queries against both tables using `EXPLAIN (ANALYZE, BUFFERS, VERBOSE)`:

1. **Q1 — Student-scoped query:** filters on `student_id`, the distribution key. Citus can prune to the relevant shard.
2. **Q2 — Date-range aggregation:** does not filter on `student_id`, so the distributed query fans out across the shards.

Record the `Execution Time` shown in each plan. Also inspect the distributed plan for Citus worker/task details. Run the comparison more than once if you want to reduce cache effects, and report the run-selection method.

## 5. Results table

Do not fill this table with assumed results. Add the actual timings from `citus/benchmark_output.txt` after running the commands on the target machine.

| Query | Single-node coordinator | Distributed (2 workers) | Observation |
|---|---:|---:|---|
| Q1 — student-scoped | Pending local run | Pending local run | Distribution-key pruning |
| Q2 — date aggregation | Pending local run | Pending local run | Cross-shard fan-out |

A distributed query is not guaranteed to be faster on a small 100,000-row dataset. Network, task scheduling, and coordinator overhead can outweigh parallel execution. A slowdown is still a valid experimental result and should be explained rather than hidden.

## 6. Stop the bonus environment

```powershell
docker compose --profile citus down
```

This stops the containers and preserves their named volumes. To completely reset **only this Citus bonus environment** and delete its three Citus volumes:

```powershell
docker compose --profile citus down -v
```

Do not run the volume-removal command when you need to keep the benchmark database or its results.

## Files

- `../docker-compose.yml` — isolated Compose profile.
- `sql/00_register_workers.sql` — one-time worker registration.
- `sql/01_prepare_data.sql` — schema, data generation, sharding, and indexes.
- `sql/02_compare_performance.sql` — comparable single-node/distributed execution plans.

## References

- [Citus Docker images](https://github.com/citusdata/docker)
- [Citus 15.0.0 release and PostgreSQL compatibility](https://learn.microsoft.com/en-us/postgresql/citus/help-support?view=citus-15)
- [Citus distributed-table DDL and key constraints](https://learn.microsoft.com/en-us/postgresql/citus/reference-ddl?view=citus-14)
- [Citus utility functions: adding workers and coordinator host](https://docs.citusdata.com/en/stable/develop/api_udf.html)
