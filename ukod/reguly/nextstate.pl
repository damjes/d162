nextstate(WejscieBinarne, WyjscieBinarne) :-
	szerokosc_stanu(Szerokosc),
	maska_stanu(Maska),
	NumerStanu is WejscieBinarne /\ Maska,
	PozostaleBity is WejscieBinarne >> Szerokosc,
	WartoscElementuDecyzyjnego is PozostaleBity /\ 7,
	IR15 is (PozostaleBity >> 3) /\ 1,
	COut is (PozostaleBity >> 4) /\ 1,
	ZOut is (PozostaleBity >> 5) /\ 1,
	IRQ is (PozostaleBity >> 6) /\ 1,

	Wejscia = wejscia(IR15, WartoscElementuDecyzyjnego, COut, ZOut, IRQ),
	nastepny_stan_lub_domyslny(NumerStanu, Wejscia, NastepnyStan),
	numer_stanu(NastepnyStan, NastepnyNumer),
	stan(NastepnyStan, _, ElementDecyzyjny),
	element_decyzyjny(NumerElementuDecyzyjnego, ElementDecyzyjny),
	WyjscieBinarne is (NumerElementuDecyzyjnego << Szerokosc) \/ NastepnyNumer.

nastepny_stan_lub_domyslny(NumerStanu, wejscia(IR15, Wartosc, COut, ZOut, IRQ), NastepnyStan) :-
	numer_stanu(Stan, NumerStanu),
	przejscie(Stan, IR15, Wartosc, COut, ZOut, IRQ, NastepnyStan).

nastepny_stan_lub_domyslny(NumerStanu, _, NastepnyStan) :-
	\+ numer_stanu(_, NumerStanu),
	domyslny_nastepny_stan(NastepnyStan).

przejscie(Stan, IR15, WartoscElementu, COut, ZOut, IRQ, NastepnyStan) :-
	dekoduj_rozkaz(Stan, IR15, WartoscElementu, Rozkaz),
	przejscie_rozkazu(Stan, Rozkaz, COut, ZOut, IRQ, NastepnyStan).
