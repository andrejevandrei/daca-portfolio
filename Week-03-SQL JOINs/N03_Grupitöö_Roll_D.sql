--N03 Grupitöö Roll D
--Anna: "Ma tahan teada, millised kliendid pole kunagi midagi ostnud. Ja millised tooted pole kunagi müüdud! Ma tahan teada KÕIKE! Kes on parimad kliendid? Millised tooted müüvad? Millised müügikanalid ja linnad töötavad? Ja... kes on need kliendid, kes registreerusid aga pole kunagi ostnud?!"

--Müügikanalid + Kliendid (INNER JOIN + mitme tabeli JOIN)
--Mitme tabeli JOIN: millised müügikanalid toovad enim müüke ja millised kliendid kasutavad milliseid kanaleid? Koosta müügikanalite analüüs Annale

--Samm 0  Vaatame tabelite struktuuri
  select * from customers limit 1;
  select * from sales limit 10;
  select * from products limit 1;

--Samm 1  Vaatame müügikanalid - 2 (online ja pood)
  select
    count (distinct channel) as "Müügikanalid"
    from sales
  ;

  select 
    distinct channel as "Müügikanalid"
    from sales
    order by channel
  ;
    
--Samm 2  Milline kanal toob enim müüke - poodides on umbes x2
  select
    channel as "Müügikanal",
    replace(to_char(count (distinct customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(count (sale_id), 'fm999g999g999'), ',', ' ') as "Ostud",
    replace(to_char(sum (quantity), 'fm999g999g999'), ',', ' ') as "Müüdud ühikud",
    replace(to_char(sum (total_price), 'fm999g999g999'), ',', ' ') as "Käive",
    replace(to_char(round(avg(total_price),2), 'fm999g999g999'), ',', ' ') as "Keskmine ost",
    replace(to_char(round(sum(total_price) filter (where customer_id is not null) /count(distinct customer_id),0), 'fm999g999g999'), ',', ' ') as "Keskmine müük per klient"
    from sales
    group by channel
  ;

--Samm 3  Millistest linnadest kliendid milliseid kanaleid kasutavad - 
  select
    c.city as "Linn",
    s.channel as "Müügikanal",
    replace(to_char(count (distinct c.customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(sum (s.total_price), 'fm999g999g999'), ',', ' ') as "Käive"
    from sales s
    inner join customers c on s.customer_id = c.customer_id
    group by s.channel, c.city
    order by c.city, s.channel, sum(s.total_price) desc
  ;
  
  --TOP3 ja muude linnade ülevaade
  with customer_channels as (
    select
      case
        when c.city in ('Tallinn', 'Tartu', 'Pärnu') then c.city
        else 'Muud linnad'
        end as city,
      c.customer_id,
      max(case when s.channel = 'pood' then 1 else 0 end) as has_pood,
      max(case when s.channel = 'online' then 1 else 0 end) as has_online,
      sum(s.total_price) as total_price,
      count(s.sale_id) as sale_count
    from sales s
    inner join customers c on s.customer_id = c.customer_id
    group by
      case
        when c.city in ('Tallinn', 'Tartu', 'Pärnu') then c.city
        else 'Muud linnad'
        end,
      c.customer_id
    )
    select
    city as "Linn",
    case
        when has_pood = 1 and has_online = 0 then 'Ainult pood'
        when has_pood = 0 and has_online = 1 then 'Ainult online'
        when has_pood = 1 and has_online = 1 then 'Pood + online'
    end as "Müügikanal",
    count(distinct customer_id) as "Kliendid",
    round(sum(total_price),0) as "Käive",
    round(sum(total_price) /nullif(sum(sale_count),0),0) as "Keskmine ost",
    round(sum(total_price) /count(distinct customer_id),0) as "Keskmine müük per klient"
    from customer_channels
    group by city, has_pood, has_online
    order by
      case city
        when 'Tallinn' then 1
        when 'Tartu' then 2
        when 'Pärnu' then 3
        else 4
      end,
      "Müügikanal";

--Samm 4  Millised tooted müüvad millises kanalis?
  --Tooted
  select
    s.channel as "Müügikanal",
    p.product_name as "Toode",
    replace(to_char(count (distinct c.customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(sum (s.total_price), 'fm999g999g999'), ',', ' ') as "Käive",
    replace(to_char(round(avg(s.total_price),2), 'fm999g999g999'), ',', ' ') as "Keskmine ost"
    from sales s
    inner join customers c on s.customer_id = c.customer_id
    inner join products p on s.product_id = p.product_id
    group by s.channel, p.product_name
    order by p.product_name, sum(s.total_price) desc
  ;

  --Tooterühmad
  select
    s.channel as "Müügikanal",
    p.category as "Tootekategooria",
    replace(to_char(count (distinct c.customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(sum (s.total_price), 'fm999g999g999'), ',', ' ') as "Käive",
    replace(to_char(round(avg(s.total_price),2), 'fm999g999g999'), ',', ' ') as "Keskmine ost"
    from sales s
    inner join customers c on s.customer_id = c.customer_id
    inner join products p on s.product_id = p.product_id
    group by s.channel, p.category
    order by p.category, sum(s.total_price) desc
  ;

--Samm 5  Leia kõige efektiivsem kanal
  select
    channel as "Müügikanal",
    replace(to_char(count (distinct customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(count (sale_id), 'fm999g999g999'), ',', ' ') as "Ostud",
    replace(to_char(round(avg(total_price),2), 'fm999g999g999'), ',', ' ') as "Keskmine ost",
    replace(to_char(round(sum(total_price) filter (where customer_id is not null)/count(distinct customer_id),0), 'fm999g999g999'), ',', ' ') as "Keskmine müük per klient"
    from sales
    group by channel
    order by "Keskmine müük per klient"
  ;

--Samm 6  Iga kanali müügijaotus
  select
    case
      when store_location = 'Tallinn' then 'Tallinn pood'
      when store_location = 'Tartu' then 'Tartu pood'
      when store_location = 'Pärnu' then 'Pärnu pood'
      else 'E-pood'
    end as "Kauplused",
    replace(to_char(sum (total_price), 'fm999g999g999'), ',', ' ') as "Müügitulu",
    replace(to_char(count (sale_id), 'fm999g999g999'), ',', ' ') as "Ostud",
    replace(to_char(count (distinct customer_id), 'fm999g999g999'), ',', ' ') as "Kliendid",
    replace(to_char(round(avg(total_price),2), 'fm999g999g999'), ',', ' ') as "Keskmine ost",
    replace(to_char(round(sum(total_price) filter (where customer_id is not null)/count(distinct customer_id),0), 'fm999g999g999'), ',', ' ') as "Keskmine müük per klient"
    from sales
    group by store_location, channel
    order by sum (total_price) desc
  ;

--Samm lisa Poodide analüüs

  with
    customer_shops as (
    select
      customer_id,
      count (distinct store_location) as shop_count,
      sum (total_price) as total_spending,
      count (sale_id) as purchases
    from sales
    where store_location is not null
      and customer_id is not null
    GROUP BY customer_id
    )
    select
    shop_count as "Kaupluste arv",
    count (*) as "Klientide arv",
    round (sum (total_spending), 0) as "Müügitulu",
    sum (purchases) as "Ostud",
    round(sum(total_spending)/sum (purchases), 2) as "Keskmine ost",
    round(sum(total_spending)/count(*),2) as "Keskmine müük per klient"
    from customer_shops
    group by shop_count
    order by shop_count
  ;


SELECT        s.channel AS müügikanal,        COUNT(DISTINCT s.customer_id) AS kliente,        SUM(s.total_price) AS kogumüük,        ROUND(SUM(s.total_price) / COUNT(DISTINCT s.customer_id), 2) AS müük_per_klient    FROM sales s    GROUP BY s.channel    ORDER BY müük_per_klient DESC

WITH customer_shops AS (
    SELECT
        customer_id,
        COUNT(DISTINCT COALESCE(store_location, 'E-pood')) AS shop_count,
        SUM(total_price) AS total_spending,
        COUNT(sale_id) AS purchases
    FROM sales
    GROUP BY customer_id
)

SELECT
    shop_count AS "Kaupluste arv",
    COUNT(*) AS "Klientide arv",
    ROUND(SUM(total_spending), 0) AS "Müügitulu",
    SUM(purchases) AS "Ostud",
    ROUND(SUM(total_spending) / NULLIF(SUM(purchases), 0), 2) AS "Keskmine ost",
    ROUND(SUM(total_spending) / COUNT(*), 2) AS "Keskmine müük per klient"
FROM customer_shops
GROUP BY shop_count
ORDER BY shop_count;



SELECT
    customer_id,
    COUNT(sale_id) AS "Ostud",
    ROUND(SUM(total_price), 2) AS "Müügitulu",
    COUNT(DISTINCT store_location) AS "Füüsilisi kauplusi",
    BOOL_OR(store_location IS NULL) AS "Ostnud E-poest"
FROM sales
WHERE customer_id IS NOT NULL
GROUP BY customer_id
HAVING
    BOOL_OR(store_location = 'Tallinn')
    AND BOOL_OR(store_location = 'Tartu')
    AND BOOL_OR(store_location = 'Pärnu')
    AND BOOL_OR(store_location IS NULL)
ORDER BY SUM(total_price) DESC
limit 300;





  SELECT
    CASE
        WHEN store_location = 'Tallinn' THEN 'Tallinn pood'
        WHEN store_location = 'Tartu' THEN 'Tartu pood'
        WHEN store_location = 'Pärnu' THEN 'Pärnu pood'
        ELSE 'E-pood'
    END AS "Kauplused",
    ROUND(SUM(total_price), 0) AS "Müügitulu",
    COUNT(sale_id) AS "Ostud",
    COUNT(DISTINCT customer_id) AS "Kliendid",
    ROUND(SUM(total_price) / COUNT(sale_id), 0) AS "Keskmine ost",
    ROUND(SUM(total_price) / COUNT(DISTINCT customer_id), 0) AS "Keskmine müük per klient"
FROM sales
GROUP BY store_location, channel

UNION ALL

SELECT
    'Pood kokku' AS "Kauplused",
    ROUND(SUM(total_price), 0),
    COUNT(sale_id),
    COUNT(DISTINCT customer_id),
    ROUND(SUM(total_price) / COUNT(sale_id), 0),
    ROUND(SUM(total_price) / COUNT(DISTINCT customer_id), 0)
FROM sales
WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')

ORDER BY 2 DESC

SELECT
    CASE
        WHEN GROUPING(store_location) = 1 THEN 'Pood kokku'
        WHEN store_location = 'Tallinn' THEN 'Tallinn pood'
        WHEN store_location = 'Tartu' THEN 'Tartu pood'
        WHEN store_location = 'Pärnu' THEN 'Pärnu pood'
        ELSE 'E-pood'
    END AS "Kauplused",

    ROUND(SUM(total_price), 0) AS "Müügitulu",
    COUNT(sale_id) AS "Ostud",
    COUNT(DISTINCT customer_id) AS "Kliendid",
    ROUND(SUM(total_price) / NULLIF(COUNT(sale_id), 0), 0) AS "Keskmine ost",
    ROUND(SUM(total_price) / NULLIF(COUNT(DISTINCT customer_id), 0), 0) AS "Keskmine müük per klient"

FROM sales

GROUP BY GROUPING SETS (
    (store_location, channel),
    (channel)
)
HAVING
    GROUPING(store_location) = 0
    OR (
        GROUPING(store_location) = 1
        AND channel IS NOT NULL
        AND BOOL_AND(store_location IS NOT NULL)
    )

ORDER BY 2 DESC;

WITH customer_shops AS (
    SELECT
        customer_id,
        COUNT(DISTINCT store_location) AS shop_count
    FROM sales
    WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
      AND customer_id IS NOT NULL
    GROUP BY customer_id
)

SELECT
    shop_count AS "Kaupluste arv",
    COUNT(*) AS "Klientide arv"
FROM customer_shops
GROUP BY shop_count
ORDER BY shop_count;

WITH customer_shops AS (
    SELECT
        customer_id,
        BOOL_OR(store_location = 'Tallinn') AS tallinn,
        BOOL_OR(store_location = 'Tartu') AS tartu,
        BOOL_OR(store_location = 'Pärnu') AS parnu,
        SUM(total_price) AS total_spending,
        COUNT(sale_id) AS purchases
    FROM sales
    WHERE store_location IN ('Tallinn', 'Tartu', 'Pärnu')
      AND customer_id IS NOT NULL
    GROUP BY customer_id
),

customer_groups AS (
    SELECT
        CASE
            WHEN tallinn AND tartu AND parnu
                THEN 'Tallinn + Tartu + Pärnu'
            WHEN tallinn AND tartu
                THEN 'Tallinn + Tartu'
            WHEN tallinn AND parnu
                THEN 'Tallinn + Pärnu'
            WHEN tartu AND parnu
                THEN 'Tartu + Pärnu'
            WHEN tallinn
                THEN 'Ainult Tallinn'
            WHEN tartu
                THEN 'Ainult Tartu'
            WHEN parnu
                THEN 'Ainult Pärnu'
        END AS grupp,
        total_spending,
        purchases
    FROM customer_shops
)

SELECT
    grupp AS "Kliend grupp",
    ROUND(SUM(total_spending), 2) AS "Müügitulu",
    SUM(purchases) AS "Ostud",
    COUNT(*) AS "Kliendid",
    ROUND(
        SUM(total_spending)::numeric /
        NULLIF(SUM(purchases), 0), 2
    ) AS "Keskmine ost",
    ROUND(
        SUM(total_spending)::numeric /
        NULLIF(COUNT(*), 0), 2
    ) AS "Keskmine müük kliendi kohta"
FROM customer_groups
GROUP BY grupp
ORDER BY SUM(total_spending) DESC;



SELECT
    COUNT(*) AS "Kõik ostud",
    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS "Ostud ilma kliendita",
    COUNT(*) FILTER (
        WHERE customer_id IS NOT NULL
    ) AS "Ostud kliendiga"
FROM sales;



SELECT
    COUNT(DISTINCT customer_id) AS "Kliente kokku",
    COUNT(sale_id) AS "Ostud kokku",
    COUNT(DISTINCT customer_id) FILTER (
        WHERE store_location IS NULL
    ) AS "E-poe kliendid",
    COUNT(sale_id) FILTER (
        WHERE store_location IS NULL
    ) AS "E-poe ostud",
    COUNT(DISTINCT customer_id) FILTER (
        WHERE store_location IS NOT NULL
    ) AS "Füüsiliste poodide kliendid",
    COUNT(sale_id) FILTER (
        WHERE store_location IS NOT NULL
    ) AS "Füüsiliste poodide ostud"
FROM sales
WHERE customer_id IS NOT NULL;

WITH customer_shops AS (
    SELECT
        customer_id,
        COUNT(DISTINCT COALESCE(store_location, 'E-pood')) AS shop_count,
        SUM(total_price) AS total_spending,
        COUNT(sale_id) AS purchases
    FROM sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)

SELECT
    shop_count AS "Kaupluste arv",
    COUNT(*) AS "Klientide arv",
    SUM(purchases) AS "Ostud",
    ROUND(SUM(total_spending), 0) AS "Müügitulu"
FROM customer_shops
GROUP BY shop_count
ORDER BY shop_count;

select count (*) from sales

SELECT
    CASE
        WHEN store_location IS NULL THEN 'E-pood'
        ELSE 'Füüsiline pood'
    END AS "Kanal",
    COUNT(sale_id) AS "Ostud",
    COUNT(DISTINCT customer_id) AS "Kliendid",
    ROUND(SUM(total_price), 0) AS "Müügitulu kokku",
    ROUND(
        SUM(total_price) FILTER (WHERE customer_id IS NOT NULL), 0
    ) AS "Müügitulu tuvastatud klientidelt"
FROM sales
GROUP BY 1;


select
    channel as "Müügikanal",
    round(sum(total_price) filter (where customer_id is not null) /count(distinct customer_id),0) as "Keskmine müük per klient"
    from sales
    group by channel
  ;

select
    case
      when store_location = 'Tallinn' then 'Tallinn pood'
      when store_location = 'Tartu' then 'Tartu pood'
      when store_location = 'Pärnu' then 'Pärnu pood'
      else 'E-pood'
    end as "Kauplused",
    round(sum(total_price) filter (where customer_id is not null)/count(distinct customer_id),0) as "Keskmine müük per klient"
    from sales
    group by store_location, channel
    order by sum (total_price) desc
  ;

  with
    customer_shops as (
    select
      customer_id,
      count (distinct store_location) as shop_count,
      sum (total_price) as total_spending,
      count (sale_id) as purchases
    from sales
    where store_location is not null
      and customer_id is not null
    GROUP BY customer_id
    )
    select
    shop_count as "Kaupluste arv",
    round(sum(total_spending)/count(*),2) as "Keskmine müük per klient"
    from customer_shops
    group by shop_count
    order by shop_count
  ;

WITH customer_shops AS (
    SELECT
        customer_id,
        COUNT(DISTINCT store_location) AS shop_count,
        SUM(total_price) AS total_spending,
        COUNT(sale_id) AS purchases
    FROM sales
    WHERE store_location IS NOT NULL
      AND customer_id IS NOT NULL
      AND channel = 'pood'
    GROUP BY customer_id
)
SELECT
    shop_count AS "Kaupluste arv",
    COUNT(*) AS "Klientide arv",
    ROUND(AVG(total_spending), 2) AS "Keskmine müük kliendi kohta",
    ROUND(AVG(purchases), 2) AS "Keskmine ostude arv"
FROM customer_shops
GROUP BY shop_count
ORDER BY shop_count;

SELECT
    CASE
        WHEN channel = 'online' THEN 'E-pood'
        WHEN store_location = 'Tallinn' THEN 'Tallinn pood'
        WHEN store_location = 'Tartu' THEN 'Tartu pood'
        WHEN store_location = 'Pärnu' THEN 'Pärnu pood'
        ELSE 'Muu'
    END AS "Müügikoht",

    ROUND(
        SUM(total_price) FILTER (
            WHERE customer_id IS NOT NULL
        ), 2
    ) AS "Müügitulu",

    COUNT(DISTINCT customer_id) AS "Klientide arv",

    ROUND(
        SUM(total_price) FILTER (
            WHERE customer_id IS NOT NULL
        )::numeric /
        NULLIF(COUNT(DISTINCT customer_id), 0), 2
    ) AS "Keskmine müük kliendi kohta"

FROM sales
GROUP BY 1
ORDER BY 4 DESC;

WITH customer_store_spending AS (
    SELECT
        customer_id,
        store_location,
        SUM(total_price) AS store_spending,
        COUNT(sale_id) AS purchases
    FROM sales
    WHERE customer_id IS NOT NULL
      AND channel = 'pood'
      AND store_location IN ('Tallinn', 'Tartu', 'Pärnu')
    GROUP BY customer_id, store_location
),

customer_preferences AS (
    SELECT
        customer_id,
        store_location,
        store_spending,
        purchases,
        SUM(store_spending) OVER (
            PARTITION BY customer_id
        ) AS total_spending,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY store_spending DESC, store_location
        ) AS store_rank
    FROM customer_store_spending
)

SELECT
    store_location AS "Peamine kauplus",
    COUNT(*) AS "Klientide arv",
    ROUND(AVG(store_spending / total_spending * 100), 2)
        AS "Keskmine osakaal kliendi kulutustest"
FROM customer_preferences
WHERE store_rank = 1
GROUP BY store_location
ORDER BY COUNT(*) DESC;

select count (distinct customer_id) from sales

WITH customer_channels AS (
    SELECT
        c.city,
        c.customer_id,
        MAX(CASE WHEN s.channel = 'pood' THEN 1 ELSE 0 END) AS has_pood,
        MAX(CASE WHEN s.channel = 'online' THEN 1 ELSE 0 END) AS has_online,
        SUM(s.total_price) AS total_price
    FROM sales s
    INNER JOIN customers c
        ON s.customer_id = c.customer_id
    WHERE c.city NOT IN ('Tallinn', 'Tartu', 'Pärnu')
    GROUP BY c.city, c.customer_id
)
SELECT
    'Muud linnad' AS "Linn",
    CASE
        WHEN has_pood = 1 AND has_online = 0 THEN 'Ainult pood'
        WHEN has_pood = 0 AND has_online = 1 THEN 'Ainult online'
        WHEN has_pood = 1 AND has_online = 1 THEN 'Pood + online'
    END AS "Müügikanal",
    COUNT(DISTINCT customer_id) AS "Kliendid",
    ROUND(SUM(total_price), 0) AS "Käive"
FROM customer_channels
GROUP BY has_pood, has_online
ORDER BY "Müügikanal";

SELECT       s.store_location AS kauplus,       s.channel AS müügikanal,       COUNT(s.sale_id) AS oste,       SUM(s.total_price) AS kogumüük,       ROUND(SUM(s.total_price) / COUNT(s.sale_id), 2) AS keskmine_ost   FROM sales s   GROUP BY s.store_location, s.channel   ORDER BY kauplus, kogumüük DESC

SELECT
    ROUND(SUM(s.total_price), 0) AS "Join käive",
    ROUND(SUM(s.total_price) FILTER (
        WHERE c.city IN ('Tallinn', 'Tartu', 'Pärnu')
    ), 0) AS "Kolm põhilinna",
    ROUND(SUM(s.total_price) FILTER (
        WHERE c.city NOT IN ('Tallinn', 'Tartu', 'Pärnu')
    ), 0) AS "Muud linnad"
FROM sales s
INNER JOIN customers c
    ON s.customer_id = c.customer_id;
