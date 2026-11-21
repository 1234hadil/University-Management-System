// Query 1: professors and the courses they teach.
MATCH (p:Professor)-[:TEACHES]->(c:Course)
RETURN p.name AS professor, collect(c.title) AS courses
ORDER BY professor;

// Query 2: courses taken by one student.
MATCH (s:Student {student_id: 1})-[:ENROLLED_IN]->(c:Course)
RETURN s.name AS student, c.course_code AS course_code, c.title AS course
ORDER BY course_code;

// Query 3: number of enrolled students per course.
MATCH (s:Student)-[:ENROLLED_IN]->(c:Course)
RETURN c.course_code AS course_code, c.title AS course,
       count(s) AS student_count
ORDER BY course_code;

// Query 4: direct prerequisites of Operating Systems (CS103).
MATCH (prerequisite:Course)-[:PREREQUISITE_OF]->(target:Course {course_id: 3})
RETURN prerequisite.course_code AS prerequisite_code,
       prerequisite.title AS prerequisite;

// Query 5: traverse prerequisite paths leading to CS103.
MATCH path = (prerequisite:Course)-[:PREREQUISITE_OF*1..3]->
             (target:Course {course_id: 3})
RETURN path;

// Query 6: professor, course and enrolled students using aggregation.
MATCH (p:Professor)-[:TEACHES]->(c:Course)
OPTIONAL MATCH (s:Student)-[:ENROLLED_IN]->(c)
RETURN p.name AS professor,
       c.course_code AS course,
       collect(DISTINCT s.name) AS students,
       count(DISTINCT s) AS student_count
ORDER BY professor, course;

// Verification: node and relationship counts.
MATCH (n) RETURN labels(n) AS node_labels, count(*) AS total_nodes;
MATCH ()-[r]->() RETURN type(r) AS relationship_type, count(*) AS total_relationships;
