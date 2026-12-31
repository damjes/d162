maska_sygnalu(Atom, Maska) :-
	sygnal(Bit, Atom),
	Maska is 1 << Bit.

maska_sygnalu(Term, Maska) :-
	Term =.. [Klucz, Wartosc],
	opcje(Bit, Klucz, Warianty, SygnalyWyboru),
	maska_wyboru(SygnalyWyboru, MaskaWyboru),
	once(nth0(KtoryWariant, Warianty, Wartosc)),
	Maska is (KtoryWariant << Bit) \/ MaskaWyboru.

maska_wyboru(Sygnaly, Maska) :-
	maplist(maska_sygnalu, Sygnaly, Maski),
	foldl(oruj, Maski, 0, Maska).

oruj(Maska1, Maska2, SumaMasek) :-
	SumaMasek is Maska1 \/ Maska2.
