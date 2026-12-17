SELECT
    c.full_name,
    count(*) AS delivery_count
FROM
    couriers c
    JOIN deliveries d ON d.courier_id = c.id
WHERE
    c.rating > 4.8
    AND d.delivered_at BETWEEN now() - interval '1 month' AND now()
GROUP BY
    c.id,
    c.full_name
HAVING
    count(*) > 50
ORDER BY
    delivery_count DESC,
    c.id;

