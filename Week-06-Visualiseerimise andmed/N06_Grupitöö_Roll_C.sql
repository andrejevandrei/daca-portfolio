--N06 Grupitöö Roll C
--Anna Mets (Marketing Lead): "Iga kaupluse juhataja tahab OMAENDA dashboard'i. Aga juhatusel peab olema koondvaade. Kuidas me seda teeme? Ja see peab LUGU JUTUSTAMA! Mitte ainult numbrid — ma tahan teada, MIS toimub igas kaupluses ja MIKS."
--Iga meeskond viimistleb Nädal 5 dashboard'i investoritele valmis tasemele, jaotades töö geograafiliselt — iga liige jutustab ühe asukoha loo.

-- Ühine kontrollpäring kõigile rollidele A–D
--Tabelite struktuur
  select * from customers limit 1;
  select * from inventory limit 1;
  select * from products limit 1;
  select * from promotions limit 1;
  select * from sales limit 1;
  select * from suppliers limit 1;
  select * from web_logs limit 1;

--Klientide lojaalsustasemete analüüs poodide lõikes
    SELECT
        COALESCE(s.store_location, 'Online') AS asukoht,
        COALESCE(c.loyalty_tier, 'pole') AS lojaalsuse_tase,
        SUM(s.total_price) AS kogukaive
        FROM sales s LEFT JOIN customers c ON s.customer_id = c.customer_id
        GROUP BY
            COALESCE(s.store_location, 'Online'),
            COALESCE(c.loyalty_tier, 'pole')
        ORDER BY
            asukoht,
            CASE COALESCE(c.loyalty_tier, 'pole')
                WHEN 'gold' THEN 1
                WHEN 'silver' THEN 2
                WHEN 'bronze' THEN 3
                WHEN 'pole' THEN 4
                ELSE 5
            END
    ;

