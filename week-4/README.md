# Nädal 4: SQL Aggregation 
Grupitöö:




2 . TOP 10 klienti 
| customer_id | klient       | city     | tellimuste_arv | kogukaive |
| ----------- | ------------ | -------- | -------------- | --------- |
| 3618        | Tiina Pärn   | Tartu    | 73             | 27668.02  |
| 3350        | Priit Rand   | Pärnu    | 76             | 26286.10  |
| 2997        | Kevin Org    | Tallinn  | 78             | 23467.13  |
| 2889        | Laura Tammik | Pärnu    | 74             | 23385.82  |
| 3648        | Erkki Ilves  | Tartu    | 72             | 22942.42  |
| 3605        | Anu Kuusik   | Tallinn  | 77             | 21626.10  |
| 4206        | Kersti Lill  | Tallinn  | 71             | 21137.47  |
| 2221        | Riina Lill   | Pärnu    | 67             | 20972.33  |
| 2154        | Annika Saar  | Viljandi | 66             | 20726.79  |
| 3722        | Ago Kull     | Pärnu    | 64             | 20124.61  |

3. Segmentide statistika
Kliente ja keskmine käive segmentide kaupa

| segment | kliente | keskmine_kaive |
| ------- | ------- | -------------- |
| VIP     | 44      | 9916.35        |
| Regular | 856     | 1582.92        |
| Uus     | 1651    | 503.59         |


Linnad, kus on kõige rohkem VIP-kliente

| city       | vip_kliente |
| ---------- | ----------- |
| Tallinn    | 18          |
| Pärnu      | 8           |
| Tartu      | 7           |
| Viljandi   | 3           |
| Jõhvi      | 3           |
| Paide      | 2           |
| Rakvere    | 1           |
| Kuressaare | 1           |
| Haapsalu   | 1           |


### Kokkuvõte Annale: klientide segmentatsioon (VIP > 3000 €, Regular > 1028 €)

**Segmendid**
- **VIP:** 44 klienti, keskmine käive 9 916 €
- **Regular:** 856 klienti, keskmine käive 1 583 €
- **Uus:** 1651 klienti, keskmine käive 504 €

**Asukoht**
- VIP-kliente on kõige rohkem Tallinnas (18), Pärnus (8) ja Tartus (7).
- Järgnevad Viljandi ja Jõhvi (mõlemas 3).

**Mida Kristile raporteerida**
- VIP-segment on kõige väiksem (44 klienti), aga selle keskmine käive on mitmekordne Regular- ja Uue segmendi omast.
- Uus segment on suurim grupp (1651 klienti), kus keskmine käive on madalaim.

**Soovitused**
- Kaasa VIP-d personaalsetesse pakkumistesse ja lojaalsusprogrammi.
- Suuna Uue segmendi klientidele korduvostu kampaaniad.
