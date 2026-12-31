sciezka_wyjscia("out").
format_wyjscia(digital_hex).

szerokosc_stanu(5).
maska_stanu(M) :-
	szerokosc_stanu(S),
	M is 2**S - 1.

wielkosc_obrazu(nextstate, W) :-
	W is 2**12.

wielkosc_obrazu(control, W) :-
	W is 2**9.
