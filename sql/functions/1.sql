CREATE OR REPLACE FUNCTION is_good_order (order_id integer)
    RETURNS varchar
    LANGUAGE plpgsql
    AS $$
DECLARE
    rest_id integer;
    ordered_at timetz;
    order_lat numeric;
    order_lon numeric;
    closes_at time;
    opens_at time;
    latitude_rest numeric;
    longitude_rest numeric;
    radius_km integer;
    has bool;
    name varchar;
    tmp record;
    courier_count integer;
    dist_km numeric;
    lat1_rad numeric;
    lat2_rad numeric;
    dlat numeric;
    dlon numeric;
    a_val numeric;
    c_val numeric;
    R numeric := 6371;
BEGIN
    SELECT
        o.restaurant_id,
        o.ordered_at,
        o.latitude,
        o.longitude INTO rest_id,
        ordered_at,
        order_lat,
        order_lon
    FROM
        orders o
    WHERE
        id = order_id;
    SELECT
        r.closes_at,
        r.opens_at,
        r.latitude,
        r.longitude,
        r.delivery_radius_km INTO closes_at,
        opens_at,
        latitude_rest,
        longitude_rest,
        radius_km
    FROM
        restaurants r
    WHERE
        rest_id = r.id;
    IF cast(ordered_at AS time) < opens_at OR cast(ordered_at AS time) > closes_at THEN
        RETURN 'ресторан пока закрыт';
    END IF;
    FOR tmp IN
    SELECT
        oi.dish_id
    FROM
        order_items oi
    WHERE
        oi.order_id = is_good_order.order_id LOOP
            SELECT
                d.available,
                d.name INTO has,
                name
            FROM
                dishes d
            WHERE
                d.id = tmp.dish_id;
            IF has = FALSE THEN
                RETURN name || ' не осталось';
            END IF;
        END LOOP;
    SELECT
        count(*) INTO courier_count
    FROM
        couriers
    WHERE
        available = TRUE;
    IF courier_count = 0 THEN
        RETURN 'нет свободных курьеров';
    END IF;
    lat1_rad := radians(latitude_rest);
    lat2_rad := radians(order_lat);
    dlat := radians(order_lat - latitude_rest);
    dlon := radians(order_lon - longitude_rest);
    a_val := sin(dlat / 2) * sin(dlat / 2) + cos(lat1_rad) * cos(lat2_rad) * sin(dlon / 2) * sin(dlon / 2);
    c_val := 2 * atan2(sqrt(a_val), sqrt(1 - a_val));
    dist_km := R * c_val;
    IF dist_km > radius_km THEN
        RETURN 'адрес вне зоны доставки';
    END IF;
    RETURN 'можно заказать';
END;
$$;

