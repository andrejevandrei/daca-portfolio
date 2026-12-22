# DACA Nädal 5: Marketing Dashboard ja Müügikanalite Analüüs (Roll B)

## Eesmärk
Ehitada turundusjuht Anna Metsale suunatud *Marketing Dashboard*, et hinnata müügikanalite (e-pood vs. füüsilised kauplused) efektiivsust, jälgida kliendihankimise mustreid ajas ning anda selge vastus küsimusele: *"Kas turundus töötab?"* [1, 2]

## Probleemid
- Müügiseadete tabelis (`sales.channel`) esineb tähemärkide ja registrite erinevusi (nt `online`, `Online`, `ONLINE`), mis vajavad enne visualiseerimist SQL-is standardiseerimist.
- Turundusjuht vajab kohest visuaalset ülevaadet sellest, milline müügikanal genereerib suurima käibe ja toob kõige rohkem unikaalseid kliente.
- Kliendihankimise igakuine dünaamika oli analüüsimata, muutes kampaaniate ajalise mõju hindamise keeruliseks.

## Tulemused
- **Müügikanalite efektiivsus (Tulpdiagramm)**: Kanalid sorteeriti tulu alusel kahanevalt. Veebikanal (*Online*) domineerib nii käibe kui ka unikaalsete klientide arvu poolest, sellele järgnevad esinduskauplused.
- **Kliendihankimine ajas (Joondiagramm)**: Igakuine uute klientide lisandumine näitab selget kasvu suveperioodil ja aasta lõpus, kinnitades hooajaliste kampaaniate tulemuslikkust.
- **Andmete hygiene**: Standardiseeriti `sales.channel` veeru väärtused, tagades unikaalsete kanalite korrektse grupeerimise.

## Peamine leid
Veebikanal (*Online*) on UrbanStyle'i peamine kliendihankimise ja käibe mootor, pakkudes kõrgeimat turunduse ROI-d, samal ajal kui füüsilised kauplused tagavad stabiilse ostukorviga kliendibaasi.

## Soovitus
- **Online-kampaaniate skalveerimine**: Suurendada veebireklaami eelarvet ja suunata fookus digitaalsele kliendihankimisele, kuna see toob suurima mahtude kasvu.
- **Omnikanaliline taasturundus**: Kasutada e-poe edukat turundusmudelit füüsiliste kaupluste külastajate meelitamiseks ja korduvostude stimuleerimiseks.

## Struktuur
- `README.md` – Roll B Marketing Dashboardi dokumentatsioon ja äritõlgendus.
- `N05_Roll_B_Marketing_Queries.sql` – SQL-päringud andmete standardiseerimiseks ja kanalipõhiseks agregeerimiseks.
- `N05_Roll_B_Dashboard_Specs.md` – Visualiseeringute spetsifikatsioon ja Anna ärikokkuvõte.

## AI kasutamise reflektsioon
Kasutasin tehisintellekti (ChatGPT), et ehitada tekstiväljade standardiseerimise päringuid (`INITCAP(TRIM(channel))`), kontrollida `COUNT(DISTINCT customer_id)` loogikat ning sõnastada turundusjuhile arusaadav tegutsemiskõlbulik äritõlgendus.
