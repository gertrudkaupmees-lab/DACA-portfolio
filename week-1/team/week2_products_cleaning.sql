--GT week 1 Gertrud roll B customers – kliendid
--Sisendi kontroll
select
  COUNT(*)
from
  customers;

-- Mitu klienti on kokku?
select
  COUNT(*) as klientide_arv
from
  customers;

--3150 so arvestades lisatud andmeid, arvestamata duplikaate
--(lisapäring duplikaatide tuvastamiseks emaili alusel)
select
  email,
  COUNT(*) as mitu_korda
from
  customers
group by
  email
having
  COUNT(*) > 1;

--(v2 lisapäring duplikaatide tuvastamiseks)
select
  COUNT(email) as kokku,
  COUNT(distinct email) as unikaalseid,
  COUNT(email) - COUNT(distinct email) as duplikaate
from
  customers;

-- pärin tvastab emaili alusel 130 duplikaati.
-- Millised veerud ja andmed tabelis on? 
select
  *
from
  customers
limit
  10;

-- Millised linnad on esindatud? 
select distinct
  city
from
  customers;

-- (Lisa päring eelmisele)
select distinct
  lower(city) as city
from
  customers
order by
  city;

--(lisapäring 2 kuna nimedes tühikud lisaks suur ja väiketähtede erinevusele)
select distinct
  initcap(lower(trim(city))) as city
from
  customers
order by
  city;

-- lõplik päringu vastus:
--| Haapsalu   |
--| Jõhvi      |
--| Kuressaare |
--| Narva      |
--| Paide      |
--| Pärnu      |
--| Rakvere    |
--| Tallinn    |
--| Tartu      |
--| Valga      |
--| Viljandi   |
--| Võru       |
-- Tallinna kliendid, sorteeritud nime järgi
select
  *
from
  customers
where
  city = 'Tallinn'
order by
  last_name asc
limit
  15;

-- Vanim ja uusim registreerimine
select
  MIN(registration_date) as vanim, --2020-01-02
  MAX(registration_date) as uusim --2025-02-27
from
  customers;

-- Mitu klienti, kus eesnimi on puudu? -- 0
select
  COUNT(*) - COUNT(first_name) as puuduvad_eesnimed
from
  customers;

-- Mitu klienti, kus e-mail on puudu? -380
select
  COUNT(*) - COUNT(email) as puuduvad_emailid
from
  customers;

-- lisapäring (millistes veergudes on NULL infoga lahtreid)
SELECT
  COUNT(*) as kokku_ridu,
  COUNT(*) - COUNT(customer_id) as kliendi_tunnus_null,
  COUNT(*) - COUNT(first_name) as eesnimi_null,
  COUNT(*) - COUNT(last_name) as perekonnanimi_null,
  COUNT(*) - COUNT(email) as email_null,
  COUNT(*) - COUNT(phone) as tel_null,
  COUNT(*) - COUNT(city) as linn_null,
  COUNT(*) - COUNT(registration_date) as registreerimine_null,
  COUNT(*) - COUNT(loyalty_tier) as tase_null,
  COUNT(*) - COUNT(birth_year) as sünnikuup_null
FROM customers;
