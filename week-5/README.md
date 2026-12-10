# Nädal 5-6: Visualiseerimine

GT osa C 

# Nädal 5: Operations Dashboard

| Väli | Väärtus |
|------|---------|
| **Nädal** | 5 |
| **Meeskond** | [nimi] |
| **Roll** | C |
| **Sihtkasutaja** | Liis (inventuur, tarneaeg) |
| **Ajalimiit** | 40 minutit |

## Ülesanne

Liis tahab näha laoseise ja operatsioonide näitajaid. Loo operations dashboard, mis näitab inventuuri olukorda ja müügi jaotust kaupluste lõikes.

## Sisend ja väljund

- **Sisend:** `inventory`, `products`, `sales` (Supabase või CSV)
- **Väljund:** 2 diagrammi + äritõlgendus (1-2 lauset per diagramm)

## Diagrammid

1. **Müük kaupluste lõikes** (sektordiagramm või tulpdiagramm): Tallinn, Tartu, Pärnu, Online
2. **Laoseisude jaotus kategooria järgi** (tulpdiagramm)

## SQL päringud

### 1. Müük kaupluste lõikes

```sql
SELECT store_location,
       SUM(total_price) AS tulu,
       COUNT(*) AS tehinguid
FROM sales
GROUP BY store_location
ORDER BY tulu DESC;
```

### 2. Laoseis kategooria järgi

```sql
SELECT p.category,
       SUM(i.quantity_available) AS kogus
FROM inventory i
JOIN products p ON i.product_id = p.product_id
GROUP BY p.category
ORDER BY kogus DESC;
```

> **Vihje:** Inventuuriandmetes võib olla aegunud kirjeid ja negatiivseid koguseid. Filtreeri need välja enne diagrammi (nt `WHERE i.quantity_available >= 0`).

## Sammud

1. Vali kaks diagrammi Liis'i jaoks (vt ülal).
2. Hangi andmed SQL päringutega.
3. Loo diagrammid tööriistas (Power BI või Plotly):
   - sektor- või tulpdiagramm: linnad ja nende osakaalud
   - tulpdiagramm: kategooriad ja laokogused
4. Rakenda disainipõhimõtteid:
   - selge pealkiri (nt "Müük kaupluste lõikes")
   - sektordiagrammil max 5 osa
   - laoseisude diagramm sorteeritud suurimast väikseimani
5. Kirjuta äritõlgendus.

## Äritõlgenduse mall

> Liis, Tallinn moodustab **[X]%** müügist. Laoseisud näitavad, et **[olukord]**.

## Kvaliteedikontroll

- [ ] Diagrammid vastavad Liis'i operatsioonivajadusele
- [ ] Kauplused ja kategooriad on selgelt eristatavad
- [ ] Liis saab aru, kus on "punased lipud" (nt madal laoseis)

## Minu lahendus

### Diagramm 1: Müük kaupluste lõikes

<!-- Lisa siia pilt: ![Müük kaupluste lõikes](images/muuk-kaupluste-loikes.png) -->

**Tõlgendus:** _[1-2 lauset]_

### Diagramm 2: Laoseis kategooria järgi

<!-- Lisa siia pilt: ![Laoseis kategooria järgi](images/laoseis-kategooriate-loikes.png) -->

**Tõlgendus:** _[1-2 lauset]_

## AI vihje

> Küsi AI-lt: "Kuidas visualiseerida laoseise nii, et kriitilised puudujäägid on kohe nähtavad?"
