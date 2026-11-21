# University Management System

A polyglot persistence capstone project combining PostgreSQL as the primary relational database and Neo4j as a graph-oriented data store.

## 1. Project overview

The system manages university departments, students, professors, courses, teaching assignments, student enrollments and grades.

- **PostgreSQL** stores the authoritative structured data and implements integrity constraints, PL/pgSQL logic, views, security and performance tuning.
- **Neo4j** represents students, professors and courses as graph nodes, with enrollment, teaching and prerequisite relationships.

## 2. Project structure

```text
University-Management-System/
├── README.md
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
└── presentation/
    └── presentation_outline.md
```

## 3. Technologies

- PostgreSQL 18
- Neo4j 5
- Docker / Docker Compose (course laboratory environment)
- SQL, PL/pgSQL and Cypher

Use the versions and services supplied by the course laboratory. Do not change the laboratory engine versions.

## 4. PostgreSQL setup and execution

Connect to the project database, then run these files in order on a **clean project database**:

```bash
psql -U student -d advdb
```

Inside `psql`:

```sql
\i postgres/01_schema.sql
\i postgres/02_seed_data.sql
\i postgres/03_advanced_features.sql
\i postgres/04_security.sql
\i postgres/05_performance.sql
```

The `\i` paths are relative to the current working directory from which `psql` was launched. If that is inconvenient, use absolute Windows paths, for example:

```sql
\i 'C:/Users/USERNAME/Documents/University-Management-System/postgres/01_schema.sql'
```

**Important:** these scripts are intended for a fresh project database. Do not run the schema and seed scripts again on the already-populated lab database: they create tables and insert rows. The performance script also creates and fills a 100,000-row table. Keep the existing course lab database and volumes intact unless your instructor explicitly authorizes a separate clean database.

## 5. Neo4j setup and execution

Open the Neo4j Browser supplied by the lab (commonly `http://localhost:7474`) and sign in using the credentials configured in the local course Compose file.

Run the Cypher files in order:

1. `neo4j/01_constraints.cypher`
2. `neo4j/02_nodes.cypher`
3. `neo4j/03_relationships.cypher`
4. `neo4j/04_queries.cypher`

The scripts use `MERGE` for nodes and relationships so repeated execution does not create duplicate entities or identical relationships.

## 6. Main PostgreSQL features

- Seven normalized relational tables with primary keys, foreign keys, unique constraints and checks.
- A composite type `contact_info`.
- An array column `courses.topics`.
- Two PL/pgSQL functions: `calculate_student_average` and `check_student_pass`.
- A trigger that maintains `grades.updated_at`.
- A capacity-aware registration procedure using `SELECT ... FOR UPDATE`.
- A standard view and a materialized view.
- Three application roles and a Row-Level Security policy on `students`.

### Concurrency note

The registration procedure locks the selected course row before counting active enrollments. Concurrent calls for the same course are serialized around that lock, preventing two procedure calls from both observing a free seat and exceeding capacity. This protection assumes registrations use the procedure; direct inserts can bypass the capacity check. The unique constraint separately prevents duplicate enrollment of the same student in the same course and academic year.

## 7. Neo4j graph model

Node labels:

- `Student`
- `Professor`
- `Course`

Relationship types:

- `ENROLLED_IN`
- `TEACHES`
- `PREREQUISITE_OF`

Neo4j is used for relationship-centric questions such as finding a student's courses, listing courses taught by a professor, counting students per course and traversing prerequisite paths.

## 8. Performance experiment

The PostgreSQL performance script generates 100,000 event records with `generate_series()`. It captures three query plans before and after creating:

- B-tree index on `event_date`
- GIN index on the `tags` array
- Composite B-tree index on `(student_id, academic_year, event_date DESC)`

The observed execution times from one lab run are recorded in the report. Timings vary with hardware and cache state, so use the actual `EXPLAIN (ANALYZE, BUFFERS)` output when reproducing the experiment.

## 9. Security and limitations

The RLS policy demonstrates row filtering on the `students` table using a session setting. This is a classroom demonstration, not a complete production authentication design. In a production application, the session identity must be established by a trusted authentication layer and users must not be able to forge another student's identifier. Related tables would also need appropriate policies to enforce end-to-end row privacy.

The prerequisite relationships in Neo4j are illustrative graph data added for demonstrating graph traversal. They are not derived from the relational seed data.

## 10. Reproducibility and safety

For a clean rebuild, use a separate database or an instructor-approved clean lab environment and follow the scripts in order. Do not run destructive Docker volume commands against the active course lab: `docker compose down -v` deletes persistent data.

## 11. Authors

Add the project authors, course name, instructor, institution and academic year here before submission.
