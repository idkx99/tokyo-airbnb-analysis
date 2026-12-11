# Analiza rynku Airbnb w Tokio

Projekt analityczny na danych z Inside Airbnb (SQL + Python).
Cel: sprawdzić, jak różnią się ceny, popyt i struktura gospodarzy w dzielnicach Tokio.

## Dane
- Źródło: Inside Airbnb (insideairbnb.com/get-the-data/), Tokio, dane z 25.09.2026
- Licencja: Creative Commons Attribution 4.0 International (CC BY 4.0). Dane pochodzą z Inside Airbnb, wykorzystałam je w celach edukacyjnych.
- listings: 35 970 ofert
- reviews: 1 677 064 opinie (tylko id oferty i data)
- neighbourhoods: 62 dzielnice
- Ceny w walucie lokalnej (JPY)

## Narzędzia
SQLite (DB Browser for SQLite), Python (pandas, matplotlib)

## Czyszczenie danych
- Cena była zapisana jako tekst (np. "$17,984.33"), więc zamieniłam ją na liczbę (kolumna `price_num`).
- 2 389 ofert nie miało ceny i wykluczyłam je z analiz cen.
- Wykluczyłam 205 ofert (ok. 0,6% ofert z ceną) powyżej 175 000 JPY za noc. Próg odpowiada w przybliżeniu 99. percentylowi cen. Maksymalna cena w zbiorze wynosiła ponad 3,4 mln JPY.
- Mediana ceny: 20 322 JPY. Zamiast średniej używam mediany tam, gdzie to ma sens, bo średnia jest zawyżana przez wartości odstające.
- Oferty do analizy: 33 376 z 35 970 (wykluczone: 2 389 bez ceny, 205 z ceną odstającą)

## Pytania i wnioski
1. **Które dzielnice są najdroższe?** Najwyższą średnią cenę za noc mają Minato (35 004 JPY), Shibuya (33 759 JPY) i Chuo (32 666 JPY). Najwięcej ofert jest jednak w Shinjuku (5 503), Taito (3 529) i Shibuya (2 451). Różnice cen między czołowymi dzielnicami są umiarkowane (ok. 18% między 1. a 7. miejscem).
2. **Jakie typy ofert dominują?** Całe mieszkania stanowią 84,2% ofert (średnio 26 735 JPY za noc), pokoje prywatne 14,5% (22 214 JPY). Pokoje wspólne i hotelowe to łącznie ok. 1,3% rynku.
3. **Czy wyższa cena oznacza wyższą ocenę?** Tak, ale zależność jest słaba. Średnia ocena rośnie od 4,68 (oferty do 10 tys. JPY) do 4,85 (powyżej 40 tys. JPY), czyli o 0,17 pkt. Analizowałam oferty z co najmniej 5 opiniami (25 175 ofert). Oceny są ogólnie wysokie, więc różnice są niewielkie i nie dowodzą związku przyczynowego.
4. **Czy rynek należy do dużych gospodarzy?** Tak. Gospodarze z 6 i więcej ofertami stanowią 20,5% gospodarzy (1 442), ale mają 69,8% ofert (25 114). Gospodarze z jedną ofertą to 41% gospodarzy, lecz tylko 8,1% ofert. Rynek jest zdominowany przez profesjonalnych operatorów (analiza obejmuje wszystkie oferty, także bez ceny).
5. **Jak zmienia się popyt w czasie (liczba opinii)?** Liczba opinii rośnie z roku na rok: od 45 781 w 2022 do 454 225 w 2025. Między wrześniem a październikiem 2025 miesięczna liczba opinii skoczyła z 29 365 do 65 265 i od tego czasu utrzymuje się na wysokim poziomie (55-91 tys. miesięcznie, średnio ok. 73 tys. wobec ok. 27,5 tys. w czerwcu-wrześniu 2025). Przyczyny skoku nie da się ustalić na podstawie tych danych. W 2026 widać wzrost od lutego (55 322) do maja (91 456), co przypomina sezon wiosenny, ale przy jednym roku na wysokim poziomie nie można go odróżnić od trendu wzrostowego. Dane obejmują tylko oferty obecne w zbiorze z 09.2026, więc wcześniejsze lata są niedoszacowane.

## Wykresy

![Liczba opinii miesięcznie](wykres_opinie.png)
*Liczba opinii miesięcznie, 2022-2026. Skok w październiku 2025 widać w danych, jego przyczyny nie da się ustalić na ich podstawie.*

![Ceny w dzielnicach](wykres_ceny.png)
*Średnia cena za noc w 10 najdroższych dzielnicach (dzielnice z min. 50 ofert, ceny w JPY).*

![Cena a ocena](wykres_oceny.png)
*Średnia ocena według przedziału ceny. Uwaga: oś pionowa zaczyna się od 4,0, więc różnice są wizualnie powiększone (rzeczywista różnica to 0,17 pkt).*
## Ograniczenia
- Ceny w ofertach to ceny ogłoszeniowe, nie faktyczne przychody.
- Liczba opinii to przybliżenie popytu, nie liczba rezerwacji.
- Dane z jednego momentu (wrzesień 2026).
- Średnia cena jest wrażliwa na wartości odstające, a dla dzielnic z małą liczbą ofert (np. Meguro, 164 oferty) wynik jest mniej wiarygodny.
## Struktura repozytorium
- `queries.sql`: zapytania SQL z komentarzami
- `analysis.py`: wykresy w Pythonie
- `README.md`: opis projektu