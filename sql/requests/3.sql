SELECT
    d1.name AS dish_1,
    d2.name AS dish_2,
    count(*) AS orders_count
FROM
    order_items a
    JOIN order_items b ON a.order_id = b.order_id
        AND a.dish_id < b.dish_id
    JOIN dishes d1 ON d1.id = a.dish_id
    JOIN dishes d2 ON d2.id = b.dish_id
GROUP BY
    d1.id,
    d2.id
ORDER BY
    orders_count DESC,
    d1.id,
    d2.id;

