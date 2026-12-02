# Presentation — University Management System

**Advanced Databases · Polyglot Persistence Capstone**  
Université Constantine 2 – Abdelhamid Mehri · 2026–2027  
**Authors:** Hadil Bouzid and Draoui Rihab  
**Instructor:** Dr. Zakaria Benmounah

> A 12-slide PowerPoint version of this presentation has also been prepared as a separate submission file. This Markdown document preserves the slide content and suggested demonstration sequence.

## Slide 1 — Title
- University Management System
- Advanced Databases — Polyglot Persistence Capstone
- Université Constantine 2 – Abdelhamid Mehri
- Academic year 2026–2027
- Hadil Bouzid · Draoui Rihab

## Slide 2 — Problem and project objectives
- University information connects students, professors, departments, courses, enrollments, and grades.
- Relational transactions and integrity constraints suit structured academic records.
- Graph storage makes connected entities and prerequisite paths easier to explore.
- Goal: demonstrate complementary PostgreSQL and Neo4j capabilities.

## Slide 3 — Technology choices
- PostgreSQL: relational schema, constraints, transactions, SQL, and PL/pgSQL.
- Neo4j: graph nodes, relationships, constraints, and Cypher traversals.
- Docker: database lab environment.
- Polyglot persistence: choose the database model that best fits each workload.

## Slide 4 — PostgreSQL relational schema
- Seven tables: departments, students, professors, courses, course_assignments, enrollments, and grades.
- Foreign keys connect academic entities and preserve referential integrity.
- Associative tables represent course assignments and student enrollments.
- Initial data: 4 departments, 6 students, 4 professors, 6 courses, 10 enrollments, and 10 grades.

## Slide 5 — Advanced relational data modeling
- Primary keys, foreign keys, UNIQUE and CHECK constraints support data integrity.
- Composite type `contact_info` stores structured student contact details.
- Array attribute `courses.topics` stores multiple topics for a course.
- Modeling choices focus on project requirements; inheritance was not needed.

## Slide 6 — PL/pgSQL: functions and trigger
- `calculate_student_average()` computes a student's average grade.
- `check_student_pass()` evaluates the pass condition.
- `register_student()` performs course registration with a row lock to coordinate capacity checks.
- A trigger automatically refreshes the grade `updated_at` timestamp after modification.

## Slide 7 — Views, roles, and row-level security
- `student_course_details` provides a joined view of student and course information.
- `student_academic_summary` is a materialized view of academic summaries.
- Roles: `university_admin`, `professor_user`, and `student_user`.
- RLS is demonstrated on students; the session-setting identity mechanism is classroom-only, not production authentication.

## Slide 8 — Neo4j graph model
- Node labels: Student (6), Professor (4), and Course (6).
- `ENROLLED_IN`: 10 relationships.
- `TEACHES`: 6 relationships.
- `PREREQUISITE_OF`: 3 relationships.
- Three uniqueness constraints protect student, professor, and course identifiers.

## Slide 9 — Cypher query examples
- Find the courses taught by each professor.
- Retrieve the courses in which a selected student is enrolled.
- Count enrolled students for every course.
- Traverse prerequisite relationships and inspect course dependency paths.
- Six project queries were executed successfully.

## Slide 10 — Performance evaluation
- Benchmark table: `enrollment_events` with 100,000 records.
- Indexes: B-tree on event date, GIN on tags, and composite B-tree on student/year/date.
- Date-filter query: 5.960 ms before indexing and 1.783 ms after indexing.
- This measured query was about 70.1% faster in the observed test; before-index timings for the other two queries were not captured.

## Slide 11 — Validation and limitations
- PostgreSQL scripts and advanced features were exercised in the lab and an isolated test database.
- Neo4j node counts, relationship counts, constraints, and six queries were checked.
- Security is a teaching demonstration: production requires trusted authentication and broader RLS coverage.
- Reproducibility requires manual environment preparation; a dedicated Docker Compose deployment is not provided.

## Slide 12 — Conclusion and future work
- PostgreSQL provides reliable relational storage and transactional operations.
- Neo4j complements it with relationship-centric queries and graph traversal.
- Indexing reduced the measured date-filter query time in the test dataset.
- Future work: stronger authentication, broader security policies, synchronization, and larger benchmarks.
- Thank you — Questions?

## Suggested live demonstration order
1. Show PostgreSQL tables and row counts.
2. Call the student average function.
3. Show the view or materialized view.
4. Explain the registration procedure and row lock.
5. Show the RLS result under `student_user`.
6. Open Neo4j and run one relationship query and one prerequisite traversal.
7. Show the before/after EXPLAIN plans and index definitions.
