-- Composite index for common query pattern
CREATE INDEX transactions_workspace_type_date_idx
  ON tesote_transactions (workspace_id, transaction_type, occurred_at DESC)
  WHERE status = 'posted';  -- partial index for most common status

-- Covering index (index-only scan for common SELECT)
CREATE INDEX transactions_list_covering_idx
  ON tesote_transactions (workspace_id, occurred_at DESC)
  INCLUDE (id, amount_cents, description, transaction_type, status);

-- Expression index for case-insensitive search
CREATE INDEX transactions_description_lower_idx
  ON tesote_transactions (workspace_id, LOWER(description));

-- Bloom filter index for multi-column equality (low selectivity)
CREATE EXTENSION IF NOT EXISTS bloom;
CREATE INDEX transactions_bloom_idx
  ON tesote_transactions USING bloom (workspace_id, category_id, status);

-- BRIN index for very large append-only tables (small, fast range scans)
CREATE INDEX transactions_occurred_brin_idx
  ON tesote_transactions USING BRIN (occurred_at)
  WITH (pages_per_range = 128);
