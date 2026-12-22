             -- Leia duplikaatsed sale_id väärtused
SELECT
    sale_id,
    COUNT(*) AS koopiate_arv
FROM sales
GROUP BY sale_id
HAVING COUNT(*) > 1
ORDER BY koopiate_arv DESC;

-- Anna igale reale number oma grupi sees
--PARTITION BY sale_id — jaga read gruppidesse sale_id kaupa
--ORDER BY sale_date — iga grupi sees nummerdatakse kuupäeva järgi
--rn = 1 on esimene (vanim) rida — see on "originaal"11                                      
--rn > 1 on duplikaadid — need tuleks eemaldada

SELECT
    sale_id,
    customer_id,
    total_price,
    sale_date,
    ROW_NUMBER() OVER (PARTITION BY sale_id ORDER BY sale_date) AS rn
FROM sales;
-- Leia kõik duplikaatsed sale_id väärtused sales tabelis - 4013 rida ehk sale_idd esineb rohkem kui korra. Enim duplikaate sale_id 2706 ja 4256, millest on 6 duplikaati.
SELECT
    sale_id,
    COUNT(*) AS koopiate_arv
FROM sales
GROUP BY sale_id
HAVING COUNT(*) > 1
ORDER BY koopiate_arv DESC

-- Duplikaatide mõju müüginumbritele - 4374231.27 - 2909177.98 = 1 465 053.29 eur
SELECT
    COUNT(*) AS ridu_kokku,
    COUNT(DISTINCT sale_id) AS unikaalseid,
    COUNT(*) - COUNT(DISTINCT sale_id) AS duplikaate,
    SUM(total_price) AS summa_duplikaatidega,
    (SELECT SUM(total_price) FROM (
        SELECT DISTINCT ON (sale_id) total_price
        FROM sales
        ORDER BY sale_id, id   -- iga müügi väikseima id-ga rida = originaal
    ) unikaalsed) AS summa_ilma_duplikaatideta
FROM sales;

--Harjutus 1B Kirjuta päring, mis kasutab ROW_NUMBER() funktsiooni, et nummerdada customers tabeli read email veeru järgi. Nii leiad kliendid, kellel on sama e-mail mitu korda.
-- Leia duplikaatsed email väärtused - 128 tk + NULL väärtused 380 tk sh 1 email on 3 korda
SELECT
    email,
    COUNT(*) AS koopiate_arv
FROM customers
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY koopiate_arv DESC
LIMIT 10;

-- Duplikaatide mõju klientide arvule - 130, see on iga duplikaatse e-maili koopiate arv miinus üks, summeeritud.
SELECT
    COUNT(*) AS ridu_kokku,
    COUNT(DISTINCT email) AS unikaalseid,
    COUNT(email) - COUNT(DISTINCT email) AS duplikaate
FROM customers;
-- Anna igale reale number oma grupi sees
SELECT
    customer_id,
    first_name,
    last_name,
    email,
    registration_date,
    ROW_NUMBER() OVER (PARTITION BY email ORDER BY customer_id) AS rn
FROM customers
ORDER BY email, rn;
--originaal lahendus
SELECT * FROM (
    SELECT
        customer_id,
        first_name,
        last_name,
        email,
        ROW_NUMBER() OVER (PARTITION BY email ORDER BY customer_id) AS rn
    FROM customers
    WHERE email IS NOT NULL
) numbered
WHERE rn > 1
ORDER BY email;
--Harjutus 1C: tuvastatud 12 duplikaati
SELECT
    product_name,
    subcategory,
    supplier,
    COUNT(*) AS koopiate_arv
FROM products
GROUP BY product_name, subcategory, supplier
HAVING COUNT(*) > 1
ORDER BY koopiate_arv DESC

-- Leia tellimused, kus klient on teadmata
SELECT sale_id, customer_id, total_price
FROM sales
WHERE customer_id IS NULL;

-- Leia kliendid, kellel ON e-mail olemas
SELECT customer_id, first_name, email
FROM customers
WHERE email IS NOT NULL;
-- Asenda puuduv kliendi nimi vaikeväärtusega
SELECT
    customer_id,
    COALESCE(first_name, 'Tundmatu') AS eesnimi,
    COALESCE(email, 'puudub@urbanstyle.ee') AS email
FROM customers;
-- Mitu asendusväärtust (valib esimese mitte-NULL väärtuse)
SELECT COALESCE(NULL, NULL, 'Kolmas valik');
-- Tulemus: 'Kolmas valik'

-- NULLIF(a, b): kui a = b, tagastab NULL; muidu tagastab a
SELECT NULLIF(100, 100);  -- Tulemus: NULL
SELECT NULLIF(100, 200);  -- Tulemus: 100

-- Muuda 0-hinnaga tooted NULL-iks (hind pole tegelikult 0, vaid puudub)
SELECT
    product_id,
    product_name,
    NULLIF(retail_price, 0) AS puhas_hind
FROM products;

SELECT 100 + NULL;     -- Tulemus: NULL
SELECT NULL * 5;       -- Tulemus: NULL
SELECT SUM(total_price) FROM sales;  -- SUM ignoreerib NULL-e!

