-- ============================================================
-- Citus bonus: prepare comparable local and distributed workloads
-- Run in the isolated ums_citus_bonus database on the coordinator.
-- This script only drops/recreates its two citus_bonus_* tables.
-- It never connects to or modifies the project's regular database.
-- ============================================================

\set ON_ERROR_STOP on

SELECT citus_version() AS citus_version;
SHOW server_version;

DROP TABLE IF EXISTS public.citus_bonus_distributed;
DROP TABLE IF EXISTS public.citus_bonus_single;

CREATE TABLE public.citus_bonus_single (
    student_id INTEGER NOT NULL,
    event_id BIGINT NOT NULL,
    course_id INTEGER NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    event_type VARCHAR(30) NOT NULL
        CHECK (event_type IN ('ENROLLED', 'DROPPED', 'COMPLETED', 'GRADE_UPDATED')),
    event_date TIMESTAMP NOT NULL,
    tags TEXT[] NOT NULL,
    metadata JSONB NOT NULL,
    PRIMARY KEY (student_id, event_id)
);

-- Identical schema and constraints for a fair single-node/distributed test.
-- The composite primary key includes student_id, the distribution key.
CREATE TABLE public.citus_bonus_distributed
    (LIKE public.citus_bonus_single INCLUDING ALL);

SET citus.shard_count = 32;
SET citus.shard_replication_factor = 1;

SELECT create_distributed_table(
    'public.citus_bonus_distributed',
    'student_id'
);

-- Generate the same deterministic 100,000-row synthetic workload in both
-- tables. IDs are synthetic and intentionally do not reference the six-row
-- classroom seed tables; this benchmark remains isolated from core data.
INSERT INTO public.citus_bonus_single (
    student_id, event_id, course_id, academic_year, event_type,
    event_date, tags, metadata
)
SELECT
    ((gs - 1) % 10000 + 1)::INTEGER,
    gs::BIGINT,
    ((gs - 1) % 1000 + 1)::INTEGER,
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
FROM generate_series(1, 100000) AS series(gs);

INSERT INTO public.citus_bonus_distributed (
    student_id, event_id, course_id, academic_year, event_type,
    event_date, tags, metadata
)
SELECT
    ((gs - 1) % 10000 + 1)::INTEGER,
    gs::BIGINT,
    ((gs - 1) % 1000 + 1)::INTEGER,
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
FROM generate_series(1, 100000) AS series(gs);

-- Equivalent indexes are applied to both tables.
CREATE INDEX idx_citus_single_event_date
    ON public.citus_bonus_single USING BTREE (event_date);
CREATE INDEX idx_citus_single_tags
    ON public.citus_bonus_single USING GIN (tags);
CREATE INDEX idx_citus_single_student_year_date
    ON public.citus_bonus_single
    USING BTREE (student_id, academic_year, event_date DESC);

CREATE INDEX idx_citus_dist_event_date
    ON public.citus_bonus_distributed USING BTREE (event_date);
CREATE INDEX idx_citus_dist_tags
    ON public.citus_bonus_distributed USING GIN (tags);
CREATE INDEX idx_citus_dist_student_year_date
    ON public.citus_bonus_distributed
    USING BTREE (student_id, academic_year, event_date DESC);

ANALYZE public.citus_bonus_single;
ANALYZE public.citus_bonus_distributed;

\echo '--- Row counts: both tables must contain 100000 rows ---'
SELECT 'single-node coordinator table' AS dataset, COUNT(*) AS event_count
FROM public.citus_bonus_single
UNION ALL
SELECT 'distributed Citus table', COUNT(*)
FROM public.citus_bonus_distributed;

\echo '--- Active Citus workers ---'
SELECT * FROM citus_get_active_worker_nodes();

\echo '--- Distributed shard count ---'
SELECT logicalrelid::TEXT AS distributed_table, COUNT(*) AS shard_count
FROM pg_dist_shard
WHERE logicalrelid = 'public.citus_bonus_distributed'::REGCLASS
GROUP BY logicalrelid;
