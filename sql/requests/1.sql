select r.id, r.name, avg(o.prep_minutes) as mean
from restaurants r
join orders o on r.id = o.restaurant_id
group by r.id, r.name
having avg(o.prep_minutes) > 40
order by mean