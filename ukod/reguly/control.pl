control(Adres, WyjscieBinarne) :-
	szerokosc_stanu(Szerokosc),
	maska_stanu(MaskaStanu),
	NumerStanu is Adres /\ MaskaStanu,
	PozostaleBity is Adres >> Szerokosc,
	WartoscElementu is PozostaleBity /\ 7,
	IR15 is (PozostaleBity >> 3) /\ 1,
	znajdz_stan(NumerStanu, Nazwa),
	sygnaly(Nazwa, IR15, WartoscElementu, Sygnaly),
	maska_wyboru(Sygnaly, WyjscieBinarne).

znajdz_stan(Numer, Nazwa) :-
	numer_stanu(Nazwa, Numer).
znajdz_stan(Numer, Nazwa) :-
	\+ numer_stanu(_, Numer),
	domyslny_stan(Nazwa).

sygnaly(Stan, _, WartoscElementu, Sygnaly) :-
	sygnaly(Stan, WartoscElementu, Sygnaly).

sygnaly(Stan, IR15, WartoscElementu, Sygnaly) :-
	dekoduj_rozkaz(Stan, IR15, WartoscElementu, Rozkaz),
	sygnaly_rozkazu(Stan, Rozkaz, Sygnaly).
