--Harjutus 1A: Shu — kopeeri ja käivita 
--Päring 1 — Vaata tabelit:
select
  *
from
  sales
limit
  5;

--Päring 2 — Vali konkreetsed veerud:
select
  sale_id,
  customer_id,
  total_price,
  sale_date
from
  sales
limit
  10;

--Päring 3 — Sorteeri ja piira:
select
  sale_id,
  total_price as summa
from
  sales
order by
  total_price desc
limit
  5;

--Harjutus 1B: Shu/Ha 
-- 5 väikseimat müüki:
select
  sale_id,
  total_price as summa
from
  sales
order by
  total_price asc
limit
  5;

--Harjutus 1C: Rakendus — vali ise veerud ;  tellimuste loetelu koos kliendi ID, kuupäeva ja summaga — sorteerituna kuupäeva järgi (uuemad enne). Kasuta LIMIT 20
-- Sinu päring Toomase jaoks:
select
  customer_id,
  total_price as summa,
  sale_date
from
  sales
order by
  sale_date desc
limit
  20;

--WHERE Võrdlusoperaatorid
-- UrbanStyle näide: müügid üle 100 euro
select
  sale_id,
  total_price
from
  sales
where
  total_price > 100
order by
  total_price desc;

--Toomasele üle 500
-- UrbanStyle näide: müügid üle 500 euro
select
  sale_id,
  total_price
from
  sales
where
  total_price > 500
order by
  total_price desc;

--Samm 3: BETWEEN, IN, LIKE
-- Müügid vahemikus 100-500 eurot
select
  sale_id,
  total_price
from
  sales
where
  total_price between 100 and 500;

-- Müügid Tallinna VÕI Tartu kauplustest
select
  sale_id,
  total_price,
  channel
from
  sales
where
  store_location in ('Tallinn', 'Tartu');

-- Kliendid, kelle nimi algab "K"-ga 'K%', Lõppeb "son"-ga '%son', Sisaldab "anna" '%anna%'
select
  customer_id,
  first_name,
  last_name
from
  customers
where
  first_name like 'K%';

--Samm 4: AND ja OR  
--Suured müügid Tallinnast
-- AND — mõlemad tingimused peavad olema tõesed:
select
  sale_id,
  total_price,
  channel
from
  sales
where
  total_price > 500
  and store_location = 'Tallinn';

--OR — vähemalt üks tingimus peab olema tõene
-- Müügid, mis on kas väga suured VÕI väga väikesed
select
  sale_id,
  total_price
from
  sales
where
  total_price > 500
  or total_price < 10;

--AND ja OR kombineerides kasuta sulge, et vältida segadust:
-- Selge järjekord sulgudega
select
  sale_id,
  total_price,
  channel
from
  sales
where
  (
    store_location = 'Tallinn'
    or store_location = 'Tartu'
  )
  and total_price > 100;

--Harjutus 2A: Shu
--Päring 1 — Suured tellimused:
select
  sale_id,
  customer_id,
  total_price
from
  sales
where
  total_price > 500
order by
  total_price desc
limit
  10;

--Mitu tellimust on üle 500 euro Vasuts 2499
select
  Count(*)
from
  sales
where
  total_price > 500;

--Päring 2 — Kindla perioodi müügid
select
  sale_id,
  sale_date,
  total_price
from
  sales
where
  sale_date between '2024-01-01' and '2024-03-31'
order by
  sale_date;

--Mitu müüki oli 2024. aasta esimeses kvartalis? Vastus 1604
select
  Count(*)
from
  sales
where
  sale_date between '2024-01-01' and '2024-03-31';

--Päring 3 — NULL väärtuste otsimine:
select
  sale_id,
  customer_id,
  total_price
from
  sales
where
  customer_id is null;

--Mitu tellimust on ilma kliendi ID-ta? Vastus 1487
select
  Count(*)
from
  sales
where
  customer_id is null;

--Harjutus 2B: Shu/Ha 
--Toomas tahab näha kõiki tellimusi üle 200 eur ja 2024 aastal - 4233 tk
select
  Count(*)
from
  sales
where
  total_price > 200 and
  sale_date between '2024-01-01' and '2024-12-31';

--lisapäring koos channeliga
select
  Count(*)
from
  sales
where
  total_price > 200 and
  sale_date between '2024-01-01' and '2024-12-31' and channel = 'online';

-- 2C kõik tellimused, kus midagi on kahtlast — kas summa on 0 või väiksem, või kliendi ID puudub.
Select customer_id, total_price, sale_id
from sales
where customer_id IS NULL OR total_price <=0
ORDER BY total_price ASC;

