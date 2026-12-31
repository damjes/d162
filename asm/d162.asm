#bankdef rom {
	bits = 16
	addr = 0o00_00_00
	size = 0o10_00_00
	outp = 0
}

#bankdef ram {
	bits = 16
	addr = 0o10_00_00
	size = 0o10_00_00
}

; rozkazy rzeczywiste
#subruledef opcode {
	mov   => 0o00`4 ; MOVe                 , S -> D
	add   => 0o01`4 ; ADD                  , D + S -> D
	sub   => 0o02`4 ; SUBtract             , D - S -> D
	adsz  => 0o03`4 ; ADd Skip if Zero     , D + S -> D, skip, jeśli wynik = 0
	and   => 0o04`4 ; AND                  , D ∧ S -> D
	or    => 0o05`4 ; OR                   , D ∨ S -> D
	xor   => 0o06`4 ; eXclusive OR         , D ⊕ S -> D
	rol   => 0o07`4 ; ROtate Left          , S[15] -> D[0], S[14:0] -> D[15:1]
	ror   => 0o10`4 ; ROtate Right         , S[0] -> D[15], S[15:1] -> D[14:0]
	swo   => 0o11`4 ; SWap Octets          , S[15:8] -> D[7:0], S[7:0] -> D[15:8]
	ska0  => 0o12`4 ; SKip if And 0        , skip jeśli D ∧ S = 0
	skeq  => 0o13`4 ; SKip if Equal        , skip jeśli D = S
	skanc => 0o14`4 ; SKip if Add No Carry , skip jeśli D + S nie daje przeniesienia
	sksnb => 0o15`4 ; SKip if Sub No Borrow, skip jeśli D - S nie daje pożyczki
	jal   => 0o16`4 ; Jump And Link        , S -> PC, PC -> D
}

#ruledef {
	{opcode: opcode} {src: operand}, {dst: operand} => {
		; s/d – źródło/cel, e – słowo dodatkowe, r – względne, v – wartość.
		se = (src >> 7) & 1 ; source extended
		de = (dst >> 7) & 1 ; destination extended
		sr = (src >> 6) & 1 ; source relative
		dr = (dst >> 6) & 1 ; destination relative

		; $ jest adresem rozkazu. Podstawą względną jest PC po pobraniu
		; danego słowa dodatkowego: $ + 2 dla źródła, $ + 2 + se dla celu.
		; W trybach niewzględnych sr lub dr = 0, więc wartości nie zmieniamy.
		sv = (src >> 8) - sr * ($ + 2)
		dv = (dst >> 8) - dr * ($ + 2 + se)

		; Słowo rozkazu, następnie ewentualne słowa źródła i celu.
		; 0`0 oznacza pusty ciąg bitów; nie emituje dodatkowego słowa.
		opcode @ src`6 @ dst`6 @ (se == 1 ? sv`16 : 0`0) @ (de == 1 ? dv`16 : 0`0)
	}

	; rozkazy wirtuälne; każdy rozwija się do jednego rozkazu ISA.
	; jmp #label skacze pod adres label; jmp @label pobiera adres skoku z pamięci.
	nop               => 0o00_00_00`16               ; No OPeration, mov r0, r0
	hlt               => 0o17_77_77`16               ; HaLT, jedyne poprawne kodowanie
	clr  {x: operand} => asm { mov  #0    , {x}    } ; CLeaR
	set  {x: operand} => asm { mov  #-1   , {x}    } ; SET
	inc  {x: operand} => asm { add  #1    , {x}    } ; INCrement
	dec  {x: operand} => asm { sub  #1    , {x}    } ; DECrement
	not  {x: operand} => asm { xor  #-1   , {x}    } ; NOT
	jmp  {x: operand} => asm { mov  {x}   , r0     } ; JuMP
	ret               => asm { mov  [sp++], r0     } ; RETurn
	push {x: operand} => asm { mov  {x}   , [--sp] } ; PUSH
	pop  {x: operand} => asm { mov  [sp++], {x}    } ; POP
	isz  {x: operand} => asm { adsz #1    , {x}    } ; Increment and Skip if Zero
	dsz  {x: operand} => asm { adsz #-1   , {x}    } ; Decrement and Skip if Zero
	skip              => asm { skeq r0    , r0     } ; SKIP
	jsr  {x: operand} => asm { jal  {x}   , [--sp] } ; Jump to SubRoutine
	sk0  {x: operand} => asm { skeq {x}   , #0     } ; SKip if Zero
}

#subruledef operand {
	; Operand zwykły (6 bitów): tryb[5:3] @ rejestr[2:0].
	{reg: reg}       => 0`3 @ reg
	[{reg: reg}]     => 1`3 @ reg
	[{reg: reg}++]   => 2`3 @ reg
	[--{reg: reg}]   => 3`3 @ reg
	[[{reg: reg}++]] => 6`3 @ reg
	#{const: const7} => 7`3 @ const

	; Operand rozszerzony
	; Ponieważ trafia w dwa miejsca, generujemy fikcyjne 24 bity:
	; imm[23:8] @ dodatkowe[7] @ względne[6] @ tryb[5:3] @ rejestr[2:0]
	; dodatkowe i względne to metadane, które nie są emitowane, tylko używane w asemblerze
	;                            imm    | add | rel | mod | reg
	[{reg: reg}+{imm: i16}]   => imm`16 @ 1`1 @ 0`1 @ 4`3 @ reg
	[[{reg: reg}+{imm: i16}]] => imm`16 @ 1`1 @ 0`1 @ 5`3 @ reg

	; Specjalne tryby r0 (pc): # – natychmiastowy, @ – względny,
	; [@] – względny pośredni, [] – absolutny.
	; ## wymusza słowo dodatkowe, pomijając generator stałych.
	;                imm    | add | rel | mod | reg
	#{imm: i16}   => imm`16 @ 1`1 @ 0`1 @ 2`3 @ 0`3
	##{imm: i16}  => imm`16 @ 1`1 @ 0`1 @ 2`3 @ 0`3
	@{imm: u16}   => imm`16 @ 1`1 @ 1`1 @ 4`3 @ 0`3
	[@{imm: u16}] => imm`16 @ 1`1 @ 1`1 @ 5`3 @ 0`3
	[{imm: u16}]  => imm`16 @ 1`1 @ 0`1 @ 6`3 @ 0`3
}

#subruledef reg {
	r0 => 0`3
	r1 => 1`3
	r2 => 2`3
	r3 => 3`3
	r4 => 4`3
	r5 => 5`3
	r6 => 6`3
	r7 => 7`3

	pc => 0`3
	sp => 7`3
}

#subruledef const7 {
	; Tryb 7: numer rejestru jest indeksem generatora stałych.
	; Porównanie 16-bitowe akceptuje m.in. #-1 i #0o17_77_77 jako tę samą stałą.
	; Niepasująca wartość przechodzi do dłuższej reguły #imm.
	{value: i16} => { $assert(value`16 == 0o00_00_00), 0`3 } ; 0x0000
	{value: i16} => { $assert(value`16 == 0o00_00_01), 1`3 } ; 0x0001
	{value: i16} => { $assert(value`16 == 0o00_03_77), 2`3 } ; 0x00FF
	{value: i16} => { $assert(value`16 == 0o10_00_00), 3`3 } ; 0x8000
	{value: i16} => { $assert(value`16 == 0o17_77_77), 4`3 } ; 0xFFFF
	{value: i16} => { $assert(value`16 == 0o17_77_76), 5`3 } ; 0xFFFE
	{value: i16} => { $assert(value`16 == 0o17_74_00), 6`3 } ; 0xFF00
	{value: i16} => { $assert(value`16 == 0o07_77_77), 7`3 } ; 0x7FFF
}

; Domyślny bank dla programu.
#bank rom

; Testy – poniższą część można usunąć w całości.

; Rozkazy i podstawowe tryby adresowania.
	nop
	hlt
	mov r2, r3
	mov [r1], [r2++]
	mov [--r1], [[r2++]]

; Generator stałych (po jednym słowie na rozkaz).
	mov #0, r1
	mov #1, r1
	mov #0o00_03_77, r1
	mov #0o10_00_00, r1
	mov #-1, r1
	mov #-2, r1
	mov #0o17_74_00, r1
	mov #0o07_77_77, r1

; Operandy ze słowami dodatkowymi.
	mov #0o01_10_64, r1
	mov #-0o01_10_64, [0o10_00_00]
	mov [r1+0o12], [[r2+0o24]]
	mov [pc+-1], r1

; Adresowanie względne źródła i celu.
	mov @end, @end
	mov [@end], [0o10_00_40]
	mov r2, @end
	mov #0o01_10_64, @end

; Rozkazy wirtuälne.
	clr @end
	set r1
	inc r1
	dec r1
	not r1
	jmp #0o01_10_64
	ret
	push @end
	pop @end
	push #end
	pop #end
	isz sp
	dsz r5
	skip
	jsr #0o01_10_64
	sk0 r1

; Wymuszenie słów dodatkowych.
	mov ##0, r1
	mov ##1, r1
	mov ##-1, r1
	mov ##0o01_10_64, r1
	mov #0, ##0
	mov ##1, ##-1
	mov ##0, @end

end:
	mov @end, [@end]
	hlt
