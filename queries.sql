-- =====================================================
-- Analiza rynku Airbnb w Tokio (Inside Airbnb, 25.09.2026)
-- Baza: SQLite | Tabele: listings, reviews, neighbourhoods
-- =====================================================


-- =====================================================
-- CZĘŚĆ 1: Weryfikacja importu i czyszczenie danych
-- (polecenia ALTER/UPDATE/CREATE INDEX wykonuje się tylko raz)
-- =====================================================

-- Liczba wierszy w tabelach
SELECT COUNT(*) FROM listings;        -- 35 970
SELECT COUNT(*) FROM reviews;         -- 1 677 064
SELECT COUNT(*) FROM neighbourhoods;  -- 62

-- Cena była zapisana jako tekst (np. "$17,984.33"), zamieniam na liczbę
ALTER TABLE listings ADD COLUMN price_num REAL;

UPDATE listings
SET price_num = CAST(REPLACE(REPLACE(price, '$', ''), ',', '') AS REAL);

-- Kontrola jakości ceny: braki, zera, wartości skrajne
SELECT COUNT(*) AS wszystkie,
       SUM(price_num IS NULL) AS brak_ceny,
       SUM(price_num = 0) AS cena_zero,
       MIN(price_num) AS min_cena,
       MAX(price_num) AS max_cena,
       ROUND(AVG(price_num)) AS srednia
FROM listings;

-- Najdroższe oferty (podejrzenie wartości odstających)
SELECT id, name, room_type, accommodates, price_num
FROM listings
WHERE price_num IS NOT NULL
ORDER BY price_num DESC
LIMIT 20;

-- Rozkład cen: mediana, 95. i 99. percentyl
SELECT
  (SELECT price_num FROM listings WHERE price_num IS NOT NULL
   ORDER BY price_num LIMIT 1 OFFSET (SELECT COUNT(price_num) * 50 / 100 FROM listings)) AS mediana,
  (SELECT price_num FROM listings WHERE price_num IS NOT NULL
   ORDER BY price_num LIMIT 1 OFFSET (SELECT COUNT(price_num) * 95 / 100 FROM listings)) AS p95,
  (SELECT price_num FROM listings WHERE price_num IS NOT NULL
   ORDER BY price_num LIMIT 1 OFFSET (SELECT COUNT(price_num) * 99 / 100 FROM listings)) AS p99;

-- Flaga ofert z wiarygodną ceną (bez braków i powyżej ok. p99 = 175 000 JPY)
ALTER TABLE listings ADD COLUMN price_ok INTEGER DEFAULT 0;

UPDATE listings
SET price_ok = 1
WHERE price_num IS NOT NULL AND price_num > 0 AND price_num <= 175000;

-- Podsumowanie po czyszczeniu
SELECT COUNT(*) AS wszystkie,
       SUM(price_ok = 1) AS do_analizy,
       SUM(price_num IS NULL) AS brak_ceny,
       SUM(price_num > 175000) AS odstajace
FROM listings;
-- wynik: 35 970 | 33 376 | 2 389 | 205

-- Indeks przyspieszający JOIN listings-reviews
CREATE INDEX idx_reviews_listing ON reviews(listing_id);


-- =====================================================
-- CZĘŚĆ 2: Analiza
-- =====================================================

-- 1. Typy ofert: liczba, udział w rynku, średnia cena
SELECT room_type,
       COUNT(*) AS liczba_ofert,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM listings WHERE price_ok = 1), 1) AS procent,
       ROUND(AVG(price_num)) AS srednia_cena
FROM listings
WHERE price_ok = 1
GROUP BY room_type
ORDER BY liczba_ofert DESC;

-- 2. Średnie ceny w dzielnicach (min. 50 ofert)
SELECT neighbourhood_cleansed AS dzielnica,
       COUNT(*) AS liczba_ofert,
       ROUND(AVG(price_num)) AS srednia_cena
FROM listings
WHERE price_ok = 1
GROUP BY neighbourhood_cleansed
HAVING COUNT(*) >= 50
ORDER BY srednia_cena DESC;

-- 3. Czy wyższa cena oznacza wyższą ocenę? (oferty z min. 5 opiniami)
SELECT CASE
         WHEN price_num < 10000 THEN '1. do 10 tys.'
         WHEN price_num < 20000 THEN '2. 10-20 tys.'
         WHEN price_num < 40000 THEN '3. 20-40 tys.'
         ELSE '4. powyżej 40 tys.'
       END AS przedzial_ceny,
       COUNT(*) AS liczba_ofert,
       ROUND(AVG(CAST(NULLIF(review_scores_rating, '') AS REAL)), 2) AS srednia_ocena
FROM listings
WHERE price_ok = 1
  AND CAST(number_of_reviews AS INTEGER) >= 5
GROUP BY przedzial_ceny
ORDER BY przedzial_ceny;

-- 4. Koncentracja rynku: ilu gospodarzy ma ile ofert (wszystkie oferty)
SELECT CASE
         WHEN ile = 1 THEN '1 oferta'
         WHEN ile <= 5 THEN '2-5 ofert'
         ELSE '6 i więcej'
       END AS typ_gospodarza,
       COUNT(*) AS liczba_gospodarzy,
       SUM(ile) AS liczba_ofert
FROM (SELECT host_id, COUNT(*) AS ile FROM listings GROUP BY host_id)
GROUP BY typ_gospodarza;

-- 5a. Liczba opinii miesięcznie 2022-2026 (wrzesień 2026 pominięty, dane niepełne)
SELECT strftime('%Y-%m', date) AS miesiac,
       COUNT(*) AS liczba_opinii
FROM reviews
WHERE date >= '2022-01-01' AND date < '2026-09-01'
GROUP BY miesiac
ORDER BY miesiac;

-- 5b. Opinie rok do roku (2026 to tylko styczeń-sierpień)
SELECT strftime('%Y', date) AS rok, COUNT(*) AS liczba_opinii
FROM reviews
WHERE date >= '2022-01-01' AND date < '2026-09-01'
GROUP BY rok
ORDER BY rok;

-- 5c. Miesięcznie, czerwiec 2025 - sierpień 2026 (zmiana poziomu od października 2025)
SELECT strftime('%Y-%m', date) AS miesiac, COUNT(*) AS liczba_opinii
FROM reviews
WHERE date >= '2025-06-01' AND date < '2026-09-01'
GROUP BY miesiac
ORDER BY miesiac;

-- 6. Najpopularniejsze dzielnice wg liczby opinii z ostatniego roku (JOIN)
SELECT l.neighbourhood_cleansed AS dzielnica,
       COUNT(*) AS opinie_ostatni_rok
FROM reviews r
JOIN listings l ON l.id = r.listing_id
WHERE r.date >= '2025-09-01'
GROUP BY l.neighbourhood_cleansed
ORDER BY opinie_ostatni_rok DESC
LIMIT 10;

-- 7. Funkcja okna: 3 najdroższe oferty w każdej dzielnicy
-- (RANK daje to samo miejsce ofertom o równej cenie, więc dzielnica może mieć >3 wiersze)
SELECT * FROM (
  SELECT neighbourhood_cleansed AS dzielnica, name, price_num,
         RANK() OVER (PARTITION BY neighbourhood_cleansed
                      ORDER BY price_num DESC) AS pozycja
  FROM listings
  WHERE price_ok = 1
)
WHERE pozycja <= 3
ORDER BY dzielnica, pozycja;
