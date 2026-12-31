#!/usr/bin/gawk -f
# Wyodrębnia ze zbiorczego listingu wiersze pochodzące z jednego źródła.
# gawk -v source=plik.asm -f dziel.awk program.addrspan program.lst
# Etykieta i rozkaz mogą mieć ten sam adres. Zachowujemy kolejność wpisów.

BEGIN {
	# W obu plikach kolumny oddziela pionowa kreska z odstępami.
	FS = "[[:space:]]*\\|[[:space:]]*"
	# Ścieżki ./lib/stos.asm i lib/stos.asm mają wskazywać ten sam moduł.
	sub(/^\.\//, "", source)
}

function fail() {
	print "Niezgodność mapy adresów i listingu w pozycji " row > "/dev/stderr"
	# Po exit gawk wykona jeszcze END. Zgłaszamy błąd tylko raz.
	failed = 1
	exit 1
}

# Pierwszy plik to mapa customasm. Pomijamy nagłówek i puste wiersze.
# Trzecie pole kończy się czterema liczbami określającymi wiersz i kolumnę
# początku oraz końca fragmentu źródła. Zostawiamy samą ścieżkę.
ARGIND == 1 {
	if (/^[[:space:]]*(;|$)/) next
	file = $3
	sub(/(:[0-9]+){4}$/, "", file)
	sub(/^\.\//, "", file)
	# Indeksem jest pozycja w mapie. Adres fizyczny służy do kontroli,
	# a selected zapamiętuje, czy dany wpis należy do wybranego źródła.
	addr[++count] = $1
	selected[count] = (file == source)
	next
}

# Drugi plik to wynik hex2oct.awk. Kopiujemy nagłówek i pusty wiersz.
FNR <= 2 { print; next }

{
	# Usuwamy wyrównanie w kopii pola. Zmiana $1 spowodowałaby ponowne
	# złożenie $0 przez gawk i utratę oryginalnego formatowania kolumn.
	address = $1
	sub(/^[[:space:]]+/, "", address)
	row++
	if (row > count || address != addr[row]) fail()
	if (selected[row]) print
}

# Jeżeli listing urwał się wcześniej niż mapa, wykryjemy to dopiero tutaj.
END {
	if (!failed && row != count) fail()
}
