-- 03_data_quality_and_ops_checks.sql
-- Data quality and operations checks.
-- Assumes a table: incidents(ticket_id, site, category, severity, status,
--                           downtime_minutes, opened_at, resolved_at, resolved_by)

-- 1. Duplicate detection: ticket IDs that appear more than once
SELECT ticket_id,
       COUNT(*) AS occurrences
FROM incidents
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- 2. Duplicate detection by content (same site, category, and open time)
SELECT site, category, opened_at,
       COUNT(*) AS occurrences
FROM incidents
GROUP BY site, category, opened_at
HAVING COUNT(*) > 1;

-- 3. Null checks: count missing values in key columns
SELECT SUM(CASE WHEN site IS NULL OR TRIM(site) = '' THEN 1 ELSE 0 END)         AS missing_site,
       SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END)                        AS missing_category,
       SUM(CASE WHEN downtime_minutes IS NULL THEN 1 ELSE 0 END)                AS missing_downtime,
       SUM(CASE WHEN resolved_at IS NULL AND status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_without_time
FROM incidents;

-- 4. Inconsistent values: categories that differ only by casing or spacing
SELECT LOWER(TRIM(category)) AS normalized_category,
       COUNT(DISTINCT category) AS variants
FROM incidents
GROUP BY LOWER(TRIM(category))
HAVING COUNT(DISTINCT category) > 1;

-- 5. SLA check: incidents resolved after their target time
--    Severity 1 -> 4 hours, Severity 2 -> 8 hours, others -> 24 hours
SELECT ticket_id,
       severity,
       opened_at,
       resolved_at,
       ROUND((JULIANDAY(resolved_at) - JULIANDAY(opened_at)) * 24, 1) AS hours_to_resolve
FROM incidents
WHERE resolved_at IS NOT NULL
  AND (JULIANDAY(resolved_at) - JULIANDAY(opened_at)) * 24 >
      CASE severity WHEN 1 THEN 4 WHEN 2 THEN 8 ELSE 24 END
ORDER BY hours_to_resolve DESC;

-- 6. Anomaly check: incidents whose downtime is more than 2 standard-like
--    deviations above the category average (using average + 2 * average deviation)
WITH category_stats AS (
    SELECT category,
           AVG(downtime_minutes) AS avg_downtime,
           AVG(ABS(downtime_minutes - (SELECT AVG(downtime_minutes) FROM incidents))) AS spread
    FROM incidents
    WHERE downtime_minutes IS NOT NULL
    GROUP BY category
)
SELECT i.ticket_id, i.category, i.downtime_minutes,
       ROUND(c.avg_downtime, 1) AS category_avg
FROM incidents AS i
JOIN category_stats AS c ON i.category = c.category
WHERE i.downtime_minutes > c.avg_downtime + 2 * c.spread
ORDER BY i.downtime_minutes DESC;

-- 7. Logic check: resolved_at earlier than opened_at (impossible timestamps)
SELECT ticket_id, opened_at, resolved_at
FROM incidents
WHERE resolved_at < opened_at;
