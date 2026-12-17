SELECT
    r.id,
    r.name,
    avg(o.prep_minutes) AS mean
FROM
    restaurants r
    JOIN orders o ON r.id = o.restaurant_id
GROUP BY
    r.id,
    r.name
HAVING
    avg(o.prep_minutes) > 40
ORDER BY
    mean;

