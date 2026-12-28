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

**Päring**: ainult linnad
  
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

**Päring**: koos protsentidega
  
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


## Küsimus 3

**Küsimus 3**: Müümata tooted kategooriate kaupa

**Päring**: ainult tooted
  
    select
    p.product_name as tooted,
    p.category as kategooriad
    from products p left join sales s on p.product_id = s.product_id
    where s.sale_id is null
    order by p.category, p.product_name
  
**Tulemus (arv või esimene rida)**:

12 rida

| tooted                         | kategooriad  |
| :----------------------------: | :----------: |
| Elegantne keraamiline rahakott | aksessuaarid |

**Päring**:
  
    select
    p.category as kategooriad,
    count (distinct p.product_name) as tooted,
    count (distinct case when s.sale_id is null then p.product_id end) as myymata_tooted,
    round((count (distinct case when s.sale_id is null then p.product_id end)) * 100.0 / (count (distinct p.product_name)), 2) as protsent
    from products p left join sales s on p.product_id = s.product_id
    group by p.category
    order by protsent desc, myymata_tooted desc
  
**Tulemus (arv või esimene rida)**: koos protsentidega

| kategooriad   | tooted | myymata_tooted | protsent |
| :-----------: | :----: | :------------: | :------: |
| aksessuaarid  | 62     | 5              | 8.06     |
| laste_riided  | 68     | 2              | 2.94     |
| naiste_riided | 68     | 2              | 2.94     |
| jalanõusid    | 71     | 2              | 2.82     |
| meeste_riided | 81     | 1              | 1.23     |

**Mida see Annale ütleb**:
Kuigi numbrid võivad esmapilgul tunduda väikeseks, ei saa probleemi siiski eirata. Aksessuaaride kategoorias on müümata toodete arv märgatavalt suurem nii absoluut- kui ka suhtarvuna.
