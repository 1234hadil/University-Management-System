// Create Student nodes.
UNWIND [
  {id: 1, registration_number: '2026001', name: 'Amine Benali', department: 'Computer Science'},
  {id: 2, registration_number: '2026002', name: 'Sara Mansouri', department: 'Computer Science'},
  {id: 3, registration_number: '2026003', name: 'Yacine Haddad', department: 'Mathematics'},
  {id: 4, registration_number: '2026004', name: 'Lina Boudiaf', department: 'Mathematics'},
  {id: 5, registration_number: '2026005', name: 'Karim Saidi', department: 'Physics'},
  {id: 6, registration_number: '2026006', name: 'Nour Khelifi', department: 'Electronics'}
] AS row
MERGE (s:Student {student_id: row.id})
SET s.registration_number = row.registration_number,
    s.name = row.name,
    s.department = row.department;

// Create Professor nodes.
UNWIND [
  {id: 1, employee_number: 'P001', name: 'Dr. Ahmed Rahmani'},
  {id: 2, employee_number: 'P002', name: 'Dr. Nadia Benyahia'},
  {id: 3, employee_number: 'P003', name: 'Dr. Mourad Kaci'},
  {id: 4, employee_number: 'P004', name: 'Dr. Samira Amrani'}
] AS row
MERGE (p:Professor {professor_id: row.id})
SET p.employee_number = row.employee_number,
    p.name = row.name;

// Create Course nodes.
UNWIND [
  {id: 1, code: 'CS101', title: 'Database Systems', department: 'Computer Science'},
  {id: 2, code: 'CS102', title: 'Algorithms', department: 'Computer Science'},
  {id: 3, code: 'CS103', title: 'Operating Systems', department: 'Computer Science'},
  {id: 4, code: 'MATH101', title: 'Linear Algebra', department: 'Mathematics'},
  {id: 5, code: 'MATH102', title: 'Statistics', department: 'Mathematics'},
  {id: 6, code: 'PHY101', title: 'General Physics', department: 'Physics'}
] AS row
MERGE (c:Course {course_id: row.id})
SET c.course_code = row.code,
    c.title = row.title,
    c.department = row.department;
