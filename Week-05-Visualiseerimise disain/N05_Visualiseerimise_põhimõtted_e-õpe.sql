--N05 Visualiseerimise põhimõtted e-õpe

--U0  Samm 2 Uued müügid (10018), käive (2.9M) ja poed (3)
  select
    count (*) as muuke,
    sum (total_price) as kaive,
    count (distinct store_location) as poode
    from sales
  ;

--U0  Samm 7 Klientide arv (3150)
  select
    count (*) as kliente
    from customers
  ;

--U1  Samm 1 Müügikoht suurima käibega
  select
    coalesce (store_location, 'Online') as myygikoht,
    count (*) as muuke,
    sum (total_price) as kaive
    from sales
    group by myygikoht
    order by kaive desc
  ;

--U1 Samm 3 Makseviisid (3)
  select
    payment_method as meetod,
    count (*) as myyke,
    sum (total_price) as kaive,
    round (100.0 * count (*) / (select count (*) from sales), 1) as protsent_myykidest,
    round (100.0 * sum (total_price) / (select sum (total_price) from sales), 1) as protsent_kaibest
    from sales
    group by meetod
    order by myyke desc
  ;

--U2 Samm 1 Käibe võrdlus
  with a as (
    select
      sum(total_price) filter (where extract(year from sale_date) = 2023) as k23,
      sum(total_price) filter (where extract(year from sale_date) = 2024) as k24
      from sales
  )
  select round(k23) as kaive_2023,
    round(k24) as kaive_2024,
    round(100 * (k24 - k23) / k23, 1) as kasv_protsent
    from a
  ;

--U2  Samm 13
  with a as (
    select
      avg (total_price) filter (where extract (year from sale_date) = 2023) as k23,
      avg (total_price) filter (where extract (year from sale_date) = 2024) as k24
      from sales
  )
  select
    round (k23, 2) as keskmine_2023,
    round (k24, 2) as keskmine_2024,
    round (100 * (k24 - k23) / k23, 1) as muutus_protsent
    from a
  ;

--U3  Samm 1 Vigased kuupäevad
  select
    count(distinct to_char(sale_date, 'yyyy-mm')) filter (where sale_date >= '2025-01-01' and sale_date <= '2025-02-28') as kuid_2025,
    count(*) filter (where sale_date > '2025-02-28') as vigaseid
    from sales
  ;

-- Lisaküsimus - Kas kasutajad konverteeruvad?
  select
    extract(year from c.registration_date) as registreerimisaasta,
    count(distinct c.customer_id) as registreeritud_kliendid,
    count(distinct case when s.sale_id is not null then c.customer_id end) as kliendid_ostuga,
    count(distinct case when s.sale_id is null then c.customer_id end) as kliendid_ostuta,
    round ((100.0 * count(distinct case when s.sale_id is null then c.customer_id end)) / (count(distinct c.customer_id)), 2) as protsent_ostuta
    from customers c left join sales s on c.customer_id = s.customer_id
    where c.registration_date < '2025-01-01'
    group by extract(year from c.registration_date)
    order by registreerimisaasta
  ;
