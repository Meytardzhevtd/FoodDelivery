DROP SCHEMA IF EXISTS fooddelivery CASCADE;

CREATE SCHEMA fooddelivery;

SET search_path TO fooddelivery;

CREATE TABLE restaurants (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE,
    address varchar(200) NOT NULL,
    cuisine varchar(30) NOT NULL CHECK (cuisine IN ('итальянская', 'японская', 'русская')),
    rating numeric(2, 1) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    prep_minutes integer NOT NULL CHECK (prep_minutes > 0),
    opens_at time NOT NULL,
    closes_at time NOT NULL,
    latitude numeric(9, 6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude numeric(9, 6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    delivery_radius_km integer NOT NULL CHECK (delivery_radius_km > 0),
    CHECK (opens_at <> closes_at)
);

CREATE TABLE districts (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(70) NOT NULL UNIQUE,
    traffic_factor numeric(3, 1) NOT NULL CHECK (traffic_factor > 0)
);

CREATE TABLE dishes (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    restaurant_id integer NOT NULL REFERENCES restaurants (id),
    name varchar(100) NOT NULL,
    category varchar(20) NOT NULL CHECK (category IN ('закуска', 'основное', 'десерт', 'напиток')),
    price numeric(10, 2) NOT NULL CHECK (price > 0),
    weight_grams integer NOT NULL CHECK (weight_grams > 0),
    ingredients text NOT NULL,
    available boolean NOT NULL DEFAULT TRUE,
    UNIQUE (restaurant_id, name)
);

CREATE TABLE couriers (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(100) NOT NULL,
    transport varchar(20) NOT NULL CHECK (transport IN ('велосипед', 'автомобиль', 'пешком')),
    rating numeric(2, 1) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    max_distance_km integer NOT NULL CHECK (max_distance_km > 0),
    latitude numeric(9, 6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude numeric(9, 6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    available boolean NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    restaurant_id integer NOT NULL REFERENCES restaurants (id),
    district_id integer NOT NULL REFERENCES districts (id),
    delivery_address varchar(200) NOT NULL,
    latitude numeric(9, 6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude numeric(9, 6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    ordered_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status varchar(20) NOT NULL CHECK (status IN ('принят', 'готовится', 'в пути', 'доставлен')),
    prep_minutes integer NOT NULL CHECK (prep_minutes > 0)
);

CREATE TABLE order_items (
    order_id integer NOT NULL REFERENCES orders (id),
    dish_id integer NOT NULL REFERENCES dishes (id),
    quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (order_id, dish_id)
);

CREATE TABLE deliveries (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id integer NOT NULL UNIQUE REFERENCES orders (id),
    courier_id integer NOT NULL REFERENCES couriers (id),
    started_at timestamptz NOT NULL,
    delivered_at timestamptz,
    tip_amount numeric(10, 2) NOT NULL DEFAULT 0 CHECK (tip_amount >= 0),
    courier_rating numeric(2, 1) CHECK (courier_rating BETWEEN 1 AND 5),
    CHECK (delivered_at IS NULL OR delivered_at >= started_at),
    CHECK (delivered_at IS NOT NULL OR (tip_amount = 0 AND courier_rating IS NULL))
);

CREATE UNIQUE INDEX one_active_delivery ON deliveries (courier_id)
WHERE
    delivered_at IS NULL;

