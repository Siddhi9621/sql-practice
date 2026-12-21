# sql-practice

Practical SQL query examples covering filtering, aggregations, joins, window functions, and data quality checks. The examples use a simple operations/incident theme.

## Files

| File | Topics |
| --- | --- |
| `01_filtering_and_aggregations.sql` | `WHERE`, `GROUP BY`, `HAVING`, `CASE` |
| `02_joins_and_window_functions.sql` | `INNER JOIN`, `LEFT JOIN`, CTEs, `ROW_NUMBER`, `RANK`, running totals |
| `03_data_quality_and_ops_checks.sql` | Duplicate detection, null checks, SLA and anomaly checks |

## Assumed tables

```
incidents   (ticket_id, site_id, site, category, severity, status,
             downtime_minutes, opened_at, resolved_at, resolved_by)
sites       (site_id, site_name, region)
engineers   (engineer_id, engineer_name, team)
assignments (ticket_id, engineer_id)
```

Each query is commented to explain what it does. The examples are written in standard SQL; the date arithmetic in file 03 uses SQLite's `JULIANDAY` function and can be adapted for other databases.
