import sqlite3
import pandas as pd
import matplotlib.pyplot as plt

con = sqlite3.connect("airbnb.db")

# Wykres 1: opinie miesięcznie
df1 = pd.read_sql("""
    SELECT strftime('%Y-%m', date) AS miesiac, COUNT(*) AS liczba_opinii
    FROM reviews
    WHERE date >= '2022-01-01' AND date < '2026-09-01'
    GROUP BY miesiac ORDER BY miesiac
""", con)
fig, ax = plt.subplots(figsize=(11, 5))
ax.plot(df1["miesiac"], df1["liczba_opinii"])
ax.set_title("Liczba opinii miesięcznie (Tokio, 2022-2026)")
ax.set_ylabel("Liczba opinii")
ax.set_xticks(df1["miesiac"][::6])
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig("wykres_opinie.png", dpi=150)
plt.close()

# Wykres 2: średnia cena w dzielnicach (min. 50 ofert)
df2 = pd.read_sql("""
    SELECT neighbourhood_cleansed AS dzielnica, ROUND(AVG(price_num)) AS srednia_cena
    FROM listings WHERE price_ok = 1
    GROUP BY neighbourhood_cleansed HAVING COUNT(*) >= 50
    ORDER BY srednia_cena DESC LIMIT 10
""", con)
fig, ax = plt.subplots(figsize=(9, 5))
ax.barh(df2["dzielnica"][::-1], df2["srednia_cena"][::-1])
ax.set_title("10 dzielnic z najwyższą średnią ceną za noc (JPY)")
ax.set_xlabel("Średnia cena (JPY)")
plt.tight_layout()
plt.savefig("wykres_ceny.png", dpi=150)
plt.close()

# Wykres 3: cena a ocena
df3 = pd.read_sql("""
    SELECT CASE
             WHEN price_num < 10000 THEN '1. do 10 tys.'
             WHEN price_num < 20000 THEN '2. 10-20 tys.'
             WHEN price_num < 40000 THEN '3. 20-40 tys.'
             ELSE '4. powyżej 40 tys.'
           END AS przedzial_ceny,
           ROUND(AVG(CAST(NULLIF(review_scores_rating, '') AS REAL)), 2) AS srednia_ocena
    FROM listings
    WHERE price_ok = 1 AND CAST(number_of_reviews AS INTEGER) >= 5
    GROUP BY przedzial_ceny ORDER BY przedzial_ceny
""", con)
fig, ax = plt.subplots(figsize=(8, 5))
ax.bar(df3["przedzial_ceny"], df3["srednia_ocena"])
ax.set_ylim(4.0, 5.0)
ax.set_title("Średnia ocena według przedziału ceny (oferty z min. 5 opiniami)")
ax.set_ylabel("Średnia ocena")
plt.tight_layout()
plt.savefig("wykres_oceny.png", dpi=150)
plt.close()

con.close()
print("Gotowe: wykresy zapisane jako PNG")