# pg-tuning

PostgreSQL query and instance tuning — indexes, VACUUM, autovacuum, EXPLAIN, bloat.

## Patterns demonstrated

- **Partial indexes**: filter hot subset, reduce index size
- **Covering indexes** (`INCLUDE`): index-only scan without heap fetch
- **BRIN indexes**: for physically ordered append-only tables (time-series)
- **Autovacuum tuning**: per-table `toast.autovacuum_*` settings for high-write tables
- **VACUUM ANALYZE** scripts with progress monitoring
- **Bloat queries**: dead tuple ratio, bloat size estimates
- **XID wraparound prevention**: monitor oldest XID, emergency VACUUM FREEZE

## How to run

```bash
# Prerequisites: PostgreSQL 15+
psql -U postgres -f db/schema.sql
psql -U postgres -f sample_data.sql
psql -U postgres -f index_strategies.sql
psql -U postgres -f vacuum_tuning.sql
psql -U postgres -f vacuum_analyze_scripts.sql
```

## Files

| File | Purpose |
|------|---------|
| `index_strategies.sql` | Partial, covering, BRIN index patterns |
| `vacuum_tuning.sql` | Per-table autovacuum settings + bloat monitoring |
| `vacuum_analyze_scripts.sql` | VACUUM scripts + XID wraparound prevention |
| `sample_data.sql` | High-write table seed for tuning demos |
