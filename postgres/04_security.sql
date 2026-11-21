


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
