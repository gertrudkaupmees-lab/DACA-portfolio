--Grupitöö roll B Gertrud - Kliendid
-- Ülessanne segmenteeri kliendid kulutuse järgi (VIP / Regular / Uus), leia TOP kliendid ja koosta kliendiprofiili kokkuvõte Annale.

--1.Kliendigruppide analüüs CTE-ga, et arvutada iga kliendi kogukulutus
WITH kliendi_kokkuvote AS (
  SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    c.city,
    COUNT(o.sale_id) AS tellimuste_arv,
    SUM(o.total_price) AS kogukäive
  FROM customers c
  JOIN sales o ON c.customer_id = o.customer_id
  GROUP BY c.customer_id, c.first_name, c.last_name, c.city
)
SELECT
  nimi,
  city,
  tellimuste_arv,
  kogukäive,
  CASE
    WHEN kogukäive > 1000 THEN 'VIP' 
    WHEN kogukäive > 0 THEN 'Regular' 
    ELSE 'Uus'
  END AS segment
FROM kliendi_kokkuvote
ORDER BY kogukäive DESC;

--2. TOP 10 klienti 

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS klient,
    c.city,
    COUNT(s.sale_id)   AS tellimuste_arv,
    SUM(s.total_price) AS kogukaive
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.city
HAVING COUNT(s.sale_id) >= 2
ORDER BY kogukaive DESC
LIMIT 10;

--3. Segmentide koondstatistika 
--Kliente ja keskmine käive segmentide kaupa

WITH kliendi_kokkuvote AS (
  SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    c.city,
    COUNT(o.sale_id)   AS tellimuste_arv,
    SUM(o.total_price) AS kogukaive
  FROM customers c
  JOIN sales o ON c.customer_id = o.customer_id
  GROUP BY c.customer_id, c.first_name, c.last_name, c.city
),
segmenteeritud AS (
  SELECT
    *,
    CASE
      WHEN kogukaive > 3000 THEN 'VIP'
      WHEN kogukaive > 1028 THEN 'Regular'
      ELSE 'Uus'
    END AS segment
  FROM kliendi_kokkuvote
)
SELECT
  segment,
  COUNT(*)                     AS kliente,
  ROUND(AVG(kogukaive), 2)     AS keskmine_kaive
FROM segmenteeritud
GROUP BY segment
ORDER BY keskmine_kaive DESC;



--Linnad, kus on kõige rohkem VIP-kliente
WITH kliendi_kokkuvote AS (
  SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    c.city,
    COUNT(o.sale_id)   AS tellimuste_arv,
    SUM(o.total_price) AS kogukaive
  FROM customers c
  JOIN sales o ON c.customer_id = o.customer_id
  GROUP BY c.customer_id, c.first_name, c.last_name, c.city
),
segmenteeritud AS (
  SELECT
    *,
    CASE
      WHEN kogukaive > 3000 THEN 'VIP'
      WHEN kogukaive > 1028 THEN 'Regular'
      ELSE 'Uus'
    END AS segment
  FROM kliendi_kokkuvote
)
SELECT
  city,
  COUNT(*) AS vip_kliente
FROM segmenteeritud
WHERE segment = 'VIP'
GROUP BY city
ORDER BY vip_kliente DESC
