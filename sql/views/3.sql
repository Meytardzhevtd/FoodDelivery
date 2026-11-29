create view restaurant_optimal_hours as
with T as(
	select
		r.id,
		r.name, 
		extract(hour from o.ordered_at) as order_hour,
		avg(extract(epoch from del.delivered_at - o.ordered_at))
	from restaurants r
	join orders o on r.id = o.restaurant_id
	join deliveries del on o.id = del.order_id
	group by (
			r.id,
			r.name,	
			extract(hour from o.ordered_at)
			)
	order by r.id, order_hour
),

T2 as(
	select *, min(avg) over(partition by id) as min_time
	from T
)

select id, name, order_hour, avg as seconds
from T2
where avg = min_time