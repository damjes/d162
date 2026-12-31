# D162

D162 to projekt 16-bitowego procesora autorstwa **wiel. Damjesa**, udostępniony na wolnej licencji [DamjesaP 2.1](LICENSE.md).

Jednym zdaniem ten procesor to PDP-11 odchudzony zgodnie z filozofią MSP430, wyposażony w mechanizm sterowania Novy i przystosowany do implementacji Forthu oraz budowy z TTL-i.

[Dokumentacja tymczasowa (PDF)](roboczy.pdf) · [Schemat procesora (SVG)](koncepcyjny.svg) · [Model w Digital](koncepcyjny.dig) · [Opis generatora mikrokodu](ukod/ukod.md)

> [!WARNING]
> Prace nad procesorem trwają. Implementacja jest jeszcze niekompletna.

## Założenia

Celem projektu jest samodzielne opracowanie procesora od zestawu rozkazów po fizyczną reälizację. Projekt służy też naüce i eksperymentom z architekturą komputerów.

D162 ma być wygodny do programowania zarówno w asemblerze, jak i **bezpośrednio w kodzie maszynowym**. Przy niewielkiej liczbie rozkazów ma pozwalać na zwięzły zapis nietrywialnych algorytmów. Głównym wyzwaniem jest zachowanie swobody doboru operandów przy konstrukcji na tyle prostej, by można ją było zreälizować z dyskretnych układów logicznych i pamięci ROM lub w układach programowalnych.

## Architektura zestawu rozkazów (ISA)

Pamięć jest adresowana słowami 16-bitowymi. Programista ma do dyspozycji osiem rejestrów ogólnego przeznaczenia. **R0** pełni funkcję licznika programu (PC), a **R7** umownie może służyć jako wskaźnik stosu (SP).

Podstawowe słowo rozkazu dwuöperandowego ma format zgodny z PDP-11, czyli **4 + 6 + 6 bitów**.

| Bity 15–12 | Bity 11–6 | Bity 5–0 |
| :---: | :---: | :---: |
| Kod operacji | Źródło | Cel |
| 4 bity | 3 bity trybu + 3 bity numeru | 3 bity trybu + 3 bity numeru |

Oba operandy korzystają z tego samego zestawu trybów adresowania. Dzięki tej ortogonalności rozkaz może działać bezpośrednio na dwóch operandach w pamięci. Przykładowo `mov [r1], [r2++]` kopiuje słowo spod adresu w R1 pod adres w R2, po czym zwiększa R2 o jeden.

### Od asemblera do kodu maszynowego

W zapisie ósemkowym każde pole rozkazu zajmuje dwie cyfry. W polu operandu pierwsza cyfra oznacza tryb adresowania, a druga wybiera rejestr lub stałą. Ułatwia to ręczne składanie i odczytywanie rozkazów.

| Rozkaz wirtuälny | Rozwinięcie przez asembler | Kod ósemkowy |
| --- | --- | --- |
| `inc [r2]` | `add #1, [r2]` | `01·71·12` |

W tym przykładzie `01` oznacza dodawanie, `71` wybiera jedynkę ze sprzętowego generatora ośmiu stałych, a `12` wskazuje komórkę pamięci adresowaną przez R2. Cała operacja zajmuje jedno słowo. Inne wartości natychmiastowe i przesunięcia mogą wymagać dodatkowego słowa dla każdego operandu.

Asembler podobnie reälizuje m.in. `push`, `pop`, `jmp` i `ret`. Każdy z wymienionych przed chwilą rozkazów wirtuälnych rozwija się do jednego rozkazu `mov` z odpowiednio dobranymi operandami.

### Sterowanie przebiegiem programu

D162 nie ma architektonicznego rejestru flag. Rozkazy warunkowe sprawdzają warunek i mogą pominąć cały następny rozkaz wraz z jego dodatkowymi słowami.

```asm
    skeq r1, r2     ; jeśli R1 = R2, pomiń skok
    jmp #rozne      ; przejdź do etykiety rozne, gdy R1 ≠ R2
```

Inspiracjami dla ISA były **PDP-11** (format rozkazu i adresowanie operandów), **MSP430** (generator stałych i rozkazy wirtuälne) oraz **PDP-8** (warunkowe pomijanie rozkazów).

