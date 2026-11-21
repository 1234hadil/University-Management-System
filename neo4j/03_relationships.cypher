// Student-course enrollment relationships (10).
UNWIND [
  {student: 1, course: 1}, {student: 1, course: 2},
  {student: 2, course: 1}, {student: 2, course: 3},
  {student: 3, course: 4}, {student: 3, course: 5},
  {student: 4, course: 4}, {student: 4, course: 5},
  {student: 5, course: 6}, {student: 6, course: 1}
] AS row
MATCH (s:Student {student_id: row.student})
MATCH (c:Course {course_id: row.course})
MERGE (s)-[r:ENROLLED_IN {academic_year: '2026-2027'}]->(c)
SET r.status = 'active';

// Professor-course teaching relationships (6).
UNWIND [
  {professor: 1, course: 1}, {professor: 1, course: 2},
  {professor: 2, course: 3}, {professor: 3, course: 4},
  {professor: 3, course: 5}, {professor: 4, course: 6}
] AS row
MATCH (p:Professor {professor_id: row.professor})
MATCH (c:Course {course_id: row.course})
MERGE (p)-[r:TEACHES {academic_year: '2026-2027'}]->(c);

// Illustrative prerequisite relationships (3).
MATCH (database:Course {course_id: 1})
MATCH (algorithms:Course {course_id: 2})
MATCH (operating_systems:Course {course_id: 3})
MATCH (linear_algebra:Course {course_id: 4})
MATCH (statistics:Course {course_id: 5})
MERGE (database)-[:PREREQUISITE_OF]->(operating_systems)
MERGE (algorithms)-[:PREREQUISITE_OF]->(operating_systems)
MERGE (linear_algebra)-[:PREREQUISITE_OF]->(statistics);
