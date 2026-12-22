--N05 Grupitöö Roll B
--Kristi Tamm (CEO) kirjutab meeskonna Google Workspace Chat'i ruumi: "Investorid tulevad. Ma tahan ühte lehte, mis ütleb mulle kõik. Aga Anna tahab detaile. Liis tahab teist asja. AIDAKE!"
--Anna Mets (turundusjuht) vastab: "Mina vajan turundusanalüüsi! Kampaaniate ROI, kliendihankimise kulud, kanalite efektiivsus. Kristi, sinu investor-vaade ei näita neid detaile!"
--Liis Koppel (operatsioonide juht) lisab: "Ja mina tahan näha laoseise, tarneaegu ja inventuuri numbreid. Mitte ühtegi müügidiagrammi!"
--Iga meeskonnaliige loob dashboard'i ühele stakeholder'ile. Lõpuks panete kokku tervikliku investorikõlbliku ülevaate, mis rahuldab kõiki kolme vajadust.
--Analüüs müügikanalite lõikes
    select
        channel as "Müügikanal",
        count (distinct customer_id) as "Kliendid",
        count (sale_id) as "Ostud",
        sum (quantity) as "Müüdud ühikud",
        sum (total_price) as "Käive",
        round(avg(total_price),2) as "Keskmine ost",
        round(sum(total_price) filter (where customer_id is not null) /count(distinct customer_id),2) as "Keskmine müük per klient"
        from sales
        group by channel
    ;

--Unikaalne kanal vs mõlemad kanalid
    with
        customer_channels as (
            select
                customer_id,
                max(case when lower(trim(channel)) = 'pood' then 1 else 0 end) as used_shop,
                max(case when lower(trim(channel)) = 'online' then 1 else 0 end) as used_online
                from sales
                where customer_id is not null
                group by customer_id
                ),

        customer_segments AS (
            select
            customer_id,
            case
                when used_shop = 1 and used_online = 1 then 'Mõlemad kanalid'
                when used_shop = 1 then 'Ainult pood'
                when used_online = 1 then 'Ainult e-pood'
                else 'Muu kanal'
            end as segment
            from customer_channels
        )

    select
        c.segment AS "Kliendirühm",
        count(distinct s.customer_id) as "Kliendid",
        count(s.sale_id) as "Ostud",
        sum(s.quantity) as "Müüdud ühikud",
        sum(s.total_price) as "Käive",
        round(avg(s.total_price), 2) as "Keskmine ost",
        round(sum(s.total_price) / nullif(count(distinct s.customer_id), 0),2) as "Keskmine müük per klient"
        from sales s
        join customer_segments c on s.customer_id = c.customer_id
        group by c.segment
        order by
        case c.segment
            when 'Ainult pood' then 1
            when 'Ainult e-pood' then 2
            when 'Mõlemad kanalid' then 3
            else 4
        end
    ;

--Unikaalsed kliendid
    select
        count (distinct customer_id) as "Kliendid"
        from sales
    ;

--Unikaalsed müügikanalid
    select
        distinct channel
        from sales
    ;

--Uute klientide analüüs
    with
        monthly_registrations as (
            select 
            date_trunc ('month', registration_date)::date as month,
            count (customer_id) as new_registrations
            from customers
            group by month
        ),
        customer_first_sales as (
            select 
            customer_id,
            min (sale_date) as first_sale_date
            from sales
            where customer_id is not null
            group by customer_id
        ),
        monthly_first_sales as (
            select 
            date_trunc ('month', first_sale_date)::date as month,
            count (customer_id) as new_paying_customers
            from customer_first_sales
            group by month
        ),
        combined_monthly as (
            select
        coalesce (r.month, s.month) as month,
        coalesce (r.new_registrations, 0) as new_registrations,
        coalesce (s.new_paying_customers, 0) as new_paying_customers
        from monthly_registrations r
        full outer join monthly_first_sales s on r.month = s.month
        )
    select 
        month as "Kuu",
        new_registrations as "Uued kliendid",
        SUM(new_registrations) over (order by month asc) as "Uued kliendid kumulatiivselt",
        new_paying_customers as "Esmaostjad",
        sum (new_paying_customers) over (order by month asc) AS "Esmaostjad kumulatiivselt"
        from combined_monthly
        order by "Kuu"
    ;

