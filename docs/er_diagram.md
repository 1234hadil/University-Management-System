# Entity-Relationship Diagram

The following ER diagram represents the seven core PostgreSQL tables documented in the project report.

```mermaid
erDiagram
    DEPARTMENTS {
        int department_id PK
        varchar department_name UK
        varchar building
    }
    STUDENTS {
        int student_id PK
        int department_id FK
        varchar registration_number UK
        varchar first_name
        varchar last_name
        varchar email
        contact_info contact
    }
    PROFESSORS {
        int professor_id PK
        int department_id FK
        varchar employee_number UK
        varchar first_name
        varchar last_name
        varchar email
    }
    COURSES {
        int course_id PK
        int department_id FK
        varchar course_code UK
        varchar course_name
        int credits
        int capacity
        int semester
        text_array topics
    }
    COURSE_ASSIGNMENTS {
        int assignment_id PK
        int professor_id FK
        int course_id FK
        varchar academic_year
        date assigned_at
    }
    ENROLLMENTS {
        int enrollment_id PK
        int student_id FK
        int course_id FK
        varchar academic_year
        varchar status
        date enrollment_date
    }
    GRADES {
        int grade_id PK
        int enrollment_id FK
        numeric grade_value
        varchar grade_type
        timestamp updated_at
    }

    DEPARTMENTS ||--o{ STUDENTS : has
    DEPARTMENTS ||--o{ PROFESSORS : employs
    DEPARTMENTS ||--o{ COURSES : offers
    PROFESSORS ||--o{ COURSE_ASSIGNMENTS : receives
    COURSES ||--o{ COURSE_ASSIGNMENTS : has
    STUDENTS ||--o{ ENROLLMENTS : makes
    COURSES ||--o{ ENROLLMENTS : receives
    ENROLLMENTS ||--o{ GRADES : has
```

## Relationship notes

- A department can have many students, professors, and courses; each of those records belongs to one department.
- Professors and courses have a many-to-many relationship resolved by `course_assignments`.
- Students and courses have a many-to-many relationship resolved by `enrollments`.
- Grades are recorded against an enrollment.
- The diagram shows the logical core schema. Exact column types and optionality should be checked against the SQL DDL before any production migration.
