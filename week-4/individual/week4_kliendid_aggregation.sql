-- 10 118 rida (iga tellimus eraldi)
SELECT sale_date, total_price
FROM sales;

-- 12 rida (iga kuu summa)
SELECT
    DATE_TRUNC('month', sale_date) AS kuu,
    SUM(total_price) AS kogukäive
FROM sales
WHERE sale_date >= '2024-01-01'
GROUP BY DATE_TRUNC('month', sale_date)
ORDER BY kuu;

-- Müük kuude kaupa 2024. aastal - kõige kasumlikum kuu 2024 detsember, kõige madalam 2026 mai. alates 2026 tunduvad andmed puudulikud.
SELECT
    TO_CHAR(sale_date, 'YYYY-MM') AS kuu,
    COUNT(*) AS tellimusi,
    SUM(total_price) AS käive,
    ROUND(AVG(total_price), 2) AS keskmine_tellimus
FROM sales
WHERE sale_date >= '2024-01-01'
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY kuu;

--Harjutus 1B: müük linnade kaupa. Suurim kogukäive Tallinnas, seal on ka enim tellimusi.
SELECT
    c.city,
    COUNT(*) AS tellimusi,
    SUM(s.total_price) AS käive,
    ROUND(AVG(s.total_price),2) AS kekskmine_tellimus
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
WHERE sale_date >= '2024-01-01'
GROUP BY c.city
ORDER BY käive desc;

--Harjutus 1C: Toodete arv kategooriate kaupa. Suurim kogus tooteid on meeste riideid, kuid suurima väärtusega kokku on laos jalanõud. 
SELECT
    p.category,
    COUNT(*) AS tooteid,
    SUM(i.quantity_available) AS kogus,
    SUM(p.cost_price * i.quantity_available) AS koguväärtus
FROM products p
INNER JOIN inventory i ON p.product_id = i.product_id
GROUP BY p.category
ORDER BY koguväärtus desc;

-- WHERE: ainult 2024. aasta tellimused
SELECT
    DATE_TRUNC('month', sale_date) AS kuu,
    SUM(total_price) AS käive
FROM sales
WHERE sale_date >= '2024-01-01'  -- Filtreer ENNE grupeerimist
GROUP BY DATE_TRUNC('month', sale_date);

-- HAVING: ainult linnad, kus tellimusi > 10
SELECT
    c.city AS linn,
    COUNT(s.sale_id) AS tellimusi,
    SUM(s.total_price) AS kogukäive
FROM customers c
JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_date >= '2024-01-01'     -- WHERE: filtreer read
GROUP BY c.city
HAVING COUNT(s.sale_id) > 10          -- HAVING: filtreer gruppe
ORDER BY kogukäive DESC;

--Harjutus 2A -1722 klienti soetanüd üle 500 eur eest, top 3 klienti on Tiina Pärn, Priit Rand ja Kevin Org. üle 1000 eur soetusi teinud kliente 936.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    COUNT(s.sale_id) AS tellimuste_arv,
    SUM(s.total_price) AS kogukäive
FROM customers c
JOIN sales s ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(s.total_price) > 1000
ORDER BY kogukäive DESC;

--Harjutus 2B:  Tartu tooted, kus kategoorias on müüdud üle 100 ühiku. Enim müüb ühikuid meeste riiete kategooria, kõige kõrgem keskmine hind on aga jalanõudel.

SELECT
    p.category,
    SUM(s.quantity) AS müüdud_ühikud,
    ROUND(AVG(retail_price),2),
    COUNT(DISTINCT p.product_id)
FROM sales s
JOIN products p ON p.product_id = s.product_id
GROUP BY p.category
HAVING SUM(s.quantity) > 100
ORDER BY COUNT(s.sale_id) DESC;

--Harjutus 2C: Jalanõude müügid poodide kaupa, kus toote müügihind on üle 100 eur ja tooteid on müüdud üle 200 tk.Tallinn, Tartu ja Online
SELECT
    s.store_location AS pood,
    COUNT(s.sale_id) AS tellimusi,
    SUM(s.total_price) AS kogukäive