-- UrbanStyle | Asukohtade võrdlus, aastakasv ja filtreeritud laoseis
    -- Periood: 01.01.2023–28.02.2025
    -- Aastanõudlus = 26 kuu müük * 12 / 26
    -- Laoseisu filtreerimine:
    -- 1. Negatiivsed kogused on välistatud
    -- 2. Üle 180 päeva vanune laoseis on välistatud
    -- 3. Puuduv laoseis on eristatud tegelikust laopuudujäägist

    WITH reference_date AS (
        SELECT MAX(last_updated)::date AS ref_date
        FROM public.inventory
    ),

    -- Valid inventory records only
    valid_inventory AS (
        SELECT i.*
        FROM public.inventory i
        CROSS JOIN reference_date r WHERE i.quantity_available >= 0
            AND i.last_updated::date >= r.ref_date - 180
        ),

    -- Deduplicate sales transactions
    sales_unique AS (
        SELECT *,
        ROW_NUMBER() OVER (PARTITION BY sale_id ORDER BY id) AS rn
        FROM public.sales
    ),

    muuk AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online' THEN 'Online'
                WHEN LOWER(TRIM(channel)) = 'pood' THEN COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
                ELSE 'Teadmata'
            END AS asukoht,
            sale_date,
            customer_id,
            product_id,
            quantity,
            total_price
            FROM sales_unique
            WHERE rn = 1
                AND sale_date >= '2023-01-01'
                AND sale_date < '2025-03-01'
    ),

    -- Sales aggregated by shop
    koond AS (
        SELECT
            asukoht,
            COUNT(*) AS tehingute_arv,
            COUNT(DISTINCT customer_id) AS klientide_arv,
            SUM(total_price) AS kogukaive,
            AVG(total_price) AS keskmine_ost,
            SUM(total_price) FILTER (WHERE EXTRACT(YEAR FROM sale_date) = 2023) AS kaive_2023,
            SUM(total_price) FILTER (WHERE EXTRACT(YEAR FROM sale_date) = 2024) AS kaive_2024
            FROM muuk
            GROUP BY asukoht
    ),

    -- Total units sold by shop
    units_by_shop AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online' THEN 'Online'
                WHEN LOWER(TRIM(channel)) = 'pood' THEN COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
                ELSE 'Teadmata'
            END AS asukoht,
            SUM(quantity) AS uhikuid_muudud
            FROM public.sales
            WHERE sale_date >= '2023-01-01'
                AND sale_date < '2025-03-01'
                AND product_id IS NOT NULL
            GROUP BY 1
        ),

    -- Current validated shop inventory
    inventory_by_shop AS (
        SELECT
            INITCAP(TRIM(i.location)) AS asukoht,
            SUM(i.quantity_available) AS poe_laokogus,
            SUM(i.quantity_available * p.retail_price) AS poe_laovaartus
            FROM valid_inventory i
            LEFT JOIN public.products p ON i.product_id = p.product_id
            WHERE LOWER(TRIM(i.location)) <> 'ladu'
            GROUP BY INITCAP(TRIM(i.location))
    ),

    -- Historical sales by product and shop
    product_demand AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online' THEN 'Online'
                WHEN LOWER(TRIM(channel)) = 'pood' THEN COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
                ELSE 'Teadmata'
            END AS asukoht,
            product_id,
            SUM(quantity) AS units_sold
            FROM public.sales
            WHERE sale_date >= '2023-01-01'
                AND sale_date < '2025-03-01'
                AND product_id IS NOT NULL
            GROUP BY 1, product_id
    ),

    -- Consolidate valid inventory by product and shop
    inventory_by_product AS (
        SELECT
            product_id,
            LOWER(TRIM(location)) AS location,
            SUM(quantity_available) AS quantity_available
            FROM valid_inventory
            WHERE LOWER(TRIM(location)) <> 'ladu'
            GROUP BY product_id, LOWER(TRIM(location))
    ),
    -- Compare stock against annualized demand
    stock_demand AS (
        SELECT
            pd.asukoht,
            -- Products with valid stock below annual demand
            COUNT(*) FILTER (WHERE COALESCE(i.quantity_available, 0)< pd.units_sold * 12.0 / 26 AND i.product_id IS NOT NULL) AS tooteid_alla_aastanoudluse,
            -- Units sold for products below annual demand
            SUM(pd.units_sold) FILTER (WHERE COALESCE(i.quantity_available, 0)< pd.units_sold * 12.0 / 26 AND i.product_id IS NOT NULL) AS uhikuid_alla_aastanoudlusega,
            -- Products without valid inventory
            COUNT(*) FILTER (WHERE i.product_id IS NULL) AS tooteid_ilma_kehtiva_laota
            FROM product_demand pd
            LEFT JOIN inventory_by_product i ON pd.product_id = i.product_id AND LOWER(TRIM(pd.asukoht)) = i.location
            WHERE pd.asukoht <> 'Online'
            GROUP BY pd.asukoht
    )

    -- Final result
    SELECT
        k.asukoht,
        -- Sales performance
        k.tehingute_arv,
        k.klientide_arv,
        COALESCE(u.uhikuid_muudud, 0) AS uhikuid_muudud,
        ROUND(k.kogukaive::numeric, 2) AS kogukaive,
        ROUND(k.keskmine_ost::numeric, 2) AS keskmine_ost,
        ROUND(100.0 * k.kogukaive / NULLIF(SUM(k.kogukaive) OVER (), 0), 2) AS kaibe_osakaal_pct,
        ROUND(k.kaive_2023::numeric, 2) AS kaive_2023,
        ROUND(k.kaive_2024::numeric, 2) AS kaive_2024,
        ROUND(100.0 * (k.kaive_2024 - k.kaive_2023) / NULLIF(k.kaive_2023, 0), 2) AS aastakasv_pct,
        -- Validated current shop inventory
        COALESCE(i.poe_laokogus, 0) AS poe_laokogus,
        ROUND(COALESCE(i.poe_laovaartus, 0)::numeric, 2) AS poe_laovaartus,
        -- Stock compared with annualized demand
        COALESCE(s.tooteid_alla_aastanoudluse, 0) AS tooteid_alla_aastanoudluse,
        COALESCE(s.uhikuid_alla_aastanoudlusega, 0) AS uhikuid_alla_aastanoudlusega,
        -- Inventory data quality
        COALESCE(s.tooteid_ilma_kehtiva_laota, 0) AS tooteid_ilma_kehtiva_laota
        FROM koond k
        LEFT JOIN units_by_shop u ON k.asukoht = u.asukoht
        LEFT JOIN inventory_by_shop i ON k.asukoht = i.asukoht
        LEFT JOIN stock_demand s ON k.asukoht = s.asukoht
        ORDER BY k.kogukaive DESC
    ;

