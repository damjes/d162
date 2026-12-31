#!/usr/bin/gawk -f
# hex2oct.awk — konwertuje tabelę "outp | addr | data (base 16)" na
# format ósemkowy grupowany po 2 cyfry, oddzielony kropką środkową (·).
#
# Użycie:
#   ./hex2oct.awk < wejscie.txt
#   ./hex2oct.awk -v bits=8 < wejscie.txt
#
# Wejście (linie danych), np.:
#   0:0 | 0 | 6000 ; add r0, r0, r0
#
# Wyjście:
#   outp | address  | data (base 8)
#
#    0:0 | 00·00·00 | 06·00·00 ; add r0, r0, r0

BEGIN {
	FS = "|"
	if (bits == "") bits = 16

	digits = int((bits + 2) / 3)  # ceil(bits/3)
	if (digits % 2 == 1) digits++ # zaokrąglenie w górę do parzystej

	outp_w = length("outp")
	addr_w = length("address")
	data_w = length("data (base 8)")
	rows = 0
}

function trim(s) {
	gsub(/^[ \t]+|[ \t]+$/, "", s)
	return s
}

function hex_to_oct_grouped(hexstr, val, octstr, grouped, i) {
	val = strtonum("0x" trim(hexstr))
	octstr = sprintf("%0" digits "o", val)
	grouped = ""
	for (i = 1; i <= length(octstr); i += 2)
		grouped = grouped (i > 1 ? "·" : "") substr(octstr, i, 2)
	return grouped
}

# jedno pole może zawierać wiele słów szesnastkowych oddzielonych spacją,
# np. "6000 8001" — każde konwertowane osobno, wynik złączony spacją
function hex_words_to_oct(field, words, i, nw, result) {
	nw = split(trim(field), words, /[ \t]+/)
	result = ""
	for (i = 1; i <= nw; i++)
		result = result (i > 1 ? " " : "") hex_to_oct_grouped(words[i])
	return result
}

{
	line = trim($0)
	if (line == "" || line !~ /\|/) next
	if (tolower(line) ~ /outp/) next

	n = split(line, f, "|")
	if (n < 3) next

	rest = f[3]
	for (i = 4; i <= n; i++) rest = rest "|" f[i]

	semi_pos = index(rest, ";")
	comment = ""
	if (semi_pos > 0) {
		data_field = substr(rest, 1, semi_pos - 1)
		comment = trim(substr(rest, semi_pos + 1))
	} else {
		data_field = rest
	}

	rows++
	r_outp[rows] = trim(f[1])
	r_addr[rows] = hex_words_to_oct(f[2])
	r_data[rows] = hex_words_to_oct(data_field)
	r_comment[rows] = comment
	if (length(r_data[rows]) > data_w) data_w = length(r_data[rows])

	if (length(r_outp[rows]) > outp_w) outp_w = length(r_outp[rows])
	if (length(r_addr[rows]) > addr_w) addr_w = length(r_addr[rows])
}

END {
	if (rows == 0) {
		print "Brak wierszy danych do przetworzenia." > "/dev/stderr"
		exit 1
	}

	printf "%-" outp_w "s | %-" addr_w "s | data (base 8)\n", "outp", "address"
	print ""

	for (i = 1; i <= rows; i++) {
		if (r_comment[i] != "")
			line = sprintf("%" outp_w "s | %-" addr_w "s | %-" data_w "s ; %s", r_outp[i], r_addr[i], r_data[i], r_comment[i])
		else
			line = sprintf("%" outp_w "s | %-" addr_w "s | %s", r_outp[i], r_addr[i], r_data[i])
		print line
	}
}
