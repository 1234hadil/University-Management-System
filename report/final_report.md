# University Management System
## Polyglot Persistence Capstone Project

**Course:** Advanced Databases  
**Academic year:** 2026–2027  
**Institution:** [Add institution name]  
**Authors:** [Add author names]  
**Instructor:** [Add instructor name]

---

## Abstract

This project designs and implements a University Management System using a polyglot persistence approach. PostgreSQL is the primary relational database and stores structured university data, including departments, students, professors, courses, teaching assignments, enrollments and grades. Neo4j provides a graph representation for relationship-oriented operations such as course enrollment, professor teaching assignments and prerequisite traversal.

The PostgreSQL implementation demonstrates relational integrity, a composite data type, an array column, PL/pgSQL functions, a trigger, a stored procedure, views, materialized views, roles and Row-Level Security. A concurrency-sensitive registration operation locks the course row before checking capacity. The performance experiment uses 100,000 generated event records and compares query plans before and after B-tree and GIN indexing.

The experiment showed lower execution times for all three tested queries in the observed run. The results illustrate how data models and indexes can be selected according to workload requirements rather than forcing every operation into a single storage model.

## 1. Introduction

University information systems manage several related entities. Students belong to departments, professors belong to departments, courses are offered by departments, professors teach courses, students enroll in courses and grades are assigned to enrollments.

A relational database is suitable for authoritative records because it provides structured schemas, constraints and transactions. However, some questions focus on traversing relationships, such as finding prerequisite chains or exploring connections between students and courses. A graph database can represent these relationships directly.

The project therefore uses polyglot persistence: PostgreSQL handles the transactional relational core, while Neo4j handles a graph-oriented representation of selected university relationships.

### 1.1 Objectives

- Design a normalized relational schema.
- Enforce data integrity using keys and constraints.
- Implement procedural database logic.
- demonstrate a concurrency-safe registration operation.
- Apply database roles and Row-Level Security.
- Represent connected university entities in Neo4j.
- Evaluate PostgreSQL query performance before and after indexing.

## 2. Application domain and requirements

The application domain is university course administration. The main operations include maintaining departments, registering students and professors, defining courses, assigning professors to courses, enrolling students and recording grades.

The relational design contains seven principal tables:

1. `departments`
2. `students`
3. `professors`
4. `courses`
5. `course_assignments`
6. `enrollments`
7. `grades`

The design includes one-to-many relationships from departments to students, professors and courses. The `course_assignments` table resolves the many-to-many relationship between professors and courses. The `enrollments` table resolves the many-to-many relationship between students and courses. Grades are associated with enrollments.

## 3. PostgreSQL relational design

### 3.1 Normalization and integrity

The schema separates departments, students, professors and courses into independent relations. Relationship-specific attributes, such as academic year and assignment date, are stored in the associative tables. This avoids repeating professor, student or course details in every enrollment row.

Primary keys identify rows. Foreign keys preserve referential integrity. Unique constraints prevent duplicate department names, registration numbers, employee numbers, course codes and duplicate student-course-year or professor-course-year associations. Check constraints validate credits, semester numbers, enrollment status and grade values.

The schema contains seven core tables and is designed to avoid unnecessary duplication of descriptive data.

### 3.2 Composite type and array

PostgreSQL composite type `contact_info` groups a phone number and emergency contact into a structured value used by the `students` table.

The `courses` table includes a `TEXT[]` column named `topics`. This stores a collection of topics associated with each course. The array is useful for demonstrating PostgreSQL collection support and is queried with the containment operator.

### 3.3 Inheritance decision

PostgreSQL table inheritance was not used. The application does not require natural entity subtypes with distinct attributes and shared parent-table behavior. All courses share the same structure, and introducing inherited course tables would add complexity without a clear domain benefit. Ordinary tables, foreign keys and constraints provide a simpler design.

## 4. PL/pgSQL and database programming

### 4.1 Student average function

`calculate_student_average(student_id)` calculates the average of final grades belonging to a student. It joins enrollments with grades and filters to final grade records.

### 4.2 Pass/fail function

`check_student_pass(enrollment_id)` retrieves the final grade for an enrollment. It returns `No final grade` if no final grade exists, `Passed` for a score of at least 10, and `Failed` otherwise.

### 4.3 Grade timestamp trigger

The `grades` table contains `updated_at`. A `BEFORE UPDATE` trigger invokes `update_grade_timestamp()` and assigns the current timestamp to the modified row. This maintains a simple record of the most recent grade update.

### 4.4 Capacity-aware registration procedure

The `register_student` procedure registers a student in a course for an academic year. It first selects the course capacity using `FOR UPDATE`, then counts active enrollments for that course and year. If the capacity has been reached, it raises an exception. Otherwise, it inserts the enrollment.

#### Concurrency and anomaly prevention

Without synchronization, two concurrent transactions could both count the same number of existing enrollments, both observe one remaining seat and both insert a new enrollment. This is a check-then-insert race that can cause the course capacity to be exceeded.

The procedure locks the course row before counting active enrollments. Calls that register students in the same course must wait for the lock to be released. Under the lab's default `READ COMMITTED` isolation level, the subsequent count statement sees rows committed by a preceding transaction after the lock wait. This serializes the capacity check among callers using the procedure.

The guarantee depends on all capacity-sensitive registrations using this procedure. Direct inserts into `enrollments` bypass the capacity check and must therefore be restricted in a production deployment. The unique constraint on `(student_id, course_id, academic_year)` independently prevents duplicate enrollment by the same student in the same course and year.

## 5. Views

The `student_course_details` view combines student, enrollment, course, professor and final-grade information to provide a convenient read model.

