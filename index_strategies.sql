-- Index strategies: partial, covering, BRIN
-- Fix: original partial index predicate used status != 'completed' which is not immutable
--      when values are cast — use = for stable single-value predicates

-- 1. Partial index: only index pending transactions (hot subset)
-- Fix: avoid != predicate — planner often can't use it; index on the hot value instead
DROP INDEX IF EXISTS idx_transactions_pending;
CREATE INDEX idx_transactions_pending
  ON transactions (workspace_id, created_at DESC)
  WHERE status = 'pending';
-- Query that uses it:
-- SELECT * FROM transactions WHERE status = 'pending' AND workspace_id = 1 ORDER BY created_at DESC LIMIT 50;

-- 2. Covering index (INCLUDE): avoid heap fetch for common query
CREATE INDEX IF NOT EXISTS idx_transactions_workspace_covering
  ON transactions (workspace_id, created_at DESC)
  INCLUDE (amount_cents, status);
-- Index-only scan: no heap fetch needed for: SELECT amount_cents, status FROM transactions WHERE workspace_id = 1

-- 3. BRIN index: efficient for append-only / naturally ordered tables
-- Much smaller than B-tree; good for time-series where rows are inserted in order
CREATE INDEX IF NOT EXISTS idx_transactions_brin_created
  ON transactions USING BRIN (created_at)
  WITH (pages_per_range = 128);

-- 4. Check index size vs. B-tree
SELECT
  indexname,
  pg_size_pretty(pg_relation_size(indexname::regclass)) AS index_size,
  indexdef
FROM pg_indexes
WHERE tablename = 'transactions'
ORDER BY pg_relation_size(indexname::regclass) DESC;
