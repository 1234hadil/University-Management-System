# University Management System
## Polyglot Persistence Capstone Project

**Course:** Advanced Databases  
**Academic year:** 2026–2027  
**Institution:** Université Constantine 2 – Abdelhamid Mehri  
**Authors:** Hadil Bouzid, Draoui Rihab  
**Instructor:** Dr. Zakaria Benmounah

---

## Abstract

This project designs and implements a University Management System using a polyglot persistence approach. PostgreSQL is the primary relational database and stores structured university data, including departments, students, professors, courses, teaching assignments, enrollments, and grades. Neo4j provides a graph representation for relationship-oriented operations such as course enrollment, professor teaching assignments, and prerequisite traversal.

The PostgreSQL implementation demonstrates relational integrity, a composite data type, an array column, PL/pgSQL functions, a trigger, a stored procedure, views, a materialized view, database roles, and Row-Level Security (RLS). A capacity-aware registration procedure uses row-level locking to coordinate concurrent registration attempts. The baseline performance experiment uses 100,000 generated event records to evaluate B-tree and GIN indexes. A separate optional scale-up experiment increased a clean test database from 32 MB to 501.58 MB using synthetic audit events.

The observed execution plans after indexing show that PostgreSQL uses the appropriate indexes for the tested access patterns. The experiment illustrates how database indexes and data models can be selected according to workload requirements rather than forcing every operation into a single storage model.

## 1. Introduction

University information systems manage several related entities. Students belong to departments, professors belong to departments, courses are offered by departments, professors teach courses, students enroll in courses, and grades are assigned to enrollments.

A relational database is suitable for authoritative records because it provides structured schemas, constraints, and transactions. However, some questions focus on traversing relationships, such as finding prerequisite chains or exploring connections between students and courses. A graph database can represent these relationships directly.

The project therefore uses polyglot persistence: PostgreSQL handles the transactional relational core, while Neo4j handles a graph-oriented representation of selected university relationships.

### 1.1 Objectives

- Design a normalized relational schema.
- Enforce data integrity using keys and constraints.
- Implement procedural database logic.
- Demonstrate a capacity-aware registration operation.
- Apply database roles and Row-Level Security.
- Represent connected university entities in Neo4j.
- Evaluate PostgreSQL query performance before and after indexing.

## 2. Application Domain and Requirements

The application domain is university course administration. The main operations include maintaining departments, registering students and professors, defining courses, assigning professors to courses, enrolling students, and recording grades.

The relational design contains seven principal tables:

1. `departments`
2. `students`
3. `professors`
4. `courses`
5. `course_assignments`
6. `enrollments`
7. `grades`

The design includes one-to-many relationships from departments to students, professors, and courses. The `course_assignments` table resolves the many-to-many relationship between professors and courses. The `enrollments` table resolves the many-to-many relationship between students and courses. Grades are associated with enrollments.

## 3. PostgreSQL Relational Design

### 3.0 Entity-Relationship Diagram

The diagram summarizes the seven core PostgreSQL entities and their principal relationships. The standalone source is available in [docs/er_diagram.md](../docs/er_diagram.md).

```mermaid
flowchart TD
    D["departments"]
    S["students"]
    P["professors"]
    C["courses"]
    CA["course_assignments"]
    E["enrollments"]
    G["grades"]
    D -->|"1 to many"| S
    D -->|"1 to many"| P
    D -->|"1 to many"| C
    P -->|"1 to many"| CA
    C -->|"1 to many"| CA
    S -->|"1 to many"| E
    C -->|"1 to many"| E
    E -->|"1 to many"| G
```

## 4. PL/pgSQL and Database Programming

### 4.1 Student Average Function

`calculate_student_average(student_id)` calculates the average of final grades belonging to a student. It joins enrollments with grades and filters for final-grade records.

### 4.2 Pass/Fail Function

`check_student_pass(enrollment_id)` retrieves the final grade for an enrollment. It returns `No final grade` if no final grade exists, `Passed` for a score of at least 10, and `Failed` otherwise.

### 4.3 Grade Timestamp Trigger

The `grades` table contains an `updated_at` column. A `BEFORE UPDATE` trigger invokes `update_grade_timestamp()` and assigns the current timestamp to the modified row. This maintains a record of the most recent grade update.

The trigger was tested by updating a grade and verifying that its `updated_at` value changed. The test value was subsequently restored.

### 4.4 Capacity-Aware Registration Procedure

The `register_student` procedure registers a student in a course for a specified academic year. It first selects the course capacity using `FOR UPDATE`, then counts active enrollments for that course and academic year. If the capacity has been reached, it raises an exception. Otherwise, it inserts the enrollment.

