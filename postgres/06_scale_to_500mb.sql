-- ============================================================
-- Optional PostgreSQL scale-up experiment: target database size 500 MB
-- Run ONLY after 01_schema.sql through 05_performance.sql.
-- This does not change the 100,000-row baseline benchmark script.
--
-- It appends realistic synthetic enrollment audit events in small batches
-- until the CURRENT database reaches at least 500 MB.
-- Safe to rerun: if the database is already >= 500 MB, no rows are added.
--
-- Run in the intended project database, for example:
--   psql -U postgres -d ums_clean -f postgres/06_scale_to_500mb.sql
--
-- This is an optional size/scalability demonstration, not a replacement
-- for the required 100,000-row performance experiment.
-- ============================================================

DO $$
DECLARE
    target_bytes BIGINT := 500 * 1024 * 1024;
    batch_size   INTEGER := 5000;
    next_seq     BIGINT;
    inserted     INTEGER;
    current_size BIGINT;
BEGIN
    IF to_regclass('public.enrollment_events') IS NULL THEN
        RAISE EXCEPTION
            'enrollment_events does not exist. Run scripts 01-05 first.';
    END IF;

    SELECT COALESCE(MAX(event_id), 0) + 1
    INTO next_seq
    FROM public.enrollment_events;

    current_size := pg_database_size(current_database());

    RAISE NOTICE 'Starting database size: % MB',
        ROUND(current_size / 1024.0 / 1024.0, 2);

    WHILE current_size < target_bytes LOOP
        INSERT INTO public.enrollment_events (
            student_id,
            course_id,
            academic_year,
            event_type,
            event_date,
            tags,
            metadata
        )
        SELECT
            ((g - 1) % 6 + 1)::INTEGER,
            ((g - 1) % 6 + 1)::INTEGER,
            CASE WHEN g % 2 = 0 THEN '2026-2027' ELSE '2025-2026' END,
            CASE
                WHEN g % 4 = 0 THEN 'ENROLLED'
                WHEN g % 4 = 1 THEN 'GRADE_UPDATED'
                WHEN g % 4 = 2 THEN 'COMPLETED'
                ELSE 'DROPPED'
            END,
            TIMESTAMP '2024-01-01'
                + (g % 730) * INTERVAL '1 day'
                + (g % 24) * INTERVAL '1 hour',
            CASE
                WHEN g % 100 = 0
                    THEN ARRAY['manual_review', 'late_registration']
                WHEN g % 2 = 0
                    THEN ARRAY['online', 'approved']
                ELSE ARRAY['online', 'regular']
            END,
            jsonb_build_object(
                'source', CASE WHEN g % 2 = 0 THEN 'web' ELSE 'mobile' END,
                'sequence_number', g,
                'priority', CASE WHEN g % 10 = 0 THEN 'high' ELSE 'normal' END,
                'batch', 'scale-up-500mb',
                'audit_context', repeat(md5(g::TEXT), 8)
            )
        FROM generate_series(next_seq, next_seq + batch_size - 1) AS s(g);

        GET DIAGNOSTICS inserted = ROW_COUNT;
        next_seq := next_seq + inserted;

        current_size := pg_database_size(current_database());

        RAISE NOTICE 'Inserted % rows; database size: % MB',
            inserted,
            ROUND(current_size / 1024.0 / 1024.0, 2);
    END LOOP;

    RAISE NOTICE 'Target reached. Final database size: % MB',
        ROUND(current_size / 1024.0 / 1024.0, 2);
END
$$;

ANALYZE public.enrollment_events;

SELECT
    current_database() AS database_name,
    pg_size_pretty(pg_database_size(current_database())) AS database_size,
    COUNT(*) AS total_enrollment_events,
    pg_size_pretty(pg_total_relation_size('public.enrollment_events'))
        AS enrollment_events_total_size
FROM public.enrollment_events;