-- Müügitrend kuude ja asukohtade lõikes
    WITH sales_unique AS (
        SELECT *,
            ROW_NUMBER() OVER (PARTITION BY sale_id ORDER BY id) AS rn
        FROM public.sales
        WHERE sale_id IS NOT NULL
    ),
    muuk AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online' THEN 'Online'
            ELSE COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
            END AS asukoht,
            DATE_TRUNC('month', sale_date)::date AS kuupaev,
            customer_id,
            total_price
        FROM sales_unique
        WHERE rn = 1
            AND sale_date >= '2023-01-01'
            AND sale_date < '2025-03-01'
    ),

    kuukoond AS (
        SELECT
            asukoht,
            kuupaev,
            COUNT(*) AS tehingute_arv,
            COUNT(DISTINCT customer_id) AS klientide_arv,
            SUM(total_price) AS muugitulu,
            AVG(total_price) AS keskmine_ost
        FROM muuk
        GROUP BY asukoht, kuupaev
    ),

    -- Units sold per shop and month (all sales lines, not deduplicated)
    units_by_shop_month AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online' THEN 'Online'
            ELSE COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
            END AS asukoht,
            DATE_TRUNC('month', sale_date)::date AS kuupaev,
            SUM(quantity) AS uhikuid_muudud
        FROM public.sales
        WHERE sale_date >= '2023-01-01'
            AND sale_date < '2025-03-01'
            AND product_id IS NOT NULL
        GROUP BY 1, 2
    )

    SELECT
        k.asukoht,
        k.kuupaev,
        EXTRACT(YEAR FROM k.kuupaev)::int AS aasta,
        EXTRACT(MONTH FROM k.kuupaev)::int AS kuu_nr,
        k.tehingute_arv,
        k.klientide_arv,
        COALESCE(u.uhikuid_muudud, 0) AS uhikuid_muudud,
        ROUND(k.muugitulu::numeric, 2) AS muugitulu,
        ROUND(k.keskmine_ost::numeric, 2) AS keskmine_ost,
        ROUND(AVG(k.muugitulu) OVER (PARTITION BY k.asukoht)::numeric, 2) AS keskmine_kuukaive,
        ROUND(100.0 * k.muugitulu / NULLIF(SUM(k.muugitulu) OVER (PARTITION BY k.kuupaev), 0), 2) AS kuu_kaibe_osakaal_pct
        FROM kuukoond k
        LEFT JOIN units_by_shop_month u ON k.asukoht = u.asukoht AND k.kuupaev = u.kuupaev
        ORDER BY k.asukoht, k.kuupaev
        LIMIT 1000
    ;


-- TOP 5 toodet tulu järgi kaupluste lõikes koos nimetuste ja kategooriatega Periood: 01.01.2023–28.02.2025 
  WITH sales_unique AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY sale_id ORDER BY id) AS rn
    FROM public.sales
    WHERE sale_id IS NOT NULL
  ),

  muuk AS (
    SELECT
        CASE
            WHEN LOWER(TRIM(channel)) = 'online'
                THEN 'Online'
            ELSE COALESCE(
                NULLIF(INITCAP(TRIM(store_location)), ''),
                'Teadmata'
            )
        END AS asukoht,
        product_id,
        quantity,
        total_price
    FROM sales_unique
    WHERE rn = 1
      AND sale_date >= '2023-01-01'
      AND sale_date < '2025-03-01'
  ),

  tootekoond AS (
    SELECT
        asukoht,
        product_id,
        COUNT(*) AS tehingute_arv,
        SUM(quantity) AS netokogus,
        SUM(total_price) AS muugitulu,
        AVG(total_price) AS keskmine_ost
    FROM muuk
    WHERE product_id IS NOT NULL
    GROUP BY asukoht, product_id
  ),

  jarjestatud AS (
    SELECT *,
        ROW_NUMBER() OVER (PARTITION BY asukoht ORDER BY muugitulu DESC, product_id) AS koht
    FROM tootekoond
  ),

  tooted AS (
    SELECT
        product_id,
        MAX(product_name) AS product_name,
        MAX(category) AS category,
        MAX(subcategory) AS subcategory,
        COUNT(DISTINCT (product_name, category, subcategory)) AS info_variandid
    FROM public.products
    GROUP BY product_id
  )

  SELECT
    j.asukoht,
    j.koht,
    j.product_id,
    COALESCE(pood.quantity_available, 0) AS poe_laoseis,
    COALESCE(ladu.quantity_available, 0) AS pealao_laoseis,

    CASE
        WHEN t.product_id IS NULL
            THEN 'Nimetus puudub'
        WHEN t.info_variandid > 1
            THEN 'Vastuoluline tooteinfo'
        ELSE t.product_name
    END AS tootenimi,

    CASE WHEN t.info_variandid = 1
        THEN t.category
    END AS kategooria,

    CASE WHEN t.info_variandid = 1
        THEN t.subcategory
    END AS alamkategooria,

    j.tehingute_arv,
    j.netokogus,

    ROUND(j.muugitulu::numeric, 2)
        AS muugitulu,

    ROUND(j.keskmine_ost::numeric, 2)
        AS keskmine_ost

        FROM jarjestatud j

    LEFT JOIN tooted t
        ON j.product_id = t.product_id

    LEFT JOIN public.inventory pood
        ON j.product_id = pood.product_id
       AND LOWER(TRIM(j.asukoht)) = LOWER(TRIM(pood.location))
       AND LOWER(TRIM(pood.location)) <> 'ladu'

    LEFT JOIN public.inventory ladu
        ON j.product_id = ladu.product_id
       AND LOWER(TRIM(ladu.location)) = 'ladu'

    WHERE j.koht <= 5
    ORDER BY j.asukoht, j.koht
  ;

