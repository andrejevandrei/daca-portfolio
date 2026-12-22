# DACA Nädal 4: SQL Agregeerimine ja Äriandmete Koondamine (UrbanStyle.ltd)

## Eesmärk
Teostada müügi- ja kliendiandmete süvitsi agregeerimine (kasutades `GROUP BY`, `HAVING`, `CTE` ja aknafunktsioone / `window functions`), et vastata tegevjuhi Kristi Tamme, turundusjuhi Anna Metsa ja operatsioonijuhi Liis Koppeli võtmeküsimustele ning valmistada ette andmed investorite koosolekuks.

## Probleemid
- Müügi- ja kliendiandmed on tehingupõhisel kujul; puudus koondvaade müügitrendidest, keskmisest ostukorvist (AOV) ja kliendisegmentidest.
- Juhtkond vajab ülevaadet käibe ja müügimahtude muutusest kuude ja kaupluste lõikes, et tuvastada kasvu- ja langusperioode.
- Varude juhtimisel ja laoseisude kontrollimisel ilmnesid lahknevused arvutusliku ja tegeliku laoseisu vahel.

## Tulemused
- **Müügitrendid ja AOV**: Arvutati igakuine kogukäive ning keskmine ostukorvi väärtus (AOV), võrreldes kuupõhist kasvu `LAG()` funktsiooniga.
- **Kliendisegmentatsioon**: Kliendid jaotati tehingute arvu ja käibe alusel segmentidesse (Suurkliendid, Aktiivsed, Tavapärased) ning arvutati iga segmendi osakaal kogukäibest.
- **Asukohtade ja toodete võrdlus**: Tuvastati iga tootekategooria TOP 3 enimmüüdud tooted `ROW_NUMBER() OVER (PARTITION BY ...)` abil ning analüüsiti kaupluste ja e-poe tulemuslikkust.

## Peamine leid
Väike osa kliendibaasist (kõrge väärtusega Suurkliendid) genereerab proportsionaalselt suurima osa kogukäibest ning keskmise ostukorvi väärtuse (AOV) kasvatamine mõjutab kogutulu rohkem kui pelgalt tehingute arvu suurendamine.

## Soovitus
- **Fookus suurklientide hoidmisele**: Arendada välja personaalsed pakkumised ja lojaalsusstiimulid kõrge väärtusega kliendisegmendile.
- **Ostukorvi väärtuse kasvatamine (AOV)**: Suunata turundustegevused lisamüügile (upselling/cross-selling) e-poes ja kauplustes, et hoida keskmise ostukorvi kasvutrendi.
- **Laoseisude valideerimine**: Rakendada `HAVING`-filtriga SQL-päringuid iganädalaseks laovarude ja müügikirjete automaatseks lahknevuskontrolliks.

## Struktuur
- `README.md` – Nädal 4 analüüsi dokumentatsioon, peamised leiud ja soovitused juhtkonnale.
- `N04_Aggregation_Queries.sql` – SQL-päringud (GROUP BY, CTE, window functions) trendide ja segmentide analüüsiks.
- `N04_Results_Summary.md` – Päringute tulemuste ja KPI-de kokkuvõtlik väljavõte.

## AI kasutamise reflektsioon
Kasutasin tehisintellekti (ChatGPT), et ehitada loetavaid CTE-struktuure ning verifitseerida aknafunktsioonide (`LAG`, `ROW_NUMBER`) süntaksit keerulisemate koondpäringute tegemisel.
