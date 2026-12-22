-- 1. Встречи охраняемых видов
SELECT v.day, l.name, s.name, x.birds
FROM sightings x JOIN visits v ON v.id=x.visit_id
JOIN sites l ON l.id=v.site_id
JOIN species s ON s.id=x.species_id
WHERE s.protected ORDER BY v.day, s.id;

-- 2. Число выходов на каждую площадку, включая пустые
SELECT l.name, count(v.id) AS visits
FROM sites l LEFT JOIN visits v ON l.id=v.site_id
GROUP BY l.id ORDER BY l.id;

-- 3. Виды с суммарным числом регистраций птиц от 10
SELECT s.name, sum(x.birds) AS total
FROM species s JOIN sightings x ON x.species_id=s.id
GROUP BY s.id HAVING sum(x.birds)>=10
ORDER BY total DESC, s.id;

-- 4. Виды без наблюдений
SELECT s.name FROM species s WHERE NOT EXISTS
 (SELECT 1 FROM sightings x WHERE x.species_id=s.id)
ORDER BY s.id;

-- 5. Продолжительность работы каждого наблюдателя в апреле
SELECT o.name, coalesce(sum(v.minutes),0) AS minutes
FROM visits v RIGHT JOIN observers o
 ON o.id=v.observer_id AND v.day>='2026-04-01' AND v.day<'2026-05-01'
GROUP BY o.id ORDER BY minutes DESC, o.id;

-- 6. Максимальная стая каждого вида с учётом равенства
WITH ranked AS (
 SELECT species_id, visit_id, birds,
 rank() OVER(PARTITION BY species_id ORDER BY birds DESC) AS pos
 FROM sightings
)
SELECT s.name, v.day, r.birds FROM ranked r
JOIN species s ON s.id=r.species_id
JOIN visits v ON v.id=r.visit_id
WHERE pos=1 ORDER BY s.id, v.day;

-- 7. Число различных видов по типу местности
SELECT l.habitat, count(DISTINCT x.species_id)
FROM sites l LEFT JOIN visits v ON l.id=v.site_id
LEFT JOIN sightings x ON x.visit_id=v.id
GROUP BY l.habitat ORDER BY l.habitat;

-- 8. Выходы без единой встречи
SELECT v.id, v.day, l.name FROM visits v
JOIN sites l ON l.id=v.site_id
LEFT JOIN sightings x ON x.visit_id=v.id
WHERE x.visit_id IS NULL ORDER BY v.id;

-- 9. Среднее число птиц в час по площадкам
WITH totals AS (
 SELECT v.id, v.site_id, v.minutes, coalesce(sum(x.birds),0) AS n
 FROM visits v LEFT JOIN sightings x ON x.visit_id=v.id
 GROUP BY v.id
)
SELECT l.name, round(60*sum(t.n)/sum(t.minutes),2) AS rate
FROM totals t JOIN sites l ON l.id=t.site_id
GROUP BY l.id ORDER BY rate DESC, l.id;

-- 10. Изменение суммарного числа встреченных птиц по месяцам
WITH months AS (
 SELECT date_trunc('month',v.day)::date AS month, sum(x.birds) AS n
 FROM visits v JOIN sightings x ON x.visit_id=v.id
 GROUP BY 1
)
SELECT month, n, n-lag(n) OVER(ORDER BY month) AS delta
FROM months ORDER BY month;
