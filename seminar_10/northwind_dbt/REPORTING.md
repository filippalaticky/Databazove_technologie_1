# Reporting – ELT Northwind (DBT)

Všetky dotazy čítajú z gold vrstvy (schéma snehovej vločky). Rovnaká logika je uložená aj
ako dbt modely v `models/reporting/` (pohľady v scheme `reporting`). Tržba = `quantity * product_price`.

---

## Graf 1 – Vývoj tržieb po mesiacoch (čiarový graf)

```sql
SELECT
    d.year || '-' || m.month           AS year_month,
    COUNT(DISTINCT f.order_id)         AS orders_count,
    SUM(f.quantity * f.product_price)  AS revenue
FROM gold.fact_order f
JOIN gold.dim_date   d ON d.date_id  = f.dim_date_date_id
JOIN gold.sdim_month m ON m.month_id = d.month
GROUP BY d.year, m.month
ORDER BY year_month;
```

![Graf 1](reporting_grafy/graf1_trzby_po_mesiacoch.png)

**Interpretácia:** Tržby majú počas celého obdobia rastúci trend. V roku 1996 (júl – december)
bol priemer okolo 38 tis. mesačne, v roku 1997 okolo 55 tis. a v prvých štyroch mesiacoch roku 1998
už okolo 112 tis. Najvyššie tržby boli v apríli 1998 (134 631) a rástol aj počet objednávok,
z 22 v júli 1996 na 74 v apríli 1998. Prudký pokles v máji 1998 nie je skutočný prepad:
dáta končia 6. 5. 1998, takže ide o neúplný mesiac.

---

## Graf 2 – Tržby podľa kategórie produktu (stĺpcový graf)

```sql
SELECT
    c.category_name,
    SUM(f.quantity)                    AS units_sold,
    SUM(f.quantity * f.product_price)  AS revenue
FROM gold.fact_order f
JOIN gold.dim_product   p ON p.product_id  = f.dim_product_product_id
JOIN gold.sdim_category c ON c.category_id = p.sdim_category_category_id
GROUP BY c.category_name
ORDER BY revenue DESC;
```

![Graf 2](reporting_grafy/graf2_trzby_podla_kategorie.png)

**Interpretácia:** Najviac zarábajú nápoje (Beverages, 286 527, približne 21 % všetkých tržieb)
a mliečne výrobky (Dairy Products, 251 331). Meat/Poultry má tretie najvyššie tržby, hoci
sa z neho predalo najmenej kusov spomedzi prvých piatich kategórií (4 199 ks). Ide teda o drahšie
produkty. Najmenej tržieb majú Produce a Grains/Cereals (približne 100 – 105 tis.).

---

## Graf 3 – Top 10 krajín zákazníkov podľa tržieb (horizontálny stĺpcový graf)

```sql
SELECT
    co.country_name,
    COUNT(DISTINCT f.order_id)         AS orders_count,
    SUM(f.quantity * f.product_price)  AS revenue
FROM gold.fact_order f
JOIN gold.dim_customers cu ON cu.customers_id = f.dim_customers_customers_id
JOIN gold.sdim_country  co ON co.country_id   = cu.sdim_country_country_id
GROUP BY co.country_name
ORDER BY revenue DESC
LIMIT 10;
```

![Graf 3](reporting_grafy/graf3_top10_krajin.png)

**Interpretácia:** Najdôležitejšími trhmi sú USA (263 567) a Nemecko (244 641). Spolu tvoria
približne 37,5 % všetkých tržieb a obe krajiny majú rovnaký počet objednávok (122). Rakúsko je
tretie s 139 497 len zo 40 objednávok, takže tamojší zákazníci objednávajú vo veľkých objemoch.
Brazília má naopak veľa objednávok (83), ale nižšiu priemernú hodnotu objednávky. Od 6. miesta
nižšie sú krajiny vyrovnané (55 – 61 tis.).
