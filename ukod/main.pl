:- [konsultuj].
:- initialization(main, main).

main :-
	format_wyjscia(Format),
	forall(daj_predykat_obrazu(Nazwa, _), pisz_obraz(Nazwa, Format)).