--kontroll (0 hindu pole)
Select customer_id, total_price, sale_id
from sales
where total_price =0;

--kontroll (tühja väärtusega hindu pole)
Select customer_id, total_price, sale_id
from sales
where total_price IS NULL;

--osa 3.2 DISTINCT ja COUNT
-- Kõik kanalid (korduvad)
SELECT channel
FROM sales;
-- Tulemus: tuhandeid ridu, paljud korduvad

-- Ainult unikaalsed kanalid
SELECT DISTINCT channel
FROM sales;

-- Unikaalsed kanali ja koguse kombinatsioonid
SELECT DISTINCT channel, quantity
FROM sales;

-- Mitu rida on tabelis kokku? 15234
SELECT COUNT(*) AS ridade_arv
FROM sales;

-- Mitu rida omab customer_id väärtust (mitte NULL)? 13747
SELECT COUNT(customer_id) AS klientidega_tellimused
FROM sales;

-- Mitu ERINEVAT klienti on tellimusi teinud? 2558
SELECT COUNT(DISTINCT customer_id) AS unikaalseid_kliente
FROM sales;

-- Mitu customer_id on NULL? 1487
SELECT
    COUNT(*) AS kokku,
    COUNT(customer_id) AS klientidega,
    COUNT(*) - COUNT(customer_id) AS puuduvaid
FROM sales;

--Dulikaatide tuvastamine
-- Samm A: Mitu rida kokku? 15234
SELECT COUNT(*) FROM sales;
-- Samm B: Mitu unikaalset sale_id on?10118
SELECT COUNT(DISTINCT sale_id) FROM sales;
-- Kui A > B, siis on duplikaadid

--3A ülesanne Ridu kokku: 15234  ●	Klientidega tellimusi 13747 ●	Puuduvaid kliente 1487 ●	Unikaalseid kliente 2558
SELECT
    COUNT(*) AS ridade_arv,
    COUNT(customer_id) AS klientidega,
    COUNT(*) - COUNT(customer_id) AS puudub_klient,
    COUNT(DISTINCT customer_id) AS unikaalseid_kliente
FROM sales;

--	Unikaalsed kanalid: online ja pood
SELECT DISTINCT channel
FROM sales
ORDER BY channel;

--Unikaalsed maksemeetodid järelmaks, kaart ja sularaha
SELECT DISTINCT payment_method
FROM sales
ORDER BY payment_method;


--3B ülesanne - Duplikaatide analüüs

-- kokku ridu 15234
SELECT COUNT(*) AS kokku FROM sales;

--unikaalsete sale_id-de arv: 10118
SELECT COUNT(DISTINCT sale_id) AS unikaalseid FROM sales;

--Duplikaate 5116
SELECT COUNT(*) - COUNT(DISTINCT sale_id)
FROM sales;

--Custoers tabeli duplikaadid 510 tk
SELECT
    COUNT(*) AS kokku,
    COUNT(DISTINCT email) AS unikaalseid_emaile,
    COUNT(*) - COUNT(DISTINCT email) AS duplikaatseid
FROM customers;

--3C raport kokku tooteid 362 sh 5 erinevat kategooriat, puuduvaid hindu ei tuvastanud. 
SELECT
    COUNT(*) AS kokku,
    COUNT(DISTINCT category) AS unikaalne_kategooria,
    COUNT (*) - COUNT (cost_price) AS hindadeta
FROM products;

--Concrete integreeriv harjutus
-- Küsimus: mitu duplikaati on? Meie tabelis on 15234 rida, millest 5116 on duplikaadid
SELECT
    COUNT(*) AS ridu_kokku,
    COUNT(DISTINCT sale_id) AS unikaalseid,
    COUNT(*) - COUNT(DISTINCT sale_id) AS duplikaate
FROM sales;
--"1487 tellimusel puudub kliendi ID."
select
COUNT(*) - COUNT(customer_id) AS puudu
FROM sales;

-- Suurim müük oli 2170,4 eur. (päring 10 suurimat)
SELECT sale_id, customer_id, total_price
FROM sales
ORDER BY total_price desc 
LIMIT 10;

--10 väikseimat tellimust JA read, kus summa on 0 või väiksem
--"Leidsime 305 tellimust, kus summa on 0 või negatiivne."
SELECT COUNT(total_price) AS hinnad
FROM sales
WHERE total_price <= 0;

SELECT sale_id, customer_id, total_price
FROM sales
ORDER BY total_price asc 
LIMIT 10

