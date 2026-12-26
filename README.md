# SQL Practice

Practical SQL examples for filtering, aggregation, joins, window functions, and data-quality checks. The queries use an operations and incident-tracking theme, which matches the kind of ticket and site data reviewed in infrastructure operations.

## Overview

Each file groups one set of query patterns and comments the purpose of every statement. The examples are written to be read as a reference, not as a deployed database application.

## Key Capabilities

- Filter and aggregate incident records with `WHERE`, `GROUP BY`, `HAVING`, and `CASE`.
- Combine sites, engineers, and assignments with `INNER JOIN`, `LEFT JOIN`, and multi-table joins.
- Use common table expressions and window functions, including `ROW_NUMBER`, `RANK`, and running totals.
- Check data quality: duplicate tickets, missing values, inconsistent category labels, SLA misses, downtime outliers, and impossible timestamps.

## Repository Structure

| File | Topics |
| --- | --- |
| `01_filtering_and_aggregations.sql` | `WHERE`, `GROUP BY`, `HAVING`, `CASE` |
| `02_joins_and_window_functions.sql` | `INNER JOIN`, `LEFT JOIN`, CTEs, `ROW_NUMBER`, `RANK`, running totals |
| `03_data_quality_and_ops_checks.sql` | Duplicate detection, null checks, SLA checks, and anomaly checks |

## Assumed Tables

```
incidents   (ticket_id, site_id, site, category, severity, status,
             downtime_minutes, opened_at, resolved_at, resolved_by)
sites       (site_id, site_name, region)
engineers   (engineer_id, engineer_name, team)
assignments (ticket_id, engineer_id)
```

## How to Run

The queries assume the tables above already exist. They can be run in any SQL client after those tables are loaded.

The examples use standard SQL. Date arithmetic in `03_data_quality_and_ops_checks.sql` uses SQLite's `JULIANDAY` function and can be adapted for other databases.

```bash
sqlite3 operations.db < 01_filtering_and_aggregations.sql
sqlite3 operations.db < 02_joins_and_window_functions.sql
sqlite3 operations.db < 03_data_quality_and_ops_checks.sql
```

## Skills Demonstrated

- SQL filtering, aggregation, and conditional logic
- Relational joins and common table expressions
- Window functions for ranking and running totals
- Data-quality and SLA checks on operational records
