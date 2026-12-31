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
