# University Management System
## Advanced Databases â€“ Polyglot Persistence Capstone Project

A university management application demonstrating **PostgreSQL** as the primary relational database and **Neo4j** as a graph database.

The project manages students, professors, departments, courses, course assignments, enrollments, and grades. It combines relational data integrity and transaction management with graph-based relationship modeling and querying.

## Project information

| Item | Details |
|---|---|
| Course | Advanced Databases |
| Academic Year | 2026â€“2027 |
| Institution | UniversitÃ© Constantine 2 â€“ Abdelhamid Mehri |
| Instructor | Dr. Zakaria Benmounah |
| Authors | Hadil Bouzid, Draoui Rihab |
| Domain | University Management System |

## Objectives

- Design a relational database using PostgreSQL.
- Apply advanced SQL and PL/pgSQL features: functions, procedures, triggers, and views.
- Demonstrate roles, privileges, and Row-Level Security (RLS).
- Model university entities and relationships using Neo4j.
- Write and execute Cypher queries.
- Evaluate query performance using indexes and execution plans.
- Demonstrate polyglot persistence with complementary database technologies.

## Technologies

| Technology | Purpose |
|---|---|
| PostgreSQL / PL/pgSQL | Relational storage, transactions, advanced SQL |
| Neo4j / Cypher | Graph modeling and traversal |
| Docker | Database environment |
| SQL | Relational schema and data operations |

## Repository structure

```text
University-Management-System/
â”œâ”€â”€ README.md
â”œâ”€â”€ Project_CheckList.md
â”œâ”€â”€ docker-compose.yml       # optional Citus profile
â”œâ”€â”€ citus/
â”‚   â”œâ”€â”€ README.md
â”‚   â””â”€â”€ sql/
â”‚       â”œâ”€â”€ 00_register_workers.sql
â”‚       â”œâ”€â”€ 01_prepare_data.sql
â”‚       â””â”€â”€ 02_compare_performance.sql
â”œâ”€â”€ postgres/
â”‚   â”œâ”€â”€ 01_schema.sql
â”‚   â”œâ”€â”€ 02_seed_data.sql
â”‚   â”œâ”€â”€ 03_advanced_features.sql
â”‚   â”œâ”€â”€ 04_security.sql
â”‚   â”œâ”€â”€ 05_performance.sql
â”‚   â””â”€â”€ 06_scale_to_500mb.sql   # optional size/scalability experiment
â”œâ”€â”€ neo4j/
â”‚   â”œâ”€â”€ 01_constraints.cypher
â”‚   â”œâ”€â”€ 02_nodes.cypher
â”‚   â”œâ”€â”€ 03_relationships.cypher
â”‚   â””â”€â”€ 04_queries.cypher
â”œâ”€â”€ report/
â”‚   â””â”€â”€ final_report.md
â”œâ”€â”€ presentation/
â”‚   â””â”€â”€ presentation.md
â””â”€â”€ screenshots/
```

## PostgreSQL implementation

The relational database contains seven main tables: `departments`, `students`, `professors`, `courses`, `course_assignments`, `enrollments`, and `grades`.

The initial sample dataset contains 4 departments, 6 students, 4 professors, 6 courses, 6 course assignments, 10 enrollments, and 10 grades for academic year `2026-2027`.

Advanced features:
- Composite type `contact_info` and array attribute `courses.topics TEXT[]`.
- Functions `calculate_student_average()` and `check_student_pass()`.
- Stored procedure `register_student()`.
- Trigger to update the grade `updated_at` timestamp.
- View `student_course_details` and materialized view `student_academic_summary`.
- Roles `university_admin`, `professor_user`, and `student_user`, with demonstration RLS policies on the students table.

**Security limitation:** the session-setting approach for student identification is for demonstration. A production system needs trusted authentication and additional policies for related tables.

## Neo4j implementation

The graph contains 6 Student nodes, 4 Professor nodes, and 6 Course nodes, with three uniqueness constraints. Project relationships:

| Relationship | Meaning | Count |
|---|---|---:|
| `ENROLLED_IN` | Students enrolled in courses | 10 |
| `TEACHES` | Professors teaching courses | 6 |
| `PREREQUISITE_OF` | Course prerequisites | 3 |
| **Total** | | **19** |

Six Cypher queries demonstrate relationship exploration, aggregation, and prerequisite traversal.

## Performance experiment

An `enrollment_events` table with 100,000 records was used to examine B-tree, GIN, and composite B-tree indexes with `EXPLAIN ANALYZE`. The measured date-filter query changed from **5.960 ms to 1.783 ms** (about 70.1% lower in this test). Before-index timings for the other two queries were not captured, so no improvement percentage is claimed for them.

### Optional PostgreSQL size/scalability experiment

The required performance baseline remains the 100,000-row experiment above. To demonstrate a larger PostgreSQL database, run `postgres/06_scale_to_500mb.sql` only after scripts 01â€“05. It appends synthetic enrollment audit events in batches until the current database reaches at least 500 MiB, then runs `ANALYZE` and reports the resulting size and row count. It is separate from the baseline benchmark and is safe to rerun after the target has been reached. The script must be run against the intended project database.

