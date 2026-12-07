create or replace function is_good_order(order_id integer)
returns varchar
language plpgsql
as $$
declare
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
begin

    select o.restaurant_id, o.ordered_at, o.latitude, o.longitude
	into rest_id, ordered_at, order_lat, order_lon
    from orders o
    where id = order_id;
    
    select r.closes_at, r.opens_at, r.latitude, r.longitude, r.delivery_radius_km  
	into closes_at, opens_at, latitude_rest, longitude_rest, radius_km
    from restaurants r
    where rest_id = r.id;

	if cast(ordered_at as time) < opens_at or cast(ordered_at as time) > closes_at then
		return 'ресторан пока закрыт';
	end if;
	
	for tmp in
		select oi.dish_id
        from order_items oi
        where oi.order_id = is_good_order.order_id
	loop
		select d.available, d.name into has, name
		from dishes d
		where d.id = tmp.dish_id;
		if has = False then 
			return name || ' не осталось';
		end if;
	end loop;

	select count(*) into courier_count
    from couriers
    where available = true;

    if courier_count = 0 then
        return 'нет свободных курьеров';
    end if;

	lat1_rad := radians(latitude_rest);
	lat2_rad := radians(order_lat);
	dlat := radians(order_lat - latitude_rest);
	dlon := radians(order_lon - longitude_rest);

	a_val := sin(dlat/2) * sin(dlat/2) + 
			 cos(lat1_rad) * cos(lat2_rad) * 
			 sin(dlon/2) * sin(dlon/2);
	
	c_val := 2 * atan2(sqrt(a_val), sqrt(1-a_val));
	dist_km := R * c_val;

	if dist_km > radius_km then
		return 'адрес вне зоны доставки';
	end if;
	
	return 'можно заказать';
end;
$$;