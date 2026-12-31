# Wspólne reguły asemblacji programów dla D162.
# W Makefile projektu ustaw PROGRAM (bez rozszerzenia) i SOURCES przed
# „include ../common.mk”. Operator ?= uzupełnia tylko brakujące ustawienia.
PROGRAM ?= main
SOURCES ?= main.asm
# W samodzielnej kopii ustaw SHARED := na katalog zawierający lib.asm i awk/.
SHARED := ..

# Wybieramy pierwszą dostępną powłokę z obsługą pipefail.
SHELL := $(shell command -v zsh || command -v bash)
ifeq ($(SHELL),)
# Tu wystarczy /bin/sh. Każdy wskazany cel ma zgłosić ten sam błąd.
SHELL := /bin/sh
.PHONY: missing-shell
missing-shell:
	@echo "Błąd: nie znaleziono zsh ani bash w PATH." >&2; exit 1
$(MAKECMDGOALS): missing-shell
else
# Dzięki pipefail błąd customasm przerywa budowanie nawet wtedy, gdy gawk
# zakończy się poprawnie. Make usuwa wtedy niepełny plik wynikowy.
.SHELLFLAGS := -o pipefail -c
.DELETE_ON_ERROR:

# Definicje D162 muszą poprzedzać kod programu. Kolejność plików
# w SOURCES wpływa na rozmieszczenie kodu i adresy etykiet.
INPUTS := $(SHARED)/lib.asm $(SOURCES)
AWK_DIR := $(SHARED)/awk
OUTPUTS := $(PROGRAM).hex $(PROGRAM).lst
# Zachowujemy podkatalogi, np. lib/stos.asm → listings/lib/stos.lst.
LISTINGS := $(patsubst %.asm,listings/%.lst,$(SOURCES))

# Domyślnie budujemy obraz ROM i zbiorczy listing. Mapa adresów
# jest potrzebna dopiero przy podziale listingu na pliki źródłowe.
.PHONY: default all all-listings clean
default: $(OUTPUTS)
all: default all-listings
all-listings: $(LISTINGS)

# Wspólne zależności trzech wyników asemblacji. MAKEFILE_LIST obejmuje
# też lokalny Makefile, więc zmiana kolejności źródeł wymusi przebudowę.
$(OUTPUTS) $(PROGRAM).addrspan: $(INPUTS) $(MAKEFILE_LIST)

# Opcje -q i -p kierują do potoku same dane. $@ to nazwa pliku wynikowego.
$(PROGRAM).hex: $(AWK_DIR)/hex2digital.awk
	customasm $(INPUTS) -q -f hexstr -p | gawk -f $(AWK_DIR)/hex2digital.awk > $@

# group:4 odpowiada słowu 16-bitowemu. Zachowujemy etykiety, aby wpisy
# listingu i mapy adresów występowały w tej samej kolejności.
$(PROGRAM).lst: $(AWK_DIR)/hex2oct.awk
	customasm $(INPUTS) -q -f annotated,base:16,group:4,labels:true -p | gawk -f $(AWK_DIR)/hex2oct.awk > $@

$(PROGRAM).addrspan:
	customasm $(INPUTS) -q -f addrspan -o $@

# Wspólny katalog kilku listingów tworzymy tylko raz.
$(sort $(dir $(LISTINGS))):
	mkdir -p "$@"

# Po prawej stronie | wymagamy jedynie istnienia katalogu.
# Drugie rozwinięcie pozwala odczytać $(@D) osobno dla każdego celu.
.SECONDEXPANSION:
# Statyczna reguła wzorcowa dotyczy tylko plików wyliczonych z SOURCES.
# Dla listings/lib/stos.lst zmienna $* ma wartość lib/stos, a $(@D)
# wskazuje katalog listings/lib. Każdy fragment można zbudować osobno.
$(LISTINGS): listings/%.lst: $(PROGRAM).addrspan $(PROGRAM).lst $(AWK_DIR)/dziel.awk | $$(@D)/
	gawk -v source="$*.asm" -f $(AWK_DIR)/dziel.awk $(PROGRAM).addrspan $(PROGRAM).lst > $@

# Usuwamy tylko wyniki bieżącego programu, także w podkatalogach.
clean:
	rm -f -- $(OUTPUTS) $(PROGRAM).addrspan $(LISTINGS)
endif