## Mikroärchitektura

Punktem odniesienia dla konstrukcji sprzętowej była prostota **SAP-1**. W [modelu D162](koncepcyjny.dig) wspólna magistrala danych łączy m.in. blok rejestrów, jednostkę arytmetyczno-logiczną, generator stałych i pamięć. Rejestry pomocnicze TA, TS i TD przechowują adres oraz wartości operandów w trakcie wykonywania rozkazu.

Sterowanie mikroprogramowane podzielono między dwie pamięci ROM. **Control** wystawia sygnały sterujące w bieżącym stanie. **Nextstate** wyznacza kolejny stan i wybiera pole rozkazu, które będzie w nim analizowane.

## Narzędzia projektowe

| Plik | Zastosowanie |
| --- | --- |
| [koncepcyjny.dig](koncepcyjny.dig) | Model procesora do otwarcia w symulatorze [Digital](https://github.com/hneemann/Digital). |
| [asm/lib.asm](asm/lib.asm) | Definicja zestawu rozkazów dla [customasm](https://github.com/hlorenzi/customasm). |
| [asm/common.mk](asm/common.mk) | Wspólne reguły budowania programów dla D162. |
| [asm/awk/hex2digital.awk](asm/awk/hex2digital.awk) | Konwersja kodu maszynowego do formatu `v2.0 raw` dla Digital. |
| [asm/awk/hex2oct.awk](asm/awk/hex2oct.awk) | Konwersja listingu szesnastkowego na zapis ósemkowy z podziałem na pola. |
| [asm/awk/dziel.awk](asm/awk/dziel.awk) | Podział listingu według plików źródłowych. |
| [ukod/](ukod/ukod.md) | Generator mikrokodu w SWI-Prologu. Sprawdza jednoznaczność reguł i tworzy obrazy obu pamięci ROM dla Digital. |

### Asemblacja programów

[Jak założyć projekt](asm/README.md) · [Szablon projektu](asm/_templatka/) · [Test kodowania rozkazów](asm/testAsemblera/main.asm)

Z głównego katalogu repozytorium uruchom `make -C asm/testAsemblera`. W katalogu `asm/testAsemblera/` powstaną obraz pamięci `test.hex` dla Digital i zbiorczy listing ósemkowy `test.lst`. Aby wygenerować również mapę adresów i osobny listing dla każdego pliku źródłowego, użyj `make -C asm/testAsemblera all`.

## Wykorzystywane oprogramowanie zewnętrzne

| Program | Zastosowanie w D162 |
| --- | --- |
| [Digital](https://github.com/hneemann/Digital) | Projektowanie i symulacja [układu procesora](koncepcyjny.dig). |
| [draw.io Desktop](https://github.com/jgraph/drawio-desktop) | Edycja [diagramów projektu](d162.drawio). |
| [SWI-Prolog](https://www.swi-prolog.org/) (`swipl`) | Wykonywanie generatora mikrokodu i tworzenie obrazów pamięci sterujących. |
| [customasm](https://github.com/hlorenzi/customasm) | Asemblacja programów według definicji D162, generowanie listingu i mapy adresów. |
| [GNU Make](https://www.gnu.org/software/make/) | Budowanie programów i śledzenie zależności między źródłami a plikami wynikowymi. |
| [GNU Awk](https://www.gnu.org/software/gawk/) (`gawk`) | Formatowanie obrazów pamięci dla Digital, konwersja listingów na zapis ósemkowy i podział według plików źródłowych. |
| `sh` | Uruchamianie generatora mikrokodu przez [gen.sh](ukod/gen.sh). Wykonywanie reguł z [Makefile dla asemblera](asm/common.mk) wymaga powłoki [Zsh](https://www.zsh.org/) lub [Bash](https://www.gnu.org/software/bash/). |
| [GNU Coreutils](https://www.gnu.org/software/coreutils/) | Drobne programy pomocnicze używane w skryptach i przy budowaniu projektu. |

## Licencja

[DamjesaP 2.1](LICENSE.md) · [Polskie tłumaczenie](LICENSE.pl.md)
