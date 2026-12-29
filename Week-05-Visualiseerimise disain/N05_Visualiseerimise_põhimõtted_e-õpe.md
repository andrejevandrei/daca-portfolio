## Tulemused

| Kus | Mida vaatasid | Oodatud (Power BI ja SQL) | Oodatud (Plotly) | Minu tulemus |
|:---:|:---:|:---:|:---:|:---:|
| U0 samm 2 | müüke, käive, poode | 10118, 2909177.98, 3 | sama (SQL) | 10118, 2909177.98, 3 |
| U0 samm 7 | kliente (Proovi ise) | 3150 | 3150 | 3150 |
| U1 samm 1 | Tallinna müüke ja käive | 3801, 1092083.15 | Tallinn 1089374.68 | 3801, 1092083.15 |
| U1 samm 10 | tulpi müügikoha diagrammil, pikim | 4, Tallinn | 4, Tallinn | 4, Tallinn |
| U1 samm 12 | pikim makseviis (Proovi ise) | järelmaks 971983.50 | järelmaks 970448.00 | järelmaks 971983.50 (972.0K) |
| U2 samm 1 | käive 2023, käive 2024, kasv % | 1234759, 1470358, 19.1 | sama (SQL) | 1234759, 1470358, 19.1 |
| U2 samm 3 | KPI kaardil | 2.91M | €2,900,312 | 2.91M |
| U2 samm 13 | keskmise ostu muutus % (Proovi ise) | -0.9 | -0.9 | -0.9 |
| U3 samm 1 | 2025. aasta kehtivaid kuid, vigase kuupäevaga ridu | 2, 32 | sama (SQL) | 2, 32 |
| U3 samm 3 | KPI kaardil, kui periood on 2024 | 1.47M | €1,470,358 | 1.47M |
| U3 samm 5 | punkte joonel 2024, kõrgeim kuu | 12, detsember | 12, detsember | 12, detsember |
| U3 samm 9 | 2023: KPI ja pikim tulp (Proovi ise) | umbes 1.23M, Tallinn | €1,234,759, Tallinn | 1.23M, Tallinn |
| U4 samm 3 | KPI kaardil, kui slicer'is on Tartu | umbes 260K | €260,04 | 260.04K |
| U4 samm 8 | 2024 kaardimaksed (Proovi ise) | umbes 502K | €502,29 | 502.29K |

## Diagrammi valik

| Küsimus | Diagramm | Miks |
|:---:|:---:|:---:|
| Kus me müüme kõige rohkem? | Column | Saame võrrelda absoluutarve ning ka visuaalset vahet |
| Kuidas jagunevad makseviisid? | Pie | Näitame selgelt osakaalu |
| Kas me kasvame? | Line | Näitame muutumist ajas ja trendi, lisaks saab kuvada palju perioode ilma graafikut visuaalselt üle koormamata |
| Kas kasutajad konverteeruvad? | Stacked column | Näitame nii kasutajate koguarvu kui ka jaotust ostudega ja ostudeta klientide vahel |

## Filtrite valik

| Filter | Tüüp | Vaikeväärtus | Miks |
|:---:|:---:|:---:|:---:|
| Periood | Slicer (Aastad) | 2024 | Keskendume viimasele terviklikule aastale |
| Müügikoht | Slicer | Kõik | Võimaldab võrrelda müügikohti ja vaadata kogupilti |
| Makseviis | Slicer | Kõik | Võimaldab analüüsida makseviiside jaotust |