FROM products p
JOIN sales s ON s.product_id = p.product_id
WHERE p.retail_price >= 100 AND p.category='jalanõusid'     -- WHERE: filtreer read
GROUP BY s.store_location
HAVING COUNT(s.sale_id) >= 200       -- HAVING: filtreer gruppe
ORDER BY kogukäive DESC;


--Mitu CTEd koos
WITH kliendiinfo AS (
    SELECT customer_id, first_name || ' ' || last_name AS nimi, city
    FROM customers
),
kliendi_tellimused AS (
    SELECT
        customer_id,
        COUNT(sale_id) AS tellimusi,
        SUM(total_price) AS kogukäive
    FROM sales
    GROUP BY customer_id
)
SELECT
    k.nimi, k.city,
    kt.tellimusi, kt.kogukäive,
    CASE
        WHEN kt.kogukäive > 1000 THEN 'VIP'
        WHEN kt.kogukäive > 500 THEN 'Aktiivne'
        ELSE 'Tavaline'
    END AS segment
FROM kliendiinfo k
JOIN kliendi_tellimused kt ON k.customer_id = kt.customer_id
ORDER BY kt.kogukäive DESC;

--Harjutus 3A kuu käive ja kasv. Suurim kasv % juuni 2026, suurimat langust eur näitas detsember 2025 Esimene kuu NULL kasv kuna pole võrdlusperioodi.
WITH kuu_myyk AS (
    SELECT
        DATE_TRUNC('month', sale_date) AS kuu,
        SUM(total_price) AS käive
    FROM sales
    WHERE sale_date >= '2024-01-01'
    GROUP BY DATE_TRUNC('month', sale_date)
)
SELECT
    kuu,
    käive,
    LAG(käive) OVER (ORDER BY kuu) AS eelmine_kuu,
    käive - LAG(käive) OVER (ORDER BY kuu) AS kasv,
    ROUND(
        100.0 * (käive - LAG(käive) OVER (ORDER BY kuu))
        / LAG(käive) OVER (ORDER BY kuu), 1
    ) AS kasv_protsent
FROM kuu_myyk
ORDER BY kasv desc;

--Harjutus 3B segmenteerib kliendid VIP / Aktiivne / Tavaline tasemetesse.
WITH kliendi_kokkuvote AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS nimi,
        c.city,
        COUNT(s.sale_id) AS tellimuste_arv,
        SUM(s.total_price) AS kogukaive
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city
)
SELECT
    nimi,
    city,
    tellimuste_arv,
    kogukaive,
    CASE
        WHEN kogukaive > 3000 THEN 'VIP'       
        WHEN kogukaive > 1100 THEN 'Aktiivne'  
        ELSE 'Tavaline'
    END AS segment
FROM kliendi_kokkuvote
ORDER BY kogukaive DESC;

--CTE, mis loeb klientide arvu segmendi kaupa. VIP kliente on 44, Aktiivseid 757 ja tavalisi 1750.
WITH kliendi_kokkuvote AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS nimi,
        c.city,
        COUNT(s.sale_id)   AS tellimuste_arv,
        SUM(s.total_price) AS kogukaive
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city
),
segmenteeritud AS (
    SELECT
        *,
        CASE
            WHEN kogukaive > 3000 THEN 'VIP'
            WHEN kogukaive > 1100 THEN 'Aktiivne'
            ELSE 'Tavaline'
        END AS segment
    FROM kliendi_kokkuvote
)
SELECT
    segment,
    COUNT(*)                 AS kliente,
    ROUND(AVG(kogukaive), 2) AS keskmine_kaive,
    ROUND(SUM(kogukaive), 2) AS segmendi_kaive
FROM segmenteeritud
GROUP BY segment
ORDER BY keskmine_kaive DESC;

--Harjutus 3C-leida iga kategooria TOP 3 toodet müüdud koguse järgi.
WITH toote_muuk AS (
    SELECT
        p.category,
        p.product_name,
        SUM(s.quantity) AS muudud_kogus,
        ROW_NUMBER() OVER (
            PARTITION BY p.category
            ORDER BY SUM(s.quantity) DESC
        ) AS koht
    FROM products p
    INNER JOIN sales s ON s.product_id = p.product_id
    GROUP BY p.category, p.product_name
)
SELECT
    category,
    product_name,
    muudud_kogus,
    koht
