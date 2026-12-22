--Kolmanda nädala iseseisev töö

--Products duplikaadid

SELECT
    product_name,
    COUNT(*) AS koopiate_arv,
    string_agg(product_id::text, ', ' ORDER BY product_id) AS product_idd
FROM products
GROUP BY product_name
HAVING COUNT(*) > 1
ORDER BY koopiate_arv DESC, product_name
LIMIT 12;

--1047, 1356; 1291, 1355;1345, 1361;1062, 1358 veendusin et varasemalt tuvastatud 12 potensiaalset duplikaati ei ole varude nimekirjas, ok võib kustutada
SELECT
    p.product_name,
    COUNT(DISTINCT p.product_id) AS koopiate_arv,
    string_agg(p.product_id::text, ', ' ORDER BY p.product_id) AS product_idd,
    string_agg(COALESCE(i.quantity_available::text, 'puudub'), ', ' ORDER BY p.product_id) AS kogused
FROM products p
LEFT JOIN inventory i ON i.product_id = p.product_id
GROUP BY p.product_name
HAVING COUNT(DISTINCT p.product_id) > 1
ORDER BY koopiate_arv DESC, p.product_name
LIMIT 12;

SELECT product_id, product_name, subcategory, supplier
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY product_name ORDER BY product_id) AS rn
    FROM products
) t
WHERE rn > 1
ORDER BY product_name, product_id;

--kustutamine
DELETE FROM products
WHERE product_id IN (
    SELECT product_id FROM (
        SELECT product_id,
               ROW_NUMBER() OVER (PARTITION BY product_name ORDER BY product_id) AS rn
        FROM products
    ) t
    WHERE rn > 1
);

--kontroll
SELECT product_name, COUNT(*) AS koopiate_arv
FROM products
GROUP BY product_name
HAVING COUNT(*) > 1;

Select
COUNT(*)
From customers;

-- Kustuta duplikaadid sales tabelist (sama loogika mis W2 sales_test peal)
DELETE FROM sales
WHERE id NOT IN (
    SELECT MIN(id)
    FROM sales
    GROUP BY sale_id
);

-- Paranda tuleviku kuupäevad
UPDATE sales
SET sale_date = CURRENT_DATE
WHERE sale_date > CURRENT_DATE;

-- Ühtlusta klientide linnanimed (muidu GROUP BY city näitab 50+ varianti 12 asemel)
UPDATE customers
SET city = INITCAP(TRIM(city))
WHERE city IS NOT NULL;

-- Kontrolli tulemusi
SELECT COUNT(*) AS sales_ridu FROM sales;           -- Oodatav: ~10 118
SELECT COUNT(DISTINCT city) AS linnu FROM customers; -- Oodatav: 12

-- INNER JOIN: kliendid koos nende müükidega - 20 rida, suurima tellimusega Madis Roots, enim kliente Tallinnast. ilma Limitita ridu 9130
SELECT
    c.first_name,
    c.last_name,
    c.city,
    s.sale_id,
    s.sale_date,
    s.total_price
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
ORDER BY s.total_price DESC
LIMIT 20;

--Harjutus 1B sales ja products tabelid, et näha tootenimesid koos müüdud kogustega

SELECT
    p.product_id,
    p.product_name,
    s.quantity,
    s.unit_price
FROM sales s
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY s.quantity DESC
LIMIT 15;

-- LEFT join kõik kliendid, ka need kes pole ostnud (ei näita sales ilma cusoer id-ta)
SELECT
    c.first_name,
    c.last_name,
    c.city,
    s.sale_id,
    s.total_price
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
ORDER BY s.total_price DESC NULLS LAST;

-- Kliendid, kes pole KUNAGI ostnud
SELECT
    c.first_name,
    c.last_name,
    c.email,
    c.city,
    c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL;

--Harjutus 2A
-- Kadunud kliendid: LEFT JOIN + WHERE IS NULL - kadunud kliente 599, enim on neid Tallinnast (231), vanim kadunud klient registreerus 2020-01-02.
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    c.email,
    c.city,
    c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
ORDER BY c.registration_date DESC;

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS nimi,
    c.email,
    c.city,
    c.registration_date
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL and city = 'Pärnu'
ORDER BY c.registration_date DESC;

-- Võrdluseks: INNER JOIN (ainult aktiivsed kliendid) 2551 tk (599+2551=3150, ok)
SELECT COUNT(DISTINCT c.customer_id) AS aktiivseid_kliente
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id;

