#!/usr/bin/gawk -f
# customasm hexstr → Digital v2.0 raw, jedno słowo 16-bitowe w wierszu.
# Nagłówek identyfikuje format obrazu pamięci. Digital odczytuje
# kolejne słowa od adresu 0, w kolejności podanej przez asembler.
BEGIN {
	print "v2.0 raw"
}

{
	# Cztery cyfry szesnastkowe tworzą słowo D162. Podział napisu
	# zachowuje zera wiodące i kolejność bajtów, np. 0001ffff → 0001 i ffff.
	for (i = 1; i <= length($0); i += 4)
		print substr($0, i, 4)
}
