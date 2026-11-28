select dis.id, dis.name, avg(extract(epoch from del.delivered_at - del.started_at)) / 60 as avg_time
from deliveries del
join orders o on o.id = del.order_id
join districts dis on dis.id = o.district_id
group by dis.id, dis.name
having avg(extract(epoch from del.delivered_at - del.started_at)) > 60 * 60
order by avg_time