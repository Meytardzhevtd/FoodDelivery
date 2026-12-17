CREATE FUNCTION is_open (opens time, closes time, moment timestamptz)
    RETURNS boolean
    LANGUAGE sql
    AS $$
    SELECT
        CASE WHEN opens < closes THEN
            t >= opens
            AND t < closes
        ELSE
            t >= opens
            OR t < closes
        END
    FROM (
        SELECT
            (moment AT TIME ZONE 'Europe/Moscow')::time AS t) s;
$$;

CREATE FUNCTION distance_km (lat1 numeric, lon1 numeric, lat2 numeric, lon2 numeric)
    RETURNS double precision
    LANGUAGE sql
    AS $$
    SELECT
        6371 * 2 * asin(sqrt(least (1, sin(radians(lat2 - lat1) / 2) ^ 2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(radians(lon2 - lon1) / 2) ^ 2)));
$$;

CREATE VIEW free_couriers AS
SELECT
    c.*
FROM
    couriers c
WHERE
    c.available
    AND NOT EXISTS (
        SELECT
            1
        FROM
            deliveries d
        WHERE
            d.courier_id = c.id
            AND d.delivered_at IS NULL);

CREATE FUNCTION is_good_order (order_id integer)
    RETURNS varchar
    LANGUAGE plpgsql
    AS $$
DECLARE
    o orders%ROWTYPE;
    r restaurants%ROWTYPE;
    km double precision;
BEGIN
    SELECT
        * INTO o
    FROM
        orders
    WHERE
        id = $1;
    IF NOT FOUND THEN
        RETURN 'заказ не найден';
    END IF;
    SELECT
        * INTO r
    FROM
        restaurants
    WHERE
        id = o.restaurant_id;
    IF NOT is_open (r.opens_at, r.closes_at, o.ordered_at) THEN
        RETURN 'ресторан пока закрыт';
    END IF;
    IF NOT EXISTS (
        SELECT
            1
        FROM
            order_items i
        WHERE
            i.order_id = o.id) THEN
    RETURN 'нет блюд в заказе';
END IF;
    IF EXISTS (
        SELECT
            1
        FROM
            order_items i
            JOIN dishes d ON d.id = i.dish_id
        WHERE
            i.order_id = o.id
            AND (NOT d.available
                OR d.restaurant_id <> r.id)) THEN
    RETURN 'блюдо недоступно в этом ресторане';
END IF;
    km := distance_km (r.latitude, r.longitude, o.latitude, o.longitude);
    IF km > r.delivery_radius_km THEN
        RETURN 'адрес вне зоны доставки';
    END IF;
    IF NOT EXISTS (
        SELECT
            1
        FROM
            free_couriers
        WHERE
            max_distance_km >= km) THEN
    RETURN 'нет свободных курьеров';
END IF;
    RETURN 'можно заказать';
END;
$$;

CREATE PROCEDURE check_order (IN order_id integer, OUT result varchar)
LANGUAGE plpgsql
AS $$
BEGIN
    result := is_good_order (order_id);
END;
$$;

