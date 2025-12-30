-- Per-table autovacuum tuning for high-write tables
ALTER TABLE transactions SET (
  autovacuum_vacuum_scale_factor    = 0.01,
  autovacuum_analyze_scale_factor   = 0.005,
  autovacuum_vacuum_cost_delay      = 2,
  autovacuum_vacuum_threshold       = 50
);

-- Monitor bloat
SELECT schemaname, tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS total_size,
  n_dead_tup, last_autovacuum::DATE
FROM pg_stat_user_tables
WHERE n_dead_tup > 10000
ORDER BY n_dead_tup DESC;
