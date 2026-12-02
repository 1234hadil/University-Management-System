CREATE TYPE contact_info AS (
    phone_number VARCHAR(20),
    emergency_contact VARCHAR(100)
);

CREATE TABLE departments (
    department_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    office_location VARCHAR(100)
);

CREATE TABLE students (
    student_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    registration_number VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    birth_date DATE,
    enrollment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    department_id INTEGER NOT NULL,
    contact_details contact_info,
    CONSTRAINT fk_student_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

CREATE TABLE professors (
    professor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_number VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    hire_date DATE NOT NULL DEFAULT CURRENT_DATE,
    department_id INTEGER NOT NULL,
    CONSTRAINT fk_professor_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

CREATE TABLE courses (
    course_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_code VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    credits INTEGER NOT NULL CHECK (credits BETWEEN 1 AND 10),
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 6),
    capacity INTEGER NOT NULL DEFAULT 30 CHECK (capacity > 0),
    department_id INTEGER NOT NULL,
    topics TEXT[],
    CONSTRAINT fk_course_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

CREATE TABLE course_assignments (
    assignment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    professor_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    assigned_at DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_assignment_professor FOREIGN KEY (professor_id)
        REFERENCES professors(professor_id),
    CONSTRAINT fk_assignment_course FOREIGN KEY (course_id)
        REFERENCES courses(course_id),
    CONSTRAINT uq_professor_course_year
        UNIQUE (professor_id, course_id, academic_year)
);

CREATE TABLE enrollments (
    enrollment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    enrollment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    CONSTRAINT fk_enrollment_student FOREIGN KEY (student_id)
        REFERENCES students(student_id),
    CONSTRAINT fk_enrollment_course FOREIGN KEY (course_id)
        REFERENCES courses(course_id),
    CONSTRAINT chk_enrollment_status
        CHECK (status IN ('active', 'completed', 'withdrawn')),
    CONSTRAINT uq_student_course_year
        UNIQUE (student_id, course_id, academic_year)
);

CREATE TABLE grades (
    grade_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    enrollment_id INTEGER NOT NULL,
    score NUMERIC(4,2) NOT NULL,
    grade_type VARCHAR(20) NOT NULL DEFAULT 'final',
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_grade_enrollment FOREIGN KEY (enrollment_id)
        REFERENCES enrollments(enrollment_id),
    CONSTRAINT chk_grade_score CHECK (score BETWEEN 0 AND 20),
    CONSTRAINT chk_grade_type CHECK (grade_type IN ('exam', 'assignment', 'final')),
    CONSTRAINT uq_enrollment_grade_type UNIQUE (enrollment_id, grade_type)
);
