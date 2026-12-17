CREATE PROCEDURE assign_couriers (INOUT assignments refcursor)
LANGUAGE plpgsql
AS $$
DECLARE
    o record;
    chosen integer;
    assigned_ids integer[] := '{}';
BEGIN
    FOR o IN
    SELECT
        a.id,
        r.latitude,
        r.longitude,
        r.delivery_radius_km,
        distance_km (r.latitude, r.longitude, a.latitude, a.longitude) AS km
    FROM
        orders a
        JOIN restaurants r ON r.id = a.restaurant_id
    WHERE
        a.status = 'готовится'
        AND a.ordered_at + a.prep_minutes * interval '1 minute' <= now()
        AND NOT EXISTS (
            SELECT
                1
            FROM
                deliveries d
            WHERE
                d.order_id = a.id)
    ORDER BY
        a.ordered_at,
        a.id
    FOR UPDATE
        OF a SKIP LOCKED LOOP
            SELECT
                c.id INTO chosen
            FROM
                free_couriers c
            WHERE
                o.km <= o.delivery_radius_km
                AND c.max_distance_km >= o.km
            ORDER BY
                distance_km (c.latitude, c.longitude, o.latitude, o.longitude),
                c.rating DESC,
                c.id
            LIMIT 1
            FOR UPDATE
                OF c SKIP LOCKED;
            IF FOUND THEN
                INSERT INTO deliveries (order_id, courier_id, started_at)
                    VALUES (o.id, chosen, now());
                UPDATE
                    orders
                SET
                    status = 'в пути'
                WHERE
                    id = o.id;
                assigned_ids := array_append(assigned_ids, o.id);
            END IF;
        END LOOP;
    OPEN assignments FOR
        SELECT
            d.order_id,
            d.courier_id,
            c.full_name
        FROM
            deliveries d
            JOIN couriers c ON c.id = d.courier_id
        WHERE
            d.order_id = ANY (assigned_ids)
        ORDER BY
            d.id;
END;
$$;

