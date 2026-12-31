:- use_module(library(filesex), [make_directory_path/1]).

wyznacz_obraz(Nazwa, Predykat, Lista) :-
	wielkosc_obrazu(Nazwa, Wielkosc),
	wyznacz_obraz(Nazwa, Predykat, 0, Wielkosc, Lista).

wyznacz_obraz(_, _, N, M, []) :-
	N >= M.
wyznacz_obraz(Nazwa, Predykat, N, Max, [H | T]) :-
	N < Max,
	findall(W, call(Predykat, N, W), Wyniki),
	jedyny_wynik(Wyniki, Nazwa, N, H),
	plus(N, 1, NastepneN),
	wyznacz_obraz(Nazwa, Predykat, NastepneN, Max, T).

jedyny_wynik([W], _, _, W).
jedyny_wynik([], Nazwa, Adres, _) :-
	throw(error(brak_wyniku(Nazwa, Adres), _)).
jedyny_wynik([A, B | Reszta], Nazwa, Adres, _) :-
	throw(error(wiele_wynikow(Nazwa, Adres, [A, B | Reszta]), _)).

:- multifile prolog:message//1.

prolog:message(error(brak_wyniku(Nazwa, Adres), _)) -->
	['~w, adres ~d: brak wyniku'-[Nazwa, Adres]].
prolog:message(error(wiele_wynikow(Nazwa, Adres, Wyniki), _)) -->
	['~w, adres ~d: wiele wyników ~w'-[Nazwa, Adres, Wyniki]].

pisz_obraz(NazwaObrazu, NazwaFormatu) :-
	daj_predykat_obrazu(NazwaObrazu, Predykat),
	wyznacz_obraz(NazwaObrazu, Predykat, Lista),
	pisz(NazwaFormatu, Lista, Tekst),
	rozszerzenie(NazwaFormatu, Rozszerzenie),
	string_concat(NazwaObrazu, Rozszerzenie, NazwaPliku),
	sciezka_wyjscia(Katalog),
	directory_file_path(Katalog, NazwaPliku, Sciezka),
	make_directory_path(Katalog),
	setup_call_cleanup(
		open(Sciezka, write, Strumien, [encoding(utf8)]),
		format(Strumien, '~s', [Tekst]),
		close(Strumien)
	).

daj_predykat_obrazu(nextstate, nextstate).
daj_predykat_obrazu(control, control).
