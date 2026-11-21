

INSERT INTO departments (name, office_location) VALUES
('Computer Science', 'Block A'),
('Mathematics', 'Block B'),
('Physics', 'Block C'),
('Electronics', 'Block D');

INSERT INTO students
(registration_number, full_name, email, department_id, contact_details)
VALUES
('2026001', 'Amine Benali', 'amine.benali@example.edu', 1,
 ROW('0550000001', 'Family contact 1')::contact_info),
('2026002', 'Sara Mansouri', 'sara.mansouri@example.edu', 1,
 ROW('0550000002', 'Family contact 2')::contact_info),
('2026003', 'Yacine Haddad', 'yacine.haddad@example.edu', 2,
 ROW('0550000003', 'Family contact 3')::contact_info),
('2026004', 'Lina Boudiaf', 'lina.boudiaf@example.edu', 2,
 ROW('0550000004', 'Family contact 4')::contact_info),
('2026005', 'Karim Saidi', 'karim.saidi@example.edu', 3,
 ROW('0550000005', 'Family contact 5')::contact_info),
('2026006', 'Nour Khelifi', 'nour.khelifi@example.edu', 4,
 ROW('0550000006', 'Family contact 6')::contact_info);

INSERT INTO professors
(employee_number, full_name, email, department_id)
VALUES
('P001', 'Dr. Ahmed Rahmani', 'ahmed.rahmani@example.edu', 1),
('P002', 'Dr. Nadia Benyahia', 'nadia.benyahia@example.edu', 1),
('P003', 'Dr. Mourad Kaci', 'mourad.kaci@example.edu', 2),
('P004', 'Dr. Samira Amrani', 'samira.amrani@example.edu', 3);

INSERT INTO courses
(course_code, title, description, credits, semester, capacity, department_id, topics)
VALUES
('CS101', 'Database Systems', 'Relational databases and SQL', 4, 1, 30, 1,
 ARRAY['SQL', 'Relational Modeling', 'Normalization']),
('CS102', 'Algorithms', 'Fundamental algorithms and complexity', 4, 2, 30, 1,
 ARRAY['Sorting', 'Searching', 'Graph Algorithms']),
('CS103', 'Operating Systems', 'Processes, memory and file systems', 3, 3, 30, 1,
 ARRAY['Processes', 'Memory Management', 'File Systems']),
('MATH101', 'Linear Algebra', 'Vectors and matrices', 3, 1, 30, 2,
 ARRAY['Vectors', 'Matrices', 'Linear Transformations']),
('MATH102', 'Statistics', 'Probability and descriptive statistics', 3, 2, 30, 2,
 ARRAY['Probability', 'Descriptive Statistics', 'Distributions']),
('PHY101', 'General Physics', 'Mechanics and energy', 4, 1, 30, 3,
 ARRAY['Mechanics', 'Motion', 'Energy']);

INSERT INTO course_assignments (professor_id, course_id, academic_year) VALUES
(1, 1, '2026-2027'),
(1, 2, '2026-2027'),
(2, 3, '2026-2027'),
(3, 4, '2026-2027'),
(3, 5, '2026-2027'),
(4, 6, '2026-2027');

INSERT INTO enrollments
(student_id, course_id, academic_year, status)
VALUES
(1, 1, '2026-2027', 'active'),
(1, 2, '2026-2027', 'active'),
(2, 1, '2026-2027', 'active'),
(2, 3, '2026-2027', 'active'),
(3, 4, '2026-2027', 'active'),
(3, 5, '2026-2027', 'active'),
(4, 4, '2026-2027', 'active'),
(4, 5, '2026-2027', 'active'),
(5, 6, '2026-2027', 'active'),
(6, 1, '2026-2027', 'active');

INSERT INTO grades (enrollment_id, score, grade_type) VALUES
(1, 17.00, 'final'),
(2, 14.00, 'final'),
(3, 17.00, 'final'),
(4, 13.50, 'final'),
(5, 15.00, 'final'),
(6, 12.50, 'final'),
(7, 18.00, 'final'),
(8, 14.50, 'final'),
(9, 16.00, 'final'),
(10, 15.50, 'final');


SELECT 'departments' AS table_name, COUNT(*) AS row_count FROM departments
UNION ALL SELECT 'students', COUNT(*) FROM students
UNION ALL SELECT 'professors', COUNT(*) FROM professors
UNION ALL SELECT 'courses', COUNT(*) FROM courses
UNION ALL SELECT 'course_assignments', COUNT(*) FROM course_assignments
UNION ALL SELECT 'enrollments', COUNT(*) FROM enrollments
UNION ALL SELECT 'grades', COUNT(*) FROM grades;