#### Concurrency and Anomaly Prevention

Without synchronization, two concurrent transactions could both count the same number of existing enrollments, both observe one remaining seat, and both insert a new enrollment. This check-then-insert race could cause the course capacity to be exceeded.

The procedure locks the course row before counting active enrollments. Calls that register students in the same course must wait for the lock to be released. Under the default `READ COMMITTED` isolation level, the subsequent count statement can see rows committed by a preceding transaction after the lock wait. This serializes the capacity check among callers using the procedure.

This guarantee depends on all capacity-sensitive registrations using the procedure. Direct inserts into `enrollments` bypass the capacity check and should therefore be restricted in a production deployment. The unique constraint on `(student_id, course_id, academic_year)` independently prevents duplicate enrollment by the same student in the same course and year.

The procedure was tested successfully with a registration operation in the isolated project database.

## 5. Views

The `student_course_details` view combines student, enrollment, course, professor, and final-grade information to provide a convenient read model.

The `student_academic_summary` materialized view stores an aggregated summary per student, including the number of enrolled courses and the average final score. Unlike an ordinary view, its stored results must be refreshed after relevant source data changes using `REFRESH MATERIALIZED VIEW`.

Both the view and materialized view were tested against the project dataset.

## 6. Security

Three application roles are created:

- `university_admin`
- `professor_user`
- `student_user`

The administrator role receives broad table and sequence privileges. The professor role receives read privileges on selected academic tables. The student role receives read privileges on selected tables.

Row-Level Security is enabled on `students`. The student policy filters rows according to the registration number stored in the session setting `app.student_registration`.

The security configuration also includes policies allowing professors to read student records and administrators to manage student records. These policies were tested using the corresponding database roles.

The student demonstration switches to `student_user`, sets a registration number, and queries the `students` table. The test returned only the matching student's record. The professor and administrator tests returned the expected student records.

This is a teaching demonstration rather than a complete production identity system. A custom session setting is not safe if an untrusted user can set it to another student's value. A real application must establish identity through a trusted authentication layer. Policies on enrollments and grades would also be required for complete student-level privacy across related records.

## 7. Neo4j Graph Model

### 7.1 Graph Structure

Neo4j represents three node labels:

- `Student`
- `Professor`
- `Course`

The graph contains three project relationship types:

- `(Student)-[:ENROLLED_IN]->(Course)`
- `(Professor)-[:TEACHES]->(Course)`
- `(Course)-[:PREREQUISITE_OF]->(Course)`

The first two relationship sets correspond to the enrollment and teaching assignment records represented in PostgreSQL. The prerequisite relationships are illustrative graph data created to demonstrate prerequisite traversal.

The project graph was verified to contain:

| Node label | Number of nodes |
|---|---:|
| Student | 6 |
| Professor | 4 |
| Course | 6 |
| **Total** | **16** |

The project relationships were verified as follows:

| Relationship type | Number of relationships |
|---|---:|
| ENROLLED_IN | 10 |
| TEACHES | 6 |
| PREREQUISITE_OF | 3 |
| **Total** | **19** |

Uniqueness constraints were created for `student_id`, `professor_id`, and `course_id`. A duplicate-identifier check returned no duplicate records.

### 7.2 Why Neo4j?

The domain contains highly connected entities. Graph queries can follow relationships directly without repeatedly expressing multi-table joins. Neo4j is therefore useful for exploring which courses a student takes, which courses a professor teaches, how many students are connected to a course, and which prerequisite paths lead to a target course.

PostgreSQL remains the primary source for structured transactional records. Neo4j is used as a specialized graph representation rather than a replacement for the relational database.

### 7.3 Graph Queries and Validation

The Cypher scripts demonstrate six main queries:

1. Professors and the courses they teach.
2. Courses taken by a selected student.
3. Student counts per course.
4. Direct prerequisites of Operating Systems.
5. Variable-length traversal of prerequisite paths.
6. Aggregation of professors, courses, and enrolled students.

All six queries were executed successfully.

The results included:

- Four professors with their assigned courses.
- Two courses for the selected student, Amine Benali.
- Enrollment counts for all six courses.
- Two direct prerequisites for Operating Systems (CS103).
- Two prerequisite paths leading to CS103.
- Six professor-course rows with their associated enrolled students.

The graph verification confirmed the expected project node and relationship counts.

## 8. Performance Evaluation and Index Tuning

### 8.1 Dataset

