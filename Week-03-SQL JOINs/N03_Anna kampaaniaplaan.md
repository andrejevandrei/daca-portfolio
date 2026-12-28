# Anna kampaaniaplaan

## Küsimus 1

**Küsimus 1**: Parimad kliendid koos kategooriaga

**Päring**:
  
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
    
**Tulemus (arv või esimene rida)**:

| nimi  | perekonnanimi | kategooria | myyke | kogumyyk |
| :---: | :-----------: | :--------: | :---: | :------: |
| Tiina | Pärn          | jalanõusid | 21    | 10940.40 |

**Mida see Annale ütleb**:
Esiteks on kliente, kes ostavad palju ning kellele võiks suunata erikampaaniaid. Teiseks on üsna tõenäoline, et üks klient ostab tooteid ka teistele pereliikmetele (nt Priit Rand ostab kõige rohkem naiste rõivaid, samas kui Laura Tammik, Riina Lill ja Tiina Pärn ostavad kõige rohkem meeste rõivaid). Seega ei saa reklaami suunamisel lähtuda üksnes kliendi soost.

## Küsimus 2

**Küsimus 2**: Ostuta kliendid linnade kaupa

**Päring**:
  
    select
    c.city as linnad,
    count (distinct c.customer_id) as ostudeta_kliendid
    from customers c left join sales s on c.customer_id = s.customer_id
    where s.sale_id is null
    group by c.city
    order by ostudeta_kliendid desc
  
**Tulemus (arv või esimene rida)**:

| linnad  | ostudeta_kliendid |
| :-----: | :---------------: |
| Tallinn | 231               |

**Päring**:
  
    select
    c.city as linnad,
    count (distinct c.customer_id) as kliendid,
    count (distinct case when s.sale_id is null then c.customer_id end) as ostudeta_kliendid,
    round ((count (distinct case when s.sale_id is null then c.customer_id end)) *100.0 / (count (distinct c.customer_id)) , 2) as protsent
    from customers c left join sales s on c.customer_id = s.customer_id
    group by c.city
    order by protsent desc, ostudeta_kliendid desc
  
**Tulemus (arv või esimene rida)**:

| linnad | kliendid | ostudeta_kliendid | protsent |
| :----: | :------: | :---------------: | :------: |
| Valga  | 94       | 25                | 26.60    |

**Mida see Annale ütleb**:
Kindlasti tuleks keskenduda linnadele, kus on absoluutarvuna kõige rohkem ostuta kliente, kuid oluline on vaadata ka nende osakaalu. Näiteks Tartus ja Pärnus on ostuta kliente arvuliselt vähem kui Tallinnas (vastavalt teine ja kolmas koht), kuid protsentuaalselt on nende osakaal suurem. Osakaalu järgi on Tartu ja Pärnu samuti esikolmikus, kuid vastupidises järjekorras, samas kui Tallinn langeb viiendale kohale. 
