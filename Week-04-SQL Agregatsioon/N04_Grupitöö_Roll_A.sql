--N04 Grupitöö Roll A
--Koosta Kristile müügistatistika raport: kuu- ja kategooriapõhised koondnumbrid, kuised trendid. Kasuta GROUP BY, HAVING ja CTE-d.

--Samm 1  2024. aasta iga kuu kohta: tellimuste arv, kogukäive, keskmine tellimusväärtus
  --Tabeli struktuur
  select * from sales limit 10;

  --Tabelid (sorteerimisvalikut võib muuta)
  select
    date_trunc ('month', sale_date) as "Kuu",
    count (sale_id) as "Tellimuste arv",
    round(sum(total_price), 0) as "Kogukäive",
    round (sum (total_price) / count (sale_id), 2) as "Keskmine tellimusväärtus"
    from sales
    where
      sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by "Kuu"
    order by "Kuu"
    --order by "Tellimuste arv" desc
    --order by "Kogukäive" desc
    --order by "Keskmine tellimusväärtus" desc 
  ;

  --Tellimuse muutuse %-ga
  select
    date_trunc('month', sale_date) as "Kuu",
    count(sale_id) as "Tellimuste arv",
    coalesce(round((count(sale_id) - lag(count(sale_id)) over (order by count(sale_id) desc)) * 100.0/ nullif(lag(count(sale_id)) over (order by count(sale_id) desc), 0), 2), 0) as "Tellimuste muutuse %",
    round(sum(total_price), 0) as "Kogukäive",
    round(sum(total_price) / count(sale_id), 2) as "Keskmine tellimusväärtus"
    from sales
    where sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by "Kuu"
    order by "Tellimuste arv" DESC
  ;

  --Kogukäibe muutuse %-ga
  select
    date_trunc ('month', sale_date) as "Kuu",
    count (sale_id) as "Tellimuste arv",
    round(sum(total_price), 0) as "Kogukäive",
    round((sum (total_price) - lag(sum (total_price)) over (order by sum (total_price) desc)) * 100/ nullif(lag(sum (total_price)) over (order by sum (total_price) desc),0),2) as "Käibe muutuse %",
    round (sum (total_price) / count (sale_id), 2) as "Keskmine tellimusväärtus"
    from sales
    where
      sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by "Kuu"
    order by "Kogukäive" desc
  ;
  
  --Keskmise tellimuse muutuse %-ga
  select
    date_trunc('month', sale_date) as "Kuu",
    count(sale_id) as "Tellimuste arv",
    round(sum(total_price), 0) as "Kogukäive",
    round(sum(total_price) / count(sale_id), 2) as "Keskmine tellimusväärtus",
    coalesce(round((sum(total_price) / count(sale_id) - lag(sum(total_price) / count(sale_id)) over (order by sum(total_price) / count(sale_id) desc)) * 100.0/ nullif(lag(sum(total_price) / count(sale_id)) over (order by sum(total_price) / count(sale_id) desc), 0), 2), 0) as "Keskmise tellimusväärtuse muutuse %"
    from sales
    where sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by "Kuu"
    order by "Keskmine tellimusväärtus" DESC
  ;

--Samm 2  Müük kategooriate kaupa: toodete arv, kogumüük, keskmine hind
  --Tabeli struktuur
  select * from products limit 1;
  
  select
    p.category as "Kategooria",
    count (distinct p.product_id) as "Toodete arv",
    count (distinct s.sale_id) as "Müügid",
    sum (s.quantity) as "Müüdud ühikud",
    round (sum (s.total_price), 0) as "Kogumüük",
    round (sum(s.total_price) / sum(s.quantity), 2) as "Keskmine toodehind"
    from sales s
    join products p on p.product_id = s.product_id
    where sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'group by p.category
    order by p.category
  ;

--Samm 3  Muutus kuust kuusse
  with kuu_myyk as (
    select
      date_trunc ('month', sale_date) as "Kuu",
      sum(total_price) as "Käive"
    from sales
    where sale_date >= '2023-12-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    )
    select
    "Kuu",
    "Käive",
    lag("Käive") over (order by "Kuu") as "Eelmine kuu",
    "Käive" - lag("Käive") over (order by "Kuu") as "Muutus"
    from kuu_myyk
    order by "Kuu"
  ;

--Samm 4  Muutus kuust kuusse + kasvuprotsent

  with kuu_myyk as (
    select
      date_trunc ('month', sale_date) as "Kuu",
      sum(total_price) as "Käive"
    from sales
    where sale_date >= '2023-12-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    )
    select
    "Kuu",
    "Käive",
    lag("Käive") over (order by "Kuu") as "Eelmise kuu käive",
    "Käive" - lag("Käive") over (order by "Kuu") as "Käibe muutus",
    round(("Käive" - lag("Käive") over (order by "Kuu")) * 100/ (lag("Käive") over (order by "Kuu")),2) as "Käibe muutuse %"
    from kuu_myyk
    order by "Kuu"
  ;

--
