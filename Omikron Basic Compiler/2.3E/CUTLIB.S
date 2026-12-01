; CUTLIB.PRG  -  the CUTLIB of OMIKRON.BASIC Compiler V2.3E
;
; Devpac source of the linker, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives CUTLIB.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o CUTLIB.PRG CUTLIB.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB (OMIKRON.BASLIB 2.0); from the OMIKRON.BASIC 2.2 disk.
;
; CUTLIB links the runtime library into a program the compiler wrote, keeping only the routines the program
; calls, so that it runs without loading the library.  It is a compiled Omikron BASIC program
; too, laid out as COMPILER.PRG is (its start-up loads BASLIB).
;
; Names, descriptions and variable names carried from the routines whose code matches in: 2.4E (21).

; Some of the compiled program's variables, as offsets from a6 (the variables are reached as d16(a6)).
i	equ	-$7ff8
piece	equ	-$7ff4
gemdos_mode	equ	-$7fe4
pos	equ	-$7fdc
word_index	equ	-$7fd4
gemdos_arg	equ	-$7fd0
file_handle	equ	-$7fcc
result	equ	-$7fc8
in_handle	equ	-$7fc4
length	equ	-$7fc0
written	equ	-$7fbc
fsel_result	equ	-$7fb8
prg_name	equ	-$7fb4
buffer	equ	-$7fb0
out_handle	equ	-$7fa4
tmp_str	equ	-$7f94
more_files_len	equ	-$7f7e			; LEN(more_files$), the rest of the comma list of programs
s_str	equ	-$7f70
lib_arr	equ	-$7f60
needed_arr	equ	-$7f5c
newpos_arr	equ	-$7f50

; The program header, written here: it marks the program as needing no relocation (the word $ffff at its
; end), which -Ftos does not write.
	dc.w	$601a
	dc.l	text_end-start,data_end-data_header,$0,$0,0,$0
	dc.w	$ffff

start:
	movea.l	$4(sp),a5
	lea	start(pc),a6
	movea.l	sp,a4
	lea	st_f7(pc),a3
	bsr.s	st_54
	subq.l	#1,a3
	move.b	#$5c,(a3)
	bsr.s	st_54
	subq.l	#2,a3
	move.w	#$433a,(a3)
st_1e:
	bsr.s	st_54
	addq.b	#1,(a3)
	cmpi.b	#$51,(a3)
	bne.s	st_1e
	move.w	#$2e2e,(a3)
	bsr.s	st_54
	move.w	#$413a,(a3)
	bsr.s	st_54
st_34:
	move.l	#$20200842,$f4(a6)
	dc.w	$a00a				; Line-A $a
	pea	st_e8(pc)
	move.w	#$9,-(sp)
	trap	#1				; GEMDOS Cconws
	subq.w	#8,(sp)
	trap	#1				; GEMDOS Cconws
	move.l	#$4cfff5,(sp)
	trap	#1
st_54:
	clr.w	-(sp)
	move.l	a3,-(sp)
	move.w	#$3d,-(sp)
	trap	#1				; GEMDOS Fopen
	addq.l	#8,sp
	move.l	d0,d7
	bpl.s	st_66
	rts
st_66:
	pea	(a6)
	moveq	#28,d6
	move.l	d6,-(sp)
	move.w	d7,-(sp)
	move.w	#$3f,-(sp)
	trap	#1				; GEMDOS Fread
	cmp.l	d6,d0
	bne.s	st_34
	movea.l	$2(a6),a1
	lea	$c(a5),a3
	move.l	a1,(a3)+
	adda.l	a6,a1
	movea.l	(a3),a0
	move.l	a1,(a3)+
	movea.l	a1,a2
	move.l	(a3)+,d0
	adda.l	d0,a2
	move.l	a2,(a3)
	adda.l	d0,a1
	adda.l	d0,a0
	lsr.l	#2,d0
	bcc.s	st_9a
	move.w	-(a0),-(a1)
st_9a:
	lsr.l	#1,d0
	bcc.s	st_a0
	move.l	-(a0),-(a1)
st_a0:
	lsr.l	#1,d0
	bcc.s	st_ae
	bra.s	st_aa
st_a6:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
st_aa:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
st_ae:
	dbra	d0,st_a6
	lea	st_c2(pc),a0
	movea.l	a2,a1
	moveq	#63,d0
st_ba:
	move.l	(a0)+,(a1)+
	dbra	d0,st_ba
	jmp	(a2)
st_c2:
	move.l	a6,$8(sp)
	move.l	$2(a6),$4(sp)
	trap	#1
	sub.l	$c(a5),d0
	bne.s	st_e4
	move.w	d7,-(sp)
	move.w	#$3e,-(sp)
	trap	#1				; GEMDOS Fclose
	tst.l	d0
	bmi.s	st_e4
	movea.l	a4,sp
	jmp	(a6)
st_e4:
	jmp	$34(a6)
st_e8:
	dc.b	$1b,'ECAN',$27,'T LOAD   '
st_f7:
	dc.b	'BASLIB',$00
text_end:


; The compiled program.  Its header: the lengths of its parts (code, line table, procedure table, relocation
; list, ..., block 9), then the flags word and the serial number of the compiler copy.
data_header:
	dc.l	code_end-code			; the code
	dc.l	line_table_end-line_table	; the line table
	dc.l	proc_table_end-proc_table	; the procedure table
	dc.l	relocations_end-relocations	; the relocation list (block 3)
	dc.l	$0
	dc.l	$0
	dc.l	$6c
	dc.l	$30
	dc.l	$18
	dc.l	block9_end-block9		; block 9
	dc.l	$2732				; the offset in the code after END
	dc.w	$0001,$0639			; flags; the serial number of the compiler copy

code:

