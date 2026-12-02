# Entity-Relationship Diagram

Logical overview of the seven core PostgreSQL tables and their relationships.

```mermaid
flowchart TD
    D["departments"]
    S["students"]
    P["professors"]
    C["courses"]
    CA["course_assignments"]
    E["enrollments"]
    G["grades"]

    D -->|"1 to many"| S
    D -->|"1 to many"| P
    D -->|"1 to many"| C
    P -->|"1 to many"| CA
    C -->|"1 to many"| CA
    S -->|"1 to many"| E
    C -->|"1 to many"| E
    E -->|"1 to many"| G
```

## Relationship notes

- A department can have many students, professors, and courses; each record belongs to one department.
- Professors and courses have a many-to-many relationship resolved by `course_assignments`.
- Students and courses have a many-to-many relationship resolved by `enrollments`.
- Grades are recorded against an enrollment.
- This is a logical relationship diagram, not a replacement for the exact SQL DDL.
