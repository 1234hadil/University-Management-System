# Citus benchmark results

**Run date:** 15 December 2026  
**Environment:** Docker Compose, Citus 15.0.0, PostgreSQL 18.7, one coordinator and two workers  
**Dataset:** 100,000 matching synthetic rows in each table; 32 hash shards on `student_id`; replication factor 1.

## Cluster and data validation

- Coordinator: healthy.
- Workers: `citus-worker-1` and `citus-worker-2`, both healthy and registered.
- `citus_bonus_single`: 100,000 rows.
- `citus_bonus_distributed`: 100,000 rows.
- Distributed shards: 32.

## Execution-time comparison

| Query | Local PostgreSQL table | Citus distributed table | Distributed plan |
|---|---:|---:|---|
| Q1 — student/year/date filter | 0.236 ms | 17.324 ms | 1 task; shard pruning |
| Q2 — date-range aggregation | 3.110 ms | 80.060 ms | 32 tasks; cross-shard fan-out |

The distributed Q1 plan sent the task to `citus-worker-1`. Its worker-side plan reported 0.133 ms, while the end-to-end Citus execution reported 17.324 ms. Q2 used 32 tasks; the displayed worker task reported 1.288 ms, while the end-to-end distributed execution reported 80.060 ms.

## Interpretation and limitations

Citus worked correctly: the distributed table was created, populated, sharded, indexed, and queried across the registered workers. However, it was slower than the coordinator-local table for both tested queries at this dataset size. The coordinator's dispatch, network, and result-aggregation overhead outweighed the benefit of parallel execution. Q1 demonstrated shard pruning; Q2 demonstrated fan-out across 32 shards.

These are single-run measurements from one local Docker environment, not universal performance guarantees. A repeated benchmark and a larger workload would be needed to characterize scaling. Do not claim a Citus speedup from these results.

## Reproduction

From the repository root, after starting the Citus profile and preparing the tables:

```cmd
docker compose --profile citus exec -T citus-coordinator psql -U postgres -d ums_citus_bonus -v ON_ERROR_STOP=1 -f /scripts/02_compare_performance.sql > citus\\benchmark_output.txt 2>&1
type citus\\benchmark_output.txt
```