line_0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$ea60,d0			; 60000-byte buffer
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	move.l	d0,buffer(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-1,d0
	move.l	d0,-$7f98(a6)			; force_pieces = -1: no -nnn option

line_4:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, GEMDOS 25 Dgetdrv
	addq.l	#2,sp
	move.l	d0,-$7ffc(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-$8000(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$8000(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$8000(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0				; GEMDOS 71 Dgetpath
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, GEMDOS 71 Dgetpath(buffer, 0)
	addq.l	#8,sp
	move.l	d0,result(a6)

line_5:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l000b8:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l00108
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,-$8000(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l000b8
.l00108:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_6:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d0				; $54(a5): 0 in a compiled program (seems)
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0, SEGPTR+$14: 0 when compiled
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7ff0(a6)

line_7:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7ff0(a6),d0
	tst.l	d0
	beq.w	after_command_line

line_8:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d0				; $80(a5): the basepage
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0, SEGPTR+$40: the basepage
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fec(a6)

line_9:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	move.l	-$7fec(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0, command tail at basepage+$80: length byte
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l001e2
.l00196:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fec(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	i(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l001e2:
	cmp.l	(sp),d0
	ble.w	.l00196
	addq.l	#4,sp

line_10:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_11:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Loop start of the option-stripping REPEAT over the trailing options (" -XYZ", " -nnn"),
; repeated until name$ no longer gets shorter.
;------------------------------------------------------------------------------
parse_name_options_loop:
	move.l	$6c(a5),$68(a5)

line_12:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	move.l	d0,length(a6)
	move.l	$6c(a5),$68(a5)

line_13:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_136-code).l

line_14:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_130-code).l

line_15:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	cmp.l	length(a6),d0
	bne.w	parse_name_options_loop
	move.l	$6c(a5),$68(a5)

line_16:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0, INSTR(name$, ",")
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	tst.l	d0
	beq.w	line_17
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f82(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_17:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_18:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	.l0036e
	move.l	d1,d0
.l0036e:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_19:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f72(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l003b6
	moveq	#0,d0
.l003b6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_20:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	tmp_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l003ea
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l003ea
	clr.w	d3
.l003ea:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l003f2
	move.w	d0,d3
.l003f2:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left, MID$(tmp$,2,1) = ":"?
	bne.w	line_25

line_21:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	tmp_str(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$7ffc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d0
	moveq	#-1,d1
	lea	tmp_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_22:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-$8000(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7ffc(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$8000(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$8000(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, GEMDOS 71 Dgetpath(buffer, drive+1)
	addq.l	#8,sp
	move.l	d0,result(a6)

line_23:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l004aa:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l004fa
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,-$8000(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l004aa
.l004fa:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_24:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_25:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	moveq	#1,d0
	lea	tmp_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_26
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	moveq	#1,d0
	lea	-$7f8e(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#2,d0
	moveq	#-1,d1
	lea	tmp_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_26:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	tmp_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_27:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Mouse on/off; the program to link is chosen from here on (also the entry when not compiled):
; fileselector path = dir$ + "*.PRG".
;------------------------------------------------------------------------------
after_command_line:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)

line_28:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	5,'*.PRG'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f88(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_29:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	tst.l	d0
	bne.w	.l00632
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f88(a6),a0
	lea	-$7f76(a6),a1
	jsr	$169c(a5)			; rt_fileselect: FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 = exit button (0 = Cancel)
	move.l	d0,fsel_result(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	bra.w	line_30
.l00632:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,fsel_result(a6)

line_30:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	cmp.l	fsel_result(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_31
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
	move.l	$6c(a5),$68(a5)

line_31:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	beq.w	line_38

line_32:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#4,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l006a8
	moveq	#0,d0
.l006a8:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_35

line_33:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f72(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_34:
	bra.w	line_37

line_35:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	47,$07,$1b,'l? Nur .PRG-Dateien k',$94,'nnen bearbeitet werden!'
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_36:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_37:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_38:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f88(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	-$7f88(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	.l007ba
	move.l	d1,d0
.l007ba:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_39:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f84(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	-$7f88(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_40:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,prg_name(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,-$7fa8(a6)
	move.l	$6c(a5),$68(a5)

line_41:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$809c,d0
	moveq	#1,d1
	move.l	#$30010,d2			; word array
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80a4,d0
	moveq	#1,d1
	move.l	#$20020,d2			; long array
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80a8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

line_42:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.req',$15
	lea	-$7f64(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	jsr	$16b8(a5)			; rt_bload: BLOAD name d0/d1, address d2: reads the whole file to the address, BLOAD at the array's address

line_43:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,i(a6)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	scan_req_loop_test

line_44:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	-$7f64(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_45				; $ffff ends a piece's list
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,-$7fe0(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	movea.l	-$7f58(a6),a2
	move.l	-$7fe0(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)

line_45:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)

;------------------------------------------------------------------------------
; FOR loop test of the BASLIB.REQ scan ($FFFF ends a piece's list).
;------------------------------------------------------------------------------
scan_req_loop_test:
	cmp.l	(sp),d0
	ble.w	line_44
	addq.l	#4,sp

line_46:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80a0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80ac,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80b0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

line_47:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	6,'baslib',$15
	lea	lib_arr(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	jsr	$16b8(a5)			; rt_bload: BLOAD name d0/d1, address d2: reads the whole file to the address

line_48:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.rel',$15
	lea	-$7f54(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2, skip the 14 header words
	jsr	$16b8(a5)			; rt_bload: BLOAD name d0/d1, address d2: reads the whole file to the address

line_49:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,i(a6)
	moveq	#13,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00a34
.l00a12:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	-$7f54(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)			; $140: the core piece
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00a34:
	cmp.l	(sp),d0
	ble.w	.l00a12
	addq.l	#4,sp

line_50:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(read_program_piece_table-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_51:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; WHILE more_files$ <> "": the next name of the comma list, trimmed; its needed-piece table is read too.
;------------------------------------------------------------------------------
extra_programs_loop:
	moveq	#0,d0
	move.w	more_files_len(a6),d0		; LEN(more_files$)
	tst.l	d0
	beq.w	line_55

line_52:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f82(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f82(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f82(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f82(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_53:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	-$7f76(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	-$7f78(a6),d0
	tst.l	d0
	beq.w	line_54
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(read_program_piece_table-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_54:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	extra_programs_loop

line_55:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$140,-(sp)			; piece $140 always
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_56:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,fsel_result(a6)
	move.l	-$7f98(a6),d0
	move.l	d0,-(sp)
	move.l	fsel_result(a6),d0
	bra.w	.l00b80
.l00b62:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),d0
	addq.l	#1,d0
	move.l	d0,fsel_result(a6)
.l00b80:
	cmp.l	(sp),d0
	ble.w	.l00b62
	addq.l	#4,sp

line_57:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	-$7f66(a6),d0
	tst.l	d0
	beq.w	line_60

line_58:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#3,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00c20
.l00bb4:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f6a(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	move.w	d1,d3
	move.l	d0,d2
	move.l	i(a6),d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l00bda
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l00bda
	clr.w	d3
.l00bda:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l00be2
	move.w	d0,d3
.l00be2:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l00c12
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l00c12:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00c20:
	cmp.l	(sp),d0
	ble.w	.l00bb4
	addq.l	#4,sp

line_59:
	bra.w	line_66

line_60:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#24,d0
	moveq	#10,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	20,'Hilfe: [HELP]-Taste!',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	$6c(a5),$68(a5)

line_61:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#21,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	$6c(a5),$68(a5)

line_62:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Unterbrechen mit Ctrl-C erlaubt   (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$141,-(sp)			; piece $141: Ctrl-C break
	jsr	(ask_option_question-code).l	; $141: Ctrl-C allowed
	lea	$a(sp),sp

line_63:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Zeicheneingabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$142,-(sp)			; piece $142: character input
	jsr	(ask_option_question-code).l	; $142: OMIKRON character input
	lea	$a(sp),sp

line_64:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Zeichenausgabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$143,-(sp)			; piece $143: character output
	jsr	(ask_option_question-code).l	; $143: OMIKRON character output
	lea	$a(sp),sp

line_65:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_66:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#16,d0
	move.l	d0,-(sp)
	movea.l	lib_arr(a6),a0
	move.w	$2(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	lsl.l	d0,d1
	move.l	d1,-(sp)
	movea.l	lib_arr(a6),a0
	move.w	$4(a0),d0
	ext.l	d0
	move.l	d0,d2
	move.l	(sp)+,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7fa0(a6)			; long at lib byte 2: text size
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,-$7fd8(a6)

line_67:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,word_index(a6)
	move.l	-$7fa0(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00db0
	divs.w	d1,d0
	bvs.s	.l00db0
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00db8
.l00db0:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00db8:
	move.l	d0,-(sp)
	move.l	word_index(a6),d0
	bra.w	build_newpos_loop_test

line_68:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fd8(a6),d0
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	needed_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f54(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	#$fff,d0			; piece number of the word
	and.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_69
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,-$7fd8(a6)

line_69:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	word_index(a6),d0
	addq.l	#1,d0
	move.l	d0,word_index(a6)

;------------------------------------------------------------------------------
; FOR loop test of the new-position table (newpos%()).
;------------------------------------------------------------------------------
build_newpos_loop_test:
	cmp.l	(sp),d0
	ble.w	line_68
	addq.l	#4,sp

line_70:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,word_index(a6)
	move.l	-$7fa0(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00e58
	divs.w	d1,d0
	bvs.s	.l00e58
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00e60
.l00e58:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00e60:
	move.l	d0,-(sp)
	move.l	word_index(a6),d0
	bra.w	relocate_loop_test

line_71:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	line_92				; same new position: the word is dropped

line_72:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	-$7f54(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_89				; bit 15: pc-relative

line_73:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0
	subq.l	#6,d0				; $6xxx = Bcc/BRA/BSR
	bne.w	line_84				; opcode >> 12 = 6: Bcc/BRA/BSR

line_74:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,result(a6)

line_75:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	result(a6)
	bne.w	line_76				; 8-bit displacement 0: a word displacement follows
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(B16-code).l

line_76:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#127,d0
	cmp.l	result(a6),d0
	bge.w	line_77
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	subi.l	#$100,result(a6)		; sign-extend the byte

line_77:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	result(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00f66
	divs.w	d1,d0
	bvs.s	.l00f66
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00f6e
.l00f66:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00f6e:
	move.l	d0,d1
	move.l	word_index(a6),d0
	addq.l	#1,d0
	add.l	d1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	move.l	d0,-$7fac(a6)

line_78:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	-$7fac(a6)
	bne.w	line_81

line_79:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)			; $4e71 = nop

line_80:
	bra.w	line_83

line_81:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	moveq	#-1,d1
	addq.b	#1,d1
	and.l	d0,d1				; keep the opcode byte ($ff00)
	move.l	-$7fac(a6),d2
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)

line_82:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_83:
	bra.w	line_88

line_84:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; B16: pc-relative instruction with a word displacement after the opcode.
; (described from 2.4E)
;------------------------------------------------------------------------------
B16:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,word_index(a6)		; the displacement word

line_86:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,result(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	result(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l010b0
	divs.w	d1,d0
	bvs.s	.l010b0
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l010b8
.l010b0:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l010b8:
	add.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)

line_87:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_88:
	bra.w	line_91

;------------------------------------------------------------------------------
; Not pc-relative: copy the word to its new place.
;------------------------------------------------------------------------------
line_89:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)

line_90:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_91:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_92:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	word_index(a6),d0
	addq.l	#1,d0
	move.l	d0,word_index(a6)

;------------------------------------------------------------------------------
; FOR loop test of the compaction / relocation loop.
;------------------------------------------------------------------------------
relocate_loop_test:
	cmp.l	(sp),d0
	ble.w	line_71
	addq.l	#4,sp

;------------------------------------------------------------------------------
; new size (in bytes, with the header) = kept * 2.
;------------------------------------------------------------------------------
line_93:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fd8(a6),d0
	add.l	d0,d0
	move.l	d0,length(a6)

;------------------------------------------------------------------------------
; Seems to remove a $1380-byte block (pointed to by the word at byte $22) when one of the first 17 words was dropped: the rest moves down $9c0 words.
;------------------------------------------------------------------------------
line_94:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	newpos_arr(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	line_98				; newpos(17) = 16: one of the first words dropped

line_95:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l0119c
	divs.w	d1,d0
	bvs.s	.l0119c
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l011a4
.l0119c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l011a4:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-$7fe8(a6)

line_96:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe8(a6),d0
	move.l	d0,i(a6)
	move.l	-$7fd8(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l01206
.l011d0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	i(a6),d0
	dc.w	$d0bc,$0000,$09c0		; add.l	#$9c0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_arr(a6),a2
	move.l	i(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l01206:
	cmp.l	(sp),d0
	ble.w	.l011d0
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	subi.l	#$1380,length(a6)		; $1380 bytes fewer

line_97:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Write the new text size into the library header (long at byte 2).
;------------------------------------------------------------------------------
line_98:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	swap	d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$2(a0)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$4(a0)

;------------------------------------------------------------------------------
; Open name.prg (read) and create name.tmp.
;------------------------------------------------------------------------------
line_99:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	in_handle(a6),-(sp)
	move.l	#$0,-(sp)			; mode 0: read
	move.l	prg_name(a6),-(sp)
	jsr	(gemdos_fopen-code).l
	addq.l	#8,sp
	move.l	(sp)+,in_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	out_handle(a6),-(sp)
	move.l	-$7fa8(a6),-(sp)
	jsr	(gemdos_fcreate-code).l
	addq.l	#4,sp
	move.l	(sp)+,out_handle(a6)

;------------------------------------------------------------------------------
; Read the program header ($1c bytes) and skip its text segment (the loader).
;------------------------------------------------------------------------------
line_100:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)			; $1c: the program header
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$1,-(sp)			; mode 1: from the current position
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp

;------------------------------------------------------------------------------
; The library header gets the program's data size (long at byte 6 of the program header).
;------------------------------------------------------------------------------
line_101:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$6(a0)			; program's data size (high word)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$8(a0)

;------------------------------------------------------------------------------
; Write the cut library (header + text) to name.tmp.
;------------------------------------------------------------------------------
line_102:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_arr(a6),a0
	move.l	a0,d1
	movea.l	d1,a0
	move.l	(a0),d1
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	length(a6),-(sp)
	move.l	out_handle(a6),-(sp)
	jsr	(gemdos_fwrite-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp

line_103:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Copy the rest of name.prg (data, symbols, relocation) in 60000-byte blocks; a short write: close all, ERROR 61.
;------------------------------------------------------------------------------
line_104:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$ea60,length(a6)		; block of 60000 bytes
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	length(a6),-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp

line_105:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),written(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	written(a6),-(sp)
	move.l	out_handle(a6),-(sp)
	jsr	(gemdos_fwrite-code).l
	addq.l	#4,sp
	move.l	(sp)+,written(a6)
	addq.l	#4,sp

line_106:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),d0
	cmp.l	written(a6),d0
	beq.w	line_107
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(close_all_files-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#61,d0				; ERROR 61: not everything was written
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends

line_107:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	length(a6)
	bne.w	line_104

;------------------------------------------------------------------------------
; Close both files.
;------------------------------------------------------------------------------
line_108:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,in_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	out_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,out_handle(a6)

;------------------------------------------------------------------------------
; Fdelete name.prg (GEMDOS 65); on -36 (access denied) close handles 6..32 and try again.
;------------------------------------------------------------------------------
line_109:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_name(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0				; GEMDOS 65 Fdelete
	move.w	d0,-(sp)			; GEMDOS 65 Fdelete
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	d0,result(a6)

line_110:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-36,d0				; -36: access denied
	cmp.l	result(a6),d0
	bne.w	check_delete_result

line_111:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#6,d0
	move.l	d0,i(a6)
	moveq	#32,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l01440
.l0141e:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0				; GEMDOS 62 Fclose(i)
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l01440:
	cmp.l	(sp),d0
	ble.w	.l0141e
	addq.l	#4,sp

line_112:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_name(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	d0,result(a6)

line_113:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Checks the result of Fdelete (check_gemdos_error), before NAME name.tmp AS name.prg and END.
;------------------------------------------------------------------------------
check_delete_result:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	result(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp

;------------------------------------------------------------------------------
; NAME name.tmp AS name.prg; END.
;------------------------------------------------------------------------------
line_114:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	movem.l	(sp)+,d2-d3
	jsr	$17b4(a5)			; rt_name_as: NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names -> ERROR 5, failure -> TOS error, NAME .tmp AS .prg
	move.l	$6c(a5),$68(a5)

line_115:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_116:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

read_program_piece_table_restore:
	lea	-$7f6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; PROCEDURE read_program_piece_table(s$): s$ (the program's name; ".PRG" added when it has no extension) is opened,
; its header and text skipped, $30 bytes of its data read and the parts they name skipped, then the 40-byte table (its size at +$24)
; of needed pieces read: each set bit i (0..$13f) marks piece i (mark_piece_needed). No table: 'Library-Tabelle fehlt', a key, END.
; (described from 2.4E)
;------------------------------------------------------------------------------
read_program_piece_table:
	lea	$4(sp),a1
	lea	s_str(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	read_program_piece_table_restore(pc)
	move.l	$6c(a5),$68(a5)

line_117:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14e0(a5)			; rt_mirror: MIRROR$: new temporary = the string d0/d1 reversed
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	.l01570
	move.l	d1,d0
.l01570:
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_118:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d4
	move.w	-$7f6c(a6),d4
	sub.l	pos(a6),d4
	addq.l	#2,d4
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'.'
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0, a '.' in the file-name part?
	tst.l	d0
	bne.w	line_119
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_119:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#0,d0
	move.w	-$7f6c(a6),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l0161e
.l015ec:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	s_str(a6),a2
	move.l	i(a6),d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	move.b	d0,(a0)				; copy the name to the buffer as a C string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l0161e:
	cmp.l	(sp),d0
	ble.w	.l015ec
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)

line_120:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	in_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	buffer(a6),-(sp)
	jsr	(gemdos_fopen-code).l
	addq.l	#8,sp
	move.l	(sp)+,in_handle(a6)

line_121:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp

line_122:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$1,-(sp)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp

line_123:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$30,-(sp)			; $30 bytes of the data segment
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp

line_124:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$1,-(sp)
	move.l	buffer(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	buffer(a6),d2
	addq.l	#8,d2
	movea.l	d2,a0
	move.l	(a0),d2
	move.l	buffer(a6),d3
	addq.l	#4,d3
	movea.l	d3,a0
	move.l	(a0),d3
	move.l	buffer(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d3,d0				; skip the sizes named in those $30 bytes
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp

line_125:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0, +$24: the size of the piece table
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,length(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	length(a6),-(sp)
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	in_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,in_handle(a6)

line_126:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#40,d0				; 40 bytes = 320 bits (pieces 0..$13f)
	cmp.l	length(a6),d0
	beq.w	line_127
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	5,$07,$1b,'l? '
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	24,': Library-Tabelle fehlt.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_127:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,fsel_result(a6)
	move.l	#$13f,d0
	move.l	d0,-(sp)
	move.l	fsel_result(a6),d0
	bra.w	.l01820
.l017d2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	move.l	fsel_result(a6),d0
	lsr.l	d1,d0
	add.l	buffer(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	fsel_result(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0				; bit i of the table
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l01812
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01812:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),d0
	addq.l	#1,d0
	move.l	d0,fsel_result(a6)
.l01820:
	cmp.l	(sp),d0
	ble.w	.l017d2
	addq.l	#4,sp

line_128:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_129:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_130:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01846
	moveq	#0,d0
.l01846:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01858
	move.w	d0,d3
.l01858:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_134

line_131:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01882
	moveq	#0,d0
.l01882:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$154c(a5)			; rt_val: VAL of the string d0/d1: out d0/d1/d4 = double, VAL(RIGHT$(name$,3))
	jsr	$1394(a5)			; rt_double_to_long: double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
	move.l	d0,-$8000(a6)
	move.l	$6c(a5),$68(a5)

line_132:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$8000(a6),d0
	tst.l	d0
	beq.w	line_133
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$8000(a6),-$7f98(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f72(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_133:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_134:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_135:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_136:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01920
	moveq	#0,d0
.l01920:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01932
	move.w	d0,d3
.l01932:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_143

line_137:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l0196a
	moveq	#0,d0
.l0196a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01978
	move.w	d4,d1
.l01978:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_138
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)

line_138:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l019b6
	moveq	#0,d0
.l019b6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l019c4
	move.w	d4,d1
.l019c4:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_139
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)

line_139:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a02
	moveq	#0,d0
.l01a02:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01a10
	move.w	d4,d1
.l01a10:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_140
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)

line_140:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	-$7f76(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a40
	moveq	#0,d0
.l01a40:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f6a(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f72(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_141:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_142:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_143:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; NIX: return (not a valid option).
; (described from 2.4E)
;------------------------------------------------------------------------------
NIX:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_145:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fn_trim_restore:
	lea	$10(sp),a1
	lea	s_str(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; FUNCTION trim$(s$): s$ without leading and trailing spaces and tabs (d0/d1).
;------------------------------------------------------------------------------
fn_trim:
	lea	$4(sp),a1
	lea	s_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	fn_trim_restore(pc)
	move.l	$6c(a5),$68(a5)

line_146:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01af0:
	moveq	#1,d1
	lea	s_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b00
	moveq	#0,d0
.l01b00:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,' '
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	lea	s_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b28
	moveq	#0,d0
.l01b28:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,$09
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_147
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f6c(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l01af0

line_147:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01b82:
	moveq	#1,d1
	moveq	#1,d0
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,' '
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	moveq	#1,d0
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,$09
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_148
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#2,d0
	moveq	#-1,d1
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l01b82

line_148:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_149:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

ask_option_question_restore:
	lea	-$7f6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE ask_option_question(piece, prompt$): when the piece is not needed yet, asks the J/N question (see SELECT);
; HELP (scan code $62) shows HELP1..3 for piece $141..$143.
; (described from 2.4E)
;------------------------------------------------------------------------------
ask_option_question:
	lea	$4(sp),a1
	lea	piece(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	s_str(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	ask_option_question_restore(pc)
	move.l	$6c(a5),$68(a5)

line_150:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	needed_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_158

line_151:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; SELECT: print the question, INPUT USING one character (J/N, HELP allowed); HELP: show that question's help page and ask again; J: mark the piece needed.
; (described from 2.4E)
;------------------------------------------------------------------------------
SELECT:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#10,d0
	jsr	$1560(a5)			; rt_tab: TAB(n) in a PRINT: moves to / outputs spaces up to column d0 of the current output
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,$1b,'e',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#63,d0
	jsr	$141c(a5)			; rt_print_char: PRINT of the single character d0 on the current output
	moveq	#32,d0
	jsr	$141c(a5)			; rt_print_char: PRINT of the single character d0 on the current output
	lea	tmp_str(a6),a2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	7,'U+J+Nsb'
	moveq	#1,d2
	moveq	#95,d3
	moveq	#0,d4
	jsr	$149c(a5)			; rt_input_using: INPUT USING: edits the string variable a2 with mask d0/d1, max length d2, cursor/start d3/d4; out d0 = exit code, d4 = cursor
	move.l	d0,-$7f9c(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator

line_153:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#16,d0
	move.l	-$7f9c(a6),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	moveq	#98,d1				; scan code $62: HELP key
	sub.l	d1,d0
	bne.w	line_154
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(save_screen_and_clear-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d5
	dc.w	$9abc,$0000,$0140		; sub.l	#$140,d5
	subq.l	#1,d5
	bne.s	.l01d1a
	jsr	(HELP1-code).l
	bra.s	.l01d24
.l01d1a:
	subq.l	#1,d5
	bne.s	.l01d26
	jsr	(HELP2-code).l
.l01d24:
	bra.s	.l01d30
.l01d26:
	subq.l	#1,d5
	bne.s	.l01d30
	jsr	(HELP3-code).l
.l01d30:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(wait_key_restore_screen-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l

line_154:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	tmp_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	sne	d1
	move.l	d1,-(sp)
	lea	tmp_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'N'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	sne	d0
	move.l	(sp)+,d1
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_155
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l
	move.l	$6c(a5),$68(a5)

line_155:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	tmp_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_156
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)

line_156:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_157:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_158:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_159:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Saves the screen (640x400, BITBLT from logbase $44e) into the buffer, saves the cursor (ESC j), clears the screen (ESC E), cursor on.
; (described from 2.4E)
;------------------------------------------------------------------------------
save_screen_and_clear:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,d2
	swap	d2
	moveq	#0,d0
	move.w	d0,d2
	move.l	#$280,d0
	move.w	d0,d3
	swap	d3
	move.l	#$190,d0
	move.w	d0,d3
	movea.l	$44e.l,a0			; $44e: logbase (screen address)
	move.l	buffer(a6),d0
	movea.l	d0,a1
	moveq	#0,d4
	move.l	d3,d5
	moveq	#3,d0
	jsr	$13bc(a5)			; rt_bitblt_screen_to_mem: BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	6,$1b,'j',$1b,'E',$1b,'e',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_160:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Waits for a key (into tmp$), cursor off and restored (ESC f, ESC k), and copies the buffer back to the screen (BITBLT).
; (described from 2.4E)
;------------------------------------------------------------------------------
wait_key_restore_screen:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	tmp_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,$1b,'f',$1b,'k',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	movea.l	d0,a0
	moveq	#0,d2
	move.l	$2(a0),d3
	moveq	#0,d0
	move.w	d0,d4
	swap	d4
	moveq	#0,d0
	move.w	d0,d4
	move.l	#$280,d0
	move.w	d0,d5
	swap	d5
	move.l	#$190,d0
	move.w	d0,d5
	movea.l	$44e.l,a1
	moveq	#3,d0
	jsr	$13c0(a5)			; rt_bitblt_mem_to_screen: BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when on
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_161:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP1: help for the Ctrl-C question (piece $141).
; (described from 2.4E)
;------------------------------------------------------------------------------
HELP1:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	64,'Wollen Sie es in Ihrem Programm erlauben, da',$9e,' man mit [CTRL]-[C]',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_163:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	66,'das gesamte Programm unterbrechen kann? Wenn ja, so geben Sie hier',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_164:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,$27,'J',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_165:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	53,'P.S.: Im Batch-Betrieb kann man diese Fragen umgehen:'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_166:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	19,'CUTLIB GEMDEMO -NJJ'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_167:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_168:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP3: help for the character output question (piece $143).
; (described from 2.4E)
;------------------------------------------------------------------------------
HELP3:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeichenausgabe'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_170:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_171:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	66,'Die zus',$84,'tzlichen Features sind z.B. das Setzen von Rahmen; Zeichen',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_172:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'einf',$81,'gen/l',$94,'schen; das Verbinden von Zeilen im SCREEN 0; die Abfrage von'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_173:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	30,'CSRLIN und POS(0); HCOPY TEXT.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_174:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_175:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP2: help for the character input question (piece $142).
; (described from 2.4E)
;------------------------------------------------------------------------------
HELP2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeicheneingabe'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_177:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_178:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	68,'Die zus',$84,'tzlichen Features sind z.B. ON HELP GOSUB; OPEN ',$27,'K',$27,'; CTRL-C;',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_179:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	54,'L',$94,'schen des Buffers mit [Alternate]-[Control]; KEY n=.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_180:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_181:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

check_gemdos_error_restore:
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE check_gemdos_error(code): a negative GEMDOS result closes the files and raises ERROR 57 - code*256 (the TOS error in the high byte).
; (described from 2.4E)
; Parameters (from the stack): piece
; The variables' values before the call are restored on return (check_gemdos_error_restore).
;------------------------------------------------------------------------------
check_gemdos_error:
	lea	$4(sp),a1
	lea	piece(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	check_gemdos_error_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	piece(a6)
	bge.w	.l022aa
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(close_all_files-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d1
	lsl.l	#8,d1				; ERROR 57 + TOS error * 256
	moveq	#57,d0				; ERROR 57 with the TOS code in the upper byte
	sub.l	d1,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l022aa:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_182:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fcreate_restore:
	lea	$14(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,gemdos_arg(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fcreate(name_addr, VAR handle): Fcreate (GEMDOS 60) with attribute 0; checks the result.
; (described from 2.4E)
; Parameters (from the stack): gemdos_arg, file_handle
; The variables' values before the call are restored on return (gemdos_fcreate_restore).
;------------------------------------------------------------------------------
gemdos_fcreate:
	lea	$4(sp),a1
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fcreate_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#60,d0				; GEMDOS 60 Fcreate
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,file_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	file_handle(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_183:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fopen_restore:
	lea	$1c(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,gemdos_mode(a6)
	move.l	(sp)+,gemdos_arg(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fopen(name_addr, mode, VAR handle): Fopen (GEMDOS 61); checks the result.
; (described from 2.4E)
; Parameters (from the stack): gemdos_arg, gemdos_mode, file_handle
; The variables' values before the call are restored on return (gemdos_fopen_restore).
;------------------------------------------------------------------------------
gemdos_fopen:
	lea	$4(sp),a1
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	gemdos_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fopen_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	gemdos_mode(a6),d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#61,d0				; GEMDOS 61 Fopen
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,file_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	file_handle(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_184:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fseek_restore:
	move.l	(sp)+,gemdos_mode(a6)
	lea	$14(sp),a1
	lea	pos(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,file_handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fseek(offset, handle, mode): Fseek (GEMDOS 66); checks the result.
; (described from 2.4E)
; Parameters (from the stack): file_handle, pos, gemdos_mode
; The variables' values before the call are restored on return (gemdos_fseek_restore).
;------------------------------------------------------------------------------
gemdos_fseek:
	lea	$4(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	gemdos_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fseek_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	gemdos_mode(a6),d0
	move.w	d0,-(sp)
	move.l	file_handle(a6),d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#66,d0				; GEMDOS 66 Fseek
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$a(sp),sp
	move.l	d0,pos(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_185:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fread_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,file_handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fread(handle, VAR count, buffer): Fread (GEMDOS 63); count = the bytes read; checks the result.
; (described from 2.4E)
; Parameters (from the stack): file_handle, gemdos_arg, pos
; The variables' values before the call are restored on return (gemdos_fread_restore).
;------------------------------------------------------------------------------
gemdos_fread:
	lea	$4(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fread_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	file_handle(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0				; GEMDOS 63 Fread
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,gemdos_arg(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	gemdos_arg(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_186:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fwrite_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,file_handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fwrite(handle, VAR count, buffer): Fwrite (GEMDOS 64); count = the bytes written; checks the result.
; (described from 2.4E)
; Parameters (from the stack): file_handle, gemdos_arg, pos
; The variables' values before the call are restored on return (gemdos_fwrite_restore).
;------------------------------------------------------------------------------
gemdos_fwrite:
	lea	$4(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	gemdos_arg(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fwrite_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	gemdos_arg(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	file_handle(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0				; GEMDOS 64 Fwrite
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,gemdos_arg(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	gemdos_arg(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_187:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

gemdos_fclose_restore:
	lea	$c(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fclose(VAR handle): Fclose (GEMDOS 62), checks the result, handle = 0.
; (described from 2.4E)
; Parameters (from the stack): file_handle
; The variables' values before the call are restored on return (gemdos_fclose_restore).
;------------------------------------------------------------------------------
gemdos_fclose:
	lea	$4(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fclose_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	gemdos_fclose_body

gemdos_fclose_body_restore:
	move.l	(sp)+,result(a6)
	rts

;------------------------------------------------------------------------------
; Body of gemdos_fclose with LOCAL result: Fclose (GEMDOS 62), checked; file_handle = 0.
; LOCAL: result
; The variables' values before the call are restored on return (gemdos_fclose_body_restore).
;------------------------------------------------------------------------------
gemdos_fclose_body:
	move.l	result(a6),-(sp)
	pea	gemdos_fclose_body_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	file_handle(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0				; GEMDOS 62 Fclose
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	move.l	d0,result(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	result(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,file_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_188:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

close_if_open_restore:
	lea	$c(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE close_if_open(VAR handle): when handle <> 0, Fclose without checking, handle = 0.
; (described from 2.4E)
; Parameters (from the stack): file_handle
; The variables' values before the call are restored on return (close_if_open_restore).
;------------------------------------------------------------------------------
close_if_open:
	lea	$4(sp),a1
	lea	file_handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	close_if_open_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	file_handle(a6),d0
	tst.l	d0
	beq.w	.l025f6
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	file_handle(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,file_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l025f6:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_189:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Closes the input (.prg) and output (.tmp) files if open (used before an error).
; (described from 2.4E)
;------------------------------------------------------------------------------
close_all_files:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	in_handle(a6),-(sp)
	jsr	(close_if_open-code).l
	move.l	(sp)+,in_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	out_handle(a6),-(sp)
	jsr	(close_if_open-code).l
	move.l	(sp)+,out_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_190:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

mark_piece_needed_restore:
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE mark_piece_needed(n): recursive; when piece n is not needed yet, marks it and every piece in its BASLIB.REQ list
; (req%(req_start%(n)) .. req%(req_start%(n+1)-2)).
; (described from 2.4E)
; Parameters (from the stack): piece
; The variables' values before the call are restored on return (mark_piece_needed_restore).
;------------------------------------------------------------------------------
mark_piece_needed:
	lea	$4(sp),a1
	lea	piece(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	mark_piece_needed_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	mark_piece_needed_body

mark_piece_needed_body_restore:
	move.l	(sp)+,i(a6)
	rts

;------------------------------------------------------------------------------
; Body of mark_piece_needed with LOCAL i (the index into req%()).
; LOCAL: i
; The variables' values before the call are restored on return (mark_piece_needed_body_restore).
;------------------------------------------------------------------------------
mark_piece_needed_body:
	move.l	i(a6),-(sp)
	pea	mark_piece_needed_body_restore(pc)

line_191:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	needed_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_197

line_192:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	needed_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0				; needed%(n) = 1
	move.l	d0,(a2)

line_193:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	-$7f58(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,i(a6)
	movea.l	-$7f58(a6),a2
	move.l	piece(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0				; the list ends before the $ffff
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	mark_requirements_loop_test

line_194:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	needed_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f64(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_195
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	-$7f64(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_195:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)

;------------------------------------------------------------------------------
; FOR loop test over piece n's requirement list.
;------------------------------------------------------------------------------
mark_requirements_loop_test:
	cmp.l	(sp),d0
	ble.w	line_194
	addq.l	#4,sp

line_196:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_197:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

;------------------------------------------------------------------------------
; End of the program.
;------------------------------------------------------------------------------
line_ffff:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
	dc.w	$00ff
	dc.w	$ffff
	moveq	#4,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends
code_end:

; The line table: each line number and its offset in the code.
line_table:
	dc.w	$0000
	dc.l	line_0-code
	dc.w	$0001
	dc.l	line_0-code
	dc.w	$0002
	dc.l	line_2-code
	dc.w	$0003
	dc.l	line_2-code
	dc.w	$0004
	dc.l	line_4-code
	dc.w	$0005
	dc.l	line_5-code
	dc.w	$0006
	dc.l	line_6-code
	dc.w	$0007
	dc.l	line_7-code
	dc.w	$0008
	dc.l	line_8-code
	dc.w	$0009
	dc.l	line_9-code
	dc.w	$000a
	dc.l	line_10-code
	dc.w	$000b
	dc.l	line_11-code
	dc.w	$000c
	dc.l	line_12-code
	dc.w	$000d
	dc.l	line_13-code
	dc.w	$000e
	dc.l	line_14-code
	dc.w	$000f
	dc.l	line_15-code
	dc.w	$0010
	dc.l	line_16-code
	dc.w	$0011
	dc.l	line_17-code
	dc.w	$0012
	dc.l	line_18-code
	dc.w	$0013
	dc.l	line_19-code
	dc.w	$0014
	dc.l	line_20-code
	dc.w	$0015
	dc.l	line_21-code
	dc.w	$0016
	dc.l	line_22-code
	dc.w	$0017
	dc.l	line_23-code
	dc.w	$0018
	dc.l	line_24-code
	dc.w	$0019
	dc.l	line_25-code
	dc.w	$001a
	dc.l	line_26-code
	dc.w	$001b
	dc.l	line_27-code
	dc.w	$001c
	dc.l	line_28-code
	dc.w	$001d
	dc.l	line_29-code
	dc.w	$001e
	dc.l	line_30-code
	dc.w	$001f
	dc.l	line_31-code
	dc.w	$0020
	dc.l	line_32-code
	dc.w	$0021
	dc.l	line_33-code
	dc.w	$0022
	dc.l	line_34-code
	dc.w	$0023
	dc.l	line_35-code
	dc.w	$0024
	dc.l	line_36-code
	dc.w	$0025
	dc.l	line_37-code
	dc.w	$0026
	dc.l	line_38-code
	dc.w	$0027
	dc.l	line_39-code
	dc.w	$0028
	dc.l	line_40-code
	dc.w	$0029
	dc.l	line_41-code
	dc.w	$002a
	dc.l	line_42-code
	dc.w	$002b
	dc.l	line_43-code
	dc.w	$002c
	dc.l	line_44-code
	dc.w	$002d
	dc.l	line_45-code
	dc.w	$002e
	dc.l	line_46-code
	dc.w	$002f
	dc.l	line_47-code
	dc.w	$0030
	dc.l	line_48-code
	dc.w	$0031
	dc.l	line_49-code
	dc.w	$0032
	dc.l	line_50-code
	dc.w	$0033
	dc.l	line_51-code
	dc.w	$0034
	dc.l	line_52-code
	dc.w	$0035
	dc.l	line_53-code
	dc.w	$0036
	dc.l	line_54-code
	dc.w	$0037
	dc.l	line_55-code
	dc.w	$0038
	dc.l	line_56-code
	dc.w	$0039
	dc.l	line_57-code
	dc.w	$003a
	dc.l	line_58-code
	dc.w	$003b
	dc.l	line_59-code
	dc.w	$003c
	dc.l	line_60-code
	dc.w	$003d
	dc.l	line_61-code
	dc.w	$003e
	dc.l	line_62-code
	dc.w	$003f
	dc.l	line_63-code
	dc.w	$0040
	dc.l	line_64-code
	dc.w	$0041
	dc.l	line_65-code
	dc.w	$0042
	dc.l	line_66-code
	dc.w	$0043
	dc.l	line_67-code
	dc.w	$0044
	dc.l	line_68-code
	dc.w	$0045
	dc.l	line_69-code
	dc.w	$0046
	dc.l	line_70-code
	dc.w	$0047
	dc.l	line_71-code
	dc.w	$0048
	dc.l	line_72-code
	dc.w	$0049
	dc.l	line_73-code
	dc.w	$004a
	dc.l	line_74-code
	dc.w	$004b
	dc.l	line_75-code
	dc.w	$004c
	dc.l	line_76-code
	dc.w	$004d
	dc.l	line_77-code
	dc.w	$004e
	dc.l	line_78-code
	dc.w	$004f
	dc.l	line_79-code
	dc.w	$0050
	dc.l	line_80-code
	dc.w	$0051
	dc.l	line_81-code
	dc.w	$0052
	dc.l	line_82-code
	dc.w	$0053
	dc.l	line_83-code
	dc.w	$0054
	dc.l	line_84-code
	dc.w	$0055
	dc.l	B16-code
	dc.w	$0056
	dc.l	line_86-code
	dc.w	$0057
	dc.l	line_87-code
	dc.w	$0058
	dc.l	line_88-code
	dc.w	$0059
	dc.l	line_89-code
	dc.w	$005a
	dc.l	line_90-code
	dc.w	$005b
	dc.l	line_91-code
	dc.w	$005c
	dc.l	line_92-code
	dc.w	$005d
	dc.l	line_93-code
	dc.w	$005e
	dc.l	line_94-code
	dc.w	$005f
	dc.l	line_95-code
	dc.w	$0060
	dc.l	line_96-code
	dc.w	$0061
	dc.l	line_97-code
	dc.w	$0062
	dc.l	line_98-code
	dc.w	$0063
	dc.l	line_99-code
	dc.w	$0064
	dc.l	line_100-code
	dc.w	$0065
	dc.l	line_101-code
	dc.w	$0066
	dc.l	line_102-code
	dc.w	$0067
	dc.l	line_103-code
	dc.w	$0068
	dc.l	line_104-code
	dc.w	$0069
	dc.l	line_105-code
	dc.w	$006a
	dc.l	line_106-code
	dc.w	$006b
	dc.l	line_107-code
	dc.w	$006c
	dc.l	line_108-code
	dc.w	$006d
	dc.l	line_109-code
	dc.w	$006e
	dc.l	line_110-code
	dc.w	$006f
	dc.l	line_111-code
	dc.w	$0070
	dc.l	line_112-code
	dc.w	$0071
	dc.l	line_113-code
	dc.w	$0072
	dc.l	line_114-code
	dc.w	$0073
	dc.l	line_115-code
	dc.w	$0074
	dc.l	line_116-code
	dc.w	$0075
	dc.l	line_117-code
	dc.w	$0076
	dc.l	line_118-code
	dc.w	$0077
	dc.l	line_119-code
	dc.w	$0078
	dc.l	line_120-code
	dc.w	$0079
	dc.l	line_121-code
	dc.w	$007a
	dc.l	line_122-code
	dc.w	$007b
	dc.l	line_123-code
	dc.w	$007c
	dc.l	line_124-code
	dc.w	$007d
	dc.l	line_125-code
	dc.w	$007e
	dc.l	line_126-code
	dc.w	$007f
	dc.l	line_127-code
	dc.w	$0080
	dc.l	line_128-code
	dc.w	$0081
	dc.l	line_129-code
	dc.w	$0082
	dc.l	line_130-code
	dc.w	$0083
	dc.l	line_131-code
	dc.w	$0084
	dc.l	line_132-code
	dc.w	$0085
	dc.l	line_133-code
	dc.w	$0086
	dc.l	line_134-code
	dc.w	$0087
	dc.l	line_135-code
	dc.w	$0088
	dc.l	line_136-code
	dc.w	$0089
	dc.l	line_137-code
	dc.w	$008a
	dc.l	line_138-code
	dc.w	$008b
	dc.l	line_139-code
	dc.w	$008c
	dc.l	line_140-code
	dc.w	$008d
	dc.l	line_141-code
	dc.w	$008e
	dc.l	line_142-code
	dc.w	$008f
	dc.l	line_143-code
	dc.w	$0090
	dc.l	NIX-code
	dc.w	$0091
	dc.l	line_145-code
	dc.w	$0092
	dc.l	line_146-code
	dc.w	$0093
	dc.l	line_147-code
	dc.w	$0094
	dc.l	line_148-code
	dc.w	$0095
	dc.l	line_149-code
	dc.w	$0096
	dc.l	line_150-code
	dc.w	$0097
	dc.l	line_151-code
	dc.w	$0098
	dc.l	SELECT-code
	dc.w	$0099
	dc.l	line_153-code
	dc.w	$009a
	dc.l	line_154-code
	dc.w	$009b
	dc.l	line_155-code
	dc.w	$009c
	dc.l	line_156-code
	dc.w	$009d
	dc.l	line_157-code
	dc.w	$009e
	dc.l	line_158-code
	dc.w	$009f
	dc.l	line_159-code
	dc.w	$00a0
	dc.l	line_160-code
	dc.w	$00a1
	dc.l	line_161-code
	dc.w	$00a2
	dc.l	HELP1-code
	dc.w	$00a3
	dc.l	line_163-code
	dc.w	$00a4
	dc.l	line_164-code
	dc.w	$00a5
	dc.l	line_165-code
	dc.w	$00a6
	dc.l	line_166-code
	dc.w	$00a7
	dc.l	line_167-code
	dc.w	$00a8
	dc.l	line_168-code
	dc.w	$00a9
	dc.l	HELP3-code
	dc.w	$00aa
	dc.l	line_170-code
	dc.w	$00ab
	dc.l	line_171-code
	dc.w	$00ac
	dc.l	line_172-code
	dc.w	$00ad
	dc.l	line_173-code
	dc.w	$00ae
	dc.l	line_174-code
	dc.w	$00af
	dc.l	line_175-code
	dc.w	$00b0
	dc.l	HELP2-code
	dc.w	$00b1
	dc.l	line_177-code
	dc.w	$00b2
	dc.l	line_178-code
	dc.w	$00b3
	dc.l	line_179-code
	dc.w	$00b4
	dc.l	line_180-code
	dc.w	$00b5
	dc.l	line_181-code
	dc.w	$00b6
	dc.l	line_182-code
	dc.w	$00b7
	dc.l	line_183-code
	dc.w	$00b8
	dc.l	line_184-code
	dc.w	$00b9
	dc.l	line_185-code
	dc.w	$00ba
	dc.l	line_186-code
	dc.w	$00bb
	dc.l	line_187-code
	dc.w	$00bc
	dc.l	line_188-code
	dc.w	$00bd
	dc.l	line_189-code
	dc.w	$00be
	dc.l	line_190-code
	dc.w	$00bf
	dc.l	line_191-code
	dc.w	$00c0
	dc.l	line_192-code
	dc.w	$00c1
	dc.l	line_193-code
	dc.w	$00c2
	dc.l	line_194-code
	dc.w	$00c3
	dc.l	line_195-code
	dc.w	$00c4
	dc.l	line_196-code
	dc.w	$00c5
	dc.l	line_197-code
	dc.w	$ffff
	dc.l	line_ffff-code
line_table_end:

; The procedure and label table: each name (8 bytes) and its offset in the code.
proc_table:
	dc.b	'B16',$00,$00,$00,$00,$00
	dc.l	B16-code
	dc.b	'HELP1',$00,$00,$00
	dc.l	HELP1-code
	dc.b	'HELP2',$00,$00,$00
	dc.l	HELP2-code
	dc.b	'HELP3',$00,$00,$00
	dc.l	HELP3-code
	dc.b	'SELECT',$00,$00
	dc.l	SELECT-code
	dc.b	'NIX',$00,$00,$00,$00,$00
	dc.l	NIX-code
proc_table_end:

; The relocation list: the offset in the code of the first long the runtime adds the code's address to, then
; the step in words to each next one (0: 255 words on, no long there).
relocations:
	dc.l	$1fc
	dc.b	29,5,90,0,0,0,176,79,28,16,20,75,88,34,34,232,0,174,12,15,18,49,23,20
	dc.b	17,18,9,86,234,15,18,14,37,24,11,102,112,81,38,38,52,0,58,12,6,6,5,5
	dc.b	39,25,0,0,106,64,61,65,71,71,51,62,9,116
relocations_end:

block9:
	dc.b	$0d,'h`',$07,'  ',$04,$03,' @T',$c0,$00,'@K',$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$27,$10,$00,$00,$00,$00,$00,$00
	dc.b	$00,$08,$00,$04,$00,$00,$00,$00
block9_end:
data_end:

; Bytes after the program in the file (no relocation table follows, the program being marked absolute).
	dc.b	$1a

	end
