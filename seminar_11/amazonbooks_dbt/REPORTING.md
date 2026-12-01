# Reporting – AmazonBooks

Všetky dotazy bežia nad gold vrstvou (hviezdicová schéma). Ako dbt modely sú uložené
v `models/reporting/` (pohľady v scheme `reporting`). Obrázky sú v `docs/`
(`dashboard.png` obsahuje všetky 3 vizualizácie).

Dáta: 10 000 hodnotení (1–5) z obdobia 1. 1. 2020 – 30. 12. 2022 od 9 823 používateľov.

---

## Vizualizácia 1 – Počet hodnotení a priemerné hodnotenie po mesiacoch

```sql
SELECT
    d.year || '-' || LPAD(d.month::TEXT, 2, '0') AS year_month,
    COUNT(*)                                     AS ratings_count,
    ROUND(AVG(f.rating), 2)                      AS avg_rating
FROM gold.fact_ratings f
JOIN gold.dim_date d ON d.date_id = f.date_id
GROUP BY d.year, d.month
ORDER BY d.year, d.month;
```

![Vizualizácia 1](docs/viz1_hodnotenia_po_mesiacoch.png)

**Interpretácia:** Počet hodnotení je počas troch rokov stabilný, mesačne približne 278
(najmenej 236 vo februári 2021, najviac 330 v auguste 2022). Nie je vidieť rastúci ani klesajúci
trend. Mierne vyššia aktivita je v letných mesiacoch, najmä v auguste (2020, 2021 aj 2022).
Priemerné hodnotenie sa drží okolo 3 (rozsah 2,83 – 3,15), takže spokojnosť čitateľov sa v čase nemení.

---

## Vizualizácia 2 – Top 10 vydavateľov podľa počtu hodnotení

```sql
SELECT
    b.publisher,
    COUNT(*)                    AS ratings_count,
    COUNT(DISTINCT b.book_key)  AS books_count,
    ROUND(AVG(f.rating), 2)     AS avg_rating
FROM gold.fact_ratings f
JOIN gold.dim_books b ON b.book_key = f.book_key
WHERE b.publisher <> 'Unknown'
GROUP BY b.publisher
ORDER BY ratings_count DESC
LIMIT 10;
```

![Vizualizácia 2](docs/viz2_top10_vydavatelov.png)

**Interpretácia:** Najviac hodnotených kníh vydal Harlequin (272 hodnotení), výrazne viac ako
druhý Silhouette (158). Oba sú vydavatelia romantickej literatúry, ktorá je v datasete najpočetnejšia.
Počet hodnotení zodpovedá hlavne počtu kníh daného vydavateľa (takmer každá kniha má jedno
hodnotenie), nie vyššej obľúbenosti jednotlivých titulov. Najlepšie priemerné hodnotenie má
Silhouette (3,16), najhoršie Penguin Books (2,81). Rozdiely sú však malé.

---

## Vizualizácia 3 – Hodnotenia podľa vekovej skupiny

```sql
SELECT
    u.age_group,
    COUNT(*)                   AS ratings_count,
    COUNT(DISTINCT u.user_id)  AS users_count,
    ROUND(AVG(f.rating), 2)    AS avg_rating
FROM gold.fact_ratings f
JOIN gold.dim_users u ON u.user_key = f.user_key
GROUP BY u.age_group
ORDER BY u.age_group;
```

![Vizualizácia 3](docs/viz3_vekove_skupiny.png)

**Interpretácia:** Najviac hodnotení (4 222, 42 %) pochádza zo skupiny 65+. Je to však preto,
že táto skupina pokrýva široké rozpätie veku (65 – 98 rokov), kým ostatné skupiny majú 10 rokov.
Najmenej hodnotení má skupina 18 – 24 (920), ktorá má len 7 ročníkov. Priemerné hodnotenie je vo
všetkých skupinách prakticky rovnaké (2,97 – 3,05), takže vek nemá vplyv na to, ako čitatelia
knihy hodnotia. Keďže `dim_users` je SCD typ 2, veková skupina sa berie podľa veku platného
v čase hodnotenia.

---

## Zhrnutie

Hodnotenia v datasete sú rozložené takmer rovnomerne. Každá hodnota 1 – 5 tvorí približne 20 %
a priemer je okolo 3. Výraznejšie rozdiely sú len v počtoch (vydavatelia, vekové skupiny),
nie v priemernom hodnotení.
