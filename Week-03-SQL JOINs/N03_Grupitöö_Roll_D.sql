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
    order by c.city asc, sum(s.total_price) desc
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
    p.category as "Tootekategooria",
    s.channel as "Müügikanal",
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
      when store_location = 'Tallinn' then 'Tallinna pood'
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
  --Ilma e-poeta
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
    group by customer_id
    )
    select
    shop_count as "Füüsiliste kaupluste külastus",
    count (*) as "Klientide arv",
    round (sum (total_spending), 0) as "Müügitulu",
    sum (purchases) as "Ostud",
    round(sum(total_spending)/sum (purchases), 2) as "Keskmine ost",
    round(sum(total_spending)/count(*),2) as "Keskmine müük per klient"
    from customer_shops
    group by shop_count
    order by shop_count
  ;

  --E-poega
  with customer_shops as (
    select
        customer_id,
        count(distinct coalesce(store_location, 'E-pood')) as shop_count,
        sum(total_price) as total_spending,
        count(sale_id) as purchases
    from sales
    group by customer_id
    )

    select
      shop_count as "Kanalite külastus",
      count(*) as "Klientide arv",
      round(sum(total_spending), 0) as "Müügitulu",
      sum(purchases) as "Ostud",
      round(sum(total_spending) / nullif(sum(purchases), 0), 2) as "Keskmine ost",
      round(sum(total_spending) / count(*), 2) as "Keskmine müük per klient"
      from customer_shops
      group by shop_count
      order by shop_count
  ;

--
