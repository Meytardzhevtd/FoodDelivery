DROP VIEW IF EXISTS restaurant_optimal_order_times;

CREATE VIEW restaurant_optimal_order_times AS
WITH 
-- 1. Коэффициент загрузки по часам
courier_load AS (
    SELECT 
        EXTRACT(HOUR FROM d.started_at + INTERVAL '29 minutes') AS load_hour,
        COUNT(DISTINCT d.courier_id) AS busy_couriers
    FROM deliveries d
    WHERE d.delivered_at IS NOT NULL
    GROUP BY EXTRACT(HOUR FROM d.started_at + INTERVAL '29 minutes')
),
total_couriers AS (
    SELECT COUNT(*) AS total_cnt FROM couriers
),
load_factors AS (
    SELECT 
        cl.load_hour,
        CASE 
            WHEN ((tc.total_cnt - cl.busy_couriers)::numeric / tc.total_cnt) >= 0.7 THEN 1.0
            WHEN ((tc.total_cnt - cl.busy_couriers)::numeric / tc.total_cnt) >= 0.35 THEN 1.5
            ELSE 2.0
        END AS k_load
    FROM courier_load cl
    CROSS JOIN total_couriers tc
),

-- 2. Базовое время дороги
base_travel_times AS (
    SELECT 
        r.id AS rest_id,
        r.name as rest_name,
        di.name AS dish_name,
        dist.name AS district_name,
        dist.traffic_factor,
        r.prep_minutes,
        EXTRACT(HOUR FROM o.ordered_at + INTERVAL '29 minutes') AS order_hour,
        AVG(EXTRACT(EPOCH FROM (del.delivered_at - o.ordered_at)) / 60.0 - r.prep_minutes) AS avg_road_time
    FROM orders o
    JOIN restaurants r ON o.restaurant_id = r.id
    JOIN districts dist ON o.district_id = dist.id
    JOIN order_items oi ON o.id = oi.order_id
    JOIN dishes di ON oi.dish_id = di.id
    JOIN deliveries del ON o.id = del.order_id
    WHERE del.delivered_at IS NOT NULL
      AND (EXTRACT(EPOCH FROM (del.delivered_at - o.ordered_at)) / 60.0) > r.prep_minutes
    GROUP BY r.id, di.name, dist.name, dist.traffic_factor, r.prep_minutes, 
             EXTRACT(HOUR FROM o.ordered_at + INTERVAL '29 minutes')
),

-- 3. Расчет прогнозного времени
scored AS (
    SELECT 
        btt.rest_id,
        btt.rest_name,
        btt.dish_name,
        btt.district_name,
        btt.order_hour,
        btt.prep_minutes,
        COALESCE(lf.k_load, 1.5) AS k_load,
        btt.traffic_factor,
        (btt.prep_minutes + (btt.avg_road_time * COALESCE(lf.k_load, 1.5) * btt.traffic_factor)) AS predicted_total_minutes
    FROM base_travel_times btt
    LEFT JOIN load_factors lf ON btt.order_hour = lf.load_hour
),

-- 4. Выбор лучшего часа
ranked AS (
    SELECT 
        *,
        MIN(predicted_total_minutes) OVER (PARTITION BY rest_id, dish_name, district_name) AS min_predicted
    FROM scored
)

SELECT 
    rest_id,
    rest_name,
    dish_name,
    district_name,
    order_hour AS best_time,
    ROUND(predicted_total_minutes::numeric, 2) AS estimated_minutes
FROM ranked
WHERE predicted_total_minutes = min_predicted
ORDER BY rest_id, dish_name, district_name;