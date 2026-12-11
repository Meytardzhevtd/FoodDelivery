CREATE VIEW restaurant_optimal_hours AS
with T AS (
    SELECT
        r.id,
        r.name,
        extract(hour FROM o.ordered_at) AS order_hour,
        avg(extract(epoch FROM del.delivered_at - o.ordered_at))
    FROM
        restaurants r
        JOIN orders o ON r.id = o.restaurant_id
        JOIN deliveries del ON o.id = del.order_id
    GROUP BY
        (r.id,
            r.name,
            extract(hour FROM o.ordered_at))
    ORDER BY
        r.id,
        order_hour
),
T2 AS (
    SELECT
        *,
        min(avg) OVER (PARTITION BY id) AS min_time
    FROM
        T
)
SELECT
    id,
    name,
    order_hour,
    avg AS seconds
FROM
    T2
WHERE
    avg = min_time