--Harjutus 2A:
-- NULL-ide ülevaade customers tabelis - kliente 3150, eesnimed olemas, email puudu 380 tk, telefonid olemas
SELECT
    COUNT(*) AS kliente_kokku,
    COUNT(first_name) AS eesnimi_olemas,
    COUNT(*) - COUNT(first_name) AS eesnimi_puudub,
    COUNT(email) AS email_olemas,
    COUNT(*) - COUNT(email) AS email_puudub,
    COUNT(phone) AS telefon_olemas,
    COUNT(*) - COUNT(phone) AS telefon_puudub
FROM customers;
-- Kliendid, kellel puudub nimi VÕI e-mail - ei ole konkreetsest linnast vms seost
SELECT customer_id, first_name, last_name, email, city
FROM customers
WHERE first_name IS NULL
   OR last_name IS NULL
   OR email IS NULL
ORDER BY customer_id
LIMIT 15;

--Harjutus 2B: tühjade nimede asemel peaks kuvama "Tundmatu klient". Päring, mis kasutab COALESCE funktsiooni. Ei muuda andmeid tegelikult vaid näitab milline oleks tulemus muutes. 380 update vaja, ainult emaili väärtustes.
SELECT
    customer_id,
    COALESCE(first_name, 'Tundmatu') AS eesnimi,
    COALESCE(last_name, '') AS perekonnanimi,
    COALESCE(email, 'puudub@urbanstyle.ee') AS email,
    COALESCE(phone, 'puudub') AS telefon
FROM customers
WHERE first_name IS NULL
   OR last_name IS NULL
   OR email IS NULL
   OR phone IS NULL
ORDER BY customer_id;

--Harjutus 2C: Kontroll, kas NULL-id mõjutavad sales tabeli arvutusi
-- Võrdlus: SUM kõigist vs SUM mitte-NULL väärtustest (sama kuna SUM ignoreerib NULL väärtuseid)
SELECT
    COUNT(*) AS ridu,
    COUNT(total_price) AS summa_olemas,
    COUNT(*) - COUNT(total_price) AS summa_puudub,
    SUM(total_price) AS kogusumma,
    AVG(total_price) AS keskmine --(keskmine ei kajasta puuduvaid tellimusi)
FROM sales;

--CAST ja :: — tüübikonversioon
-- CAST süntaks (standardne SQL)
SELECT CAST('125.50' AS NUMERIC);  -- Tekst -> number
SELECT CAST('2024-01-15' AS DATE); -- Tekst -> kuupäev

-- :: süntaks (PostgreSQL-i kiirviis)
SELECT '125.50'::NUMERIC;          -- Sama tulemus
SELECT '2024-01-15'::DATE;        -- Sama tulemus

-- Kuupäev erinevates formaatides
SELECT
    sale_date,
    TO_CHAR(sale_date, 'DD.MM.YYYY') AS eesti_formaat,
    TO_CHAR(sale_date, 'YYYY-MM-DD') AS iso_formaat,
    TO_CHAR(sale_date, 'DD. Month YYYY') AS pikk_formaat
FROM sales
LIMIT 5;

-- Tekst -> kuupäev (pead ütlema, millises formaadis tekst on)
SELECT TO_DATE('15/03/2024', 'DD/MM/YYYY');  -- Tulemus: 2024-03-15
SELECT TO_DATE('2024-01-15', 'YYYY-MM-DD');  -- Tulemus: 2024-01-15

-- Leia kõik unikaalsed linnade kirjaviisid
SELECT DISTINCT city
FROM customers
ORDER BY city;

-- Ühtlusta: eemalda tühikud, muuda algustäht suureks
SELECT DISTINCT
    city AS originaal,
    TRIM(city) AS trimitud,
    UPPER(TRIM(city)) AS suurtahtedega,
    INITCAP(TRIM(city)) AS esitaht_suur
FROM customers
WHERE city IS NOT NULL
ORDER BY city;

--Harjutus 3A
-- Kuupäevade formateerimine UrbanStyle'i andmetes. Vaikimisi on sale date salvestatud TIMESTAMP formaadis, viimane tellimus 28.06.26, ehk teises kvartalis.
SELECT
    sale_id,
    sale_date,
    TO_CHAR(sale_date, 'DD.MM.YYYY') AS eesti_kuupaev,
    TO_CHAR(sale_date, 'Day') AS nadalapäev,
    TO_CHAR(sale_date, 'YYYY-"Q"Q') AS kvartal,
    EXTRACT(DOW FROM sale_date) AS paev_nr
FROM sales
ORDER BY sale_date DESC
LIMIT 10;

-- Linnade ühtlustamise diagnostika. 
SELECT
    city AS originaal,
    TRIM(city) AS trimitud,
    INITCAP(TRIM(city)) AS puhastatud,
    COUNT(*) AS kliente
FROM customers
GROUP BY city
ORDER BY city;

--Mitu erinevat kirjaviisi on samal linnal? 2 kuni 5 tk.