A separate table named `enrollment_events` was populated with 100,000 records using PostgreSQL `generate_series()`. Each event contains a student identifier, course identifier, academic year, event type, timestamp, tags array, and JSONB metadata.

This provides a larger dataset for evaluating access patterns than the small transactional seed dataset.

### 8.2 Representative Queries

Three queries were evaluated with `EXPLAIN (ANALYZE, BUFFERS)`:

- **Q1:** Filters events by a timestamp range and groups them by event type.
- **Q2:** Searches the `tags` array for `manual_review` using the `@>` operator.
- **Q3:** Filters by student and academic year, sorts by descending event date, and returns the latest 20 rows.

### 8.3 Indexes

The following indexes were added:

- B-tree index on `event_date`.
- GIN index on the `tags` array.
- Composite B-tree index on `(student_id, academic_year, event_date DESC)`.

The B-tree index supports date-range filtering. The GIN index supports array-containment searches. The composite index supports filtering by student and academic year while providing rows in the requested date order.

### 8.4 Results

The performance script successfully generated 100,000 event records and created the three additional indexes. The following table reports the execution times directly observed during the project tests.

| Query | Before indexing | After indexing |
|---|---:|---:|
| Q1: Date filtering | 5.960 ms | 1.783 ms |
| Q2: Array containment | Not captured | 1.989 ms |
| Q3: Student/year filtering | Not captured | 0.053 ms |

For Q1, the observed execution time decreased from 5.960 ms to 1.783 ms, approximately a 70.1% reduction in execution time.

After indexing, the query plans showed:

- Q1 used a bitmap index scan on `idx_events_event_date`.
- Q2 used a bitmap index scan on `idx_events_tags`.
- Q3 used an index scan on `idx_events_student_year_date`.

The Q3 plan used the composite index to support filtering and ordering.

The `enrollment_events` table occupied approximately 20 MB, while its indexes occupied approximately 4.3 MB. The total relation size was approximately 24 MB in the observed environment. The table had four indexes in total: its primary-key index and the three additional indexes.

The before-indexing execution times for Q2 and Q3 were not captured in the recorded test output. Therefore, no percentage improvement is claimed for those two queries. The observed after-indexing plans nevertheless confirm that PostgreSQL used the intended indexes.

These measurements are from a single lab run and are affected by hardware, cache state, and PostgreSQL query planning. They should be treated as experimental observations rather than guaranteed timings.

### 8.5 Index Trade-Offs

Indexes improve read performance but consume storage and add maintenance work to inserts, updates, and deletes. Creating indexes indiscriminately can therefore reduce write throughput and increase storage use. Index selection should be guided by frequently executed queries and measured workloads.

### 8.6 Independent Clean-Environment Rebuild

On 2 December 2026, the PostgreSQL and Neo4j implementations were independently rebuilt from the repository scripts in separate, newly created Docker containers. The original development containers and databases were not modified.

**PostgreSQL clean test (PostgreSQL 18.6):**
- All five SQL scripts executed successfully in order.
- Seed-data validation returned 4 departments, 6 students, 4 professors, 6 courses, 6 course assignments, 10 enrollments, and 10 grades.
- The advanced-features script created its functions, trigger, procedure, view, and materialized view successfully.
- Security validation confirmed the three application roles and the three RLS policies on `students`.
- The performance script inserted exactly 100,000 event records and created the date B-tree, tags GIN, and composite student/year/date indexes.
- Single-run clean-test timings were:

| Query | Before indexing | After indexing |
|---|---:|---:|
| Q1: Date filtering | 8.692 ms | 0.460 ms |
| Q2: Array containment | 19.991 ms | 0.785 ms |
| Q3: Student/year filtering | 16.958 ms | 0.074 ms |

These clean-test measurements are separate from the earlier lab measurements in Section 8.4. They are environment-specific single-run observations, not replacements for or direct comparisons with the earlier recorded run.

**Neo4j clean test (Neo4j 5):**
- All four Cypher scripts executed successfully in order.
- The three uniqueness constraints were verified: `student_id`, `professor_id`, and `course_id`.
- Final graph counts were verified: 16 nodes (6 Student, 4 Professor, 6 Course) and 19 relationships (10 `ENROLLED_IN`, 6 `TEACHES`, 3 `PREREQUISITE_OF`).
- All six Cypher query examples executed and returned the expected result sets.

The clean-environment rebuilds passed for both database systems. The test containers were isolated from the original development databases.

### 8.7 Optional PostgreSQL Database Scale-Up Experiment

