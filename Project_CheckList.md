# Project completion checklist

Status updated: 15 December 2026.

## Completed and validated
- [x] PostgreSQL relational schema, constraints, sample data, advanced SQL features, roles, and RLS.
- [x] Neo4j graph model, constraints, nodes, relationships, and six Cypher queries.
- [x] PostgreSQL performance experiment with 100,000 baseline events.
- [x] Three representative queries run with `EXPLAIN (ANALYZE, BUFFERS)` before and after indexing.
- [x] B-tree index on `event_date`, GIN index on `tags`, and composite B-tree index on `(student_id, academic_year, event_date DESC)`.
- [x] Before/after execution-time table and index trade-off discussion documented in `report/final_report.md`.
- [x] Independent clean-environment rebuilds documented for PostgreSQL 18.6 and Neo4j 5.
- [x] Optional PostgreSQL scale-up experiment reached 501.58 MB with 930,000 synthetic event rows; this is separate from the 100,000-row benchmark.
- [x] 12-slide presentation outline and Markdown report are present in the repository.
- [x] PostgreSQL ER diagram and screenshot evidence are present in the repository.
- [x] Citus bonus implementation files added on `feature/citus-bonus`: isolated Compose profile, coordinator, two workers, worker-registration SQL, 100,000-row comparison workload, and EXPLAIN benchmark scripts.
- [x] Citus experiment preserves the original `enrollment_events` table and uses a separate composite primary key that includes the distribution key.

## Pending before final submission
- [x] Run `docker compose --profile citus up -d` on the target Docker Desktop environment; coordinator and both workers became healthy.
- [x] Execute `citus/sql/01_prepare_data.sql`; verified 100,000 rows in each comparison table and 32 distributed shards.
- [x] Execute `citus/sql/02_compare_performance.sql`; captured real EXPLAIN plans and timings for Q1 and Q2.
- [x] Record measured Citus results and interpretation in `citus/README.md`, `citus/benchmark_results.md`, and `report/final_report.md`.
- [x] Generate and review the final PDF report; verified 8 pages with the PostgreSQL, Neo4j, performance, scale-up, and Citus sections.
- [x] Generate and review the final PowerPoint file; verified 12 slides including measured Citus results.
- [ ] Commit the generated PDF and PowerPoint binaries to the repository (the files are provided separately as final submission downloads).
- [ ] Run the instructor's exact clean-start commands from the supplied course environment and record the result.
- [ ] Confirm individual-work permission with the instructor, only if required by the course specification.

## Citus design notes
- Citus is isolated in database `ums_citus_bonus` and exposed on host port `55433`; the core PostgreSQL database and its port are not changed.
- The benchmark compares a regular coordinator-local table with a distributed table inside the same Citus 15.0.0 / PostgreSQL 18 cluster. It is a controlled educational comparison, not a claim that distributed execution must be faster.
- Q1 filters on `student_id`, the distribution key. Q2 omits that key and demonstrates cross-shard fan-out.
- Citus requires a distributed table's primary key and unique constraints to include the distribution column. The bonus uses `PRIMARY KEY (student_id, event_id)`; the original project's event table remains unchanged.
- Measured single-run timings: Q1 0.236 ms local vs 17.324 ms distributed; Q2 3.110 ms local vs 80.060 ms distributed. The distributed implementation was validated, but the small workload was slower due to coordination and fan-out overhead. See `citus/benchmark_results.md`.

## Performance notes
The required PostgreSQL performance baseline is the 100,000-row `enrollment_events` experiment. The separate scale-up script appends synthetic audit/event rows and reached 930,000 total rows and a 501.58 MB database in the recorded test. These datasets and measurements must not be mixed.

## Reproducibility limitation
The core PostgreSQL and Neo4j scripts retain their existing lab setup instructions. The optional Citus bonus now has its own isolated Compose profile and reproducible SQL workload under `citus/`.

## Submission note
The Citus comparison has been executed and measured. The final PDF (8 pages) and PowerPoint (12 slides) have been generated and reviewed; repository binary upload remains a separate pending step.
