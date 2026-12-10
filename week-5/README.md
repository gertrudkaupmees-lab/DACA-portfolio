# Nädal 5-6: Visualiseerimine

GT osa C 

+------------------------------------------------------------------+
|  ALAÜLESANDE KAART  |  Nädal: 5  |  Meeskond: [nimi]  |  Roll: C |
|------------------------------------------------------------------|
|  ROLL: Operations Dashboard (Liis — inventuur, tarneaeg)         |
|                                                                   |
|  ÜLESANNE: Liis tahab näha laoseise ja operatsioonide            |
|  näitajaid. Loo operations dashboard inventuuri olukorra         |
|  ja müügi jaotusega kaupluste lõikes.                            |
|                                                                   |
|  SISEND: inventory, products, sales (Supabase või CSV)           |
|  VÄLJUND: 2 diagrammi + äritõlgendus (1-2 lauset per diagramm)  |
|------------------------------------------------------------------|
|  SAMM-SAMMULT JUHEND:                                            |
|  1. Vali kaks diagrammi Liis'i jaoks:                            |
|     - Müük kaupluste lõikes (soovitus: sektordiagramm            |
|       või tulpdiagramm — Tallinn, Tartu, Pärnu, Online)         |
|     - Laoseisude jaotus kategooria järgi (tulpdiagramm)          |
|  2. Hangi andmed (SQL päring või API):                           |
|     SELECT store_location, SUM(total_price) AS tulu,             |
|       COUNT(*) AS tehinguid                                      |
|     FROM sales GROUP BY store_location ORDER BY tulu DESC;       |
|     ---                                                          |
|     SELECT p.category, SUM(i.quantity_available) AS kogus        |
|     FROM inventory i                                             |
|     JOIN products p ON i.product_id = p.product_id               |
|     GROUP BY p.category ORDER BY kogus DESC;                     |
|  3. Loo tööriistas (Power BI või Plotly):                        |
|     - Sektor või tulp: linnad, nende osakaalud                  |
|     - Tulpdiagramm: kategooriad ja laokogused                   |
|  4. Rakenda disainipõhimõtteid:                                  |
|     - Selge pealkiri ("Müük kaupluste lõikes")                   |
|     - Sektordiagrammil max 5 osa (sobib ideaalselt)             |
|     - Laoseisude diagrammil sorteeritud suurimast väikseimani    |
|  5. Kirjuta äritõlgendus: "Liis, Tallinn moodustab [X]%         |
|     müügist. Laoseisud näitavad, et [olukord]."                  |
|------------------------------------------------------------------|
|  KVALITEEDIKONTROLL:                                             |
|  [ ] Diagrammid vastavad Liis'i operatsioonivajadusele          |
|  [ ] Kauplused ja kategooriad on selgelt eristatavad             |
|  [ ] Liis saab aru, kus on "punased lipud" (nt madal laoseis)   |
|                                                                   |
|  AJALIMIIT: 40 minutit                                           |
|  VIHJE: Inventuuriandmetes võib olla aegunud kirjeid ja          |
|  negatiivseid koguseid. Filtreeri need välja enne diagrammi.     |
|  AI VIHJE: "Küsi AI-lt: 'Kuidas visualiseerida laoseise nii,    |
|  et kriitilised puudujäägid on kohe nähtavad?'"                  |
+------------------------------------------------------------------+
