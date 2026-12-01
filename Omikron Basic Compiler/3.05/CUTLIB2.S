; CUTLIB2.PRG  -  the CUTLIB of OMIKRON.BASIC Compiler V3.05 (French)
;
; Devpac source of the linker, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives CUTLIB2.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o CUTLIB2.PRG CUTLIB2.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB_3 (OMIKRON.BASLIB 3.05).
;
; CUTLIB links the runtime library into a program the compiler wrote, keeping only the routines the program
; calls, so that it runs without loading the library.  It is a compiled Omikron BASIC program
; too, laid out as COMPILER.PRG is (its start-up loads BASLIB_3).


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
	dc.b	'BASLIB_3',$00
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
	dc.l	$84
	dc.l	$48
	dc.l	$18
	dc.l	block9_end-block9		; block 9
	dc.l	$31a0				; the offset in the code after END
	dc.w	$0001,$7192			; flags; the serial number of the compiler copy

code:
line_0:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_2:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$ea60,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7f98(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#-1,d0
	move.l	d0,-$7f80(a6)
line_4:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_02964-code).l
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_5:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7ff0(a6)
line_7:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff0(a6),d0
	tst.l	d0
	beq.w	c_00562
line_8:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fec(a6)
line_9:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	move.l	-$7fec(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00106
c_000ba:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fec(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	-$7ff8(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$14d8(a5)			; UPPER$
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00106:
	cmp.l	(sp),d0
	ble.w	c_000ba
	addq.l	#4,sp
line_10:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_11:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0013a:
	move.l	$6c(a5),$68(a5)
line_12:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f42(a6),d0
	move.l	d0,-$7fb8(a6)
	move.l	$6c(a5),$68(a5)
line_13:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#7,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_00168
	moveq	#0,d0
c_00168:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$14d8(a5)			; UPPER$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' -NOINF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_14
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f42(a6),d1
	subq.l	#7,d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7fd8(a6)
line_14:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(line_145-code).l
line_15:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(line_139-code).l
line_16:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f42(a6),d0
	cmp.l	-$7fb8(a6),d0
	bne.w	c_0013a
	move.l	$6c(a5),$68(a5)
line_17:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	tst.l	d0
	beq.w	line_18
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_18:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_19:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	c_00324
	move.l	d1,d0
c_00324:
	subq.l	#1,d0
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_20:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f42(a6),d1
	sub.l	-$7fdc(a6),d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0036c
	moveq	#0,d0
c_0036c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_21:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_003a0
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_003a0
	clr.w	d3
c_003a0:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_003a8
	move.w	d0,d3
c_003a8:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_26
line_22:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$7ffc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7f7c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_23:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ffc(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$8000(a6),d0
	move.l	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fc0(a6)
line_24:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0044e:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0049e
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_0044e
c_0049e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_25:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_26:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f7c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_27
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d1
	moveq	#1,d0
	lea	-$7f76(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7f7c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_27:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_28:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00562:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
line_29:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f42(a6),d0
	tst.l	d0
	bne.w	c_005ec
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),-(sp)
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'PRG'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_02b84-code).l
	addq.l	#6,sp
	lea	-$7f70(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,-$7fcc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	line_30
c_005ec:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7fcc(a6)
line_30:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e4(a5)
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e4(a5)
	move.l	-$7fcc(a6),d0
	jsr	$13b0(a5)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_31:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	cmp.l	-$7fcc(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7f42(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_32
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_32:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_39
line_33:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#4,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_006b6
	moveq	#0,d0
c_006b6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_36
line_34:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f42(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_35:
	bra.w	line_38
line_36:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	52,$07,$1b,'l? Seuls les .PRG peuvent etre trait',$82,'s par CUTLIB!',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_37:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_38:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_39:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	c_007ce
	move.l	d1,d0
c_007ce:
	subq.l	#1,d0
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_40:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f6c(a6),d1
	sub.l	-$7fdc(a6),d1
	moveq	#1,d0
	lea	-$7f70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f58(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_41:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7f9c(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7f90(a6)
	move.l	$6c(a5),$68(a5)
line_42:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$80cc,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_43:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	10,'baslib.req',$15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#63,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
line_44:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$151c(a5)			; EOF
	tst.l	d0
	beq.w	line_47
line_45:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	$4c2.l,d1
	moveq	#4,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_00936
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'c:\'
	lea	-$7f5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_46
c_00936:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'a:\'
	lea	-$7f5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_46:
	bra.w	c_0096c
line_47:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	lea	-$7f5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_48:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0096c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
line_49:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	10,'baslib.req',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f34(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
	move.l	$6c(a5),$68(a5)
line_50:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00a22
line_51:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f34(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_52
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$7fe0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	movea.l	-$7f28(a6),a2
	move.l	-$7fe0(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_52:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00a22:
	cmp.l	(sp),d0
	ble.w	line_51
	addq.l	#4,sp
line_53:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80d0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80dc,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80e0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_54:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'baslib_3',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f30(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
	move.l	$6c(a5),$68(a5)
line_55:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	10,'baslib.rel',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f24(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
	move.l	$6c(a5),$68(a5)
line_56:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	moveq	#13,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00b48
c_00b26:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f24(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00b48:
	cmp.l	(sp),d0
	ble.w	c_00b26
	addq.l	#4,sp
line_57:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01648-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_58:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00b82:
	moveq	#0,d0
	move.w	-$7f66(a6),d0
	tst.l	d0
	beq.w	line_62
line_59:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f6a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f6a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f64(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f6a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_60:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f5e(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f60(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_61
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01648-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_61:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_00b82
line_62:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$140,-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
line_63:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fa0(a6)
	move.l	-$7f80(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fa0(a6),d0
	bra.w	c_00caa
c_00c8c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa0(a6),-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa0(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fa0(a6)
c_00caa:
	cmp.l	(sp),d0
	ble.w	c_00c8c
	addq.l	#4,sp
line_64:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f36(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_67
line_65:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	moveq	#3,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00d4a
c_00cde:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14d8(a5)			; UPPER$
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7ff8(a6),d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_00d04
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_00d04
	clr.w	d3
c_00d04:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_00d0c
	move.w	d0,d3
c_00d0c:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'J'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_00d36
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	move.l	d0,-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00d36:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00d4a:
	cmp.l	(sp),d0
	ble.w	c_00cde
	addq.l	#4,sp
line_66:
	bra.w	line_73
line_67:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#24,d0
	moveq	#10,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'Aide: touche [HELP]!',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_68:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#21,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_69:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	47,'Interruption du programme par [CTRL]-[C]  (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$141,-(sp)
	jsr	(c_01db2-code).l
	lea	$a(sp),sp
line_70:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	47,'Fonctions ',$82,'tendues d',$27,'affichage en OMIKRON (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$142,-(sp)
	jsr	(c_01db2-code).l
	lea	$a(sp),sp
line_71:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	47,'Fonctions ',$82,'tendues de saisie en OMIKRON   (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$143,-(sp)
	jsr	(c_01db2-code).l
	lea	$a(sp),sp
line_72:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_73:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fd8(a6)
	bne.w	line_74
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$13f,-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
line_74:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#16,d0
	move.l	d0,-(sp)
	movea.l	-$7f30(a6),a0
	move.w	$2(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	lsl.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f30(a6),a0
	move.w	$4(a0),d0
	ext.l	d0
	move.l	d0,d2
	move.l	(sp)+,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7f88(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd4(a6)
line_75:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd0(a6)
	move.l	-$7f88(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00f10
	divs.w	d1,d0
	bvs.s	c_00f10
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00f18
c_00f10:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00f18:
	move.l	d0,-(sp)
	move.l	-$7fd0(a6),d0
	bra.w	c_00f84
line_76:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd4(a6),d0
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f2c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f24(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	#$fff,d0
	and.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_77
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$7fd4(a6)
line_77:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd0(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fd0(a6)
c_00f84:
	cmp.l	(sp),d0
	ble.w	line_76
	addq.l	#4,sp
line_78:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd0(a6)
	move.l	-$7f88(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00fb8
	divs.w	d1,d0
	bvs.s	c_00fb8
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00fc0
c_00fb8:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00fc0:
	move.l	d0,-(sp)
	move.l	-$7fd0(a6),d0
	bra.w	c_012aa
line_79:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	line_100
line_80:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f24(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_97
line_81:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0
	subq.l	#6,d0
	bne.w	line_92
line_82:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7fc0(a6)
line_83:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fc0(a6)
	bne.w	line_84
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(B16-code).l
line_84:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#127,d0
	cmp.l	-$7fc0(a6),d0
	bge.w	line_85
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	subi.l	#$100,-$7fc0(a6)
line_85:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fc0(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_010c6
	divs.w	d1,d0
	bvs.s	c_010c6
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_010ce
c_010c6:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_010ce:
	move.l	d0,d1
	move.l	-$7fd0(a6),d0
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
	move.l	d0,-$7f94(a6)
line_86:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7f94(a6)
	bne.w	line_89
line_87:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)
line_88:
	bra.w	line_91
line_89:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	moveq	#-1,d1
	addq.b	#1,d1
	and.l	d0,d1
	move.l	-$7f94(a6),d2
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7f30(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_91:
	bra.w	line_96
line_92:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

B16:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f30(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$7fd0(a6)
line_94:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-$7fc0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fc0(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_01210
	divs.w	d1,d0
	bvs.s	c_01210
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_01218
c_01210:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_01218:
	add.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	movea.l	-$7f30(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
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
line_95:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_96:
	bra.w	line_99
line_97:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7fd0(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f30(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fd0(a6),d0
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
line_98:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_99:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_100:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd0(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fd0(a6)
c_012aa:
	cmp.l	(sp),d0
	ble.w	line_79
	addq.l	#4,sp
line_101:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	move.l	d0,-$7fb8(a6)
line_102:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f20(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	line_106
line_103:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_012fc
	divs.w	d1,d0
	bvs.s	c_012fc
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_01304
c_012fc:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_01304:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-$7fe8(a6)
line_104:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe8(a6),d0
	move.l	d0,-$7ff8(a6)
	move.l	-$7fd4(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_01366
c_01330:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f30(a6),a2
	move.l	-$7ff8(a6),d0
	dc.w	$d0bc,$0000,$09c0		; add.l	#$9c0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f30(a6),a2
	move.l	-$7ff8(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_01366:
	cmp.l	(sp),d0
	ble.w	c_01330
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	subi.l	#$1380,-$7fb8(a6)
line_105:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_106:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	swap	d0
	ext.l	d0
	movea.l	-$7f30(a6),a0
	move.w	d0,$2(a0)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	ext.l	d0
	movea.l	-$7f30(a6),a0
	move.w	d0,$4(a0)
line_107:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fbc(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9c(a6),-(sp)
	jsr	(c_02528-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7fbc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f8c(a6),-(sp)
	move.l	-$7f90(a6),-(sp)
	jsr	(c_024c4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f8c(a6)
line_108:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_0260c-code).l
	lea	$c(sp),sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7f98(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_02596-code).l
	lea	$c(sp),sp
line_109:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f30(a6),a0
	move.w	d0,$6(a0)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f30(a6),a0
	move.w	d0,$8(a0)
line_110:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f30(a6),a0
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
	move.l	-$7fb8(a6),-(sp)
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_02682-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fb8(a6)
	addq.l	#4,sp
line_111:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_112:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$ea60,-$7fb8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	-$7fb8(a6),-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_0260c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fb8(a6)
	addq.l	#4,sp
line_113:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),-$7fac(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	-$7fac(a6),-(sp)
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_02682-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fac(a6)
	addq.l	#4,sp
line_114:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),d0
	cmp.l	-$7fac(a6),d0
	beq.w	line_115
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_027aa-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#61,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_115:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fb8(a6)
	bne.w	line_112
line_116:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_026f0-code).l
	move.l	(sp)+,-$7fbc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_026f0-code).l
	move.l	(sp)+,-$7f8c(a6)
line_117:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f9c(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7f9c(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fc0(a6)
line_118:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#-36,d0
	cmp.l	-$7fc0(a6),d0
	bne.w	c_015d0
line_119:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#6,d0
	move.l	d0,-$7ff8(a6)
	moveq	#32,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_015a0
c_0157e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_015a0:
	cmp.l	(sp),d0
	ble.w	c_0157e
	addq.l	#4,sp
line_120:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f9c(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7f9c(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fc0(a6)
line_121:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_015d0:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
line_122:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	movem.l	(sp)+,d2-d3
	jsr	$17b4(a5)			; NAME old$ AS new$: old$ in d2 and d3, new$ in d0 and d1
	move.l	$6c(a5),$68(a5)
line_123:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_124:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0163a:
	lea	-$7f3a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_01648:
	lea	$4(sp),a1
	lea	-$7f40(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_0163a(pc)
	move.l	$6c(a5),$68(a5)
line_125:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_126:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	move.l	d1,-(sp)
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	(sp)+,d1
	cmp.l	d1,d0
	ble.s	c_0170a
	move.l	d1,d0
c_0170a:
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_127:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d4
	move.w	-$7f3c(a6),d4
	sub.l	-$7fdc(a6),d4
	addq.l	#2,d4
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_128
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_128:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	moveq	#0,d0
	move.w	-$7f3c(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_017be
c_0178c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	add.l	-$7f98(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	-$7f40(a6),a2
	move.l	-$7ff8(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_017be:
	cmp.l	(sp),d0
	ble.w	c_0178c
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	add.l	-$7f98(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)
line_129:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fbc(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_02528-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7fbc(a6)
line_130:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_0260c-code).l
	lea	$c(sp),sp
line_131:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7f98(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_02596-code).l
	lea	$c(sp),sp
line_132:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_0260c-code).l
	lea	$c(sp),sp
line_133:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7f98(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7f98(a6),d2
	addq.l	#8,d2
	movea.l	d2,a0
	move.l	(a0),d2
	move.l	-$7f98(a6),d3
	addq.l	#4,d3
	movea.l	d3,a0
	move.l	(a0),d3
	move.l	-$7f98(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_02596-code).l
	lea	$c(sp),sp
line_134:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fb8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),-(sp)
	move.l	-$7fb8(a6),-(sp)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_0260c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fb8(a6)
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_026f0-code).l
	move.l	(sp)+,-$7fbc(a6)
line_135:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#40,d0
	cmp.l	-$7fb8(a6),d0
	beq.w	line_136
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,$07,$1b,'l? '
	jsr	$13e0(a5)
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,': Library-Tabelle fehlt.',$00
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_136:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fa0(a6)
	move.l	#$13f,d0
	move.l	d0,-(sp)
	move.l	-$7fa0(a6),d0
	bra.w	c_019c0
c_01972:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d1
	move.l	-$7fa0(a6),d0
	lsr.l	d1,d0
	add.l	-$7f98(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	-$7fa0(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_019b2
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa0(a6),-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_019b2:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa0(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fa0(a6)
c_019c0:
	cmp.l	(sp),d0
	ble.w	c_01972
	addq.l	#4,sp
line_137:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_138:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_139:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#5,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_019e6
	moveq	#0,d0
c_019e6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_019f8
	move.w	d0,d3
c_019f8:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_143
line_140:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01a1c
	moveq	#0,d0
c_01a1c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$154c(a5)			; VAL
	jsr	$1394(a5)			; double to long
	move.l	d0,-$8000(a6)
	move.l	$6c(a5),$68(a5)
line_141:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),d0
	tst.l	d0
	beq.w	line_142
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),-$7f80(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f42(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_142:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_143:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_144:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_145:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#5,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01ac0
	moveq	#0,d0
c_01ac0:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_01ad2
	move.w	d0,d3
c_01ad2:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_152
line_146:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01b04
	moveq	#0,d0
c_01b04:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01b12
	move.w	d4,d1
c_01b12:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_147
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
line_147:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01b50
	moveq	#0,d0
c_01b50:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01b5e
	move.w	d4,d1
c_01b5e:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_148
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
line_148:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01b9c
	moveq	#0,d0
c_01b9c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01baa
	move.w	d4,d1
c_01baa:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_149
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
line_149:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d1
	lea	-$7f46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01bda
	moveq	#0,d0
c_01bda:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f42(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_150:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c68-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_151:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_152:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

NIX:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_154:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01c52:
	lea	$10(sp),a1
	lea	-$7f40(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_01c68:
	lea	$4(sp),a1
	lea	-$7f40(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01c52(pc)
	move.l	$6c(a5),$68(a5)
line_155:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01c90:
	moveq	#1,d1
	lea	-$7f40(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01ca0
	moveq	#0,d0
c_01ca0:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	lea	-$7f40(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01cc8
	moveq	#0,d0
c_01cc8:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_156
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f3c(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_01c90
line_156:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01d22:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_157
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_01d22
line_157:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_158:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01da0:
	lea	-$7f3a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,-$7ff4(a6)
	rts
c_01db2:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7f40(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01da0(pc)
	move.l	$6c(a5),$68(a5)
line_159:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f2c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_167
line_160:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

SELECT:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#10,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'e',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#63,d0
	jsr	$141c(a5)
	moveq	#32,d0
	jsr	$141c(a5)
	lea	-$7f7c(a6),a2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'U+O+Nsb'
	moveq	#1,d2
	moveq	#95,d3
	moveq	#0,d4
	jsr	$149c(a5)			; INPUT USING
	move.l	d0,-$7f84(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
line_162:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#16,d0
	move.l	-$7f84(a6),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	moveq	#98,d1
	sub.l	d1,d0
	bne.w	line_163
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_01f84-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),d5
	dc.w	$9abc,$0000,$0140		; sub.l	#$140,d5
	subq.l	#1,d5
	bne.s	c_01eba
	jsr	(HELP1-code).l
	bra.s	c_01ec4
c_01eba:
	subq.l	#1,d5
	bne.s	c_01ec6
	jsr	(HELP2-code).l
c_01ec4:
	bra.s	c_01ed0
c_01ec6:
	subq.l	#1,d5
	bne.s	c_01ed0
	jsr	(HELP3-code).l
c_01ed0:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_01fe6-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(SELECT-code).l
line_163:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'O'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	sne	d1
	move.l	d1,-(sp)
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'N'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	sne	d0
	move.l	(sp)+,d1
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_164
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(SELECT-code).l
line_164:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'O'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_165
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
line_165:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	jsr	$13e8(a5)
line_166:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_167:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_168:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01f84:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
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
	movea.l	$44e.l,a0
	move.l	-$7f98(a6),d0
	movea.l	d0,a1
	moveq	#0,d4
	moveq	#8,d1
	move.b	$44c.l,d0
	lsr.w	d0,d1
	move.w	d1,(a1)+
	move.l	d3,d5
	move.l	d3,(a1)+
	moveq	#3,d0
	jsr	$13bc(a5)			; BITBLT
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,$1b,'j',$1b,'E',$1b,'e',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_169:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01fe6:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'f',$1b,'k',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f98(a6),d0
	movea.l	d0,a0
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
	moveq	#0,d2
	addq.l	#2,a0
	move.l	(a0)+,d3
	moveq	#3,d0
	jsr	$13c0(a5)			; BITBLT
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_170:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP1:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	59,'Voulez-vous que le programme compil',$82,' puisse etre interrompu'
	jsr	$13e8(a5)
line_172:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	53,'par [CTRL]-[C]? Dans ce cas, r',$82,'pondez O pour oui ',$85,' la'
	jsr	$13e8(a5)
line_173:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'premi',$8a,'re question.',$00
	jsr	$13e8(a5)
line_174:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	66,'P.S.: L',$27,'utilisation d',$27,'un fichier batch avec le programme SHELL.PRG',$00
	jsr	$13e8(a5)
line_175:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	42,'permet d',$27,$82,'viter de r',$82,'pondre aux questions:',$00
	jsr	$13e8(a5)
line_176:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'CUTLIB GEMDEMO -NJJ'
	jsr	$13e8(a5)
line_177:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_178:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP2:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	63,'Si vous n',$27,'avez pas besoin des possibilit',$82,'s ',$82,'tendues d',$27,'affichage'
	jsr	$13e8(a5)
line_180:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	57,'de l',$27,'OMIKRON, r',$82,'pondez N pour non ',$85,' la deuxi',$8a,'me question.'
	jsr	$13e8(a5)
line_181:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	64,'Dans les fonctions ',$82,'tendues d',$27,'affichage, on trouve par exemple: ',$00
	jsr	$13e8(a5)
line_182:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	59,'les fenetres texte (VT-52), les lignes li',$82,'es avec SCREEN 0,'
	jsr	$13e8(a5)
line_183:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'CSRLIN, POS(0), HCOPY TEXT...'
	jsr	$13e8(a5)
line_184:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_185:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP3:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	61,'Si vous n',$27,'avez pas besoin des possibilit',$82,'s ',$82,'tendues de saisie'
	jsr	$13e8(a5)
line_187:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	58,'de l',$27,'OMIKRON, r',$82,'pondez N pour non ',$85,' la troisi',$8a,'me question.',$00
	jsr	$13e8(a5)
line_188:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	61,'Dans les fonctions ',$82,'tendues de saisie, on trouve par exemple:'
	jsr	$13e8(a5)
line_189:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	54,'Annulation du buffer clavier par [ALT]-[CTRL], KEY n=,',$00
	jsr	$13e8(a5)
line_190:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	36,'ON HELP GOSUB, OPEN ',$27,'K',$27,', [CTRL]-[C].',$00
	jsr	$13e8(a5)
line_191:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_192:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02466:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_0246c:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02466(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7ff4(a6)
	bge.w	c_024a8
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_027aa-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0
	sub.l	d1,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_024a8:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_193:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_024b2:
	lea	$14(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc8(a6)
	rts
c_024c4:
	lea	$4(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_024b2(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	moveq	#60,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_194:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02512:
	lea	$1c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fe4(a6)
	move.l	(sp)+,-$7fc8(a6)
	rts
c_02528:
	lea	$4(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02512(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	moveq	#61,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_195:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02580:
	move.l	(sp)+,-$7fe4(a6)
	lea	$14(sp),a1
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts
c_02596:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02580(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fdc(a6),d0
	move.l	d0,-(sp)
	moveq	#66,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$a(sp),sp
	move.l	d0,-$7fdc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_196:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_025f6:
	move.l	(sp)+,-$7fdc(a6)
	lea	$14(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts
c_0260c:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_025f6(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc8(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_197:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0266c:
	move.l	(sp)+,-$7fdc(a6)
	lea	$14(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts
c_02682:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0266c(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc8(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_198:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_026e2:
	lea	$c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_026f0:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_026e2(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_0270e
c_02708:
	move.l	(sp)+,-$7fc0(a6)
	rts
c_0270e:
	move.l	-$7fc0(a6),-(sp)
	pea	c_02708(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	d0,-$7fc0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),-(sp)
	jsr	(c_0246c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_199:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02752:
	lea	$c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_02760:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02752(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),d0
	tst.l	d0
	beq.w	c_027a0
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_027a0:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_200:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_027aa:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_02760-code).l
	move.l	(sp)+,-$7fbc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_02760-code).l
	move.l	(sp)+,-$7f8c(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_201:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_027d8:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_027de:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_027d8(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_027fc
c_027f6:
	move.l	(sp)+,-$7ff8(a6)
	rts
c_027fc:
	move.l	-$7ff8(a6),-(sp)
	pea	c_027f6(pc)
line_202:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f2c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_208
line_203:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f2c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)
line_204:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f28(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,-$7ff8(a6)
	movea.l	-$7f28(a6),a2
	move.l	-$7ff4(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_028c2
line_205:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f2c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f34(a6),a2
	move.l	-$7ff8(a6),d0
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
	bne.w	line_206
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f34(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(c_027de-code).l
	addq.l	#4,sp
line_206:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_028c2:
	cmp.l	(sp),d0
	ble.w	line_205
	addq.l	#4,sp
line_207:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_208:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_209:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	line_211
c_028dc:
	move.l	(sp)+,$6c(a5)
	rts
c_028e2:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_028dc(pc)
line_211:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_028fe
c_028f8:
	move.l	(sp)+,-$8000(a6)
	rts
c_028fe:
	move.l	-$8000(a6),-(sp)
	pea	c_028f8(pc)
line_212:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$8000(a6)
line_213:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),d0
	rts
line_214:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02926:
	move.l	(sp)+,-$8000(a6)
	rts
c_0292c:
	lea	$4(sp),a1
	lea	-$8000(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02926(pc)
line_216:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),d0
	move.w	d0,-(sp)
	moveq	#14,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
line_217:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_218:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	line_220
c_0295e:
	move.l	(sp)+,$6c(a5)
	rts
c_02964:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_0295e(pc)
line_220:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_02988
c_0297a:
	lea	-$7f76(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts
c_02988:
	moveq	#64,d0
	jsr	$155c(a5)			; SPACE$
	lea	-$7f7c(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_0297a(pc)
	move.l	$6c(a5),$68(a5)
line_221:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	d0,-(sp)
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	-$7f7c(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
line_222:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_028e2-code).l
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	movem.l	(sp)+,d2-d3
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f7c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_223:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02a5e:
	lea	-$7f76(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_02a6c:
	lea	$4(sp),a1
	lea	-$7f7c(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_02a5e(pc)
	move.l	$6c(a5),$68(a5)
line_225:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_226:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	-$7f7c(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	moveq	#59,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_227:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_228:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	line_230
c_02af6:
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1
	beq.s	c_02b1a
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	c_02b1c
	tst.w	(a0)
	bne.s	c_02b16
	addq.l	#4,a0
c_02b16:
	move.w	$4(a0),d0
c_02b1a:
	ext.l	d0
c_02b1c:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	rts
line_230:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_02b40
c_02b30:
	jsr	(c_02af6-code).l
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	rts
c_02b40:
	move.l	$6c(a5),$68(a5)
line_231:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02b4a:
	lea	$30(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7f58(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	lea	-$7f76(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	lea	-$7f4c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_02b84:
	lea	$4(sp),a1
	lea	-$7f52(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	lea	-$7f76(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	lea	-$7f58(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02b4a(pc)
	move.l	$6c(a5),$68(a5)
line_233:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_02c16
c_02be4:
	move.l	(sp)+,-$7fa4(a6)
	move.l	(sp)+,-$7fa8(a6)
	move.l	(sp)+,-$8000(a6)
	move.l	(sp)+,-$7fb0(a6)
	move.l	(sp)+,-$7fb4(a6)
	move.l	(sp)+,-$7fe4(a6)
	lea	-$7f46(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	lea	-$7f58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts
c_02c16:
	lea	-$7f5e(a6),a0
	movea.l	(a0)+,a2
	move.l	a2,-(sp)
	move.l	sp,-(a2)
	move.w	(a0)+,-(sp)
	clr.w	-(a0)
	move.l	a5,-(a0)
	moveq	#0,d1
	lea	-$7f4c(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	moveq	#0,d0
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fb4(a6),-(sp)
	jsr	(c_02b30-code).l
	lea	-$7fb0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$8000(a6),-(sp)
	move.l	-$7fa8(a6),-(sp)
	move.l	-$7fa4(a6),-(sp)
	pea	c_02be4(pc)
	move.l	$6c(a5),$68(a5)
line_234:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
	tst.l	d0
	beq.w	c_02c86
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	line_235
c_02c86:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_02af6-code).l
	move.l	d0,-$7fb4(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1
	beq.s	c_02cc2
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	c_02cc4
	tst.w	(a0)
	bne.s	c_02cbe
	addq.l	#4,a0
c_02cbe:
	move.w	$4(a0),d0
c_02cc2:
	ext.l	d0
c_02cc4:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	moveq	#1,d0
	move.w	d0,(a0)
line_235:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#4,d0
	move.w	d0,-(sp)
	jsr	$1698(a5)
	addq.l	#2,sp
	move.l	d0,-$8000(a6)
line_236:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#2,d1
	cmp.l	-$8000(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	move.l	d1,d0
	swap	d1
	mulu.w	#$140,d1
	swap	d1
	clr.w	d1
	mulu.w	#$140,d0
	add.l	d0,d1
	move.l	#$140,d0
	sub.l	d1,d0
	move.l	d0,-$7fa8(a6)
line_237:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$8000(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,d1
	swap	d0
	mulu.w	#$c8,d0
	swap	d0
	clr.w	d0
	mulu.w	#$c8,d1
	add.l	d1,d0
	dc.w	$d0bc,$0000,$0190		; add.l	#$190,d0
	move.l	d0,-$7fa4(a6)
line_238:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	dc.w	$90bc,$0000,$9d06		; sub.l	#$9d06,d0
	ble.w	line_241
line_239:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$7d06,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7fe4(a6)
line_240:
	bra.w	line_247
line_241:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	jsr	$1534(a5)
	dc.w	$90bc,$0000,$84d0		; sub.l	#$84d0,d0
	ble.w	line_244
line_242:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$7d06,d0
	jsr	$155c(a5)			; SPACE$
	lea	-$7f4c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_243:
	bra.w	line_246
line_244:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'PROC Filename: No memory!'
	jsr	$13e8(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_245:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_246:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_247:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_248:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'*.',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_249:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	c_02e5e
line_250:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	d0,d2
	swap	d2
	moveq	#0,d0
	move.w	d0,d2
	move.l	-$7fa8(a6),d0
	move.w	d0,d3
	swap	d3
	move.l	-$7fa4(a6),d0
	move.w	d0,d3
	movea.l	$44e.l,a0
	move.l	-$7fe4(a6),d0
	movea.l	d0,a1
	moveq	#0,d4
	moveq	#8,d1
	move.b	$44c.l,d0
	lsr.w	d0,d1
	move.w	d1,(a1)+
	move.l	d3,d5
	move.l	d3,(a1)+
	moveq	#3,d0
	jsr	$13bc(a5)			; BITBLT
line_251:
	bra.w	line_253
c_02e5e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	d0,d2
	swap	d2
	moveq	#0,d0
	move.w	d0,d2
	move.l	-$7fa8(a6),d0
	move.w	d0,d3
	swap	d3
	move.l	-$7fa4(a6),d0
	move.w	d0,d3
	movea.l	$44e.l,a0
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a1
	move.l	(a1),d1
	lea	-$7f4c(a6),a1
	move.l	a1,d0
	movea.l	d0,a1
	move.l	(a1),d0
	add.l	d1,d0
	movea.l	d0,a1
	moveq	#0,d4
	moveq	#8,d1
	move.b	$44c.l,d0
	lsr.w	d0,d1
	move.w	d1,(a1)+
	move.l	d3,d5
	move.l	d3,(a1)+
	moveq	#3,d0
	jsr	$13bc(a5)			; BITBLT
	move.l	$6c(a5),$68(a5)
line_252:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_253:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
line_254:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f5e(a6),a0
	lea	-$7f58(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7fcc(a6)
	move.l	$6c(a5),$68(a5)
line_255:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
line_256:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	c_02f2e
line_257:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.w	d0,d4
	swap	d4
	moveq	#0,d0
	move.w	d0,d4
	move.l	-$7fa8(a6),d0
	move.w	d0,d5
	swap	d5
	move.l	-$7fa4(a6),d0
	move.w	d0,d5
	movea.l	$44e.l,a1
	moveq	#0,d2
	addq.l	#2,a0
	move.l	(a0)+,d3
	moveq	#3,d0
	jsr	$13c0(a5)			; BITBLT
line_258:
	bra.w	line_260
c_02f2e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	-$7f4c(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.w	d0,d4
	swap	d4
	moveq	#0,d0
	move.w	d0,d4
	move.l	-$7fa8(a6),d0
	move.w	d0,d5
	swap	d5
	move.l	-$7fa4(a6),d0
	move.w	d0,d5
	movea.l	$44e.l,a1
	moveq	#0,d2
	addq.l	#2,a0
	move.l	(a0)+,d3
	moveq	#3,d0
	jsr	$13c0(a5)			; BITBLT
	move.l	$6c(a5),$68(a5)
line_259:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_260:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),d0
	tst.l	d0
	beq.w	line_275
line_261:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14e0(a5)			; MIRROR$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	moveq	#0,d1
	move.w	-$7f5a(a6),d1
	sub.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	-$7f5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_262:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_02a6c-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_263:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f54(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0310a
line_264:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	move.w	-$7f54(a6),d1
	subq.l	#2,d1
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	lea	-$7f58(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_03034
	moveq	#0,d0
c_03034:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	(sp)+,d1
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_030fa
line_265:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f58(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$8000(a6)
	move.l	$6c(a5),$68(a5)
line_266:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$8000(a6)
	sge	d1
	moveq	#31,d0
	cmp.l	-$8000(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_269
line_267:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	$4c2.l,d0
	move.l	-$8000(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_268
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),-(sp)
	jsr	(c_0292c-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_02964-code).l
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_268:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_269:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	lea	-$7f58(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_270:
	bra.w	line_272
c_030fa:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	line_276
line_271:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_272:
	bra.w	line_274
c_0310a:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fcc(a6)
line_273:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_274:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_275:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fcc(a6)
	bne.w	line_248
line_276:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	line_277
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	jsr	$17a8(a5)			; FRE (x) as a statement
line_277:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
	tst.l	d0
	beq.w	c_0315c
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
	bra.w	line_278
c_0315c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1
	beq.s	c_03184
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	c_03186
	tst.w	(a0)
	bne.s	c_03180
	addq.l	#4,a0
c_03180:
	move.w	$4(a0),d0
c_03184:
	ext.l	d0
c_03186:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	-$7fb4(a6),d0
	move.w	d0,(a0)
line_278:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_ffff:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
	dc.w	$00ff
	dc.w	$ffff
	moveq	#4,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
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
	dc.l	line_5-code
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
	dc.l	line_85-code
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
	dc.l	B16-code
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
	dc.l	line_144-code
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
	dc.l	line_152-code
	dc.w	$0099
	dc.l	NIX-code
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
	dc.l	SELECT-code
	dc.w	$00a2
	dc.l	line_162-code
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
	dc.l	line_169-code
	dc.w	$00aa
	dc.l	line_170-code
	dc.w	$00ab
	dc.l	HELP1-code
	dc.w	$00ac
	dc.l	line_172-code
	dc.w	$00ad
	dc.l	line_173-code
	dc.w	$00ae
	dc.l	line_174-code
	dc.w	$00af
	dc.l	line_175-code
	dc.w	$00b0
	dc.l	line_176-code
	dc.w	$00b1
	dc.l	line_177-code
	dc.w	$00b2
	dc.l	line_178-code
	dc.w	$00b3
	dc.l	HELP2-code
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
	dc.l	HELP3-code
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
	dc.w	$00c6
	dc.l	line_198-code
	dc.w	$00c7
	dc.l	line_199-code
	dc.w	$00c8
	dc.l	line_200-code
	dc.w	$00c9
	dc.l	line_201-code
	dc.w	$00ca
	dc.l	line_202-code
	dc.w	$00cb
	dc.l	line_203-code
	dc.w	$00cc
	dc.l	line_204-code
	dc.w	$00cd
	dc.l	line_205-code
	dc.w	$00ce
	dc.l	line_206-code
	dc.w	$00cf
	dc.l	line_207-code
	dc.w	$00d0
	dc.l	line_208-code
	dc.w	$00d1
	dc.l	line_209-code
	dc.w	$00d2
	dc.l	line_209-code
	dc.w	$00d3
	dc.l	line_211-code
	dc.w	$00d4
	dc.l	line_212-code
	dc.w	$00d5
	dc.l	line_213-code
	dc.w	$00d6
	dc.l	line_214-code
	dc.w	$00d7
	dc.l	line_214-code
	dc.w	$00d8
	dc.l	line_216-code
	dc.w	$00d9
	dc.l	line_217-code
	dc.w	$00da
	dc.l	line_218-code
	dc.w	$00db
	dc.l	line_218-code
	dc.w	$00dc
	dc.l	line_220-code
	dc.w	$00dd
	dc.l	line_221-code
	dc.w	$00de
	dc.l	line_222-code
	dc.w	$00df
	dc.l	line_223-code
	dc.w	$00e0
	dc.l	line_223-code
	dc.w	$00e1
	dc.l	line_225-code
	dc.w	$00e2
	dc.l	line_226-code
	dc.w	$00e3
	dc.l	line_227-code
	dc.w	$00e4
	dc.l	line_228-code
	dc.w	$00e5
	dc.l	line_228-code
	dc.w	$00e6
	dc.l	line_230-code
	dc.w	$00e7
	dc.l	line_231-code
	dc.w	$00e8
	dc.l	line_231-code
	dc.w	$00e9
	dc.l	line_233-code
	dc.w	$00ea
	dc.l	line_234-code
	dc.w	$00eb
	dc.l	line_235-code
	dc.w	$00ec
	dc.l	line_236-code
	dc.w	$00ed
	dc.l	line_237-code
	dc.w	$00ee
	dc.l	line_238-code
	dc.w	$00ef
	dc.l	line_239-code
	dc.w	$00f0
	dc.l	line_240-code
	dc.w	$00f1
	dc.l	line_241-code
	dc.w	$00f2
	dc.l	line_242-code
	dc.w	$00f3
	dc.l	line_243-code
	dc.w	$00f4
	dc.l	line_244-code
	dc.w	$00f5
	dc.l	line_245-code
	dc.w	$00f6
	dc.l	line_246-code
	dc.w	$00f7
	dc.l	line_247-code
	dc.w	$00f8
	dc.l	line_248-code
	dc.w	$00f9
	dc.l	line_249-code
	dc.w	$00fa
	dc.l	line_250-code
	dc.w	$00fb
	dc.l	line_251-code
	dc.w	$00fc
	dc.l	line_252-code
	dc.w	$00fd
	dc.l	line_253-code
	dc.w	$00fe
	dc.l	line_254-code
	dc.w	$00ff
	dc.l	line_255-code
	dc.w	$0100
	dc.l	line_256-code
	dc.w	$0101
	dc.l	line_257-code
	dc.w	$0102
	dc.l	line_258-code
	dc.w	$0103
	dc.l	line_259-code
	dc.w	$0104
	dc.l	line_260-code
	dc.w	$0105
	dc.l	line_261-code
	dc.w	$0106
	dc.l	line_262-code
	dc.w	$0107
	dc.l	line_263-code
	dc.w	$0108
	dc.l	line_264-code
	dc.w	$0109
	dc.l	line_265-code
	dc.w	$010a
	dc.l	line_266-code
	dc.w	$010b
	dc.l	line_267-code
	dc.w	$010c
	dc.l	line_268-code
	dc.w	$010d
	dc.l	line_269-code
	dc.w	$010e
	dc.l	line_270-code
	dc.w	$010f
	dc.l	line_271-code
	dc.w	$0110
	dc.l	line_272-code
	dc.w	$0111
	dc.l	line_273-code
	dc.w	$0112
	dc.l	line_274-code
	dc.w	$0113
	dc.l	line_275-code
	dc.w	$0114
	dc.l	line_276-code
	dc.w	$0115
	dc.l	line_277-code
	dc.w	$0116
	dc.l	line_278-code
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
	dc.l	$42
	dc.b	111,80,22,5,90,0,136,0,0,223,79,31,16,20,75,92,38,38,18,229,0,174,12,15
	dc.b	18,49,23,20,17,18,9,86,0,11,15,18,14,37,24,11,102,109,81,38,38,52,0,61
	dc.b	12,6,6,5,5,42,22,0,0,153,58,55,59,59,59,51,62,9,116,155,167,140,33,0
	dc.b	180,103,6,0
relocations_end:

block9:
	dc.b	$0d,'l',$e0,$07,'  ',$04,$03,' AT',$c0,' Hk',$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,'w',$10,$00,$00,$00,$00,$00,$00
	dc.b	$00,$09,$00,$04,$00,$00,$00,$00
block9_end:
data_end:

	end
