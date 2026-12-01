; CUTLIB.PRG  -  the CUTLIB of OMIKRON.BASIC Compiler V2.4E
;
; Devpac source of the linker, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives CUTLIB.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o CUTLIB.PRG CUTLIB.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB (OMIKRON.BASLIB 2.4).
;
; CUTLIB links the runtime library into a program the compiler wrote, keeping only the routines the program
; calls, so that it runs without loading the library.  It is a compiled Omikron BASIC program
; too, laid out as COMPILER.PRG is (its start-up loads BASLIB).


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
	dc.l	$279e				; the offset in the code after END
	dc.w	$0001,$0049			; flags; the serial number of the compiler copy

code:
line_0:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_2:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$ea60,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7fb0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#-1,d0
	move.l	d0,-$7f98(a6)
line_4:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$7ffc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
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
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fc8(a6)
line_5:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_000b8:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_00108
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_000b8
c_00108:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_6:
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
	beq.w	c_005e6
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
	bra.w	c_001e2
c_00196:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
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
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_001e2:
	cmp.l	(sp),d0
	ble.w	c_00196
	addq.l	#4,sp
line_10:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01b1c-code).l
	lea	-$7f70(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_11:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00216:
	move.l	$6c(a5),$68(a5)
line_12:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	move.l	d0,-$7fc0(a6)
	move.l	$6c(a5),$68(a5)
line_13:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(line_136-code).l
line_14:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(line_130-code).l
line_15:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	cmp.l	-$7fc0(a6),d0
	bne.w	c_00216
	move.l	$6c(a5),$68(a5)
line_16:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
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
	beq.w	line_17
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fdc(a6),d0
	addq.l	#1,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_002b4
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_002b4
	clr.w	d3
c_002b4:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7fdc(a6),d2
	subq.l	#1,d2
	cmp.w	d1,d2
	bcc.s	c_002e4
	move.w	d2,d1
c_002e4:
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_17:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01b1c-code).l
	lea	-$7f70(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_18:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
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
	lea	-$7f76(a6),a1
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
	ble.s	c_0037e
	move.l	d1,d0
c_0037e:
	subq.l	#1,d0
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_19:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#0,d2
	move.w	-$7f72(a6),d2
	sub.l	-$7fdc(a6),d2
	cmp.w	d1,d2
	bcc.s	c_003a6
	move.w	d2,d1
c_003a6:
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7fdc(a6),d2
	cmp.w	d1,d2
	bcc.s	c_003d0
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_003d0:
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_20:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_003fe
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_003fe
	clr.w	d3
c_003fe:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_00406
	move.w	d0,d3
c_00406:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_25
line_21:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$7ffc(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_00454
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_00454
	clr.w	d1
c_00454:
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_22:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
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
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fc8(a6)
line_23:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_004ca:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0051a
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$8000(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_004ca
c_0051a:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_24:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_25:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_0055e
	move.w	d0,d3
c_0055e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_26
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#3,d2
	cmp.w	d1,d2
	bcc.s	c_00580
	move.w	d2,d1
c_00580:
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#2,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_005aa
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_005aa
	clr.w	d1
c_005aa:
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_26:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_27:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_005e6:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
line_28:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.PRG'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f88(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_29:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f72(a6),d0
	tst.l	d0
	bne.w	c_00666
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1688(a5)			; MOUSEON
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f88(a6),a0
	lea	-$7f76(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7fb8(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	line_30
c_00666:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7fb8(a6)
line_30:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	cmp.l	-$7fb8(a6),d1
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
	move.l	$6c(a5),$68(a5)
line_31:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	beq.w	line_38
line_32:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#4,d0
	cmp.w	d3,d0
	bcc.s	c_006e6
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_006e6:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_35
line_33:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#0,d2
	move.w	-$7f72(a6),d2
	subq.l	#4,d2
	cmp.w	d1,d2
	bcc.s	c_00718
	move.w	d2,d1
c_00718:
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_34:
	bra.w	line_37
line_35:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	47,$07,$1b,'l? Nur .PRG-Dateien k',$94,'nnen bearbeitet werden!'
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_36:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_37:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_38:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f88(a6),a1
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
	lea	-$7f88(a6),a1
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
	ble.s	c_007f2
	move.l	d1,d0
c_007f2:
	subq.l	#1,d0
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_39:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f88(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	move.w	-$7f84(a6),d0
	sub.l	-$7fdc(a6),d0
	cmp.w	d3,d0
	bcc.s	c_0081e
	move.w	d0,d3
c_0081e:
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_40:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7fb4(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7fa8(a6)
	move.l	$6c(a5),$68(a5)
line_41:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$809c,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80a4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80a8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_42:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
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
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
line_43:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00978
line_44:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f64(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_45
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$7fe0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	movea.l	-$7f58(a6),a2
	move.l	-$7fe0(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_45:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00978:
	cmp.l	(sp),d0
	ble.w	line_44
	addq.l	#4,sp
line_46:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80a0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80ac,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80b0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_47:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,'baslib',$15
	lea	-$7f60(a6),a0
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
line_48:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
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
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
line_49:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	moveq	#13,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00a70
c_00a4e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f54(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00a70:
	cmp.l	(sp),d0
	ble.w	c_00a4e
	addq.l	#4,sp
line_50:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01534-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_51:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00a9a:
	moveq	#0,d0
	move.w	-$7f7e(a6),d0
	tst.l	d0
	beq.w	line_55
line_52:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f82(a6),a1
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
	lea	-$7f82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7fdc(a6),d2
	subq.l	#1,d2
	cmp.w	d1,d2
	bcc.s	c_00aea
	move.w	d2,d1
c_00aea:
	lea	-$7f7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7fdc(a6),d2
	addq.l	#1,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_00b18
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_00b18
	clr.w	d1
c_00b18:
	lea	-$7f82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_53:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01b1c-code).l
	lea	-$7f76(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f78(a6),d0
	tst.l	d0
	beq.w	line_54
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f7c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01534-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
line_54:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_00a9a
line_55:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$140,-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
line_56:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fb8(a6)
	move.l	-$7f98(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fb8(a6),d0
	bra.w	c_00bcc
c_00bae:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fb8(a6)
c_00bcc:
	cmp.l	(sp),d0
	ble.w	c_00bae
	addq.l	#4,sp
line_57:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	-$7f66(a6),d0
	tst.l	d0
	beq.w	line_60
line_58:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	moveq	#3,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_00c6c
c_00c00:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f6a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14d8(a5)			; UPPER$
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7ff8(a6),d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_00c26
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_00c26
	clr.w	d3
c_00c26:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_00c2e
	move.w	d0,d3
c_00c2e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'J'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_00c5e
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	move.l	d0,-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_00c5e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00c6c:
	cmp.l	(sp),d0
	ble.w	c_00c00
	addq.l	#4,sp
line_59:
	bra.w	line_66
line_60:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#24,d0
	moveq	#10,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'Hilfe: [HELP]-Taste!',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_61:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#21,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_62:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	39,'Unterbrechen mit Ctrl-C erlaubt   (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$141,-(sp)
	jsr	(c_01c7e-code).l
	lea	$a(sp),sp
line_63:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	39,'Zeicheneingabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$142,-(sp)
	jsr	(c_01c7e-code).l
	lea	$a(sp),sp
line_64:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	39,'Zeichenausgabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$143,-(sp)
	jsr	(c_01c7e-code).l
	lea	$a(sp),sp
line_65:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_66:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#16,d0
	move.l	d0,-(sp)
	movea.l	-$7f60(a6),a0
	move.w	$2(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	lsl.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f60(a6),a0
	move.w	$4(a0),d0
	ext.l	d0
	move.l	d0,d2
	move.l	(sp)+,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7fa0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd8(a6)
line_67:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd4(a6)
	move.l	-$7fa0(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00dfc
	divs.w	d1,d0
	bvs.s	c_00dfc
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00e04
c_00dfc:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00e04:
	move.l	d0,-(sp)
	move.l	-$7fd4(a6),d0
	bra.w	c_00e70
line_68:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd8(a6),d0
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f5c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f54(a6),a2
	move.l	-$7fd4(a6),d0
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
	beq.w	line_69
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	addq.l	#1,-$7fd8(a6)
line_69:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd4(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fd4(a6)
c_00e70:
	cmp.l	(sp),d0
	ble.w	line_68
	addq.l	#4,sp
line_70:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fd4(a6)
	move.l	-$7fa0(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00ea4
	divs.w	d1,d0
	bvs.s	c_00ea4
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00eac
c_00ea4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00eac:
	move.l	d0,-(sp)
	move.l	-$7fd4(a6),d0
	bra.w	c_01196
line_71:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	line_92
line_72:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f54(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_89
line_73:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0
	subq.l	#6,d0
	bne.w	line_84
line_74:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7fc8(a6)
line_75:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fc8(a6)
	bne.w	line_76
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(B16-code).l
line_76:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#127,d0
	cmp.l	-$7fc8(a6),d0
	bge.w	line_77
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	subi.l	#$100,-$7fc8(a6)
line_77:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fc8(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00fb2
	divs.w	d1,d0
	bvs.s	c_00fb2
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00fba
c_00fb2:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00fba:
	move.l	d0,d1
	move.l	-$7fd4(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fac(a6)
	bne.w	line_81
line_79:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)
line_80:
	bra.w	line_83
line_81:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	moveq	#-1,d1
	addq.b	#1,d1
	and.l	d0,d1
	move.l	-$7fac(a6),d2
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7f60(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_83:
	bra.w	line_88
line_84:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

B16:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f60(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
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
	addq.l	#1,-$7fd4(a6)
line_86:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fc8(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_010fc
	divs.w	d1,d0
	bvs.s	c_010fc
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_01104
c_010fc:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_01104:
	add.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	movea.l	-$7f60(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_88:
	bra.w	line_91
line_89:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7fd4(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f60(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f50(a6),a2
	move.l	-$7fd4(a6),d0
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
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_92:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd4(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fd4(a6)
c_01196:
	cmp.l	(sp),d0
	ble.w	line_71
	addq.l	#4,sp
line_93:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd8(a6),d0
	add.l	d0,d0
	move.l	d0,-$7fc0(a6)
line_94:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f50(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	line_98
line_95:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_011e8
	divs.w	d1,d0
	bvs.s	c_011e8
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_011f0
c_011e8:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_011f0:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-$7fe8(a6)
line_96:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe8(a6),d0
	move.l	d0,-$7ff8(a6)
	move.l	-$7fd8(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_01252
c_0121c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f60(a6),a2
	move.l	-$7ff8(a6),d0
	dc.w	$d0bc,$0000,$09c0		; add.l	#$9c0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f60(a6),a2
	move.l	-$7ff8(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_01252:
	cmp.l	(sp),d0
	ble.w	c_0121c
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	subi.l	#$1380,-$7fc0(a6)
line_97:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_98:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	swap	d0
	ext.l	d0
	movea.l	-$7f60(a6),a0
	move.w	d0,$2(a0)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	ext.l	d0
	movea.l	-$7f60(a6),a0
	move.w	d0,$4(a0)
line_99:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb4(a6),-(sp)
	jsr	(c_023a2-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa4(a6),-(sp)
	move.l	-$7fa8(a6),-(sp)
	jsr	(c_02332-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fa4(a6)
line_100:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0249e-code).l
	lea	$c(sp),sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7fb0(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0241c-code).l
	lea	$c(sp),sp
line_101:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f60(a6),a0
	move.w	d0,$6(a0)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f60(a6),a0
	move.w	d0,$8(a0)
line_102:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f60(a6),a0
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
	move.l	-$7fc0(a6),-(sp)
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_0252c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fc0(a6)
	addq.l	#4,sp
line_103:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_104:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$ea60,-$7fc0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	-$7fc0(a6),-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0249e-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fc0(a6)
	addq.l	#4,sp
line_105:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),-$7fbc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	-$7fbc(a6),-(sp)
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_0252c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fbc(a6)
	addq.l	#4,sp
line_106:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc0(a6),d0
	cmp.l	-$7fbc(a6),d0
	beq.w	line_107
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_0266c-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#61,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_107:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7fc0(a6)
	bne.w	line_104
line_108:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_025b2-code).l
	move.l	(sp)+,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_025b2-code).l
	move.l	(sp)+,-$7fa4(a6)
line_109:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb4(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fb4(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fc8(a6)
line_110:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#-36,d0
	cmp.l	-$7fc8(a6),d0
	bne.w	c_014bc
line_111:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#6,d0
	move.l	d0,-$7ff8(a6)
	moveq	#32,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_0148c
c_0146a:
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
c_0148c:
	cmp.l	(sp),d0
	ble.w	c_0146a
	addq.l	#4,sp
line_112:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb4(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fb4(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fc8(a6)
line_113:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_014bc:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc8(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
line_114:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	movem.l	(sp)+,d2-d3
	jsr	$17b4(a5)			; NAME old$ AS new$: old$ in d2 and d3, new$ in d0 and d1
	move.l	$6c(a5),$68(a5)
line_115:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_116:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01526:
	lea	-$7f6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_01534:
	lea	$4(sp),a1
	lea	-$7f70(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01526(pc)
	move.l	$6c(a5),$68(a5)
line_117:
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
	ble.s	c_015bc
	move.l	d1,d0
c_015bc:
	move.l	d0,-$7fdc(a6)
	move.l	$6c(a5),$68(a5)
line_118:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d4
	move.w	-$7f6c(a6),d4
	sub.l	-$7fdc(a6),d4
	addq.l	#2,d4
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_119
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_119:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	moveq	#0,d0
	move.w	-$7f6c(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_0166a
c_01638:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	add.l	-$7fb0(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	-$7f70(a6),a2
	move.l	-$7ff8(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_0166a:
	cmp.l	(sp),d0
	ble.w	c_01638
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	add.l	-$7fb0(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)
line_120:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb0(a6),-(sp)
	jsr	(c_023a2-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7fc4(a6)
line_121:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0249e-code).l
	lea	$c(sp),sp
line_122:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7fb0(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0241c-code).l
	lea	$c(sp),sp
line_123:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0249e-code).l
	lea	$c(sp),sp
line_124:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	#$1,-(sp)
	move.l	-$7fb0(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7fb0(a6),d2
	addq.l	#8,d2
	movea.l	d2,a0
	move.l	(a0),d2
	move.l	-$7fb0(a6),d3
	addq.l	#4,d3
	movea.l	d3,a0
	move.l	(a0),d3
	move.l	-$7fb0(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0241c-code).l
	lea	$c(sp),sp
line_125:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fc0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),-(sp)
	move.l	-$7fc0(a6),-(sp)
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_0249e-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7fc0(a6)
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_025b2-code).l
	move.l	(sp)+,-$7fc4(a6)
line_126:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#40,d0
	cmp.l	-$7fc0(a6),d0
	beq.w	line_127
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,$07,$1b,'l? '
	jsr	$13e0(a5)
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,': Library-Tabelle fehlt.',$00
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$1390(a5)			; END
line_127:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fb8(a6)
	move.l	#$13f,d0
	move.l	d0,-(sp)
	move.l	-$7fb8(a6),d0
	bra.w	c_0186c
c_0181e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#3,d1
	move.l	-$7fb8(a6),d0
	lsr.l	d1,d0
	add.l	-$7fb0(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	-$7fb8(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0185e
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0185e:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fb8(a6)
c_0186c:
	cmp.l	(sp),d0
	ble.w	c_0181e
	addq.l	#4,sp
line_128:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_129:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_130:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_0189c
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_0189c:
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_018a4
	move.w	d0,d3
c_018a4:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_134
line_131:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#3,d2
	cmp.w	d1,d2
	bcc.s	c_018d4
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_018d4:
	jsr	$154c(a5)			; VAL
	jsr	$1394(a5)			; double to long
	move.l	d0,-$8000(a6)
	move.l	$6c(a5),$68(a5)
line_132:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),d0
	tst.l	d0
	beq.w	line_133
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$8000(a6),-$7f98(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#0,d2
	move.w	-$7f72(a6),d2
	subq.l	#4,d2
	cmp.w	d1,d2
	bcc.s	c_01918
	move.w	d2,d1
c_01918:
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01b1c-code).l
	lea	-$7f70(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_133:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_134:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_135:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_136:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_0197a
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_0197a:
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_01982
	move.w	d0,d3
c_01982:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_143
line_137:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#3,d4
	cmp.w	d1,d4
	bcc.s	c_019c0
	sub.w	d1,d4
	ext.l	d4
	sub.l	d4,d0
	add.w	d4,d1
c_019c0:
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_019c8
	move.w	d4,d1
c_019c8:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_138
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)
line_138:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#2,d4
	cmp.w	d1,d4
	bcc.s	c_01a0c
	sub.w	d1,d4
	ext.l	d4
	sub.l	d4,d0
	add.w	d4,d1
c_01a0c:
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01a14
	move.w	d4,d1
c_01a14:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_139
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)
line_139:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01a58
	sub.w	d1,d4
	ext.l	d4
	sub.l	d4,d0
	add.w	d4,d1
c_01a58:
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01a60
	move.w	d4,d1
c_01a60:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_140
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(NIX-code).l
	move.l	$6c(a5),$68(a5)
line_140:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#3,d2
	cmp.w	d1,d2
	bcc.s	c_01a96
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_01a96:
	lea	-$7f6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#0,d2
	move.w	-$7f72(a6),d2
	subq.l	#4,d2
	cmp.w	d1,d2
	bcc.s	c_01abe
	move.w	d2,d1
c_01abe:
	lea	-$7f76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_141:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01b1c-code).l
	lea	-$7f70(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_142:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_143:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

NIX:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_145:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01b06:
	lea	$10(sp),a1
	lea	-$7f70(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_01b1c:
	lea	$4(sp),a1
	lea	-$7f70(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01b06(pc)
	move.l	$6c(a5),$68(a5)
line_146:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01b44:
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_01b5e
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01b5e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d1
	move.l	d1,-(sp)
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_01b86
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01b86:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_147
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#0,d2
	move.w	-$7f6c(a6),d2
	subq.l	#1,d2
	cmp.w	d1,d2
	bcc.s	c_01bc0
	move.w	d2,d1
c_01bc0:
	lea	-$7f70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_01b44
line_147:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01bda:
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_01bee
	move.w	d0,d3
c_01bee:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d1
	move.l	d1,-(sp)
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_01c10
	move.w	d0,d3
c_01c10:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	(sp)+,d1
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_148
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	moveq	#2,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_01c4c
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_01c4c
	clr.w	d1
c_01c4c:
	lea	-$7f70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_01bda
line_148:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_149:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01c6c:
	lea	-$7f6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,-$7ff4(a6)
	rts
c_01c7e:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7f70(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01c6c(pc)
	move.l	$6c(a5),$68(a5)
line_150:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f5c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_158
line_151:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

SELECT:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#10,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	lea	-$7f70(a6),a1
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
	lea	-$7f94(a6),a2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'U+J+Nsb'
	moveq	#1,d2
	moveq	#95,d3
	moveq	#0,d4
	jsr	$149c(a5)			; INPUT USING
	move.l	d0,-$7f9c(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
line_153:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#16,d0
	move.l	-$7f9c(a6),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	moveq	#98,d1
	sub.l	d1,d0
	bne.w	line_154
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_01e50-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),d5
	dc.w	$9abc,$0000,$0140		; sub.l	#$140,d5
	subq.l	#1,d5
	bne.s	c_01d86
	jsr	(HELP1-code).l
	bra.s	c_01d90
c_01d86:
	subq.l	#1,d5
	bne.s	c_01d92
	jsr	(HELP2-code).l
c_01d90:
	bra.s	c_01d9c
c_01d92:
	subq.l	#1,d5
	bne.s	c_01d9c
	jsr	(HELP3-code).l
c_01d9c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_01ea4-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(SELECT-code).l
line_154:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'J'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	sne	d1
	move.l	d1,-(sp)
	lea	-$7f94(a6),a1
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
	tst.l	d0
	beq.w	line_155
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jmp	(SELECT-code).l
	move.l	$6c(a5),$68(a5)
line_155:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	lea	-$7f94(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'J'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_156
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
line_156:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	jsr	$13e8(a5)
line_157:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_158:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_159:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01e50:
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
	move.l	-$7fb0(a6),d0
	movea.l	d0,a1
	moveq	#0,d4
	move.l	d3,d5
	moveq	#3,d0
	jsr	$13bc(a5)			; BITBLT
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,$1b,'j',$1b,'E',$1b,'e',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_160:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_01ea4:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f94(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'f',$1b,'k',$16
	jsr	$13e0(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fb0(a6),d0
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
	jsr	$13c0(a5)			; BITBLT
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_161:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP1:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	64,'Wollen Sie es in Ihrem Programm erlauben, da',$9e,' man mit [CTRL]-[C]',$00
	jsr	$13e8(a5)
line_163:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	66,'das gesamte Programm unterbrechen kann? Wenn ja, so geben Sie hier',$00
	jsr	$13e8(a5)
line_164:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,$27,'J',$27,' ein.',$00
	jsr	$13e8(a5)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d1
	jsr	$13e8(a5)
line_165:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	53,'P.S.: Im Batch-Betrieb kann man diese Fragen umgehen:'
	jsr	$13e8(a5)
line_166:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'CUTLIB GEMDEMO -NJJ'
	jsr	$13e8(a5)
line_167:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_168:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP3:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeichenausgabe'
	jsr	$13e8(a5)
line_170:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)
line_171:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	66,'Die zus',$84,'tzlichen Features sind z.B. das Setzen von Rahmen; Zeichen',$00
	jsr	$13e8(a5)
line_172:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'einf',$81,'gen/l',$94,'schen; das Verbinden von Zeilen im SCREEN 0; die Abfrage von'
	jsr	$13e8(a5)
line_173:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,'CSRLIN und POS(0); HCOPY TEXT.',$00
	jsr	$13e8(a5)
line_174:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_175:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing

HELP2:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeicheneingabe'
	jsr	$13e8(a5)
line_177:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)
line_178:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	68,'Die zus',$84,'tzlichen Features sind z.B. ON HELP GOSUB; OPEN ',$27,'K',$27,'; CTRL-C;',$00
	jsr	$13e8(a5)
line_179:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	54,'L',$94,'schen des Buffers mit [Alternate]-[Control]; KEY n=.',$00
	jsr	$13e8(a5)
line_180:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_181:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_022d4:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_022da:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_022d4(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	tst.l	-$7ff4(a6)
	bge.w	c_02316
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	jsr	(c_0266c-code).l
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff4(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0
	sub.l	d1,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02316:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_182:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02320:
	lea	$14(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fd0(a6)
	rts
c_02332:
	lea	$4(sp),a1
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02320(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#60,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fcc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_183:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0238c:
	lea	$1c(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fe4(a6)
	move.l	(sp)+,-$7fd0(a6)
	rts
c_023a2:
	lea	$4(sp),a1
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0238c(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#61,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fcc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_184:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02406:
	move.l	(sp)+,-$7fe4(a6)
	lea	$14(sp),a1
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fcc(a6)
	rts
c_0241c:
	lea	$4(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02406(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fcc(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fdc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fdc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#66,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$a(sp),sp
	move.l	d0,-$7fdc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_185:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02488:
	move.l	(sp)+,-$7fdc(a6)
	lea	$14(sp),a1
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fcc(a6)
	rts
c_0249e:
	lea	$4(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02488(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fdc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fcc(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fd0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd0(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_186:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02516:
	move.l	(sp)+,-$7fdc(a6)
	lea	$14(sp),a1
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fcc(a6)
	rts
c_0252c:
	lea	$4(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fd0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fdc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02516(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fdc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fdc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd0(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fcc(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fd0(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fd0(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_187:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_025a4:
	lea	$c(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_025b2:
	lea	$4(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_025a4(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_025d0
c_025ca:
	move.l	(sp)+,-$7fc8(a6)
	rts
c_025d0:
	move.l	-$7fc8(a6),-(sp)
	pea	c_025ca(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc8(a6),-(sp)
	jsr	(c_022da-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fcc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_188:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02614:
	lea	$c(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_02622:
	lea	$4(sp),a1
	lea	-$7fcc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_02614(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),d0
	tst.l	d0
	beq.w	c_02662
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fcc(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	moveq	#0,d0
	move.l	d0,-$7fcc(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_02662:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_189:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0266c:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fc4(a6),-(sp)
	jsr	(c_02622-code).l
	move.l	(sp)+,-$7fc4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_02622-code).l
	move.l	(sp)+,-$7fa4(a6)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	rts
line_190:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
c_0269a:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_026a0:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0269a(pc)
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	bra.w	c_026be
c_026b8:
	move.l	(sp)+,-$7ff8(a6)
	rts
c_026be:
	move.l	-$7ff8(a6),-(sp)
	pea	c_026b8(pc)
line_191:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f5c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_197
line_192:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f5c(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)
line_193:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f58(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,-$7ff8(a6)
	movea.l	-$7f58(a6),a2
	move.l	-$7ff4(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ff8(a6),d0
	bra.w	c_02784
line_194:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f5c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f64(a6),a2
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
	bne.w	line_195
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	movea.l	-$7f64(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(c_026a0-code).l
	addq.l	#4,sp
line_195:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_02784:
	cmp.l	(sp),d0
	ble.w	line_194
	addq.l	#4,sp
line_196:
	jsr	$1388(a5)			; between statements (multitasking, TRON): nothing
line_197:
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
	dc.b	29,5,98,0,0,0,198,87,28,16,20,75,88,34,34,232,0,174,12,15,18,49,23,20
	dc.b	17,18,9,86,234,15,18,14,37,24,11,102,114,81,38,38,54,0,70,12,6,6,5,5
	dc.b	39,25,0,0,106,64,61,65,71,71,51,62,9,116
relocations_end:

block9:
	dc.b	$0d,'h`',$07,'  ',$04,$03,' @T',$c0,$00,'@K',$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$27,$10,$00,$00,$00,$00,$00,$00
	dc.b	$00,$08,$00,$00,$00,$00,$00,$00
block9_end:
data_end:

; Bytes after the program in the file (no relocation table follows, the program being marked absolute).
	dc.b	$1a

	end