In addition to the required 100,000-row index benchmark, an optional capacity experiment was performed on the clean PostgreSQL database `ums_clean` using `postgres/06_scale_to_500mb.sql`. This is a separate experiment: the baseline benchmark and its query timings remain based on the original 100,000-event workload.

The scale-up script appended synthetic enrollment audit/event records in batches of 5,000 rows. It did not replace or delete the existing baseline records. The recorded database-size progression was:

| Checkpoint | Database size |
|---|---:|
| Initial clean database | 32 MB |
| Intermediate checkpoint | 252.17 MB |
| Final database size | 501.58 MB (displayed as 502 MB) |

At the final checkpoint, the `enrollment_events` table contained **930,000 rows** in total. The table and its indexes occupied approximately **493 MB**. PostgreSQL reported the overall database size as **501.58 MB** (rounded display: **502 MB**).

The added records are synthetic audit/event data generated for testing. They are not real student records and do not represent 930,000 students or enrollments. The purpose of this optional experiment is to demonstrate controlled database growth and storage behavior at approximately 500 MiB. The 100,000-row benchmark in Sections 8.1–8.6 remains the reference dataset for the index-performance measurements.


## 9. Discussion

The implementation demonstrates how relational and graph databases can serve different requirements in one application domain. PostgreSQL provides integrity constraints, transactional logic, procedural features, and security controls. Neo4j provides a natural model for traversing connected entities and prerequisite paths.

The performance experiment demonstrates that appropriate index types are selected by PostgreSQL for the tested access patterns. It also highlights the importance of evaluating actual query plans rather than assuming an index will always be selected.

The implementation has limitations. The demonstration dataset is small for the main relational entities. The baseline event table contains 100,000 rows for index-performance testing; the separate optional scale-up run increased the synthetic event table to 930,000 rows in a 501.58 MB database. The graph prerequisite edges are illustrative. The RLS policy is intentionally limited and requires a trusted identity mechanism for production use. The registration capacity guarantee assumes that registration writes go through the stored procedure.

## 10. Conclusion

The University Management System combines PostgreSQL and Neo4j in a coherent polyglot persistence design. PostgreSQL provides the transactional backbone, integrity constraints, procedural features, views, security controls, and performance indexes. Neo4j complements it with graph-based relationship queries.

The project demonstrates that selecting storage technologies according to data structure and query workload can improve clarity and support efficient data access. Future work could include stronger application-level authentication, additional RLS policies, synchronization between PostgreSQL and Neo4j, and broader performance tests with repeated measurements and larger datasets.

## 11. Implementation Evidence and Screenshots

The following screenshots provide visual evidence of the implementation and testing of the PostgreSQL and Neo4j components of the University Management System.

### 11.1 PostgreSQL Implementation

**Figure 1. PostgreSQL database tables**

![PostgreSQL tables](../screenshots/photo_2026-12-02_21-57-05.jpg)

**Figure 2. PostgreSQL functions**

![PostgreSQL functions](../screenshots/photo_2026-12-02_21-57-10.jpg)

**Figure 3. PostgreSQL trigger**

![PostgreSQL trigger](../screenshots/photo_2026-12-02_21-57-16.jpg)

**Figure 4. PostgreSQL views**

![PostgreSQL views](../screenshots/photo_2026-12-02_21-57-20.jpg)

**Figure 5. PostgreSQL security and access control**

![PostgreSQL security](../screenshots/photo_2026-12-02_21-57-24.jpg)

**Figure 6. PostgreSQL performance evaluation**

![PostgreSQL performance](../screenshots/photo_2026-12-02_21-57-28.jpg)

### 11.2 Neo4j Graph Database

**Figure 7. Neo4j graph nodes**

![Neo4j nodes](../screenshots/photo_2026-12-02_21-57-31.jpg)

**Figure 8. Neo4j relationships**

![Neo4j relationships](../screenshots/photo_2026-12-02_21-57-36.jpg)

**Figure 9. Neo4j graph visualization**

![Neo4j graph](../screenshots/photo_2026-12-02_21-57-41.jpg)

**Figure 10. Neo4j query results**

![Neo4j query results](../screenshots/photo_2026-12-02_21-57-46.jpg)

**Figure 11. Neo4j prerequisite relationships**

![Neo4j prerequisites](../screenshots/photo_2026-12-02_21-57-49.jpg)

## References

- PostgreSQL Documentation. https://www.postgresql.org/docs/
- Neo4j Cypher Manual. https://neo4j.com/docs/cypher-manual/current/
- Course laboratory material and project specification.  Advanced Databases Course Materials and Polyglot Persistence Capstone Project Specification, 2026–2027.



