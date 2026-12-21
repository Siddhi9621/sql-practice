-- 01_filtering_and_aggregations.sql
-- Filtering and aggregation examples.
-- Assumes a table: incidents(ticket_id, site, category, severity, status,
--                           downtime_minutes, opened_at, resolved_at)

-- 1. WHERE: open high-priority incidents at a specific site
SELECT ticket_id, site, category, severity, opened_at
FROM incidents
WHERE site = 'Florence'
  AND severity <= 2
  AND status = 'Open'
ORDER BY opened_at;

-- 2. WHERE with IN, BETWEEN, and pattern matching
SELECT ticket_id, site, category, downtime_minutes
FROM incidents
WHERE category IN ('Network', 'Hardware')
  AND downtime_minutes BETWEEN 30 AND 120
  AND site LIKE 'C%';

-- 3. GROUP BY: incident count and total downtime per site
SELECT site,
       COUNT(*)                  AS incident_count,
       SUM(downtime_minutes)     AS total_downtime,
       ROUND(AVG(downtime_minutes), 1) AS avg_downtime
FROM incidents
GROUP BY site
ORDER BY total_downtime DESC;

-- 4. HAVING: only categories with more than 3 incidents
SELECT category,
       COUNT(*) AS incident_count
FROM incidents
GROUP BY category
HAVING COUNT(*) > 3
ORDER BY incident_count DESC;

-- 5. CASE: bucket incidents by severity level
SELECT ticket_id,
       severity,
       CASE
           WHEN severity = 1 THEN 'Critical'
           WHEN severity = 2 THEN 'High'
           WHEN severity = 3 THEN 'Medium'
           ELSE 'Low'
       END AS severity_label
FROM incidents;

-- 6. CASE inside an aggregate: count open vs. resolved incidents per site
SELECT site,
       SUM(CASE WHEN status = 'Open' THEN 1 ELSE 0 END)     AS open_count,
       SUM(CASE WHEN status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_count
FROM incidents
GROUP BY site;
