--N04 SQL koondamine ja ärinäitajad e-õpe

--U0  Samm 2 Uued müügid (10018), külalisostud (988) ja linnad (12)
  select 
    (select count (*) from sales as muuke),
    (select count (*) from sales where customer_id is null) as kulalisoste,
    (select count (distinct city) from customers) as linnu
  ;

--U1  Samm 1 Uued müügid (10018), kliendi ostud (9130) ja kliendid ostuga (2551)
  select
    count (*) as muuke,
    count (customer_id) as kliendi_ostud,
    count (distinct customer_id) as kliendid_ostuga
    from sales
  ;

--U1  Samm 4 2024.a. müügid kuude kaupa (max - detsember 170,6K)
  select
    to_char (sale_date, 'YYYY-MM') as kuu,
    count (*) muuke,
    sum (total_price) as kaive,
    round (avg(total_price), 2) as keskmine
    from sales
    where sale_date >= '2024-01-01' and sale_date < '2025-01-01'
    group by kuu
    order by kuu
  ;

  --Read (12)
  select
    count (*) as read
    from (
      select
        to_char (sale_date, 'YYYY-MM') as kuu,
        count (*) muuke,
        sum (total_price) as kaive,
        round (avg(total_price), 2) as keskmine
        from sales
        where sale_date >= '2024-01-01' and sale_date < '2025-01-01'
        group by kuu
    )
  ;

--U1  Samm 7 Kõige levinum makseviis (sularaha 3401)
  select
    payment_method as makseviis,
    count (*) as muuke
    from sales
    group by makseviis
    order by muuke desc
  ;

--U1  Samm 8 Unikaalsed kliendid kanalite lõikes (pood - 2278, online - 1706)
  select
    channel as kanal,
    count (distinct customer_id) as kliente
    from sales
    group by channel
    order by kliente desc
  ;

--U2  Samm 4 Kliendid üle 70 ostuga (8)
  select
    c.customer_id,
    c.first_name || ' ' || c.last_name as nimi,
    count (s.sale_id) as oste,
    sum (s.total_price) as kogukaive
    from customers c inner join sales s on c.customer_id = s.customer_id
    group by c.customer_id, c.first_name, c.last_name
    having count (s.sale_id) >= 70
    order by oste desc, c.customer_id
  ;

  --Read (8)
  select
    count (*) as read
    from (
      select
        c.customer_id,
        c.first_name || ' ' || c.last_name as nimi,
        count (s.sale_id) as oste,
        sum (s.total_price) as kogukaive
        from customers c inner join sales s on c.customer_id = s.customer_id
        group by c.customer_id, c.first_name, c.last_name
        having count (s.sale_id) >= 70
    )
  ;

--U2  Samm 5 Linnu üle 300 ostuga 2024. aastal (3)
  select
    c.city as linn,
    count (s.sale_id) as oste,
    sum (s.total_price) as kogukaive
    from customers c inner join sales s on c.customer_id = s.customer_id
    where s.sale_date >= '2024-01-01' and s.sale_date < '2025-01-01'
    group by c.city
    having count (s.sale_id) >= 300
    order by oste desc
  ;

  --Read (3)
  select
    count (*) as read
    from (
      select
        c.city as linn,
        count (s.sale_id) as oste,
        sum (s.total_price) as kogukaive
        from customers c inner join sales s on c.customer_id = s.customer_id
        where s.sale_date >= '2024-01-01' and s.sale_date < '2025-01-01'
        group by c.city
        having count (s.sale_id) >= 300
    )
  ;

--U2  Samm 7 Linnad keskmise ostuga üle 300 - Paide ja Pärnu
  select
    c.city as linn,
    round (avg(s.total_price), 2) as keskmine
    from customers c inner join sales s on c.customer_id = s.customer_id
    group by c.city
    having round (avg(s.total_price), 2) >= 300
    order by keskmine desc
  ;

  --Read (2)
  select
    count (*) as read
    from (
      select
        c.city as linn,
        round (avg(s.total_price), 2) as keskmine
        from customers c inner join sales s on c.customer_id = s.customer_id
        group by c.city
        having round (avg(s.total_price), 2) >= 300
    )
  ;

