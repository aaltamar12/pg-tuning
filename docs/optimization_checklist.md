# PostgreSQL Query Optimization Checklist

## Before Optimizing
- [ ] Measure first: `EXPLAIN (ANALYZE, BUFFERS)` on slow queries
- [ ] Check `pg_stat_statements` for top offenders
- [ ] Verify stats are current: `ANALYZE table_name`

## Index Strategy
- [ ] Composite index columns: equality first, then range/sort
- [ ] Partial indexes for filtered queries (status = 'active')
- [ ] Covering indexes for index-only scans
- [ ] Remove unused indexes (they slow writes)

## Query Patterns
- [ ] Avoid `SELECT *` — only fetch needed columns
- [ ] Use `LIMIT` with `ORDER BY` on indexed columns
- [ ] Prefer CTEs for readability, subqueries for performance (check planner)
- [ ] Use `NOT EXISTS` instead of `NOT IN` with NULLable columns
- [ ] Avoid functions on indexed columns in WHERE: `LOWER(email) = ?` → expression index

## Connection/Config
- [ ] Connection pooling (PgBouncer) for high concurrency
- [ ] `work_mem` for sort/hash operations
- [ ] `checkpoint_completion_target = 0.9`
- [ ] `effective_cache_size` = ~75% of RAM