## 12. Optional Citus Distributed-Database Bonus

### 12.1 Isolated Cluster

The repository includes an optional Docker Compose profile named `citus`. It starts one Citus coordinator and two worker containers using the pinned image `citusdata/citus:15.0.0-pg18`. The image uses Citus 15.0.0 with PostgreSQL 18. The cluster has its own database, `ums_citus_bonus`, its own named volumes, and a host port of 55433. It does not alter the regular project PostgreSQL database or the Neo4j environment.

The cluster is configured for 32 hash shards and a shard replication factor of 1. The coordinator registers the two workers during first-time initialization. The deployment is started with the course-required command:

```powershell
docker compose --profile citus up -d
```

### 12.2 Distribution-Key and Constraint Design

The original PostgreSQL `enrollment_events` table is intentionally left unchanged. Its primary key is based on `event_id` alone, whereas Citus requires primary keys and unique constraints on a distributed table to include the distribution column. The bonus therefore creates an isolated comparison table with the composite primary key `(student_id, event_id)` and distributes it by `student_id`.

Two equivalent 100,000-row synthetic event tables are prepared: a regular coordinator-local PostgreSQL table and a Citus distributed table. Both have matching B-tree, GIN, and composite B-tree indexes. Synthetic identifiers are used so the benchmark does not pretend that generated events correspond to the six sample student and course records. The bonus tables are self-contained and do not add foreign keys to the core database.

### 12.3 Benchmark Workloads

The SQL benchmark compares the same statements against both tables using `EXPLAIN (ANALYZE, BUFFERS, VERBOSE)`:

- **Q1 — Student-scoped query:** filters on `student_id`, the distribution key, and academic year. This tests shard pruning for a student-scoped access pattern.
- **Q2 — Date-range aggregation:** filters by date without specifying `student_id`. This illustrates cross-shard fan-out and aggregation.

The run used 100,000 matching synthetic rows in each table, 32 hash shards, and two active workers. The measured execution times were:

| Query | Coordinator-local table | Citus distributed table | Citus task behavior |
|---|---:|---:|---|
| Q1 — student/year/date filter | 0.236 ms | 17.324 ms | 1 task; shard pruning |
| Q2 — date-range aggregation | 3.110 ms | 80.060 ms | 32 tasks; cross-shard fan-out |

The Q1 distributed plan reported one task sent to `citus-worker-1`; its worker-side execution time was 0.133 ms. The overall Citus execution time, including dispatch and coordination, was 17.324 ms. Q2 reported 32 tasks; the displayed worker task took 1.288 ms, while the overall distributed execution time was 80.060 ms. The end-to-end execution times are used for the comparison because they include the work required to coordinate distributed execution.

### 12.4 Results and Interpretation

The Citus cluster and workload were successfully validated: the coordinator and both workers were healthy and registered, each comparison table contained 100,000 rows, and the distributed table contained 32 shards. The experiment therefore demonstrates successful distribution, worker registration, shard pruning, and cross-shard query execution.

However, Citus was slower than the coordinator-local table for both tested queries in this experiment. For Q1, the distributed execution took 17.324 ms compared with 0.236 ms locally. For Q2, it took 80.060 ms compared with 3.110 ms locally. The coordination, network, and result-aggregation overhead outweighed the benefit of parallelism for this 100,000-row workload. Q1 still demonstrated shard pruning (one task), while Q2 demonstrated fan-out (32 tasks).

This is a valid experimental result, not a failed implementation. Distributed databases are not automatically faster for small datasets; the benefit depends on workload size, distribution-key alignment, hardware, and coordination overhead. These values are single-run observations from one local Docker environment and are not universal performance guarantees. Repeated measurements and larger datasets would be needed to characterize scaling.

### 12.5 Execution Status and Reproducibility

The Compose profile, worker-registration script, data-preparation script, and comparison script are available under `docker-compose.yml` and `citus/`. The profile was started successfully with the course-required command. The host mapping uses port 55433 in the tested environment because port 55432 was already occupied by another local Docker/WSL process. The benchmark summary is preserved in `citus/benchmark_results.md`; the full local console output was saved as `citus/benchmark_output.txt` during the run.

**Citus references:** [Citus 15 PostgreSQL compatibility](https://learn.microsoft.com/en-us/postgresql/citus/help-support?view=citus-15); [Citus distributed-table DDL and key constraints](https://learn.microsoft.com/en-us/postgresql/citus/reference-ddl?view=citus-14); [official Citus Docker images](https://github.com/citusdata/docker).
