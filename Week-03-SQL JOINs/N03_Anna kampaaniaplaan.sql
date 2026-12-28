--N03 Anna kampaaniaplaan

--Päring 1. Parimad kliendid kategooriate lõikes
  select
    c.first_name as nimi,
    c.last_name as perekonnanimi,
    p.category as kategooria,
    count (*) as myyke,
    sum (s.total_price) as kogumyyk
    from customers c inner join sales s on c.customer_id = s.customer_id inner join products p on s.product_id = p.product_id
    group by c.first_name, c.last_name, p.category
    order by kogumyyk desc, kategooria
    limit 20
  ;

--Päring 2. Ostuta kliendid linnade kaupa
  --Ainult kliendid
  select
    c.city as linnad,
    count (distinct c.customer_id) as ostudeta_kliendid
    from customers c left join sales s on c.customer_id = s.customer_id
    where s.sale_id is null
    group by c.city
    order by ostudeta_kliendid desc
  ;

  --Protsentidega
  select
    c.city as linnad,
    count (distinct c.customer_id) as kliendid,
    count (distinct case when s.sale_id is null then c.customer_id end) as ostudeta_kliendid,
    round ((count (distinct case when s.sale_id is null then c.customer_id end)) *100.0 / (count (distinct c.customer_id)) , 2) as protsent
    from customers c left join sales s on c.customer_id = s.customer_id
    group by c.city
    order by protsent desc, ostudeta_kliendid desc
  ;

--Päring 3. Müümata tooted kategooriate kaupa
  --Tooted
  select
    p.product_name as tooted,
    p.category as kategooriad
    from products p left join sales s on p.product_id = s.product_id
    where s.sale_id is null
    order by p.category, p.product_name
  ;

  --Protsentidega
  select
    p.category as kategooriad,
    count (distinct p.product_name) as tooted,
    count (distinct case when s.sale_id is null then p.product_id end) as myymata_tooted,
    round((count (distinct case when s.sale_id is null then p.product_id end)) * 100.0 / (count (distinct p.product_name)), 2) as protsent
    from products p left join sales s on p.product_id = s.product_id
    group by p.category
    order by protsent desc, myymata_tooted desc 
  ;

--
