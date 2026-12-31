dekoduj_rozkaz(Stan, IR15, WartoscElementu, Rozkaz) :-
	stan(Stan, _, opkod), % safecheck, czy na pewno decydujemy z rozkazu
	NumerRozkazu is (IR15 << 3) \/ WartoscElementu,
	rozkaz(NumerRozkazu, Rozkaz).
