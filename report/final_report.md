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

The PostgreSQL implementation demonstrates relational integrity, a composite data type, an array column, PL/pgSQL functions, a trigger, a stored procedure, views, a materialized view, database roles, and Row-Level Security (RLS). A capacity-aware registration procedure uses row-level locking to coordinate concurrent registration attempts. A performance experiment uses 100,000 generated event records to evaluate B-tree and GIN indexes.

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

The following diagram summarizes the seven core PostgreSQL entities and their principal relationships. The standalone Mermaid source is also available in [docs/er_diagram.md](../docs/er_diagram.md).

```mermaid
erDiagram
    DEPARTMENTS ||--o{ STUDENTS : has
    DEPARTMENTS ||--o{ PROFESSORS : employs
    DEPARTMENTS ||--o{ COURSES : offers
    PROFESSORS ||--o{ COURSE_ASSIGNMENTS : assigned
    COURSES ||--o{ COURSE_ASSIGNMENTS : includes
    STUDENTS ||--o{ ENROLLMENTS : makes
    COURSES ||--o{ ENROLLMENTS : receives
    ENROLLMENTS ||--o{ GRADES : has
    DEPARTMENTS {
        int department_id PK
        varchar department_name
    }
    STUDENTS {
        int student_id PK
        int department_id FK
        varchar registration_number UK
    }
    PROFESSORS {
        int professor_id PK
        int department_id FK
        varchar employee_number UK
    }
    COURSES {
        int course_id PK
        int department_id FK
        varchar course_code UK
    }
    COURSE_ASSIGNMENTS {
        int assignment_id PK
        int professor_id FK
        int course_id FK
        varchar academic_year
    }
    ENROLLMENTS {
        int enrollment_id PK
        int student_id FK
        int course_id FK
        varchar academic_year
    }
    GRADES {
        int grade_id PK
        int enrollment_id FK
        numeric grade_value
    }
```


### 3.1 Normalization and Integrity

The schema separates departments, students, professors, and courses into independent relations. Relationship-specific attributes, such as academic year and assignment date, are stored in associative tables. This avoids repeating professor, student, or course details in every enrollment row.

Primary keys identify rows. Foreign keys preserve referential integrity. Unique constraints prevent duplicate department names, registration numbers, employee numbers, course codes, and duplicate student-course-year or professor-course-year associations. Check constraints validate values such as credits, semester numbers, enrollment status, and grades.

The schema contains seven core tables and is designed to avoid unnecessary duplication of descriptive data.

### 3.2 Composite Type and Array

PostgreSQL composite type `contact_info` groups a phone number and an emergency contact into a structured value used by the `students` table.

The `courses` table includes a `TEXT[]` column named `topics`. This stores a collection of topics associated with each course. The array demonstrates PostgreSQL collection support and can be queried using array operators such as containment.

### 3.3 Inheritance Decision

PostgreSQL table inheritance was not used. The application does not require natural entity subtypes with distinct attributes and shared parent-table behavior. All courses share the same structure, and introducing inherited course tables would add complexity without a clear domain benefit. Ordinary tables, foreign keys, and constraints provide a simpler design.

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

## 9. Discussion

The implementation demonstrates how relational and graph databases can serve different requirements in one application domain. PostgreSQL provides integrity constraints, transactional logic, procedural features, and security controls. Neo4j provides a natural model for traversing connected entities and prerequisite paths.

The performance experiment demonstrates that appropriate index types are selected by PostgreSQL for the tested access patterns. It also highlights the importance of evaluating actual query plans rather than assuming an index will always be selected.

The implementation has limitations. The demonstration dataset is small for the main relational entities, although the event table contains 100,000 rows for performance testing. The graph prerequisite edges are illustrative. The RLS policy is intentionally limited and requires a trusted identity mechanism for production use. The registration capacity guarantee assumes that registration writes go through the stored procedure.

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