-- TOP 5 toodet müüdud ühikute järgi järgi kaupluste lõikes koos nimetuste ja kategooriatega Periood: 01.01.2023–28.02.2025
    WITH sales_unique AS (
        SELECT *,
            ROW_NUMBER() OVER (
            PARTITION BY sale_id
            ORDER BY id
        ) AS rn
        FROM public.sales
        WHERE sale_id IS NOT NULL
    ),

    muuk AS (
        SELECT
            CASE
                WHEN LOWER(TRIM(channel)) = 'online'
                THEN 'Online'
                ELSE COALESCE(NULLIF(INITCAP(TRIM(store_location)), ''), 'Teadmata')
            END AS asukoht,
            product_id,
            quantity,
            total_price
        FROM sales_unique
        WHERE rn = 1
        AND sale_date >= '2023-01-01'
        AND sale_date < '2025-03-01'
    ),

    tootekoond AS (
        SELECT
            asukoht,
            product_id,
            COUNT(*) AS tehingute_arv,
            SUM(quantity) AS netokogus,
            SUM(total_price) AS muugitulu,
            AVG(total_price) AS keskmine_ost
        FROM muuk
        WHERE product_id IS NOT NULL
        GROUP BY asukoht, product_id
    ),

    jarjestatud AS (
        SELECT *,
            ROW_NUMBER() OVER (PARTITION BY asukoht
            ORDER BY netokogus DESC, product_id
        ) AS koht
        FROM tootekoond
    ),

    tooted AS (
        SELECT
            product_id,
            MAX(product_name) AS product_name,
            MAX(category) AS category,
            MAX(subcategory) AS subcategory,
            COUNT(DISTINCT (product_name, category, subcategory)
            ) AS info_variandid
        FROM public.products
        GROUP BY product_id
    )

    SELECT
        j.asukoht,
        j.koht,
        j.product_id,
        COALESCE(pood.quantity_available, 0) AS poe_laoseis,
        COALESCE(ladu.quantity_available, 0) AS pealao_laoseis,
        CASE
            WHEN t.product_id IS NULL
            THEN 'Nimetus puudub'
            WHEN t.info_variandid > 1
            THEN 'Vastuoluline tooteinfo'
            ELSE t.product_name
            END AS tootenimi,
        CASE
            WHEN t.info_variandid = 1
            THEN t.category
            END AS kategooria,
        CASE
            WHEN t.info_variandid = 1
            THEN t.subcategory
            END AS alamkategooria,
        j.tehingute_arv,
        j.netokogus,
        ROUND(j.muugitulu::numeric, 2) AS muugitulu,
        ROUND(j.keskmine_ost::numeric, 2) AS keskmine_ost
        FROM jarjestatud j
        LEFT JOIN tooted t ON j.product_id = t.product_id
        LEFT JOIN public.inventory pood ON j.product_id = pood.product_id AND LOWER(TRIM(j.asukoht)) = LOWER(TRIM(pood.location)) AND LOWER(TRIM(pood.location)) <> 'ladu'
        LEFT JOIN public.inventory ladu ON j.product_id = ladu.product_id AND LOWER(TRIM(ladu.location)) = 'ladu'
        WHERE j.koht <= 5
        ORDER BY
            j.asukoht,
            j.koht
    ;
--
