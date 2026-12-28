--N03 Joinid e-õpe

--Tabelite struktuur
  select * from sales limit 1;
  select * from customers limit 1;
  select * from products limit 1;


--U0  Samm 6 Uued müügid (10018), külalisostud (988) ja linnad (12)
  select 
    (select count (*) from sales as muuke),
    (select count (*) from sales where customer_id is null) as kulalisoste,
    (select count (distinct city) from customers) as linnu
  ;

--U1  Samm 3 sales ja customers tabelite INNER JOIN ridade arv (9130)
  select
    count (*)
    from sales s inner join customers c on s.customer_id = c.customer_id
  ;

--U2  Samm 1 customers ja sales tabelite LEFT JOIN ridade arv (9729)
  select
    count (*) as ridu
    from customers c left join sales s on c.customer_id = s.customer_id
  ;

--U2  Samm 2 kliendid ostudeta (599)
  --JOIN'ita
  select
    ((select count (distinct customer_id) from customers) - (select count (distinct customer_id) from sales)) as kliendid_ostudeta
  ;

  --JOIN'iga
  select
    count (*) as kliendid_ostudeta
    from customers c left join sales s on c.customer_id = s.customer_id
    where s.sale_id is null
  ;

--U2  Samm 6 tooteid müügita (12)
  --JOIN'ita
  select
    ((select count (distinct product_id) from products) - (select count (distinct product_id) from sales)) as tooteid_muugita
  ;

  --JOIN'iga
  select
    count (*) as tooteid_muugita
    from products p left join sales s on p.product_id = s.product_id
    where s.sale_id is null
  ;

  --Mis tooted
  select
    p.product_id as tooteid_muugita,
    p.product_name as toote,
    p.category as kategooria
    from products p left join sales s on p.product_id = s.product_id
    where s.sale_id is null
    order by p.category, p.product_id
  ;

--U3  Samm 4 Müügid linna ja kategooria kaupa (60 rida)
  --Tulemus
  select
    c.city as linn,
    p.category as kategooria,
    count (*) as myyke,
    sum (s.total_price) as kogumyyk
    from sales s inner join customers c on s.customer_id = c.customer_id inner join products p on s.product_id = p.product_id
    group by c.city, p.category
    order by linn, kogumyyk desc, kategooria
  ;

  --Read
  select
    count (*) as ridu
    from (
      select
        c.city as linn,
        p.category as kategooria,
        count (*) as myyke,
        sum (s.total_price) as kogumyyk
        from sales s inner join customers c on s.customer_id = c.customer_id inner join products p on s.product_id = p.product_id
        group by c.city, p.category
      )
  ;
  
--U1  Samm 7 Müük Tartu klientidele (1764)
  select
    count (*) as tartu_myyke
    from sales s inner join customers c on s.customer_id = c.customer_id
    where c.city = 'Tartu'
  ;

--U2  Samm 7 Ostuta klinedid e-postiga (520)
  select
    count (*) as kliendid
    from customers c left join sales s on c.customer_id = s.customer_id
    where s.sale_id is null and email is not null
  ;

--U3  Samm 7 Pärnu klintidele jalanõude müük (243)
  select
    count (*) as myyk
    from sales s inner join customers c on s.customer_id = c.customer_id inner join products p on s.product_id = p.product_id
    where c.city = 'Pärnu' and p.category = 'jalanõusid'
  ;

--