**Recorded scale-up result (15 December 2026):** the clean PostgreSQL test database `ums_clean` grew from 32 MB to 501.58 MB (displayed by PostgreSQL as 502 MB). The script appended synthetic audit/event records gradually in 5,000-row batches. At completion, `enrollment_events` contained 930,000 rows and occupied approximately 493 MB including its indexes. An intermediate checkpoint was 252.17 MB. These are synthetic audit events, not real student records. This optional size experiment is distinct from the 100,000-row baseline used for the index benchmark. Neo4j is intentionally left at its natural graph size; no artificial padding is added.

## Independent clean-environment validation

On 2 December 2026, all database scripts were rerun from scratch in separate Docker containers without modifying the original development containers.

**PostgreSQL 18.6 clean test**
- All five baseline SQL scripts executed successfully in order.
- Seed data counts matched the expected dataset: 4 departments, 6 students, 4 professors, 6 courses, 6 course assignments, 10 enrollments, and 10 grades.
- Advanced functions, trigger, procedure, view, and materialized view were created successfully.
- All three application roles and all three student-table RLS policies were verified.
- The performance script inserted 100,000 events and created the date B-tree, tags GIN, and composite student/year/date indexes.
- Clean-test execution times (single run): Q1 date filter 8.692 ms before and 0.460 ms after indexing; Q2 tags containment 19.991 ms before and 0.785 ms after; Q3 student/year 16.958 ms before and 0.074 ms after. These are separate clean-test measurements and should not be confused with the earlier lab measurements reported below.

**Neo4j 5 clean test**
- All four Cypher scripts executed successfully in order.
- Verified 3 uniqueness constraints: `student_id`, `professor_id`, and `course_id`.
- Verified 16 nodes (6 Student, 4 Professor, 6 Course) and 19 relationships (10 `ENROLLED_IN`, 6 `TEACHES`, 3 `PREREQUISITE_OF`).
- All six Cypher query examples returned results successfully.

These clean tests confirm that the repository's database scripts can initialize and populate fresh PostgreSQL and Neo4j environments. The test containers were isolated from the original development databases.

## Setup and execution

Prerequisites: Docker Desktop, PostgreSQL, Neo4j, `psql`, and Neo4j Browser.

Run the PostgreSQL baseline scripts in order on a clean project database:

```text
postgres/01_schema.sql
postgres/02_seed_data.sql
postgres/03_advanced_features.sql
postgres/04_security.sql
postgres/05_performance.sql
```

From `psql`, use `\\i path/to/file.sql` for each script. The performance script creates and populates 100,000 rows; do not rerun it on an already populated database. Do not rerun the seed script on an already populated database.

For the optional 500 MiB scale-up experiment, run `postgres/06_scale_to_500mb.sql` against the intended database after scripts 01–05. It appends synthetic audit events in 5,000-row batches and does not delete or rebuild existing records. In the recorded clean test, the database grew from 32 MB to 501.58 MB (502 MB displayed), with 930,000 total `enrollment_events` rows. The original index benchmark remains the separate 100,000-row experiment.

Open [Neo4j Browser](http://localhost:7474), select database `neo4j`, and run the Cypher files in this order: `01_constraints.cypher`, `02_nodes.cypher`, `03_relationships.cypher`, and `04_queries.cypher`.

The core PostgreSQL and Neo4j lab environments retain their existing setup instructions. The optional Citus bonus has an isolated Docker Compose profile with one coordinator and two workers; see [Citus Bonus](citus/README.md).

## Team contributions

| Member | Responsibilities |
|---|---|
| Hadil Bouzid | PostgreSQL schema, advanced SQL, functions, procedure, trigger, views, security, performance |
| Draoui Rihab | Neo4j graph model, constraints, nodes, relationships, Cypher queries |

## Documentation and evidence

- [Final report](report/final_report.md)
- [Presentation outline and speaker/demo guide](presentation/presentation.md)
- [Screenshots and test evidence](screenshots/)
- [Detailed project checklist](Project_CheckList.md)

## References

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Neo4j Cypher Manual](https://neo4j.com/docs/cypher-manual/current/)
- Advanced Databases Course Materials and Polyglot Persistence Capstone Project Specification, 2026â€“2027.


## Optional Citus bonus

The optional Citus experiment is provided as an isolated environment. It uses the official `citusdata/citus:15.0.0-pg18` image, one coordinator, two workers, and the required `citus` Compose profile.

Start it from the repository root with:

```powershell
docker compose --profile citus up -d
```

Follow [citus/README.md](citus/README.md) to verify workers, create the matching 100,000-row local/distributed workloads, and run the EXPLAIN comparison. The cluster was validated with two active workers and 32 shards. Measured single-run execution times were Q1: 0.236 ms local vs 17.324 ms distributed, and Q2: 3.110 ms local vs 80.060 ms distributed. The distributed setup worked, but coordination and fan-out overhead outweighed parallelism for this 100,000-row workload. See [measured benchmark details](citus/benchmark_results.md). The regular PostgreSQL database and original `enrollment_events` table are unchanged.
