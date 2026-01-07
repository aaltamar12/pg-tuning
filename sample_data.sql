-- Sample data for tuning demos — simulate high-write table

CREATE TABLE IF NOT EXISTS transactions (
  id           BIGSERIAL    PRIMARY KEY,
  workspace_id INT          NOT NULL,
  amount_cents BIGINT       NOT NULL,
  status       TEXT         NOT NULL DEFAULT 'pending',
  category     TEXT,
  created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
  updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Bulk insert 100k rows
INSERT INTO transactions (workspace_id, amount_cents, status, category, created_at)
SELECT
  (1 + (gs.n % 10))::int,
  (100 + (random() * 100000))::int,
  (ARRAY['pending','completed','failed'])[1 + (gs.n % 3)],
  (ARRAY['payroll','revenue','expense','transfer'])[1 + (gs.n % 4)],
  now() - ((365 - (gs.n / 275)) || ' days')::interval
FROM generate_series(1, 100000) AS gs(n);

-- Simulate UPDATE churn to create dead tuples
UPDATE transactions SET status = 'completed' WHERE status = 'pending' AND id % 7 = 0;
UPDATE transactions SET status = 'failed'    WHERE status = 'pending' AND id % 11 = 0;

-- Run ANALYZE after bulk load
ANALYZE transactions;
