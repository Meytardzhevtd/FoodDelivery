\set ON_ERROR_STOP on
SET search_path TO fooddelivery;

\ir requests/1.sql
\ir requests/2.sql
\ir requests/3.sql
\ir requests/4.sql
SELECT
    *
FROM
    restaurant_top_dishes
ORDER BY
    id,
    total_cnt_dishes DESC,
    dish_name;

SELECT
    *
FROM
    courier_efficiency
ORDER BY
    id;

SELECT
    *
FROM
    restaurant_optimal_order_times;

BEGIN;
CALL check_order (-1, NULL);
UPDATE
    orders
SET
    ordered_at = date_trunc('day', now(), 'Europe/Moscow') - interval '12 hours'
WHERE
    id = 1200;
UPDATE
    dishes
SET
    available = TRUE
WHERE
    id IN (
        SELECT
            dish_id
        FROM
            order_items
        WHERE
            order_id = 1200);
CALL check_order (1200, NULL);
SAVEPOINT valid_order;
UPDATE
    orders
SET
    ordered_at = date_trunc('day', now(), 'Europe/Moscow')
WHERE
    id = 1200;
CALL check_order (1200, NULL);
ROLLBACK TO valid_order;

UPDATE
    dishes
SET
    available = FALSE
WHERE
    id IN (
        SELECT
            dish_id
        FROM
            order_items
        WHERE
            order_id = 1200);

CALL check_order (1200, NULL);

ROLLBACK TO valid_order;

UPDATE
    couriers
SET
    available = FALSE;

CALL check_order (1200, NULL);

ROLLBACK TO valid_order;

UPDATE
    orders
SET
    latitude = 0
WHERE
    id = 1200;

CALL check_order (1200, NULL);

ROLLBACK TO valid_order;

CALL assign_couriers ('result');

FETCH ALL FROM result;

ROLLBACK;

