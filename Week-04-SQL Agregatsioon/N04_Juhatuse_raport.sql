--N04 Juhatuse raport

--Päring 1. Viis parimat linna
  with linna_myyk as (
    select
      c.city as linn,
      count(s.sale_id) as oste,
      sum(s.total_price) as kogukaive,
      round(avg(total_price),2) as keskmine_ost
      from customers c left join sales s on c.customer_id = s.customer_id
      where sale_date >= '2024-01-01' and sale_date < '2025-01-01'
      group by c.city
  ),
  linna_jarjestus as (
    select
      linn,
      oste,
      kogukaive,
      keskmine_ost,
      row_number () over (order by kogukaive desc) as koht,
      round (100.0 * kogukaive / (select sum(kogukaive) from linna_myyk), 1) as osakaal
      from linna_myyk
      group by linn, oste, kogukaive, keskmine_ost
  )
  select
    *
    from linna_jarjestus
    order by koht
    limit 5
  ;

--
