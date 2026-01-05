-- VACUUM ANALYZE scripts and XID wraparound prevention

-- 1. Full VACUUM ANALYZE on all user tables (run from psql or cron)
DO $$
DECLARE
  tbl text;
BEGIN
  FOR tbl IN
    SELECT schemaname || '.' || tablename
    FROM pg_tables
    WHERE schemaname = 'public'
    ORDER BY tablename
  LOOP
    EXECUTE format('VACUUM (ANALYZE, VERBOSE) %s', tbl);
  END LOOP;
END;
$$;

-- 2. Monitor VACUUM progress (PostgreSQL 9.6+)
SELECT
  p.pid,
  p.phase,
  p.heap_blks_total,
  p.heap_blks_scanned,
  p.heap_blks_vacuumed,
  p.index_vacuum_count,
  p.num_dead_tuples,
  p.max_dead_tuples
FROM pg_stat_progress_vacuum p;

-- 3. XID wraparound monitoring — alert if age > 1 billion
SELECT
  datname,
  age(datfrozenxid) AS xid_age,
  2147483647 - age(datfrozenxid) AS xids_remaining
FROM pg_database
ORDER BY age(datfrozenxid) DESC;

-- Per-table XID age
SELECT
  schemaname,
  relname,
  age(relfrozenxid)                      AS xid_age,
  n_dead_tup,
  n_live_tup,
  last_vacuum,
  last_autovacuum
FROM pg_stat_user_tables
JOIN pg_class ON pg_class.relname = pg_stat_user_tables.relname
ORDER BY age(relfrozenxid) DESC
LIMIT 20;

-- 4. Emergency VACUUM FREEZE (for tables approaching XID wraparound)
-- Run when xid_age > 1.5 billion (200M before wraparound with default autovacuum_freeze_max_age)
-- VACUUM FREEZE transactions;   -- uncomment and target the right table

-- 5. Identify tables that need immediate VACUUM (high dead tuple ratio)
SELECT
  schemaname || '.' || relname AS table_name,
  n_dead_tup,
  n_live_tup,
  round(n_dead_tup::numeric / NULLIF(n_live_tup + n_dead_tup, 0) * 100, 1) AS dead_pct,
  last_autovacuum
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
ORDER BY dead_pct DESC;
