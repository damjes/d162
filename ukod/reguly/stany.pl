numer_stanu(Stan, Numer) :-
	stan(Stan, Numer, _),
	integer(Numer),
	maska_stanu(Maska),
	between(0, Maska, Numer).

numer_stanu(Stan, Numer) :-
	stan(Stan, Poprzedni, _),
	atom(Poprzedni),
	numer_stanu(Poprzedni, PoprzedniNumer),
	plus(PoprzedniNumer, 1, Numer),
	maska_stanu(Maska),
	between(0, Maska, Numer).
