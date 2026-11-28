create view restaurant_top_dishes as

with T as(
	select r.id, r.name as rest_name, d.name as dish_name, sum(quantity) as total_cnt_dishes
	from dishes d 
	join restaurants r on d.restaurant_id = r.id
	join orders o on o.restaurant_id = r.id
	join order_items oi on (oi.dish_id = d.id and oi.order_id = o.id)
	where o.ordered_at >= (NOW() - interval '30 days')
	group by r.id, r.name, d.name
),

T2 as(
	select *, 
	row_number() over(partition by id order by total_cnt_dishes desc)
	from T
)

select id, rest_name, dish_name, total_cnt_dishes from T2
where row_number <= 3

	