
CREATE TABLE enrollment_events (
    event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id INTEGER NOT NULL REFERENCES courses(course_id),
    academic_year VARCHAR(9) NOT NULL,
    event_type VARCHAR(30) NOT NULL
        CHECK (event_type IN ('ENROLLED', 'DROPPED', 'COMPLETED', 'GRADE_UPDATED')),
    event_date TIMESTAMP NOT NULL,
    tags TEXT[] NOT NULL,
    metadata JSONB NOT NULL
);

INSERT INTO enrollment_events (
    student_id, course_id, academic_year, event_type,
    event_date, tags, metadata
)
SELECT
    (gs % 6) + 1,
    (gs % 6) + 1,
    CASE WHEN gs % 2 = 0 THEN '2026-2027' ELSE '2025-2026' END,
    CASE
        WHEN gs % 4 = 0 THEN 'ENROLLED'
        WHEN gs % 4 = 1 THEN 'GRADE_UPDATED'
        WHEN gs % 4 = 2 THEN 'COMPLETED'
        ELSE 'DROPPED'
    END,
    TIMESTAMP '2024-01-01'
        + (gs % 730) * INTERVAL '1 day'
        + (gs % 24) * INTERVAL '1 hour',
    CASE
        WHEN gs % 100 = 0 THEN ARRAY['manual_review', 'late_registration']
        WHEN gs % 2 = 0 THEN ARRAY['online', 'approved']
        ELSE ARRAY['online', 'regular']
    END,
    jsonb_build_object(
        'source', CASE WHEN gs % 2 = 0 THEN 'web' ELSE 'mobile' END,
        'sequence_number', gs,
        'priority', CASE WHEN gs % 10 = 0 THEN 'high' ELSE 'normal' END
    )
FROM generate_series(1, 100000) AS gs;

ANALYZE enrollment_events;

SELECT COUNT(*) AS total_events FROM enrollment_events;




EXPLAIN (ANALYZE, BUFFERS)
SELECT event_type, COUNT(*) AS total_events
FROM enrollment_events
WHERE event_date >= TIMESTAMP '2024-01-10'
  AND event_date < TIMESTAMP '2024-01-17'
GROUP BY event_type
ORDER BY event_type;


EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*) AS manual_review_events
FROM enrollment_events
WHERE tags @> ARRAY['manual_review'];



EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, course_id, event_type, event_date
FROM enrollment_events
WHERE student_id = 3
  AND academic_year = '2026-2027'
ORDER BY event_date DESC
LIMIT 20;



CREATE INDEX idx_events_event_date
ON enrollment_events USING BTREE (event_date);

CREATE INDEX idx_events_tags
ON enrollment_events USING GIN (tags);

CREATE INDEX idx_events_student_year_date
ON enrollment_events
USING BTREE (student_id, academic_year, event_date DESC);

ANALYZE enrollment_events;



EXPLAIN (ANALYZE, BUFFERS)
SELECT event_type, COUNT(*) AS total_events
FROM enrollment_events
WHERE event_date >= TIMESTAMP '2024-01-10'
  AND event_date < TIMESTAMP '2024-01-17'
GROUP BY event_type
ORDER BY event_type;

EXPLAIN (ANALYZE, BUFFERS)
SELECT COUNT(*) AS manual_review_events
FROM enrollment_events
WHERE tags @> ARRAY['manual_review'];

EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id, course_id, event_type, event_date
FROM enrollment_events
WHERE student_id = 3
  AND academic_year = '2026-2027'
ORDER BY event_date DESC
LIMIT 20;



SELECT COUNT(*) AS total_events FROM enrollment_events;

SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename = 'enrollment_events'
ORDER BY indexname;

SELECT
    pg_size_pretty(pg_total_relation_size('enrollment_events')) AS total_size,
    pg_size_pretty(pg_relation_size('enrollment_events')) AS table_size,
    pg_size_pretty(pg_indexes_size('enrollment_events')) AS indexes_size;

-- Expected experiment results from the completed lab run:
-- Q1: 5.922 ms before, 0.485 ms after.
-- Q2: 16.925 ms before, 2.180 ms after.
-- Q3: 9.424 ms before, 0.280 ms after.
-- These timings are observations from one run and can vary by machine/cache.