--Harjutus 2B: Ha Millised tooted on meie kataloogis, aga neid pole kunagi müüdud? Selliseid ei ole (kuna duplikaadid 12 tk kustutatud products tabelist)
SELECT
    p.product_id,
    p.product_name,
    p.retail_price
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;

--Harjutus 2C:kadunud kliendid linnade kaupa ja näitab, mitu kadunud klienti on igas linnas.
SELECT
    Count (c.customer_id) AS Kliente,
    c.city
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
GROUP BY c.city;

-- Mitu joini:
SELECT
    c.first_name || ' ' || c.last_name AS klient,
    c.city,
    s.sale_date,
    s.total_price,
    p.product_name,
    p.category,
    s.quantity,
    s.unit_price
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY s.total_price DESC
LIMIT 20;


-- 3 tabeli JOIN: kes ostis mida? Suurim müük tootelt Õhuline sünteetiline sporditossud, ostja Madis Roots, Enamik TOP 20 tooteid on jalanõud.
SELECT
    c.first_name || ' ' || c.last_name AS klient,
    c.city AS linn,
    s.sale_date AS müügi_kuupäev,
    p.product_name AS toode,
    p.category AS kategooria,
    s.quantity AS kogus,
    s.unit_price AS ühikuhind,
    s.total_price AS rea_summa
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
ORDER BY rea_summa DESC
LIMIT 20;

--Harjutus 3B:Millised tootekategooriad müüvad igas linnas kõige rohkem? Kõige kasumlikum on Tallinnas jalanõude müük. Nii Tallinnas kui Tartus on kolm suurimat gruppi meeste ja naiste riided ning jalanõud, seejuures Tartus jalanõud on teisel kohal ja meeste riided teisel khal (Tallinnas vastupidi). Turundus saaks vastavalt kas populaarsete kategooriate uusi tooteid tihemini reklaamida.
SELECT
    c.city AS linn,
    p.category AS kategooria,
    COUNT(s.sale_id) AS müüke,
    SUM(s.total_price) AS kogumuuk
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON s.product_id = p.product_id
GROUP BY c.city, p.category
ORDER BY kogumuuk DESC;

--	Millised kliendid ostavad kõige kallimaid tooteid?
SELECT
    s.sale_id,
    p.product_name,
    s.unit_price,
    c.first_name || ' ' || c.last_name AS klient,
    c.city,
    c.loyalty_tier
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p  ON s.product_id = p.product_id
ORDER BY s.unit_price DESC
LIMIT 10;

--Concrete Practice
--Päring 1: TOP 20 klienti koos tootekategooriatega
SELECT
    c.customer_id,
    SUM(s.total_price),
    c.first_name || ' ' || c.last_name AS klient,
    p.category
FROM sales s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p  ON s.product_id = p.product_id
GROUP BY c.customer_id,c.first_name,c.last_name,p.category
ORDER BY sum(s.total_price) DESC
LIMIT 20;

--Päring 2: Kadunud kliendid linnade kaupa
SELECT
    c.city,
    COUNT(*)
FROM customers c
LEFT JOIN sales s ON c.customer_id = s.customer_id
WHERE s.sale_id IS NULL
GROUP BY c.city
ORDER BY COUNT(*) DESC;

--Päring 3: Müümata tooted kategooriate kaupa - selliseid ei ole 
SELECT
    p.category,
    COUNT(*)
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.product_id IS NULL
GROUP BY p.category
ORDER BY COUNT(*) DESC;

--Lisainfoks:
-- Näitab: kliendid ilma müükideta JA müügid ilma klientideta
SELECT c.first_name, s.sale_id
FROM customers c
FULL OUTER JOIN sales s ON c.customer_id = s.customer_id
WHERE c.customer_id IS NULL OR s.customer_id IS NULL;

--Ühendab iga rea esimesest tabelist iga reaga teisest (kartesian product). 
SELECT c.city, p.category
FROM (SELECT DISTINCT city FROM customers) c
CROSS JOIN (SELECT DISTINCT category FROM products) p;

-- Leia kliendid, kes on samast linnast
SELECT
    a.first_name AS klient_1,
    b.first_name AS klient_2,
    a.city
FROM customers a
INNER JOIN customers b ON a.city = b.city AND a.customer_id < b.customer_id;

