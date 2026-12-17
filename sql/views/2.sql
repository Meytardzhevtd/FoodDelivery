CREATE VIEW courier_efficiency AS
SELECT
    c.id,
    c.full_name,
    round(avg(extract(epoch FROM d.delivered_at - d.started_at)) / 60, 2) AS avg_minutes,
    round(count(d.id) * 3600.0 / nullif (sum(extract(epoch FROM d.delivered_at - d.started_at)), 0), 2) AS orders_per_hour,
    round(avg(d.tip_amount), 2) AS avg_tip
FROM
    couriers c
    LEFT JOIN deliveries d ON d.courier_id = c.id
        AND d.delivered_at IS NOT NULL
GROUP BY
    c.id;

