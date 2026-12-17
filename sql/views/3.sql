CREATE VIEW restaurant_optimal_order_times AS
WITH samples AS (
    SELECT
        o.restaurant_id,
        o.ordered_at,
        o.prep_minutes,
        a.traffic_factor,
        extract(hour FROM o.ordered_at AT TIME ZONE 'Europe/Moscow') AS order_hour,
        extract(epoch FROM d.delivered_at - d.started_at) / 60 AS road_minutes,
        (
            SELECT
                count(*)
            FROM
                deliveries busy
            WHERE
                busy.started_at <= o.ordered_at
                AND (busy.delivered_at IS NULL
                    OR busy.delivered_at > o.ordered_at)) AS active_orders
        FROM
            orders o
            JOIN restaurants r ON r.id = o.restaurant_id
            JOIN districts a ON a.id = o.district_id
            JOIN deliveries d ON d.order_id = o.id
        WHERE
            d.delivered_at IS NOT NULL
            AND is_open (r.opens_at, r.closes_at, o.ordered_at)
),
hourly AS (
    SELECT
        restaurant_id,
        order_hour,
        avg(prep_minutes + road_minutes * traffic_factor * (1 + active_orders::numeric / (
                    SELECT
                        count(*)
                    FROM couriers))) AS minutes
FROM
    samples
GROUP BY
    restaurant_id,
    order_hour
)
SELECT DISTINCT ON (r.id)
    r.id,
    r.name,
    h.order_hour AS best_hour,
    round(h.minutes, 2) AS estimated_minutes
FROM
    restaurants r
    LEFT JOIN hourly h ON h.restaurant_id = r.id
ORDER BY
    r.id,
    h.minutes,
    h.order_hour;

