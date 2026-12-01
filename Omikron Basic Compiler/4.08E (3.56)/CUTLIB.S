; CUTLIB.PRG  -  the CUTLIB of OMIKRON.BASIC Compiler Version 4.08E
;
; Devpac source of the linker, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives CUTLIB.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Ftos -o CUTLIB.PRG CUTLIB.S
;
; Its programs load BASLIB_4 (4.06), or CUTLIB links OMIKRON.BASLIB 3.56 (BASLIB35, FPULIB35) into them; from the
; OMIKRON.BASIC 4.0 disk 1.
;
; CUTLIB links the runtime library into a program the compiler wrote, keeping only the routines the program
; calls, so that it runs without loading the library.  It is a compiled Omikron BASIC program
; too, laid out as COMPILER.PRG is (its start-up loads BASLIB_4).
;
; The 4.08E (3.56) and 4.08E (3.57) folders hold the same COMPILER.PRG and CUTLIB.PRG (only the libraries differ),
; so their sources are the same.


	section	text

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
	dc.b	'BASLIB35',$00
text_end:

	section	data

; The compiled program.  Its header: the lengths of its parts (code, line table, procedure table, relocation
; list, ..., block 9), then the flags word and the serial number of the compiler copy.
data_header:
	dc.l	code_end-code			; the code
	dc.l	line_table_end-line_table	; the line table
	dc.l	proc_table_end-proc_table	; the procedure table
	dc.l	relocations_end-relocations	; the relocation list (block 3)
	dc.l	$0
	dc.l	$0
	dc.l	$94
	dc.l	$3c
	dc.l	$18
	dc.l	block9_end-block9		; block 9
	dc.l	$217e				; the offset in the code after END
	dc.w	$0001,$0049			; flags; the serial number of the compiler copy

code:
line_0:
	bra.s	line_ffff
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$01,'_OMIKRO' ; the version text
	dc.b	'N.Compiler'
line_ffff:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'f',$1b,'v',$16
	jsr	$13e0(a5)
	move.l	#$ea60,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7f84(a6)
	moveq	#-1,d0
	move.l	d0,-$7f70(a6)
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$7ffc(a6)
	move.l	-$7f84(a6),-$8000(a6)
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
	move.l	d0,-$7fa4(a6)
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_000a0:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_000e4
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$8000(a6)
	bra.w	c_000a0
