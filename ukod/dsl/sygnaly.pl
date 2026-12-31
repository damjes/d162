% opcje(Bit, Nazwa, Warianty, SygnałyWyboruDowolnejOpcji)
% Sygnały wyboru dowolnej opcji – eg. jak wybieram jakiś rejestr, to będę czytał rejestry 

opcje(0, rd_reg, [0, 0, dst, src], [rd_reg]).
opcje(2, wr_reg, [0, 0, dst, src], [wr_reg]).
opcje(4, rd_const, [0, 0, dst, src], [rd_const]).
opcje(6, cin, [0, 1, msb, 0], []).
opcje(8, s, [ta, ts, ts_ror, ts_swo], []).
opcje(10, f, [
	d_minus_1,
	s_plus_0,
	d_plus_s,
	d_minus_s,
	rol,
	xor,
	or,
	and
	], []). % ALU ma dwa wyjścia, także ten

% sygnal(Bit, Nazwa).
sygnal(13, rd_reg).
sygnal(14, rd_alu).
sygnal(15, rd_const).
sygnal(16, rd_mem).

sygnal(17, wr_ta).
sygnal(18, wr_ts).
sygnal(19, wr_td).
sygnal(20, wr_ir).
sygnal(21, wr_reg).
sygnal(22, wr_mem).
