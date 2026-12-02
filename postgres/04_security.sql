-- ============================================================
-- PostgreSQL security configuration
-- Run after the schema exists.
-- ============================================================

-- Create application roles only if they do not already exist.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'university_admin') THEN
        CREATE ROLE university_admin;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'professor_user') THEN
        CREATE ROLE professor_user;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'student_user') THEN
        CREATE ROLE student_user;
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public
TO university_admin, professor_user, student_user;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public
TO university_admin;

GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public
TO university_admin;

GRANT SELECT ON students, courses, enrollments, grades, course_assignments
TO professor_user;

GRANT SELECT ON students, courses, enrollments, grades
TO student_user;

-- Row-Level Security: a student role can read only the student row
-- matching the registration number supplied by the trusted application.
ALTER TABLE students ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS student_own_data ON students;

CREATE POLICY student_own_data
ON students
FOR SELECT
TO student_user
USING (
    registration_number =
    current_setting('app.student_registration', true)
);

-- Demonstration (run interactively, not as part of an automated script):
-- SET ROLE student_user;
-- SET app.student_registration = '2026001';
-- SELECT student_id, full_name, registration_number FROM students;
-- RESET ROLE;

-- Important security note:
-- A custom setting is suitable for this classroom demonstration only.
-- In production, the application must establish the identity securely;
-- users must not be able to choose or forge another student's registration number.
-- RLS here protects the students table only; related tables would need
-- their own policies to enforce row-level privacy throughout the application.

-- Professors can read all student records.
DROP POLICY IF EXISTS professor_read_students ON students;

CREATE POLICY professor_read_students
ON students
FOR SELECT
TO professor_user
USING (true);

-- Administrators can manage all student records.
DROP POLICY IF EXISTS admin_manage_students ON students;

CREATE POLICY admin_manage_students
ON students
FOR ALL
TO university_admin
USING (true)
WITH CHECK (true);
