


CREATE OR REPLACE FUNCTION calculate_student_average(p_student_id INTEGER)
RETURNS NUMERIC(4,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_average NUMERIC(4,2);
BEGIN
    SELECT ROUND(AVG(g.score), 2)
    INTO v_average
    FROM enrollments e
    JOIN grades g ON g.enrollment_id = e.enrollment_id
    WHERE e.student_id = p_student_id
      AND g.grade_type = 'final';

    RETURN v_average;
END;
$$;


CREATE OR REPLACE FUNCTION check_student_pass(p_enrollment_id INTEGER)
RETURNS VARCHAR(20)
LANGUAGE plpgsql
AS $$
DECLARE
    v_score NUMERIC(4,2);
BEGIN
    SELECT score
    INTO v_score
    FROM grades
    WHERE enrollment_id = p_enrollment_id
      AND grade_type = 'final';

    IF NOT FOUND THEN
        RETURN 'No final grade';
    ELSIF v_score >= 10 THEN
        RETURN 'Passed';
    ELSE
        RETURN 'Failed';
    END IF;
END;
$$;


CREATE OR REPLACE FUNCTION update_grade_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_update_grade_timestamp
BEFORE UPDATE ON grades
FOR EACH ROW
EXECUTE FUNCTION update_grade_timestamp();



CREATE OR REPLACE PROCEDURE register_student(
    p_student_id INTEGER,
    p_course_id INTEGER,
    p_academic_year VARCHAR(9)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_capacity INTEGER;
    v_enrolled INTEGER;
BEGIN
    SELECT capacity
    INTO v_capacity
    FROM courses
    WHERE course_id = p_course_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Course does not exist';
    END IF;

    SELECT COUNT(*)
    INTO v_enrolled
    FROM enrollments
    WHERE course_id = p_course_id
      AND academic_year = p_academic_year
      AND status = 'active';

    IF v_enrolled >= v_capacity THEN
        RAISE EXCEPTION 'Course is full';
    END IF;

    INSERT INTO enrollments (student_id, course_id, academic_year, status)
    VALUES (p_student_id, p_course_id, p_academic_year, 'active');

    RAISE NOTICE 'Student registered successfully';
END;
$$;


CREATE OR REPLACE VIEW student_course_details AS
SELECT
    s.student_id,
    s.full_name AS student_name,
    c.course_id,
    c.course_code,
    c.title AS course_title,
    e.academic_year,
    e.status AS enrollment_status,
    p.full_name AS professor_name,
    g.score AS final_grade
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id
LEFT JOIN course_assignments ca
    ON ca.course_id = c.course_id
   AND ca.academic_year = e.academic_year
LEFT JOIN professors p ON p.professor_id = ca.professor_id
LEFT JOIN grades g
    ON g.enrollment_id = e.enrollment_id
   AND g.grade_type = 'final';


CREATE MATERIALIZED VIEW student_academic_summary AS
SELECT
    s.student_id,
    s.full_name AS student_name,
    COUNT(DISTINCT e.course_id) AS total_courses,
    ROUND(AVG(g.score), 2) AS average_score
FROM students s
LEFT JOIN enrollments e
    ON e.student_id = s.student_id
   AND e.status IN ('active', 'completed')
LEFT JOIN grades g
    ON g.enrollment_id = e.enrollment_id
   AND g.grade_type = 'final'
GROUP BY s.student_id, s.full_name;

