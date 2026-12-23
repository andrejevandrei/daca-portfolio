# DACA Nädal 4: Müügi Koondandmed ja Trendid (Roll B)

## Eesmärk
Koostada tegevjuht Kristi Tammele põhjalik müügistatistika raport 2024. aasta andmete põhjal, agregeerides müügi- ja tootetabelite (`sales` ja `products`) andmeid kuude ning tootekategooriate lõikes. Analüüsi eesmärk on kaardistada müügimahu ja käibe kuised trendid, tuvastada edukaimad kategooriad ning filtreerida välja madalama sooritusega perioodid ja tooted (`GROUP BY`, `HAVING` ja `CTE` päringute abil).

## Probleemid
- Algsetest tehingukirjetest puudus koondülevaade 2024. aasta müügimahtude ja käibe kuistest muutustest ning tehingute arvu igakuisest dünaamikast.
- Tegevjuhil puudus täpne pilt sellest, kas ja millised tootekategooriad käibelt või müügiarvult domineerivad.
- Ilma CTE-sid ja aknafunktsioone kasutamata oli keeruline mõõta kuiseid kasvuprotsente ja tuvastada suuremaid müügikõikumisi.

## Tulemused
- **Müügitipud ja kasv**: 2024. aasta suurima müügituluga (170 623 €) ja tehingute arvuga (550) kuu oli detsember. Kasv võrreldes novembriga oli vastavalt +54,3% (tulu) ja +40,3% (tehingud).
- **Kategooriate analüüs**: Saab eristada kolm kallimat tootekategooriat suurema käibega, kusjuures meeste riided on kõige populaarsemad. Müükide arvude lõikes on kategooriad tasakaalus – ükski kategooria ei domineeri ega jää märgatavalt maha.
- **Hooajalisus ja kuised muudatused**: 2024. aastal joonistus välja tugev hooajalisus – suvel on müügid kõrgemad, ülejäänud kuude keskmised on võrreldavad. Suuremad muutused (>10%) toimusid aastaaegade alguses ja oktoobris:
  - **Märts**: +21,5%
  - **Juuni**: +23,7%
  - **September**: -24,6%
  - **Oktoober**: +16,8%
  - **November**: -13,4%
  - **Detsember**: +54,3%

## Peamine leid
UrbanStyle'i 2024. aasta müüki iseloomustab selge hooajalisus ja suur sõltuvus aastaaegade vahetumisest ning aastalõpu müügibuumist (detsembri hüpe +54,3%), kusjuures tootekategooriate müügiarvud on stabiilselt tasakaalus.

## Soovitus
- **Aastalõpu ja suveperioodi varude planeerimine**: Tagada piisav laoseis ja teenindusvõimekus juunis ning eriti novembris-detsembris, et maksimeerida tipphooaja käivet.
- **Sügisese languse leevendamine**: Tööta välja erikampaaniad märtsi- ja septembrikuise müügilanguse (-24,6%) tasandamiseks enne oktoobri ja aastalõpu tõusu.
- **Võtmekategooriate ristmüük**: Kasutada populaarseima kategooria (meeste riided) ja kolme kallima kategooria stabiilset nõudlust lisamüügi (*cross-selling*) edendamiseks.

## Struktuur
- `N04_Roll_B_Grupitöö.sql` – SQL-päringud
- `N04_Roll_B_Results.md` – Müügistatistika koondtabel ja peamised leiud tegevjuhile
## AI kasutamise reflektsioon
Kasutasin tehisintellekti (ChatGPT), et ehitada loetavaid CTE-struktuure ning arvutada ja kontrollida kuiste müügikõikumiste protsentuaalseid muutusi (`LAG()` aknafunktsiooniga).
