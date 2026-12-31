# Generator mikrokodu D162

Generator w SWI-Prologu przelicza opis automatu sterującego na dwa obrazy pamięci ROM dla symulatora Digital. Dla każdej kombinacji wejść pamięć **control** podaje sygnały sterujące w bieżącym stanie, a **nextstate** wskazuje kolejny stan i wybiera dla niego element decyzyjny.

## Uruchomienie

Z głównego katalogu repozytorium wykonaj w powłoce z dostępnym poleceniem `swipl`:

```sh
cd ukod
./gen.sh
```

> [!IMPORTANT]
> Ścieżka `gen/` jest względna wobec katalogu roboczego. Uruchomienie `./ukod/gen.sh` z głównego katalogu repozytorium zapisze wyniki w `gen/` obok `ukod/`. Kolejne uruchomienia nadpisują pliki wynikowe.

## Przebieg generowania

1. Skrypt uruchamia [main.pl](main.pl). Prolog wczytuje parametry, definicje mikrokodu, reguły i obsługę wyjścia.
2. `main/0` pobiera format wyjściowy i kolejno zleca utworzenie obrazów `nextstate` i `control`.
3. Dla każdego adresu od zera do końca obrazu generator wywołuje `nextstate/2` lub `control/2`. Pierwszy argument to adres, drugi to wyliczone słowo pamięci.
4. Generator zbiera wszystkie rozwiązania dla danego adresu. Wymaga **dokładnie jednego** rozwiązania, nawet jeśli kilka reguł zwraca tę samą liczbę.
5. Po obliczeniu całego obrazu generator tworzy w razie potrzeby katalog wyjściowy i zapisuje plik z nagłówkiem `v2.0 raw`. Każdy kolejny wiersz zawiera jedno słowo szesnastkowe, począwszy od adresu 0.

Połączenia obu pamięci ROM pokazuje [schemat procesora](../koncepcyjny.svg).

## Pliki i katalogi

Ścieżki podano względem `ukod/`.

| Ścieżka | Rola |
| --- | --- |
| [ukod.md](ukod.md) | Opis działania generatora. |
| [gen.sh](gen.sh) | Uruchamia SWI-Prolog w trybie cichym i wskazuje plik startowy. |
| [main.pl](main.pl) | Rozpoczyna generowanie wszystkich zarejestrowanych obrazów. |
| [konsultuj.pl](konsultuj.pl) | Wczytuje parametry i trzy grupy plików Prologu. |
| [parametry.pl](parametry.pl) | Ustala katalog, format, szerokość i maskę stanu oraz rozmiary obrazów. |
| **[dsl/](dsl/)** | **Definicje mikrokodu i elementów sprzętu.** |
| [dsl/konsultuj.pl](dsl/konsultuj.pl) | Wczytuje definicje z katalogu `dsl/`. |
| [dsl/elementy_decyzyjne.pl](dsl/elementy_decyzyjne.pl) | Przypisuje kody źródłom wartości decyzyjnej. |
| [dsl/rozkazy.pl](dsl/rozkazy.pl) | Przypisuje nazwy rozkazom o numerach 0–15. |
| [dsl/sygnaly.pl](dsl/sygnaly.pl) | Definiuje pozycje bitów, warianty opcji i powiązane sygnały. |
| [dsl/ukod.pl](dsl/ukod.pl) | Opisuje stany, sygnały, przejścia i stany domyślne. |
| **[reguly/](reguly/)** | **Reguły przeliczania adresów na słowa pamięci.** |
| [reguly/konsultuj.pl](reguly/konsultuj.pl) | Wczytuje reguły obu pamięci i ich predykaty pomocnicze. |
| [reguly/stany.pl](reguly/stany.pl) | Ustala numery stanów podane wprost lub względem poprzednika i sprawdza ich zakres. |
| [reguly/rozkazy.pl](reguly/rozkazy.pl) | Dekoduje rozkaz w stanach wybierających `opkod`. |
| [reguly/sygnaly.pl](reguly/sygnaly.pl) | Zamienia listę sygnałów i opcji na maskę bitową. |
| [reguly/control.pl](reguly/control.pl) | Rozkłada adres i dobiera sygnały bieżącego stanu. |
| [reguly/nextstate.pl](reguly/nextstate.pl) | Wyznacza przejście i koduje następny stan wraz z wyborem źródła. |
| **[wyjscie/](wyjscie/)** | **Budowanie, kontrola i zapis obrazów.** |
| [wyjscie/konsultuj.pl](wyjscie/konsultuj.pl) | Wczytuje obsługę obrazów i formatu Digital. |
| [wyjscie/obraz.pl](wyjscie/obraz.pl) | Rejestruje obrazy, iteruje po adresach, sprawdza liczbę wyników i zapisuje pliki. |
| [wyjscie/digital_hex.pl](wyjscie/digital_hex.pl) | Formatuje słowa szesnastkowo, dodaje nagłówek i określa rozszerzenie `.hex`. |
| **[gen/](gen/)** | **Gotowe obrazy ROM.** |
| [gen/control.hex](gen/control.hex) | 512 słów sterujących. |
| [gen/nextstate.hex](gen/nextstate.hex) | 4096 słów opisujących przejścia. |