The `student_academic_summary` materialized view stores an aggregated summary per student, including the number of enrolled/completed courses and average final score. Unlike an ordinary view, its stored results must be refreshed after relevant source data changes using `REFRESH MATERIALIZED VIEW`.

## 6. Security

Three application roles are created:

- `university_admin`
- `professor_user`
- `student_user`

The administrator role receives broad table and sequence privileges. The professor role receives read privileges on selected academic tables. The student role receives read privileges on selected tables.

Row-Level Security is enabled on `students`. The policy filters rows according to the registration number stored in the session setting `app.student_registration`. The demonstration switches to `student_user`, sets the registration number and queries the students table.

This is a teaching demonstration rather than a complete production identity system. A custom session setting is not safe if an untrusted user can set it to another student's value. A real application must set identity through a trusted authentication layer. Policies on enrollments and grades would also be required for complete student-level privacy across related records.

## 7. Neo4j graph model

### 7.1 Graph structure

Neo4j represents three node labels:

- `Student`
- `Professor`
- `Course`

The graph contains three relationship types:

- `(Student)-[:ENROLLED_IN]->(Course)`
- `(Professor)-[:TEACHES]->(Course)`
- `(Course)-[:PREREQUISITE_OF]->(Course)`

The first two relationship sets correspond to the enrollment and teaching assignment records represented in PostgreSQL. The prerequisite relationships are illustrative graph data created to demonstrate prerequisite traversal.

### 7.2 Why Neo4j?

The domain contains highly connected entities. Graph queries can follow relationships directly without repeatedly expressing multi-table joins. Neo4j is therefore useful for exploring which courses a student takes, which courses a professor teaches, how many students are connected to a course, and which prerequisite paths lead to a target course.

PostgreSQL remains the primary source for structured transactional records. Neo4j is used as a specialized graph representation rather than a replacement for the relational database.

### 7.3 Graph queries

The Cypher scripts demonstrate:
1. Professors and the courses they teach.
2. Courses taken by a selected student.
3. Student counts per course.
4. Direct prerequisites of Operating Systems.
5. Variable-length traversal of prerequisite paths.
6. Aggregation of professors, courses and enrolled students.

## 8. Performance evaluation and index tuning

### 8.1 Dataset

A separate table named `enrollment_events` was populated with 100,000 records using PostgreSQL `generate_series()`. Each event contains a student identifier, course identifier, academic year, event type, timestamp, tags array and JSONB metadata.

This provides a larger dataset for evaluating access patterns than the small transactional seed dataset.

### 8.2 Representative queries

Three queries were measured with `EXPLAIN (ANALYZE, BUFFERS)`:

- Q1 filters events by a timestamp range and groups them by event type.
- Q2 searches the `tags` array for `manual_review` using `@>`.
- Q3 filters by student and academic year, sorts by descending event date and returns the latest 20 rows.

### 8.3 Indexes

The following indexes were added:

- B-tree on `event_date`.
- GIN on the `tags` array.
- Composite B-tree on `(student_id, academic_year, event_date DESC)`.

The B-tree index supports date range filtering and ordered access. The GIN index supports array containment searches. The composite index supports filtering by student and academic year while providing rows in the requested date order.

### 8.4 Results

Observed execution times from the completed lab run:

| Query | Before indexing | After indexing | Improvement |
|---|---:|---:|---:|
| Q1: Date filtering | 5.922 ms | 0.485 ms | 91.8% |
| Q2: Array containment | 16.925 ms | 2.180 ms | 87.1% |
| Q3: Student/year filtering | 9.424 ms | 0.280 ms | 97.0% |

Before indexing, the plans used sequential scans. After indexing, Q1 used a bitmap index scan on the date index, Q2 used a bitmap index scan on the GIN index, and Q3 used the composite index scan. The third query no longer needed a separate sort operation.

The table occupied approximately 20 MB and the indexes approximately 4.3 MB, for a total relation size of approximately 24 MB in the observed environment.

These measurements are from one run and are affected by hardware, cache state and PostgreSQL planning. They should be treated as experimental observations rather than guaranteed timings.

### 8.5 Index trade-offs

Indexes improve read performance but consume storage and add maintenance work to inserts, updates and deletes. Creating indexes indiscriminately can therefore reduce write throughput and increase storage use. Index selection should be guided by frequently executed queries and measured workloads.

## 9. Discussion

The implementation demonstrates how relational and graph databases can serve different requirements in one application domain. PostgreSQL provides strong integrity constraints, transactional logic and role-based access. Neo4j provides a natural model for traversing connected entities and prerequisite paths.

The performance experiment shows that appropriate index types can reduce query execution time substantially for the tested access patterns. It also highlights the need to evaluate actual query plans rather than assuming an index will always be selected.

The implementation has limitations. The demonstration dataset is small for the main relational entities, although the event table contains 100,000 rows for performance testing. The graph prerequisite edges are illustrative. The RLS policy is intentionally limited to the students table and requires a trusted identity mechanism for production use. The registration capacity guarantee assumes that registration writes go through the stored procedure.

## 10. Conclusion

The University Management System combines PostgreSQL and Neo4j in a coherent polyglot persistence design. PostgreSQL provides the transactional backbone, integrity constraints, procedural features, views, security controls and performance indexes. Neo4j complements it with graph-based relationship queries.

The project demonstrates that selecting storage technologies according to data structure and query workload can improve clarity and performance. Future work could include stronger application-level authentication, additional RLS policies, synchronization between PostgreSQL and Neo4j, and broader performance tests with repeated measurements and larger workloads.

## References

- PostgreSQL Documentation: https://www.postgresql.org/docs/
- Neo4j Cypher Manual: https://neo4j.com/docs/cypher-manual/current/
- Course laboratory material and project specification: [Add course reference details]
