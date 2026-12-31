% stan(Stan, PoprzedniLubNumer, ElementDecyzyjny)
% sygnaly(Stan, WartoscElementuDecyzyjnego, Sygnaly)
% sygnaly_rozkazu(Stan, Rozkaz, Sygnaly)
% przejscie(Stan, IR15, WartoscElementu, COut, ZOut, IRQ, NastepnyStan)
% przejscie_rozkazu(Stan, Rozkaz, COut, ZOut, IRQ, NastepnyStan)

:- discontiguous stan/3, sygnaly/3, sygnaly_rozkazu/3, przejscie_rozkazu/6.

domyslny_stan(reset_0).
domyslny_nastepny_stan(reset_0).

stan(reset_0, 0, opkod).
sygnaly(reset_0, _, [rd_mem]).
przejscie_rozkazu(reset_0, _, _, _, _, reset_1).

stan(reset_1, reset_0, opkod).
sygnaly(reset_1, _, [rd_const(0)]).
przejscie_rozkazu(reset_1, _, _, _, _, reset_0).
