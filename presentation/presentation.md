# Presentation — University Management System
## Suggested 12-slide structure

### Slide 1 — Title
- University Management System
- Polyglot Persistence Capstone
- Course, academic year, institution and authors

### Slide 2 — Problem and objectives
- University data involves students, professors, courses and grades.
- Need reliable structured records and relationship exploration.
- Goal: combine relational and graph storage.

### Slide 3 — Technology choices
- PostgreSQL: transactional relational backbone.
- Neo4j: graph representation for connected entities.
- Docker course lab environment.

### Slide 4 — PostgreSQL relational schema
- Show the ER diagram.
- Explain seven core tables.
- Highlight the two many-to-many associative tables.

### Slide 5 — PostgreSQL data modeling
- Primary and foreign keys.
- CHECK and UNIQUE constraints.
- Composite type `contact_info`.
- Array column `courses.topics`.
- Explain why inheritance was not used.

### Slide 6 — PL/pgSQL features
- `calculate_student_average`
- `check_student_pass`
- Grade timestamp trigger.
- Explain one function and the trigger demonstration.

### Slide 7 — Concurrency and registration
- Explain course capacity.
- Show the `SELECT ... FOR UPDATE` operation.
- Explain the check-then-insert race and how locking serializes procedure calls.
- Mention that direct inserts must be restricted.

### Slide 8 — Views and security
- Standard view and materialized view.
- Three roles.
- GRANT/REVOKE.
- RLS demonstration and its classroom limitation.

### Slide 9 — Neo4j graph model
- Student, Professor and Course nodes.
- ENROLLED_IN, TEACHES and PREREQUISITE_OF relationships.
- Explain why graph traversal is useful.

### Slide 10 — Neo4j queries
- Show examples: courses for a student, students per course, prerequisites.
- Show one traversal query and its result.

### Slide 11 — Performance evaluation
- 100,000 event records.
- Three representative query patterns.
- B-tree, GIN and composite B-tree indexes.
- Before/after execution time chart.

### Slide 12 — Conclusion and future work
- PostgreSQL and Neo4j serve complementary workloads.
- Indexing improved measured read performance.
- Future work: stronger authentication, broader RLS, synchronization and larger benchmarks.
- Questions.

## Suggested live demonstration order
1. Show PostgreSQL tables and row counts.
2. Call the student average function.
3. Show the view or materialized view.
4. Explain the registration procedure and row lock.
5. Show the RLS result under `student_user`.
6. Open Neo4j and run one relationship query and one prerequisite traversal.
7. Show the before/after EXPLAIN plans and index definitions.
