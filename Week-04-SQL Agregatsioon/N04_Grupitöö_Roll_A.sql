--N04 Grupitöö Roll A
--Koosta Kristile müügistatistika raport: kuu- ja kategooriapõhised koondnumbrid, kuised trendid. Kasuta GROUP BY, HAVING ja CTE-d.

--Samm 1  2024. aasta iga kuu kohta: tellimuste arv, kogukäive, keskmine tellimusväärtus
  select * from sales limit 1;

  select
    date_trunc ('month', sale_date) as "Kuu",
    count (sale_id) as "Tellimuste arv",
    sum (total_price) as "Kogukäive",
    round (sum (total_price) / count (sale_id), 2) as "Keskmine tellimusväärtus"
    from sales
    where
      sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    order by "Kuu";

    select
    date_trunc ('month', sale_date) as "Kuu",
    count (sale_id) as "Tellimuste arv",
    sum (total_price) as "Kogukäive",
    round (sum (total_price) / count (sale_id), 2) as "Keskmine tellimusväärtus"
    from sales
    where
      sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    order by "Kogukäive" desc;

    select
    date_trunc ('month', sale_date) as "Kuu",
    count (sale_id) as "Tellimuste arv",
    sum (total_price) as "Kogukäive",
    round (sum (total_price) / count (sale_id), 2) as "Keskmine tellimusväärtus",
    round((sum (total_price) - lag(sum (total_price)) over (order by sum (total_price) desc)) * 100/ nullif(lag(sum (total_price)) over (order by sum (total_price) desc),0),2) as "Muutuse %"
    from sales
    where
      sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    order by "Kogukäive" desc;

    SELECT
    DATE_TRUNC('month', sale_date) AS "Kuu",
    COUNT(sale_id) AS "Tellimuste arv",
    SUM(total_price) AS "Kogukäive",
    ROUND(SUM(total_price) / COUNT(sale_id), 2) AS "Keskmine tellimusväärtus",
    COALESCE(
        ROUND(
            (COUNT(sale_id) - LAG(COUNT(sale_id)) OVER (ORDER BY COUNT(sale_id) DESC))
            * 100.0
            / NULLIF(LAG(COUNT(sale_id)) OVER (ORDER BY COUNT(sale_id) DESC), 0),
            2
        ),
        0
    ) AS "Muutuse %"
  FROM sales
  WHERE sale_date >= '2024-01-01'
  AND sale_date < '2025-01-01'
  GROUP BY DATE_TRUNC('month', sale_date)
  ORDER BY "Tellimuste arv" DESC;

  SELECT
    DATE_TRUNC('month', sale_date) AS "Kuu",
    COUNT(sale_id) AS "Tellimuste arv",
    SUM(total_price) AS "Kogukäive",
    ROUND(SUM(total_price) / COUNT(sale_id), 2) AS "Keskmine tellimusväärtus",
    COALESCE(
        ROUND(
            ((SUM(total_price) / COUNT(sale_id)) - LAG(SUM(total_price) / COUNT(sale_id)) OVER (ORDER BY SUM(total_price) / COUNT(sale_id) DESC))
            * 100.0
            / NULLIF(LAG(SUM(total_price) / COUNT(sale_id)) OVER (ORDER BY SUM(total_price) / COUNT(sale_id) DESC), 0),
            2
        ),
        0
    ) AS "Muutuse %"
  FROM sales
  WHERE sale_date >= '2024-01-01'
    AND sale_date < '2025-01-01'
  GROUP BY DATE_TRUNC('month', sale_date)
  ORDER BY "Keskmine tellimusväärtus" DESC;

--Samm 2  Müük kategooriate kaupa: toodete arv, kogumüük, keskmine hind
  select * from products limit 1;
  
  select
    p.category as "Kategooria",
    count (distinct p.product_id) as "Toodete arv",
    sum (s.total_price) as "Kogumüük",
    round (sum(s.total_price) / sum(s.quantity), 2) as "Keskmine toodehind"
    from sales s
    join products p on p.product_id = s.product_id
    group by p.category
    order by p.category;

--Samm 3  Muutus kuust kuusse
  with kuu_myyk as (
    select
      date_trunc ('month', sale_date) as "Kuu",
      sum(total_price) as "Käive"
    from sales
    where sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    )
    select
    "Kuu",
    "Käive",
    lag("Käive") over (order by "Kuu") as "Eelmine kuu",
    "Käive" - lag("Käive") over (order by "Kuu") as "Muutus"
    from kuu_myyk
    order by "Kuu";

--Samm 4  Muutus kuust kuusse + kasvuprotsent

  with kuu_myyk as (
    select
      date_trunc ('month', sale_date) as "Kuu",
      sum(total_price) as "Käive"
    from sales
    where sale_date >= '2024-01-01'
      and sale_date < '2025-01-01'
    group by date_trunc ('month', sale_date)
    )
    select
    "Kuu",
    "Käive",
    lag("Käive") over (order by "Kuu") as "Eelmine kuu",
    "Käive" - lag("Käive") over (order by "Kuu") as "Muutus",
    round(("Käive" - lag("Käive") over (order by "Kuu")) * 100/ (lag("Käive") over (order by "Kuu")),2) as "Muutuse %"
    from kuu_myyk
    order by "Kuu";
