# University Management System
## Advanced Databases – Polyglot Persistence Capstone Project

A university management application demonstrating **PostgreSQL** as the primary relational database and **Neo4j** as a graph database.

The project manages students, professors, departments, courses, course assignments, enrollments, and grades. It combines relational data integrity and transaction management with graph-based relationship modeling and querying.

## Project information

| Item | Details |
|---|---|
| Course | Advanced Databases |
| Academic Year | 2026–2027 |
| Institution | Université Constantine 2 – Abdelhamid Mehri |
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
├── README.md
├── Project_CheckList.md
├── postgres/
│   ├── 01_schema.sql
│   ├── 02_seed_data.sql
│   ├── 03_advanced_features.sql
│   ├── 04_security.sql
│   └── 05_performance.sql
├── neo4j/
│   ├── 01_constraints.cypher
│   ├── 02_nodes.cypher
│   ├── 03_relationships.cypher
│   └── 04_queries.cypher
├── report/
│   └── final_report.md
├── presentation/
│   └── presentation.md
└── screenshots/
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

## Setup and execution

Prerequisites: Docker Desktop, PostgreSQL, Neo4j, `psql`, and Neo4j Browser.

Run the PostgreSQL scripts in order on a clean project database:

```text
postgres/01_schema.sql
postgres/02_seed_data.sql
postgres/03_advanced_features.sql
postgres/04_security.sql
postgres/05_performance.sql
```

From `psql`, use `\\i path/to/file.sql` for each script. The performance script creates and populates 100,000 rows; do not rerun it on an already populated database. Do not rerun the seed script on an already populated database.

Open [Neo4j Browser](http://localhost:7474), select database `neo4j`, and run the Cypher files in this order: `01_constraints.cypher`, `02_nodes.cypher`, `03_relationships.cypher`, and `04_queries.cypher`.

The repository provides the scripts, but environment preparation is manual; a dedicated Docker Compose deployment configuration is not included.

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
- Advanced Databases Course Materials and Polyglot Persistence Capstone Project Specification, 2026–2027.
