pisz(digital_hex, Lista, Tekst) :-
	maplist(slowo_hex, Lista, Linie),
	atomics_to_string(["v2.0 raw" | Linie], "\n", Tresc),
	string_concat(Tresc, "\n", Tekst).

slowo_hex(Liczba, Napis) :-
	Liczba >= 0,
	format(string(Napis), '~16r', [Liczba]).

rozszerzenie(digital_hex, ".hex").
