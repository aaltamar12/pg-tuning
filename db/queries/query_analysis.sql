-- EXPLAIN ANALYZE patterns for slow query investigation

-- 1. See execution plan with actual timings
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT id, amount_cents, description
FROM tesote_transactions
WHERE workspace_id = 'some-uuid'
  AND status = 'posted'
  AND occurred_at >= NOW() - INTERVAL '30 days'
ORDER BY occurred_at DESC
LIMIT 50;

-- 2. Find missing indexes (high seq scan cost)
SELECT
  schemaname,
  tablename,
  seq_scan,
  seq_tup_read,
  idx_scan,
  ROUND(100.0 * idx_scan / NULLIF(seq_scan + idx_scan, 0), 2) AS idx_hit_pct
FROM pg_stat_user_tables
WHERE seq_scan > 0
ORDER BY seq_tup_read DESC
LIMIT 20;

-- 3. Index usage stats
SELECT
  indexrelname,
  idx_scan,
  idx_tup_read,
  idx_tup_fetch
FROM pg_stat_user_indexes
WHERE relname = 'tesote_transactions'
ORDER BY idx_scan DESC;

-- 4. Slow queries from pg_stat_statements
SELECT
  query,
  calls,
  total_exec_time / calls AS avg_ms,
  rows / calls AS avg_rows,
  stddev_exec_time
FROM pg_stat_statements
WHERE query ILIKE '%tesote_transactions%'
ORDER BY avg_ms DESC
LIMIT 10;

-- 5. Table bloat
SELECT
  tablename,
  pg_size_pretty(pg_total_relation_size(tablename::REGCLASS)) AS total_size,
  pg_size_pretty(pg_relation_size(tablename::REGCLASS)) AS table_size,
  pg_size_pretty(pg_indexes_size(tablename::REGCLASS)) AS index_size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(tablename::REGCLASS) DESC
LIMIT 10;
