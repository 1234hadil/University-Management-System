-- ============================================================
-- Citus bonus: single-node versus distributed query comparison
-- Run after 01_prepare_data.sql.
-- Compare EXPLAIN ANALYZE execution times; do not copy old timings
-- from another machine because cache and hardware affect results.
-- ============================================================

\set ON_ERROR_STOP on
\timing on

\echo ''
\echo '============================================================'
\echo 'Q1 — Student-scoped query (distribution-key filter)'
\echo 'Expected behavior: Citus can prune to the shard for student_id 4242.'
\echo '============================================================'

\echo '--- Q1 / SINGLE-NODE TABLE (coordinator only) ---'
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT event_type, COUNT(*) AS event_count
FROM public.citus_bonus_single
WHERE student_id = 4242
  AND academic_year = '2026-2027'
  AND event_date >= TIMESTAMP '2024-01-01'
  AND event_date < TIMESTAMP '2026-01-01'
GROUP BY event_type
ORDER BY event_type;

\echo '--- Q1 / DISTRIBUTED TABLE (two workers) ---'
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT event_type, COUNT(*) AS event_count
FROM public.citus_bonus_distributed
WHERE student_id = 4242
  AND academic_year = '2026-2027'
  AND event_date >= TIMESTAMP '2024-01-01'
  AND event_date < TIMESTAMP '2026-01-01'
GROUP BY event_type
ORDER BY event_type;

\echo ''
\echo '============================================================'
\echo 'Q2 — Date-range aggregation (fan-out across distributed shards)'
\echo 'Expected behavior: all relevant shards participate.'
\echo '============================================================'

\echo '--- Q2 / SINGLE-NODE TABLE (coordinator only) ---'
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT event_type, COUNT(*) AS event_count
FROM public.citus_bonus_single
WHERE event_date >= TIMESTAMP '2024-07-01'
  AND event_date < TIMESTAMP '2024-10-01'
GROUP BY event_type
ORDER BY event_type;

\echo '--- Q2 / DISTRIBUTED TABLE (two workers) ---'
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
SELECT event_type, COUNT(*) AS event_count
FROM public.citus_bonus_distributed
WHERE event_date >= TIMESTAMP '2024-07-01'
  AND event_date < TIMESTAMP '2024-10-01'
GROUP BY event_type
ORDER BY event_type;

\echo ''
\echo '============================================================'
\echo 'Interpretation'
\echo '- Compare the Execution Time in each EXPLAIN ANALYZE plan.'
\echo '- Q1 filters on student_id, the distribution key (shard pruning).'
\echo '- Q2 omits student_id and therefore fans out across shards.'
\echo '- Distributed execution may be slower on only 100k rows because'
\echo '  network and coordination overhead can exceed parallelism gains.'
\echo '============================================================'
