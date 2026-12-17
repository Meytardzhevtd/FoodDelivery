SELECT
    dis.id,
    dis.name,
    avg(extract(epoch FROM del.delivered_at - del.started_at)) / 60 AS avg_time
FROM
    deliveries del
    JOIN orders o ON o.id = del.order_id
    JOIN districts dis ON dis.id = o.district_id
GROUP BY
    dis.id,
    dis.name
HAVING
    avg(extract(epoch FROM del.delivered_at - del.started_at)) > 60 * 60
ORDER BY
    avg_time;