FROM toote_muuk
WHERE koht <= 3
ORDER BY category, koht;

--Concrete Practice TOP 5 linnast koos igakuise trendiga.
WITH linna_myyk AS (
    -- CTE 1: iga linna kogumüük
    SELECT
        c.city AS linn,
        COUNT(DISTINCT s.sale_id) AS tellimusi,
        SUM(s.total_price) AS kogukaive,
        ROUND(AVG(s.total_price), 2) AS keskmine_tellimus
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    WHERE s.sale_date >= '2024-01-01'
    GROUP BY c.city
    HAVING COUNT(DISTINCT s.sale_id) > 5  -- Filtreeri välja väikesed linnad
),
linna_jarjestus AS (
    -- CTE 2: lisa järjestus
    SELECT
        linn,
        tellimusi,
        kogukaive,
        keskmine_tellimus,
        ROW_NUMBER() OVER (ORDER BY kogukaive DESC) AS koht
    FROM linna_myyk
)
SELECT *
FROM linna_jarjestus
WHERE koht <= 5
ORDER BY koht;

-- UPDATE. Tipus on kääibe järgi linnad Tallinn, Tartu, Pärnu, Narva ja Viljandi.1. ja 5. koha vahel on erinevus 571649.39-60339.62=511 309.77 eur.Kristile näitaksin esimesena viimase kuu käibeid, kuna need on ebaharilikult väikesed.
WITH linna_myyk AS (
    -- CTE 1: iga linna kogumüük
    SELECT
        c.city AS linn,
        COUNT(DISTINCT s.sale_id) AS tellimusi,
        SUM(s.total_price) AS kogukaive,
        ROUND(AVG(s.total_price), 2) AS keskmine_tellimus
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    WHERE s.sale_date >= '2024-01-01'
    GROUP BY c.city
    HAVING COUNT(DISTINCT s.sale_id) > 5
),
kuu_myyk AS (
    -- CTE 2: iga linna käive kuude kaupa
    SELECT
        c.city AS linn,
        DATE_TRUNC('month', s.sale_date) AS kuu,
        SUM(s.total_price) AS kuu_kaive
    FROM customers c
    JOIN sales s ON c.customer_id = s.customer_id
    WHERE s.sale_date >= '2024-01-01'
    GROUP BY c.city, DATE_TRUNC('month', s.sale_date)
),
kuu_vordlus AS (
    -- CTE 3: viimane kuu vs ülejäänud kuude keskmine
    SELECT
        k.linn,
        COALESCE(SUM(k.kuu_kaive) FILTER (WHERE k.kuu = v.viimane_kuu), 0) AS viimase_kuu_kaive,
        ROUND(AVG(k.kuu_kaive) FILTER (WHERE k.kuu < v.viimane_kuu), 2) AS teiste_kuude_keskmine
    FROM kuu_myyk k
    CROSS JOIN (SELECT MAX(kuu) AS viimane_kuu FROM kuu_myyk) v
    GROUP BY k.linn
),
linna_jarjestus AS (
    -- CTE 4: osakaal ja järjestus
    SELECT
        linn,
        tellimusi,
        kogukaive,
        keskmine_tellimus,
        ROUND(100.0 * kogukaive / SUM(kogukaive) OVER (), 1) AS osakaal_protsent,
        ROW_NUMBER() OVER (ORDER BY kogukaive DESC) AS koht
    FROM linna_myyk
)
SELECT
    j.koht,
    j.linn,
    j.tellimusi,
    j.kogukaive,
    j.keskmine_tellimus,
    j.osakaal_protsent,
    kv.viimase_kuu_kaive,
    kv.teiste_kuude_keskmine,
    ROUND(100.0 * (kv.viimase_kuu_kaive - kv.teiste_kuude_keskmine)
          / NULLIF(kv.teiste_kuude_keskmine, 0), 1) AS muutus_protsent
FROM linna_jarjestus j
JOIN kuu_vordlus kv ON kv.linn = j.linn
WHERE j.koht <= 5
ORDER BY j.koht;