--U2  Samm 8 Ostjad vähemalt 40 ostuga 2024. aastal (7)
  select
    c.customer_id,
    c.first_name || ' ' || c.last_name as nimi,
    count (s.sale_id) as oste,
    sum (s.total_price) as kogukaive
    from customers c inner join sales s on c.customer_id = s.customer_id
    where s.sale_date >= '2024-01-01' and s.sale_date < '2025-01-01'
    group by c.customer_id, c.first_name, c.last_name
    having count (s.sale_id) >= 40
    order by count (s.sale_id) desc
  ;

  --Read (7)
  select
    count (*) as read
    from (
      select
        c.customer_id,
        c.first_name || ' ' || c.last_name as nimi,
        count (s.sale_id) as oste,
        sum (s.total_price) as kogukaive
        from customers c inner join sales s on c.customer_id = s.customer_id
        where s.sale_date >= '2024-01-01' and s.sale_date < '2025-01-01'
        group by c.customer_id, c.first_name, c.last_name
        having count (s.sale_id) >= 40
    )
  ;

--U3  Samm 3 Klientide jagamine segmentidesse

  with kliendi_kokkuvote as (
    select
      c.customer_id,
      sum (s.total_price) as kogukaive
      from customers c inner join sales s on c.customer_id = s.customer_id
      group by c.customer_id
  ),
  segmendid as (
    select
      customer_id,
      kogukaive,
      case
        when kogukaive > 1000 then 'Suurklient'
        when kogukaive > 500 then 'Aktiivne'
        else 'Tavaline'
        end as segment
      from kliendi_kokkuvote
  )
  select
    segment as kliendi_tyyp,
    count (*) as kliente,
    round (avg (kogukaive), 2) as keskmine_kaive
    from segmendid
    group by segment
    order by keskmine_kaive desc
  ;

--U3  Samm 5 2024.a. käive üle keskmise kuude lõikes (5)

  with kuu_myyk as (
    select
      to_char (sale_date, 'YYYY-MM') as kuu,
      sum(total_price) as kaive
      from sales
      where sale_date >= '2024-01-01' and sale_date < '2025-01-01'
      group by kuu
  )
  select
    count (*) as kuid_ule_keskmise
    from kuu_myyk
    where kaive > (select avg (kaive) from kuu_myyk)
  ;

--U3  Samm 6 Ostude jagamine segmentidesse

  with ostude_kokkuvote as (
    select
      sale_id,
      sum (total_price) as kogukaive
      from sales
      group by sale_id
  ),
  segmendid as (
    select
      sale_id,
      kogukaive,
      case
        when kogukaive > 500 then 'suur'
        when kogukaive > 100 then 'keskmine'
        else 'väike'
        end as segment
      from ostude_kokkuvote
  )
  select
    segment as suurus,
    count (*) as ridu,
    round (avg (kogukaive), 2) as keskmine_ost
    from segmendid
    group by segment
    order by ridu desc
  ;

--U4  Samm 4 Iga kategooria top 3 toodet
  with toote_myyk as (
    select
      p.product_name as toode,
      p.category as kategooria,
      sum(s.quantity) as myygid,
      row_number () over (partition by p.category order by sum(s.quantity) desc, p.product_id) as koht
  from products p inner join sales s on p.product_id = s.product_id
  group by p.product_name, p.category, p.product_id
  )
  select
    toode,
    kategooria,
    myygid,
    koht
    from toote_myyk
    where koht < 4
    order by max (case when koht = 1 then myygid end) over (partition by kategooria) desc, koht
  ;
  
--U4  Samm 5 Iga linna top klient
  with kliendi_myyk as (
    select
      c.city as linn,
      c.first_name || ' ' || c.last_name as nimi,
      sum(s.total_price) as ostud,
      row_number () over (partition by c.city order by sum(s.total_price) desc, c.customer_id) as koht
  from customers c inner join sales s on c.customer_id = s.customer_id
  group by c.city, c.first_name, c.last_name, c.customer_id
  )
  select
    linn,
    nimi,
    ostud,
    koht
    from kliendi_myyk
    where koht = 1
    order by max (case when koht = 1 then ostud end) over (partition by linn) desc, koht
  ;

--U4  Samm 6 2024.a. suurim kasv kvartalis (Q2)
  with kvartali_myyk as (
    select
      to_char (sale_date, 'YYYY-"Q"Q') as kvartal,
      sum(total_price) as kaive
      from sales
      where sale_date >= '2023-10-01' and sale_date < '2025-01-01'
      group by kvartal
  )
  select
    kvartal,
    kaive,
    kaive - lag(kaive) over (order by kvartal) as kasv
    from kvartali_myyk
    order by kasv desc nulls last
  ;

--