c_000e4:
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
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
	move.l	-$7ff0(a6),d0
	tst.l	d0
	beq.w	c_00588
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fec(a6)
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	move.l	-$7fec(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_001a4
c_00160:
	lea	-$7f42(a6),a1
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
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_001a4:
	cmp.l	a3,d0
	ble.w	c_00160
	movea.l	(sp)+,a3
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f3c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
c_001d0:
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7f3e(a6),d0
	move.l	d0,-$7f94(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#7,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_001f6
	moveq	#0,d0
c_001f6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$14d8(a5)			; UPPER$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' -NOINF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_00262
	moveq	#0,d1
	move.w	-$7f3e(a6),d1
	subq.l	#7,d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f3c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fd4(a6)
c_00262:
	move.l	$6c(a5),$68(a5)
	jsr	(c_01ad0-code).l
	jsr	(c_01a1a-code).l
	moveq	#0,d0
	move.w	-$7f3e(a6),d0
	cmp.l	-$7f94(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_001d0
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd8(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd8(a6),d0
	tst.l	d0
	beq.w	c_00306
	move.l	-$7fd8(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f5a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd8(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_00306:
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f3c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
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
	lea	-$7f42(a6),a1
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
	ble.s	c_0038a
	move.l	d1,d0
c_0038a:
	subq.l	#1,d0
	move.l	d0,-$7fd8(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7f3e(a6),d1
	sub.l	-$7fd8(a6),d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd8(a6),d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_003ca
	moveq	#0,d0
c_003ca:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_003fa
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_003fa
	clr.w	d3
c_003fa:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_00402
	move.w	d0,d3
c_00402:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_00504
	lea	-$7f6c(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$7ffc(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7f6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7f84(a6),-$8000(a6)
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
	move.l	d0,-$7fa4(a6)
	move.l	-$7ffc(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0049c:
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_004e0
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$8000(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$8000(a6)
	bra.w	c_0049c
c_004e0:
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_00504:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0055c
	moveq	#3,d1
	moveq	#1,d0
	lea	-$7f66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7f6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0055c:
	move.l	$6c(a5),$68(a5)
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_00588:
	jsr	$1688(a5)			; MOUSEON
	jsr	$168c(a5)			; MOUSEOFF
	lea	-$7f66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.PRG'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f60(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7f3e(a6),d0
	tst.l	d0
	bne.w	c_005e6
	jsr	$1688(a5)			; MOUSEON
	lea	-$7f60(a6),a0
	lea	-$7f42(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7f8c(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	c_005ec
c_005e6:
	moveq	#1,d0
	move.l	d0,-$7f8c(a6)
c_005ec:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	cmp.l	-$7f8c(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7f3e(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0061a
	jsr	$1390(a5)			; END
c_0061a:
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_006e4
	moveq	#4,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0064e
	moveq	#0,d0
c_0064e:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0068e
	moveq	#0,d1
	move.w	-$7f3e(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_006de
c_0068e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	47,$07,$1b,'l? Nur .PRG-Dateien k',$94,'nnen bearbeitet werden!'
	jsr	$13e0(a5)
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_006de:
	move.l	$6c(a5),$68(a5)
c_006e4:
	lea	-$7f60(a6),a1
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
	lea	-$7f60(a6),a1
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
	ble.s	c_00744
	move.l	d1,d0
c_00744:
	subq.l	#1,d0
	move.l	d0,-$7fd8(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7f5c(a6),d1
	sub.l	-$7fd8(a6),d1
	moveq	#1,d0
	lea	-$7f60(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7f88(a6)
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$1504(a5)			; MEMORY of a string (its copy)
	move.l	d0,-$7f7c(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$80d0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80dc,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'BASLIB35',$00
	lea	-$7f48(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7f84(a6),d2
	moveq	#28,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7f84(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	moveq	#1,d0
	moveq	#0,d2
	jsr	$180c(a5)			; SEEK channel (d0), position (d1), mode (d2: moveq #0 just before the call when left out)
	move.l	-$7f84(a6),d2
	moveq	#48,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	-$7f84(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	moveq	#100,d1
	sub.l	d1,d0
	bge.w	c_008c0
	moveq	#-1,d0
	move.l	d0,-$7f9c(a6)
c_008c0:
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#7,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_008fc
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'FPULIB35',$00
	lea	-$7f48(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_008fc:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'Linking ',$16
	jsr	$13e0(a5)
	lea	-$7f48(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,' ...',$00
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#6,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	d0,-$7fe4(a6)
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7f48(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#0,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$151c(a5)			; EOF
	tst.l	d0
	beq.w	c_009c2
	move.l	$4c2.l,d1
	moveq	#4,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_009a8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'c:\'
	lea	-$7f4e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_009be
c_009a8:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'a:\'
	lea	-$7f4e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_009be:
	bra.w	c_009d2
c_009c2:
	moveq	#0,d1
	lea	-$7f4e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_009d2:
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80d4,d0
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
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80e4,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7f4e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7f48(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7f84(a6),d2
	moveq	#28,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7f84(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fd0(a6)
	move.l	-$7f84(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fc4(a6)
	tst.l	-$7fc4(a6)
	bne.w	c_00af2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	68,$07,$1b,'l? Bitte verwenden Sie eine BAS/FPULIB der Version 3.5 oder h',$94,'her!',$16
	jsr	$13e0(a5)
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_00af2:
	cmpi.l	#$7d0,-$7fc4(a6)
	bge.w	c_00bbe
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	72,$07,$1b,'l? Eine gek',$81,'rzte BAS/FPULIB kann nicht an das Programm gebunden werden',$00
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	77,'Bitte kopieren Sie eine ungek',$81,'rzte Version (> 70 kByte) in dieses Verzeichnis'
	jsr	$13e8(a5)
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_00bbe:
	lea	-$7f2c(a6),a0
	move.l	a0,d1
	movea.l	d1,a0
	move.l	(a0),d1
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-$7fac(a6)
	move.l	-$7fac(a6),d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	move.l	-$7fd0(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7f84(a6),d1
	move.l	-$7fac(a6),d2
	movea.l	d1,a1
	movea.l	d2,a2
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	-$7f84(a6),d2
	moveq	#14,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7f84(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,-$7fc0(a6)
	move.l	-$7f84(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fb0(a6)
	move.l	-$7f84(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fa8(a6)
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fb8(a6)
	move.l	-$7fc0(a6),d0
	dc.w	$90bc,$0000,$000e		; sub.l	#$e,d0
	tst.l	d0
	ble.w	c_00c74
	move.l	-$7fc0(a6),d1
	dc.w	$92bc,$0000,$000e		; sub.l	#$e,d1
	moveq	#1,d0
	moveq	#0,d2
	jsr	$180c(a5)			; SEEK channel (d0), position (d1), mode (d2: moveq #0 just before the call when left out)
c_00c74:
	lea	-$7f30(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d0,d2
	move.l	-$7fa8(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	move.l	#$640,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_00cea
c_00cb0:
	movea.l	-$7f30(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	c_00ce0
	addq.l	#1,-$7fdc(a6)
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	movea.l	-$7f24(a6),a2
	move.l	-$7fdc(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_00ce0:
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00cea:
	cmp.l	a3,d0
	ble.w	c_00cb0
	movea.l	(sp)+,a3
	lea	-$7f20(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d0,d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	move.l	-$7fb8(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
	moveq	#0,d0
	move.l	d0,-$7ff8(a6)
	moveq	#13,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_00d50
c_00d36:
	movea.l	-$7f20(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_00d50:
	cmp.l	a3,d0
	ble.w	c_00d36
	movea.l	(sp)+,a3
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_0172e-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
c_00d72:
	moveq	#0,d0
	move.w	-$7f56(a6),d0
	tst.l	d0
	beq.w	c_00e36
	move.l	$6c(a5),$68(a5)
	lea	-$7f5a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd8(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd8(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f5a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f54(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd8(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7f5a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f5a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f54(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f4e(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7f50(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_00e32
	lea	-$7f54(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_0172e-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
c_00e32:
	bra.w	c_00d72
c_00e36:
	move.l	#$140,-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7f8c(a6)
	move.l	-$7f70(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7f8c(a6),d0
	bra.w	c_00e70
c_00e5a:
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
	move.l	-$7f8c(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7f8c(a6)
c_00e70:
	cmp.l	a3,d0
	ble.w	c_00e5a
	movea.l	(sp)+,a3
	move.l	-$7f9c(a6),d0
	tst.l	d0
	beq.w	c_00e90
	move.l	#$146,-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
c_00e90:
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	c_00ea8
	move.l	#$141,-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
c_00ea8:
	tst.l	-$7fd4(a6)
	bne.w	c_00ebe
	move.l	#$13f,-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
c_00ebe:
	moveq	#16,d0
	move.l	d0,-(sp)
	movea.l	-$7f2c(a6),a0
	move.w	$2(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	lsl.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f2c(a6),a0
	move.w	$4(a0),d0
	ext.l	d0
	move.l	d0,d2
	move.l	(sp)+,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7f74(a6)
	moveq	#0,d0
	move.l	d0,-$7fcc(a6)
	moveq	#0,d0
	move.l	d0,-$7fc8(a6)
	move.l	-$7f74(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_00f1c
	divs.w	d1,d0
	bvs.s	c_00f1c
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_00f24
c_00f1c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_00f24:
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fc8(a6),d0
	bra.w	c_00f82
c_00f30:
	move.l	-$7fcc(a6),d0
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	movea.l	-$7f28(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f20(a6),a2
	move.l	-$7fc8(a6),d0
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
	beq.w	c_00f78
	addq.l	#1,-$7fcc(a6)
c_00f78:
	move.l	-$7fc8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fc8(a6)
c_00f82:
	cmp.l	a3,d0
	ble.w	c_00f30
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fc8(a6)
	move.l	-$7f74(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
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
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fc8(a6),d0
	bra.w	c_0124a
c_00fc6:
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	c_01240
	movea.l	-$7f20(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	c_0120a
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0
	subq.l	#6,d0
	bne.w	B16
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7fa4(a6)
	tst.l	-$7fa4(a6)
	bne.w	c_01052
	jmp	(B16-code).l
c_01052:
	moveq	#127,d0
	cmp.l	-$7fa4(a6),d0
	bge.w	c_01064
	subi.l	#$100,-$7fa4(a6)
c_01064:
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fa4(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0109e
	divs.w	d1,d0
	bvs.s	c_0109e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_010a6
c_0109e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_010a6:
	move.l	d0,d1
	move.l	-$7fc8(a6),d0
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
	move.l	d0,-$7f80(a6)
	tst.l	-$7f80(a6)
	bne.w	c_010f2
	movea.l	-$7f2c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)
	bra.w	c_0113a
c_010f2:
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	moveq	#-1,d1
	addq.b	#1,d1
	and.l	d0,d1
	move.l	-$7f80(a6),d2
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7f2c(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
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
c_0113a:
	bra.w	c_01206

B16:
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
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
	addq.l	#1,-$7fc8(a6)
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-$7fa4(a6)
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fa4(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_011c4
	divs.w	d1,d0
	bvs.s	c_011c4
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_011cc
c_011c4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_011cc:
	add.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	movea.l	-$7f2c(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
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
c_01206:
	bra.w	c_01240
c_0120a:
	movea.l	-$7f2c(a6),a2
	move.l	-$7fc8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	-$7f1c(a6),a2
	move.l	-$7fc8(a6),d0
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
c_01240:
	move.l	-$7fc8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fc8(a6)
c_0124a:
	cmp.l	a3,d0
	ble.w	c_00fc6
	movea.l	(sp)+,a3
	move.l	-$7fcc(a6),d0
	add.l	d0,d0
	move.l	d0,-$7f94(a6)
	move.l	-$7f9c(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	c_0130c
	movea.l	-$7f1c(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	c_0130c
	movea.l	-$7f2c(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0129c
	divs.w	d1,d0
	bvs.s	c_0129c
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_012a4
c_0129c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_012a4:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-$7fe8(a6)
	move.l	-$7fe8(a6),d0
	move.l	d0,-$7ff8(a6)
	move.l	-$7fcc(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_012fc
c_012ce:
	movea.l	-$7f2c(a6),a2
	move.l	-$7ff8(a6),d0
	dc.w	$d0bc,$0000,$09c0		; add.l	#$9c0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a2
	move.l	-$7ff8(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_012fc:
	cmp.l	a3,d0
	ble.w	c_012ce
	movea.l	(sp)+,a3
	subi.l	#$1380,-$7f94(a6)
c_0130c:
	move.l	-$7f94(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	swap	d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$2(a0)
	move.l	-$7f94(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$4(a0)
	move.l	-$7f98(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f88(a6),-(sp)
	jsr	(c_01e12-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7f98(a6)
	move.l	-$7f78(a6),-(sp)
	move.l	-$7f7c(a6),-(sp)
	jsr	(c_01db2-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f78(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	lea	$c(sp),sp
	move.l	-$7f84(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fd0(a6)
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7fa0(a6)
	move.l	#$1,-(sp)
	move.l	-$7f84(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01e7c-code).l
	lea	$c(sp),sp
	move.l	-$7f84(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$6(a0)
	move.l	-$7f84(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$8(a0)
	cmpi.l	#$100,-$7fd0(a6)
	bne.w	c_01418
	movea.l	-$7f2c(a6),a0
	move.w	$c(a0),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#16,d2
	move.l	d1,-(sp)
	movea.l	-$7f2c(a6),a0
	move.w	$a(a0),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsl.l	d2,d0
	add.l	-$7fa0(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fa0(a6)
c_01418:
	move.l	-$7fa0(a6),d0
	swap	d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$a(a0)
	move.l	-$7fa0(a6),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$c(a0)
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$000e		; add.l	#$e,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$e(a0)
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	-$7f2c(a6),a0
	move.w	d0,$10(a0)
	movea.l	-$7f2c(a6),a0
	move.w	#$0,$16(a0)
	movea.l	-$7f2c(a6),a0
	move.w	#$1,$18(a0)
	movea.l	-$7f2c(a6),a0
	move.w	#$0,$1a(a0)
	lea	-$7f2c(a6),a0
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
	move.l	-$7f94(a6),-(sp)
	move.l	-$7f78(a6),-(sp)
	jsr	(c_01f6c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f94(a6)
	addq.l	#4,sp
	moveq	#52,d0
	move.l	d0,-$7f94(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	-$7f94(a6),-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f94(a6)
	addq.l	#4,sp
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#96,d1
	sub.l	d1,d0
	beq.w	c_015a6
	move.l	-$7f78(a6),-(sp)
	jsr	(c_01fe2-code).l
	move.l	(sp)+,-$7f78(a6)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.TMP',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$16d4(a5)			; KILL
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	43,'Es k',$94,'nnen nur Programme ge',$27,'cutlib',$27,'t werden,'
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	49,'die mit COMPILER 3.5 oder h',$94,'her ',$81,'bersetzt wurden.'
	jsr	$13e8(a5)
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_015a6:
	move.l	#$1,-(sp)
	move.l	#$ffffffcc,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01e7c-code).l
	lea	$c(sp),sp
c_015c0:
	move.l	#$ea60,-$7f94(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	-$7f94(a6),-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f94(a6)
	addq.l	#4,sp
	move.l	-$7f94(a6),-$7f90(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	-$7f90(a6),-(sp)
	move.l	-$7f78(a6),-(sp)
	jsr	(c_01f6c-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f90(a6)
	addq.l	#4,sp
	move.l	-$7f94(a6),d0
	cmp.l	-$7f90(a6),d0
	beq.w	c_0161a
	jsr	(c_0206c-code).l
	moveq	#61,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_0161a:
	tst.l	-$7f94(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_015c0
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01fe2-code).l
	move.l	(sp)+,-$7f98(a6)
	move.l	-$7f78(a6),-(sp)
	jsr	(c_01fe2-code).l
	move.l	(sp)+,-$7f78(a6)
	move.l	-$7f88(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7f88(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fa4(a6)
	moveq	#-36,d0
	cmp.l	-$7fa4(a6),d0
	bne.w	c_016c6
	moveq	#6,d0
	move.l	d0,-$7ff8(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_0169e
c_01684:
	move.l	-$7ff8(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_0169e:
	cmp.l	a3,d0
	ble.w	c_01684
	movea.l	(sp)+,a3
	move.l	-$7f88(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7f88(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#6,sp
	move.l	d0,-$7fa4(a6)
c_016c6:
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	movem.l	(sp)+,d2-d3
	jsr	$17b4(a5)			; NAME old$ AS new$: old$ in d2 and d3, new$ in d0 and d1
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_01720:
	lea	-$7f36(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_0172e:
	lea	$4(sp),a1
	lea	-$7f3c(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01720(pc)
	move.l	$6c(a5),$68(a5)
	lea	-$7f3c(a6),a1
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
	lea	-$7f3c(a6),a1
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
	ble.s	c_017b2
	move.l	d1,d0
c_017b2:
	move.l	d0,-$7fd8(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d4
	move.w	-$7f38(a6),d4
	sub.l	-$7fd8(a6),d4
	addq.l	#2,d4
	lea	-$7f3c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_0180c
	lea	-$7f3c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7f3c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0180c:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7ff8(a6)
	moveq	#0,d0
	move.w	-$7f38(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_01854
c_0182a:
	move.l	-$7ff8(a6),d0
	add.l	-$7f84(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	-$7f3c(a6),a2
	move.l	-$7ff8(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_01854:
	cmp.l	a3,d0
	ble.w	c_0182a
	movea.l	(sp)+,a3
	move.l	-$7ff8(a6),d0
	add.l	-$7f84(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)
	move.l	-$7f98(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f84(a6),-(sp)
	jsr	(c_01e12-code).l
	addq.l	#8,sp
	move.l	(sp)+,-$7f98(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	lea	$c(sp),sp
	move.l	#$1,-(sp)
	move.l	-$7f84(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01e7c-code).l
	lea	$c(sp),sp
	move.l	-$7f84(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	lea	$c(sp),sp
	move.l	#$1,-(sp)
	move.l	-$7f84(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7f84(a6),d2
	addq.l	#8,d2
	movea.l	d2,a0
	move.l	(a0),d2
	move.l	-$7f84(a6),d3
	addq.l	#4,d3
	movea.l	d3,a0
	move.l	(a0),d3
	move.l	-$7f84(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01e7c-code).l
	lea	$c(sp),sp
	move.l	-$7f84(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7f94(a6)
	move.l	-$7f84(a6),-(sp)
	move.l	-$7f94(a6),-(sp)
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01eee-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7f94(a6)
	addq.l	#4,sp
	move.l	-$7f98(a6),-(sp)
	jsr	(c_01fe2-code).l
	move.l	(sp)+,-$7f98(a6)
	tst.l	-$7f94(a6)
	bne.w	c_019b8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,$07,$1b,'l? '
	jsr	$13e0(a5)
	lea	-$7f3c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,': Library-Tabelle fehlt.',$00
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7f6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; END
c_019b8:
	moveq	#0,d0
	move.l	d0,-$7f8c(a6)
	move.l	-$7f94(a6),d0
	lsl.l	#3,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7f8c(a6),d0
	bra.w	c_01a10
c_019d2:
	moveq	#3,d1
	move.l	-$7f8c(a6),d0
	lsr.l	d1,d0
	add.l	-$7f84(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	-$7f8c(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_01a06
	move.l	-$7f8c(a6),-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
c_01a06:
	move.l	-$7f8c(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7f8c(a6)
c_01a10:
	cmp.l	a3,d0
	ble.w	c_019d2
	movea.l	(sp)+,a3
	rts
c_01a1a:
	moveq	#5,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01a2a
	moveq	#0,d0
c_01a2a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_01a3c
	move.w	d0,d3
c_01a3c:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01ac8
	moveq	#3,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01a5c
	moveq	#0,d0
c_01a5c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$154c(a5)			; VAL
	jsr	$1394(a5)			; double to long
	move.l	d0,-$8000(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$8000(a6),d0
	tst.l	d0
	beq.w	c_01ac8
	move.l	-$8000(a6),-$7f70(a6)
	moveq	#0,d1
	move.w	-$7f3e(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f3c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
c_01ac8:
	move.l	$6c(a5),$68(a5)
	rts
c_01ad0:
	moveq	#5,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01ae0
	moveq	#0,d0
c_01ae0:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_01af2
	move.w	d0,d3
c_01af2:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01c36
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01b20
	moveq	#0,d0
c_01b20:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01b2e
	move.w	d4,d1
c_01b2e:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_01b40
	jmp	(NIX-code).l
c_01b40:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01b64
	moveq	#0,d0
c_01b64:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01b72
	move.w	d4,d1
c_01b72:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_01b84
	jmp	(NIX-code).l
c_01b84:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01ba8
	moveq	#0,d0
c_01ba8:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	c_01bb6
	move.w	d4,d1
c_01bb6:
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_01bc8
	jmp	(NIX-code).l
c_01bc8:
	move.l	$6c(a5),$68(a5)
	moveq	#3,d1
	lea	-$7f42(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01bde
	moveq	#0,d0
c_01bde:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f36(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7f3e(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7f42(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f42(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7f42(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_01c54-code).l
	lea	-$7f3c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
c_01c36:
	move.l	$6c(a5),$68(a5)

NIX:
	rts
c_01c3e:
	lea	$10(sp),a1
	lea	-$7f3c(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_01c54:
	lea	$4(sp),a1
	lea	-$7f3c(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_01c3e(pc)
	move.l	$6c(a5),$68(a5)
c_01c78:
	moveq	#1,d1
	lea	-$7f3c(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01c88
	moveq	#0,d0
c_01c88:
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
	lea	-$7f3c(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_01cb0
	moveq	#0,d0
c_01cb0:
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
	beq.w	c_01cfe
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7f38(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f3c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f3c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_01c78
c_01cfe:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f3c(a6),a2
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
	lea	-$7f3c(a6),a2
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
	beq.w	c_01d6a
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7f3c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7f3c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_01cfe
c_01d6a:
	rts
c_01d6c:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_01d72:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01d6c(pc)
	tst.l	-$7ff4(a6)
	bge.w	c_01d9e
	jsr	(c_0206c-code).l
	move.l	-$7ff4(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0
	sub.l	d1,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_01d9e:
	rts
c_01da0:
	lea	$14(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fbc(a6)
	rts
c_01db2:
	lea	$4(sp),a1
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01da0(pc)
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#60,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fb4(a6)
	move.l	-$7fb4(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	rts
c_01dfc:
	lea	$1c(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fe0(a6)
	move.l	(sp)+,-$7fbc(a6)
	rts
c_01e12:
	lea	$4(sp),a1
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01dfc(pc)
	move.l	-$7fe0(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#61,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fb4(a6)
	move.l	-$7fb4(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	rts
c_01e66:
	move.l	(sp)+,-$7fe0(a6)
	lea	$14(sp),a1
	lea	-$7fd8(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fb4(a6)
	rts
c_01e7c:
	lea	$4(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fd8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe0(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01e66(pc)
	move.l	-$7fe0(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fb4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fd8(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd8(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#66,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$a(sp),sp
	move.l	d0,-$7fd8(a6)
	move.l	-$7fd8(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	rts
c_01ed8:
	move.l	(sp)+,-$7fd8(a6)
	lea	$14(sp),a1
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fb4(a6)
	rts
c_01eee:
	lea	$4(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fd8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01ed8(pc)
	move.l	-$7fd8(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd8(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fb4(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fbc(a6)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	rts
c_01f56:
	move.l	(sp)+,-$7fd8(a6)
	lea	$14(sp),a1
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fb4(a6)
	rts
c_01f6c:
	lea	$4(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbc(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fd8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01f56(pc)
	move.l	-$7fd8(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fd8(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fbc(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fb4(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	lea	$c(sp),sp
	move.l	d0,-$7fbc(a6)
	move.l	-$7fbc(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	rts
c_01fd4:
	lea	$c(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_01fe2:
	lea	$4(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_01fd4(pc)
	bra.w	c_01ffc
c_01ff6:
	move.l	(sp)+,-$7fa4(a6)
	rts
c_01ffc:
	move.l	-$7fa4(a6),-(sp)
	pea	c_01ff6(pc)
	move.l	-$7fb4(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	d0,-$7fa4(a6)
	move.l	-$7fa4(a6),-(sp)
	jsr	(c_01d72-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7fb4(a6)
	rts
c_0202c:
	lea	$c(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0203a:
	lea	$4(sp),a1
	lea	-$7fb4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0202c(pc)
	move.l	-$7fb4(a6),d0
	tst.l	d0
	beq.w	c_0206a
	move.l	-$7fb4(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7fb4(a6)
c_0206a:
	rts
c_0206c:
	move.l	-$7f98(a6),-(sp)
	jsr	(c_0203a-code).l
	move.l	(sp)+,-$7f98(a6)
	move.l	-$7f78(a6),-(sp)
	jsr	(c_0203a-code).l
	move.l	(sp)+,-$7f78(a6)
	rts
c_0208a:
	move.l	(sp)+,-$7ff4(a6)
	rts
c_02090:
	lea	$4(sp),a1
	lea	-$7ff4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0208a(pc)
	bra.w	c_020aa
c_020a4:
	move.l	(sp)+,-$7ff8(a6)
	rts
c_020aa:
	move.l	-$7ff8(a6),-(sp)
	pea	c_020a4(pc)
	cmpi.l	#$146,-$7ff4(a6)
	bne.w	c_020c8
	tst.l	-$7f9c(a6)
	bne.w	c_020c8
	rts
c_020c8:
	movea.l	-$7f28(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_02178
	movea.l	-$7f28(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)
	movea.l	-$7f24(a6),a2
	move.l	-$7ff4(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,-$7ff8(a6)
	movea.l	-$7f24(a6),a2
	move.l	-$7ff4(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7ff8(a6),d0
	bra.w	c_02170
c_02124:
	movea.l	-$7f28(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7f30(a6),a2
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
	bne.w	c_02166
	movea.l	-$7f30(a6),a2
	move.l	-$7ff8(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(c_02090-code).l
	addq.l	#4,sp
c_02166:
	move.l	-$7ff8(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7ff8(a6)
c_02170:
	cmp.l	a3,d0
	ble.w	c_02124
	movea.l	(sp)+,a3
c_02178:
	rts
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
	dc.w	$ffff
	dc.l	line_ffff-code
line_table_end:

; The procedure and label table: each name (8 bytes) and its offset in the code.
proc_table:
	dc.b	'B16',$00,$00,$00,$00,$00
	dc.l	B16-code
	dc.b	'NIX',$00,$00,$00,$00,$00
	dc.l	NIX-code
proc_table_end:

; The relocation list: the offset in the code of the first long the runtime adds the code's address to, then
; the step in words to each next one (0: 255 words on, no long there).
relocations:
	dc.l	$1ba
	dc.b	70,18,3,82,0,0,0,0,0,46,69,27,12,17,21,12,11,203,0,125,10,13,32,123
	dc.b	16,21,98,15,16,13,16,7,71,216,13,16,12,35,20,9,89,89,69,34,34,46,182,52
	dc.b	53,57,63,63,41,42,7,112
relocations_end:

block9:
	dc.b	$0c,$08,'`',$07,$00,' ',$04,$03,$00,'AP',$c0,' @',$0b,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,'g',$00,$08,$00,$00,$00,$00,$00
	dc.b	$00,$08,$00,$04,$06,$00,$00,$81,$00,$00,$00,$00
block9_end:
data_end:

	section	bss
bss_start:
	ds.b	228

	end
