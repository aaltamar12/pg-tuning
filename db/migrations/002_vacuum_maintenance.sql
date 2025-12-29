-- Custom autovacuum settings for high-write tables
ALTER TABLE tesote_transactions SET (
  autovacuum_vacuum_scale_factor = 0.01,  -- vacuum after 1% change (vs 20% default)
  autovacuum_analyze_scale_factor = 0.005,
  autovacuum_vacuum_cost_delay = 2        -- ms between pages during vacuum
);

-- Freeze old transactions to prevent XID wraparound
ALTER TABLE tesote_transactions SET (
  autovacuum_freeze_max_age = 150000000   -- more aggressive than 200M default
);
