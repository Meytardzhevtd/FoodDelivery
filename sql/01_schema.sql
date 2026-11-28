DROP SCHEMA IF EXISTS fooddelivery CASCADE;
CREATE SCHEMA fooddelivery;
SET search_path TO fooddelivery;

CREATE TABLE restaurants (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(200) NOT NULL,
    cuisine VARCHAR(30) NOT NULL CHECK (cuisine IN ('итальянская', 'японская', 'русская')),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    prep_minutes INTEGER NOT NULL CHECK (prep_minutes > 0),
    opens_at TIME NOT NULL,
    closes_at TIME NOT NULL,
    latitude NUMERIC(9,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    delivery_radius_km INTEGER NOT NULL CHECK (delivery_radius_km > 0),
    CHECK (opens_at <> closes_at)
);

CREATE TABLE districts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(70) NOT NULL UNIQUE,
    traffic_factor NUMERIC(3,1) NOT NULL CHECK (traffic_factor > 0)
);

CREATE TABLE dishes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id),
    name VARCHAR(100) NOT NULL,
    category VARCHAR(20) NOT NULL CHECK (category IN ('закуска', 'основное', 'десерт', 'напиток')),
    price NUMERIC(10,2) NOT NULL CHECK (price > 0),
    weight_grams INTEGER NOT NULL CHECK (weight_grams > 0),
    ingredients TEXT NOT NULL,
    available BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (restaurant_id, name)
);

CREATE TABLE couriers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    transport VARCHAR(20) NOT NULL CHECK (transport IN ('велосипед', 'автомобиль', 'пешком')),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 0 AND 5),
    max_distance_km INTEGER NOT NULL CHECK (max_distance_km > 0),
    latitude NUMERIC(9,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE orders (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    restaurant_id INTEGER NOT NULL REFERENCES restaurants(id),
    district_id INTEGER NOT NULL REFERENCES districts(id),
    delivery_address VARCHAR(200) NOT NULL,
    latitude NUMERIC(9,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    ordered_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL CHECK (status IN ('принят', 'готовится', 'в пути', 'доставлен')),
    prep_minutes INTEGER NOT NULL CHECK (prep_minutes > 0)
);

CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(id),
    dish_id INTEGER NOT NULL REFERENCES dishes(id),
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (order_id, dish_id)
);

CREATE TABLE deliveries (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL UNIQUE REFERENCES orders(id),
    courier_id INTEGER NOT NULL REFERENCES couriers(id),
    started_at TIMESTAMPTZ NOT NULL,
    delivered_at TIMESTAMPTZ,
    tip_amount NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (tip_amount >= 0),
    courier_rating NUMERIC(2,1) CHECK (courier_rating BETWEEN 1 AND 5),
    CHECK (delivered_at IS NULL OR delivered_at >= started_at),
    CHECK (delivered_at IS NOT NULL OR (tip_amount = 0 AND courier_rating IS NULL))
);
