CREATE VIEW restaurant_top_dishes AS
with T AS (
    SELECT
        r.id,
        r.name AS rest_name,
        d.name AS dish_name,
        sum(quantity) AS total_cnt_dishes
    FROM
        dishes d
        JOIN restaurants r ON d.restaurant_id = r.id
        JOIN orders o ON o.restaurant_id = r.id
        JOIN order_items oi ON (oi.dish_id = d.id
                AND oi.order_id = o.id)
    WHERE
        o.ordered_at BETWEEN now() - interval '1 month' AND now()
    GROUP BY
        r.id,
        r.name,
        d.name
),
T2 AS (
    SELECT
        *,
        row_number() OVER (PARTITION BY id ORDER BY total_cnt_dishes DESC,
            dish_name)
    FROM T
)
SELECT
    id,
    rest_name,
    dish_name,
    total_cnt_dishes
FROM
    T2
WHERE
    row_number <= 3;