SELECT
    INITCAP(TRIM(city))   AS linn,
    COUNT(DISTINCT city)  AS kirjaviise,
    COUNT(*)              AS kliente
FROM customers
GROUP BY INITCAP(TRIM(city))
ORDER BY kirjaviise DESC, linn;

--Harjutus 3B: päring, mis näitab customers tabeli linnade "puhastatud" versiooni koos statistikaga. Grupeeri puhastatud linnade kaupa.
select 
INITCAP(TRIM(city)) AS linn,
 COUNT(DISTINCT city)  AS kirjaviise,
Count(*)AS kliente
FROM customers
GROUP BY INITCAP(TRIM(city))
ORDER BY kliente DESC;
--12 linna, mitmel linnal kuni 5 erinevat kirjaviisi, BROUP BY puhastatud linnadest annab õigema tulemuse kuna reaalsele sisule vastav jaotus linnade viisi. 

--Detailsem:
SELECT
    INITCAP(TRIM(city)) AS puhas_linn,
    COUNT(*) AS kliente,
    COUNT(DISTINCT city) AS erinevaid_kirjaviise,
    STRING_AGG(DISTINCT city, ', ' ORDER BY city) AS algkirjaviisid
FROM customers
WHERE city IS NOT NULL
GROUP BY INITCAP(TRIM(city))
ORDER BY kliente DESC;

--Harjutus 3C: 
-- Kontrolli hinnaveeru tüüpi ja väärtusi. Vastus No rows returned ehk ei ole ei negatiivse või 0 hinnaga ega NULL väärtuseid. 
SELECT
    product_id,
    product_name,
    retail_price,
    CASE
        WHEN retail_price IS NULL THEN 'NULL'
        WHEN retail_price = 0 THEN 'NULL (0 = puudub?)'
        WHEN retail_price < 0 THEN 'NEGATIIVNE!'
        ELSE 'OK'
    END AS hinna_staatus
FROM products
WHERE retail_price IS NULL OR retail_price <= 0
ORDER BY retail_price;

Puhastusraport:
-- Päring 1. Duplikaatide ülevaade kõigis tabelites - Kokku leitud Sales tabelis 5116 duplikaati, customers tabelis 130 ja products tabelis 12.
SELECT 'sales' AS tabel,
    COUNT(*) AS ridu_kokku,
    COUNT(DISTINCT sale_id) AS unikaalseid,
    COUNT(*) - COUNT(DISTINCT sale_id) AS duplikaate
FROM sales
UNION ALL
SELECT 'customers',
    COUNT(*),
    COUNT(DISTINCT email),
    -- COUNT(DISTINCT ...) jätab NULL-id vahele, seega loetaks e-mailita klient
    -- duplikaadiks. Lahutame need maha: õige arv on 130, mitte 510.
    COUNT(*) - COUNT(DISTINCT email) - COUNT(*) FILTER (WHERE email IS NULL)
FROM customers
UNION ALL
SELECT 'products',
    COUNT(*),
    COUNT(DISTINCT product_name),
    -- koopiatel on uus product_id, aga sama nimi: loe nime järgi
    COUNT(*) - COUNT(DISTINCT product_name)
FROM products;

--Päring 2 — NULL väärtuste raport: enim puuduvaid väärtusi customers tabelis (emailid ja lojaalsustasemed, lisaks sales tabelis customer_id)
SELECT 'customers' AS tabel, 'email' AS veerg,
       COUNT(*) - COUNT(email) AS null_arv
FROM customers
UNION ALL
SELECT 'customers', 'phone',
       COUNT(*) - COUNT(phone)
FROM customers
UNION ALL
SELECT 'customers', 'city',
       COUNT(*) - COUNT(city)
FROM customers
UNION ALL
SELECT 'customers', 'loyalty_tier',
       COUNT(*) - COUNT(loyalty_tier)
FROM customers
UNION ALL
SELECT 'customers', 'birth_year',
       COUNT(*) - COUNT(birth_year)
FROM customers
UNION ALL
SELECT 'sales', 'customer_id',
       COUNT(*) - COUNT(customer_id)
FROM sales
UNION ALL
SELECT 'sales', 'total_price',
       COUNT(*) - COUNT(total_price)
FROM sales
UNION ALL
SELECT 'products', 'product_name',
       COUNT(*) - COUNT(product_name)
FROM products
UNION ALL
SELECT 'products', 'subcategory',
       COUNT(*) - COUNT(subcategory)
FROM products
UNION ALL
SELECT 'products', 'supplier',
       COUNT(*) - COUNT(supplier)
FROM products
UNION ALL
SELECT 'products', 'retail_price',
       COUNT(*) - COUNT(retail_price)
FROM products
ORDER BY null_arv DESC;

--Päring 3 näitab kõiki unikaalseid linnade kirjaviise koos puhastatud versioonidega. 54 eri kirjaviisi 12 linna kohta.
SELECT DISTINCT
    city                    AS originaal,
    TRIM(city)              AS trimitud,
    INITCAP(TRIM(city))     AS puhastatud,
    COUNT(*)                AS kliente
FROM customers
GROUP BY city
ORDER BY INITCAP(TRIM(city)), city;


