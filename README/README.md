# University Management System
## Advanced Databases – Polyglot Persistence Capstone Project

A university management application demonstrating the use of **PostgreSQL** as the primary relational database and **Neo4j** as a graph database.

The project manages students, professors, departments, courses, course assignments, enrollments, and grades. It combines relational data integrity and transaction management with graph-based relationship modeling and querying.

---

## 1. Project Information

| Item | Details |
|---|---|
| Course | Advanced Databases |
| Academic Year | 2026–2027 |
| Institution | Université Constantine 2 – Abdelhamid Mehri |
| Instructor | Dr. Zakaria Benmounah |
| Authors | Hadil Bouzid, Draoui Rihab |
| Project Domain | University Management System |
| Repository | [University-Management-System](https://github.com/1234hadil/University-Management-System) |

## 2. Project Objectives

The main objectives are to:

- Design and implement a relational database using PostgreSQL.
- Apply advanced SQL and PL/pgSQL features.
- Implement constraints, functions, procedures, triggers, and views.
- Demonstrate database security using roles, privileges, and Row-Level Security (RLS).
- Model university entities and their relationships using Neo4j.
- Write and execute Cypher queries.
- Evaluate query performance using indexes and execution plans.
- Demonstrate polyglot persistence by using two database technologies for complementary purposes.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database management |
| PL/pgSQL | Functions, procedures, and triggers |
| Neo4j | Graph database management |
| Cypher | Graph queries |
| Docker | Database environment |
| SQL | Relational schema and data operations |

## 4. Project Structure

```text
University-Management-System/
│
├── Project_CheckList.md
│
├── README/
│   └── README.md
│
├── postgres/
│   ├── 01_schema.sql
│   ├── 02_seed_data.sql
│   ├── 03_advanced_features.sql
│   ├── 04_security.sql
│   └── 05_performance.sql
│
├── neo4j/
│   ├── 01_constraints.cypher
│   ├── 02_nodes.cypher
│   ├── 03_relationships.cypher
│   └── 04_queries.cypher
│
├── report/
│   └── final_report.md
│
├── presentation/
│   └── presentation.md
│
└── screenshots/
    ├── photo_2026-12-02_21-57-05.jpg
    ├── photo_2026-12-02_21-57-10.jpg
    ├── photo_2026-12-02_21-57-16.jpg
    ├── photo_2026-12-02_21-57-20.jpg
    ├── photo_2026-12-02_21-57-24.jpg
    ├── photo_2026-12-02_21-57-28.jpg
    ├── photo_2026-12-02_21-57-31.jpg
    ├── photo_2026-12-02_21-57-36.jpg
    ├── photo_2026-12-02_21-57-41.jpg
    ├── photo_2026-12-02_21-57-46.jpg
    └── photo_2026-12-02_21-57-49.jpg
```

## 5. PostgreSQL – Relational Database

PostgreSQL is used as the main database to manage the university's structured information.

### 5.1 Database Schema

The relational database contains seven main tables:

- `departments`
- `students`
- `professors`
- `courses`
- `course_assignments`
- `enrollments`
- `grades`

The initial dataset includes:

- 4 departments
- 6 students
- 4 professors
- 6 courses
- 6 course assignments
- 10 enrollments
- 10 grades

The academic year used in the dataset is `2026-2027`.

### 5.2 Advanced SQL Features

The project implements several advanced database features:

- **Composite type:** `contact_info`, used to store student contact information.
- **Array attribute:** `topics TEXT[]`, used to store course topics.
- **Functions:** `calculate_student_average()` and `check_student_pass()`.
- **Stored procedure:** `register_student()`, used to register a student in a course.
- **Trigger:** automatically updates the `updated_at` timestamp when a grade is modified.
- **View:** `student_course_details`, combining student and course information.
- **Materialized view:** `student_academic_summary`, providing student academic summaries.

### 5.3 Security

The security configuration includes:

- Application roles: `university_admin`, `professor_user`, and `student_user`.
- Role-based privileges.
- Row-Level Security (RLS) policies on the students table.
- Students can access their own student record through the configured session setting.
- Professors can read student records.
- Administrators can manage student records.

**Note:** The session-setting approach used for student identification is intended for demonstration. A production application would require a trusted authentication mechanism and additional security policies for related tables.

### 5.4 Performance Evaluation

A performance experiment was conducted using an `enrollment_events` table containing **100,000 records**.

The project uses three indexes:

- `idx_events_event_date` – B-tree index on event date.
- `idx_events_tags` – GIN index on tags.
- `idx_events_student_year_date` – composite B-tree index on student, academic year, and event date.

Execution plans were examined using `EXPLAIN ANALYZE`.

The measured execution time for the date-filtering query decreased from **5.960 ms to 1.783 ms**, approximately a 70.1% reduction in this test.

The before-index execution times for the other two queries were not captured, so no improvement percentage is claimed for them.

## 6. Neo4j – Graph Database

Neo4j is used to represent relationships between university entities.

### 6.1 Graph Model

The graph contains three main node labels:

- `Student`
- `Professor`
- `Course`

The project graph contains:

- 6 Student nodes
- 4 Professor nodes
- 6 Course nodes

Three uniqueness constraints were created for student, professor, and course identifiers.

### 6.2 Relationships

The project implements three relationship types:

| Relationship | Description | Count |
|---|---|---:|
| `ENROLLED_IN` | Connects students to courses | 10 |
| `TEACHES` | Connects professors to courses | 6 |
| `PREREQUISITE_OF` | Represents course prerequisites | 3 |
| **Total** | | **19** |

### 6.3 Cypher Queries

The project includes six queries demonstrating graph database operations, including:

1. Finding professors and the courses they teach.
2. Finding the courses in which a specific student is enrolled.
3. Counting students enrolled in each course.
4. Finding the prerequisites of a course.
5. Finding prerequisite paths.
6. Combining professors, courses, and enrolled students.

All six project queries were executed successfully.

## 7. Installation and Execution

The project was tested using the course database environment with Docker.

**Prerequisites:**

- Docker Desktop
- PostgreSQL
- Neo4j
- PostgreSQL client (`psql`)
- Neo4j Browser

The SQL and Cypher scripts are provided in this repository. Execute them using the following order.

### 7.1 PostgreSQL Setup

Start the PostgreSQL container and connect to the project database:

```bash
psql -U student -d advdb
```

From the project root directory, execute the SQL files in the following order while using `psql`:

```sql
\i postgres/01_schema.sql
\i postgres/02_seed_data.sql
\i postgres/03_advanced_features.sql
\i postgres/04_security.sql
\i postgres/05_performance.sql
```

**Important:**

- Use a clean project database when running the scripts for the first time.
- Run the schema and seed scripts before the advanced features and security scripts.
- The performance script creates and populates a 100,000-row table. Do not execute it repeatedly in the same database without resetting the test environment.
- The seed script should not be rerun on an already populated database.
- The commands above assume that the project root directory is the current working directory when `psql` executes the files.

### 7.2 Neo4j Setup

Start the Neo4j service and open Neo4j Browser:

[http://localhost:7474](http://localhost:7474)

Select the `neo4j` database, then execute the Cypher files in this order:

1. `neo4j/01_constraints.cypher`
2. `neo4j/02_nodes.cypher`
3. `neo4j/03_relationships.cypher`
4. `neo4j/04_queries.cypher`

The scripts create the graph constraints, nodes, relationships, and queries.

### 7.3 Reproducibility

The repository provides the SQL and Cypher scripts needed to reproduce the database implementation. Some environment preparation and execution steps must be performed manually using the course database environment.

A dedicated Docker Compose configuration for automatic deployment is not included.

## 8. Testing and Validation

The implementation was tested in PostgreSQL and Neo4j.

**PostgreSQL validation included:**

- Creation of all seven relational tables.
- Insertion and verification of initial sample data.
- Execution of functions and stored procedures.
- Verification of the trigger.
- Querying the regular and materialized views.
- Testing role permissions and RLS policies.
- Performance analysis using 100,000 event records and execution plans.

**Neo4j validation included:**

- Creation of graph constraints.
- Verification of node counts.
- Verification of project relationship counts.
- Execution of all six Cypher queries.
- Verification of prerequisite relationships.

The implementation and test evidence are available in the project report and screenshots folder.

## 9. Team Contributions

| Team Member | Main Responsibilities |
|---|---|
| Hadil Bouzid | PostgreSQL schema, SQL features, functions, procedure, trigger, views, security, and performance evaluation |
| Draoui Rihab | Neo4j graph model, constraints, nodes, relationships, and Cypher queries |

Both parts were integrated into the same University Management System project.

## 10. Documentation and Evidence

- **Final Report:** [report/final_report.md](../report/final_report.md)
- **Presentation:** [presentation/presentation.md](../presentation/presentation.md)
- **Screenshots:** [screenshots/](../screenshots/)

The screenshots document the database implementation, query results, security tests, and performance evaluation.

## 11. References

- [PostgreSQL Official Documentation](https://www.postgresql.org/docs/)
- [Neo4j Cypher Manual](https://neo4j.com/docs/cypher-manual/current/)
- Advanced Databases Course Materials and Polyglot Persistence Capstone Project Specification, 2026–2027.

---

**University Management System – Advanced Databases Project, 2026–2027.**
