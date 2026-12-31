# Jak założyć projekt dla D162

Potrzebujesz GNU Make, customasm, gawk oraz Zsh lub Basha. Oba przykłady zaczynają się w katalogu `asm/`.

## 1. Skopiuj szablon

```sh
cp -R _templatka fibonacci
cd fibonacci
make
```

Edytuj `main.asm` i uruchamiaj `make` po zmianach. Lokalny Makefile wczytuje [common.mk](common.mk), więc zmiany wspólnych reguł obejmą również Twój projekt.

## 2. Utwórz samodzielny projekt

```sh
mkdir fibonacci
cp common.mk fibonacci/Makefile
cp -R awk fibonacci/
cp lib.asm _templatka/main.asm fibonacci/
cd fibonacci
```

W lokalnym `Makefile` zmień `SHARED := ..` na `SHARED := .` i uruchom `make`. Możesz teraz przenieść cały katalog poza repozytorium.

## Program z kilku plików

Gdy dodasz kolejne pliki, ustaw w `Makefile` nazwę programu i kolejność źródeł. W projekcie z szablonu wpisz te ustawienia przed `include ../common.mk`. W samodzielnym projekcie zmień je na początku pliku.

```makefile
PROGRAM := fibonacci
SOURCES := main.asm matematyka.asm stos.asm
```

Makefile przekazuje do customasm najpierw `lib.asm`, a potem wszystkie pliki z `SOURCES` w podanej kolejności. Nie dołączaj ich ponownie przez `#include`.

## Obraz pamięci i listingi

Dla powyższych ustawień dostępne są następujące polecenia.

| Polecenie | Wynik |
| --- | --- |
| `make` lub `make default` | Obraz pamięci `fibonacci.hex` dla Digital (format `v2.0 raw`) i zbiorczy listing ósemkowy `fibonacci.lst`. |
| `make all` | Obraz pamięci, listing zbiorczy, mapa adresów i listingi wszystkich modułów. |
| `make all-listings` | Osobny listing w katalogu `listings/` dla każdego pliku z `SOURCES`. |
| `make listings/stos.lst` | Tylko fragment odpowiadający `stos.asm`. |
| `make clean` | Usunięcie obrazu, mapy i listingów bieżącego programu. |

Oba polecenia podziału tworzą lub aktualizują `fibonacci.lst` i mapę adresów `fibonacci.addrspan`. Zachowują oba pliki i nie wymagają budowania obrazu HEX. Adresy w każdym fragmencie odpowiadają położeniu kodu w całym programie.

Podział z użyciem [dziel.awk](awk/dziel.awk) zachowuje podkatalogi źródeł. Dla `lib/stos.asm` użyj `make listings/lib/stos.lst`.

Aby uwzględnić wszystkie pliki z katalogu `lib/`, wpisz w Makefile projektu `SOURCES := main.asm $(wildcard lib/*.asm)`. Pliki z `lib/` trafią do asemblera w kolejności alfabetycznej. Każdy otrzyma własny listing w `listings/lib/`.
