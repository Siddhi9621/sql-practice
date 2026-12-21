-- 02_joins_and_window_functions.sql
-- Join, CTE, and window function examples.
-- Assumes tables:
--   incidents(ticket_id, site_id, category, severity, downtime_minutes, opened_at)
--   sites(site_id, site_name, region)
--   engineers(engineer_id, engineer_name, team)
--   assignments(ticket_id, engineer_id)

-- 1. INNER JOIN: incidents with their site details (only matched rows)
SELECT i.ticket_id, s.site_name, s.region, i.category, i.severity
FROM incidents AS i
INNER JOIN sites AS s
    ON i.site_id = s.site_id;

-- 2. LEFT JOIN: every site, including sites with no incidents
SELECT s.site_name,
       COUNT(i.ticket_id) AS incident_count
FROM sites AS s
LEFT JOIN incidents AS i
    ON s.site_id = i.site_id
GROUP BY s.site_name
ORDER BY incident_count DESC;

-- 3. Multi-table join: which engineer worked on which incident
SELECT i.ticket_id, e.engineer_name, e.team, i.category
FROM incidents AS i
JOIN assignments AS a ON i.ticket_id = a.ticket_id
JOIN engineers  AS e ON a.engineer_id = e.engineer_id;

-- 4. CTE: average downtime per region, then list regions above the overall average
WITH region_downtime AS (
    SELECT s.region,
           AVG(i.downtime_minutes) AS avg_downtime
    FROM incidents AS i
    JOIN sites AS s ON i.site_id = s.site_id
    GROUP BY s.region
)
SELECT region, ROUND(avg_downtime, 1) AS avg_downtime
FROM region_downtime
WHERE avg_downtime > (SELECT AVG(avg_downtime) FROM region_downtime)
ORDER BY avg_downtime DESC;

-- 5. ROW_NUMBER: most recent incident at each site
SELECT ticket_id, site_id, opened_at
FROM (
    SELECT ticket_id,
           site_id,
           opened_at,
           ROW_NUMBER() OVER (PARTITION BY site_id ORDER BY opened_at DESC) AS rn
    FROM incidents
) AS ranked
WHERE rn = 1;

-- 6. RANK: rank sites by total downtime
SELECT s.site_name,
       SUM(i.downtime_minutes) AS total_downtime,
       RANK() OVER (ORDER BY SUM(i.downtime_minutes) DESC) AS downtime_rank
FROM incidents AS i
JOIN sites AS s ON i.site_id = s.site_id
GROUP BY s.site_name;

-- 7. Running total of downtime over time
SELECT ticket_id,
       opened_at,
       downtime_minutes,
       SUM(downtime_minutes) OVER (ORDER BY opened_at, ticket_id) AS running_downtime
FROM incidents
ORDER BY opened_at, ticket_id;
