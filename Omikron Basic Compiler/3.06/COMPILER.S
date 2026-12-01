; COMPILER.PRG  -  OMIKRON.BASIC Compiler V3.06
;
; Devpac source of the compiler, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives COMPILER.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o COMPILER.PRG COMPILER.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB_3 (OMIKRON.BASLIB 3.05).
;
; The compiler is itself a compiled Omikron BASIC program.  Its text segment is the start-up every program of the
; compiler has when it does not carry its library: it loads the runtime (BASLIB_3) from the program's folder (or C:\,
; ..\, A:\) and jumps into it.  The data segment is the compiled program: a header (the lengths of its parts),
; the code, the line table (line number and code offset), the procedure and label table (name and code offset),
; the relocation list the runtime applies to the code, and block 9.  In the code a5 points at the runtime
; (jsr d(a5) calls routine (d-$1388)/4; the comments name what the call does, after the 3.x and 4.x
; library), a6 at the variables, which are
; d16(a6); a procedure takes its parameters on the stack, saving the variables they go into and restoring them
; on return; a string constant follows jsr $13ec(a5) (length byte, text, an even pad); move.l $6c(a5),$68(a5)
; frees the string temporaries.
;
; Labels: the names in the procedure and label table where there are any (BEFxx compiles the statement token $xx,
; FUNxx the function or operand $xx); line_n where a source line starts; c_xxxxx (the offset in the code)
; otherwise.  Addresses in comments are offsets in the code, the data segment's offset + $30.
;
; Names that are 4.08E's (from its procedure and label table) are on the routines whose code is the same.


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
	dc.l	$14
	dc.l	$6
	dc.l	$350
	dc.l	$48
	dc.l	$58
	dc.l	block9_end-block9		; block 9
	dc.l	$126				; the offset in the code after END
	dc.w	$0001,$0049			; flags; the serial number of the compiler copy

code:
line_0:
	moveq	#-1,d1
	jsr	$1534(a5)
	move.l	d0,d1
	move.l	d1,-(sp)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	move.l	(sp)+,d1
	add.l	d1,d0
	dc.w	$90bc,$0000,$4794		; sub.l	#$4794,d0
	jsr	$13a0(a5)			; long to single
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$d9999999,d0
	moveq	#0,d1
	jsr	$142c(a5)
	jsr	$1398(a5)			; single to long
	moveq	#-1,d1
	jsr	$1680(a5)			; CLEAR d0 (d1 -1: no second operand)
line_2:
	moveq	#0,d1
	jsr	$1534(a5)
	move.l	d0,-$7cea(a6)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7ce6(a6)
line_3:
	move.l	#$13846,-$7cc2(a6)
	move.l	#$292518c1,-$7cbe(a6)
line_4:
	lea	(HILFE-code).l,a0
	jsr	$1700(a5)
line_5:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'Serial # '
	lea	-$7c5a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,'OMIKRON.BASIC Compiler V3.06',$00
	lea	-$7c54(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_6:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c50(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_000ea
c_000ca:
	lea	-$7c54(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	add.l	d0,-$7cbe(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_000ea:
	cmp.l	a3,d0
	ble.w	c_000ca
	movea.l	(sp)+,a3
line_7:
	move.l	-$7cc2(a6),d0
	jsr	$1528(a5)			; HEX$
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_00108
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_00108:
	lea	-$7c60(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#70,d0
	sub.l	d0,-$7cbe(a6)
line_8:
	moveq	#0,d0
	move.l	d0,-$7daa(a6)
	bra.w	c_0013a
	dc.w	$0000,$013e			; ori.b	#$3e,d0
	move.l	#$10008,d0
	jsr	$13b8(a5)
	jmp	(c_00142-code).l
c_0013a:
	bra.w	c_00152
	dc.w	$0000,$0156			; ori.b	#$56,d0
c_00142:
	move.l	#$1f818,d0
	jsr	$13b8(a5)
	jmp	(c_0015a-code).l
c_00152:
	bra.w	c_0016a
	dc.w	$0000,$016e			; ori.b	#$6e,d0
c_0015a:
	move.l	#$1c79f,d0
	jsr	$13b8(a5)
	jmp	(c_00172-code).l
c_0016a:
	bra.w	c_00180
	dc.w	$0000,$0184			; ori.b	#$84,d0
c_00172:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00188-code).l
c_00180:
	bra.w	c_00198
	dc.w	$0000,$019c			; ori.b	#$9c,d0
c_00188:
	move.l	#$18086,d0
	jsr	$13b8(a5)
	jmp	(c_001a0-code).l
c_00198:
	bra.w	c_001b0
	dc.w	$0000,$01b4			; ori.b	#$b4,d0
c_001a0:
	move.l	#$10009,d0
	jsr	$13b8(a5)
	jmp	(c_001b8-code).l
c_001b0:
	bra.w	c_001c6
	dc.w	$0000,$01ca			; ori.b	#$ca,d0
c_001b8:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_001ce-code).l
c_001c6:
	bra.w	c_001de
	dc.w	$0000,$01e2			; ori.b	#$e2,d0
c_001ce:
	move.l	#$1ff02,d0
	jsr	$13b8(a5)
	jmp	(c_001e6-code).l
c_001de:
	bra.w	c_001f6
	dc.w	$0000,$01fa			; ori.b	#$fa,d0
c_001e6:
	move.l	#$1000c,d0
	jsr	$13b8(a5)
	jmp	(c_001fe-code).l
c_001f6:
	bra.w	c_0020e
	dc.w	$0000,$0212			; ori.b	#$12,d0
c_001fe:
	move.l	#$1fc0f,d0
	jsr	$13b8(a5)
	jmp	(c_00216-code).l
c_0020e:
	bra.w	c_00226
	dc.w	$0000,$022a			; ori.b	#$2a,d0
c_00216:
	move.l	#$1ffff,d0
	jsr	$13b8(a5)
	jmp	(c_0022e-code).l
c_00226:
	bra.w	c_0023e
	dc.w	$0000,$0242			; ori.b	#$42,d0
c_0022e:
	move.l	#$18fff,d0
	jsr	$13b8(a5)
	jmp	(c_00246-code).l
c_0023e:
	bra.w	c_00254
	dc.w	$0000,$0258			; ori.b	#$58,d0
c_00246:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0025c-code).l
c_00254:
	bra.w	c_0026a
	dc.w	$0000,$026e			; ori.b	#$6e,d0
c_0025c:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00272-code).l
c_0026a:
	bra.w	c_00282
	dc.w	$0000,$0286			; ori.b	#$86,d0
c_00272:
	move.l	#$10058,d0
	jsr	$13b8(a5)
	jmp	(c_0028a-code).l
c_00282:
	bra.w	c_00298
	dc.w	$0000,$029c			; ori.b	#$9c,d0
c_0028a:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002a0-code).l
c_00298:
	bra.w	c_002ae
	dc.w	$0000,$02b2			; ori.b	#$b2,d0
c_002a0:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002b6-code).l
c_002ae:
	bra.w	c_002c4
	dc.w	$0000,$02c8			; ori.b	#$c8,d0
c_002b6:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002cc-code).l
c_002c4:
	bra.w	c_002da
	dc.w	$0000,$02de			; ori.b	#$de,d0
c_002cc:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002e2-code).l
c_002da:
	bra.w	c_002f0
	dc.w	$0000,$02f4			; ori.b	#$f4,d0
c_002e2:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002f8-code).l
c_002f0:
	bra.w	c_003be
	dc.w	$0000,$03c2			; ori.b	#$c2,d0
c_002f8:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_003c6-code).l
c_003be:
	bra.w	c_0048c
	dc.w	$0000,$0490			; ori.b	#$90,d0
c_003c6:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00494-code).l
c_0048c:
	bra.w	c_0055a
	dc.w	$0000,$055e			; ori.b	#$5e,d0
c_00494:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00562-code).l
c_0055a:
	bra.w	c_00628
	dc.w	$0000,$062c			; ori.b	#$2c,d0
c_00562:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00630-code).l
c_00628:
	bra.w	c_006f6
	dc.w	$0000,$06fa			; ori.b	#$fa,d0
c_00630:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_006fe-code).l
c_006f6:
	bra.w	c_007c4
	dc.w	$0000,$07c8			; ori.b	#$c8,d0
c_006fe:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_007cc-code).l
c_007c4:
	bra.w	c_00892
	dc.w	$0000,$0896			; ori.b	#$96,d0
c_007cc:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_0089a-code).l
c_00892:
	bra.w	c_00960
	dc.w	$0000,$0964			; ori.b	#$64,d0
c_0089a:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00968-code).l
c_00960:
	bra.w	c_00a2e
	dc.w	$0000,$0a32			; ori.b	#$32,d0
c_00968:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00a36-code).l
c_00a2e:
	bra.w	c_00afc
	dc.w	$0000,$0b00			; ori.b	#$0,d0
c_00a36:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00b04-code).l
c_00afc:
	bra.w	c_00b6a
	dc.w	$0000,$0b6e			; ori.b	#$6e,d0
c_00b04:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00b72-code).l
c_00b6a:
	bra.w	c_00b7e
	dc.w	$0000,$0b82			; ori.b	#$82,d0
c_00b72:
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00b86-code).l
c_00b7e:
	bra.w	c_00b98
	dc.w	$0000,$0b9c			; ori.b	#$9c,d0
c_00b86:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_00ba0-code).l
c_00b98:
	bra.w	c_00be2
	dc.w	$0000,$0be6			; ori.b	#$e6,d0
c_00ba0:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00bea-code).l
c_00be2:
	bra.w	c_00c80
	dc.w	$0000,$0c84			; ori.b	#$84,d0
c_00bea:
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_00c88-code).l
c_00c80:
	bra.w	c_00cf4
	dc.w	$0000,$0cf8			; ori.b	#$f8,d0
c_00c88:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00cfc-code).l
c_00cf4:
	bra.w	c_00da4
	dc.w	$0000,$0da8			; ori.b	#$a8,d0
c_00cfc:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00dac-code).l
c_00da4:
	bra.w	c_00e66
	dc.w	$0000,$0e6a			; ori.b	#$6a,d0
c_00dac:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_00e6e-code).l
c_00e66:
	bra.w	c_00f34
	dc.w	$0000,$0f38			; ori.b	#$38,d0
c_00e6e:
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	moveq	#-1,d0
	jsr	$13b8(a5)
	jmp	(c_00f3c-code).l
c_00f34:
	bra.w	c_00fc0
	dc.w	$0000,$0fc4			; ori.b	#$c4,d0
c_00f3c:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00fc8-code).l
c_00fc0:
	bra.w	c_01040
	dc.w	$0000,$1044			; ori.b	#$44,d0
c_00fc8:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_01048-code).l
c_01040:
	bra.w	c_0110e
	dc.w	$0000,$1112			; ori.b	#$12,d0
c_01048:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#7,d0
	jsr	$13b8(a5)
	moveq	#11,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	jmp	(c_01116-code).l
c_0110e:
	bra.w	c_01122
	dc.w	$0000,$1126			; ori.b	#$26,d0
c_01116:
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_0112a-code).l
c_01122:
	bra.w	c_0113c
	dc.w	$0000,$1140			; ori.b	#$40,d0
c_0112a:
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_01144-code).l
c_0113c:
	bra.w	c_01188
	dc.w	$0000,$118c			; ori.b	#$8c,d0
c_01144:
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_01190-code).l
c_01188:
	bra.w	c_01226
	dc.w	$0000,$122a			; ori.b	#$2a,d0
c_01190:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_0122e-code).l
c_01226:
	bra.w	c_01298
	dc.w	$0000,$129c			; ori.b	#$9c,d0
c_0122e:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_012a0-code).l
c_01298:
	bra.w	c_01364
	dc.w	$0000,$1368			; ori.b	#$68,d0
c_012a0:
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	jmp	(c_0136c-code).l
c_01364:
	bra.w	c_01440
	dc.w	$0000,$1444			; ori.b	#$44,d0
c_0136c:
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_01448-code).l
c_01440:
	bra.w	c_01514
	dc.w	$0000,$1518			; ori.b	#$18,d0
c_01448:
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc6(a6),d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fca(a6),d0
	jsr	$13b8(a5)
	jmp	(c_0151c-code).l
c_01514:
	bra.w	c_01582
	dc.w	$0000,$1586			; ori.b	#$86,d0
c_0151c:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#3,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#5,d0
	jsr	$13b8(a5)
	moveq	#6,d0
	jsr	$13b8(a5)
	moveq	#7,d0
	jsr	$13b8(a5)
	moveq	#8,d0
	jsr	$13b8(a5)
	moveq	#9,d0
	jsr	$13b8(a5)
	moveq	#10,d0
	jsr	$13b8(a5)
	moveq	#11,d0
	jsr	$13b8(a5)
	moveq	#12,d0
	jsr	$13b8(a5)
	moveq	#14,d0
	jsr	$13b8(a5)
	moveq	#15,d0
	jsr	$13b8(a5)
	moveq	#38,d0
	jsr	$13b8(a5)
	moveq	#47,d0
	jsr	$13b8(a5)
	moveq	#52,d0
	jsr	$13b8(a5)
	jmp	(c_0158a-code).l
c_01582:
	bra.w	c_015d2
	dc.w	$0001,$e8fc			; ori.b	#$fc,d1
c_0158a:
	moveq	#6,d0
	jsr	$13b8(a5)
	moveq	#10,d0
	jsr	$13b8(a5)
	moveq	#6,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_1e900-code).l
c_015d2:
	lea	c_015e0(pc),a0
	move.l	a0,d0
	move.l	d0,-$7d76(a6)
	bra.w	c_0170c
c_015e0:
	dc.b	'`',$1a,$00,$00,$01,$00,$00,$00,$00,$96,$00,$00,$00,$00,$00,$00 ; MEMORY_BLOCK data
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$ff,$ff,'*o',$00,$04
	dc.b	'M',$fa,$ff,$fa,'(OG',$fa,$00,$eb,'aDS',$8b,$16,$bc
	dc.b	$00,'\a<U',$8b,'6',$bc,'C:a4R',$13,$0c,$13
	dc.b	$00,'Qf',$f6,'6',$bc,'..a&6',$bc,'A:a '
	dc.b	'-|  ',$08,'S',$00,$f4,$a0,$0a,'Hz',$00,$a8,'?<'
	dc.b	$00,$09,'NAQWNA.',$bc,$00,'L',$ff,$f5,'NA'
	dc.b	'Bg/',$0b,'?<',$00,'=NAP',$8f,'.',$00,'j',$02
	dc.b	'NuHV|',$1c,'/',$06,'?',$07,'?<',$00,'?NA'
	dc.b	$b0,$86,'f',$bc,'"n',$00,$02,'G',$ed,$00,$0c,'&',$c9,$d3,$ce
	dc.b	' S&',$c9,'$I ',$1b,$d5,$c0,'&',$8a,$d3,$c0,$d1,$c0
	dc.b	$e4,$88,'d',$02,'3 ',$e2,$88,'d',$02,'# ',$e2,$88,'d',$0a
	dc.b	'`',$04,'# # # # Q',$c8,$ff,$f6,'A',$fa
	dc.b	$00,$0e,'"Jp?"',$d8,'Q',$c8,$ff,$fc,'N',$d2,'/N'
	dc.b	$00,$08,'/n',$00,$02,$00,$04,'NA',$90,$ad,$00,$0c,'f',$10
	dc.b	'?',$07,'?<',$00,'>NAJ',$80,'k',$04,'.LN',$d6
	dc.b	'N',$ee,$00,'4',$1b,'ECAN',$27,'T LOAD'
	dc.b	'   BASLIB_3',$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
c_0170c:
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83ba,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83be,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83c2,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83fa,d0
	moveq	#1,d1
	move.l	#$40008,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83ca,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#10,d0
	move.l	d0,-(sp)
	move.w	#$83f6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83fe,d0
	moveq	#1,d1
	move.l	#$40008,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$83b2,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$83c6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$8402,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83ce,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83d2,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#127,d0
	move.l	d0,-(sp)
	move.w	#$83d6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83da,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83de,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#32,d0
	move.l	d0,-(sp)
	move.w	#$83e2,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$8406,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$83b6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01904
c_018c6:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7eb6(a6)
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe6(a6)
	moveq	#16,d0
	move.l	-$7fe6(a6),d1
	lsl.l	d0,d1
	move.l	-$7eb6(a6),d2
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7c4a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01904:
	cmp.l	a3,d0
	ble.w	c_018c6
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01966
c_01924:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	movea.l	-$7c46(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	movea.l	-$7c42(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01966:
	cmp.l	a3,d0
	ble.w	c_01924
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_019d0
c_01986:
	movea.l	-$7c42(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_019b4
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c3e(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_019c6
c_019b4:
	movea.l	-$7c3e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.l	d0,(a2)
c_019c6:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_019d0:
	cmp.l	a3,d0
	ble.w	c_01986
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a06
c_019ee:
	movea.l	-$7c06(a6),a2
	move.l	-$7fe2(a6),d0
	adda.l	d0,a2
	move.b	#$1,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a06:
	cmp.l	a3,d0
	ble.w	c_019ee
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#18,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a3c
c_01a22:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c06(a6),a2
	move.l	-$7fe2(a6),d1
	adda.l	d1,a2
	move.b	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a3c:
	cmp.l	a3,d0
	ble.w	c_01a22
	movea.l	(sp)+,a3
	movea.l	-$7c06(a6),a0
	lea	$90(a0),a0
	move.b	#$2,(a0)
	movea.l	-$7c06(a6),a0
	lea	$94(a0),a0
	move.b	#$2,(a0)
	moveq	#112,d0
	add.w	d0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a8e
c_01a74:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c06(a6),a2
	move.l	-$7fe2(a6),d1
	adda.l	d1,a2
	move.b	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a8e:
	cmp.l	a3,d0
	ble.w	c_01a74
	movea.l	(sp)+,a3
	moveq	#-1,d0
	move.l	d0,-$7fca(a6)
	moveq	#-2,d0
	move.l	d0,-$7fc6(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01aec
c_01ab8:
	movea.l	-$7c42(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01ae2
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c36(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_01ae2:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01aec:
	cmp.l	a3,d0
	ble.w	c_01ab8
	movea.l	(sp)+,a3
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#16,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01b28
c_01b08:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7fe6(a6),d0
	adda.l	d0,a2
	move.b	#$ff,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01b28:
	cmp.l	a3,d0
	ble.w	c_01b08
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#10,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01b62
c_01b44:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bfe(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01b62:
	cmp.l	a3,d0
	ble.w	c_01b44
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fc2(a6)
	moveq	#1,d0
	move.l	d0,-$7fbe(a6)
	moveq	#2,d0
	move.l	d0,-$7fba(a6)
	moveq	#3,d0
	move.l	d0,-$7fb6(a6)
	moveq	#4,d0
	move.l	d0,-$7fb2(a6)
	moveq	#5,d0
	move.l	d0,-$7fae(a6)
	moveq	#6,d0
	move.l	d0,-$7faa(a6)
	moveq	#7,d0
	move.l	d0,-$7fa6(a6)
	moveq	#8,d0
	move.l	d0,-$7fa2(a6)
	moveq	#9,d0
	move.l	d0,-$7f9e(a6)
	moveq	#10,d0
	move.l	d0,-$7f9a(a6)
	moveq	#11,d0
	move.l	d0,-$7f96(a6)
	moveq	#12,d0
	move.l	d0,-$7f8a(a6)
	moveq	#13,d0
	move.l	d0,-$7f8e(a6)
	moveq	#14,d0
	move.l	d0,-$7f76(a6)
	moveq	#15,d0
	move.l	d0,-$7f86(a6)
	moveq	#16,d0
	move.l	d0,-$7f82(a6)
	moveq	#17,d0
	move.l	d0,-$7f7e(a6)
	moveq	#18,d0
	move.l	d0,-$7f7a(a6)
	moveq	#19,d0
	move.l	d0,-$7f72(a6)
	moveq	#20,d0
	move.l	d0,-$7f6e(a6)
	moveq	#21,d0
	move.l	d0,-$7f6a(a6)
	moveq	#22,d0
	move.l	d0,-$7f56(a6)
	moveq	#23,d0
	move.l	d0,-$7f66(a6)
	moveq	#24,d0
	move.l	d0,-$7f62(a6)
	moveq	#25,d0
	move.l	d0,-$7f5e(a6)
	moveq	#26,d0
	move.l	d0,-$7f5a(a6)
	moveq	#27,d0
	move.l	d0,-$7f52(a6)
	moveq	#28,d0
	move.l	d0,-$7f4e(a6)
	moveq	#29,d0
	move.l	d0,-$7f4a(a6)
	moveq	#30,d0
	move.l	d0,-$7f36(a6)
	moveq	#31,d0
	move.l	d0,-$7f46(a6)
	moveq	#32,d0
	move.l	d0,-$7f42(a6)
	moveq	#33,d0
	move.l	d0,-$7f3e(a6)
	moveq	#34,d0
	move.l	d0,-$7f3a(a6)
	moveq	#35,d0
	move.l	d0,-$7f32(a6)
	moveq	#36,d0
	move.l	d0,-$7f2e(a6)
	moveq	#37,d0
	move.l	d0,-$7f2a(a6)
	moveq	#38,d0
	move.l	d0,-$7f1e(a6)
	moveq	#39,d0
	move.l	d0,-$7f26(a6)
	moveq	#40,d0
	move.l	d0,-$7f22(a6)
	moveq	#41,d0
	move.l	d0,-$7f16(a6)
	moveq	#42,d0
	move.l	d0,-$7f1a(a6)
	moveq	#43,d0
	move.l	d0,-$7f12(a6)
	moveq	#44,d0
	move.l	d0,-$7f02(a6)
	moveq	#45,d0
	move.l	d0,-$7f0e(a6)
	moveq	#46,d0
	move.l	d0,-$7f0a(a6)
	moveq	#47,d0
	move.l	d0,-$7f06(a6)
	moveq	#48,d0
	move.l	d0,-$7efe(a6)
	moveq	#49,d0
	move.l	d0,-$7efa(a6)
	moveq	#50,d0
	move.l	d0,-$7ef6(a6)
	moveq	#51,d0
	move.l	d0,-$7ef2(a6)
	moveq	#52,d0
	move.l	d0,-$7eee(a6)
	moveq	#53,d0
	move.l	d0,-$7eea(a6)
	moveq	#54,d0
	move.l	d0,-$7ee6(a6)
	moveq	#55,d0
	move.l	d0,-$7dde(a6)
	moveq	#57,d0
	move.l	d0,-$7ee2(a6)
	moveq	#58,d0
	move.l	d0,-$7ede(a6)
	moveq	#59,d0
	move.l	d0,-$7eda(a6)
	moveq	#60,d0
	move.l	d0,-$7ed6(a6)
	moveq	#64,d0
	move.l	d0,-$7ed2(a6)
	moveq	#0,d0
	move.l	d0,-$7ece(a6)
	moveq	#64,d0
	move.l	d0,-$7eca(a6)
	move.l	#$80,-$7ec6(a6)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,$1b,'H',$1b,'H',$1b,'f',$16
	jsr	$13e0(a5)
	move.l	#$280,-$7ec2(a6)
	move.l	#$190,-$7ebe(a6)
	moveq	#1,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#4,d0
	jsr	$17a0(a5)			; FILL STYLE =
	moveq	#0,d0
	move.b	$44c.l,d0
	subq.l	#2,d0
	bge.w	c_01d3e
	move.l	#$c8,-$7ebe(a6)
	moveq	#3,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#8,d0
	jsr	$17a0(a5)			; FILL STYLE =
c_01d3e:
	moveq	#0,d0
	move.b	$44c.l,d0
	tst.l	d0
	bne.w	c_01d54
	move.l	#$140,-$7ec2(a6)
c_01d54:
	moveq	#66,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e9e(a6)
	move.l	-$7e9e(a6),-$7d6e(a6)
	jsr	(c_1cefe-code).l
	lea	-$7c96(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#-1,d0
	tst.l	d0
	beq.w	c_02090
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7cf6(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7cf6(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01df8
c_01db4:
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7cf6(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$14d8(a5)			; UPPER$
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01df8:
	cmp.l	a3,d0
	ble.w	c_01db4
	movea.l	(sp)+,a3
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1cf96-code).l
	lea	-$7c84(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01e4c
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01e4c:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -FPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01e84
	moveq	#1,d0
	move.l	d0,-$7d7a(a6)
	moveq	#0,d1
	move.w	-$7c86(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c8a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01e84:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01eb2
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01eb2:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -CPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01eea
	moveq	#0,d0
	move.l	d0,-$7daa(a6)
	moveq	#0,d1
	move.w	-$7c86(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c8a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01eea:
	move.l	$6c(a5),$68(a5)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1cf96-code).l
	lea	-$7c84(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1d0d0-code).l
	addq.l	#6,sp
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7c74(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_01f90
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_1cefe-code).l
	lea	-$7c96(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1d11c-code).l
	addq.l	#6,sp
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01f90:
	move.l	-$7cf6(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7d92(a6)
c_01fa2:
	move.l	$6c(a5),$68(a5)
	jsr	(c_1d1d2-code).l
	lea	-$7c66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#7,d1
	moveq	#1,d0
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'SEGPTR='
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0206e
	jsr	(c_1d1d2-code).l
	lea	-$7c66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1cf96-code).l
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c62(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02066
c_02030:
	lea	-$7c66(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	move.l	-$7d72(a6),d0
	move.l	d0,d2
	lsl.l	#2,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	d1,d0
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d72(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02066:
	cmp.l	a3,d0
	ble.w	c_02030
	movea.l	(sp)+,a3
c_0206e:
	move.l	$6c(a5),$68(a5)
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d1
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01fa2
	move.l	$6c(a5),$68(a5)
c_02090:
	jsr	$1688(a5)			; MOUSEON
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#0,d0
	move.w	-$7c86(a6),d0
	tst.l	d0
	bne.w	c_020de
	moveq	#0,d2
	moveq	#0,d3
	move.l	-$7ec2(a6),d4
	move.l	-$7ebe(a6),d5
	add.w	d2,d4
	add.w	d3,d5
	subq.w	#1,d4
	subq.w	#1,d5
	jsr	$1764(a5)			; CLIP x,y,w,h
	moveq	#1,d0
	jsr	$172c(a5)			; MODE =
	moveq	#-1,d2
	moveq	#-1,d3
	move.l	#$282,d4
	move.l	#$192,d5
	add.w	d2,d4
	add.w	d3,d5
	subq.w	#1,d4
	subq.w	#1,d5
	jsr	$1758(a5)			; PBOX
c_020de:
	move.l	$6c(a5),$68(a5)
	moveq	#24,d0
	moveq	#3,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	86,$1b,'b1',$1b,'c2  Dieser Compiler wurde mit dem OMIKRON.Compiler (sich selbst) ',$81,'bersetzt. ',$1b,'bo',$1b,'c0',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)

FSEL:
	lea	-$7c96(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.BAS'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c90(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7c86(a6),d0
	tst.l	d0
	bne.w	c_021ac
	jsr	$1688(a5)			; MOUSEON
	lea	-$7c90(a6),a0
	lea	-$7c8a(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	c_021b2
c_021ac:
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
c_021b2:
	move.l	$6c(a5),$68(a5)
	move.l	$4ba.l,d0
	move.l	d0,-$7db6(a6)
	moveq	#1,d1
	cmp.l	-$7eb6(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7c86(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_021ea
	jsr	$1390(a5)			; END
c_021ea:
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c8a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	movem.l	(sp)+,d2-d3
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	seq	d0
	move.l	d0,-(sp)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'A:',$cf
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	sle	d1
	move.l	(sp)+,d0
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	d1,-(sp)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'P:',$d0
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	sge	d0
	move.l	(sp)+,d1
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_022e8
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_1cefe-code).l
	lea	-$7c96(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c96(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c90(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1d11c-code).l
	addq.l	#6,sp
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c90(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jmp	(FSEL-code).l
c_022e8:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_02368
	tst.l	-$7d7a(a6)
	bne.w	c_02368
	jsr	$1688(a5)			; MOUSEON
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'[2][Wer soll die Flie',$9e,'komma-|berechnungen machen?][CPU 68000|FPU 68881]'
	moveq	#2,d2
	jsr	$17c8(a5)			; FORM_ALERT (button d2, text, result)
	move.l	d0,-$7fd2(a6)
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#2,d0
	cmp.l	-$7fd2(a6),d0
	ble.w	c_02368
	moveq	#0,d0
	move.l	d0,-$7daa(a6)
c_02368:
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_023ae
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.BAS',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c8a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_023ae:
	move.l	$6c(a5),$68(a5)
	lea	-$7c90(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1d0d0-code).l
	addq.l	#6,sp
	lea	-$7c96(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c96(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c84(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c96(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c8a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	movem.l	(sp)+,d2-d3
	moveq	#1,d0
	lea	-$7c8a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'PRG'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c7e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	tst.l	-$7d72(a6)
	bne.w	c_02610
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c84(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#0,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$151c(a5)			; EOF
	move.l	d0,-$7fca(a6)
	moveq	#0,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	-$7fca(a6),d0
	tst.l	d0
	beq.w	c_024a2
	moveq	#53,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_024a2:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c84(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e9e(a6),d2
	moveq	#16,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7eb2(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7eae(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7eaa(a6)
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$000c		; add.l	#$c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7ea6(a6)
	moveq	#1,d0
	jsr	$1520(a5)			; LOF
	dc.w	$90bc,$0000,$0010		; sub.l	#$10,d0
	move.l	d0,-$7ea2(a6)
	moveq	#24,d1
	move.l	-$7eb2(a6),d2
	move.l	-$7eae(a6),d0
	or.l	d2,d0
	move.l	-$7eaa(a6),d2
	or.l	d0,d2
	move.l	-$7ea6(a6),d0
	or.l	d2,d0
	lsr.l	d1,d0
	tst.l	d0
	beq.w	c_0256c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$1b,'E? Cannot compile ASCII files',$00
	jsr	$13e8(a5)
	jmp	(c_03b9a-code).l
c_0256c:
	move.l	-$7eae(a6),d0
	add.l	-$7eb2(a6),d0
	add.l	-$7eaa(a6),d0
	add.l	-$7ea6(a6),d0
	cmp.l	-$7ea2(a6),d0
	beq.w	c_025a0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	12,$1b,'E? Bad file',$00
	jsr	$13e8(a5)
	jmp	(c_03b9a-code).l
c_025a0:
	move.l	-$7eb2(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	add.l	-$7eae(a6),d0
	add.l	-$7eaa(a6),d0
	add.l	-$7ea6(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e9e(a6)
	move.l	-$7e9e(a6),d2
	move.l	-$7ea2(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	-$7eb2(a6),d0
	add.l	-$7e9e(a6),d0
	add.l	-$7eae(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	dc.w	$90bc,$0000,$6f00		; sub.l	#$6f00,d0
	beq.w	c_0260c
	move.l	-$7eb2(a6),d0
	add.l	-$7e9e(a6),d0
	add.l	-$7eae(a6),d0
	dc.w	$90bc,$0000,$001e		; sub.l	#$1e,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,-$7e72(a6)
c_0260c:
	bra.w	c_02688
c_02610:
	move.l	-$7d72(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7e9e(a6)
	move.l	-$7d72(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	-$7e9e(a6),d0
	move.l	d0,-$7eb2(a6)
	move.l	-$7d72(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d72(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7eae(a6)
	move.l	-$7d72(a6),d1
	addq.l	#8,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d72(a6),d0
	dc.w	$d0bc,$0000,$000c		; add.l	#$c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7eaa(a6)
	move.l	-$7d72(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d72(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7ea6(a6)
c_02688:
	jsr	$17d8(a5)			; CLS
	moveq	#27,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'e'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$140,-$7ec2(a6)
	bne.w	c_026e4
	moveq	#0,d1
	moveq	#0,d0
	moveq	#4,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
	move.w	$ff8246.l,d0
	ext.l	d0
	move.l	d0,-$7e9a(a6)
	move.w	$ff825e.l,d0
	ext.l	d0
	move.w	d0,$ff8246.l
c_026e4:
	moveq	#0,d1
	jsr	$13e8(a5)
	lea	-$7c5a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c60(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#13,d0
	jsr	$155c(a5)			; SPACE$
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c54(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$04
	jsr	$13e0(a5)
	move.l	#$1e0,d1
	move.l	$44e.l,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	#$be0,d1
	move.l	$44e.l,d0
	add.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	#$a00,d0
	move.l	d0,-(sp)
	lea	c_027c2(pc),a0
	moveq	#111,d2
	tst.l	d0
	bpl.s	c_02772
	moveq	#108,d2
c_02772:
	move.b	d2,(a0)
	move.l	-$7fe6(a6),d0
	bra.w	c_027c0
c_0277c:
	move.l	-$7fe6(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe6(a6),d0
	dc.w	$d0bc,$0000,$009f		; add.l	#$9f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_027ae
c_0279a:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#-1,d0
	move.l	d0,(a0)
	move.l	-$7fe2(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fe2(a6)
c_027ae:
	cmp.l	a3,d0
	ble.w	c_0279a
	movea.l	(sp)+,a3
	move.l	-$7fe6(a6),d0
	add.l	(sp),d0
	move.l	d0,-$7fe6(a6)
c_027c0:
	cmp.l	a3,d0
c_027c2:
	bge.w	c_0277c
	addq.l	#4,sp
	movea.l	(sp)+,a3
	move.l	-$7e9e(a6),-$7e96(a6)
	move.l	-$7eb2(a6),d0
	add.l	-$7e96(a6),d0
	move.l	d0,-$7e92(a6)
	move.l	-$7eae(a6),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7e8e(a6)
	move.l	-$7eaa(a6),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e8a(a6)
	move.l	-$7d72(a6),d0
	tst.l	d0
	beq.w	c_02910
	move.l	-$7d72(a6),d0
	dc.w	$90bc,$0000,$0014		; sub.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	dc.w	$d0bc,$0000,$0308		; add.l	#$308,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	tst.l	d0
	beq.w	c_02894
	moveq	#0,d0
	move.l	d0,-$7e66(a6)
	moveq	#1,d0
	move.l	d0,-$7dee(a6)
	moveq	#-1,d0
	move.l	d0,-$7e72(a6)
	move.l	-$7e96(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e92(a6),d0
	dc.w	$90bc,$0000,$000c		; sub.l	#$c,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02888
c_0284e:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	addq.l	#2,d0
	bne.w	c_0286a
	moveq	#-2,d0
	move.l	d0,-$7e66(a6)
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
c_0286a:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.l	-$7e66(a6),d0
	move.w	d0,(a0)
	move.l	-$7dee(a6),d0
	add.l	d0,-$7e66(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fe2(a6)
c_02888:
	cmp.l	a3,d0
	ble.w	c_0284e
	movea.l	(sp)+,a3
	bra.w	c_02910
c_02894:
	moveq	#-1,d0
	move.l	d0,-$7e66(a6)
	move.l	-$7e96(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e92(a6),d0
	subq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02908
c_028b4:
	move.l	-$7fe2(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7e66(a6),d0
	cmp.l	-$7fe6(a6),d0
	blt.w	c_028f8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,$09,'Bad line number',$00
	jsr	$13e8(a5)
	jmp	(c_03b9a-code).l
	bra.w	c_028fe
c_028f8:
	move.l	-$7fe6(a6),-$7e66(a6)
c_028fe:
	move.l	-$7fe2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fe2(a6)
c_02908:
	cmp.l	a3,d0
	ble.w	c_028b4
	movea.l	(sp)+,a3
c_02910:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	55,'Compiling data / unlinking unused library statements...'
	jsr	$13e8(a5)
	moveq	#2,d1
	move.l	-$7eaa(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7c9e(a6)
	move.l	-$7eb2(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0297a
	divs.w	d1,d0
	bvs.s	c_0297a
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_02982
c_0297a:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_02982:
	subq.l	#1,d0
	move.l	d0,-$7e6e(a6)
	move.l	-$7c9e(a6),d0
	move.l	d0,-(sp)
	move.w	#$83e6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e92(a6),-$7e46(a6)
	move.l	-$7e96(a6),-$7cba(a6)
	moveq	#0,d0
	move.l	d0,-$7e66(a6)
	move.l	-$7e46(a6),-$7ca6(a6)
	move.l	-$7e8e(a6),-$7cae(a6)
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$0014		; add.l	#$14,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	-$7c1a(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-$7ca2(a6)
	moveq	#0,d0
	move.l	d0,-$7e86(a6)
c_029e2:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_029e2
	moveq	#0,d1
	jsr	$13e8(a5)
	tst.l	-$7e62(a6)
	beq.w	c_02a08
	jmp	(c_03b9a-code).l
c_02a08:
	move.l	-$7ca2(a6),-$7fe2(a6)
	move.l	-$7e8e(a6),d0
	move.l	d0,-$7e9e(a6)
	move.l	-$7e8a(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e9e(a6),d0
	bra.w	c_02b0a
c_02a28:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	dc.w	$90bc,$0000,$0600		; sub.l	#$600,d0
	bge.w	c_02ac8
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e76(a6)
c_02a4e:
	move.l	-$7e76(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02a66
	subq.l	#1,-$7e76(a6)
	bra.w	c_02a4e
c_02a66:
	move.l	-$7e76(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'F'
	movea.l	d0,a0
	ext.l	d1
	beq.s	c_02a84
	moveq	#0,d1
	move.b	(a0),d1
c_02a84:
	move.l	(sp)+,d0
	cmp.l	d0,d1
	seq	d1
	move.l	-$7e76(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	d1,-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'N'
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	c_02aa8
	move.b	(a0),d0
c_02aa8:
	move.l	(sp)+,d1
	cmp.l	d2,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_02ac4
	moveq	#6,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02ac4:
	bra.w	c_02afc
c_02ac8:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	c_02ae2
	moveq	#6,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02ae2:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	bne.w	c_02afc
	moveq	#5,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02afc:
	addq.l	#4,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7e9e(a6)
c_02b0a:
	cmp.l	a3,d0
	ble.w	c_02a28
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02b60
c_02b28:
	move.l	#$46000000,d1
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	and.l	d1,d0
	dc.w	$90bc,$4200,$0000		; sub.l	#$42000000,d0
	bne.w	c_02b56
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_1d26e-code).l
	addq.l	#4,sp
c_02b56:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02b60:
	cmp.l	a3,d0
	ble.w	c_02b28
	movea.l	(sp)+,a3
	tst.l	-$7e62(a6)
	beq.w	c_02b76
	jmp	(c_03b9a-code).l
c_02b76:
	move.l	-$7e8e(a6),-$7e9e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02d02
c_02b92:
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	add.l	-$7ca2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e86(a6)
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	dc.w	$90bc,$0000,$0600		; sub.l	#$600,d0
	bge.w	c_02c04
	move.l	-$7e86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	subq.l	#2,d0
	bne.w	c_02c00
	move.l	-$7e86(a6),d1
	moveq	#64,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_02be0
	jmp	(c_02c8c-code).l
	bra.w	c_02c00
c_02be0:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02c00
	jmp	(c_02c8c-code).l
c_02c00:
	bra.w	c_02cf4
c_02c04:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#8,d0
	bge.w	c_02c2c
	move.l	-$7e86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	subq.l	#2,d0
	bne.w	c_02c28
	jmp	(c_02c8c-code).l
c_02c28:
	bra.w	c_02cf4
c_02c2c:
	move.l	-$7e86(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_02cf4
	moveq	#8,d0
	move.l	-$7e9e(a6),d1
	movea.l	d1,a0
	move.l	(a0),d1
	add.l	-$7e8a(a6),d1
	subq.l	#4,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
	move.l	-$7e66(a6),d0
	tst.l	d0
	beq.w	c_02cf4
	move.l	-$7e66(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e83a-code).l
	addq.l	#4,sp
	move.l	d0,d1
	add.l	-$7e96(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7e66(a6),d0
	beq.w	c_02cee
c_02c8c:
	tst.l	-$7e62(a6)
	bne.w	c_02cc0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Undefined statements or DIMs:'
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_02cc0:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_177ce-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_02cee:
	move.l	$6c(a5),$68(a5)
c_02cf4:
	addq.l	#4,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02d02:
	cmp.l	a3,d0
	ble.w	c_02b92
	movea.l	(sp)+,a3
	tst.l	-$7e62(a6)
	beq.w	c_02d18
	jmp	(c_03b9a-code).l
c_02d18:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02db2
c_02d2e:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$7000000,d0
	and.l	d1,d0
	dc.w	$90bc,$0500,$0000		; sub.l	#$5000000,d0
	bne.w	c_02da8
	tst.l	-$7fda(a6)
	bne.w	c_02d7a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Unused statements:',$16
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
c_02d7a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_177ce-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_02da8:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02db2:
	cmp.l	a3,d0
	ble.w	c_02d2e
	movea.l	(sp)+,a3
	tst.l	-$7fda(a6)
	beq.w	c_02dc8
	moveq	#0,d1
	jsr	$13e8(a5)
c_02dc8:
	move.l	-$7ca2(a6),-$7fe2(a6)
	move.l	-$7e8e(a6),d0
	move.l	d0,-$7e9e(a6)
	move.l	-$7e8a(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e9e(a6),d0
	bra.w	c_02ed6
c_02de8:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#1,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_02ec8
	move.l	-$7e9e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	addq.l	#1,d1
	moveq	#15,d0
	and.l	d1,d0
	move.l	d0,-$7e86(a6)
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	ble.w	c_02ea6
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#6,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_02e50
	movea.l	-$7c4e(a6),a0
	move.l	$2c(a0),d0
	addq.l	#1,d0
	movea.l	-$7c4e(a6),a0
	move.l	d0,$2c(a0)
	bra.w	c_02ea2
c_02e50:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02e80
	movea.l	-$7c4e(a6),a0
	move.l	$28(a0),d0
	addq.l	#1,d0
	movea.l	-$7c4e(a6),a0
	move.l	d0,$28(a0)
	bra.w	c_02ea2
c_02e80:
	movea.l	-$7c4e(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	-$7c4e(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_02ea2:
	bra.w	c_02ec8
c_02ea6:
	movea.l	-$7c4e(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	-$7c4e(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_02ec8:
	addq.l	#4,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7e9e(a6)
c_02ed6:
	cmp.l	a3,d0
	ble.w	c_02de8
	movea.l	(sp)+,a3
	move.l	#$ffff8000,-$7dee(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02f64
c_02efa:
	movea.l	-$7c3a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dee(a6),(a2)
	movea.l	-$7c4e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bfe(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_02f34
	neg.l	d1
c_02f34:
	tst.l	d0
	bpl.s	c_02f3c
	not.w	(sp)
	neg.l	d0
c_02f3c:
	cmp.l	d1,d0
	bcc.s	c_02f42
	exg	d0,d1
c_02f42:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_02f56
	neg.l	d0
c_02f56:
	add.l	d0,-$7dee(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02f64:
	cmp.l	a3,d0
	ble.w	c_02efa
	movea.l	(sp)+,a3
	movea.l	-$7c3a(a6),a0
	move.l	-$7dee(a6),(a0)
	movea.l	-$7c4e(a6),a0
	move.l	(a0),d1
	movea.l	-$7bfe(a6),a0
	move.l	(a0),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_02f88
	neg.l	d1
c_02f88:
	tst.l	d0
	bpl.s	c_02f90
	not.w	(sp)
	neg.l	d0
c_02f90:
	cmp.l	d1,d0
	bcc.s	c_02f96
	exg	d0,d1
c_02f96:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_02faa
	neg.l	d0
c_02faa:
	add.l	d0,-$7dee(a6)
	movea.l	-$7c3a(a6),a0
	move.l	-$7dee(a6),$28(a0)
	movea.l	-$7c4e(a6),a0
	move.l	$28(a0),d1
	movea.l	-$7bfe(a6),a0
	move.l	$28(a0),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_02fd0
	neg.l	d1
c_02fd0:
	tst.l	d0
	bpl.s	c_02fd8
	not.w	(sp)
	neg.l	d0
c_02fd8:
	cmp.l	d1,d0
	bcc.s	c_02fde
	exg	d0,d1
c_02fde:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_02ff2
	neg.l	d0
c_02ff2:
	add.l	d0,-$7dee(a6)
	cmpi.l	#$7ffe,-$7dee(a6)
	ble.w	c_03026
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,$09,'* Too many variables'
	jsr	$13e8(a5)
	jmp	(c_03b9a-code).l
c_03026:
	movea.l	-$7c4e(a6),a0
	move.l	$2c(a0),d1
	movea.l	-$7c4e(a6),a0
	move.l	$1c(a0),d0
	add.l	d1,d0
	move.l	d0,-$7e6a(a6)
	move.l	-$7e6e(a6),d0
	move.l	d0,-(sp)
	move.w	#$83ea,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e6a(a6),d0
	move.l	d0,-(sp)
	move.w	#$83ee,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e6a(a6),d0
	move.l	d0,-(sp)
	move.w	#$83f2,d0
	moveq	#1,d1
	move.l	#$ffff0030,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7e8e(a6),-$7e9e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0343c
c_030a6:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	moveq	#25,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0342e
	move.l	-$7e9e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	addq.l	#1,d1
	moveq	#15,d0
	and.l	d1,d0
	move.l	d0,-$7e86(a6)
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	ble.w	c_031a4
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	moveq	#30,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0310e
	jsr	(c_1e65c-code).l
	bra.w	c_031a0
c_0310e:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0312e
	moveq	#10,d0
	move.l	d0,-$7e86(a6)
c_0312e:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$ff000000,d1
	and.l	d0,d1
	movea.l	-$7c3a(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bfe(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c3a(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d1,d0
	movea.l	-$7c3a(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_031a0:
	bra.w	c_0342e
c_031a4:
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0342e
	jsr	(c_1e65c-code).l
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_177ce-code).l
	addq.l	#4,sp
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MULTITASKING_ALWAYS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0321a
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000001,(a2)
c_0321a:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	36,'PROC MULTITASKING_BETWEEN_STATEMENTS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03272
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000002,(a2)
c_03272:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'PROC TRACE_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_032b2
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000003,(a2)
c_032b2:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'PROC TRACE_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_032f4
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000004,(a2)
c_032f4:
	move.l	$6c(a5),$68(a5)
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_0334a
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'PROC FPU_ERRORS_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03344
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000005,(a2)
c_03344:
	move.l	$6c(a5),$68(a5)
c_0334a:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_0339a
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'PROC FPU_ERRORS_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03394
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000006,(a2)
c_03394:
	move.l	$6c(a5),$68(a5)
c_0339a:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'PROC MEMORY_MOVE_BACK'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_033dc
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000007,(a2)
c_033dc:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MEMORY_MOVE_FORWARD',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03428
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000008,(a2)
c_03428:
	move.l	$6c(a5),$68(a5)
c_0342e:
	addq.l	#4,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0343c:
	cmp.l	a3,d0
	ble.w	c_030a6
	movea.l	(sp)+,a3
	move.l	-$7cc2(a6),d0
	move.l	d0,d1
	swap	d0
	mulu.w	#$6f,d0
	swap	d0
	clr.w	d0
	mulu.w	#$6f,d1
	add.l	d1,d0
	move.l	#$31415926,d1
	eor.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7cbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1af6e-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7cb6(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c60(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1ce2e-code).l
	addq.l	#6,sp
	move.l	d0,d1
	move.l	d1,d0
	swap	d1
	mulu.w	#$6f,d1
	swap	d1
	clr.w	d1
	mulu.w	#$6f,d0
	add.l	d0,d1
	move.l	#$31415926,d0
	eor.l	d1,d0
	sub.l	-$7cb2(a6),d0
	cmp.l	-$7cb6(a6),d0
	beq.w	c_034ee
	move.l	$4.l,d0
	move.l	d0,-$7fe6(a6)
	movem.l	d6-d7/a3-a6,-(sp)
	movea.l	-$7fe6(a6),a1
	lea	$40(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d6-d7/a3-a6
	movea.l	$24(a5),a0
	move.l	d0,$6(a0)
c_034ee:
	move.l	$6c(a5),$68(a5)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	subq.l	#4,d0
	move.l	d0,-$7e5e(a6)
	move.l	-$7e5e(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e5a(a6)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compiling line...'
	jsr	$13e8(a5)
	moveq	#0,d0
	move.l	d0,-$7e56(a6)
	jsr	(c_03c80-code).l
	move.l	-$7e52(a6),-$7d62(a6)
	move.l	-$7e5e(a6),d0
	add.l	-$7e5a(a6),d0
	cmp.l	-$7e52(a6),d0
	bge.w	c_03596
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'Out of system memory by',$16
	jsr	$13e0(a5)
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	sub.l	-$7e5e(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' bytes',$00
	jsr	$13e8(a5)
	jmp	(c_03b9a-code).l
c_03596:
	move.l	-$7e62(a6),d0
	tst.l	d0
	beq.w	c_035a6
	jmp	(c_03b9a-code).l
c_035a6:
	moveq	#0,d1
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e56(a6)
	jsr	(c_03c80-code).l
	move.l	-$7e52(a6),d0
	cmp.l	-$7d62(a6),d0
	beq.w	c_035e2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	15,$09,'*1 Phase error'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_035e2:
	move.l	-$7e62(a6),d0
	tst.l	d0
	beq.w	c_035f2
	jmp	(c_03b9a-code).l
c_035f2:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c7e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#0,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$151c(a5)			; EOF
	not.l	d0
	move.l	d0,-$7fca(a6)
	moveq	#0,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	-$7fca(a6),d0
	tst.l	d0
	beq.w	c_0367e
	moveq	#6,d0
	move.l	d0,-$7fe2(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03664
c_03646:
	move.l	-$7fe2(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	d0,-$7fd2(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03664:
	cmp.l	a3,d0
	ble.w	c_03646
	movea.l	(sp)+,a3
	lea	-$7c7e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$16d4(a5)			; KILL
	move.l	$6c(a5),$68(a5)
c_0367e:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c7e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_036e6
c_036ba:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$20000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_036dc
	addq.l	#1,-$7e7a(a6)
c_036dc:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_036e6:
	cmp.l	a3,d0
	ble.w	c_036ba
	movea.l	(sp)+,a3
	move.l	-$7d76(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.w	-$7c6e(a6),d0
	addq.l	#1,d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7e7a(a6),d2
	move.l	d2,d0
	add.l	d2,d2
	add.l	d0,d2
	lsl.l	#2,d2
	move.l	-$7e92(a6),d3
	sub.l	-$7e96(a6),d3
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,(a0)
	move.l	$6c(a5),$68(a5)
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_03750
	move.l	#$20465055,-$7fe6(a6)
	bra.w	c_03758
c_03750:
	move.l	#$20424153,-$7fe6(a6)
c_03758:
	move.l	-$7d76(a6),d0
	dc.w	$d0bc,$0000,$0055		; add.l	#$55,d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d1
	swap	d1
	ext.l	d1
	moveq	#127,d0
	and.l	d1,d0
	move.b	d0,(a0)
	move.l	-$7d76(a6),d0
	dc.w	$d0bc,$0000,$0112		; add.l	#$112,d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
	move.l	-$7d76(a6),d2
	move.l	#$11c,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	-$7e92(a6),d0
	sub.l	-$7e96(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	-$7e7a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	moveq	#0,d1
	move.w	-$7c6e(a6),d1
	addq.l	#1,d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c4e(a6),a0
	move.l	$4(a0),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	movea.l	-$7c4e(a6),a0
	move.l	$8(a0),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	movea.l	-$7c4e(a6),a0
	move.l	$10(a0),d1
	add.l	d1,d1
	movea.l	-$7c4e(a6),a0
	move.l	$c(a0),d0
	lsl.l	#2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	movea.l	-$7c4e(a6),a0
	move.l	(a0),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	movea.l	-$7c4e(a6),a0
	move.l	$28(a0),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	#$28,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	-$7e3a(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	-$7cc2(a6),-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	-$7e5a(a6),d2
	move.l	-$7e52(a6),d1
	sub.l	-$7e5a(a6),d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	-$7e96(a6),-$7e9e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e6e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0390c
c_038c6:
	move.l	-$7d6e(a6),d0
	movea.l	d0,a0
	move.l	-$7e9e(a6),d0
	movea.l	d0,a1
	move.w	(a1),d0
	ext.l	d0
	move.w	d0,(a0)
	move.l	-$7d6e(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	movea.l	-$7c16(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,(a0)
	move.l	-$7d6e(a6),d2
	moveq	#6,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	addq.l	#6,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0390c:
	cmp.l	a3,d0
	ble.w	c_038c6
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_039be
c_0392a:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$20000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_039b4
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_177ce-code).l
	addq.l	#4,sp
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	moveq	#9,d1
	jsr	$1550(a5)
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#2,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_0397a
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_0397a
	clr.w	d1
c_0397a:
	moveq	#8,d2
	cmp.w	d1,d2
	bcc.s	c_03982
	move.w	d2,d1
c_03982:
	move.l	d0,d2
	ext.l	d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
c_039b4:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_039be:
	cmp.l	a3,d0
	ble.w	c_0392a
	movea.l	(sp)+,a3
	lea	-$7c72(a6),a0
	move.l	(a0)+,d2
	moveq	#0,d1
	move.w	(a0)+,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c6e(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_03a08
	move.l	-$7d6e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)
	move.l	-$7d6e(a6),d2
	moveq	#1,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
c_03a08:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03a52
c_03a1c:
	movea.l	-$7bfa(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$14e0(a5)			; MIRROR$
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_03c38-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03a52:
	cmp.l	a3,d0
	ble.w	c_03a1c
	movea.l	(sp)+,a3
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
	moveq	#0,d1
	jsr	$1534(a5)
	move.l	d0,-$7fe6(a6)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes free:'
	jsr	$13e0(a5)
	move.l	-$7fe6(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7e5e(a6),d0
	add.l	-$7e5a(a6),d0
	sub.l	-$7e52(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes used:'
	jsr	$13e0(a5)
	move.l	-$7cea(a6),d0
	sub.l	-$7fe6(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7ce6(a6),d0
	sub.l	-$7e5e(a6),d0
	add.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compilation time:'
	jsr	$13e0(a5)
	move.l	$4ba.l,d0
	sub.l	-$7db6(a6),d0
	jsr	$13a0(a5)			; long to single
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c8000000,d0
	moveq	#16,d1
	jsr	$1414(a5)
	jsr	$1400(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' sec.'
	jsr	$13e8(a5)
	jsr	$1544(a5)			; INKEY$
	move.w	d1,d0
	ext.l	d0
	move.l	d0,-$7ebe(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7ebe(a6),d1
	move.l	-$7e62(a6),d0
	or.l	d1,d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7ce2(a6)
c_03b9a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
c_03ba8:
	jsr	$1544(a5)			; INKEY$
	move.w	d1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_03bc0
	move.l	$6c(a5),$68(a5)
	bra.w	c_03ba8
c_03bc0:
	move.l	-$7fda(a6),d1
	move.l	-$7ce2(a6),d0
	not.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_03be6
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_03be6:
	cmpi.l	#$140,-$7ec2(a6)
	bne.w	c_03c06
	moveq	#0,d1
	moveq	#0,d0
	moveq	#16,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	move.l	-$7e9a(a6),d0
	move.w	d0,$ff8246.l
c_03c06:
	moveq	#-1,d0
	tst.l	d0
	beq.w	c_03c28
	move.l	-$7cf6(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_03c28
	jsr	$1390(a5)			; END
c_03c28:
	jsr	$138c(a5)			; CLEAR
	jmp	(line_0-code).l
c_03c32:
	move.l	(sp)+,-$7d92(a6)
	rts
c_03c38:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_03c32(pc)
	move.l	-$7d6e(a6),d0
	movea.l	d0,a0
	move.l	-$7d92(a6),d0
	move.l	d0,(a0)
	move.l	-$7d6e(a6),d2
	moveq	#4,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	rts

HILFE:
	moveq	#0,d0
	move.b	$fffa01.l,d0
	moveq	#0,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	bne.w	c_03c7e
	jsr	$17cc(a5)
c_03c7e:
	rts
c_03c80:
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'#     0'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
	moveq	#0,d0
	move.l	d0,-$7d7e(a6)
	moveq	#0,d0
	move.l	d0,-$7e7e(a6)
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
	moveq	#0,d0
	move.l	d0,-$7e4e(a6)
	moveq	#0,d0
	move.l	d0,-$7e4a(a6)
	moveq	#0,d0
	move.l	d0,-$7e3a(a6)
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
	moveq	#1,d0
	move.l	d0,-$7d8e(a6)
	moveq	#0,d0
	move.l	d0,-$7cce(a6)
	moveq	#0,d0
	move.l	d0,-$7cca(a6)
	move.l	-$7e92(a6),-$7e46(a6)
	move.l	-$7e8e(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e42(a6)
	move.l	-$7e5a(a6),-$7e52(a6)
	move.l	-$7e96(a6),-$7e3e(a6)
	jsr	(c_03d82-code).l
c_03d04:
	jsr	(c_040ac-code).l
	move.l	-$7e42(a6),d0
	cmp.l	-$7e46(a6),d0
	bge.w	c_03d04
	tst.l	-$7e3a(a6)
	bne.w	c_03d28
	move.l	-$7e52(a6),-$7e3a(a6)
	bra.w	c_03d56
c_03d28:
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e16(a6),-(sp)
	jsr	(c_1b13a-code).l
	addq.l	#8,sp
	move.l	-$7e52(a6),d0
	addq.l	#4,d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e36(a6),-(sp)
	jsr	(c_1b13a-code).l
	addq.l	#8,sp
c_03d56:
	move.l	#$ffffff,-(sp)
	jsr	(c_1b170-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$38,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	rts
c_03d82:
	move.l	-$7e42(a6),d0
	cmp.l	-$7e46(a6),d0
	blt.w	c_040aa
	subq.l	#1,-$7e46(a6)
c_03d92:
	addq.l	#1,-$7e46(a6)
c_03d96:
	move.l	-$7e3e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7e46(a6),d0
	sub.l	-$7e92(a6),d0
	cmp.l	d1,d0
	bne.w	c_0407e
	move.l	-$7e3e(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
	addq.l	#6,-$7e3e(a6)
	tst.l	-$7e56(a6)
	bne.w	c_03dea
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	movea.l	-$7c16(a6),a2
	move.l	-$7e4e(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_03e26
c_03dea:
	movea.l	-$7c16(a6),a2
	move.l	-$7e4e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	cmp.l	d1,d0
	beq.w	c_03e26
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	15,$09,'*2 Phase error'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_03e26:
	addq.l	#1,-$7e4e(a6)
	move.l	-$7e66(a6),d0
	addq.l	#1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04072
	move.l	-$7e72(a6),d0
	tst.l	d0
	beq.w	c_03e7c
	cmpi.l	#$fffe,-$7e66(a6)
	bne.w	c_03e7c
	move.l	-$7e3e(a6),d0
	subq.l	#6,d0
	sub.l	-$7e96(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03e70
	divs.w	d1,d0
	bvs.s	c_03e70
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03e78
c_03e70:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03e78:
	move.l	d0,-$7e66(a6)
c_03e7c:
	tst.l	-$7d86(a6)
	ble.w	c_03ed4
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e66(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_03ec0
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_03ec0:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
	bra.w	c_04068
c_03ed4:
	move.l	-$7d7e(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03ef0
	divs.w	d1,d0
	bvs.s	c_03ef0
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03ef8
c_03ef0:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03ef8:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e66(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03f18
	divs.w	d1,d0
	bvs.s	c_03f18
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03f20
c_03f18:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03f20:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	c_03f54
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	bra.w	c_04068
c_03f54:
	move.l	-$7d7e(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03f70
	divs.w	d1,d0
	bvs.s	c_03f70
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03f78
c_03f70:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03f78:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e66(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03f98
	divs.w	d1,d0
	bvs.s	c_03f98
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03fa0
c_03f98:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03fa0:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	c_04016
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	moveq	#100,d1
	jsr	$1448(a5)
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03fde
	divs.w	d1,d0
	bvs.s	c_03fde
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03fe6
c_03fde:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03fe6:
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	bra.w	c_04068
c_04016:
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e66(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_04052
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_04052:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
	move.l	-$7e66(a6),-$7d7e(a6)
c_04068:
	move.l	-$7e66(a6),-$7d7e(a6)
	bra.w	c_0407a
c_04072:
	move.l	#$438,-$7e3e(a6)
c_0407a:
	bra.w	c_03d96
c_0407e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_03d92
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	c_040aa
	addq.l	#1,-$7e46(a6)
	jmp	(c_03d92-code).l
c_040aa:
	rts
c_040ac:
	bra.w	c_040be
c_040b0:
	move.l	(sp)+,-$7fde(a6)
	move.l	(sp)+,-$7e2e(a6)
	move.l	(sp)+,-$7e32(a6)
	rts
c_040be:
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e2e(a6),-(sp)
	move.l	-$7fde(a6),-(sp)
	pea	c_040b0(pc)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#1,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#18,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04114
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e46(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_04114:
	moveq	#16,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_04128
	addq.l	#2,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_04128:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_04186
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_0415c
	move.l	-$7e7e(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-$7e7e(a6)
	addq.l	#2,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_0415c:
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_04186
	move.l	-$7e7e(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	addq.l	#2,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_04186:
	tst.l	-$7e7e(a6)
	beq.w	c_0421e
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	c_041c8
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_041c8
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_041bc
	jsr	(c_0eefa-code).l
c_041bc:
	moveq	#0,d0
	move.l	d0,-$7e7e(a6)
	jmp	(c_0eec4-code).l
c_041c8:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_041fe
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_04206
c_041fe:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_04206:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	bne.w	c_0421c
	jsr	(c_03d82-code).l
c_0421c:
	rts
c_0421e:
	addq.l	#1,-$7e46(a6)
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	c_0423a
	move.l	#$0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0423a:
	moveq	#4,d0
	move.l	-$7e2a(a6),d5
	lsr.l	d0,d5
	addq.l	#1,d5
	subq.l	#1,d5
	bne.s	c_0424e
	jmp	(c_042e4-code).l
c_0424e:
	subq.l	#1,d5
	bne.s	c_04258
	jmp	(c_0438a-code).l
c_04258:
	subq.l	#1,d5
	bne.s	c_04262
	jmp	(c_04434-code).l
c_04262:
	subq.l	#1,d5
	bne.s	c_0426c
	jmp	(c_044de-code).l
c_0426c:
	subq.l	#1,d5
	bne.s	c_04276
	jmp	(c_04588-code).l
c_04276:
	subq.l	#1,d5
	bne.s	c_04280
	jmp	(c_04632-code).l
c_04280:
	subq.l	#1,d5
	bne.s	c_0428a
	jmp	(c_046dc-code).l
c_0428a:
	subq.l	#1,d5
	bne.s	c_04294
	jmp	(c_04786-code).l
c_04294:
	subq.l	#1,d5
	bne.s	c_0429e
	jmp	(c_04830-code).l
c_0429e:
	subq.l	#1,d5
	bne.s	c_042a8
	jmp	(c_048da-code).l
c_042a8:
	subq.l	#1,d5
	bne.s	c_042b2
	jmp	(c_04984-code).l
c_042b2:
	subq.l	#1,d5
	bne.s	c_042bc
	jmp	(c_04a2e-code).l
c_042bc:
	subq.l	#1,d5
	bne.s	c_042c6
	jmp	(c_0ee20-code).l
c_042c6:
	subq.l	#1,d5
	bne.s	c_042d0
	jmp	(c_0ee20-code).l
c_042d0:
	subq.l	#1,d5
	bne.s	c_042da
	jmp	(c_0ee20-code).l
c_042da:
	subq.l	#1,d5
	bne.s	c_042e4
	jmp	(c_0ee20-code).l
c_042e4:
	move.l	-$7e2a(a6),d5
	addq.l	#1,d5
	subq.l	#1,d5
	bne.s	c_042f4
	jmp	(c_0ee20-code).l
c_042f4:
	subq.l	#1,d5
	bne.s	c_042fe
	jmp	(c_0ee20-code).l
c_042fe:
	subq.l	#1,d5
	bne.s	c_04308
	jmp	(c_0ee20-code).l
c_04308:
	subq.l	#1,d5
	bne.s	c_04312
	jmp	(c_04ad8-code).l
c_04312:
	subq.l	#1,d5
	bne.s	c_0431c
	jmp	(c_0ee20-code).l
c_0431c:
	subq.l	#1,d5
	bne.s	c_04326
	jmp	(c_0ee20-code).l
c_04326:
	subq.l	#1,d5
	bne.s	c_04330
	jmp	(c_04ade-code).l
c_04330:
	subq.l	#1,d5
	bne.s	c_0433a
	jmp	(c_0ee20-code).l
c_0433a:
	subq.l	#1,d5
	bne.s	c_04344
	jmp	(c_04cdc-code).l
c_04344:
	subq.l	#1,d5
	bne.s	c_0434e
	jmp	(c_0ee20-code).l
c_0434e:
	subq.l	#1,d5
	bne.s	c_04358
	jmp	(c_05862-code).l
c_04358:
	subq.l	#1,d5
	bne.s	c_04362
	jmp	(c_059f2-code).l
c_04362:
	subq.l	#1,d5
	bne.s	c_0436c
	jmp	(c_04ade-code).l
c_0436c:
	subq.l	#1,d5
	bne.s	c_04376
	jmp	(BEF0D-code).l
c_04376:
	subq.l	#1,d5
	bne.s	c_04380
	jmp	(PROCIN-code).l
c_04380:
	subq.l	#1,d5
	bne.s	c_0438a
	jmp	(BEF0F-code).l
c_0438a:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$000f		; sub.l	#$f,d5
	subq.l	#1,d5
	bne.s	c_0439e
	jmp	(c_0ee20-code).l
c_0439e:
	subq.l	#1,d5
	bne.s	c_043a8
	jmp	(c_07e16-code).l
c_043a8:
	subq.l	#1,d5
	bne.s	c_043b2
	jmp	(c_0ee20-code).l
c_043b2:
	subq.l	#1,d5
	bne.s	c_043bc
	jmp	(PRINTIN-code).l
c_043bc:
	subq.l	#1,d5
	bne.s	c_043c6
	jmp	(c_0ee20-code).l
c_043c6:
	subq.l	#1,d5
	bne.s	c_043d0
	jmp	(c_0ee20-code).l
c_043d0:
	subq.l	#1,d5
	bne.s	c_043da
	jmp	(c_0ee20-code).l
c_043da:
	subq.l	#1,d5
	bne.s	c_043e4
	jmp	(c_0ee20-code).l
c_043e4:
	subq.l	#1,d5
	bne.s	c_043ee
	jmp	(c_0ee20-code).l
c_043ee:
	subq.l	#1,d5
	bne.s	c_043f8
	jmp	(BEF19-code).l
c_043f8:
	subq.l	#1,d5
	bne.s	c_04402
	jmp	(BEF1A-code).l
c_04402:
	subq.l	#1,d5
	bne.s	c_0440c
	jmp	(c_0ee20-code).l
c_0440c:
	subq.l	#1,d5
	bne.s	c_04416
	jmp	(BEF1C-code).l
c_04416:
	subq.l	#1,d5
	bne.s	c_04420
	jmp	(BEF1D-code).l
c_04420:
	subq.l	#1,d5
	bne.s	c_0442a
	jmp	(BEF1E-code).l
c_0442a:
	subq.l	#1,d5
	bne.s	c_04434
	jmp	(BEF1F-code).l
c_04434:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$001f		; sub.l	#$1f,d5
	subq.l	#1,d5
	bne.s	c_04448
	jmp	(BEF20-code).l
c_04448:
	subq.l	#1,d5
	bne.s	c_04452
	jmp	(c_09b22-code).l
c_04452:
	subq.l	#1,d5
	bne.s	c_0445c
	jmp	(c_0ee20-code).l
c_0445c:
	subq.l	#1,d5
	bne.s	c_04466
	jmp	(BEF23-code).l
c_04466:
	subq.l	#1,d5
	bne.s	c_04470
	jmp	(c_09bce-code).l
c_04470:
	subq.l	#1,d5
	bne.s	c_0447a
	jmp	(c_09be8-code).l
c_0447a:
	subq.l	#1,d5
	bne.s	c_04484
	jmp	(BEF26-code).l
c_04484:
	subq.l	#1,d5
	bne.s	c_0448e
	jmp	(c_09e80-code).l
c_0448e:
	subq.l	#1,d5
	bne.s	c_04498
	jmp	(c_0ee20-code).l
c_04498:
	subq.l	#1,d5
	bne.s	c_044a2
	jmp	(c_0ee20-code).l
c_044a2:
	subq.l	#1,d5
	bne.s	c_044ac
	jmp	(BEF2A-code).l
c_044ac:
	subq.l	#1,d5
	bne.s	c_044b6
	jmp	(c_0a0a4-code).l
c_044b6:
	subq.l	#1,d5
	bne.s	c_044c0
	jmp	(c_0ee20-code).l
c_044c0:
	subq.l	#1,d5
	bne.s	c_044ca
	jmp	(c_0ee20-code).l
c_044ca:
	subq.l	#1,d5
	bne.s	c_044d4
	jmp	(BEF2E-code).l
c_044d4:
	subq.l	#1,d5
	bne.s	c_044de
	jmp	(BEF2F-code).l
c_044de:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$002f		; sub.l	#$2f,d5
	subq.l	#1,d5
	bne.s	c_044f2
	jmp	(c_0a5ae-code).l
c_044f2:
	subq.l	#1,d5
	bne.s	c_044fc
	jmp	(c_0a5ae-code).l
c_044fc:
	subq.l	#1,d5
	bne.s	c_04506
	jmp	(c_0a5ae-code).l
c_04506:
	subq.l	#1,d5
	bne.s	c_04510
	jmp	(BEF33-code).l
c_04510:
	subq.l	#1,d5
	bne.s	c_0451a
	jmp	(c_0a748-code).l
c_0451a:
	subq.l	#1,d5
	bne.s	c_04524
	jmp	(c_0ee20-code).l
c_04524:
	subq.l	#1,d5
	bne.s	c_0452e
	jmp	(c_0a7b0-code).l
c_0452e:
	subq.l	#1,d5
	bne.s	c_04538
	jmp	(BEF37-code).l
c_04538:
	subq.l	#1,d5
	bne.s	c_04542
	jmp	(BEF38-code).l
c_04542:
	subq.l	#1,d5
	bne.s	c_0454c
	jmp	(BEF39-code).l
c_0454c:
	subq.l	#1,d5
	bne.s	c_04556
	jmp	(c_0aeea-code).l
c_04556:
	subq.l	#1,d5
	bne.s	c_04560
	jmp	(c_0aeea-code).l
c_04560:
	subq.l	#1,d5
	bne.s	c_0456a
	jmp	(BEF3C-code).l
c_0456a:
	subq.l	#1,d5
	bne.s	c_04574
	jmp	(BEF3D-code).l
c_04574:
	subq.l	#1,d5
	bne.s	c_0457e
	jmp	(c_0ee20-code).l
c_0457e:
	subq.l	#1,d5
	bne.s	c_04588
	jmp	(c_0ee20-code).l
c_04588:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$003f		; sub.l	#$3f,d5
	subq.l	#1,d5
	bne.s	c_0459c
	jmp	(BEF40-code).l
c_0459c:
	subq.l	#1,d5
	bne.s	c_045a6
	jmp	(BEF40-code).l
c_045a6:
	subq.l	#1,d5
	bne.s	c_045b0
	jmp	(c_0b328-code).l
c_045b0:
	subq.l	#1,d5
	bne.s	c_045ba
	jmp	(BEF43-code).l
c_045ba:
	subq.l	#1,d5
	bne.s	c_045c4
	jmp	(BEF44-code).l
c_045c4:
	subq.l	#1,d5
	bne.s	c_045ce
	jmp	(BEF45-code).l
c_045ce:
	subq.l	#1,d5
	bne.s	c_045d8
	jmp	(BEF46-code).l
c_045d8:
	subq.l	#1,d5
	bne.s	c_045e2
	jmp	(BEF47-code).l
c_045e2:
	subq.l	#1,d5
	bne.s	c_045ec
	jmp	(BEF48-code).l
c_045ec:
	subq.l	#1,d5
	bne.s	c_045f6
	jmp	(c_0ee20-code).l
c_045f6:
	subq.l	#1,d5
	bne.s	c_04600
	jmp	(BEF4A-code).l
c_04600:
	subq.l	#1,d5
	bne.s	c_0460a
	jmp	(c_0bf2c-code).l
c_0460a:
	subq.l	#1,d5
	bne.s	c_04614
	jmp	(c_0ee20-code).l
c_04614:
	subq.l	#1,d5
	bne.s	c_0461e
	jmp	(c_0ee20-code).l
c_0461e:
	subq.l	#1,d5
	bne.s	c_04628
	jmp	(c_0ee20-code).l
c_04628:
	subq.l	#1,d5
	bne.s	c_04632
	jmp	(BEF4F-code).l
c_04632:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$004f		; sub.l	#$4f,d5
	subq.l	#1,d5
	bne.s	c_04646
	jmp	(BEF50-code).l
c_04646:
	subq.l	#1,d5
	bne.s	c_04650
	jmp	(c_0c4da-code).l
c_04650:
	subq.l	#1,d5
	bne.s	c_0465a
	jmp	(BEF52-code).l
c_0465a:
	subq.l	#1,d5
	bne.s	c_04664
	jmp	(c_0ee20-code).l
c_04664:
	subq.l	#1,d5
	bne.s	c_0466e
	jmp	(c_0ee20-code).l
c_0466e:
	subq.l	#1,d5
	bne.s	c_04678
	jmp	(BEF55-code).l
c_04678:
	subq.l	#1,d5
	bne.s	c_04682
	jmp	(BEF56-code).l
c_04682:
	subq.l	#1,d5
	bne.s	c_0468c
	jmp	(c_0ee20-code).l
c_0468c:
	subq.l	#1,d5
	bne.s	c_04696
	jmp	(c_0ee20-code).l
c_04696:
	subq.l	#1,d5
	bne.s	c_046a0
	jmp	(c_0ee20-code).l
c_046a0:
	subq.l	#1,d5
	bne.s	c_046aa
	jmp	(c_0ee20-code).l
c_046aa:
	subq.l	#1,d5
	bne.s	c_046b4
	jmp	(c_0ee20-code).l
c_046b4:
	subq.l	#1,d5
	bne.s	c_046be
	jmp	(c_0ee20-code).l
c_046be:
	subq.l	#1,d5
	bne.s	c_046c8
	jmp	(c_0ee20-code).l
c_046c8:
	subq.l	#1,d5
	bne.s	c_046d2
	jmp	(c_0ee20-code).l
c_046d2:
	subq.l	#1,d5
	bne.s	c_046dc
	jmp	(c_0ee20-code).l
c_046dc:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$005f		; sub.l	#$5f,d5
	subq.l	#1,d5
	bne.s	c_046f0
	jmp	(c_0c9d0-code).l
c_046f0:
	subq.l	#1,d5
	bne.s	c_046fa
	jmp	(c_0ee20-code).l
c_046fa:
	subq.l	#1,d5
	bne.s	c_04704
	jmp	(c_0ee20-code).l
c_04704:
	subq.l	#1,d5
	bne.s	c_0470e
	jmp	(BEF63-code).l
c_0470e:
	subq.l	#1,d5
	bne.s	c_04718
	jmp	(BEF64-code).l
c_04718:
	subq.l	#1,d5
	bne.s	c_04722
	jmp	(BEF64-code).l
c_04722:
	subq.l	#1,d5
	bne.s	c_0472c
	jmp	(BEF63-code).l
c_0472c:
	subq.l	#1,d5
	bne.s	c_04736
	jmp	(BEF63-code).l
c_04736:
	subq.l	#1,d5
	bne.s	c_04740
	jmp	(c_0ee20-code).l
c_04740:
	subq.l	#1,d5
	bne.s	c_0474a
	jmp	(c_0ee20-code).l
c_0474a:
	subq.l	#1,d5
	bne.s	c_04754
	jmp	(c_0ee20-code).l
c_04754:
	subq.l	#1,d5
	bne.s	c_0475e
	jmp	(c_0ee20-code).l
c_0475e:
	subq.l	#1,d5
	bne.s	c_04768
	jmp	(BEF6C-code).l
c_04768:
	subq.l	#1,d5
	bne.s	c_04772
	jmp	(BEF6D-code).l
c_04772:
	subq.l	#1,d5
	bne.s	c_0477c
	jmp	(c_0cdf6-code).l
c_0477c:
	subq.l	#1,d5
	bne.s	c_04786
	jmp	(c_0cdf6-code).l
c_04786:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$006f		; sub.l	#$6f,d5
	subq.l	#1,d5
	bne.s	c_0479a
	jmp	(c_0ee20-code).l
c_0479a:
	subq.l	#1,d5
	bne.s	c_047a4
	jmp	(c_0ee20-code).l
c_047a4:
	subq.l	#1,d5
	bne.s	c_047ae
	jmp	(c_0ee20-code).l
c_047ae:
	subq.l	#1,d5
	bne.s	c_047b8
	jmp	(c_0ee20-code).l
c_047b8:
	subq.l	#1,d5
	bne.s	c_047c2
	jmp	(c_0ee20-code).l
c_047c2:
	subq.l	#1,d5
	bne.s	c_047cc
	jmp	(c_0ee20-code).l
c_047cc:
	subq.l	#1,d5
	bne.s	c_047d6
	jmp	(c_0ce0a-code).l
c_047d6:
	subq.l	#1,d5
	bne.s	c_047e0
	jmp	(c_0ee20-code).l
c_047e0:
	subq.l	#1,d5
	bne.s	c_047ea
	jmp	(c_0ee20-code).l
c_047ea:
	subq.l	#1,d5
	bne.s	c_047f4
	jmp	(c_0ee20-code).l
c_047f4:
	subq.l	#1,d5
	bne.s	c_047fe
	jmp	(c_0ee20-code).l
c_047fe:
	subq.l	#1,d5
	bne.s	c_04808
	jmp	(c_0ee20-code).l
c_04808:
	subq.l	#1,d5
	bne.s	c_04812
	jmp	(c_0ee20-code).l
c_04812:
	subq.l	#1,d5
	bne.s	c_0481c
	jmp	(c_0ee20-code).l
c_0481c:
	subq.l	#1,d5
	bne.s	c_04826
	jmp	(c_0ee20-code).l
c_04826:
	subq.l	#1,d5
	bne.s	c_04830
	jmp	(c_0ee20-code).l
c_04830:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$007f		; sub.l	#$7f,d5
	subq.l	#1,d5
	bne.s	c_04844
	jmp	(c_0ee20-code).l
c_04844:
	subq.l	#1,d5
	bne.s	c_0484e
	jmp	(c_0ce1e-code).l
c_0484e:
	subq.l	#1,d5
	bne.s	c_04858
	jmp	(c_0ce1e-code).l
c_04858:
	subq.l	#1,d5
	bne.s	c_04862
	jmp	(c_0ee20-code).l
c_04862:
	subq.l	#1,d5
	bne.s	c_0486c
	jmp	(c_0ee20-code).l
c_0486c:
	subq.l	#1,d5
	bne.s	c_04876
	jmp	(c_0ee20-code).l
c_04876:
	subq.l	#1,d5
	bne.s	c_04880
	jmp	(c_0ee20-code).l
c_04880:
	subq.l	#1,d5
	bne.s	c_0488a
	jmp	(c_0ee20-code).l
c_0488a:
	subq.l	#1,d5
	bne.s	c_04894
	jmp	(c_0ee20-code).l
c_04894:
	subq.l	#1,d5
	bne.s	c_0489e
	jmp	(c_0ee20-code).l
c_0489e:
	subq.l	#1,d5
	bne.s	c_048a8
	jmp	(c_0ee20-code).l
c_048a8:
	subq.l	#1,d5
	bne.s	c_048b2
	jmp	(c_0ee20-code).l
c_048b2:
	subq.l	#1,d5
	bne.s	c_048bc
	jmp	(c_0ee20-code).l
c_048bc:
	subq.l	#1,d5
	bne.s	c_048c6
	jmp	(c_0ee20-code).l
c_048c6:
	subq.l	#1,d5
	bne.s	c_048d0
	jmp	(c_0ee20-code).l
c_048d0:
	subq.l	#1,d5
	bne.s	c_048da
	jmp	(c_0ee20-code).l
c_048da:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$008f		; sub.l	#$8f,d5
	subq.l	#1,d5
	bne.s	c_048ee
	jmp	(c_0ee20-code).l
c_048ee:
	subq.l	#1,d5
	bne.s	c_048f8
	jmp	(BEF91-code).l
c_048f8:
	subq.l	#1,d5
	bne.s	c_04902
	jmp	(c_0cfbe-code).l
c_04902:
	subq.l	#1,d5
	bne.s	c_0490c
	jmp	(c_0cfc4-code).l
c_0490c:
	subq.l	#1,d5
	bne.s	c_04916
	jmp	(c_0d92c-code).l
c_04916:
	subq.l	#1,d5
	bne.s	c_04920
	jmp	(c_0cfd0-code).l
c_04920:
	subq.l	#1,d5
	bne.s	c_0492a
	jmp	(BEF96-code).l
c_0492a:
	subq.l	#1,d5
	bne.s	c_04934
	jmp	(c_0d21e-code).l
c_04934:
	subq.l	#1,d5
	bne.s	c_0493e
	jmp	(c_0d232-code).l
c_0493e:
	subq.l	#1,d5
	bne.s	c_04948
	jmp	(c_0d246-code).l
c_04948:
	subq.l	#1,d5
	bne.s	c_04952
	jmp	(c_0d25a-code).l
c_04952:
	subq.l	#1,d5
	bne.s	c_0495c
	jmp	(c_0d26e-code).l
c_0495c:
	subq.l	#1,d5
	bne.s	c_04966
	jmp	(c_0d288-code).l
c_04966:
	subq.l	#1,d5
	bne.s	c_04970
	jmp	(c_0d2a2-code).l
c_04970:
	subq.l	#1,d5
	bne.s	c_0497a
	jmp	(c_0d2bc-code).l
c_0497a:
	subq.l	#1,d5
	bne.s	c_04984
	jmp	(BEF9F-code).l
c_04984:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$009f		; sub.l	#$9f,d5
	subq.l	#1,d5
	bne.s	c_04998
	jmp	(c_0ee20-code).l
c_04998:
	subq.l	#1,d5
	bne.s	c_049a2
	jmp	(c_0d30c-code).l
c_049a2:
	subq.l	#1,d5
	bne.s	c_049ac
	jmp	(c_0d4c4-code).l
c_049ac:
	subq.l	#1,d5
	bne.s	c_049b6
	jmp	(c_0ee20-code).l
c_049b6:
	subq.l	#1,d5
	bne.s	c_049c0
	jmp	(c_0ee20-code).l
c_049c0:
	subq.l	#1,d5
	bne.s	c_049ca
	jmp	(c_0ee20-code).l
c_049ca:
	subq.l	#1,d5
	bne.s	c_049d4
	jmp	(c_0ee20-code).l
c_049d4:
	subq.l	#1,d5
	bne.s	c_049de
	jmp	(c_0ee20-code).l
c_049de:
	subq.l	#1,d5
	bne.s	c_049e8
	jmp	(c_0ee20-code).l
c_049e8:
	subq.l	#1,d5
	bne.s	c_049f2
	jmp	(c_0ee20-code).l
c_049f2:
	subq.l	#1,d5
	bne.s	c_049fc
	jmp	(c_0ee20-code).l
c_049fc:
	subq.l	#1,d5
	bne.s	c_04a06
	jmp	(c_0ee20-code).l
c_04a06:
	subq.l	#1,d5
	bne.s	c_04a10
	jmp	(c_0ee20-code).l
c_04a10:
	subq.l	#1,d5
	bne.s	c_04a1a
	jmp	(c_0ee20-code).l
c_04a1a:
	subq.l	#1,d5
	bne.s	c_04a24
	jmp	(c_0ee20-code).l
c_04a24:
	subq.l	#1,d5
	bne.s	c_04a2e
	jmp	(c_0ee20-code).l
c_04a2e:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00af		; sub.l	#$af,d5
	subq.l	#1,d5
	bne.s	c_04a42
	jmp	(c_0ee20-code).l
c_04a42:
	subq.l	#1,d5
	bne.s	c_04a4c
	jmp	(c_0ee20-code).l
c_04a4c:
	subq.l	#1,d5
	bne.s	c_04a56
	jmp	(c_0ee20-code).l
c_04a56:
	subq.l	#1,d5
	bne.s	c_04a60
	jmp	(c_0ee20-code).l
c_04a60:
	subq.l	#1,d5
	bne.s	c_04a6a
	jmp	(c_0ee20-code).l
c_04a6a:
	subq.l	#1,d5
	bne.s	c_04a74
	jmp	(c_0ee20-code).l
c_04a74:
	subq.l	#1,d5
	bne.s	c_04a7e
	jmp	(c_0ee20-code).l
c_04a7e:
	subq.l	#1,d5
	bne.s	c_04a88
	jmp	(BEFB7-code).l
c_04a88:
	subq.l	#1,d5
	bne.s	c_04a92
	jmp	(c_0ee20-code).l
c_04a92:
	subq.l	#1,d5
	bne.s	c_04a9c
	jmp	(c_0ee20-code).l
c_04a9c:
	subq.l	#1,d5
	bne.s	c_04aa6
	jmp	(c_0ee20-code).l
c_04aa6:
	subq.l	#1,d5
	bne.s	c_04ab0
	jmp	(c_0ee20-code).l
c_04ab0:
	subq.l	#1,d5
	bne.s	c_04aba
	jmp	(c_0ee20-code).l
c_04aba:
	subq.l	#1,d5
	bne.s	c_04ac4
	jmp	(c_0ee20-code).l
c_04ac4:
	subq.l	#1,d5
	bne.s	c_04ace
	jmp	(c_0ee20-code).l
c_04ace:
	subq.l	#1,d5
	bne.s	c_04ad8
	jmp	(c_0ee20-code).l
c_04ad8:
	jmp	(c_0eec4-code).l
c_04ade:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2e(a6)
	jsr	(c_0f898-code).l
	jsr	(c_03d82-code).l
c_04b0c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	beq.w	c_04b4c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,$09,'IF without THEN',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	jsr	(c_040ac-code).l
	bra.w	c_04b0c
c_04b4c:
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e46(a6),d0
	move.l	d0,-$7e32(a6)
	addq.l	#2,-$7e46(a6)
	cmpi.l	#$cb,-$7e2e(a6)
	sge	d1
	cmpi.l	#$d1,-$7e2e(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04bda
	subq.l	#6,-$7e52(a6)
	move.l	#$6100,d1
	move.l	-$7e52(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e2e(a6)
	addq.l	#2,-$7e52(a6)
	move.l	-$7d52(a6),-$7fde(a6)
	moveq	#0,d0
	move.l	d0,-$7d52(a6)
	bra.w	c_04bf2
c_04bda:
	jsr	(c_1a1b4-code).l
	jsr	(c_1932e-code).l
	jsr	(c_1aa26-code).l
	moveq	#0,d0
	move.l	d0,-$7fde(a6)
c_04bf2:
	jsr	(c_03d82-code).l
c_04bf8:
	move.l	-$7e32(a6),d1
	cmp.l	-$7e46(a6),d1
	sgt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04c26
	jsr	(c_040ac-code).l
	bra.w	c_04bf8
c_04c26:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#2,d1
	seq	d1
	move.l	-$7e32(a6),d0
	cmp.l	-$7e46(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04cb0
	move.l	-$7e52(a6),d0
	addq.l	#4,d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e46(a6),d0
	move.l	d0,-$7e32(a6)
	jsr	(c_1a95c-code).l
	addq.l	#2,-$7e46(a6)
	jsr	(c_03d82-code).l
c_04c9a:
	move.l	-$7e32(a6),d0
	cmp.l	-$7e46(a6),d0
	ble.w	c_04cb0
	jsr	(c_040ac-code).l
	bra.w	c_04c9a
c_04cb0:
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	-$7fde(a6),d0
	tst.l	d0
	beq.w	c_04cd6
	jsr	(c_19e82-code).l
c_04cd6:
	jmp	(c_0eec4-code).l
c_04cdc:
	bra.w	c_04ce6
c_04ce0:
	move.l	(sp)+,-$7d82(a6)
	rts
c_04ce6:
	move.l	-$7d0e(a6),d0
	lea	-$7d82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04ce0(pc)
	move.l	-$7e46(a6),-$7e32(a6)
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e46(a6)
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	bra.w	c_04d44
c_04d3a:
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7cce(a6)
	rts
c_04d44:
	moveq	#8,d0
	lea	-$7cce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04d3a(pc)
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d1
	subq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f3		; sub.l	#$f3,d1
	seq	d1
	move.l	-$7e46(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00fd		; sub.l	#$fd,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04da0
	moveq	#3,d0
	move.l	d0,-$7e1e(a6)
c_04da0:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	jsr	(c_0f8bc-code).l
	move.l	-$7e26(a6),d0
	moveq	#1,d1
	or.l	d0,d1
	subq.l	#1,d1
	seq	d1
	moveq	#6,d0
	cmp.l	-$7e32(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04de6
	move.l	-$7e26(a6),d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_04de6:
	move.l	-$7e22(a6),-$7fca(a6)
	jsr	(c_0f2ea-code).l
	move.l	-$7fe6(a6),-$7e22(a6)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f8bc-code).l
	moveq	#2,d1
	cmp.l	-$7e26(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d82(a6),d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_04e42
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
	bra.w	c_04e64
c_04e42:
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7f96(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f96(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-$7cce(a6)
c_04e64:
	moveq	#16,d1
	moveq	#4,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	cmp.l	d2,d0
	bge.s	c_04e84
	move.l	d2,d0
c_04e84:
	lsl.l	d1,d0
	add.l	d0,-$7cce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#45,d1
	sub.l	d1,d0
	bne.w	c_055d6
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	d0,d1
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0507a
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_04fba
	jsr	(c_05806-code).l
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	tst.l	-$7dc2(a6)
	bge.w	c_04f7e
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	bra.w	c_04f8c
c_04f7e:
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
c_04f8c:
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_04fae
	move.l	#$2,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_04fb4
c_04fae:
	jsr	(c_19a6c-code).l
c_04fb4:
	jmp	(EXNEXT-code).l
c_04fba:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_0507a
	jsr	(c_19ea6-code).l
	jsr	(c_05806-code).l
	jsr	(c_19ea6-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jsr	(c_19ee8-code).l
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	tst.l	-$7dc2(a6)
	bge.w	c_0503e
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	bra.w	c_0504c
c_0503e:
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
c_0504c:
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_0506e
	move.l	#$4,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_05074
c_0506e:
	jsr	(c_19a6c-code).l
c_05074:
	jmp	(EXNEXT-code).l
c_0507a:
	jsr	(c_0f8bc-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
	moveq	#16,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	lsl.l	d1,d0
	add.l	d0,-$7cce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e52(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7dc2(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	#$6f,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_05114
	jsr	(c_1932e-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	bra.w	c_05166
c_05114:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_05136
	jsr	(c_192fa-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	bra.w	c_05166
c_05136:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
c_05166:
	move.l	-$7fba(a6),-(sp)
	move.l	#$6c,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_05288
	jsr	(c_05806-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	move.l	-$7e52(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_0526e
	move.l	#$4,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_05282
c_0526e:
	move.l	#$2,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jsr	(c_19a6c-code).l
c_05282:
	jmp	(EXNEXT-code).l
c_05288:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_05354
	jsr	(c_19ea6-code).l
	jsr	(c_05806-code).l
	jsr	(c_19ea6-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jsr	(c_19ee8-code).l
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	move.l	-$7e52(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_0533a
	move.l	#$8,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_0534e
c_0533a:
	move.l	#$4,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jsr	(c_19a6c-code).l
c_0534e:
	jmp	(EXNEXT-code).l
c_05354:
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_054aa
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7f9e(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	jsr	(c_05806-code).l
	jsr	(c_1942c-code).l
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	#$13,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19d2a-code).l
	move.l	#$33,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	#$c,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jmp	(EXNEXT-code).l
c_054aa:
	tst.l	-$7e26(a6)
	bne.w	c_055d2
	jsr	(c_193f0-code).l
	jsr	(c_19bc8-code).l
	move.l	-$7f9e(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	jsr	(c_05806-code).l
	jsr	(c_1942c-code).l
	move.l	-$7fae(a6),-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_19bc8-code).l
	move.l	#$14,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19d2a-code).l
	move.l	-$7fae(a6),-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	#$34,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	#$14,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jmp	(EXNEXT-code).l
c_055d2:
	bra.w	EXNEXT
c_055d6:
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_05686
	jsr	(c_05806-code).l
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_0567a
	move.l	#$2,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_05680
c_0567a:
	jsr	(c_19a6c-code).l
c_05680:
	jmp	(EXNEXT-code).l
c_05686:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_0572e
	jsr	(c_19ea6-code).l
	jsr	(c_05806-code).l
	jsr	(c_19ea6-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jsr	(c_19ee8-code).l
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_196fe-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_05722
	move.l	#$4,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	bra.w	c_05728
c_05722:
	jsr	(c_19a6c-code).l
c_05728:
	jmp	(EXNEXT-code).l
c_0572e:
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_05774
	jsr	(c_19408-code).l
	move.l	#$93,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	#$6,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jmp	(EXNEXT-code).l
c_05774:
	tst.l	-$7e26(a6)
	bne.w	EXNEXT
	jsr	(c_19408-code).l
	move.l	#$92,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	jsr	(c_057d0-code).l
	move.l	#$a,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp

EXNEXT:
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_057ca
	addq.l	#3,-$7e46(a6)
c_057ca:
	jmp	(c_0eec4-code).l
c_057d0:
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b098-code).l
	addq.l	#4,sp
	move.l	-$7cca(a6),d0
	tst.l	d0
	beq.w	c_05804
	move.l	-$7e52(a6),d0
	sub.l	-$7cca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cca(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
c_05804:
	rts
c_05806:
	bra.w	c_05814
c_0580a:
	move.l	(sp)+,-$7dc2(a6)
	move.l	(sp)+,-$7e22(a6)
	rts
c_05814:
	move.l	-$7e22(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	pea	c_0580a(pc)
	jsr	(c_1a95c-code).l
	jsr	(c_03d82-code).l
c_0582c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#9,d1
	sub.l	d1,d0
	beq.w	c_05848
	jsr	(c_040ac-code).l
	bra.w	c_0582c
c_05848:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	c_05860
	move.l	#$0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_05860:
	rts
c_05862:
	bra.w	c_05870
c_05866:
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7cce(a6)
	rts
c_05870:
	moveq	#10,d0
	lea	-$7cce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05866(pc)
	move.l	-$7e46(a6),-$7e32(a6)
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e46(a6),d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e46(a6)
	move.l	-$7e52(a6),-$7e2e(a6)
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_058f0
	move.l	-$7d8a(a6),d0
	tst.l	d0
	beq.w	c_058f0
	move.l	#$7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_058f0:
	jsr	(c_1a1b4-code).l
	jsr	(c_03d82-code).l
c_058fc:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	beq.w	c_05916
	jsr	(c_040ac-code).l
	bra.w	c_058fc
c_05916:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	c_0592e
	move.l	#$0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0592e:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
	jsr	(c_0f898-code).l
	cmpi.l	#$cb,-$7e32(a6)
	sge	d1
	cmpi.l	#$d1,-$7e32(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_059a6
	subq.l	#6,-$7e52(a6)
	move.l	#$6100,d1
	move.l	-$7e52(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	bra.w	c_059ba
c_059a6:
	jsr	(c_1932e-code).l
	move.l	#$0,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
c_059ba:
	move.l	-$7e2e(a6),d0
	sub.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b098-code).l
	addq.l	#4,sp
	move.l	-$7cca(a6),d0
	tst.l	d0
	beq.w	c_059ec
	move.l	-$7e52(a6),d0
	sub.l	-$7cca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cca(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
c_059ec:
	jmp	(c_0eec4-code).l
c_059f2:
	bra.w	c_05a00
c_059f6:
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7cce(a6)
	rts
c_05a00:
	moveq	#11,d0
	lea	-$7cce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_059f6(pc)
	addq.l	#2,-$7e46(a6)
	move.l	-$7e52(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f898-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00cb		; sub.l	#$cb,d1
	sge	d1
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d1		; sub.l	#$d1,d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_05ab0
	subq.l	#6,-$7e52(a6)
	move.l	#$6100,d1
	move.l	-$7e52(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e2e(a6)
	addq.l	#2,-$7e52(a6)
	bra.w	c_05abc
c_05ab0:
	jsr	(c_1932e-code).l
	jsr	(c_1aa26-code).l
c_05abc:
	jsr	(c_03d82-code).l
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_05aea
	move.l	-$7d8a(a6),d0
	tst.l	d0
	beq.w	c_05aea
	move.l	#$7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_05aea:
	jsr	(c_1a1b4-code).l
c_05af0:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	beq.w	c_05b0a
	jsr	(c_040ac-code).l
	bra.w	c_05af0
c_05b0a:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	c_05b22
	move.l	#$0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_05b22:
	addq.l	#1,-$7e46(a6)
	move.l	#$0,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7e32(a6),d0
	sub.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b098-code).l
	addq.l	#4,sp
	move.l	-$7cca(a6),d0
	tst.l	d0
	beq.w	c_05b66
	move.l	-$7e52(a6),d0
	sub.l	-$7cca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cca(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
c_05b66:
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l

BEF0D:
	addq.l	#3,-$7e46(a6)
	jsr	(c_1a95c-code).l
	tst.l	-$7e3a(a6)
	bne.w	c_05bbe
	move.l	-$7e52(a6),-$7e3a(a6)
	move.l	-$7e52(a6),-$7e16(a6)
	addq.l	#4,-$7e52(a6)
	jsr	(c_05c26-code).l
	move.l	-$7e52(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e36(a6)
	jsr	(c_19360-code).l
	bra.w	c_05c0a
c_05bbe:
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e16(a6),-(sp)
	jsr	(c_1b13a-code).l
	addq.l	#8,sp
	move.l	-$7e52(a6),-$7e16(a6)
	addq.l	#4,-$7e52(a6)
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e36(a6),-(sp)
	jsr	(c_1b13a-code).l
	addq.l	#8,sp
	jsr	(c_05c26-code).l
	move.l	-$7e52(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e36(a6)
	jsr	(c_19360-code).l
c_05c0a:
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_05c26:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f898-code).l
	move.l	#$c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_05c26
	rts

PROCIN:
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	moveq	#7,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_05cb0
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1e7e8-code).l
	addq.l	#4,sp
	addq.l	#2,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_05cb0:
	moveq	#6,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	BEF0F
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$10000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_05dc8
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d12
	move.l	#$84,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1abe6-code).l
	addq.l	#8,sp
c_05d12:
	moveq	#2,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d2e
	move.l	#$84,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1ab7e-code).l
	addq.l	#8,sp
c_05d2e:
	moveq	#3,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d3e
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
c_05d3e:
	moveq	#4,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d4e
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
c_05d4e:
	moveq	#5,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d5e
	moveq	#1,d0
	move.l	d0,-$7d8e(a6)
c_05d5e:
	moveq	#6,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d6e
	moveq	#0,d0
	move.l	d0,-$7d8e(a6)
c_05d6e:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d7e
	moveq	#-1,d0
	move.l	d0,-$7e1a(a6)
c_05d7e:
	moveq	#8,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05d8e
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
c_05d8e:
	addq.l	#2,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_05dc2
c_05da2:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#62,d1
	sub.l	d1,d0
	ble.w	c_05da2
	addq.l	#1,-$7e46(a6)
c_05dc2:
	jmp	(c_0eec4-code).l
c_05dc8:
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-$7e12(a6)
	addq.l	#2,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_06856
	moveq	#0,d0
	move.l	d0,-$7e2a(a6)
c_05e02:
	movea.l	-$7c12(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_05e22
	addq.l	#1,-$7e2a(a6)
	bra.w	c_05e02
c_05e22:
	moveq	#0,d0
	move.l	d0,-$7e0a(a6)
	moveq	#0,d0
	move.l	d0,-$7e06(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_05e46
	addq.l	#1,-$7e46(a6)
c_05e46:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_05fa2
c_05e70:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	move.l	$6c(a5),$68(a5)
	jsr	(c_0eefa-code).l
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e02(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
	move.l	-$7e32(a6),d0
	moveq	#0,d1
	subq.b	#2,d1
	and.l	d0,d1
	moveq	#62,d0
	sub.l	d0,d1
	seq	d1
	moveq	#73,d0
	cmp.l	-$7e32(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_05f4c
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_05f4c
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f8		; sub.l	#$f8,d1
	sgt	d1
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ff		; sub.l	#$ff,d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_05f4c
	addq.l	#4,-$7e06(a6)
c_05f4c:
	moveq	#21,d0
	cmp.l	-$7e32(a6),d0
	seq	d0
	moveq	#62,d1
	cmp.l	-$7e32(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#63,d0
	cmp.l	-$7e32(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#73,d1
	cmp.l	-$7e32(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$d9,-$7e32(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_05f98
	addq.l	#1,-$7e46(a6)
c_05f98:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_05fa2:
	cmp.l	a3,d0
	ble.w	c_05e70
	movea.l	(sp)+,a3
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7e06(a6),-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dfa(a6)
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_063ac
c_05ffc:
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e02(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7e26(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#1,d0
	or.l	d2,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_062d4
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	cmpi.l	#$ff,-$7df2(a6)
	bne.w	c_06114
	moveq	#-1,d0
	move.l	d0,-$7df2(a6)
c_06114:
	tst.l	-$7df2(a6)
	slt	d1
	tst.l	-$7e26(a6)
	slt	d0
	eor.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_06150
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,$09,'Type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_06150:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_062ca
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_062c0
	tst.l	-$7df2(a6)
	bge.w	c_061d6
	jsr	(c_193d8-code).l
	move.l	#$39,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7dfa(a6),d0
	add.l	-$7e0a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
	bra.w	c_062b8
c_061d6:
	jsr	(c_1cac4-code).l
	move.l	-$7e26(a6),d1
	cmp.l	-$7df2(a6),d1
	seq	d1
	tst.l	-$7df2(a6)
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0622a
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_06276
c_0622a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c4da-code).l
	lea	$10(sp),sp
	move.l	-$7e26(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
c_06276:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06290
	move.l	d1,d0
c_06290:
	add.l	-$7e0a(a6),d0
	add.l	-$7dfa(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
c_062b8:
	addq.l	#4,-$7dfa(a6)
	bra.w	c_062c6
c_062c0:
	jsr	(c_0686c-code).l
c_062c6:
	bra.w	c_062d0
c_062ca:
	jsr	(c_0686c-code).l
c_062d0:
	bra.w	c_0637e
c_062d4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e0		; sub.l	#$e0,d0
	sge	d0
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ef		; sub.l	#$ef,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_0635a
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1bd04-code).l
	lea	$1a(sp),sp
	move.l	$6c(a5),$68(a5)
	bra.w	c_0637e
c_0635a:
	jsr	(c_0f8bc-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
c_0637e:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06398
	move.l	d1,d0
c_06398:
	add.l	d0,-$7e0a(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_063ac:
	cmp.l	a3,d0
	bge.w	c_05ffc
	movea.l	(sp)+,a3
	move.l	-$7e12(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_06826
c_063f4:
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e02(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7e26(a6)
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_067d4
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#1,d0
	or.l	d2,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_067ac
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	cmpi.l	#$ff,-$7df2(a6)
	bne.w	c_064f4
	moveq	#-1,d0
	move.l	d0,-$7df2(a6)
c_064f4:
	move.l	-$7dfe(a6),-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0661e
	subq.l	#4,-$7dfa(a6)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dfa(a6),d0
	add.l	-$7e0a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_065ce
	tst.l	-$7df2(a6)
	bge.w	c_0659c
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a50-code).l
	move.l	-$7f3a(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f3e(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	bra.w	c_065ca
c_0659c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_065ca:
	bra.w	c_0661a
c_065ce:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c7ae-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
c_0661a:
	bra.w	c_067a8
c_0661e:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	-$7df2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	add.l	d0,-$7eba(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7df2(a6),d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_0672c
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_066fc
	jsr	(c_1cac4-code).l
	tst.l	-$7df2(a6)
	bge.w	c_066ca
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a50-code).l
	move.l	-$7d42(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	bra.w	c_066f8
c_066ca:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_066f8:
	bra.w	c_06728
c_066fc:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_06728:
	bra.w	c_067a8
c_0672c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c7ae-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_0678c
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
	bra.w	c_067a8
c_0678c:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
c_067a8:
	bra.w	c_067d0
c_067ac:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_067c6
	move.l	d1,d0
c_067c6:
	add.l	d0,-$7dfe(a6)
	move.l	$6c(a5),$68(a5)
c_067d0:
	bra.w	c_067f8
c_067d4:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_067ee
	move.l	d1,d0
c_067ee:
	add.l	d0,-$7dfe(a6)
	move.l	$6c(a5),$68(a5)
c_067f8:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06812
	move.l	d1,d0
c_06812:
	sub.l	d0,-$7e0a(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_06826:
	cmp.l	a3,d0
	ble.w	c_063f4
	movea.l	(sp)+,a3
	move.l	-$7e06(a6),d0
	add.l	-$7dfe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	bra.w	c_06866
c_06856:
	move.l	-$7e12(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
c_06866:
	jmp	(c_0eec4-code).l
c_0686c:
	tst.l	-$7df2(a6)
	bge.w	c_068ac
	jsr	(c_193d8-code).l
	move.l	#$39,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
	bra.w	c_069a6
c_068ac:
	move.l	-$7e26(a6),d0
	cmp.l	-$7df2(a6),d0
	bne.w	c_0692a
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_068fa
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_06926
c_068fa:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_06926:
	bra.w	c_069a6
c_0692a:
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_0695c
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c55a-code).l
	lea	$10(sp),sp
	bra.w	c_06978
c_0695c:
	move.l	#$1,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1c4da-code).l
	lea	$10(sp),sp
c_06978:
	move.l	-$7e26(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
c_069a6:
	rts

BEF0F:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,-$7e46(a6)
	moveq	#54,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0756e
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e82(a6)
	movea.l	-$7c1a(a6),a2
	move.l	-$7e82(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	moveq	#26,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	bne.w	c_06a22
	move.l	-$7e7e(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	jmp	(c_0eec4-code).l
c_06a22:
	move.l	-$7e0e(a6),d1
	move.l	#$10000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_06a70
	addq.l	#3,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_06a6a
c_06a48:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_06a48
	addq.l	#1,-$7e46(a6)
c_06a6a:
	jmp	(c_0eec4-code).l
c_06a70:
	addq.l	#3,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	move.l	-$7e52(a6),-$7e2e(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0755c
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
	moveq	#4,d0
	move.l	d0,-$7d2a(a6)
	moveq	#0,d0
	move.l	d0,-$7d26(a6)
c_06aa2:
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_06ad2
	addq.l	#1,-$7e46(a6)
c_06ad2:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_06b32
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_06b32:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06b4c
	move.l	d1,d0
c_06b4c:
	add.l	d0,-$7d26(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06b70
	move.l	d1,d0
c_06b70:
	add.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_06b8a
	addq.l	#4,-$7d2a(a6)
c_06b8a:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_06aa2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	moveq	#0,d0
	move.l	d0,-$7d36(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07080
c_06bd8:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_06e1c
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_06c9e
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_06c9e:
	tst.l	-$7d3a(a6)
	bne.w	c_06ce6
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_06cc4
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7d36(a6),-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	bra.w	c_06ce0
c_06cc4:
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7d26(a6),d0
	add.l	-$7d2a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
c_06ce0:
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
c_06ce6:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06d00
	move.l	d1,d0
c_06d00:
	sub.l	d0,-$7d26(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_06d24
	jsr	(c_19a42-code).l
	subq.l	#4,-$7d2a(a6)
	bra.w	c_06d3a
c_06d24:
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
c_06d3a:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_06d56
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
c_06d56:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	tst.l	-$7e1e(a6)
	bge.w	c_06dc6
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a5e-code).l
	jsr	(c_19c6a-code).l
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	bra.w	c_06df4
c_06dc6:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_06df4:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e0e
	move.l	d1,d0
c_06e0e:
	sub.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_07076
c_06e1c:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_06eba
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_06eba:
	move.l	-$7d3a(a6),d0
	tst.l	d0
	beq.w	c_06ef2
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06ede
	move.l	d1,d0
c_06ede:
	move.l	d0,-$7d36(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	bra.w	c_06f20
c_06ef2:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_06f20
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06f16
	move.l	d1,d0
c_06f16:
	add.l	d0,-$7d36(a6)
	move.l	$6c(a5),$68(a5)
c_06f20:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06f3a
	move.l	d1,d0
c_06f3a:
	sub.l	d0,-$7d26(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_06f5e
	jsr	(c_19a42-code).l
	subq.l	#4,-$7d2a(a6)
	bra.w	c_06f94
c_06f5e:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_06f94
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	add.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_06f94:
	tst.l	-$7e1e(a6)
	bge.w	c_06fd6
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a5e-code).l
	jsr	(c_19c6a-code).l
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	bra.w	c_07052
c_06fd6:
	moveq	#2,d1
	cmp.l	-$7e1e(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe6(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_07026
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
	bra.w	c_07052
c_07026:
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_07052:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0706c
	move.l	d1,d0
c_0706c:
	sub.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
c_07076:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07080:
	cmp.l	a3,d0
	bge.w	c_06bd8
	movea.l	(sp)+,a3
	jsr	(c_18e50-code).l
	move.l	-$7e82(a6),-(sp)
	jsr	(c_1e7e8-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	tst.l	d0
	beq.w	c_070bc
	move.l	-$7f9e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
c_070bc:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07526
c_070d4:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_0730e
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0719a
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0719a:
	move.l	#$1fac0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_071da
	jsr	(c_19470-code).l
	move.l	-$7f9a(a6),-$7d9e(a6)
	bra.w	c_071e0
c_071da:
	jsr	(c_1cac4-code).l
c_071e0:
	tst.l	-$7e1e(a6)
	bge.w	c_07226
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_19ca4-code).l
	jsr	(c_19c58-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_07254
c_07226:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_07254:
	tst.l	-$7e1e(a6)
	bge.w	c_0729e
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_0726e
	jsr	(c_19c46-code).l
c_0726e:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1c82e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_072de
c_0729e:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_072de
	jsr	(c_19c46-code).l
c_072de:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0730a
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_0730a:
	bra.w	c_0751c
c_0730e:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_073ac
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_073ac:
	move.l	#$1fac0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_073ec
	jsr	(c_19470-code).l
	move.l	-$7f9a(a6),-$7d9e(a6)
	bra.w	c_073f2
c_073ec:
	jsr	(c_1cac4-code).l
c_073f2:
	tst.l	-$7e1e(a6)
	bge.w	c_07438
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_19ca4-code).l
	jsr	(c_19c58-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_07466
c_07438:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_07466:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_07478
	jsr	(c_19c46-code).l
c_07478:
	tst.l	-$7e1e(a6)
	bge.w	c_074c2
	move.l	-$7f9a(a6),-(sp)
	move.l	#$6,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1c82e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_074f0
c_074c2:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_074f0:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0751c
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_0751c:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07526:
	cmp.l	a3,d0
	ble.w	c_070d4
	movea.l	(sp)+,a3
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e2e(a6),d0
	sub.l	-$7e52(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_18d06-code).l
	addq.l	#8,sp
	bra.w	c_07568
c_0755c:
	move.l	-$7e82(a6),-(sp)
	jsr	(c_1e7e8-code).l
	addq.l	#4,sp
c_07568:
	jmp	(c_0eec4-code).l
c_0756e:
	moveq	#69,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0765c
	jsr	(c_0eefa-code).l
	jsr	(c_0fa1e-code).l
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_075be
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	#$3a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_075be:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_075d4
	addq.l	#1,-$7e46(a6)
c_075d4:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0760a
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	#$3b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0760a:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_07620
	addq.l	#1,-$7e46(a6)
c_07620:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_07656
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	#$3c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_07656:
	jmp	(c_0eec4-code).l
c_0765c:
	moveq	#121,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0767e
	addq.l	#1,-$7e46(a6)
	move.l	#$3d,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0767e:
	move.l	-$7e2a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	c_07e16
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e82(a6)
	movea.l	-$7c1a(a6),a2
	move.l	-$7e82(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	moveq	#26,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	bne.w	c_07742
	addq.l	#2,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_0770e
c_076ec:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_076ec
	addq.l	#1,-$7e46(a6)
c_0770e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_07730
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jmp	(c_0eec4-code).l
c_07730:
	move.l	-$7e7e(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	jmp	(c_0eec4-code).l
c_07742:
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0777e
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0777e:
	move.l	-$7e1e(a6),d1
	moveq	#2,d0
	cmp.l	d1,d0
	ble.s	c_0778a
	move.l	d1,d0
c_0778a:
	move.l	d0,-$7cfa(a6)
	addq.l	#2,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_1a95c-code).l
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d2
	sub.l	d2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_07d6c
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
c_077ce:
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_07848
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07848:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07862
	move.l	d1,d0
c_07862:
	add.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_0787c
	addq.l	#4,-$7d2a(a6)
c_0787c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_077ce
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07a82
c_078be:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0796e
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0796e:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_07984
	jsr	(c_19a42-code).l
	bra.w	c_079ba
c_07984:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_079ba
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	add.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_079ba:
	tst.l	-$7e1e(a6)
	bge.w	c_079fc
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a5e-code).l
	jsr	(c_19c6a-code).l
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	bra.w	c_07a78
c_079fc:
	moveq	#2,d1
	cmp.l	-$7e1e(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe6(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_07a4c
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
	bra.w	c_07a78
c_07a4c:
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_07a78:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07a82:
	cmp.l	a3,d0
	bge.w	c_078be
	movea.l	(sp)+,a3
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_07aae
	jsr	(c_19ec8-code).l
c_07aae:
	jsr	(c_18e50-code).l
	move.l	-$7e82(a6),-(sp)
	jsr	(c_1e7e8-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	tst.l	d0
	beq.w	c_07ae2
	move.l	-$7f9e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
c_07ae2:
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_07b06
	jsr	(c_19c08-code).l
c_07b06:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07d48
c_07b1e:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_07bce
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07bce:
	move.l	#$1fac0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_07c0e
	jsr	(c_19470-code).l
	move.l	-$7f9a(a6),-$7d9e(a6)
	bra.w	c_07c14
c_07c0e:
	jsr	(c_1cac4-code).l
c_07c14:
	tst.l	-$7e1e(a6)
	bge.w	c_07c5a
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_19ca4-code).l
	jsr	(c_19c58-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_07c88
c_07c5a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_07c88:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_07c9a
	jsr	(c_19c46-code).l
c_07c9a:
	tst.l	-$7e1e(a6)
	bge.w	c_07ce4
	move.l	-$7f9a(a6),-(sp)
	move.l	#$6,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1c82e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_07d12
c_07ce4:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_07d12:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_07d3e
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_07d3e:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07d48:
	cmp.l	a3,d0
	ble.w	c_07b1e
	movea.l	(sp)+,a3
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_19374-code).l
	bra.w	c_07db4
c_07d6c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_07d8a
	jsr	(c_19ec8-code).l
	jsr	(c_18e50-code).l
c_07d8a:
	move.l	-$7e82(a6),-(sp)
	jsr	(c_1e7e8-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_07db4
	jsr	(c_19c08-code).l
	jsr	(c_19374-code).l
c_07db4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_07df4
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	jsr	(c_18e50-code).l
	bra.w	c_07dfa
c_07df4:
	move.l	-$7cfa(a6),-$7d1a(a6)
c_07dfa:
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_07e16:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_08522
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e32(a6)
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e32(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$f9,-$7e2a(a6)
	bge.w	c_08196
	cmpi.l	#$f3,-$7e2a(a6)
	bne.w	c_07ede
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
c_07ede:
	cmpi.l	#$f2,-$7e2a(a6)
	bne.w	c_07f50
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc2(a6),d1
	dc.w	$d2bc,$0000,$0080		; add.l	#$80,d1
	moveq	#-1,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_07f34
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	bra.w	c_07f50
c_07f34:
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
c_07f50:
	cmpi.l	#$f1,-$7e2a(a6)
	bne.w	c_08004
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cd24-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cd24-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_07fee
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_07fee:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_08004:
	cmpi.l	#$f0,-$7e2a(a6)
	bne.w	c_08102
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_080a2
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_080a2
	clr.w	d1
c_080a2:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7e0e(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_080ec
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_080ec:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_08102:
	cmpi.l	#$ef,-$7e2a(a6)
	bne.w	c_08192
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0815c
	jsr	(c_0f94a-code).l
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_08192
c_0815c:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18346-code).l
	lea	$c(sp),sp
c_08192:
	bra.w	c_0851c
c_08196:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	cmpi.l	#$fc,-$7e2a(a6)
	bge.w	c_081d0
	jsr	(c_19470-code).l
c_081d0:
	cmpi.l	#$ff,-$7e2a(a6)
	bne.w	c_08238
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0821a
	move.l	#$0,-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
	bra.w	c_08238
c_0821a:
	move.l	#$0,-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
c_08238:
	cmpi.l	#$fe,-$7e2a(a6)
	bne.w	c_08272
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
c_08272:
	cmpi.l	#$fd,-$7e2a(a6)
	bne.w	c_082ac
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
c_082ac:
	cmpi.l	#$fc,-$7e2a(a6)
	bne.w	c_08324
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#-128,d1
	cmp.l	-$7dc2(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7dc2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08308
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	bra.w	c_08324
c_08308:
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
c_08324:
	cmpi.l	#$fb,-$7e2a(a6)
	bne.w	c_083d0
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cd24-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7f5a(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cd24-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_083bc
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_083bc:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
c_083d0:
	cmpi.l	#$fa,-$7e2a(a6)
	bne.w	c_084bc
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7f5a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_08468
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_08468
	clr.w	d1
c_08468:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7f5a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_084a8
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_084a8:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
c_084bc:
	cmpi.l	#$f9,-$7e2a(a6)
	bne.w	c_0851c
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_08500
	jsr	(c_0f8e0-code).l
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0851c
c_08500:
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7f8e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_1977c-code).l
	addq.l	#4,sp
c_0851c:
	jmp	(c_0eec4-code).l
c_08522:
	tst.l	-$7e1e(a6)
	blt.w	c_08a5a
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cda(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cd6(a6)
	cmpi.l	#$f0,-$7cda(a6)
	sge	d0
	cmpi.l	#$f4,-$7cda(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7cda(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08704
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$f0,-$7cda(a6)
	seq	d1
	cmpi.l	#$f1,-$7cda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_086c4
	jsr	(c_1cac4-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_08658
	move.l	-$7f9a(a6),-$7d02(a6)
	bra.w	c_0865e
c_08658:
	move.l	-$7fa2(a6),-$7d02(a6)
c_0865e:
	move.l	-$7d02(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7cd2(a6)
	move.l	-$7cda(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7d02(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cd2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_086fe
c_086c4:
	cmpi.l	#$f2,-$7cda(a6)
	bne.w	c_086da
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_086e0
c_086da:
	move.l	-$7eca(a6),-$7e1e(a6)
c_086e0:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
c_086fe:
	jmp	(c_0eec4-code).l
c_08704:
	cmpi.l	#$f0,-$7cd6(a6)
	sge	d0
	cmpi.l	#$f4,-$7cd6(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cda(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7cd6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_088a6
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$f0,-$7cd6(a6)
	seq	d1
	cmpi.l	#$f1,-$7cd6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08866
	jsr	(c_1cac4-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_087fa
	move.l	-$7f9a(a6),-$7d02(a6)
	bra.w	c_08800
c_087fa:
	move.l	-$7fa2(a6),-$7d02(a6)
c_08800:
	move.l	-$7d02(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7cd2(a6)
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7d02(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cd2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_088a0
c_08866:
	cmpi.l	#$f2,-$7cd6(a6)
	bne.w	c_0887c
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_08882
c_0887c:
	move.l	-$7eca(a6),-$7e1e(a6)
c_08882:
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
c_088a0:
	jmp	(c_0eec4-code).l
c_088a6:
	cmpi.l	#$f0,-$7cda(a6)
	sge	d0
	cmpi.l	#$f4,-$7cda(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cda(a6),d0
	cmp.l	-$7cd6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08a5a
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$f0,-$7cda(a6)
	seq	d1
	cmpi.l	#$f1,-$7cda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08a1a
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7cda(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_08a54
c_08a1a:
	cmpi.l	#$f2,-$7cda(a6)
	bne.w	c_08a30
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_08a36
c_08a30:
	move.l	-$7eca(a6),-$7e1e(a6)
c_08a36:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
c_08a54:
	jmp	(c_0eec4-code).l
c_08a5a:
	movea.l	-$7c2e(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d56(a6)
	movea.l	-$7c2e(a6),a0
	move.l	$4(a0),-$7e32(a6)
	move.l	-$7d56(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	bne.w	c_08c56
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	seq	d0
	move.l	-$7d56(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7e32(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d56(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	cmp.l	d2,d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08c56
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_08af2:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_08b20
	subq.l	#1,-$7dbe(a6)
	bra.w	c_08af2
c_08b20:
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7d56(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d56(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	moveq	#1,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_08c56
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	cmpi.l	#$c9,-$7e2a(a6)
	bne.w	c_08bb0
	jsr	(c_08e1a-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jmp	(c_0eec4-code).l
c_08bb0:
	cmpi.l	#$ca,-$7e2a(a6)
	bne.w	c_08bd4
	jsr	(c_08e1a-code).l
	move.l	-$7eca(a6),-(sp)
	jsr	(c_19524-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_08bd4:
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_08c06
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jmp	(c_0eec4-code).l
c_08c06:
	cmpi.l	#$dc,-$7e2a(a6)
	bne.w	c_08c24
	move.l	-$7eca(a6),-(sp)
	jsr	(c_194ec-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_08c24:
	cmpi.l	#$dd,-$7e2a(a6)
	bne.w	c_08c56
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18154-code).l
	lea	$14(sp),sp
	jmp	(c_0eec4-code).l
c_08c56:
	move.l	-$7d56(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	bne.w	c_08e02
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	seq	d0
	move.l	-$7d56(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7e32(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d56(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	cmp.l	d2,d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08e02
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_08cd0:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_08cfe
	subq.l	#1,-$7dbe(a6)
	bra.w	c_08cd0
c_08cfe:
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7d56(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d56(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	moveq	#1,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_08e02
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	cmpi.l	#$c9,-$7e2a(a6)
	bne.w	c_08d8e
	jsr	(c_08e1a-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jmp	(c_0eec4-code).l
c_08d8e:
	cmpi.l	#$ca,-$7e2a(a6)
	bne.w	c_08db2
	jsr	(c_08e1a-code).l
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_19524-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_08db2:
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_08de4
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jmp	(c_0eec4-code).l
c_08de4:
	cmpi.l	#$dc,-$7e2a(a6)
	bne.w	c_08e02
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_194ec-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_08e02:
	jsr	(c_0f8bc-code).l
	move.l	-$7e22(a6),-$7fca(a6)
	jsr	(c_0f2ea-code).l
	jmp	(c_0eec4-code).l
c_08e1a:
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_08e96
	move.l	-$7ed6(a6),-$7df6(a6)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7eba(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#8,d0
	cmp.l	-$7eba(a6),d0
	slt	d0
	cmpi.l	#$80,-$7eba(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d2
	cmp.l	-$7eba(a6),d2
	sle	d2
	moveq	#-8,d0
	cmp.l	-$7eba(a6),d0
	sgt	d0
	and.w	d2,d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_08e92
	jmp	(c_08e96-code).l
c_08e92:
	bra.w	c_08ea8
c_08e96:
	jsr	(c_0fd7a-code).l
	move.l	-$7fc2(a6),-$7df6(a6)
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
c_08ea8:
	rts

PRINTIN:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	c_08eea
	addq.l	#1,-$7e46(a6)
	move.l	#$35,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7dea(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_08eea
	addq.l	#1,-$7e46(a6)
c_08eea:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_08f26
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_08f26:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_091cc
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_08f9c
	move.l	-$7cf2(a6),d0
	tst.l	d0
	beq.w	c_08f7e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	c_08f62
	move.b	(a0),d0
c_08f62:
	move.l	d0,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$25,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_08f92
c_08f7e:
	jsr	(c_199ec-code).l
	move.l	#$17,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_08f92:
	addq.l	#1,-$7e46(a6)
	jmp	(c_091c8-code).l
c_08f9c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	c_08fb8
	addq.l	#1,-$7e46(a6)
	jmp	(c_091c8-code).l
c_08fb8:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	c_08ff6
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$3f,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e46(a6)
	bra.w	c_091c8
c_08ff6:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00bd		; sub.l	#$bd,d0
	bne.w	c_09030
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0f84e-code).l
	move.l	#$76,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_091c8
c_09030:
	jsr	(c_0eefa-code).l
	jsr	(c_0f898-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0014		; sub.l	#$14,d0
	move.l	d0,-$7fe6(a6)
	moveq	#1,d1
	cmp.l	-$7fe6(a6),d1
	seq	d1
	moveq	#2,d0
	cmp.l	-$7fe6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_09076
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
	bra.w	c_09082
c_09076:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_09082:
	move.l	-$7cf2(a6),d0
	tst.l	d0
	beq.w	c_09098
	moveq	#2,d0
	move.l	d0,-$7fe6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_09098:
	tst.l	-$7e1e(a6)
	bge.w	c_0911e
	move.l	-$7cf2(a6),d0
	tst.l	d0
	beq.w	c_09106
	jsr	(c_19ac2-code).l
	move.l	#$22,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$25,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	move.l	#$16,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	#$22,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$25,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0911e
c_09106:
	moveq	#24,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,-$7e46(a6)
c_0911e:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bge.w	c_09140
	moveq	#10,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,-$7e46(a6)
c_09140:
	tst.l	-$7e1e(a6)
	bne.w	c_09160
	moveq	#29,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,-$7e46(a6)
c_09160:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09182
	moveq	#32,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,-$7e46(a6)
c_09182:
	move.l	-$7cf2(a6),d0
	tst.l	d0
	beq.w	c_091c8
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_091c8
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_091c8:
	bra.w	c_08f26
c_091cc:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	c_091f0
	jsr	(c_199de-code).l
	move.l	#$35,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
c_091f0:
	move.l	-$7de6(a6),d0
	tst.l	d0
	beq.w	c_0920e
	move.l	#$40,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7de6(a6)
c_0920e:
	moveq	#0,d0
	move.l	d0,-$7cf2(a6)
	jmp	(c_0eec4-code).l

BEF19:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0924c
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_09258
c_0924c:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
c_09258:
	move.l	#$3e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF1A:
	jsr	(c_19d82-code).l
	move.l	#$35,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7dea(a6)
	jmp	(PRINTIN-code).l

BEF1C:
	moveq	#0,d0
	move.l	d0,-$7fce(a6)

INPUTIN:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	c_092cc
	addq.l	#1,-$7e46(a6)
	move.l	#$36,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_092cc
	addq.l	#1,-$7e46(a6)
c_092cc:
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fce(a6),-$7e22(a6)
c_092de:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	c_0931e
	jsr	(c_0f94a-code).l
	move.l	#$16,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	bra.w	c_092de
c_0931e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	c_095e6
	tst.l	-$7e22(a6)
	bne.w	c_09370
	move.l	#$3f,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$25,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	#$20,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$25,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_09370:
	addq.l	#1,-$7e46(a6)
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_19470-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_093c4
	jsr	(c_0eefa-code).l
	jsr	(c_0f8e0-code).l
	bra.w	c_093ca
c_093c4:
	jsr	(c_199ec-code).l
c_093ca:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_093e0
	addq.l	#1,-$7e46(a6)
c_093e0:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09402
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	bra.w	c_09408
c_09402:
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
c_09408:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0941e
	addq.l	#1,-$7e46(a6)
c_0941e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0944e
	jsr	(c_0eefa-code).l
	move.l	#$1fcc3,-(sp)
	move.l	#$2,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	bra.w	c_0946c
c_0944e:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0946c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09482
	addq.l	#1,-$7e46(a6)
c_09482:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_094b2
	jsr	(c_0eefa-code).l
	move.l	#$1fcc7,-(sp)
	move.l	#$3,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	bra.w	c_094c4
c_094b2:
	move.l	-$7fb6(a6),-(sp)
	move.l	#$5f,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_094c4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_094da
	addq.l	#1,-$7e46(a6)
c_094da:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09510
	move.l	-$7e46(a6),-$7e2e(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fccf,-(sp)
	move.l	#$4,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	bra.w	c_0951c
c_09510:
	moveq	#0,d0
	move.l	d0,-$7e2e(a6)
	jsr	(c_19d92-code).l
c_0951c:
	move.l	#$45,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_09592
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0954a
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_0954a:
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_09592
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
c_09592:
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_095e2
	tst.l	-$7e32(a6)
	bne.w	c_095b0
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_095b0:
	lea	-$7e46(a6),a1
	lea	-$7e2e(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
	move.l	-$7e2e(a6),-$7e46(a6)
c_095e2:
	bra.w	c_0968c
c_095e6:
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e46(a6)
c_095f0:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e22(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bge.w	c_0961e
	move.l	#$41,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0961e:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09636
	move.l	#$47,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_09636:
	tst.l	-$7e1e(a6)
	bne.w	c_0964c
	move.l	#$42,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0964c:
	tst.l	-$7e1e(a6)
	bge.w	c_09662
	move.l	#$43,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_09662:
	jsr	(c_0f2ea-code).l
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_095f0
	move.l	#$44,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0968c:
	jmp	(c_0eec4-code).l

BEF1D:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_096b4
	move.l	#$1,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0973a
c_096b4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_096d6
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	bra.w	c_096dc
c_096d6:
	jsr	(c_19d82-code).l
c_096dc:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_096f2
	addq.l	#1,-$7e46(a6)
c_096f2:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0971a
	jsr	(c_0eefa-code).l
	move.l	#$1f8c1,-(sp)
	jsr	(c_0f98c-code).l
	addq.l	#4,sp
	bra.w	c_0972c
c_0971a:
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0972c:
	move.l	#$be,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0973a:
	jmp	(c_0eec4-code).l

BEF1E:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_09768
	jsr	(c_199de-code).l
	move.l	#$48,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0978e
c_09768:
	subq.l	#1,-$7e46(a6)
c_0976c:
	addq.l	#1,-$7e46(a6)
	move.l	#$48,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0976c
c_0978e:
	jmp	(c_0eec4-code).l

BEF1F:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_097bc
	move.l	#$1,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_19360-code).l
	bra.w	c_0983a
c_097bc:
	jsr	(c_0eefa-code).l
	tst.l	-$7e1e(a6)
	bge.w	c_097fc
	jsr	(c_0f94a-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_097ea
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
c_097ea:
	move.l	#$77,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0983a
c_097fc:
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	move.l	-$7eba(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18d06-code).l
	addq.l	#8,sp
	move.l	#$138c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_18d72-code).l
	addq.l	#8,sp
c_0983a:
	jmp	(c_0eec4-code).l

BEF20:
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	jsr	(c_19348-code).l
	jmp	(c_0eec4-code).l
c_09868:
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	move.l	-$7ee2(a6),d1
	cmp.l	-$7df6(a6),d1
	seq	d1
	tst.l	-$7eba(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_098ae
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_098ae:
	jsr	(c_1938c-code).l
	rts
c_098b6:
	lea	$14(sp),a1
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_098cc:
	lea	$4(sp),a1
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_098b6(pc)
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_0991e-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	rts
c_09904:
	move.l	(sp)+,-$7dc6(a6)
	lea	$14(sp),a1
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0991e:
	lea	$4(sp),a1
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_09904(pc)
	bra.w	c_09948
c_09942:
	move.l	(sp)+,-$7e66(a6)
	rts
c_09948:
	move.l	-$7e66(a6),-(sp)
	pea	c_09942(pc)
	tst.l	-$7e1e(a6)
	bge.w	c_0998e
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	move.l	#$4b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7f82(a6),-$7df6(a6)
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	rts
c_0998e:
	move.l	-$7ee2(a6),-$7df6(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f6		; sub.l	#$f6,d0
	bne.w	c_09a72
	moveq	#8,d1
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#8,d3
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	-$7e8e(a6),d0
	add.l	d2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsr.l	d1,d0
	move.l	d0,-$7e66(a6)
	tst.l	-$7e66(a6)
	bne.w	c_09a1c
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	bra.w	c_09a70
c_09a1c:
	moveq	#1,d1
	movea.l	-$7c16(a6),a2
	move.l	d1,-(sp)
	move.l	a2,-(sp)
	move.l	-$7e66(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e83a-code).l
	addq.l	#4,sp
	movea.l	(sp)+,a2
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_09a4e
	divs.w	d1,d0
	bvs.s	c_09a4e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_09a56
c_09a4e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_09a56:
	move.l	(sp)+,d1
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.s	c_09a66
	move.l	d1,d0
c_09a66:
	move.l	d0,-$7eba(a6)
	move.l	$6c(a5),$68(a5)
c_09a70:
	rts
c_09a72:
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f7		; sub.l	#$f7,d0
	bne.w	c_09b00
	moveq	#1,d1
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d2
	subq.l	#1,d2
	add.l	d2,d2
	add.l	d2,d2
	adda.l	d2,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	lsr.l	d0,d2
	moveq	#6,d3
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	move.l	#$ffffff,d0
	and.l	d2,d0
	cmp.l	d1,d0
	bge.s	c_09afa
	move.l	d1,d0
c_09afa:
	move.l	d0,-$7eba(a6)
	rts
c_09b00:
	jsr	(c_0f810-code).l
	move.l	#$4a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7f82(a6),-$7df6(a6)
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	rts
c_09b22:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_09b44
	jsr	(c_0eefa-code).l
c_09b44:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09b5a
	addq.l	#1,-$7e46(a6)
c_09b5a:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_09b7c
	jsr	(c_0eefa-code).l
c_09b7c:
	jmp	(c_0eec4-code).l

BEF23:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#33,d1
	sub.l	d1,d0
	bne.w	c_09b9e
	addq.l	#1,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_09b9e:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	jsr	(c_0f94a-code).l
	jsr	(c_0fda0-code).l
	move.l	#$4c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_09bce:
	jsr	(c_19da6-code).l
	move.l	#$4d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_09be8:
	jsr	(c_199de-code).l
	move.l	#$4d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF26:
	subq.l	#1,-$7e46(a6)
c_09c06:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	movea.l	-$7c32(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c32(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_09c98
c_09c4c:
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_09c56:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_09c76
	subq.l	#1,-$7dbe(a6)
	bra.w	c_09c56
c_09c76:
	move.l	#$1f8c0,-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	jsr	(c_19ac2-code).l
	addq.l	#1,-$7eba(a6)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_09c98:
	cmp.l	a3,d0
	bge.w	c_09c4c
	movea.l	(sp)+,a3
	movea.l	-$7c32(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_09cbe:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_09cde
	subq.l	#1,-$7dbe(a6)
	bra.w	c_09cbe
c_09cde:
	move.l	#$1f8c0,-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	jsr	(c_19ac2-code).l
	addq.l	#1,-$7eba(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	cmpi.l	#$f8,-$7e2a(a6)
	ble.w	c_09db8
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00fa		; sub.l	#$fa,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_09dc6
c_09db8:
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
c_09dc6:
	tst.l	-$7e1e(a6)
	bge.w	c_09dd4
	moveq	#48,d0
	move.l	d0,-$7eb6(a6)
c_09dd4:
	tst.l	-$7e1e(a6)
	bne.w	c_09de2
	moveq	#80,d0
	move.l	d0,-$7eb6(a6)
c_09de2:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09df2
	moveq	#48,d0
	move.l	d0,-$7eb6(a6)
c_09df2:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09e02
	moveq	#32,d0
	move.l	d0,-$7eb6(a6)
c_09e02:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09e12
	moveq	#16,d0
	move.l	d0,-$7eb6(a6)
c_09e12:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09e22
	moveq	#8,d0
	move.l	d0,-$7eb6(a6)
c_09e22:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09e32
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
c_09e32:
	move.l	-$7fba(a6),-(sp)
	moveq	#16,d1
	move.l	-$7e1e(a6),d0
	lsl.l	d1,d0
	add.l	-$7eb6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$1a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7eba(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_09c06
	jmp	(c_0eec4-code).l
c_09e80:
	move.l	#$38,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF2A:
	movea.l	-$7c1e(a6),a0
	move.l	-$7e46(a6),(a0)
	jsr	(c_0eefa-code).l
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
	moveq	#1,d0
	move.l	d0,-$7ebe(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	blt.w	c_09f14
c_09ebe:
	addq.l	#1,-$7e46(a6)
	addq.l	#2,-$7e32(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_09ef6
	addq.l	#1,-$7e46(a6)
	addq.l	#2,-$7e32(a6)
c_09ef6:
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_09ebe
	addq.l	#1,-$7e46(a6)
c_09f14:
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	move.l	#$78c0,-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_09fbe
c_09f4c:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_09f8a
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	jsr	(c_19ac2-code).l
	bra.w	c_09fb4
c_09f8a:
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_09fb4:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_09fbe:
	cmp.l	a3,d0
	bge.w	c_09f4c
	movea.l	(sp)+,a3
	movea.l	-$7c1e(a6),a0
	move.l	(a0),-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7fa2(a6),-(sp)
	move.l	#$40,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
	move.l	-$7e32(a6),-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	move.l	#$78c0,-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$24,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$6,-(sp)
	move.l	-$7f22(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jmp	(c_0eec4-code).l
c_0a0a4:
	jmp	(c_0eec4-code).l

BEF2E:
	move.l	#$21,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$38,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF2F:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e32(a6)
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	beq.w	c_0a12c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'Bad COMPILER statement'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	jmp	(c_0eec4-code).l
c_0a12c:
	addq.l	#1,-$7e32(a6)
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7ea2(a6)
	move.l	-$7ea2(a6),d0
	jsr	$155c(a5)			; SPACE$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ea2(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0a1a8
c_0a178:
	lea	-$7c78(a6),a2
	move.l	-$7fe2(a6),d2
	moveq	#1,d3
	move.l	-$7fe2(a6),d0
	add.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0a1a8:
	cmp.l	a3,d0
	ble.w	c_0a178
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1cf96-code).l
	lea	-$7c72(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
c_0a1d4:
	moveq	#0,d0
	move.w	-$7c74(a6),d0
	tst.l	d0
	beq.w	c_0a5a8
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7ea2(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c78(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$14d8(a5)			; UPPER$
	lea	-$7c6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7ea2(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7c78(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0a248:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a28a
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_0a248
c_0a28a:
	moveq	#1,d1
	lea	-$7c6c(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0a29a
	moveq	#0,d0
c_0a29a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a2dc
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c68(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c6c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c6c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_0a28a
c_0a2dc:
	moveq	#0,d0
	move.w	-$7c68(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0a5a4
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
c_0a310:
	move.l	-$7ea2(a6),d0
	tst.l	d0
	beq.w	c_0a35c
	lea	-$7c6c(a6),a2
	move.l	-$7ea2(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'_'
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7ea2(a6),d4
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0a310
c_0a35c:
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MULTITASKING_ALWAYS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a3a0
	move.l	#$84,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1abe6-code).l
	addq.l	#8,sp
	jmp	(c_0a5a4-code).l
c_0a3a0:
	move.l	$6c(a5),$68(a5)
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	31,'MULTITASKING_BETWEEN_STATEMENTS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a3f6
	move.l	#$84,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1ab7e-code).l
	addq.l	#8,sp
	jmp	(c_0a5a4-code).l
c_0a3f6:
	move.l	$6c(a5),$68(a5)
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'TRACE_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a42a
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
	jmp	(c_0a5a4-code).l
c_0a42a:
	move.l	$6c(a5),$68(a5)
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'TRACE_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a45e
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
	jmp	(c_0a5a4-code).l
c_0a45e:
	move.l	$6c(a5),$68(a5)
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_0a4a6
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'FPU_ERRORS_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a4a0
	moveq	#1,d0
	move.l	d0,-$7d8e(a6)
	jmp	(c_0a5a4-code).l
c_0a4a0:
	move.l	$6c(a5),$68(a5)
c_0a4a6:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_0a4ea
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'FPU_ERRORS_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a4e4
	moveq	#0,d0
	move.l	d0,-$7d8e(a6)
	jmp	(c_0a5a4-code).l
c_0a4e4:
	move.l	$6c(a5),$68(a5)
c_0a4ea:
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,'MEMORY_MOVE_BACK',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a520
	moveq	#-1,d0
	move.l	d0,-$7e1a(a6)
	jmp	(c_0a5a4-code).l
c_0a520:
	move.l	$6c(a5),$68(a5)
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MEMORY_MOVE_FORWARD'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0a55e
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
	jmp	(c_0a5a4-code).l
c_0a55e:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'Bad COMPILER statement: '
	jsr	$13e0(a5)
	lea	-$7c6c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_0a5a4:
	bra.w	c_0a1d4
c_0a5a8:
	jmp	(c_0eec4-code).l
c_0a5ae:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0a5f8
	move.l	-$7ee2(a6),-$7d9e(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7d3e(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0a610
c_0a5f8:
	jsr	(c_0f84e-code).l
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7f82(a6),-$7d9e(a6)
c_0a610:
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0a68a
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7d22(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#-128,d1
	cmp.l	-$7d22(a6),d1
	sle	d1
	cmpi.l	#$80,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0a680
	move.l	-$7d22(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-$7d9a(a6)
	bra.w	c_0a686
c_0a680:
	move.l	-$7ed6(a6),-$7d9a(a6)
c_0a686:
	bra.w	c_0a69e
c_0a68a:
	move.l	#$1f9c0,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-$7d9a(a6)
c_0a69e:
	moveq	#48,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a6c2
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_0a6c2:
	moveq	#49,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a6e6
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0a6e6:
	moveq	#50,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a70a
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
c_0a70a:
	jmp	(c_0eec4-code).l

BEF33:
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	move.l	-$7eba(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_0a748:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0a7a4
	jsr	(c_0eefa-code).l
	move.l	-$7d1a(a6),d0
	cmp.l	-$7e1e(a6),d0
	beq.w	c_0a79e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$09,'Warning: RETURN type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_0a79e:
	jsr	(c_0f898-code).l
c_0a7a4:
	jsr	(c_18e50-code).l
	jmp	(c_0eec4-code).l
c_0a7b0:
	addq.l	#1,-$7e46(a6)
	jmp	(PROCIN-code).l

BEF37:
	jsr	(c_1a95c-code).l
	subq.l	#1,-$7e46(a6)
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
c_0a7ca:
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0a806
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
c_0a806:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a7ca
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0a9ae
c_0a840:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0a896
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0a896:
	move.l	-$7e46(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0a8f6
	jsr	(c_19a42-code).l
	tst.l	-$7e1e(a6)
	bge.w	c_0a8c4
	jsr	(c_19b86-code).l
	bra.w	c_0a8f2
c_0a8c4:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_0a8f2:
	bra.w	c_0a9a4
c_0a8f6:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_0a936
	jsr	(c_193aa-code).l
	jsr	(c_19b86-code).l
	bra.w	c_0a9a4
c_0a936:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_0a978
	jsr	(c_193aa-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
	bra.w	c_0a9a4
c_0a978:
	move.l	#$1,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_0a9a4:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0a9ae:
	cmp.l	a3,d0
	bge.w	c_0a840
	movea.l	(sp)+,a3
	jsr	(c_18e50-code).l
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0acda
c_0a9ea:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),-$7e22(a6)
	move.l	-$7e1e(a6),-$7e26(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0aa66
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	jsr	(c_0f8bc-code).l
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_0aa4a
	moveq	#1,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_0aa62
c_0aa4a:
	tst.l	-$7e26(a6)
	bne.w	c_0aa5c
	moveq	#19,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_0aa62
c_0aa5c:
	moveq	#3,d0
	move.l	d0,-$7fe6(a6)
c_0aa62:
	bra.w	c_0aa6c
c_0aa66:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
c_0aa6c:
	move.l	#$1f8c0,d1
	move.l	-$7fe6(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_0abca
	move.l	-$7fe6(a6),d0
	tst.l	d0
	beq.w	c_0ab06
	jsr	(c_19470-code).l
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_19ca4-code).l
	jsr	(c_19c58-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7f9a(a6),-$7d9e(a6)
	bra.w	c_0ab86
c_0ab06:
	jsr	(c_1cac4-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_0ab22
	move.l	-$7f9a(a6),-$7d02(a6)
	bra.w	c_0ab28
c_0ab22:
	move.l	-$7fa2(a6),-$7d02(a6)
c_0ab28:
	move.l	-$7d02(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7cfe(a6)
	move.l	-$7d02(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7d02(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7f86(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0ab86:
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0aba2
	jsr	(c_19c46-code).l
c_0aba2:
	tst.l	-$7fe6(a6)
	bne.w	c_0abc6
	move.l	-$7d42(a6),-(sp)
	jsr	(c_1977c-code).l
	addq.l	#4,sp
	move.l	-$7d42(a6),-(sp)
	move.l	-$7f8e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_0abc6:
	bra.w	c_0acd0
c_0abca:
	move.l	-$7e32(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e32(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fe6(a6),d1
	or.l	d0,d1
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0ac60
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	bra.w	c_0ac8c
c_0ac60:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
c_0ac8c:
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0aca8
	jsr	(c_19c46-code).l
c_0aca8:
	move.l	-$7fe6(a6),d0
	tst.l	d0
	beq.w	c_0acd0
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
c_0acd0:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0acda:
	cmp.l	a3,d0
	ble.w	c_0a9ea
	movea.l	(sp)+,a3
	jsr	(c_19374-code).l
	jmp	(c_0eec4-code).l

BEF38:
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	bne.w	c_0ad42
	move.l	-$7fbe(a6),-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	bra.w	c_0ad98
c_0ad42:
	jsr	(c_0f94a-code).l
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	jsr	(c_199de-code).l
	jsr	(c_192fa-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
c_0ad98:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ade4
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	bra.w	c_0adf0
c_0ade4:
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_0adf0:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ae16
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0fa08-code).l
	bra.w	c_0ae28
c_0ae16:
	move.l	-$7fb2(a6),-(sp)
	move.l	#$80,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0ae28:
	move.l	#$c6,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF39:
	move.l	#$c7,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
c_0ae4a:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#24,d1
	sub.l	d1,d0
	bne.w	c_0aec6
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c2,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$c8,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0aed4
c_0aec6:
	move.l	#$c9,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0aed4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0ae4a
	jmp	(c_0eec4-code).l
c_0aeea:
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	tst.l	-$7e1e(a6)
	slt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b15a
	tst.l	-$7e1e(a6)
	bge.w	c_0b0ee
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0aff6
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18d06-code).l
	addq.l	#8,sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	jsr	(c_199de-code).l
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7f66(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	jsr	(c_19a5e-code).l
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	bra.w	c_0b0ea
c_0aff6:
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f9		; sub.l	#$f9,d1
	seq	d1
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b0a8
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_1cac4-code).l
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	jsr	(c_199ec-code).l
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_0b0ca
c_0b0a8:
	jsr	(c_0f94a-code).l
	move.l	-$7fba(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
c_0b0ca:
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	jsr	(c_0f81e-code).l
	move.l	-$7e32(a6),-$7e46(a6)
c_0b0ea:
	bra.w	c_0b12c
c_0b0ee:
	jsr	(c_0f9b0-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c4,-(sp)
	jsr	(c_0f98c-code).l
	addq.l	#4,sp
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	jsr	(c_0f81e-code).l
	move.l	-$7e32(a6),-$7e46(a6)
c_0b12c:
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b148
	move.l	#$122,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0b156
c_0b148:
	move.l	#$123,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0b156:
	bra.w	c_0b1aa
c_0b15a:
	jsr	(c_0f970-code).l
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b19c
	move.l	#$ca,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0b1aa
c_0b19c:
	move.l	#$cb,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0b1aa:
	jmp	(c_0eec4-code).l

BEF3C:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b1e2
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9dc-code).l
	bra.w	c_0b200
c_0b1e2:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
c_0b200:
	move.l	#$cc,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF3D:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b264
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9dc-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c7,-(sp)
	move.l	#$3,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	bra.w	c_0b294
c_0b264:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7fb6(a6),-(sp)
	move.l	#$7d00,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0b294:
	move.l	#$cd,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF40:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	jsr	(c_0f94a-code).l
	move.l	#$1f8c3,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_19470-code).l
	moveq	#64,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b30a
	move.l	#$d5,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0b30a:
	moveq	#65,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b328
	move.l	#$d6,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0b328:
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),-$7e32(a6)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	move.l	-$7e32(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e32(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	cmpi.l	#$ff,-$7e26(a6)
	bne.w	c_0b37c
	moveq	#-1,d0
	move.l	d0,-$7e26(a6)
c_0b37c:
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d0a(a6)
	cmpi.l	#$ff,-$7d0a(a6)
	bne.w	c_0b3ba
	moveq	#-1,d0
	move.l	d0,-$7d0a(a6)
c_0b3ba:
	move.l	-$7d0a(a6),d1
	cmp.l	-$7e26(a6),d1
	sne	d1
	moveq	#5,d0
	cmp.l	-$7e26(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b400
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'SWAP type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_0b400:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_193d8-code).l
	move.l	#$1fac0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_1cac4-code).l
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7d06(a6)
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_0b4e4
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c55a-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d42(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
	bra.w	c_0b69c
c_0b4e4:
	tst.l	-$7e26(a6)
	blt.w	c_0b5aa
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d06(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7d06(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	tst.l	-$7e26(a6)
	bne.w	c_0b5a6
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7d06(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
c_0b5a6:
	bra.w	c_0b69c
c_0b5aa:
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_0b5c0
	move.l	-$7f9a(a6),-$7d02(a6)
	bra.w	c_0b5c6
c_0b5c0:
	move.l	-$7fa2(a6),-$7d02(a6)
c_0b5c6:
	move.l	-$7d02(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7cfe(a6)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7d02(a6),-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d06(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d42(a6),-(sp)
	move.l	-$7d02(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7d02(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7f3e(a6),-(sp)
	move.l	-$7d02(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_0b69c:
	jmp	(c_0eec4-code).l

BEF43:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,-$7e46(a6)
	moveq	#28,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b6d8
	move.l	#$46,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fce(a6)
	jmp	(INPUTIN-code).l
c_0b6d8:
	addq.l	#1,-$7e46(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b6fa
	move.l	#$d7,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0b6fa:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0b71a
	move.l	#$d8,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0b71a:
	moveq	#0,d0
	tst.l	d0
	beq.w	BEF44
c_0b722:
	move.l	(sp)+,-$7cee(a6)
	rts
c_0b728:
	lea	$4(sp),a1
	lea	-$7cee(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0b722(pc)
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	move.l	-$7cee(a6),-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	rts

BEF44:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0b796
	move.l	#$bf,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_0eefa-code).l
	jsr	(c_0f2ea-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b792
	addq.l	#1,-$7e46(a6)
c_0b792:
	bra.w	BEF44
c_0b796:
	jmp	(c_0eec4-code).l

BEF45:
	jsr	(c_0eefa-code).l
	jsr	(c_0fa1e-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b7be
	addq.l	#1,-$7e46(a6)
c_0b7be:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0b7f8
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	-$7e22(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0b7f8:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b80e
	addq.l	#1,-$7e46(a6)
c_0b80e:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0b852
	jsr	(c_0eefa-code).l
	move.l	#$1f8e0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0f98c-code).l
	addq.l	#4,sp
	move.l	-$7e22(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0b852:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	c_0b88a
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0b87c
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0b87c:
	move.l	#$d9,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0b88a:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b8a0
	addq.l	#1,-$7e46(a6)
c_0b8a0:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0b8d6
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	#$da,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0b8d6:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b8ec
	addq.l	#1,-$7e46(a6)
c_0b8ec:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0b926
	jsr	(c_0eefa-code).l
	jsr	(c_0f83e-code).l
	move.l	-$7e22(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0b926:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0b93c
	addq.l	#1,-$7e46(a6)
c_0b93c:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0b980
	jsr	(c_0eefa-code).l
	move.l	#$1f8e0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0f98c-code).l
	addq.l	#4,sp
	move.l	-$7e22(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0b980:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	c_0b9b8
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0b9aa
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0b9aa:
	move.l	#$db,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0b9b8:
	jmp	(c_0eec4-code).l

BEF46:
	moveq	#1,d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0ba3c
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	tst.l	d0
	bne.w	c_0ba06
	jmp	(c_0bb7e-code).l
	bra.w	c_0ba36
c_0ba06:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe6(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe6(a6),d0
	tst.l	d0
	bpl.s	c_0ba2a
	neg.l	d0
c_0ba2a:
	subq.l	#1,d0
	beq.w	c_0ba36
	jmp	(c_0bb7e-code).l
c_0ba36:
	move.l	$6c(a5),$68(a5)
c_0ba3c:
	tst.l	-$7fe6(a6)
	ble.w	c_0bb22
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0bad2
	move.l	-$7cce(a6),d0
	tst.l	d0
	beq.w	c_0bac8
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	move.l	-$7cce(a6),d0
	ext.l	d0
	moveq	#9,d1
	sub.l	d1,d0
	bne.w	c_0baac
	move.l	-$7cce(a6),d0
	swap	d0
	ext.l	d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jsr	(c_19a6c-code).l
	bra.w	c_0babe
c_0baac:
	move.l	-$7cce(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
c_0babe:
	jsr	(c_19348-code).l
	bra.w	c_0bace
c_0bac8:
	jmp	(c_0bb7e-code).l
c_0bace:
	bra.w	c_0bb1e
c_0bad2:
	move.l	-$7cce(a6),d0
	tst.l	d0
	beq.w	c_0bb18
	move.l	-$7cca(a6),d0
	tst.l	d0
	beq.w	c_0bafc
	move.l	-$7e52(a6),d0
	sub.l	-$7cca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cca(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
c_0bafc:
	move.l	#$0,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7cca(a6)
	addq.l	#2,-$7e52(a6)
	bra.w	c_0bb1e
c_0bb18:
	jsr	(c_18e50-code).l
c_0bb1e:
	bra.w	c_0bb78
c_0bb22:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$7c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0bb78
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	jsr	(c_19348-code).l
c_0bb78:
	jmp	(c_0eec4-code).l
c_0bb7e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,$09,'Bad EXIT'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0bbb8
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
c_0bbb8:
	jmp	(c_0eec4-code).l

BEF47:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0bc00
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	jsr	(c_1938c-code).l
	bra.w	c_0bc12
c_0bc00:
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0bc12:
	move.l	#$dc,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF48:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0bc46
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	bra.w	c_0bc52
c_0bc46:
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_1977c-code).l
	addq.l	#4,sp
c_0bc52:
	move.l	#$dd,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF4A:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d16(a6)
	moveq	#39,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bca2
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_09868-code).l
	move.l	#$51,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0bca2:
	moveq	#87,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bcd0
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_09868-code).l
	move.l	#$de,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0bcd0:
	moveq	#35,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bcfe
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_09868-code).l
	move.l	#$df,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0bcfe:
	moveq	#107,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bd2c
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_09868-code).l
	move.l	#$e0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0bd2c:
	moveq	#104,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bd80
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_09868-code).l
	move.l	#$e1,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0bd80:
	moveq	#43,d0
	cmp.l	-$7d16(a6),d0
	bne.w	c_0bd9a
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jmp	(c_0eec4-code).l
c_0bd9a:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0bf2c
	jsr	(c_0eefa-code).l
	jsr	(c_0fa1e-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#0,d0
	move.l	d0,-$7e2e(a6)
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
c_0bddc:
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0be02
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0be02
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.b	d0,(a0)
c_0be02:
	move.l	-$7fae(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e2e(a6)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8e0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_0991e-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	moveq	#32,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0be60
	jsr	(c_19348-code).l
c_0be60:
	moveq	#51,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0be80
	move.l	-$7eba(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
c_0be80:
	moveq	#71,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0be90
	jsr	(c_1938c-code).l
c_0be90:
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0beb6
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0beb6
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e52(a6),d0
	sub.l	-$7e32(a6),d0
	move.b	d0,(a0)
c_0beb6:
	moveq	#32,d0
	cmp.l	-$7e2a(a6),d0
	beq.w	c_0bed4
	move.l	#$0,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e32(a6)
c_0bed4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0bddc
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0bef2
	subq.l	#2,-$7e52(a6)
c_0bef2:
	moveq	#71,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0bf0a
	move.l	#$dc,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0bf0a:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0bf26
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.b	d0,(a0)
c_0bf26:
	jmp	(c_0eec4-code).l
c_0bf2c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#29,d1
	sub.l	d1,d0
	bne.w	c_0c028
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_193d8-code).l
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0bfb4
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0bfb4:
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$e5,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c028:
	move.l	#$1f8c0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_0c1e8-code).l
	lea	$c(sp),sp
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	addq.l	#1,-$7e46(a6)
	cmpi.l	#$ff,-$7e26(a6)
	bne.w	c_0c082
	moveq	#-1,d0
	move.l	d0,-$7e26(a6)
c_0c082:
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	-$7e46(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#76,d1
	sub.l	d1,d0
	bne.w	c_0c0dc
	jsr	(c_0eefa-code).l
	move.l	#$1f9c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	move.l	#$e3,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c0dc:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#77,d1
	sub.l	d1,d0
	bne.w	c_0c11e
	addq.l	#1,-$7e46(a6)
	move.l	#$1f9c3,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_0c1e8-code).l
	lea	$c(sp),sp
	move.l	#$e6,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c11e:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00e0		; sub.l	#$e0,d1
	seq	d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0c166
	jsr	(c_0eefa-code).l
	move.l	#$e2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c166:
	move.l	#$1f9c3,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_0c1e8-code).l
	lea	$c(sp),sp
	addq.l	#1,-$7e46(a6)
	move.l	#$1fbcf,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_0c1e8-code).l
	lea	$c(sp),sp
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7faa(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7faa(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$e4,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7faa(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c1da:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7d5e(a6)
	rts
c_0c1e8:
	lea	$4(sp),a1
	lea	-$7d5e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0c1da(pc)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	jsr	(c_14120-code).l
	move.l	-$7fe6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	-$7fe6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts

BEF4F:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0c2ce
	move.l	#$fffffffe,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$e7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c2ce:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c2fe
	addq.l	#1,-$7e46(a6)
	jsr	(c_19d82-code).l
	move.l	#$e7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c2fe:
	jsr	(c_0eefa-code).l
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_098cc-code).l
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	jsr	(c_1938c-code).l
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	move.l	#$e7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF50:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$008c		; sub.l	#$8c,d1
	seq	d1
	ext.w	d1
	ext.l	d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e22(a6)
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	c_0c36c
	addq.l	#1,-$7e46(a6)
c_0c36c:
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#27,d0
	sub.l	d0,d2
	seq	d2
	ext.w	d2
	ext.l	d2
	moveq	#2,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
	move.l	-$7e22(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_0c4b4
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0c4b4:
	move.l	-$7e26(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	-$7e22(a6),d0
	dc.w	$d0bc,$0000,$00cf		; add.l	#$cf,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c4da:
	move.l	#$37,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF52:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0c518
	addq.l	#1,-$7e46(a6)
	move.l	#$e9,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c518:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#26,d1
	sub.l	d1,d0
	bne.w	c_0c53a
	addq.l	#1,-$7e46(a6)
	move.l	#$bc,-$7e26(a6)
	bra.w	c_0c542
c_0c53a:
	move.l	#$e8,-$7e26(a6)
c_0c542:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF55:
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0c666
	jsr	(c_0f84e-code).l
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#88,d1
	sub.l	d1,d0
	bne.w	c_0c5f2
	move.l	#$1f9cc,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fbcc,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	#$57,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
	bra.w	c_0c662
c_0c5f2:
	move.l	#$1f9f0,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0c830-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	jsr	(c_199fa-code).l
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7f62(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	moveq	#14,d0
	move.l	d0,-$7e32(a6)
c_0c662:
	bra.w	c_0c7be
c_0c666:
	move.l	#$1f9cc,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0c830-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	slt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0c786
	move.l	#$1f9cc,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	jsr	(c_19d92-code).l
	move.l	-$7fbe(a6),-(sp)
	move.l	#$8,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$44c,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1805c-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fae(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	moveq	#13,d0
	move.l	d0,-$7e32(a6)
	bra.w	c_0c7be
c_0c786:
	move.l	#$1f9fc,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0c830-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	moveq	#88,d0
	move.l	d0,-$7e32(a6)
c_0c7be:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#21,d0
	sub.l	d0,d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0c806
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fbfc,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	bra.w	c_0c814
c_0c806:
	move.l	#$3,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
c_0c814:
	move.l	-$7e32(a6),-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c826:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts
c_0c830:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0c826(pc)
	jsr	(c_0f810-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_197a6-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f810-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f810-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f810-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	rts

BEF56:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0c94a
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	moveq	#2,d0
	move.l	d0,-$7e22(a6)
c_0c94a:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c960
	addq.l	#1,-$7e46(a6)
c_0c960:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0c99c
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e22(a6)
c_0c99c:
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0c9bc
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0c9bc:
	move.l	#$ea,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0c9d0:
	move.l	#$eb,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF63:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_0c9fc
	addq.l	#1,-$7e46(a6)
c_0c9fc:
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
	movea.l	-$7c1e(a6),a0
	move.l	-$7e46(a6),(a0)
	moveq	#1,d0
	move.l	d0,-$7ebe(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_0ca28
	jsr	(c_0eefa-code).l
c_0ca28:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ca7c
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	addq.l	#2,-$7e32(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0ca72
	addq.l	#1,-$7e46(a6)
	addq.l	#2,-$7e32(a6)
c_0ca72:
	jsr	(c_0eefa-code).l
	bra.w	c_0ca28
c_0ca7c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_0ca94
	addq.l	#1,-$7e46(a6)
c_0ca94:
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0cb30
c_0cabe:
	movea.l	-$7c1e(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0cafc
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	jsr	(c_19ac2-code).l
	bra.w	c_0cb26
c_0cafc:
	jsr	(c_0eefa-code).l
	jsr	(c_0f84e-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0cb26:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0cb30:
	cmp.l	a3,d0
	bge.w	c_0cabe
	movea.l	(sp)+,a3
	moveq	#99,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cb50
	move.l	#$c2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0cb50:
	moveq	#102,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cb68
	move.l	#$c3,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0cb68:
	moveq	#103,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cb80
	move.l	#$c4,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0cb80:
	move.l	-$7e32(a6),-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	movea.l	-$7c1e(a6),a0
	move.l	(a0),-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_0cbc4
	jsr	(c_0eefa-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
c_0cbc4:
	movea.l	-$7c1e(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	jmp	(c_0eec4-code).l

BEF64:
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	move.l	#$fcc0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_0ccac-code).l
	addq.l	#8,sp
	move.l	#$fcc2,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_0ccac-code).l
	addq.l	#8,sp
	move.l	#$fcc6,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_0ccac-code).l
	addq.l	#8,sp
	move.l	#$fcce,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_0ccac-code).l
	addq.l	#8,sp
	move.l	#$fcde,-(sp)
	move.l	-$7fae(a6),-(sp)
	jsr	(c_0ccac-code).l
	addq.l	#8,sp
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	move.l	#$1f8fe,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	moveq	#100,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cc8e
	move.l	#$ec,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0cc9c
c_0cc8e:
	move.l	#$ed,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0cc9c:
	jmp	(c_0eec4-code).l
c_0cca2:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts
c_0ccac:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0cca2(pc)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0cd5e
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	moveq	#0,d1
	subq.w	#1,d1
	and.l	d0,d1
	moveq	#16,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	bra.w	c_0cdac
c_0cd5e:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	jsr	(c_197a6-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d1
	ext.l	d1
	move.l	#$ff00000,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0cdac:
	rts

BEF6C:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$ee,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF6D:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$ef,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0cdf6:
	move.l	#$2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0ce0a:
	move.l	#$108,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0ce1e:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_19470-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fcc0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cea4
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fcc4,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	bra.w	c_0ceb6
c_0cea4:
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_0ceb6:
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1fccc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	move.l	#$f0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF91:
	move.l	-$7f9e(a6),-(sp)
	move.l	#$ffff8240,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
c_0cf08:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0cfb8
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0cf9a
	move.l	-$7dfe(a6),d0
	tst.l	d0
	beq.w	c_0cf64
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7dfe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
c_0cf64:
	jsr	(c_0eefa-code).l
	move.l	#$1fac0,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_0cf9e
c_0cf9a:
	addq.l	#2,-$7dfe(a6)
c_0cf9e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cfb4
	addq.l	#1,-$7e46(a6)
c_0cfb4:
	bra.w	c_0cf08
c_0cfb8:
	jmp	(c_0eec4-code).l
c_0cfbe:
	jmp	(c_09b22-code).l
c_0cfc4:
	moveq	#1,d0
	move.l	d0,-$7cf2(a6)
	jmp	(PRINTIN-code).l
c_0cfd0:
	jsr	(c_0eefa-code).l
	jmp	(c_0eec4-code).l

BEF96:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d00c
	jsr	(c_0d040-code).l
	move.l	#$f1,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0d00c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0d03a
	addq.l	#1,-$7e46(a6)
	jsr	(c_0d040-code).l
	move.l	#$f2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0d00c
c_0d03a:
	jmp	(c_0eec4-code).l
c_0d040:
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	rts
c_0d05e:
	move.l	(sp)+,-$7cee(a6)
	rts
c_0d064:
	lea	$4(sp),a1
	lea	-$7cee(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0d05e(pc)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9b0-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9f2-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$4,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8dc,-(sp)
	move.l	#$5,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	moveq	#21,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d140
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1948e-code).l
	addq.l	#4,sp
	move.l	-$7fae(a6),-(sp)
	jsr	(c_1948e-code).l
	addq.l	#4,sp
c_0d140:
	move.l	-$7cee(a6),-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	rts
c_0d14e:
	move.l	(sp)+,-$7cee(a6)
	move.l	(sp)+,-$7d12(a6)
	rts
c_0d158:
	lea	$4(sp),a1
	lea	-$7d12(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cee(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0d14e(pc)
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9c6-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$3,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	move.l	-$7d12(a6),d0
	tst.l	d0
	beq.w	c_0d1cc
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8ce,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
c_0d1cc:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0d210
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0fa08-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0fa34-code).l
	move.l	-$7cee(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0d21c
c_0d210:
	move.l	-$7cee(a6),-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0d21c:
	rts
c_0d21e:
	move.l	#$f3,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d232:
	move.l	#$f4,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d246:
	move.l	#$f5,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d25a:
	move.l	#$f6,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d26e:
	move.l	#$f8,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0d158-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_0d288:
	move.l	#$fa,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0d158-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_0d2a2:
	move.l	#$fc,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0d158-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l
c_0d2bc:
	move.l	#$fe,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0d158-code).l
	addq.l	#8,sp
	jmp	(c_0eec4-code).l

BEF9F:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0d2f8
	move.l	#$10c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0d306
c_0d2f8:
	move.l	#$f7,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
c_0d306:
	jmp	(c_0eec4-code).l
c_0d30c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d33c
	addq.l	#2,-$7e46(a6)
	move.l	#$100,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d33c:
	cmpi.l	#$a3,-$7e2a(a6)
	bne.w	c_0d360
	addq.l	#2,-$7e46(a6)
	move.l	#$101,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d360:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0d384
	addq.l	#2,-$7e46(a6)
	move.l	#$102,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d384:
	jsr	(c_0eefa-code).l
	jsr	(c_0f9b0-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9f2-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f924-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0d3d4
	move.l	#$103,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d3d4:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0d3f4
	addq.l	#1,-$7e46(a6)
c_0d3f4:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d426
	jsr	(c_0ef2a-code).l
	jsr	(c_0fa08-code).l
	move.l	-$7e22(a6),-$7fca(a6)
	bra.w	c_0d42c
c_0d426:
	jsr	(c_19d92-code).l
c_0d42c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0d442
	addq.l	#1,-$7e46(a6)
c_0d442:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d474
	jsr	(c_0ef2a-code).l
	jsr	(c_0fa34-code).l
	move.l	-$7e22(a6),-$7fca(a6)
	bra.w	c_0d480
c_0d474:
	move.l	-$7fae(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_0d480:
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_0fa34-code).l
	move.l	#$104,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d4c4:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d4f4
	addq.l	#2,-$7e46(a6)
	move.l	#$105,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d4f4:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0d534
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	#$106,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0d534:
	jsr	(c_0eefa-code).l
	jsr	(c_0f9b0-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9f2-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8cc,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	#$107,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEFB7:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9b0-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
	cmpi.l	#$ef,-$7e32(a6)
	sge	d0
	cmpi.l	#$f4,-$7e32(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$f7,-$7e32(a6)
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0d7ca
	move.l	#$1f8c4,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_19470-code).l
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0d6fe
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c55a-code).l
	lea	$10(sp),sp
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0d6be
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
	bra.w	c_0d6dc
c_0d6be:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
c_0d6dc:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1c27e-code).l
	lea	$10(sp),sp
	bra.w	c_0d7c6
c_0d6fe:
	move.l	#$1fcc4,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1b27e-code).l
	lea	$1c(sp),sp
	jsr	(c_1932e-code).l
	move.l	#$4,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1b7b2-code).l
	lea	$1c(sp),sp
c_0d7c6:
	bra.w	c_0d926
c_0d7ca:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0d810
	move.l	-$7ee2(a6),-$7df6(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7eba(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#6,d0
	move.l	d0,-$7e86(a6)
	bra.w	c_0d83c
c_0d810:
	move.l	#$1f8c4,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7f7a(a6),-$7df6(a6)
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	moveq	#2,d0
	move.l	d0,-$7e86(a6)
c_0d83c:
	addq.l	#2,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0d8be
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0d89e
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
	bra.w	c_0d8ba
c_0d89e:
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
c_0d8ba:
	bra.w	c_0d926
c_0d8be:
	move.l	#$1fcc4,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	jsr	(c_1932e-code).l
	move.l	-$7e86(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
	move.l	-$7e86(a6),-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
c_0d926:
	jmp	(c_0eec4-code).l
c_0d92c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,-$7e46(a6)
	cmpi.l	#$130,-$7e2a(a6)
	bge.w	c_0da6c
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$0114		; sub.l	#$114,d5
	subq.l	#1,d5
	bne.s	c_0d964
	jmp	(c_0dbe4-code).l
c_0d964:
	subq.l	#1,d5
	bne.s	c_0d96e
	jmp	(BEF116-code).l
c_0d96e:
	subq.l	#1,d5
	bne.s	c_0d978
	jmp	(BEF117-code).l
c_0d978:
	subq.l	#1,d5
	bne.s	c_0d982
	jmp	(c_0dce8-code).l
c_0d982:
	subq.l	#1,d5
	bne.s	c_0d98c
	jmp	(c_0dd80-code).l
c_0d98c:
	subq.l	#1,d5
	bne.s	c_0d996
	jmp	(c_0dd80-code).l
c_0d996:
	subq.l	#1,d5
	bne.s	c_0d9a0
	jmp	(BEF11B-code).l
c_0d9a0:
	subq.l	#1,d5
	bne.s	c_0d9aa
	jmp	(c_0de28-code).l
c_0d9aa:
	subq.l	#1,d5
	bne.s	c_0d9b4
	jmp	(c_0de28-code).l
c_0d9b4:
	subq.l	#1,d5
	bne.s	c_0d9be
	jmp	(c_0de28-code).l
c_0d9be:
	subq.l	#1,d5
	bne.s	c_0d9c8
	jmp	(c_0de28-code).l
c_0d9c8:
	subq.l	#1,d5
	bne.s	c_0d9d2
	jmp	(c_0de28-code).l
c_0d9d2:
	subq.l	#1,d5
	bne.s	c_0d9dc
	jmp	(BEF121-code).l
c_0d9dc:
	subq.l	#1,d5
	bne.s	c_0d9e6
	jmp	(c_0de64-code).l
c_0d9e6:
	subq.l	#1,d5
	bne.s	c_0d9f0
	jmp	(BEF123-code).l
c_0d9f0:
	subq.l	#1,d5
	bne.s	c_0d9fa
	jmp	(BEF124-code).l
c_0d9fa:
	subq.l	#1,d5
	bne.s	c_0da04
	jmp	(c_0ded4-code).l
c_0da04:
	subq.l	#1,d5
	bne.s	c_0da0e
	jmp	(c_0def4-code).l
c_0da0e:
	subq.l	#1,d5
	bne.s	c_0da18
	jmp	(c_0df14-code).l
c_0da18:
	subq.l	#1,d5
	bne.s	c_0da22
	jmp	(c_0df34-code).l
c_0da22:
	subq.l	#1,d5
	bne.s	c_0da2c
	jmp	(BEF129-code).l
c_0da2c:
	subq.l	#1,d5
	bne.s	c_0da36
	jmp	(c_0dfbe-code).l
c_0da36:
	subq.l	#1,d5
	bne.s	c_0da40
	jmp	(c_0dfbe-code).l
c_0da40:
	subq.l	#1,d5
	bne.s	c_0da4a
	jmp	(c_0e078-code).l
c_0da4a:
	subq.l	#1,d5
	bne.s	c_0da54
	jmp	(c_0e08c-code).l
c_0da54:
	subq.l	#1,d5
	bne.s	c_0da5e
	jmp	(BEF12E-code).l
c_0da5e:
	subq.l	#1,d5
	bne.s	c_0da68
	jmp	(c_0e0de-code).l
c_0da68:
	bra.w	c_0dbac
c_0da6c:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$012f		; sub.l	#$12f,d5
	subq.l	#1,d5
	bne.s	c_0da80
	jmp	(c_0e0f2-code).l
c_0da80:
	subq.l	#1,d5
	bne.s	c_0da8a
	jmp	(c_0e106-code).l
c_0da8a:
	subq.l	#1,d5
	bne.s	c_0da94
	jmp	(BEF132-code).l
c_0da94:
	subq.l	#1,d5
	bne.s	c_0da9e
	jmp	(BEF133-code).l
c_0da9e:
	subq.l	#1,d5
	bne.s	c_0daa8
	jmp	(BEF134-code).l
c_0daa8:
	subq.l	#1,d5
	bne.s	c_0dab2
	jmp	(c_0dbac-code).l
c_0dab2:
	subq.l	#1,d5
	bne.s	c_0dabc
	jmp	(c_0e218-code).l
c_0dabc:
	subq.l	#1,d5
	bne.s	c_0dac6
	jmp	(c_0e294-code).l
c_0dac6:
	subq.l	#1,d5
	bne.s	c_0dad0
	jmp	(c_0e2a8-code).l
c_0dad0:
	subq.l	#1,d5
	bne.s	c_0dada
	jmp	(c_0e382-code).l
c_0dada:
	subq.l	#1,d5
	bne.s	c_0dae4
	jmp	(c_0e396-code).l
c_0dae4:
	subq.l	#1,d5
	bne.s	c_0daee
	jmp	(c_0e3aa-code).l
c_0daee:
	subq.l	#1,d5
	bne.s	c_0daf8
	jmp	(c_0e3aa-code).l
c_0daf8:
	subq.l	#1,d5
	bne.s	c_0db02
	jmp	(c_0dbac-code).l
c_0db02:
	subq.l	#1,d5
	bne.s	c_0db0c
	jmp	(c_0e418-code).l
c_0db0c:
	subq.l	#1,d5
	bne.s	c_0db16
	jmp	(c_0e41e-code).l
c_0db16:
	subq.l	#1,d5
	bne.s	c_0db20
	jmp	(c_0e41e-code).l
c_0db20:
	subq.l	#1,d5
	bne.s	c_0db2a
	jmp	(c_0df34-code).l
c_0db2a:
	subq.l	#1,d5
	bne.s	c_0db34
	jmp	(BEF142-code).l
c_0db34:
	subq.l	#1,d5
	bne.s	c_0db3e
	jmp	(BEF143-code).l
c_0db3e:
	subq.l	#1,d5
	bne.s	c_0db48
	jmp	(c_0e5e8-code).l
c_0db48:
	subq.l	#1,d5
	bne.s	c_0db52
	jmp	(c_0e5f8-code).l
c_0db52:
	subq.l	#1,d5
	bne.s	c_0db5c
	jmp	(c_0e602-code).l
c_0db5c:
	subq.l	#1,d5
	bne.s	c_0db66
	jmp	(memory_move-code).l
c_0db66:
	subq.l	#1,d5
	bne.s	c_0db70
	jmp	(memory_move-code).l
c_0db70:
	subq.l	#1,d5
	bne.s	c_0db7a
	jmp	(BEF149-code).l
c_0db7a:
	subq.l	#1,d5
	bne.s	c_0db84
	jmp	(BEF14A-code).l
c_0db84:
	subq.l	#1,d5
	bne.s	c_0db8e
	jmp	(BEF14B-code).l
c_0db8e:
	subq.l	#1,d5
	bne.s	c_0db98
	jmp	(BEF14B-code).l
c_0db98:
	subq.l	#1,d5
	bne.s	c_0dba2
	jmp	(BEF14D-code).l
c_0dba2:
	subq.l	#1,d5
	bne.s	c_0dbac
	jmp	(BEF14E-code).l
c_0dbac:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,$09,'*Bad extended command token',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	jmp	(c_0eec4-code).l
c_0dbe4:
	jsr	(c_18e40-code).l
	jmp	(c_0eec4-code).l

BEF116:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0095		; sub.l	#$95,d0
	bne.w	c_0dc2c
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dc26
	jsr	(c_0eefa-code).l
c_0dc26:
	jmp	(c_0eec4-code).l
c_0dc2c:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dc5e
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9dc-code).l
	bra.w	c_0dc64
c_0dc5e:
	jsr	(c_199fa-code).l
c_0dc64:
	move.l	#$49,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF117:
	subq.l	#1,-$7e46(a6)
c_0dc7c:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8d3,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_19470-code).l
	move.l	-$7fba(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$109,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0dc7c
	jmp	(c_0eec4-code).l
c_0dce8:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0dd0a
	jsr	(c_0eefa-code).l
c_0dd0a:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dd20
	addq.l	#1,-$7e46(a6)
c_0dd20:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0dd42
	jsr	(c_0eefa-code).l
c_0dd42:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dd58
	addq.l	#1,-$7e46(a6)
c_0dd58:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0dd7a
	jsr	(c_0eefa-code).l
c_0dd7a:
	jmp	(c_0eec4-code).l
c_0dd80:
	jmp	(c_0eec4-code).l

BEF11B:
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dda8
	addq.l	#1,-$7e46(a6)
c_0dda8:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d2
	sub.l	d2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0dde2
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	bra.w	c_0dde8
c_0dde2:
	jsr	(c_199de-code).l
c_0dde8:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0de0e
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9dc-code).l
	bra.w	c_0de14
c_0de0e:
	jsr	(c_199fa-code).l
c_0de14:
	move.l	#$ce,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0de28:
	jsr	(c_0eefa-code).l
	jmp	(c_0eec4-code).l

BEF121:
	jsr	(c_0eefa-code).l
	jsr	(c_0f8fe-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f924-code).l
	move.l	#$d4,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0de64:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$10a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF123:
	jsr	(c_0eefa-code).l
	jsr	(c_0f8fe-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f924-code).l
	move.l	#$10b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF124:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$d3,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0ded4:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$10d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0def4:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$10e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0df14:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$10f,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0df34:
	move.l	#$2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF129:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0ef2a-code).l
	jsr	(c_0f94a-code).l
	jsr	(c_0fda0-code).l
	move.l	#$110,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0dfb8
	jsr	(c_0eefa-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
	addq.l	#1,-$7e46(a6)
c_0dfb8:
	jmp	(c_0eec4-code).l
c_0dfbe:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f9c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_193d8-code).l
	move.l	#$c5,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
	addq.l	#1,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_0e078:
	move.l	#$c0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e08c:
	move.l	#$c1,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF12E:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00a1		; sub.l	#$a1,d0
	bne.w	c_0e0ca
	addq.l	#1,-$7e46(a6)
	move.l	#$111,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0e0d8
c_0e0ca:
	move.l	#$112,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0e0d8:
	jmp	(c_0eec4-code).l
c_0e0de:
	move.l	#$113,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e0f2:
	move.l	#$114,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e106:
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	move.l	#$115,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF132:
	subq.l	#1,-$7e46(a6)
c_0e140:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0f970-code).l
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	#$116,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0e140
	jmp	(c_0eec4-code).l

BEF133:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0f970-code).l
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0e1c4
	move.l	#$117,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e1c4:
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9dc-code).l
	move.l	#$118,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF134:
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0f970-code).l
	jsr	(c_0eefa-code).l
	jsr	(c_0f82e-code).l
	move.l	#$119,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e218:
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
	addq.l	#2,-$7e46(a6)
	move.l	-$7e32(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$38,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	34,$09,'Tokenizer error line - error code',$16
	jsr	$13e0(a5)
	move.l	-$7e46(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	jmp	(c_0eec4-code).l
c_0e294:
	move.l	#$11b,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e2a8:
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_1cac4-code).l
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_0e2f2:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0e362
	addq.l	#1,-$7e32(a6)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	#$1f8c1,d1
	moveq	#32,d2
	moveq	#-1,d0
	lsr.l	d2,d0
	sub.l	-$7e32(a6),d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	jsr	(c_1cac4-code).l
	move.l	-$7e32(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	bra.w	c_0e2f2
c_0e362:
	move.l	-$7e32(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$11c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e382:
	move.l	#$11d,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e396:
	move.l	#$11e,-(sp)
	jsr	(c_0b728-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e3aa:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e3cc
	jsr	(c_0eefa-code).l
c_0e3cc:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0e3e2
	addq.l	#1,-$7e46(a6)
c_0e3e2:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e404
	jsr	(c_0eefa-code).l
c_0e404:
	move.l	#$2,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e418:
	jmp	(c_0eec4-code).l
c_0e41e:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e440
	jsr	(c_0eefa-code).l
c_0e440:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0e456
	addq.l	#1,-$7e46(a6)
c_0e456:
	movea.l	-$7c42(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e478
	jsr	(c_0eefa-code).l
c_0e478:
	jmp	(c_0eec4-code).l

BEF142:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0e4a0
	move.l	#$129,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0e4ae
c_0e4a0:
	move.l	#$11f,-(sp)
	jsr	(c_0d064-code).l
	addq.l	#4,sp
c_0e4ae:
	jmp	(c_0eec4-code).l

BEF143:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	bne.w	c_0e5c8
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0e5c8
	addq.l	#2,-$7e46(a6)
	move.l	-$7e46(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
c_0e4fc:
	moveq	#4,d0
	cmp.l	-$7e32(a6),d0
	bgt.w	c_0e588
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e46(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$14d8(a5)			; UPPER$
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1ce2e-code).l
	addq.l	#6,sp
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	addq.l	#4,-$7e46(a6)
	subq.l	#4,-$7e32(a6)
	bra.w	c_0e4fc
c_0e588:
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0e5c2
	move.l	-$7e32(a6),d0
	add.l	d0,-$7e46(a6)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,$09,'Odd INLINE length',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_0e5c2:
	jmp	(c_0eec4-code).l
c_0e5c8:
	jsr	(c_0eefa-code).l
	jsr	(c_0f94a-code).l
	move.l	#$128,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l
c_0e5e8:
	addq.l	#4,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jmp	(c_0eec4-code).l
c_0e5f8:
	addq.l	#3,-$7e46(a6)
	jmp	(c_0eec4-code).l
c_0e602:
	jmp	(c_0eec4-code).l

;------------------------------------------------------------------------------
; MEMORY_MOVE x,n TO y: compiles x, then the target, then n.  The target is loaded through c_0f9c6 with
; register mask $1f8c2 (d1, d6, d7, a3-a7): a2 is free, so an array element target needs no move.l a2,-(a7)
; (3.05 passes $fc62, marking a2).
;------------------------------------------------------------------------------
memory_move:
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9c6-code).l
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	NO_MOV
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe6(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe6(a6)
	bgt.w	c_0e692
	jmp	(c_0eec4-code).l
c_0e692:
	moveq	#32,d0
	cmp.l	-$7fe6(a6),d0
	slt	d0
	cmpi.l	#$148,-$7e2a(a6)
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$80,-$7fe6(a6)
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0e6c6
	jmp	(NO_MOV-code).l
c_0e6c6:
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	c_0e750
	move.l	-$7fe6(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7f3e(a6),-$7d9a(a6)
	move.l	-$7f3a(a6),-$7d9e(a6)
	bra.w	c_0e75c
c_0e750:
	move.l	-$7f5e(a6),-$7d9a(a6)
	move.l	-$7f5a(a6),-$7d9e(a6)
c_0e75c:
	cmpi.l	#$148,-$7e2a(a6)
	bne.w	c_0e79a
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe6(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0e78e
c_0e77e:
	jsr	(c_19c7c-code).l
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0e78e:
	cmp.l	a3,d0
	ble.w	c_0e77e
	movea.l	(sp)+,a3
	bra.w	c_0e7f8
c_0e79a:
	move.l	-$7fe6(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_0e7c6
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0e7c6:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0e7f0
c_0e7e0:
	jsr	(c_19c92-code).l
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0e7f0:
	cmp.l	a3,d0
	ble.w	c_0e7e0
	movea.l	(sp)+,a3
c_0e7f8:
	jmp	(c_0eec4-code).l
	bra.w	c_0ea4e

NO_MOV:
	jsr	(c_0f81e-code).l
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	c_0e886
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7f3e(a6),-$7d9a(a6)
	move.l	-$7f3a(a6),-$7d9e(a6)
	bra.w	c_0e892
c_0e886:
	move.l	-$7f5e(a6),-$7d9a(a6)
	move.l	-$7f5a(a6),-$7d9e(a6)
c_0e892:
	cmpi.l	#$147,-$7e2a(a6)
	bne.w	c_0e98a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1805c-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_197b4-code).l
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	jsr	(c_19c92-code).l
	jsr	(c_197b4-code).l
	move.l	#$4,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	jsr	(c_19c92-code).l
	jsr	(c_19c92-code).l
	jsr	(c_197b4-code).l
	move.l	#$a,-(sp)
	jsr	(c_1a9d4-code).l
	addq.l	#4,sp
	move.l	#$10,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e32(a6),d0
	bra.w	c_0e96c
c_0e95c:
	jsr	(c_19c92-code).l
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e32(a6)
c_0e96c:
	cmp.l	a3,d0
	ble.w	c_0e95c
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1af26-code).l
	addq.l	#8,sp
	bra.w	c_0ea4e
c_0e98a:
	jsr	(c_197b4-code).l
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	jsr	(c_19c7c-code).l
	jsr	(c_197b4-code).l
	move.l	#$4,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	jsr	(c_19c7c-code).l
	jsr	(c_19c7c-code).l
	jsr	(c_197b4-code).l
	move.l	#$c,-(sp)
	jsr	(c_1a9d4-code).l
	addq.l	#4,sp
	move.l	#$12,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e32(a6),d0
	bra.w	c_0ea16
c_0ea06:
	jsr	(c_19c7c-code).l
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e32(a6)
c_0ea16:
	cmp.l	a3,d0
	ble.w	c_0ea06
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1af26-code).l
	addq.l	#8,sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	move.l	#$ffffffe8,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1af26-code).l
	addq.l	#8,sp
c_0ea4e:
	jmp	(c_0eec4-code).l

BEF149:
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0eaa6
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f8fe-code).l
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	jsr	(c_0f924-code).l
	bra.w	c_0eabe
c_0eaa6:
	jsr	(c_0f94a-code).l
	jsr	(c_199fa-code).l
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_0eabe:
	move.l	#$120,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF14A:
	move.l	-$7e46(a6),-$7e32(a6)
	jsr	(c_0eefa-code).l
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f970-code).l
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0eb34
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	jsr	(c_0f9c6-code).l
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	jsr	(c_0f81e-code).l
	bra.w	c_0eb5a
c_0eb34:
	lea	-$7e46(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(c_0eefa-code).l
	move.l	-$7e32(a6),-$7e46(a6)
	jsr	(c_0f82e-code).l
	jsr	(c_199fa-code).l
c_0eb5a:
	move.l	#$121,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF14B:
	jsr	(c_0eefa-code).l
	jsr	(c_0fd7a-code).l
	move.l	-$7fa2(a6),-(sp)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	cmpi.l	#$14b,-$7e2a(a6)
	bne.w	c_0ebdc
	move.l	#$124,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_0ebea
c_0ebdc:
	move.l	#$125,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0ebea:
	jmp	(c_0eec4-code).l

BEF14D:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	seq	d0
	ext.w	d0
	ext.l	d0
	neg.l	d0
	move.l	d0,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e46(a6)
	move.l	#$126,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_0eec4-code).l

BEF14E:
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e32(a6)
	addq.l	#4,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7e22(a6)
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7e46(a6)
	jsr	(c_0eefa-code).l
	move.l	-$7e52(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e2e(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_0f2ea-code).l
	cmpi.l	#$7ffe,-$7e22(a6)
	bge.w	c_0ecec
	move.l	#$0,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7e22(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	bra.w	c_0ed44
c_0ecec:
	move.l	-$7e22(a6),-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	-$7fa2(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(c_18d72-code).l
	addq.l	#8,sp
c_0ed44:
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	move.l	-$7e32(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	cmp.l	-$7e22(a6),d0
	beq.w	c_0edc8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	50,$09,'MEMORY_BLOCK size error (may be multiple defined)',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_0edc8:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0ee12
	move.l	-$7e0e(a6),d1
	addq.l	#8,d1
	move.l	-$7e52(a6),d2
	move.l	-$7e22(a6),d0
	movea.l	d1,a1
	movea.l	d2,a2
	lsr.l	#2,d0
	bcc.s	c_0edea
	move.w	(a1)+,(a2)+
c_0edea:
	lsr.l	#1,d0
	bcc.s	c_0edf0
	move.l	(a1)+,(a2)+
c_0edf0:
	lsr.l	#1,d0
	bcc.s	c_0edf8
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_0edf8:
	lsr.l	#1,d0
	bcs.s	c_0ee06
	bcc.s	c_0ee0e
c_0edfe:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_0ee06:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_0ee0e:
	dbra	d0,c_0edfe
c_0ee12:
	move.l	-$7e22(a6),d0
	add.l	d0,-$7e52(a6)
	jmp	(c_0eec4-code).l
c_0ee20:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'* Uncompiled statement $'
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_0ee5e
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_0ee5e:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	cmpi.l	#$438,-$7e3e(a6)
	bne.w	c_0ee8e
	move.l	-$7e42(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7de2(a6)
	bra.w	c_0eea0
c_0ee8e:
	move.l	-$7e3e(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7de2(a6)
c_0eea0:
	subq.l	#1,-$7e46(a6)
c_0eea4:
	move.l	-$7de2(a6),d0
	cmp.l	-$7e46(a6),d0
	ble.w	c_0eebe
	addq.l	#1,-$7e46(a6)
	jsr	(c_03d82-code).l
	bra.w	c_0eea4
c_0eebe:
	move.l	-$7de2(a6),-$7e46(a6)
c_0eec4:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_0eeec
	move.l	-$7d8a(a6),d0
	tst.l	d0
	beq.w	c_0eeec
	move.l	#$7,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_0eeec:
	jsr	(c_1a1b4-code).l
	jsr	(c_03d82-code).l
	rts
c_0eefa:
	bra.w	c_0ef0c
c_0eefe:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_0ef0c:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	pea	c_0eefe(pc)
	moveq	#0,d0
	move.l	d0,-$7fca(a6)
	moveq	#0,d0
	tst.l	d0
	beq.w	c_0ef58
c_0ef2a:
	bra.w	c_0ef3c
c_0ef2e:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_0ef3c:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	pea	c_0ef2e(pc)
	move.l	-$7fca(a6),-$7e22(a6)
	move.l	-$7e1e(a6),-$7e26(a6)
c_0ef58:
	moveq	#0,d0
	move.l	d0,-$7dda(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_0efac
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,$09,'* Command-token in formula'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_0efac:
	cmpi.l	#$f4,-$7e2a(a6)
	seq	d1
	cmpi.l	#$f5,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0efd2
	moveq	#1,d0
	move.l	d0,-$7d52(a6)
c_0efd2:
	movea.l	-$7c36(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	bne.w	c_0effa
	cmpi.l	#$e5,-$7e2a(a6)
	beq.w	c_0effa
	moveq	#1,d0
	move.l	d0,-$7d52(a6)
c_0effa:
	movea.l	-$7c36(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#2,d0
	bne.w	c_0f044
	movea.l	-$7c2a(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7c3e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	move.l	-$7dda(a6),d0
	sub.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	c_0f044
	moveq	#1,d0
	move.l	d0,-$7d52(a6)
c_0f044:
	movea.l	-$7c3e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_0f0bc
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8e(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dd6(a6)
	move.l	-$7fe6(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0f0b8
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0f0b8:
	bra.w	c_0f1e4
c_0f0bc:
	movea.l	-$7c3e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dd6(a6)
	movea.l	-$7c36(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	ble.w	c_0f0fe
	movea.l	-$7c36(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_0f1e4
c_0f0fe:
	movea.l	-$7c36(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	c_0f196
	cmpi.l	#$90,-$7e2a(a6)
	seq	d1
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0f144
	moveq	#2,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_0f192
c_0f144:
	moveq	#1,d0
	move.l	d0,-$7e1e(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7dd6(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0f18a
c_0f160:
	movea.l	-$7c2a(a6),a2
	move.l	-$7dda(a6),d0
	sub.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_0f180
	moveq	#0,d0
	move.l	d0,-$7e1e(a6)
c_0f180:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0f18a:
	cmp.l	a3,d0
	ble.w	c_0f160
	movea.l	(sp)+,a3
c_0f192:
	bra.w	c_0f1e4
c_0f196:
	movea.l	-$7c2a(a6),a2
	move.l	-$7dda(a6),d0
	sub.l	-$7dd6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e1e(a6)
	tst.l	-$7e1e(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dd6(a6),d0
	subq.l	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_0f1e4
	move.l	-$7e1e(a6),d1
	movea.l	-$7c2a(a6),a2
	move.l	-$7dda(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_0f1e0
	move.l	d1,d0
c_0f1e0:
	move.l	d0,-$7e1e(a6)
c_0f1e4:
	move.l	-$7dda(a6),d0
	sub.l	-$7dd6(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	movea.l	-$7c32(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dda(a6),(a2)
	movea.l	-$7c2a(a6),a2
	move.l	-$7dda(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e1e(a6),(a2)
	movea.l	-$7c26(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e1e(a6),(a2)
	movea.l	-$7c22(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dd6(a6),(a2)
	addq.l	#1,-$7fca(a6)
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_0f288
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_0f290
c_0f288:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_0f290:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c42(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_0efac
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	beq.w	c_0f2e8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,$09,'* Formula stack incorrect',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_0f2e8:
	rts
c_0f2ea:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e86(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7fe6(a6)
	cmpi.l	#$ff,-$7e86(a6)
	bne.w	c_0f36c
	moveq	#-1,d0
	move.l	d0,-$7e86(a6)
c_0f36c:
	movea.l	-$7c22(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_0f480
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f3a8
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0f3a8:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f3c2
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
c_0f3c2:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f3fc
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fe6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
c_0f3fc:
	tst.l	-$7e86(a6)
	bne.w	c_0f450
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_0f450:
	tst.l	-$7e86(a6)
	bge.w	c_0f47c
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0f47c:
	bra.w	c_0f630
c_0f480:
	move.l	#$1f8c1,d0
	moveq	#3,d2
	moveq	#2,d1
	cmp.l	-$7e86(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d2,d1
	or.l	d0,d1
	moveq	#16,d2
	tst.l	-$7e86(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7df6(a6)
	move.l	(sp)+,-$7eba(a6)
	addq.l	#4,sp
	moveq	#5,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f530
	jsr	(c_1932e-code).l
	move.l	#$4,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eba(a6),-(sp)
	jsr	(c_190ae-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eba(a6),-(sp)
	jsr	(c_1912a-code).l
	lea	$10(sp),sp
c_0f530:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f556
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_0f556:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f57c
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0f57c:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f596
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_19f10-code).l
	addq.l	#8,sp
c_0f596:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_0f5d0
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
c_0f5d0:
	tst.l	-$7e86(a6)
	bne.w	c_0f614
	jsr	(c_1cac4-code).l
	move.l	#$0,-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	-$7d46(a6),-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_0f614:
	tst.l	-$7e86(a6)
	bge.w	c_0f630
	jsr	(c_19470-code).l
	move.l	#$32,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_0f630:
	rts
c_0f632:
	moveq	#3,d1
	moveq	#16,d2
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d3
	tst.l	d3
	seq	d3
	tst.l	-$7dce(a6)
	seq	d0
	or.w	d3,d0
	ext.w	d0
	ext.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_19838-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	move.l	-$7dce(a6),-(sp)
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	jsr	(c_1cb58-code).l
	addq.l	#8,sp
	jsr	(c_19ab4-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_0f6e4
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_0f6e4:
	tst.l	-$7dce(a6)
	bne.w	c_0f700
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_0f700:
	jsr	(c_1988e-code).l
	rts
c_0f708:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	rts
c_0f750:
	move.l	-$7fa2(a6),-$7d5e(a6)
c_0f756:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0f774
	addq.l	#1,-$7d5e(a6)
	bra.w	c_0f756
c_0f774:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_0f78c
	move.l	-$7fa2(a6),-$7d5e(a6)
	jsr	(c_19ca4-code).l
c_0f78c:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	rts
c_0f7c4:
	move.l	-$7d5a(a6),d0
	cmp.l	-$7dc6(a6),d0
	beq.w	c_0f7d6
	jsr	(c_19a42-code).l
c_0f7d6:
	rts
c_0f7d8:
	jsr	(c_0f750-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_0f80e
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7d5e(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d5e(a6)
c_0f80e:
	rts
c_0f810:
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	rts
c_0f81e:
	move.l	#$1f8c6,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	rts
c_0f82e:
	move.l	#$1f8c2,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	rts
c_0f83e:
	move.l	#$1f8e0,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	rts
c_0f84e:
	move.l	#$1f8c0,-(sp)
	jsr	(c_0f864-code).l
	addq.l	#4,sp
	rts
c_0f85e:
	move.l	(sp)+,-$7dc6(a6)
	rts
c_0f864:
	lea	$4(sp),a1
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0f85e(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f898:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f8bc:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f8e0:
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fa9c-code).l
	lea	$c(sp),sp
	rts
c_0f8fe:
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f924:
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f94a:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0f970:
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0f986:
	move.l	(sp)+,-$7dc6(a6)
	rts
c_0f98c:
	lea	$4(sp),a1
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0f986(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0f9b0:
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0f9c6:
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0f9dc:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0f9f2:
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0fa08:
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0fa1e:
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0fa34:
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	jsr	(load_operand-code).l
	addq.l	#8,sp
	rts
c_0fa4a:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts

load_operand:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fa4a(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fa8e:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_0fa9c:
	lea	$4(sp),a1
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fa8e(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fadc:
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	rts
c_0fb00:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	rts
c_0fb24:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts
c_0fb2e:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fb24(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fb68:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fb94:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_0fb9e:
	lea	$4(sp),a1
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fb94(pc)
	move.l	-$7dc6(a6),d1
	move.l	-$7d92(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fbe2:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fc04:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_0fc12:
	lea	$4(sp),a1
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fc04(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fc52:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fc72:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fc9e:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fcc6:
	move.l	(sp)+,-$7dc6(a6)
	rts
c_0fccc:
	lea	$4(sp),a1
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fcc6(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fcfc:
	move.l	(sp)+,-$7dc6(a6)
	rts
c_0fd02:
	lea	$4(sp),a1
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fcfc(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fd30:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_0fd3e:
	lea	$4(sp),a1
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fd30(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fd7a:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fda0:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_0fdd8-code).l
	lea	$10(sp),sp
	rts
c_0fdc6:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7dd2(a6)
	rts
c_0fdd8:
	lea	$4(sp),a1
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0fdc6(pc)
	bra.w	c_0fe1a
c_0fe04:
	move.l	(sp)+,-$7d5a(a6)
	move.l	(sp)+,-$7d5e(a6)
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_0fe1a:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	pea	c_0fe04(pc)
	moveq	#4,d0
	move.l	-$7e2a(a6),d5
	lsr.l	d0,d5
	addq.l	#1,d5
	subq.l	#1,d5
	bne.s	c_0fe60
	jmp	(c_16936-code).l
c_0fe60:
	subq.l	#1,d5
	bne.s	c_0fe6a
	jmp	(c_0fef6-code).l
c_0fe6a:
	subq.l	#1,d5
	bne.s	c_0fe74
	jmp	(c_0ffc0-code).l
c_0fe74:
	subq.l	#1,d5
	bne.s	c_0fe7e
	jmp	(c_16936-code).l
c_0fe7e:
	subq.l	#1,d5
	bne.s	c_0fe88
	jmp	(c_1008a-code).l
c_0fe88:
	subq.l	#1,d5
	bne.s	c_0fe92
	jmp	(c_10154-code).l
c_0fe92:
	subq.l	#1,d5
	bne.s	c_0fe9c
	jmp	(c_1021e-code).l
c_0fe9c:
	subq.l	#1,d5
	bne.s	c_0fea6
	jmp	(c_102e8-code).l
c_0fea6:
	subq.l	#1,d5
	bne.s	c_0feb0
	jmp	(c_103b2-code).l
c_0feb0:
	subq.l	#1,d5
	bne.s	c_0feba
	jmp	(c_1047c-code).l
c_0feba:
	subq.l	#1,d5
	bne.s	c_0fec4
	jmp	(c_10546-code).l
c_0fec4:
	subq.l	#1,d5
	bne.s	c_0fece
	jmp	(c_10610-code).l
c_0fece:
	subq.l	#1,d5
	bne.s	c_0fed8
	jmp	(c_106da-code).l
c_0fed8:
	subq.l	#1,d5
	bne.s	c_0fee2
	jmp	(c_107a4-code).l
c_0fee2:
	subq.l	#1,d5
	bne.s	c_0feec
	jmp	(c_1086e-code).l
c_0feec:
	subq.l	#1,d5
	bne.s	c_0fef6
	jmp	(c_10934-code).l
c_0fef6:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_0ff16
	jsr	(c_0f632-code).l
	rts
c_0ff16:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$000f		; sub.l	#$f,d5
	subq.l	#1,d5
	bne.s	c_0ff2a
	jmp	(c_16936-code).l
c_0ff2a:
	subq.l	#1,d5
	bne.s	c_0ff34
	jmp	(c_16936-code).l
c_0ff34:
	subq.l	#1,d5
	bne.s	c_0ff3e
	jmp	(c_16936-code).l
c_0ff3e:
	subq.l	#1,d5
	bne.s	c_0ff48
	jmp	(c_16936-code).l
c_0ff48:
	subq.l	#1,d5
	bne.s	c_0ff52
	jmp	(FUN14-code).l
c_0ff52:
	subq.l	#1,d5
	bne.s	c_0ff5c
	jmp	(c_16936-code).l
c_0ff5c:
	subq.l	#1,d5
	bne.s	c_0ff66
	jmp	(c_16936-code).l
c_0ff66:
	subq.l	#1,d5
	bne.s	c_0ff70
	jmp	(c_16936-code).l
c_0ff70:
	subq.l	#1,d5
	bne.s	c_0ff7a
	jmp	(c_16936-code).l
c_0ff7a:
	subq.l	#1,d5
	bne.s	c_0ff84
	jmp	(c_16936-code).l
c_0ff84:
	subq.l	#1,d5
	bne.s	c_0ff8e
	jmp	(c_16936-code).l
c_0ff8e:
	subq.l	#1,d5
	bne.s	c_0ff98
	jmp	(c_16936-code).l
c_0ff98:
	subq.l	#1,d5
	bne.s	c_0ffa2
	jmp	(c_16936-code).l
c_0ffa2:
	subq.l	#1,d5
	bne.s	c_0ffac
	jmp	(c_16936-code).l
c_0ffac:
	subq.l	#1,d5
	bne.s	c_0ffb6
	jmp	(c_16936-code).l
c_0ffb6:
	subq.l	#1,d5
	bne.s	c_0ffc0
	jmp	(c_16936-code).l
c_0ffc0:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_0ffe0
	jsr	(c_0f632-code).l
	rts
c_0ffe0:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$001f		; sub.l	#$1f,d5
	subq.l	#1,d5
	bne.s	c_0fff4
	jmp	(c_16936-code).l
c_0fff4:
	subq.l	#1,d5
	bne.s	c_0fffe
	jmp	(c_16936-code).l
c_0fffe:
	subq.l	#1,d5
	bne.s	c_10008
	jmp	(c_16936-code).l
c_10008:
	subq.l	#1,d5
	bne.s	c_10012
	jmp	(c_16936-code).l
c_10012:
	subq.l	#1,d5
	bne.s	c_1001c
	jmp	(c_16936-code).l
c_1001c:
	subq.l	#1,d5
	bne.s	c_10026
	jmp	(c_16936-code).l
c_10026:
	subq.l	#1,d5
	bne.s	c_10030
	jmp	(c_16936-code).l
c_10030:
	subq.l	#1,d5
	bne.s	c_1003a
	jmp	(c_16936-code).l
c_1003a:
	subq.l	#1,d5
	bne.s	c_10044
	jmp	(c_16936-code).l
c_10044:
	subq.l	#1,d5
	bne.s	c_1004e
	jmp	(c_1425c-code).l
c_1004e:
	subq.l	#1,d5
	bne.s	c_10058
	jmp	(c_16936-code).l
c_10058:
	subq.l	#1,d5
	bne.s	c_10062
	jmp	(c_16936-code).l
c_10062:
	subq.l	#1,d5
	bne.s	c_1006c
	jmp	(c_16936-code).l
c_1006c:
	subq.l	#1,d5
	bne.s	c_10076
	jmp	(c_16936-code).l
c_10076:
	subq.l	#1,d5
	bne.s	c_10080
	jmp	(c_16936-code).l
c_10080:
	subq.l	#1,d5
	bne.s	c_1008a
	jmp	(c_143a4-code).l
c_1008a:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_100aa
	jsr	(c_0f632-code).l
	rts
c_100aa:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$003f		; sub.l	#$3f,d5
	subq.l	#1,d5
	bne.s	c_100be
	jmp	(c_16936-code).l
c_100be:
	subq.l	#1,d5
	bne.s	c_100c8
	jmp	(c_16936-code).l
c_100c8:
	subq.l	#1,d5
	bne.s	c_100d2
	jmp	(c_16936-code).l
c_100d2:
	subq.l	#1,d5
	bne.s	c_100dc
	jmp	(c_16936-code).l
c_100dc:
	subq.l	#1,d5
	bne.s	c_100e6
	jmp	(c_16936-code).l
c_100e6:
	subq.l	#1,d5
	bne.s	c_100f0
	jmp	(c_16936-code).l
c_100f0:
	subq.l	#1,d5
	bne.s	c_100fa
	jmp	(c_16936-code).l
c_100fa:
	subq.l	#1,d5
	bne.s	c_10104
	jmp	(c_16936-code).l
c_10104:
	subq.l	#1,d5
	bne.s	c_1010e
	jmp	(c_16936-code).l
c_1010e:
	subq.l	#1,d5
	bne.s	c_10118
	jmp	(c_16936-code).l
c_10118:
	subq.l	#1,d5
	bne.s	c_10122
	jmp	(c_16936-code).l
c_10122:
	subq.l	#1,d5
	bne.s	c_1012c
	jmp	(c_16936-code).l
c_1012c:
	subq.l	#1,d5
	bne.s	c_10136
	jmp	(c_16936-code).l
c_10136:
	subq.l	#1,d5
	bne.s	c_10140
	jmp	(c_16936-code).l
c_10140:
	subq.l	#1,d5
	bne.s	c_1014a
	jmp	(c_143b8-code).l
c_1014a:
	subq.l	#1,d5
	bne.s	c_10154
	jmp	(c_16936-code).l
c_10154:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_10174
	jsr	(c_0f632-code).l
	rts
c_10174:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$004f		; sub.l	#$4f,d5
	subq.l	#1,d5
	bne.s	c_10188
	jmp	(c_16936-code).l
c_10188:
	subq.l	#1,d5
	bne.s	c_10192
	jmp	(c_16936-code).l
c_10192:
	subq.l	#1,d5
	bne.s	c_1019c
	jmp	(c_16936-code).l
c_1019c:
	subq.l	#1,d5
	bne.s	c_101a6
	jmp	(FUN53-code).l
c_101a6:
	subq.l	#1,d5
	bne.s	c_101b0
	jmp	(FUN54-code).l
c_101b0:
	subq.l	#1,d5
	bne.s	c_101ba
	jmp	(c_16936-code).l
c_101ba:
	subq.l	#1,d5
	bne.s	c_101c4
	jmp	(c_16936-code).l
c_101c4:
	subq.l	#1,d5
	bne.s	c_101ce
	jmp	(c_16936-code).l
c_101ce:
	subq.l	#1,d5
	bne.s	c_101d8
	jmp	(c_16936-code).l
c_101d8:
	subq.l	#1,d5
	bne.s	c_101e2
	jmp	(FUN59-code).l
c_101e2:
	subq.l	#1,d5
	bne.s	c_101ec
	jmp	(FUN5A-code).l
c_101ec:
	subq.l	#1,d5
	bne.s	c_101f6
	jmp	(FUN5B-code).l
c_101f6:
	subq.l	#1,d5
	bne.s	c_10200
	jmp	(FUN5C-code).l
c_10200:
	subq.l	#1,d5
	bne.s	c_1020a
	jmp	(FUN5D-code).l
c_1020a:
	subq.l	#1,d5
	bne.s	c_10214
	jmp	(FUN5E-code).l
c_10214:
	subq.l	#1,d5
	bne.s	c_1021e
	jmp	(FUN5E-code).l
c_1021e:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_1023e
	jsr	(c_0f632-code).l
	rts
c_1023e:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$005f		; sub.l	#$5f,d5
	subq.l	#1,d5
	bne.s	c_10252
	jmp	(c_16936-code).l
c_10252:
	subq.l	#1,d5
	bne.s	c_1025c
	jmp	(c_147cc-code).l
c_1025c:
	subq.l	#1,d5
	bne.s	c_10266
	jmp	(FUN62-code).l
c_10266:
	subq.l	#1,d5
	bne.s	c_10270
	jmp	(c_16936-code).l
c_10270:
	subq.l	#1,d5
	bne.s	c_1027a
	jmp	(c_16936-code).l
c_1027a:
	subq.l	#1,d5
	bne.s	c_10284
	jmp	(c_16936-code).l
c_10284:
	subq.l	#1,d5
	bne.s	c_1028e
	jmp	(c_16936-code).l
c_1028e:
	subq.l	#1,d5
	bne.s	c_10298
	jmp	(c_16936-code).l
c_10298:
	subq.l	#1,d5
	bne.s	c_102a2
	jmp	(FUN68-code).l
c_102a2:
	subq.l	#1,d5
	bne.s	c_102ac
	jmp	(FUN69-code).l
c_102ac:
	subq.l	#1,d5
	bne.s	c_102b6
	jmp	(FUN6A-code).l
c_102b6:
	subq.l	#1,d5
	bne.s	c_102c0
	jmp	(FUN6B-code).l
c_102c0:
	subq.l	#1,d5
	bne.s	c_102ca
	jmp	(FUN6C-code).l
c_102ca:
	subq.l	#1,d5
	bne.s	c_102d4
	jmp	(FUN6D-code).l
c_102d4:
	subq.l	#1,d5
	bne.s	c_102de
	jmp	(c_16936-code).l
c_102de:
	subq.l	#1,d5
	bne.s	c_102e8
	jmp	(c_16936-code).l
c_102e8:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_10308
	jsr	(c_0f632-code).l
	rts
c_10308:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$006f		; sub.l	#$6f,d5
	subq.l	#1,d5
	bne.s	c_1031c
	jmp	(FUN70-code).l
c_1031c:
	subq.l	#1,d5
	bne.s	c_10326
	jmp	(FUN71-code).l
c_10326:
	subq.l	#1,d5
	bne.s	c_10330
	jmp	(FUN72-code).l
c_10330:
	subq.l	#1,d5
	bne.s	c_1033a
	jmp	(FUN73-code).l
c_1033a:
	subq.l	#1,d5
	bne.s	c_10344
	jmp	(FUN74-code).l
c_10344:
	subq.l	#1,d5
	bne.s	c_1034e
	jmp	(FUN75-code).l
c_1034e:
	subq.l	#1,d5
	bne.s	c_10358
	jmp	(FUN76-code).l
c_10358:
	subq.l	#1,d5
	bne.s	c_10362
	jmp	(FUN77-code).l
c_10362:
	subq.l	#1,d5
	bne.s	c_1036c
	jmp	(FUN78-code).l
c_1036c:
	subq.l	#1,d5
	bne.s	c_10376
	jmp	(FUN79-code).l
c_10376:
	subq.l	#1,d5
	bne.s	c_10380
	jmp	(FUN7A-code).l
c_10380:
	subq.l	#1,d5
	bne.s	c_1038a
	jmp	(FUN7B-code).l
c_1038a:
	subq.l	#1,d5
	bne.s	c_10394
	jmp	(c_14c60-code).l
c_10394:
	subq.l	#1,d5
	bne.s	c_1039e
	jmp	(c_14c60-code).l
c_1039e:
	subq.l	#1,d5
	bne.s	c_103a8
	jmp	(c_14c60-code).l
c_103a8:
	subq.l	#1,d5
	bne.s	c_103b2
	jmp	(FUN7F-code).l
c_103b2:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_103d2
	jsr	(c_0f632-code).l
	rts
c_103d2:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$007f		; sub.l	#$7f,d5
	subq.l	#1,d5
	bne.s	c_103e6
	jmp	(FUN80-code).l
c_103e6:
	subq.l	#1,d5
	bne.s	c_103f0
	jmp	(FUN81-code).l
c_103f0:
	subq.l	#1,d5
	bne.s	c_103fa
	jmp	(FUN81-code).l
c_103fa:
	subq.l	#1,d5
	bne.s	c_10404
	jmp	(FUN81-code).l
c_10404:
	subq.l	#1,d5
	bne.s	c_1040e
	jmp	(FUN81-code).l
c_1040e:
	subq.l	#1,d5
	bne.s	c_10418
	jmp	(c_1533a-code).l
c_10418:
	subq.l	#1,d5
	bne.s	c_10422
	jmp	(c_153d0-code).l
c_10422:
	subq.l	#1,d5
	bne.s	c_1042c
	jmp	(FUN87-code).l
c_1042c:
	subq.l	#1,d5
	bne.s	c_10436
	jmp	(FUN88-code).l
c_10436:
	subq.l	#1,d5
	bne.s	c_10440
	jmp	(FUN89-code).l
c_10440:
	subq.l	#1,d5
	bne.s	c_1044a
	jmp	(FUN8A-code).l
c_1044a:
	subq.l	#1,d5
	bne.s	c_10454
	jmp	(FUN8B-code).l
c_10454:
	subq.l	#1,d5
	bne.s	c_1045e
	jmp	(FUN8C-code).l
c_1045e:
	subq.l	#1,d5
	bne.s	c_10468
	jmp	(FUN8D-code).l
c_10468:
	subq.l	#1,d5
	bne.s	c_10472
	jmp	(FUN8D-code).l
c_10472:
	subq.l	#1,d5
	bne.s	c_1047c
	jmp	(c_15d00-code).l
c_1047c:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_1049c
	jsr	(c_0f632-code).l
	rts
c_1049c:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$008f		; sub.l	#$8f,d5
	subq.l	#1,d5
	bne.s	c_104b0
	jmp	(FUN90-code).l
c_104b0:
	subq.l	#1,d5
	bne.s	c_104ba
	jmp	(c_16936-code).l
c_104ba:
	subq.l	#1,d5
	bne.s	c_104c4
	jmp	(c_16936-code).l
c_104c4:
	subq.l	#1,d5
	bne.s	c_104ce
	jmp	(c_16936-code).l
c_104ce:
	subq.l	#1,d5
	bne.s	c_104d8
	jmp	(c_16936-code).l
c_104d8:
	subq.l	#1,d5
	bne.s	c_104e2
	jmp	(c_16936-code).l
c_104e2:
	subq.l	#1,d5
	bne.s	c_104ec
	jmp	(c_16936-code).l
c_104ec:
	subq.l	#1,d5
	bne.s	c_104f6
	jmp	(c_16936-code).l
c_104f6:
	subq.l	#1,d5
	bne.s	c_10500
	jmp	(c_16936-code).l
c_10500:
	subq.l	#1,d5
	bne.s	c_1050a
	jmp	(c_16936-code).l
c_1050a:
	subq.l	#1,d5
	bne.s	c_10514
	jmp	(c_16936-code).l
c_10514:
	subq.l	#1,d5
	bne.s	c_1051e
	jmp	(c_16936-code).l
c_1051e:
	subq.l	#1,d5
	bne.s	c_10528
	jmp	(c_16936-code).l
c_10528:
	subq.l	#1,d5
	bne.s	c_10532
	jmp	(c_16936-code).l
c_10532:
	subq.l	#1,d5
	bne.s	c_1053c
	jmp	(c_16936-code).l
c_1053c:
	subq.l	#1,d5
	bne.s	c_10546
	jmp	(c_16936-code).l
c_10546:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_10566
	jsr	(c_0f632-code).l
	rts
c_10566:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$009f		; sub.l	#$9f,d5
	subq.l	#1,d5
	bne.s	c_1057a
	jmp	(FUNA0-code).l
c_1057a:
	subq.l	#1,d5
	bne.s	c_10584
	jmp	(c_16936-code).l
c_10584:
	subq.l	#1,d5
	bne.s	c_1058e
	jmp	(c_16936-code).l
c_1058e:
	subq.l	#1,d5
	bne.s	c_10598
	jmp	(c_16936-code).l
c_10598:
	subq.l	#1,d5
	bne.s	c_105a2
	jmp	(c_16936-code).l
c_105a2:
	subq.l	#1,d5
	bne.s	c_105ac
	jmp	(c_16368-code).l
c_105ac:
	subq.l	#1,d5
	bne.s	c_105b6
	jmp	(c_163b0-code).l
c_105b6:
	subq.l	#1,d5
	bne.s	c_105c0
	jmp	(c_1656e-code).l
c_105c0:
	subq.l	#1,d5
	bne.s	c_105ca
	jmp	(c_163f8-code).l
c_105ca:
	subq.l	#1,d5
	bne.s	c_105d4
	jmp	(c_14a74-code).l
c_105d4:
	subq.l	#1,d5
	bne.s	c_105de
	jmp	(c_16440-code).l
c_105de:
	subq.l	#1,d5
	bne.s	c_105e8
	jmp	(FUNAB-code).l
c_105e8:
	subq.l	#1,d5
	bne.s	c_105f2
	jmp	(FUNAC-code).l
c_105f2:
	subq.l	#1,d5
	bne.s	c_105fc
	jmp	(c_1661c-code).l
c_105fc:
	subq.l	#1,d5
	bne.s	c_10606
	jmp	(c_16624-code).l
c_10606:
	subq.l	#1,d5
	bne.s	c_10610
	jmp	(c_14a9c-code).l
c_10610:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_10630
	jsr	(c_0f632-code).l
	rts
c_10630:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00af		; sub.l	#$af,d5
	subq.l	#1,d5
	bne.s	c_10644
	jmp	(c_14ada-code).l
c_10644:
	subq.l	#1,d5
	bne.s	c_1064e
	jmp	(FUNB1-code).l
c_1064e:
	subq.l	#1,d5
	bne.s	c_10658
	jmp	(FUNB2-code).l
c_10658:
	subq.l	#1,d5
	bne.s	c_10662
	jmp	(c_16632-code).l
c_10662:
	subq.l	#1,d5
	bne.s	c_1066c
	jmp	(c_16678-code).l
c_1066c:
	subq.l	#1,d5
	bne.s	c_10676
	jmp	(FUNB5-code).l
c_10676:
	subq.l	#1,d5
	bne.s	c_10680
	jmp	(FUNB6-code).l
c_10680:
	subq.l	#1,d5
	bne.s	c_1068a
	jmp	(FUNB7-code).l
c_1068a:
	subq.l	#1,d5
	bne.s	c_10694
	jmp	(c_16488-code).l
c_10694:
	subq.l	#1,d5
	bne.s	c_1069e
	jmp	(c_1676e-code).l
c_1069e:
	subq.l	#1,d5
	bne.s	c_106a8
	jmp	(FUNBA-code).l
c_106a8:
	subq.l	#1,d5
	bne.s	c_106b2
	jmp	(c_164de-code).l
c_106b2:
	subq.l	#1,d5
	bne.s	c_106bc
	jmp	(FUNBC-code).l
c_106bc:
	subq.l	#1,d5
	bne.s	c_106c6
	jmp	(c_16936-code).l
c_106c6:
	subq.l	#1,d5
	bne.s	c_106d0
	jmp	(FUNBC-code).l
c_106d0:
	subq.l	#1,d5
	bne.s	c_106da
	jmp	(c_16526-code).l
c_106da:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_106fa
	jsr	(c_0f632-code).l
	rts
c_106fa:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00bf		; sub.l	#$bf,d5
	subq.l	#1,d5
	bne.s	c_1070e
	jmp	(FUNC0-code).l
c_1070e:
	subq.l	#1,d5
	bne.s	c_10718
	jmp	(FUNC1-code).l
c_10718:
	subq.l	#1,d5
	bne.s	c_10722
	jmp	(c_12284-code).l
c_10722:
	subq.l	#1,d5
	bne.s	c_1072c
	jmp	(c_126ba-code).l
c_1072c:
	subq.l	#1,d5
	bne.s	c_10736
	jmp	(c_126ea-code).l
c_10736:
	subq.l	#1,d5
	bne.s	c_10740
	jmp	(FUNC5-code).l
c_10740:
	subq.l	#1,d5
	bne.s	c_1074a
	jmp	(c_133aa-code).l
c_1074a:
	subq.l	#1,d5
	bne.s	c_10754
	jmp	(c_133c8-code).l
c_10754:
	subq.l	#1,d5
	bne.s	c_1075e
	jmp	(c_13572-code).l
c_1075e:
	subq.l	#1,d5
	bne.s	c_10768
	jmp	(c_135f2-code).l
c_10768:
	subq.l	#1,d5
	bne.s	c_10772
	jmp	(c_13834-code).l
c_10772:
	subq.l	#1,d5
	bne.s	c_1077c
	jmp	(FUND0-code).l
c_1077c:
	subq.l	#1,d5
	bne.s	c_10786
	jmp	(FUND0-code).l
c_10786:
	subq.l	#1,d5
	bne.s	c_10790
	jmp	(FUND0-code).l
c_10790:
	subq.l	#1,d5
	bne.s	c_1079a
	jmp	(FUND0-code).l
c_1079a:
	subq.l	#1,d5
	bne.s	c_107a4
	jmp	(FUND0-code).l
c_107a4:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_107c4
	jsr	(c_0f632-code).l
	rts
c_107c4:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00cf		; sub.l	#$cf,d5
	subq.l	#1,d5
	bne.s	c_107d8
	jmp	(FUND0-code).l
c_107d8:
	subq.l	#1,d5
	bne.s	c_107e2
	jmp	(c_13aea-code).l
c_107e2:
	subq.l	#1,d5
	bne.s	c_107ec
	jmp	(c_13aea-code).l
c_107ec:
	subq.l	#1,d5
	bne.s	c_107f6
	jmp	(c_13aea-code).l
c_107f6:
	subq.l	#1,d5
	bne.s	c_10800
	jmp	(c_13aea-code).l
c_10800:
	subq.l	#1,d5
	bne.s	c_1080a
	jmp	(c_13aea-code).l
c_1080a:
	subq.l	#1,d5
	bne.s	c_10814
	jmp	(c_13aea-code).l
c_10814:
	subq.l	#1,d5
	bne.s	c_1081e
	jmp	(c_13aea-code).l
c_1081e:
	subq.l	#1,d5
	bne.s	c_10828
	jmp	(c_13e1c-code).l
c_10828:
	subq.l	#1,d5
	bne.s	c_10832
	jmp	(c_16936-code).l
c_10832:
	subq.l	#1,d5
	bne.s	c_1083c
	jmp	(c_16936-code).l
c_1083c:
	subq.l	#1,d5
	bne.s	c_10846
	jmp	(FUNDB-code).l
c_10846:
	subq.l	#1,d5
	bne.s	c_10850
	jmp	(FUNDB-code).l
c_10850:
	subq.l	#1,d5
	bne.s	c_1085a
	jmp	(FUNDD-code).l
c_1085a:
	subq.l	#1,d5
	bne.s	c_10864
	jmp	(FUNDD-code).l
c_10864:
	subq.l	#1,d5
	bne.s	c_1086e
	jmp	(c_140c0-code).l
c_1086e:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00df		; sub.l	#$df,d5
	subq.l	#1,d5
	bne.s	c_10882
	jmp	(c_109fe-code).l
c_10882:
	subq.l	#1,d5
	bne.s	c_1088c
	jmp	(FUNE1-code).l
c_1088c:
	subq.l	#1,d5
	bne.s	c_10896
	jmp	(FUNE2-code).l
c_10896:
	subq.l	#1,d5
	bne.s	c_108a0
	jmp	(c_10af0-code).l
c_108a0:
	subq.l	#1,d5
	bne.s	c_108aa
	jmp	(c_10b96-code).l
c_108aa:
	subq.l	#1,d5
	bne.s	c_108b4
	jmp	(FUNE5-code).l
c_108b4:
	subq.l	#1,d5
	bne.s	c_108be
	jmp	(c_109fe-code).l
c_108be:
	subq.l	#1,d5
	bne.s	c_108c8
	jmp	(FUNE1-code).l
c_108c8:
	subq.l	#1,d5
	bne.s	c_108d2
	jmp	(FUNE2-code).l
c_108d2:
	subq.l	#1,d5
	bne.s	c_108dc
	jmp	(c_109fe-code).l
c_108dc:
	subq.l	#1,d5
	bne.s	c_108e6
	jmp	(FUNE1-code).l
c_108e6:
	subq.l	#1,d5
	bne.s	c_108f0
	jmp	(FUNE2-code).l
c_108f0:
	subq.l	#1,d5
	bne.s	c_108fa
	jmp	(c_109fe-code).l
c_108fa:
	subq.l	#1,d5
	bne.s	c_10904
	jmp	(FUNE1-code).l
c_10904:
	subq.l	#1,d5
	bne.s	c_1090e
	jmp	(FUNE2-code).l
c_1090e:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_1092e
	jsr	(c_0f632-code).l
	rts
c_1092e:
	jmp	(FUNEF-code).l
c_10934:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_10954
	jsr	(c_0f632-code).l
	rts
c_10954:
	move.l	-$7e2a(a6),d5
	dc.w	$9abc,$0000,$00ef		; sub.l	#$ef,d5
	subq.l	#1,d5
	bne.s	c_10968
	jmp	(c_110c8-code).l
c_10968:
	subq.l	#1,d5
	bne.s	c_10972
	jmp	(c_11198-code).l
c_10972:
	subq.l	#1,d5
	bne.s	c_1097c
	jmp	(c_111e0-code).l
c_1097c:
	subq.l	#1,d5
	bne.s	c_10986
	jmp	(c_11204-code).l
c_10986:
	subq.l	#1,d5
	bne.s	c_10990
	jmp	(c_10e68-code).l
c_10990:
	subq.l	#1,d5
	bne.s	c_1099a
	jmp	(c_10e68-code).l
c_1099a:
	subq.l	#1,d5
	bne.s	c_109a4
	jmp	(c_16936-code).l
c_109a4:
	subq.l	#1,d5
	bne.s	c_109ae
	jmp	(c_16936-code).l
c_109ae:
	subq.l	#1,d5
	bne.s	c_109b8
	jmp	(c_16936-code).l
c_109b8:
	subq.l	#1,d5
	bne.s	c_109c2
	jmp	(FUNF9-code).l
c_109c2:
	subq.l	#1,d5
	bne.s	c_109cc
	jmp	(c_113a8-code).l
c_109cc:
	subq.l	#1,d5
	bne.s	c_109d6
	jmp	(c_11372-code).l
c_109d6:
	subq.l	#1,d5
	bne.s	c_109e0
	jmp	(c_11348-code).l
c_109e0:
	subq.l	#1,d5
	bne.s	c_109ea
	jmp	(FUNFD-code).l
c_109ea:
	subq.l	#1,d5
	bne.s	c_109f4
	jmp	(FUNFE-code).l
c_109f4:
	subq.l	#1,d5
	bne.s	c_109fe
	jmp	(FUNFF-code).l
c_109fe:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dc2(a6)
	jmp	(c_10aba-code).l

FUNE1:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	move.l	d0,-$7dc2(a6)
	jmp	(c_10aba-code).l

FUNE2:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe6(a6)
	move.l	-$7fe6(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d0
	move.l	-$7fe6(a6),d2
	addq.l	#3,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	lsl.l	d0,d2
	moveq	#16,d0
	move.l	-$7fe6(a6),d3
	addq.l	#2,d3
	movea.l	d3,a0
	moveq	#0,d3
	move.b	(a0),d3
	lsl.l	d0,d3
	moveq	#24,d4
	move.l	-$7fe6(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d4,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_10aba:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_10ade
	move.l	-$7dc2(a6),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	jmp	(c_10c38-code).l
c_10ade:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_10af0:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10b6a
c_10b34:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_10b6a:
	cmp.l	a3,d0
	ble.w	c_10b34
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	jmp	(c_10c38-code).l
c_10b96:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10c14
c_10bde:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_10c14:
	cmp.l	a3,d0
	ble.w	c_10bde
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
c_10c38:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_10c5a
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7dc2(a6)
	jmp	(c_10aba-code).l
c_10c5a:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_10c7e
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
c_10c7e:
	move.l	-$7dca(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_10cac
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_10cac
	clr.w	d1
c_10cac:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	$6c(a5),$68(a5)
	tst.l	-$7dce(a6)
	bne.w	c_10d52
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_10d3e
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_10d3e:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
c_10d52:
	rts

FUNE5:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_10e56
	jsr	(c_1984e-code).l
	move.l	#$19,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_10e0a
	move.l	-$7e0e(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e0e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	-$7e0e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10dfe
c_10dce:
	move.l	-$7fe2(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7fe2(a6)
c_10dfe:
	cmp.l	a3,d0
	ble.w	c_10dce
	movea.l	(sp)+,a3
	bra.w	c_10e24
c_10e0a:
	move.l	-$7e0e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	-$7e52(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e52(a6)
c_10e24:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19ab4-code).l
	jsr	(c_198a4-code).l
	bra.w	c_10e66
c_10e56:
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_10e66:
	rts
c_10e68:
	move.l	#$73f,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7e2a(a6)
c_10eb6:
	movea.l	-$7c12(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e0e(a6),d0
	beq.w	c_10ed6
	addq.l	#1,-$7e2a(a6)
	bra.w	c_10eb6
c_10ed6:
	movea.l	-$7c22(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10ff4
c_10efa:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_10f04:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fe2(a6),d0
	cmp.l	d1,d0
	bge.w	c_10f36
	subq.l	#1,-$7dbe(a6)
	bra.w	c_10f04
c_10f36:
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	movea.l	-$7c0e(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c02a-code).l
	lea	$10(sp),sp
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_10fe0
	move.l	d1,d0
c_10fe0:
	add.l	d0,-$7d5e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_10ff4:
	cmp.l	a3,d0
	bge.w	c_10efa
	movea.l	(sp)+,a3
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_18dde-code).l
	addq.l	#8,sp
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$73f,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7d52(a6)
	rts

FUNEF:
	jsr	(c_0f708-code).l
	move.l	#$203,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$203,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_110c8:
	jsr	(c_0f708-code).l
	move.l	-$7fa2(a6),-$7d5e(a6)
c_110d4:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_110f2
	addq.l	#1,-$7d5e(a6)
	bra.w	c_110d4
c_110f2:
	move.l	-$7f96(a6),d0
	cmp.l	-$7d5e(a6),d0
	ble.w	c_1112e
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7d5e(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d5e(a6)
	jsr	(c_19b44-code).l
	bra.w	c_11196
c_1112e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
c_11196:
	rts
c_11198:
	jsr	(c_0f708-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts
c_111e0:
	jsr	(c_0f708-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts
c_11204:
	jsr	(c_0f708-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_192c6-code).l
	rts

FUNF9:
	move.l	#$203,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$203,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUNFF:
	jsr	(c_0f750-code).l
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_191a6-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1ac4e-code).l
	addq.l	#8,sp
	jsr	(c_192d8-code).l
	jsr	(c_0f7c4-code).l
	rts

FUNFE:
	jsr	(c_0f750-code).l
	jsr	(c_199d0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	jsr	(c_0f7c4-code).l
	rts

FUNFD:
	jsr	(c_0f750-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_192c6-code).l
	jsr	(c_0f7c4-code).l
	rts
c_11348:
	jsr	(c_0f750-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	jsr	(c_0f7c4-code).l
	rts
c_11372:
	jsr	(c_0f7d8-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19d18-code).l
	jsr	(c_0f7c4-code).l
	rts
c_113a8:
	jsr	(c_0f7d8-code).l
	jsr	(c_19b44-code).l
	jsr	(c_0f7c4-code).l
	rts

FUND0:
	jsr	(c_14120-code).l
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c26(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_113ea
	move.l	d1,d0
c_113ea:
	move.l	d0,-$7dce(a6)
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_12042
	moveq	#0,d0
	move.l	d0,-$7d5a(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$f2,-$7fe2(a6)
	bne.w	c_116e0
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_114c2
	jsr	(c_0fbe2-code).l
	jsr	(c_14120-code).l
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196d2-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_114c2:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_11534
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dbe(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7dbe(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dbe(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196d2-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11534:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1167a
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_115da
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_115da:
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11606
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_11606:
	tst.l	-$7fe2(a6)
	bne.w	c_11630
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11630:
	moveq	#-128,d1
	cmp.l	-$7fe2(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11662
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_19680-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_11674
c_11662:
	jsr	(c_19dde-code).l
	jsr	(c_196d2-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_11674:
	jmp	(c_120e6-code).l
c_1167a:
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196d2-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_116e0:
	cmpi.l	#$f3,-$7fe2(a6)
	bne.w	c_119d8
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_1176e
	jsr	(c_0fbe2-code).l
	jsr	(c_14120-code).l
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196d2-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_1176e:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_11848
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dbe(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7dbe(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dbe(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196b0-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11848:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_119d8
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_118ee
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_118ee:
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1191a
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_1191a:
	tst.l	-$7fe2(a6)
	bne.w	c_11944
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11944:
	cmpi.l	#$ffff8000,-$7fe2(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1198e
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_11978
	bpl.s	c_11976
	moveq	#-1,d0
	bra.s	c_11978
c_11976:
	moveq	#1,d0
c_11978:
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_1198e:
	moveq	#-128,d1
	cmp.l	-$7fe2(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_119c0
	move.l	-$7eca(a6),-(sp)
	jsr	(c_19680-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_119d2
c_119c0:
	jsr	(c_19dde-code).l
	jsr	(c_196b0-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_119d2:
	jmp	(c_120e6-code).l
c_119d8:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_11d94
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11a3a
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_11a3a:
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11a66
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_11a66:
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_11b44
	jsr	(c_14120-code).l
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	tst.l	-$7fe2(a6)
	bne.w	c_11afa
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11afa:
	moveq	#-128,d1
	cmp.l	-$7fe2(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11b2c
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_19680-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_11b3e
c_11b2c:
	jsr	(c_19dde-code).l
	jsr	(c_196d2-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_11b3e:
	jmp	(c_120e6-code).l
c_11b44:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_11c6c
	cmpi.l	#$ffff8000,-$7fe2(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11b9a
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_11b84
	bpl.s	c_11b82
	moveq	#-1,d0
	bra.s	c_11b84
c_11b82:
	moveq	#1,d0
c_11b84:
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11b9a:
	jsr	(c_14120-code).l
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	tst.l	-$7fe2(a6)
	bne.w	c_11c22
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11c22:
	moveq	#-128,d1
	cmp.l	-$7fe2(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11c54
	move.l	-$7eca(a6),-(sp)
	jsr	(c_19680-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_11c66
c_11c54:
	jsr	(c_19dde-code).l
	jsr	(c_196b0-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_11c66:
	jmp	(c_120e6-code).l
c_11c6c:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_11cc4
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	sub.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_11ca8
	bpl.s	c_11ca6
	moveq	#-1,d0
	bra.s	c_11ca8
c_11ca6:
	moveq	#1,d0
c_11ca8:
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11cc4:
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-$7d5e(a6)
c_11cd6:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_11d04
	addq.l	#1,-$7d5e(a6)
	bra.w	c_11cd6
c_11d04:
	tst.l	-$7fe2(a6)
	bne.w	c_11d1e
	jsr	(c_19314-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11d1e:
	move.l	-$7faa(a6),d1
	cmp.l	-$7d5e(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d0
	cmp.l	-$7fe2(a6),d0
	sle	d0
	moveq	#-8,d2
	cmp.l	-$7fe2(a6),d2
	sgt	d2
	and.w	d0,d2
	ext.w	d2
	ext.l	d2
	moveq	#8,d3
	cmp.l	-$7fe2(a6),d3
	slt	d3
	moveq	#127,d0
	cmp.l	-$7fe2(a6),d0
	sge	d0
	and.w	d3,d0
	ext.w	d0
	ext.l	d0
	or.l	d2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_11d82
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	jsr	(c_194c2-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_11d8e
c_11d82:
	jsr	(c_19554-code).l
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_11d8e:
	jmp	(c_120e6-code).l
c_11d94:
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_11e16
	jsr	(c_0fbe2-code).l
	jsr	(c_14120-code).l
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_196d2-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11e16:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_11f6e
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_0fbe2-code).l
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11e7a
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_11e7a:
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11ea6
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_11ea6:
	tst.l	-$7fe2(a6)
	bne.w	c_11ec0
	jsr	(c_19314-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_120e6-code).l
c_11ec0:
	move.l	-$7fc2(a6),-$7d5e(a6)
c_11ec6:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_11ef4
	addq.l	#1,-$7d5e(a6)
	bra.w	c_11ec6
c_11ef4:
	move.l	-$7faa(a6),d1
	cmp.l	-$7d5e(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$ffff8000,-$7fe2(a6)
	sge	d0
	moveq	#-8,d2
	cmp.l	-$7fe2(a6),d2
	sgt	d2
	and.w	d0,d2
	ext.w	d2
	ext.l	d2
	moveq	#8,d3
	cmp.l	-$7fe2(a6),d3
	slt	d3
	cmpi.l	#$7fff,-$7fe2(a6)
	sle	d0
	and.w	d3,d0
	ext.w	d0
	ext.l	d0
	or.l	d2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_11f5c
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	jsr	(c_194c2-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_11f68
c_11f5c:
	jsr	(c_19554-code).l
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_11f68:
	jmp	(c_120e6-code).l
c_11f6e:
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_11f86:
	move.l	-$7e0e(a6),d0
	move.l	-$7fe2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11fa4
	addq.l	#1,-$7fe2(a6)
	bra.w	c_11f86
c_11fa4:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_11fb4
	move.l	-$7dca(a6),-$7fe2(a6)
c_11fb4:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dca(a6),d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_11ff4
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	move.l	-$7ed2(a6),-$7fe2(a6)
	move.l	-$7dc6(a6),-$7e0e(a6)
	bra.w	c_12006
c_11ff4:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
c_12006:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_120e6
c_12042:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_12056
	moveq	#15,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_1205c
c_12056:
	moveq	#63,d0
	move.l	d0,-$7d5a(a6)
c_1205c:
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7d5a(a6),d2
	moveq	#44,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	tst.l	-$7dce(a6)
	bge.w	c_120d6
	move.l	#$4e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_120e6
c_120d6:
	moveq	#52,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_120e6:
	cmpi.l	#$cb,-$7e2a(a6)
	sne	d1
	cmpi.l	#$ce,-$7e2a(a6)
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1213c
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_1213c
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d1
	cmpi.l	#$cf,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12138
	addq.l	#1,-$7e2a(a6)
	bra.w	c_1213c
c_12138:
	subq.l	#1,-$7e2a(a6)
c_1213c:
	cmpi.l	#$cb,-$7e2a(a6)
	bne.w	c_1215a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1acb6-code).l
	addq.l	#8,sp
c_1215a:
	cmpi.l	#$cc,-$7e2a(a6)
	bne.w	c_12178
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1ae56-code).l
	addq.l	#8,sp
c_12178:
	cmpi.l	#$cd,-$7e2a(a6)
	bne.w	c_12196
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1adee-code).l
	addq.l	#8,sp
c_12196:
	cmpi.l	#$ce,-$7e2a(a6)
	bne.w	c_121b4
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1ac4e-code).l
	addq.l	#8,sp
c_121b4:
	cmpi.l	#$cf,-$7e2a(a6)
	bne.w	c_121d2
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1aebe-code).l
	addq.l	#8,sp
c_121d2:
	cmpi.l	#$d0,-$7e2a(a6)
	bne.w	c_121f0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1ad86-code).l
	addq.l	#8,sp
c_121f0:
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	jsr	(c_192d8-code).l
	rts

FUNC0:
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_17ea4-code).l
	lea	$c(sp),sp
	rts

FUNC1:
	jsr	(c_0fc52-code).l
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1223c
	jsr	(c_1981e-code).l
	rts
c_1223c:
	move.l	-$7daa(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	c_1225c
	jsr	(c_19314-code).l
	move.l	#$4,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
c_1225c:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	moveq	#15,d1
	move.l	-$7daa(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19222-code).l
	lea	$10(sp),sp
	rts
c_12284:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_12618
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1438(a5)			; INT of a double
	jsr	$1458(a5)
	seq	d1
	move.l	d1,-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	dc.w	$c67c,$fffe			; and.w	#$fffe,d3
	moveq	#4,d0
	move.l	-$7daa(a6),d1
	and.l	d0,d1
	moveq	#19,d4
	move.l	-$7daa(a6),d0
	not.l	d0
	and.l	d4,d0
	or.l	d1,d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	jsr	$1458(a5)
	sgt	d0
	move.l	(sp)+,d1
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12618
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_123b8
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_12366
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_12388
c_12366:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_12388:
	move.l	-$7dca(a6),-(sp)
	move.l	#$80000000,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	tst.l	-$7dce(a6)
	bne.w	c_123b6
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsl.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_123b6:
	rts
c_123b8:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_123f2
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	rts
c_123f2:
	tst.l	-$7dce(a6)
	bne.w	c_12410
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	moveq	#19,d0
	move.l	d0,-$7e0e(a6)
	moveq	#44,d0
	move.l	d0,-$7d5e(a6)
	bra.w	c_12422
c_12410:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d0
	move.l	d0,-$7e0e(a6)
	moveq	#12,d0
	move.l	d0,-$7d5e(a6)
c_12422:
	jsr	(c_19838-code).l
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16ce4-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	dc.w	$c67c,$fffe			; and.w	#$fffe,d3
	move.l	#$80000000,d0
	moveq	#4,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_124ac
	move.l	-$7dca(a6),-$7d5e(a6)
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_14196-code).l
	move.l	-$7d5e(a6),-$7dca(a6)
	bra.w	c_12560
c_124ac:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7e0e(a6)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	dc.w	$c67c,$fffe			; and.w	#$fffe,d3
	move.l	#$80000000,d0
	moveq	#4,d1
	moveq	#0,d4
	jsr	$1410(a5)
	jsr	$1394(a5)			; double to long
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e0e(a6),d0
	bra.w	c_12538
c_124fe:
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e0e(a6)
c_12538:
	cmp.l	a3,d0
	ble.w	c_124fe
	movea.l	(sp)+,a3
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
c_12560:
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	ble.w	c_1260a
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_125b6
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	bra.w	c_125d4
c_125b6:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_125d4:
	move.l	-$7fba(a6),-(sp)
	move.l	#$80000000,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	tst.l	-$7dce(a6)
	bne.w	c_125fa
	move.l	-$7fae(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_125fa:
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1260a:
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_12618:
	tst.l	-$7dce(a6)
	bne.w	c_12636
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	moveq	#19,d0
	move.l	d0,-$7e0e(a6)
	moveq	#44,d0
	move.l	d0,-$7d5e(a6)
	bra.w	c_12648
c_12636:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d0
	move.l	d0,-$7e0e(a6)
	moveq	#12,d0
	move.l	d0,-$7d5e(a6)
c_12648:
	jsr	(c_19838-code).l
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7fe2(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#19,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	moveq	#80,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_126ba:
	jsr	(c_139a0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18154-code).l
	lea	$14(sp),sp
	jsr	(c_13ad2-code).l
	rts
c_126ea:
	jsr	(c_139a0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1805c-code).l
	lea	$14(sp),sp
	jsr	(c_13ad2-code).l
	rts

FUNC5:
	tst.l	-$7dce(a6)
	bge.w	c_12792
	move.l	#$7,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	moveq	#0,d0
	subq.w	#8,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#0,d1
	subq.w	#8,d1
	and.l	d0,d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$31,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#7,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_13ad2-code).l
	rts
c_12792:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_13306
	jsr	(c_14120-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_12878
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1283c
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	tst.l	d1
	smi	-(sp)
	bpl.s	c_12804
	neg.l	d1
c_12804:
	tst.l	d0
	bpl.s	c_1280c
	not.w	(sp)
	neg.l	d0
c_1280c:
	cmp.l	d1,d0
	bcc.s	c_12812
	exg	d0,d1
c_12812:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_12826
	neg.l	d0
c_12826:
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_19dde-code).l
	rts
	bra.w	c_12878
c_1283c:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe2(a6)
	bne.w	c_12866
	jsr	(c_199d0-code).l
	rts
c_12866:
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	jmp	(c_128c0-code).l
c_12878:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1310c
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe2(a6)
	bne.w	c_128ba
	jsr	(c_199d0-code).l
	rts
c_128ba:
	jsr	(c_0fbe2-code).l
c_128c0:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_128ca
	neg.l	d0
c_128ca:
	move.l	d0,-$7dbe(a6)
	cmpi.l	#$10000,-$7dbe(a6)
	bne.w	c_128ec
	jsr	(c_197a6-code).l
	jsr	(c_19768-code).l
	jmp	(c_12e18-code).l
c_128ec:
	cmpi.l	#$10000,-$7dbe(a6)
	bge.w	c_1300e
	moveq	#1,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12908
	jmp	(c_12e18-code).l
c_12908:
	moveq	#2,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_1292a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_1292a:
	moveq	#3,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_1294e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'1+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_1294e:
	moveq	#4,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12970
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12970:
	moveq	#5,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12994
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'2+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12994:
	moveq	#6,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_129b8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_129b8:
	moveq	#7,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_129dc
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_129dc:
	moveq	#8,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_129fe
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_129fe:
	moveq	#9,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12a22
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12a22:
	moveq	#10,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12a46
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12a46:
	moveq	#12,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12a6a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12a6a:
	moveq	#15,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12a8e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'4-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12a8e:
	moveq	#16,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12ab0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12ab0:
	moveq	#20,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12ad4
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12ad4:
	moveq	#24,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12af8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12af8:
	moveq	#25,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12b1e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'1+3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12b1e:
	moveq	#30,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12b42
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'4-1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12b42:
	moveq	#31,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12b66
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'5-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12b66:
	moveq	#32,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12b88
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'5'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12b88:
	moveq	#40,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12bac
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12bac:
	moveq	#50,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12bd2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12bd2:
	moveq	#64,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12bf4
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'6'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12bf4:
	moveq	#80,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12c18
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12c18:
	moveq	#100,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_12c3e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e36-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12c3e:
	cmpi.l	#$80,-$7dbe(a6)
	bne.w	c_12c62
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'7'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12c62:
	cmpi.l	#$100,-$7dbe(a6)
	bne.w	c_12c86
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'8'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12c86:
	cmpi.l	#$200,-$7dbe(a6)
	bne.w	c_12cac
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'81',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12cac:
	cmpi.l	#$400,-$7dbe(a6)
	bne.w	c_12cd2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'82',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12cd2:
	cmpi.l	#$800,-$7dbe(a6)
	bne.w	c_12cf8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'83',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12cf8:
	cmpi.l	#$1000,-$7dbe(a6)
	bne.w	c_12d1e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'84',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12d1e:
	cmpi.l	#$2000,-$7dbe(a6)
	bne.w	c_12d44
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'85',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12d44:
	cmpi.l	#$3574,-$7dbe(a6)
	bne.w	c_12d6a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'86',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12d6a:
	cmpi.l	#$8000,-$7dbe(a6)
	bne.w	c_12d90
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'87',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_12e90-code).l
	addq.l	#6,sp
	jmp	(c_12e18-code).l
c_12d90:
	jsr	(c_13324-code).l
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	jsr	(c_197a6-code).l
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_12db6
	neg.l	d0
c_12db6:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	jsr	(c_197a6-code).l
	jsr	(c_19768-code).l
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_12de0
	neg.l	d0
c_12de0:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	jsr	(c_1338c-code).l
c_12e18:
	tst.l	-$7fe2(a6)
	bge.w	c_12e26
	jsr	(c_1981e-code).l
c_12e26:
	rts
c_12e28:
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_12e36:
	lea	$4(sp),a1
	lea	-$7c66(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_12e28(pc)
	move.l	$6c(a5),$68(a5)
	jsr	(c_13324-code).l
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	jsr	(c_12eb8-code).l
	jsr	(c_1338c-code).l
	rts
	moveq	#0,d0
	tst.l	d0
	beq.w	c_12eb8
c_12e82:
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_12e90:
	lea	$4(sp),a1
	lea	-$7c66(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_12e82(pc)
	move.l	$6c(a5),$68(a5)
	bra.w	c_12eb8
c_12eb8:
	moveq	#1,d0
	move.l	d0,-$7dbe(a6)
	moveq	#0,d0
	move.w	-$7c62(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dbe(a6),d0
	bra.w	c_13000
c_12ed0:
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7dbe(a6),d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_12eea
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_12eea
	clr.w	d1
c_12eea:
	moveq	#1,d2
	cmp.w	d1,d2
	bcc.s	c_12ef2
	move.w	d2,d1
c_12ef2:
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'+'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_12f3c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_12f3c:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_12f62
	jsr	(c_194c2-code).l
c_12f62:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_12fa4
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_12fa4:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	moveq	#49,d1
	sub.l	d1,d0
	ble.w	c_12ff0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	lea	-$7c78(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18154-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_12ff0:
	move.l	$6c(a5),$68(a5)
	move.l	-$7dbe(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_13000:
	cmp.l	a3,d0
	ble.w	c_12ed0
	movea.l	(sp)+,a3
	rts
	bra.w	c_1310c
c_1300e:
	jsr	(c_19314-code).l
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ad1e-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	jsr	(c_1981e-code).l
	jsr	(c_13324-code).l
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dbe(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	jsr	(c_197a6-code).l
	jsr	(c_19768-code).l
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	jsr	(c_1338c-code).l
	tst.l	-$7fe2(a6)
	ble.w	c_130f6
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	bra.w	c_13104
c_130f6:
	move.l	#$2,-(sp)
	jsr	(c_1aaf6-code).l
	addq.l	#4,sp
c_13104:
	jsr	(c_1981e-code).l
	rts
c_1310c:
	jsr	(c_13324-code).l
	move.l	-$7d5e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1311c:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7fe2(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1314a
	addq.l	#1,-$7fe2(a6)
	bra.w	c_1311c
c_1314a:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_1315a
	move.l	-$7ed2(a6),-$7fe2(a6)
c_1315a:
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ad1e-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_17f0e-code).l
	lea	$c(sp),sp
	jsr	(c_19314-code).l
	move.l	#$4,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_17ea4-code).l
	lea	$c(sp),sp
	jsr	(c_1981e-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_182a4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	jsr	(c_197a6-code).l
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	jsr	(c_197a6-code).l
	jsr	(c_19768-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	jsr	(c_1981e-code).l
	jsr	(c_1338c-code).l
	rts
c_13306:
	jsr	(c_139a0-code).l
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_13ad2-code).l
	rts
c_13324:
	move.l	-$7fc2(a6),-$7d5e(a6)
c_1332a:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d5e(a6),d0
	cmp.l	-$7dca(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_13358
	addq.l	#1,-$7d5e(a6)
	bra.w	c_1332a
c_13358:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_13376
	move.l	-$7dca(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7d5e(a6)
	jsr	(c_19d06-code).l
c_13376:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	rts
c_1338c:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_133a8
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
c_133a8:
	rts
c_133aa:
	jsr	(c_139a0-code).l
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_13ad2-code).l
	rts
c_133c8:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_13400
	jsr	(c_139a0-code).l
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_13ad2-code).l
	moveq	#44,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	rts
c_13400:
	jsr	(c_1984e-code).l
	jsr	(c_14120-code).l
	jsr	(c_0fc9e-code).l
	move.l	-$7dc6(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	-$7dc6(a6),d1
	moveq	#4,d0
	and.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	d0,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_18424-code).l
	lea	$c(sp),sp
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	jsr	(c_1aa9e-code).l
	addq.l	#4,sp
	jsr	(c_192b4-code).l
	move.l	#$8,-(sp)
	jsr	(c_198ea-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_13522
	move.l	-$7fba(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
c_13522:
	move.l	#$8,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	move.l	#$2d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_19ab4-code).l
	jsr	(c_198a4-code).l
	rts
c_13572:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_135a4
	jsr	(c_139a0-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_135a4
	moveq	#47,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_13ad2-code).l
	rts
c_135a4:
	jsr	(c_1984e-code).l
	jsr	(c_14120-code).l
	jsr	(c_0fc9e-code).l
	move.l	-$7dc6(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$30,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_19ab4-code).l
	jsr	(c_198a4-code).l
	rts
c_135f2:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_137e0
	jsr	(c_14120-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_136c0
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_13674
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_19dde-code).l
	rts
	bra.w	c_136bc
c_13674:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_136bc:
	bra.w	c_137e0
c_136c0:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1371e
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_137e0
c_1371e:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_17008-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1377c
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_17054-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_137e0
c_1377c:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_17008-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_137e0
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_17054-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_137e0:
	jsr	(c_139a0-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_13800
	moveq	#20,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_13800:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1382c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_1382c:
	jsr	(c_13ad2-code).l
	rts
c_13834:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1394c
	jsr	(c_14120-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_138e8
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_138b6
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_19dde-code).l
	rts
	bra.w	c_138e4
c_138b6:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	jsr	(c_19554-code).l
	rts
c_138e4:
	bra.w	c_1394c
c_138e8:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_17008-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1394c
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_17054-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1394c:
	jsr	(c_139a0-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1396c
	moveq	#34,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1396c:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_13998
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
c_13998:
	jsr	(c_13ad2-code).l
	rts
c_139a0:
	jsr	(c_14120-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_13a20
	tst.l	-$7dce(a6)
	bne.w	c_139c2
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_139c8
c_139c2:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
c_139c8:
	jsr	(c_19838-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7fe2(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#44,d2
	move.l	-$7fe2(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	bra.w	c_13ad0
c_13a20:
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_13a38:
	move.l	-$7e0e(a6),d0
	move.l	-$7fe2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13a56
	addq.l	#1,-$7fe2(a6)
	bra.w	c_13a38
c_13a56:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_13a7c
	move.l	-$7dca(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_13a7c:
	move.l	-$7dbe(a6),-$7e0e(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	-$7e0e(a6),-$7dbe(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),-$7e0e(a6)
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	lsl.l	d1,d0
	move.l	d0,-$7fe2(a6)
c_13ad0:
	rts
c_13ad2:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_13ae2
	jsr	(c_14196-code).l
c_13ae2:
	jsr	(c_1988e-code).l
	rts
c_13aea:
	jsr	(c_14120-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$cb,-$7fe2(a6)
	sge	d1
	cmpi.l	#$d0,-$7fe2(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13b86
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$cb,-$7fe2(a6)
	sge	d1
	cmpi.l	#$d0,-$7fe2(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13b76
	moveq	#4,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7eca(a6),-$7e0e(a6)
	bra.w	c_13b82
c_13b76:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ec6(a6),-$7e0e(a6)
c_13b82:
	bra.w	c_13b92
c_13b86:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ec6(a6),-$7e0e(a6)
c_13b92:
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
c_13b98:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_13bc6
	addq.l	#1,-$7d5e(a6)
	bra.w	c_13b98
c_13bc6:
	moveq	#7,d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_13bd6
	move.l	-$7dca(a6),-$7d5e(a6)
c_13bd6:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7fe2(a6),d0
	sub.l	d0,-$7e52(a6)
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5e(a6),d0
	bne.w	c_13c34
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	move.l	-$7ed2(a6),-$7d5e(a6)
	move.l	-$7dc6(a6),-$7d5a(a6)
	bra.w	c_13c46
c_13c34:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7d5a(a6)
c_13c46:
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	-$7fe2(a6),d0
	sub.l	d0,-$7e52(a6)
	cmpi.l	#$d1,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d6,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13ca0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
c_13ca0:
	cmpi.l	#$d2,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d7,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13ce2
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1856e-code).l
	lea	$14(sp),sp
c_13ce2:
	cmpi.l	#$d3,-$7e2a(a6)
	bne.w	c_13d50
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d5e(a6),d0
	bne.w	c_13d16
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_17ea4-code).l
	lea	$c(sp),sp
	bra.w	c_13d2e
c_13d16:
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_17ea4-code).l
	lea	$c(sp),sp
c_13d2e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1856e-code).l
	lea	$14(sp),sp
c_13d50:
	cmpi.l	#$d4,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d5,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13de6
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d5e(a6),d0
	bne.w	c_13dc4
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18636-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	bra.w	c_13de6
c_13dc4:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18636-code).l
	lea	$14(sp),sp
c_13de6:
	cmpi.l	#$d5,-$7e2a(a6)
	blt.w	c_13e0a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_17ea4-code).l
	lea	$c(sp),sp
c_13e0a:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_13e1a
	jsr	(c_192d8-code).l
c_13e1a:
	rts
c_13e1c:
	jsr	(c_0fc52-code).l
	rts

FUNDB:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_13e78
	jsr	(c_0fbe2-code).l
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_13e66
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	bra.w	c_13e78
c_13e66:
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
c_13e78:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_13ec2
	jsr	(c_1984e-code).l
	move.l	#$3,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_13ad2-code).l
c_13ec2:
	tst.l	-$7dce(a6)
	bne.w	c_13f12
	move.l	#$13,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$13,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$000f		; add.l	#$f,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_13ad2-code).l
c_13f12:
	rts

FUNDD:
	tst.l	-$7dce(a6)
	bge.w	c_13f72
	move.l	#$7,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$7,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$31,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	moveq	#7,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_13ad2-code).l
	rts
c_13f72:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_13fa6
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_13fa6:
	jsr	(c_0fc52-code).l
	cmpi.l	#$dd,-$7e2a(a6)
	bne.w	c_14026
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7daa(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_13ff8
	move.l	#$2,-(sp)
	jsr	(c_1a9d4-code).l
	addq.l	#4,sp
c_13ff8:
	move.l	#$6,-(sp)
	jsr	(c_1aa72-code).l
	addq.l	#4,sp
	move.l	#$6,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	move.l	#$38,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_140be
c_14026:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7daa(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_14066
	move.l	#$2,-(sp)
	jsr	(c_1a9d4-code).l
	addq.l	#4,sp
c_14066:
	move.l	-$7dce(a6),d1
	add.l	d1,d1
	moveq	#8,d0
	sub.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$8000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_199d0-code).l
	tst.l	-$7dce(a6)
	bne.w	c_140be
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
c_140be:
	rts
c_140c0:
	move.l	-$7dca(a6),-(sp)
	move.l	#$3e7,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts

FUN14:
	jsr	(c_1984e-code).l
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$52,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts
c_14120:
	move.l	-$7dd2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_1412a:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_14158
	subq.l	#1,-$7dbe(a6)
	bra.w	c_1412a
c_14158:
	rts
c_1415a:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_14164:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	cmp.l	d1,d0
	bge.w	c_14194
	subq.l	#1,-$7dbe(a6)
	bra.w	c_14164
c_14194:
	rts
c_14196:
	move.l	-$7fc2(a6),d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_141a4
	rts
c_141a4:
	tst.l	-$7dce(a6)
	bne.w	c_141c0
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_19ad6-code).l
	addq.l	#4,sp
c_141c0:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_141ec
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_141ec:
	jsr	(c_19ab4-code).l
	rts
c_141f4:
	move.l	-$7fc2(a6),d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_14202
	rts
c_14202:
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1423a
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1423a:
	tst.l	-$7dce(a6)
	bne.w	c_1425a
	move.l	-$7fb2(a6),-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_1425a:
	rts
c_1425c:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14308
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	(c_199d0-code).l
	tst.l	-$7fe2(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_142e0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'Bad JOYSTICK number',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	bra.w	c_14304
c_142e0:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	dc.w	$d0bc,$0000,$003e		; add.l	#$3e,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_14304:
	bra.w	c_14394
c_14308:
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1805c-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1a9d4-code).l
	addq.l	#4,sp
	jsr	(c_199d0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3e,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	move.l	#$6,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	jsr	(c_199d0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3f,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_14394:
	move.l	#$127,-(sp)
	jsr	(c_1b22e-code).l
	addq.l	#4,sp
	rts
c_143a4:
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_143b8:
	move.l	#$113,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	subq.l	#1,-$7dd2(a6)
	move.l	-$7dc6(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	jsr	(c_14120-code).l
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	move.l	-$7d5a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$53,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$113,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN53:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$54,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN54:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$55,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN8B:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$56,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN59:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$59,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN5A:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$5b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN5B:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$5c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN69:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$60,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN6A:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$61,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN6B:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$62,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN77:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$6c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN78:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$5a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN5C:
	jsr	(c_1984e-code).l
	move.l	#$5d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN6C:
	jsr	(c_1984e-code).l
	move.l	#$63,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN6D:
	jsr	(c_1984e-code).l
	move.l	#$64,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN7F:
	jsr	(c_1984e-code).l
	move.l	#$6f,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN5D:
	jsr	(c_1984e-code).l
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_14760
	moveq	#-1,d0
	move.l	d0,-$7d5e(a6)
	bra.w	c_14766
c_14760:
	moveq	#2,d0
	move.l	d0,-$7d5e(a6)
c_14766:
	move.l	#$3,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	tst.l	-$7d5e(a6)
	bge.w	c_14792
	move.l	#$5f,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	bra.w	c_147a0
c_14792:
	move.l	#$5e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_147a0:
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN5E:
	jsr	(c_0fbe2-code).l
	moveq	#94,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_147c4
	jsr	(c_197a6-code).l
c_147c4:
	jsr	(c_192c6-code).l
	rts
c_147cc:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_1481a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	bra.w	c_1485a
c_1481a:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_1485a:
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$2168c236,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts

FUN62:
	move.l	-$7dca(a6),-(sp)
	move.l	#$40,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts

FUN68:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$4ba,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts

FUN70:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_0fadc-code).l
	move.l	#$65,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN71:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_0fadc-code).l
	move.l	#$66,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN72:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_0fadc-code).l
	move.l	#$67,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN79:
	move.l	#$1,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_0fadc-code).l
	move.l	#$6d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN73:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$68,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN74:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$69,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN75:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$6a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN7A:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$6e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN80:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$70,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts
c_14a74:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$90,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts
c_14a9c:
	move.l	#$13,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$13,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	#$88,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts
c_14ada:
	jsr	(c_1984e-code).l
	move.l	#$3,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	#$8a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNB1:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$8c,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNB2:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$8e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNBC:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$75,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN76:
	jsr	(c_1984e-code).l
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_14bb0
	jsr	(c_0fb68-code).l
	bra.w	c_14bc2
c_14bb0:
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_14bc2:
	move.l	#$6b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUN7B:
	jsr	(c_1984e-code).l
	jsr	(c_0fb00-code).l
	move.l	#$36,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14120-code).l
	jsr	(c_0fc9e-code).l
	move.l	#$6e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	tst.l	-$7dca(a6)
	bne.w	c_14c2e
	move.l	#$1,-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
c_14c2e:
	jsr	(c_199de-code).l
	move.l	#$36,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	tst.l	-$7dca(a6)
	bne.w	c_14c58
	move.l	#$1,-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
c_14c58:
	jsr	(c_198a4-code).l
	rts
c_14c60:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14d10
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#124,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_14ca6
	jsr	(c_199d0-code).l
c_14ca6:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7e2a(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7eca(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_14cce
	neg.l	d1
c_14cce:
	tst.l	d0
	bpl.s	c_14cd6
	not.w	(sp)
	neg.l	d0
c_14cd6:
	cmp.l	d1,d0
	bcc.s	c_14cdc
	exg	d0,d1
c_14cdc:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_14cf0
	neg.l	d0
c_14cf0:
	move.l	d0,-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	moveq	#125,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_14d0c
	jsr	(c_192c6-code).l
c_14d0c:
	bra.w	c_14dfc
c_14d10:
	move.l	-$7fa2(a6),-$7e0e(a6)
c_14d16:
	move.l	-$7dc6(a6),d0
	move.l	-$7e0e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14d34
	addq.l	#1,-$7e0e(a6)
	bra.w	c_14d16
c_14d34:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7e0e(a6),d0
	bge.w	c_14d4c
	jsr	(c_19ca4-code).l
	move.l	-$7fa2(a6),-$7e0e(a6)
c_14d4c:
	jsr	(c_0fbe2-code).l
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	moveq	#124,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_14d6e
	jsr	(c_199d0-code).l
c_14d6e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2a(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7eca(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_14da2
	neg.l	d1
c_14da2:
	tst.l	d0
	bpl.s	c_14daa
	not.w	(sp)
	neg.l	d0
c_14daa:
	cmp.l	d1,d0
	bcc.s	c_14db0
	exg	d0,d1
c_14db0:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_14dc4
	neg.l	d0
c_14dc4:
	move.l	d0,-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	moveq	#125,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_14de0
	jsr	(c_192c6-code).l
c_14de0:
	move.l	-$7dc6(a6),d1
	move.l	#$700,d0
	and.l	d1,d0
	dc.w	$90bc,$0000,$0700		; sub.l	#$700,d0
	bne.w	c_14dfc
	jsr	(c_19a42-code).l
c_14dfc:
	rts

FUN81:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_14e14
	jsr	(c_1415a-code).l
	bra.w	c_14e1a
c_14e14:
	jsr	(c_14120-code).l
c_14e1a:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$ef,-$7fe2(a6)
	seq	d1
	cmpi.l	#$f9,-$7fe2(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1504e
	move.l	#$403,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	cmpi.l	#$81,-$7e2a(a6)
	bne.w	c_14e9e
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_14e9e:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_14eea
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d0
	move.l	#$402,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
c_14eea:
	cmpi.l	#$83,-$7e2a(a6)
	bne.w	c_14f1a
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	jsr	(c_19da6-code).l
c_14f1a:
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_14f44
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
c_14f44:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_14f5a
	jsr	(c_1415a-code).l
	bra.w	c_14f60
c_14f5a:
	jsr	(c_14120-code).l
c_14f60:
	move.l	-$7dc6(a6),d0
	move.l	#$400,d1
	not.l	d1
	and.l	d0,d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_1502a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	jsr	(c_199de-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_1502a:
	move.l	#$11a,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$403,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_1504e:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_15194
	move.l	-$7fc2(a6),-$7d5e(a6)
c_15060:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d5e(a6),d1
	cmp.l	-$7dca(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d5e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_150a0
	addq.l	#1,-$7d5e(a6)
	bra.w	c_15060
c_150a0:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_150be
	move.l	-$7dca(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d5e(a6)
	jsr	(c_19d06-code).l
c_150be:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	jsr	(c_14120-code).l
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	jsr	(c_1415a-code).l
	move.l	-$7d5a(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	jsr	(c_195aa-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	jsr	(c_19652-code).l
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_1518e
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
c_1518e:
	rts
	bra.w	c_1533a
c_15194:
	move.l	-$7fc2(a6),-$7d5e(a6)
c_1519a:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d5e(a6),d1
	cmp.l	-$7dca(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d5e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_151da
	addq.l	#1,-$7d5e(a6)
	bra.w	c_1519a
c_151da:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_151f8
	move.l	-$7dca(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d5e(a6)
	jsr	(c_19d06-code).l
c_151f8:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	jsr	(c_14120-code).l
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	cmpi.l	#$81,-$7e2a(a6)
	bne.w	c_15258
	jsr	(c_195aa-code).l
c_15258:
	cmpi.l	#$83,-$7e2a(a6)
	bne.w	c_1529a
	jsr	(c_19652-code).l
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1529a:
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_1531c
	jsr	(c_19652-code).l
	move.l	#$8,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	jsr	(c_194c2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_1531c:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_15338
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
c_15338:
	rts
c_1533a:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d5e(a6)
	tst.l	-$7d5e(a6)
	bne.w	c_15360
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_15366
c_15360:
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
c_15366:
	jsr	(c_19838-code).l
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	tst.l	-$7d5e(a6)
	bne.w	c_15392
	move.l	#$28,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_15392:
	moveq	#1,d0
	cmp.l	-$7d5e(a6),d0
	bne.w	c_153aa
	move.l	#$27,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_153aa:
	moveq	#1,d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_153c2
	move.l	#$26,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_153c2:
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_153d0:
	move.l	#$13,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$13,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	#$71,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$13,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN87:
	move.l	#$403,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	#$403,-(sp)
	tst.l	-$7fe2(a6)
	slt	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	tst.l	-$7fe2(a6)
	bge.w	c_154b8
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_154b8:
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d0
	move.l	#$403,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	#$72,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$403,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN88:
	move.l	#$1f,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#12,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	move.l	-$7fb2(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$73,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1f,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN89:
	move.l	#$1f,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	jsr	(c_1415a-code).l
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#16,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#28,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	move.l	#$73,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$1f,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN8A:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$ef,-$7fe2(a6)
	bne.w	c_156f6
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d1
	subq.l	#1,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	a2,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	jsr	(c_199d0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	rts
c_156f6:
	cmpi.l	#$f9,-$7fe2(a6)
	bne.w	c_157a4
	move.l	#$500,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$500,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7e0e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_1575a
	addq.l	#4,-$7fe2(a6)
	bra.w	c_15772
c_1575a:
	move.l	-$7e0e(a6),d0
	moveq	#7,d1
	and.l	d0,d1
	move.l	-$7f22(a6),d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#4,d0
	move.l	d0,-$7fe2(a6)
c_15772:
	jsr	(c_199d0-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$500,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_157a4:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	add.l	d0,-$7fe2(a6)
	moveq	#2,d0
	move.l	-$7dc6(a6),d1
	lsr.l	d0,d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-$7dc2(a6)
	moveq	#1,d0
	cmp.l	-$7dc2(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	add.l	d0,-$7dc2(a6)
	move.l	-$7dc2(a6),d0
	cmp.l	-$7fe2(a6),d0
	seq	d0
	moveq	#2,d1
	cmp.l	-$7dca(a6),d1
	sgt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dc2(a6),d0
	cmp.l	-$7fe2(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	add.l	d0,d0
	addq.l	#2,d0
	move.l	d0,-$7d5e(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	and.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_192c6-code).l
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	rts

FUN8C:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$ef,-$7fe2(a6)
	seq	d1
	cmpi.l	#$f9,-$7fe2(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_15942
	move.l	#$401,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	jsr	(c_19da6-code).l
	move.l	#$b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$401,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_15942:
	cmpi.l	#$81,-$7fe2(a6)
	seq	d1
	cmpi.l	#$82,-$7fe2(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_15a3e
	jsr	(c_14120-code).l
	movea.l	-$7c2e(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
	cmpi.l	#$ef,-$7fe2(a6)
	seq	d1
	cmpi.l	#$f9,-$7fe2(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_15a3e
	subq.l	#1,-$7dd2(a6)
	move.l	#$401,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_170e4-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	jsr	(c_1415a-code).l
	move.l	-$7dc6(a6),d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	#$400,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0fccc-code).l
	addq.l	#4,sp
	move.l	#$b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$401,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_15a3e:
	move.l	#$103,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$103,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	moveq	#1,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_15a9e
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	jsr	(c_199ec-code).l
	bra.w	c_15ab8
c_15a9e:
	jsr	(c_199d0-code).l
	jsr	(c_192fa-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
c_15ab8:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
	move.l	#$103,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts

FUN8D:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_15b8a
	jsr	(c_13324-code).l
	jsr	(c_14120-code).l
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),d1
	move.l	-$7d5e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	cmpi.l	#$8d,-$7e2a(a6)
	bne.w	c_15b70
	move.l	#$2,-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	bra.w	c_15b7e
c_15b70:
	move.l	#$2,-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
c_15b7e:
	jsr	(c_19d18-code).l
	jsr	(c_1338c-code).l
c_15b8a:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_15cfe
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_15ba8
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_15bae
c_15ba8:
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
c_15bae:
	jsr	(c_19838-code).l
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7fe2(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#44,d2
	move.l	-$7fe2(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	tst.l	-$7dce(a6)
	bge.w	c_15c30
	move.l	#$4e,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7e0e(a6)
c_15c30:
	tst.l	-$7dce(a6)
	bne.w	c_15c4c
	move.l	#$34,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#6,d0
	move.l	d0,-$7e0e(a6)
c_15c4c:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_15c6a
	move.l	#$33,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7e0e(a6)
c_15c6a:
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	cmpi.l	#$8d,-$7e2a(a6)
	bne.w	c_15cbe
	moveq	#2,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_15ca2
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	bra.w	c_15cba
c_15ca2:
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_141f4-code).l
c_15cba:
	bra.w	c_15cf6
c_15cbe:
	moveq	#2,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_15cde
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1ab4e-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	bra.w	c_15cf6
c_15cde:
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1ab22-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_141f4-code).l
c_15cf6:
	jsr	(c_1988e-code).l
	rts
c_15cfe:
	rts
c_15d00:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$006a		; sub.l	#$6a,d0
	tst.l	d0
	bpl.s	c_15d2a
	neg.l	d0
c_15d2a:
	subq.l	#2,d0
	bge.w	c_15ec8
	move.l	#$707,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	tst.l	-$7dca(a6)
	bne.w	c_15d50
	moveq	#1,d0
	move.l	d0,-$7d5e(a6)
	bra.w	c_15d56
c_15d50:
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
c_15d56:
	move.l	#$a000,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$28,-(sp)
	move.l	-$7f1a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$f1ff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$41f8,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	#$10,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_1948e-code).l
	addq.l	#4,sp
	move.l	#$c,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1aa00-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f22(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_192c6-code).l
	move.l	-$7dca(a6),-(sp)
	move.l	#$4,-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	move.l	#$707,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_15ec8:
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7fe2(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7fa2(a6),-$7d5e(a6)
c_15f02:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_15f20
	addq.l	#1,-$7d5e(a6)
	bra.w	c_15f02
c_15f20:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d5e(a6),d0
	bge.w	c_15f4c
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18d06-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	bra.w	c_15f68
c_15f4c:
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	jsr	(c_19d18-code).l
c_15f68:
	rts

FUN90:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#5,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_15fdc
	jsr	(c_0fbe2-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$24,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_15fdc:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_15ff0
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_15ff6
c_15ff0:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_15ff6:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7e2a(a6),d5
	addq.l	#1,d5
	subq.l	#1,d5
	bne.s	c_16012
	jmp	(FUN100-code).l
c_16012:
	subq.l	#1,d5
	bne.s	c_1601c
	jmp	(FUN101-code).l
c_1601c:
	subq.l	#1,d5
	bne.s	c_16026
	jmp	(FUN102-code).l
c_16026:
	subq.l	#1,d5
	bne.s	c_16030
	jmp	(FUN103-code).l
c_16030:
	subq.l	#1,d5
	bne.s	c_1603a
	jmp	(c_1616e-code).l
c_1603a:
	subq.l	#1,d5
	bne.s	c_16044
	jmp	(FUN105-code).l
c_16044:
	subq.l	#1,d5
	bne.s	c_1604e
	jmp	(FUN105-code).l
c_1604e:
	subq.l	#1,d5
	bne.s	c_16058
	jmp	(FUN107-code).l
c_16058:
	subq.l	#1,d5
	bne.s	c_16062
	jmp	(c_161bc-code).l
c_16062:
	subq.l	#1,d5
	bne.s	c_1606c
	jmp	(FUN109-code).l
c_1606c:
	subq.l	#1,d5
	bne.s	c_16076
	jmp	(FUN10A-code).l
c_16076:
	subq.l	#1,d5
	bne.s	c_16080
	jmp	(FUN10B-code).l
c_16080:
	subq.l	#1,d5
	bne.s	c_1608a
	jmp	(FUN10C-code).l
c_1608a:
	subq.l	#1,d5
	bne.s	c_16094
	jmp	(FUN10D-code).l
c_16094:
	subq.l	#1,d5
	bne.s	c_1609e
	jmp	(FUN10E-code).l
c_1609e:
	subq.l	#1,d5
	bne.s	c_160a8
	jmp	(FUN10F-code).l
c_160a8:
	subq.l	#1,d5
	bne.s	c_160b2
	jmp	(FUN110-code).l
c_160b2:
	subq.l	#1,d5
	bne.s	c_160bc
	jmp	(FUN111-code).l
c_160bc:
	subq.l	#1,d5
	bne.s	c_160c6
	jmp	(FUN112-code).l
c_160c6:
	subq.l	#1,d5
	bne.s	c_160d0
	jmp	(FUN113-code).l
c_160d0:
	subq.l	#1,d5
	bne.s	c_160da
	jmp	(FUN114-code).l
c_160da:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,$09,'* Bad extended formula token'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21

FUN100:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0096		; add.l	#$96,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN101:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0098		; add.l	#$98,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN102:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009a		; add.l	#$9a,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN103:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009c		; add.l	#$9c,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l
c_1616e:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN105:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009e		; add.l	#$9e,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN107:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a0		; add.l	#$a0,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l
c_161bc:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN109:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a4		; add.l	#$a4,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10A:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a6		; add.l	#$a6,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10B:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a8		; add.l	#$a8,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10C:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00aa		; add.l	#$aa,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10D:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ac		; add.l	#$ac,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10E:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ae		; add.l	#$ae,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN10F:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b0		; add.l	#$b0,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN110:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b2		; add.l	#$b2,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN111:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b4		; add.l	#$b4,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN112:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b6		; add.l	#$b6,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN113:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b8		; add.l	#$b8,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l

FUN114:
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ba		; add.l	#$ba,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jmp	(c_1630e-code).l
c_1630e:
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts

FUNA0:
	jsr	(c_1984e-code).l
	jsr	(c_14120-code).l
	jsr	(c_0fc9e-code).l
	move.l	-$7dc6(a6),d0
	moveq	#3,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	move.l	#$74,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts
c_16368:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_1637c
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_16382
c_1637c:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_16382:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0078		; add.l	#$78,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_163b0:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_163c4
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_163ca
c_163c4:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_163ca:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007a		; add.l	#$7a,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_163f8:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_1640c
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_16412
c_1640c:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_16412:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007e		; add.l	#$7e,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_16440:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_16454
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1645a
c_16454:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_1645a:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0082		; add.l	#$82,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_16488:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1649a
	jsr	(c_0fbe2-code).l
	rts
c_1649a:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_164ae
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_164b4
c_164ae:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_164b4:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	moveq	#44,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_164de:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_164f2
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_164f8
c_164f2:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_164f8:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0084		; add.l	#$84,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_16526:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_1653a
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_16540
c_1653a:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_16540:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0086		; add.l	#$86,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts
c_1656e:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_16582
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_16588
c_16582:
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
c_16588:
	jsr	(c_19838-code).l
	jsr	(c_0fc72-code).l
	jsr	(c_14120-code).l
	move.l	-$7dc6(a6),d0
	move.l	-$7fe2(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#19,d2
	move.l	-$7fe2(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007c		; add.l	#$7c,d0
	move.l	d0,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
	rts

FUNAB:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	rts

FUNAC:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0fc12-code).l
	lea	$c(sp),sp
	rts
c_1661c:
	jsr	(c_0fbe2-code).l
	rts
c_16624:
	jsr	(c_0fbe2-code).l
	jsr	(c_192c6-code).l
	rts
c_16632:
	move.l	#$13,-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$13,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	move.l	#$89,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	move.l	#$13,-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
	rts
c_16678:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$8b,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNB5:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$8d,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNB6:
	jsr	(c_1984e-code).l
	jsr	(c_0fb68-code).l
	move.l	#$8f,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_14196-code).l
	jsr	(c_198a4-code).l
	rts

FUNB7:
	jsr	(c_13324-code).l
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_0fb2e-code).l
	addq.l	#8,sp
	jsr	(c_14120-code).l
	move.l	-$7d5a(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0fd3e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_191a6-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1ac4e-code).l
	addq.l	#8,sp
	jsr	(c_192d8-code).l
	jsr	(c_1338c-code).l
	rts
c_1676e:
	jsr	(c_0fc52-code).l
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_16798
	jsr	(c_19314-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	jsr	(c_1981e-code).l
c_16798:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_167d6
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_167d2
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$7fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
c_167d2:
	bra.w	c_16806
c_167d6:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_16806
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
c_16806:
	rts

FUNBA:
	movea.l	-$7c26(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	moveq	#1,d0
	cmp.l	-$7e0e(a6),d0
	bge.w	c_16884
	jsr	(c_0fbe2-code).l
	jsr	(c_19314-code).l
	move.l	#$8,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1a97c-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	bra.w	c_16934
c_16884:
	move.l	-$7e0e(a6),d0
	tst.l	d0
	beq.w	c_16898
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1689e
c_16898:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_1689e:
	jsr	(c_19838-code).l
	move.l	-$7fe2(a6),-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0fb9e-code).l
	addq.l	#8,sp
	jsr	(c_1932e-code).l
	move.l	#$8,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
	jsr	(c_19da6-code).l
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_168f2
	jsr	(c_192fa-code).l
	move.l	#$2,-(sp)
	jsr	(c_1aaca-code).l
	addq.l	#4,sp
	bra.w	c_16922
c_168f2:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1847c-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1aa46-code).l
	addq.l	#4,sp
c_16922:
	jsr	(c_19d82-code).l
	jsr	(c_14196-code).l
	jsr	(c_1988e-code).l
c_16934:
	rts
c_16936:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'* Uncompiled formula: $',$16
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_16974
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_16974:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
	rts
	bra.w	c_169b4
c_16990:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1699a:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_16990(pc)
c_169b4:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dd2(a6)
	cmpi.l	#$e0,-$7dd2(a6)
	sge	d0
	cmpi.l	#$ef,-$7dd2(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$e5,-$7dd2(a6)
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	rts
	bra.w	c_16a22
c_169fe:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_16a08:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_169fe(pc)
c_16a22:
	bra.w	c_16a34
c_16a26:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,-$7e46(a6)
	move.l	(sp)+,-$7dc2(a6)
	rts
c_16a34:
	move.l	-$7dc2(a6),-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_16a26(pc)
	move.l	-$7e46(a6),d5
	movea.l	d5,a0
	moveq	#0,d5
	move.b	(a0),d5
	dc.w	$9abc,$0000,$00df		; sub.l	#$df,d5
	subq.l	#1,d5
	bne.s	c_16a80
	jmp	(c_16cc0-code).l
c_16a80:
	subq.l	#1,d5
	bne.s	c_16a8a
	jmp	(c_16b3a-code).l
c_16a8a:
	subq.l	#1,d5
	bne.s	c_16a94
	jmp	(c_16b64-code).l
c_16a94:
	subq.l	#1,d5
	bne.s	c_16a9e
	jmp	(c_16ba8-code).l
c_16a9e:
	subq.l	#1,d5
	bne.s	c_16aa8
	jmp	(c_16c32-code).l
c_16aa8:
	subq.l	#1,d5
	bne.s	c_16ab2
	jmp	(c_16b0c-code).l
c_16ab2:
	subq.l	#1,d5
	bne.s	c_16abc
	jmp	(c_16cc0-code).l
c_16abc:
	subq.l	#1,d5
	bne.s	c_16ac6
	jmp	(c_16b3a-code).l
c_16ac6:
	subq.l	#1,d5
	bne.s	c_16ad0
	jmp	(c_16b64-code).l
c_16ad0:
	subq.l	#1,d5
	bne.s	c_16ada
	jmp	(c_16cc0-code).l
c_16ada:
	subq.l	#1,d5
	bne.s	c_16ae4
	jmp	(c_16b3a-code).l
c_16ae4:
	subq.l	#1,d5
	bne.s	c_16aee
	jmp	(c_16b64-code).l
c_16aee:
	subq.l	#1,d5
	bne.s	c_16af8
	jmp	(c_16cc0-code).l
c_16af8:
	subq.l	#1,d5
	bne.s	c_16b02
	jmp	(c_16b3a-code).l
c_16b02:
	subq.l	#1,d5
	bne.s	c_16b0c
	jmp	(c_16b64-code).l
c_16b0c:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'* Unknown constant'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_16b3a:
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	move.l	d0,-$7dc2(a6)
	jmp	(c_16cd0-code).l
c_16b64:
	move.l	-$7e46(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_16b84
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7dc2(a6)
	bra.w	c_16ba2
c_16b84:
	move.l	-$7e46(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_16ba2:
	jmp	(c_16cd0-code).l
c_16ba8:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	-$7e46(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_16c0a
c_16bd4:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_16c0a:
	cmp.l	a3,d0
	ble.w	c_16bd4
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	jmp	(c_16cd0-code).l
c_16c32:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	-$7e46(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_16c98
c_16c62:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_16c98:
	cmp.l	a3,d0
	ble.w	c_16c62
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	jmp	(c_16cd0-code).l
c_16cc0:
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dc2(a6)
c_16cd0:
	move.l	-$7dc2(a6),d0
	rts
	bra.w	c_16cfe
c_16cda:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_16ce4:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_16cda(pc)
c_16cfe:
	bra.w	c_16d16
c_16d02:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,-$7e46(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	rts
c_16d16:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_16d02(pc)
	move.l	-$7e46(a6),d5
	movea.l	d5,a0
	moveq	#0,d5
	move.b	(a0),d5
	dc.w	$9abc,$0000,$00df		; sub.l	#$df,d5
	subq.l	#1,d5
	bne.s	c_16d68
	jmp	(c_16fd2-code).l
c_16d68:
	subq.l	#1,d5
	bne.s	c_16d72
	jmp	(c_16e22-code).l
c_16d72:
	subq.l	#1,d5
	bne.s	c_16d7c
	jmp	(c_16e58-code).l
c_16d7c:
	subq.l	#1,d5
	bne.s	c_16d86
	jmp	(c_16eb4-code).l
c_16d86:
	subq.l	#1,d5
	bne.s	c_16d90
	jmp	(c_16f42-code).l
c_16d90:
	subq.l	#1,d5
	bne.s	c_16d9a
	jmp	(c_16df4-code).l
c_16d9a:
	subq.l	#1,d5
	bne.s	c_16da4
	jmp	(c_16fd2-code).l
c_16da4:
	subq.l	#1,d5
	bne.s	c_16dae
	jmp	(c_16e22-code).l
c_16dae:
	subq.l	#1,d5
	bne.s	c_16db8
	jmp	(c_16e58-code).l
c_16db8:
	subq.l	#1,d5
	bne.s	c_16dc2
	jmp	(c_16fd2-code).l
c_16dc2:
	subq.l	#1,d5
	bne.s	c_16dcc
	jmp	(c_16e22-code).l
c_16dcc:
	subq.l	#1,d5
	bne.s	c_16dd6
	jmp	(c_16e58-code).l
c_16dd6:
	subq.l	#1,d5
	bne.s	c_16de0
	jmp	(c_16fd2-code).l
c_16de0:
	subq.l	#1,d5
	bne.s	c_16dea
	jmp	(c_16e22-code).l
c_16dea:
	subq.l	#1,d5
	bne.s	c_16df4
	jmp	(c_16e58-code).l
c_16df4:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'* Unknown constant'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_16e22:
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	jmp	(c_16fee-code).l
c_16e58:
	move.l	-$7e46(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_16e84
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	bra.w	c_16eae
c_16e84:
	move.l	-$7e46(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
c_16eae:
	jmp	(c_16fee-code).l
c_16eb4:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	-$7e46(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_16f16
c_16ee0:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_16f16:
	cmp.l	a3,d0
	ble.w	c_16ee0
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	jmp	(c_16fee-code).l
c_16f42:
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	-$7e46(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_16fa8
c_16f72:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_16fa8:
	cmp.l	a3,d0
	ble.w	c_16f72
	movea.l	(sp)+,a3
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	jmp	(c_16fee-code).l
c_16fd2:
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
c_16fee:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	rts
	bra.w	c_17022
c_16ffe:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_17008:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_16ffe(pc)
c_17022:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	seq	d0
	ext.w	d0
	ext.l	d0
	rts
	bra.w	c_1706e
c_1704a:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_17054:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1704a(pc)
c_1706e:
	bra.w	c_17078
c_17072:
	move.l	(sp)+,-$7e46(a6)
	rts
c_17078:
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_17072(pc)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	rts
c_170c6:
	move.l	(sp)+,-$7dc6(a6)
	lea	$1c(sp),a1
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7dd2(a6)
	rts
c_170e4:
	lea	$4(sp),a1
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_170c6(pc)
	bra.w	c_1712a
c_17110:
	move.l	(sp)+,-$7d5a(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7dba(a6)
	move.l	(sp)+,-$7e1e(a6)
	move.l	(sp)+,-$7e0e(a6)
	rts
c_1712a:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	pea	c_17110(pc)
	movea.l	-$7c2e(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	move.l	-$7e0e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7e0e(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dba(a6)
	movea.l	-$7c1a(a6),a2
	moveq	#2,d1
	move.l	-$7e0e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	move.l	d0,-$7e0e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_171d4
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_171d4:
	tst.l	-$7dba(a6)
	bne.w	c_171ec
	move.l	-$7f0a(a6),-$7df6(a6)
	move.l	-$7e0e(a6),-$7eba(a6)
	bra.w	c_177be
c_171ec:
	moveq	#1,d0
	cmp.l	-$7dba(a6),d0
	bne.w	c_17400
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1699a-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_17400
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_16a08-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7e1e(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17256
	move.l	-$7dc2(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_17256:
	tst.l	-$7e1e(a6)
	bne.w	c_1726e
	move.l	-$7dc2(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_1726e:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_17284
	moveq	#2,d1
	move.l	-$7dc2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_17284:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_17298
	move.l	-$7dc2(a6),d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_17298:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_172ba
	move.l	-$7dc2(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d1
	move.l	-$7dc2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_172ba:
	moveq	#8,d0
	move.l	d0,-$7dca(a6)
c_172c0:
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_172de
	addq.l	#1,-$7dca(a6)
	bra.w	c_172c0
c_172de:
	moveq	#15,d0
	cmp.l	-$7dca(a6),d0
	bge.w	c_1730e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*1 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1730e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	moveq	#118,d1
	cmp.l	-$7dc2(a6),d1
	sle	d1
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1737a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7df6(a6)
	bra.w	c_17390
c_1737a:
	move.l	-$7dca(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f22(a6),d0
	move.l	d0,-$7df6(a6)
	move.l	-$7dc2(a6),-$7eba(a6)
c_17390:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_173fe
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
c_173a0:
	move.l	-$7dc6(a6),d0
	move.l	-$7eba(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_173be
	addq.l	#1,-$7eba(a6)
	bra.w	c_173a0
c_173be:
	moveq	#7,d0
	cmp.l	-$7eba(a6),d0
	bge.w	c_173ee
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*2 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_173ee:
	move.l	-$7eba(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
c_173fe:
	rts
c_17400:
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
c_17406:
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17424
	addq.l	#1,-$7dca(a6)
	bra.w	c_17406
c_17424:
	moveq	#7,d0
	cmp.l	-$7dca(a6),d0
	bge.w	c_1743e
	moveq	#1,d0
	move.l	d0,-$7d5a(a6)
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
	bra.w	c_17444
c_1743e:
	moveq	#0,d0
	move.l	d0,-$7d5a(a6)
c_17444:
	moveq	#1,d0
	cmp.l	-$7dba(a6),d0
	bne.w	c_17462
	move.l	#$400,d1
	move.l	-$7d5a(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_17472
c_17462:
	move.l	#$600,d1
	move.l	-$7d5a(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d5a(a6)
c_17472:
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_19868-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	moveq	#1,d0
	cmp.l	-$7dba(a6),d0
	bge.w	c_174b4
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
c_174b4:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7dba(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1754c
c_174cc:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_174d6:
	movea.l	-$7c32(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c32(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fe2(a6),d0
	cmp.l	d1,d0
	bge.w	c_17508
	subq.l	#1,-$7dbe(a6)
	bra.w	c_174d6
c_17508:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	move.l	-$7dca(a6),d3
	moveq	#1,d0
	lsl.l	d3,d0
	not.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_0fd02-code).l
	addq.l	#4,sp
	move.l	-$7dba(a6),d0
	subq.l	#1,d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_17542
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
c_17542:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1754c:
	cmp.l	a3,d0
	ble.w	c_174cc
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7dba(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_175b0
c_1756c:
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	jsr	(c_183c2-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_175b0:
	cmp.l	a3,d0
	ble.w	c_1756c
	movea.l	(sp)+,a3
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_175e4
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_175e4:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_17610
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_17610:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_1763c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_1763c:
	tst.l	-$7e1e(a6)
	bne.w	c_17666
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_17666:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_17692
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
c_17692:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1771e
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
c_176a2:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	or.l	d0,d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	-$7eba(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_176d0
	addq.l	#1,-$7eba(a6)
	bra.w	c_176a2
c_176d0:
	moveq	#7,d0
	cmp.l	-$7eba(a6),d0
	bge.w	c_1770c
	jsr	(c_197d8-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_17fee-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-$7eba(a6)
	bra.w	c_1771e
c_1770c:
	move.l	-$7eba(a6),-(sp)
	jsr	(c_19ce4-code).l
	addq.l	#4,sp
	jsr	(c_197d8-code).l
c_1771e:
	move.l	-$7dc6(a6),d0
	move.l	-$7f9a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_177ac
	move.l	-$7fa2(a6),-$7df6(a6)
c_1773a:
	move.l	-$7dc6(a6),d0
	move.l	-$7df6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17758
	addq.l	#1,-$7df6(a6)
	bra.w	c_1773a
c_17758:
	moveq	#10,d0
	cmp.l	-$7df6(a6),d0
	bge.w	c_17788
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*3 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_17788:
	move.l	-$7df6(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7df6(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7df6(a6)
	bra.w	c_177b2
c_177ac:
	move.l	-$7f7a(a6),-$7df6(a6)
c_177b2:
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_198be-code).l
	addq.l	#4,sp
c_177be:
	rts
	bra.w	c_177e8
c_177c4:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_177ce:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_177c4(pc)
c_177e8:
	bra.w	c_17806
c_177ec:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7fe2(a6)
	lea	-$7c72(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_17806:
	move.l	-$7fe2(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d1
	lea	-$7c78(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	-$7e9e(a6),d0
	subq.l	#2,d0
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#24,d1
	move.l	-$7e9e(a6),d0
	lsr.l	d1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_177ec(pc)
	move.l	$6c(a5),$68(a5)
	moveq	#8,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_178a2
	move.l	-$7e9e(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e9e(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	jsr	$1420(a5)			; STR$
	moveq	#2,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_17896
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_17896
	clr.w	d1
c_17896:
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	c_17bd4
c_178a2:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_178bc
	subq.l	#1,-$7fe2(a6)
	bra.w	c_178a2
c_178bc:
	move.l	-$7fe2(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1790c
c_178d6:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1790c:
	cmp.l	a3,d0
	ble.w	c_178d6
	movea.l	(sp)+,a3
	cmpi.l	#$ff,-$7e86(a6)
	bne.w	c_17944
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'$'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17944:
	tst.l	-$7e86(a6)
	bne.w	c_17970
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17970:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1799e
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'!'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1799e:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_179ce
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%L',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_179ce:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_179fe
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%W',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_179fe:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_17a2e
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%B',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17a2e:
	moveq	#5,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_17a5e
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%F',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17a5e:
	move.l	-$7e9e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_17aca
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'(?',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	d2,-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,',?',$f2
	move.l	-$7e9e(a6),d2
	subq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	subq.l	#1,d2
	jsr	$144c(a5)			; a string times a count
	move.l	(sp)+,d2
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,')'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17aca:
	moveq	#6,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_17afc
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'PROC '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17afc:
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_17b2a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17b2a:
	moveq	#2,d1
	moveq	#1,d0
	lea	-$7c78(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_17b78
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'FN '
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c78(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_17bbe
c_17b78:
	moveq	#6,d1
	cmp.l	-$7e86(a6),d1
	sgt	d1
	cmpi.l	#$ff,-$7e86(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17bbe
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'DIM ',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17bbe:
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
c_17bd4:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_17c88
	tst.l	-$7e4a(a6)
	bne.w	c_17c0a
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	lea	-$7c72(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e52(a6),-$7e4a(a6)
	bra.w	c_17c88
c_17c0a:
	moveq	#1,d1
	move.l	-$7e52(a6),d0
	sub.l	-$7e4a(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7da6(a6)
	move.l	-$7e52(a6),-$7e4a(a6)
c_17c20:
	cmpi.l	#$ff,-$7da6(a6)
	ble.w	c_17c5c
	lea	-$7c72(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c72(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	subi.l	#$ff,-$7da6(a6)
	bra.w	c_17c20
c_17c5c:
	lea	-$7c72(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7da6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c72(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_17c88:
	rts
c_17c8a:
	move.l	(sp)+,-$7da2(a6)
	rts
c_17c90:
	lea	$4(sp),a1
	lea	-$7da2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17c8a(pc)
	bra.w	c_17cae
c_17ca4:
	move.l	(sp)+,-$7fd2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_17cae:
	move.l	-$7da2(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7fd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_17ca4(pc)
	tst.l	-$7da2(a6)
	bne.w	c_17cd8
	rts
c_17cd8:
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17cfa
	moveq	#8,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	moveq	#8,d0
	move.l	d0,-$7fd2(a6)
c_17cfa:
	move.l	-$7fe6(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17d18
	moveq	#4,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#4,-$7fd2(a6)
c_17d18:
	move.l	-$7fe6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17d36
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#2,-$7fd2(a6)
c_17d36:
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17d54
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#1,-$7fd2(a6)
c_17d54:
	moveq	#1,d0
	cmp.l	-$7fe6(a6),d0
	bne.w	c_17d70
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fd2(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_17d70:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7da2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	rts
c_17d92:
	move.l	(sp)+,-$7da2(a6)
	rts
c_17d98:
	lea	$4(sp),a1
	lea	-$7da2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17d92(pc)
	bra.w	c_17db6
c_17dac:
	move.l	(sp)+,-$7fd2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_17db6:
	move.l	-$7da2(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7fd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_17dac(pc)
	tst.l	-$7da2(a6)
	bne.w	c_17de0
	rts
c_17de0:
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17e02
	moveq	#8,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	moveq	#8,d0
	move.l	d0,-$7fd2(a6)
c_17e02:
	move.l	-$7fe6(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17e20
	moveq	#4,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#4,-$7fd2(a6)
c_17e20:
	move.l	-$7fe6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17e3e
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#2,-$7fd2(a6)
c_17e3e:
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_17e5c
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#1,-$7fd2(a6)
c_17e5c:
	moveq	#1,d0
	cmp.l	-$7fe6(a6),d0
	bne.w	c_17e74
	move.l	-$7fd2(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	rts
c_17e74:
	move.l	-$7da2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18f2e-code).l
	lea	$14(sp),sp
	rts
c_17e96:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_17ea4:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17e96(pc)
	bra.w	c_17ece
c_17ec8:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_17ece:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_17ec8(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4600		; add.l	#$4600,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_17f00:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_17f0e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17f00(pc)
	bra.w	c_17f38
c_17f32:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_17f38:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_17f32(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4400		; add.l	#$4400,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_17f6a:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_17f80:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17f6a(pc)
	moveq	#9,d0
	move.l	-$7d22(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e018		; add.l	#$e018,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_17fd8:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_17fee:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_17fd8(pc)
	moveq	#9,d0
	move.l	-$7d22(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e118		; add.l	#$e118,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18046:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1805c:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18046(pc)
	move.l	-$7d9a(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9e(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_180d8
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e028		; add.l	#$e028,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_180d8:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d9a(a6),d1
	seq	d1
	move.l	-$7d9e(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7d22(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7d22(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1813e
	moveq	#9,d0
	move.l	-$7d22(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e008		; add.l	#$e008,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1813e:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18154:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1813e(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7d9a(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9e(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_181d6
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e128		; add.l	#$e128,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_181d6:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d9a(a6),d1
	seq	d1
	move.l	-$7d9e(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7d22(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7d22(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1823c
	moveq	#9,d0
	move.l	-$7d22(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e108		; add.l	#$e108,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1823c:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d9a(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9e(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7d22(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	move.l	-$7eca(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1829a
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$e3c0		; add.l	#$e3c0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
	jmp	(EXTENDED-code).l
c_1829a:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_182a4:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1829a(pc)
	move.l	-$7d9e(a6),d0
	cmp.l	-$7d9a(a6),d0
	bge.w	c_182d6
	lea	-$7d9a(a6),a1
	lea	-$7d9e(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
c_182d6:
	moveq	#3,d0
	move.l	-$7d9a(a6),d1
	move.l	-$7d9e(a6),d2
	eor.l	d1,d2
	moveq	#8,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9a(a6),d3
	moveq	#7,d0
	and.l	d3,d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$c140		; add.l	#$c140,d0
	add.l	-$7d9e(a6),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1830c:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18312:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1830c(pc)
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18338:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18346:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18338(pc)
	bra.w	c_18370
c_1836a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18370:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1836a(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_18396
	move.l	-$7f26(a6),-$7d9e(a6)
c_18396:
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4200		; add.l	#$4200,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_183b4:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_183c2:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_183b4(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_183f4
	move.l	-$7f46(a6),-$7d9a(a6)
c_183f4:
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$c0c0		; add.l	#$c0c0,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18416:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18424:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18416(pc)
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$81c0		; add.l	#$81c0,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18466:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1847c:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18466(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_184be
	move.l	-$7f46(a6),-$7d9a(a6)
c_184be:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_184f6
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$c000		; add.l	#$c000,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_184f6:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1852e
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$c100		; add.l	#$c100,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1852e:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18558
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0200		; add.l	#$200,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18558:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1856e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18558(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_185b0
	move.l	-$7f46(a6),-$7d9a(a6)
c_185b0:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_185e8
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$8000		; add.l	#$8000,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_185e8:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_18620
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$8100		; add.l	#$8100,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18620:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18636:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18620(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18678
	move.l	-$7f46(a6),-$7d9a(a6)
c_18678:
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b100		; add.l	#$b100,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_186a0:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_186b6:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_186a0(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_186fe
	move.l	-$7f46(a6),-$7d9a(a6)
c_186fe:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_187be
	tst.l	-$7d22(a6)
	bge.w	c_18722
	move.l	-$7d22(a6),d0
	neg.l	d0
	move.l	d0,-$7d22(a6)
	jmp	(c_18a2c-code).l
c_18722:
	tst.l	-$7d22(a6)
	bne.w	c_1872c
	rts
c_1872c:
	moveq	#9,d0
	cmp.l	-$7d22(a6),d0
	ble.w	c_18766
	moveq	#9,d1
	move.l	-$7d22(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5000		; add.l	#$5000,d0
	add.l	-$7ea2(a6),d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
	jmp	(EXTENDED-code).l
c_18766:
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	move.l	-$7d9e(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f86(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d22(a6),d0
	ext.l	d0
	cmp.l	-$7d22(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_187be
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f22(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_187be:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_187f6
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$d000		; add.l	#$d000,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_187f6:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1883a
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$d0c0		; add.l	#$d0c0,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1883a:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_18872
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$d100		; add.l	#$d100,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18872:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1889c
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0600		; add.l	#$600,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1889c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_188b2:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1889c(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_188fa
	move.l	-$7f46(a6),-$7d9a(a6)
c_188fa:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_18932
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b000		; add.l	#$b000,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18932:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_18976
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$b0c0		; add.l	#$b0c0,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18976:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_189a0
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0c00		; add.l	#$c00,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_189a0:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_189b6:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_189a0(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_189fe
	move.l	-$7f46(a6),-$7d9a(a6)
c_189fe:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18ac2
	tst.l	-$7d22(a6)
	bge.w	c_18a22
	move.l	-$7d22(a6),d0
	neg.l	d0
	move.l	d0,-$7d22(a6)
	jmp	(c_1872c-code).l
c_18a22:
	tst.l	-$7d22(a6)
	bne.w	c_18a2c
	rts
c_18a2c:
	moveq	#9,d0
	cmp.l	-$7d22(a6),d0
	ble.w	c_18a66
	moveq	#9,d1
	move.l	-$7d22(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5100		; add.l	#$5100,d0
	add.l	-$7ea2(a6),d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
	jmp	(EXTENDED-code).l
c_18a66:
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	move.l	-$7d9e(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f86(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d22(a6),d0
	ext.l	d0
	cmp.l	-$7d22(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_18ac2
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	neg.l	d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f22(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_18ac2:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_18ad4
	move.l	-$7f46(a6),-$7d9e(a6)
c_18ad4:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_18b0c
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$9000		; add.l	#$9000,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18b0c:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_18b50
	moveq	#9,d0
	move.l	-$7d9e(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$90c0		; add.l	#$90c0,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18b50:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_18b88
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$9100		; add.l	#$9100,d0
	add.l	d1,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18b88:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18bb2
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18bb2:
	move.l	-$7d9a(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f46(a6),d1
	seq	d1
	move.l	-$7d9e(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f46(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_18c08
	move.l	-$7d9a(a6),d1
	sub.l	-$7f62(a6),d1
	moveq	#9,d0
	move.l	-$7d9e(a6),d2
	sub.l	-$7f62(a6),d2
	lsl.l	d0,d2
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b108		; add.l	#$b108,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18c08:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*14 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_18c2e:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18c3c:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18c2e(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7d9a(a6),d1
	sub.l	-$7f82(a6),d1
	move.l	-$7d9e(a6),d0
	sub.l	-$7fa2(a6),d0
	cmp.l	d1,d0
	bne.w	c_18c7a
	rts
c_18c7a:
	move.l	-$7d9a(a6),d1
	sub.l	-$7f22(a6),d1
	move.l	-$7d9e(a6),d0
	sub.l	-$7fa2(a6),d0
	cmp.l	d1,d0
	bne.w	c_18cc4
	move.l	-$7d22(a6),d0
	tst.l	d0
	bpl.s	c_18c9a
	neg.l	d0
c_18c9a:
	moveq	#9,d1
	sub.l	d1,d0
	bgt.w	c_18cc4
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_18cc4:
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	sub.l	-$7fa2(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$41c0		; add.l	#$41c0,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18cf6
	jsr	(c_17bd4-code).l
c_18cf6:
	jmp	(EXTENDED-code).l
c_18cfc:
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18d06:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18cfc(pc)
	bra.w	c_18d28
c_18d22:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_18d28:
	moveq	#0,d0
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18d22(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18d62
	jsr	(c_17bd4-code).l
c_18d62:
	jmp	(EXTENDED-code).l
c_18d68:
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18d72:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18d68(pc)
	bra.w	c_18d94
c_18d8e:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_18d94:
	moveq	#0,d0
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18d8e(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$4ec0		; add.l	#$4ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18dce
	jsr	(c_17bd4-code).l
c_18dce:
	jmp	(EXTENDED-code).l
c_18dd4:
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_18dde:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18dd4(pc)
	bra.w	c_18e00
c_18dfa:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_18e00:
	moveq	#0,d0
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18dfa(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$4e80		; add.l	#$4e80,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18e3a
	jsr	(c_17bd4-code).l
c_18e3a:
	jmp	(EXTENDED-code).l
c_18e40:
	move.l	#$4afc,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18e50:
	move.l	#$4e75,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18e60:
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18e6e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18e60(pc)
	bra.w	c_18e98
c_18e92:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_18e98:
	moveq	#0,d0
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18e92(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18eb8
	move.l	-$7f46(a6),-$7d9a(a6)
c_18eb8:
	jsr	(c_1a8fa-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4a00		; add.l	#$4a00,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_18edc:
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18ee6:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18edc(pc)
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_18f18:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_18f2e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18f18(pc)
	bra.w	c_18f68
c_18f62:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_18f68:
	move.l	-$7fe6(a6),-(sp)
	pea	c_18f62(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_18f82
	move.l	-$7f46(a6),-$7d9a(a6)
c_18f82:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_18f94
	move.l	-$7f26(a6),-$7d9e(a6)
c_18f94:
	jsr	(c_1a8fa-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_19054
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f26(a6),d0
	bne.w	c_1900e
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
	moveq	#15,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe6(a6),d0
	bra.w	c_19000
c_18fd0:
	move.l	-$7d22(a6),d0
	move.l	-$7fe6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_18ff6
	moveq	#15,d2
	sub.l	-$7fe6(a6),d2
	lea	-$7d3e(a6),a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
c_18ff6:
	move.l	-$7fe6(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe6(a6)
c_19000:
	cmp.l	a3,d0
	ble.w	c_18fd0
	movea.l	(sp)+,a3
	move.l	-$7d3e(a6),-$7d22(a6)
c_1900e:
	move.l	-$7ea2(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_19020
	move.w	#$8000,d1
	moveq	#0,d0
c_19020:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4880		; add.l	#$4880,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	bra.w	c_19096
c_19054:
	move.l	-$7ea2(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_19066
	move.w	#$8000,d1
	moveq	#0,d0
c_19066:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4c80		; add.l	#$4c80,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9e(a6)
	move.l	-$7d3e(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_19096:
	jmp	(EXTENDED-code).l
c_1909c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_190ae:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1909c(pc)
	bra.w	c_190e0
c_190da:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_190e0:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_190da(pc)
	jsr	(c_1a8fa-code).l
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0180		; add.l	#$180,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_19118:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1912a:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19118(pc)
	bra.w	c_1915c
c_19156:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1915c:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_19156(pc)
	jsr	(c_1a8fa-code).l
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$01c0		; add.l	#$1c0,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_19194:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_191a6:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19194(pc)
	bra.w	c_191d8
c_191d2:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_191d8:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_191d2(pc)
	jsr	(c_1a8fa-code).l
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_19210:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_19222:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19210(pc)
	bra.w	c_19254
c_1924e:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_19254:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1924e(pc)
	jsr	(c_1a8fa-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_19290
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$0840		; add.l	#$840,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_19290:
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	add.l	-$7d9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_192b4:
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	rts
c_192c6:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	rts
c_192d8:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	rts
c_192fa:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	rts
c_19314:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	rts
c_1932e:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18e6e-code).l
	lea	$c(sp),sp
	rts
c_19348:
	move.l	-$7eba(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18d72-code).l
	addq.l	#8,sp
	rts
c_19360:
	move.l	#$0,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_18d72-code).l
	addq.l	#8,sp
	rts
c_19374:
	move.l	-$7e2e(a6),d0
	sub.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_18d06-code).l
	addq.l	#8,sp
	rts
c_1938c:
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7eba(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_193aa:
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ca86-code).l
	addq.l	#4,sp
	add.l	-$7eba(a6),d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	rts
c_193d8:
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_193f0:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_19408:
	jsr	(c_05806-code).l
	move.l	-$7e52(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1b02a-code).l
	addq.l	#8,sp
	jsr	(c_193f0-code).l
	rts
c_1942c:
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19d2a-code).l
	jsr	(c_193f0-code).l
	rts
c_19470:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	rts
c_19488:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1948e:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19488(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_194c2:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_194e6:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_194ec:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_194e6(pc)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ea2(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1951e:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_19524:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1951e(pc)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	move.l	-$7ea2(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_19554:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19570-code).l
	addq.l	#8,sp
	rts
c_19566:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	rts
c_19570:
	lea	$4(sp),a1
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19566(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_195aa:
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1aaf6-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a9a8-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1977c-code).l
	addq.l	#4,sp
	rts
c_19652:
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	rts
c_1967a:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_19680:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1967a(pc)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ea2(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	rts
c_196b0:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	rts
c_196d2:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	rts
c_196f4:
	move.l	(sp)+,-$7eba(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_196fe:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_196f4(pc)
	move.l	-$7d82(a6),d0
	tst.l	d0
	beq.w	c_19744
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ea2(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
	bra.w	c_19766
c_19744:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ea2(a6),-(sp)
	jsr	(c_188b2-code).l
	lea	$14(sp),sp
c_19766:
	rts
c_19768:
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1977c-code).l
	addq.l	#4,sp
	rts
c_19776:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1977c:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19776(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_18346-code).l
	lea	$c(sp),sp
	rts
c_197a6:
	move.l	-$7dca(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	rts
c_197b4:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1805c-code).l
	lea	$14(sp),sp
	rts
c_197d8:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_17f80-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1981e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_17f0e-code).l
	lea	$c(sp),sp
	rts
c_19838:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	rts
c_1984e:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	rts
c_19862:
	move.l	(sp)+,-$7d92(a6)
	rts
c_19868:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19862(pc)
	move.l	-$7dc6(a6),d1
	move.l	-$7d92(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17c90-code).l
	addq.l	#4,sp
	rts
c_1988e:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	rts
c_198a4:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	rts
c_198b8:
	move.l	(sp)+,-$7d92(a6)
	rts
c_198be:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_198b8(pc)
	move.l	-$7dc6(a6),d1
	move.l	-$7d92(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_17d98-code).l
	addq.l	#4,sp
	rts
c_198e4:
	move.l	(sp)+,-$7d92(a6)
	rts
c_198ea:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_198e4(pc)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1991c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1992e:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1991c(pc)
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19976:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_19988:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19976(pc)
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_199d0:
	move.l	-$7dca(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
	rts
c_199de:
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
	rts
c_199ec:
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
	rts
c_199fa:
	move.l	-$7fba(a6),-(sp)
	jsr	(c_19a0e-code).l
	addq.l	#4,sp
	rts
c_19a08:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19a0e:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19a08(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19a42:
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	rts
c_19a50:
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	rts
c_19a5e:
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	rts
c_19a6c:
	move.l	-$7f96(a6),-(sp)
	jsr	(c_19a80-code).l
	addq.l	#4,sp
	rts
c_19a7a:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19a80:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19a7a(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19ab4:
	move.l	-$7dca(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	rts
c_19ac2:
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19b10-code).l
	addq.l	#4,sp
	rts
c_19ad0:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19ad6:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19ad0(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19b0a:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19b10:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19b0a(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19b44:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19d18-code).l
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19b86:
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	jsr	(c_19a50-code).l
	move.l	-$7f42(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7f3e(a6),-(sp)
	jsr	(c_19cbc-code).l
	addq.l	#4,sp
	rts
c_19bc8:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f5a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19c08:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$6c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	move.l	#$6c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	#$68,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts
c_19c46:
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19c58:
	move.l	-$7f42(a6),-(sp)
	move.l	-$7f86(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19c6a:
	move.l	-$7f42(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19c7c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
	rts
c_19c92:
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19ca4:
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19cb6:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19cbc:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19cb6(pc)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19cde:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19ce4:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19cde(pc)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19d06:
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19d18:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19d2a:
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_19d46-code).l
	addq.l	#8,sp
	rts
c_19d3c:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_19d46:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19d3c(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19d82:
	move.l	#$ffffffff,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	rts
c_19d92:
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_19da6:
	move.l	#$1,-(sp)
	jsr	(c_19dbc-code).l
	addq.l	#4,sp
	rts
c_19db6:
	move.l	(sp)+,-$7d22(a6)
	rts
c_19dbc:
	lea	$4(sp),a1
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19db6(pc)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_19dde:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_19dfa-code).l
	addq.l	#8,sp
	rts
c_19df0:
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	rts
c_19dfa:
	lea	$4(sp),a1
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19df0(pc)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19e34:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	rts
c_19e42:
	lea	$4(sp),a1
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19e34(pc)
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19e82:
	move.l	#$68,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	#$6c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19ea6:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19ec8:
	move.l	#$6c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts
c_19ee8:
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1a16c-code).l
	lea	$10(sp),sp
	rts
c_19f06:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_19f10:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19f06(pc)
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19f4a:
	move.l	(sp)+,-$7d92(a6)
	rts
c_19f50:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19f4a(pc)
	move.l	-$7d92(a6),d0
	add.l	-$7d3e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19f88:
	move.l	(sp)+,-$7c9a(a6)
	move.l	(sp)+,-$7d92(a6)
	rts
c_19f92:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7c9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19f88(pc)
	move.l	-$7c9a(a6),d0
	add.l	-$7d3e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d92(a6),d0
	add.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_19fd6:
	move.l	(sp)+,-$7d92(a6)
	rts
c_19fdc:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19fd6(pc)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d92(a6),d0
	add.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a014:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a01a:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a014(pc)
	move.l	-$7d92(a6),d0
	add.l	-$7d3e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a052:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a058:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a052(pc)
	move.l	-$7d92(a6),d0
	add.l	-$7d3e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a090:
	move.l	(sp)+,-$7c9a(a6)
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a09a:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7c9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a090(pc)
	move.l	-$7c9a(a6),d0
	add.l	-$7d3e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d92(a6),d0
	add.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a0de:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a0e4:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a0de(pc)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d92(a6),d0
	add.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a11c:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a122:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a11c(pc)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d92(a6),d0
	add.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a15a:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1a16c:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a15a(pc)
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1a1e2-code).l
	lea	$14(sp),sp
	rts
c_1a1b4:
	move.l	-$7d52(a6),d0
	tst.l	d0
	beq.w	c_1a1ca
	jsr	(c_19e82-code).l
	moveq	#0,d0
	move.l	d0,-$7d52(a6)
c_1a1ca:
	rts
c_1a1cc:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1a1e2:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a1cc(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a224
	move.l	-$7f46(a6),-$7d9a(a6)
c_1a224:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1a236
	move.l	-$7f26(a6),-$7d9e(a6)
c_1a236:
	jsr	(c_1a8fa-code).l
	move.l	-$7d9e(a6),d1
	cmp.l	-$7d9a(a6),d1
	seq	d1
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d9a(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a25e
	rts
c_1a25e:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d9a(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9e(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a706
	moveq	#-128,d0
	cmp.l	-$7d22(a6),d0
	sle	d0
	cmpi.l	#$80,-$7d22(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d9e(a6),d0
	sge	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a2d2
	move.l	-$7d22(a6),d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9e(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1a2d2:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1a336
	move.l	-$7d22(a6),d1
	ext.l	d1
	cmp.l	-$7d22(a6),d1
	seq	d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a30a
	move.l	-$7eca(a6),-$7ea2(a6)
c_1a30a:
	tst.l	-$7d22(a6)
	bne.w	c_1a336
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1a336:
	move.l	-$7d9e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a706
	cmpi.l	#$ffffff00,-$7d22(a6)
	sge	d1
	cmpi.l	#$ffffff08,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a3c2
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$d0bc,$0000,$0101		; add.l	#$101,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1a3c2:
	cmpi.l	#$ffffff78,-$7d22(a6)
	sge	d1
	moveq	#-128,d0
	cmp.l	-$7d22(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a424
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	moveq	#-128,d0
	sub.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1a424:
	moveq	#127,d1
	cmp.l	-$7d22(a6),d1
	slt	d1
	cmpi.l	#$87,-$7d22(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a48a
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$007f		; add.l	#$7f,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$90bc,$0000,$007f		; sub.l	#$7f,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1a48a:
	cmpi.l	#$f8,-$7d22(a6)
	sge	d1
	cmpi.l	#$100,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a4ec
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$100,d0
	sub.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1a4ec:
	cmpi.l	#$ffffff00,-$7d22(a6)
	sge	d1
	cmpi.l	#$100,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d22(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a564
	moveq	#1,d1
	move.l	-$7d22(a6),d0
	lsr.l	d1,d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9e(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1a564:
	cmpi.l	#$ffff0000,-$7d22(a6)
	sge	d1
	cmpi.l	#$ffff0008,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a5cc
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$d0bc,$0001,$0001		; add.l	#$10001,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_186b6-code).l
	lea	$14(sp),sp
	rts
c_1a5cc:
	cmpi.l	#$fff8,-$7d22(a6)
	sge	d1
	cmpi.l	#$10000,-$7d22(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a62c
	moveq	#9,d1
	move.l	-$7d9e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	moveq	#1,d0
	swap	d0
	sub.l	-$7d22(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_189b6-code).l
	lea	$14(sp),sp
	rts
c_1a62c:
	move.l	-$7d22(a6),d0
	ext.l	d0
	tst.l	d0
	seq	d0
	move.l	-$7d22(a6),d1
	swap	d1
	ext.l	d1
	tst.l	d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d22(a6),d0
	swap	d0
	ext.l	d0
	dc.w	$90bc,$0000,$0080		; sub.l	#$80,d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a69a
	move.l	-$7d22(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9e(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	rts
c_1a69a:
	move.l	-$7d22(a6),d0
	ext.l	d0
	addq.l	#1,d0
	seq	d0
	move.l	-$7d22(a6),d1
	swap	d1
	ext.l	d1
	moveq	#-128,d2
	sub.l	d2,d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d22(a6),d0
	swap	d0
	ext.l	d0
	tst.l	d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a706
	move.l	-$7d22(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9e(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7d9e(a6),-(sp)
	jsr	(c_18312-code).l
	addq.l	#4,sp
	rts
c_1a706:
	moveq	#3,d0
	move.l	-$7d9e(a6),d2
	moveq	#56,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d0
	move.l	-$7d9e(a6),d3
	moveq	#7,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#6,d3
	move.l	-$7ea2(a6),d4
	dc.w	$d8bc,$0000,$0040		; add.l	#$40,d4
	moveq	#6,d5
	move.l	-$7ea2(a6),d0
	tst.l	d0
	beq.s	c_1a73c
	bpl.s	c_1a73a
	moveq	#-1,d0
	bra.s	c_1a73c
c_1a73a:
	moveq	#1,d0
c_1a73c:
	lsl.l	d5,d0
	eor.l	d4,d0
	lsl.l	d3,d0
	add.l	-$7d9a(a6),d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp

EXTENDED:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_1a770
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a770:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1a7b0
	moveq	#16,d0
	move.l	-$7d22(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7d22(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7d22(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a7b0:
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a7c8
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b170-code).l
	addq.l	#4,sp
c_1a7c8:
	move.l	-$7ee2(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a7e2
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a7e2:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a7fa
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a7fa:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a836
	moveq	#16,d0
	move.l	-$7d22(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7d22(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7d22(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a836:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1a86a
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	bne.w	c_1a85e
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b170-code).l
	addq.l	#4,sp
	bra.w	c_1a86a
c_1a85e:
	move.l	-$7d22(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a86a:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_1a886
	move.l	-$7d3e(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a886:
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1a8c6
	moveq	#16,d0
	move.l	-$7d3e(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7d3e(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7d3e(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a8c6:
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1a8de
	move.l	-$7d3e(a6),-(sp)
	jsr	(c_1b170-code).l
	addq.l	#4,sp
c_1a8de:
	move.l	-$7ee2(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1a8f8
	move.l	-$7d3e(a6),-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
c_1a8f8:
	rts
c_1a8fa:
	move.l	-$7d9a(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f06(a6),d1
	seq	d1
	tst.l	-$7d22(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a92a
	move.l	-$7d9a(a6),d0
	sub.l	-$7f22(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7d9a(a6)
c_1a92a:
	move.l	-$7d9e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f06(a6),d1
	seq	d1
	tst.l	-$7d3e(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1a95a
	move.l	-$7d9e(a6),d0
	sub.l	-$7f22(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7d9e(a6)
c_1a95a:
	rts
c_1a95c:
	move.l	#$6000,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e2e(a6)
	addq.l	#2,-$7e52(a6)
	rts
c_1a976:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a97c:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a976(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6000		; add.l	#$6000,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1a9a2:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a9a8:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a9a2(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6400		; add.l	#$6400,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1a9ce:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1a9d4:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a9ce(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6500		; add.l	#$6500,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1a9fa:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aa00:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a9fa(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6600		; add.l	#$6600,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1aa26:
	move.l	#$6700,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7e52(a6),-$7e2e(a6)
	addq.l	#2,-$7e52(a6)
	rts
c_1aa40:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aa46:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aa40(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6700		; add.l	#$6700,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1aa6c:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aa72:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aa6c(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6800		; add.l	#$6800,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1aa98:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aa9e:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aa98(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6900		; add.l	#$6900,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1aac4:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aaca:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aac4(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6a00		; add.l	#$6a00,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1aaf0:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1aaf6:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aaf0(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6b00		; add.l	#$6b00,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1ab1c:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1ab22:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ab1c(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6c00		; add.l	#$6c00,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1ab48:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1ab4e:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ab48(pc)
	move.l	-$7d92(a6),d0
	dc.w	$d0bc,$0000,$6f00		; add.l	#$6f00,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1ab74:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1ab7e:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ab74(pc)
	bra.w	c_1aba0
c_1ab9a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1aba0:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ab9a(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1abc0
	move.l	-$7f26(a6),-$7d9e(a6)
c_1abc0:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$50c0		; add.l	#$50c0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1abdc:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1abe6:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1abdc(pc)
	bra.w	c_1ac08
c_1ac02:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ac08:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ac02(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1ac28
	move.l	-$7f26(a6),-$7d9e(a6)
c_1ac28:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$51c0		; add.l	#$51c0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1ac44:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1ac4e:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ac44(pc)
	bra.w	c_1ac70
c_1ac6a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ac70:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ac6a(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1ac90
	move.l	-$7f26(a6),-$7d9e(a6)
c_1ac90:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$56c0		; add.l	#$56c0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1acac:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1acb6:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1acac(pc)
	bra.w	c_1acd8
c_1acd2:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1acd8:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1acd2(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1acf8
	move.l	-$7f26(a6),-$7d9e(a6)
c_1acf8:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$57c0		; add.l	#$57c0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1ad14:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1ad1e:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ad14(pc)
	bra.w	c_1ad40
c_1ad3a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ad40:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ad3a(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1ad60
	move.l	-$7f26(a6),-$7d9e(a6)
c_1ad60:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$5bc0		; add.l	#$5bc0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1ad7c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1ad86:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ad7c(pc)
	bra.w	c_1ada8
c_1ada2:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ada8:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ada2(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1adc8
	move.l	-$7f26(a6),-$7d9e(a6)
c_1adc8:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$5cc0		; add.l	#$5cc0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1ade4:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1adee:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ade4(pc)
	bra.w	c_1ae10
c_1ae0a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ae10:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ae0a(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1ae30
	move.l	-$7f26(a6),-$7d9e(a6)
c_1ae30:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$5dc0		; add.l	#$5dc0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1ae4c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1ae56:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ae4c(pc)
	bra.w	c_1ae78
c_1ae72:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1ae78:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ae72(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1ae98
	move.l	-$7f26(a6),-$7d9e(a6)
c_1ae98:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$5ec0		; add.l	#$5ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1aeb4:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1aebe:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aeb4(pc)
	bra.w	c_1aee0
c_1aeda:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1aee0:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1aeda(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1af00
	move.l	-$7f26(a6),-$7d9e(a6)
c_1af00:
	move.l	-$7d9e(a6),d0
	dc.w	$d0bc,$0000,$5fc0		; add.l	#$5fc0,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1af1c:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7df6(a6)
	rts
c_1af26:
	lea	$4(sp),a1
	lea	-$7df6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1af1c(pc)
	move.l	-$7df6(a6),d0
	dc.w	$d0bc,$0000,$51c8		; add.l	#$51c8,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),-(sp)
	jsr	(c_1b098-code).l
	addq.l	#4,sp
	rts
	bra.w	c_1af88
c_1af64:
	move.l	(sp)+,-$7cde(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1af6e:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7cde(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1af64(pc)
c_1af88:
	bra.w	c_1af96
c_1af8c:
	move.l	(sp)+,-$7eb6(a6)
	move.l	(sp)+,-$7cc6(a6)
	rts
c_1af96:
	moveq	#0,d0
	lea	-$7cc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7eb6(a6),-(sp)
	pea	c_1af8c(pc)
	moveq	#31,d0
	move.l	d0,-$7eb6(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7eb6(a6),d0
	bra.w	c_1b00c
c_1afbc:
	move.l	-$7cc6(a6),d0
	tst.l	d0
	beq.w	c_1afee
	move.l	-$7eb6(a6),d2
	lea	-$7cde(a6),a2
	move.l	-$7cde(a6),d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	(a2)+,d1
	tst.l	d0
	bne.s	c_1afea
	bclr	d2,d1
	bra.s	c_1afec
c_1afea:
	bset	d2,d1
c_1afec:
	move.l	d1,-(a2)
c_1afee:
	move.l	-$7cde(a6),d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7cc6(a6)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7eb6(a6)
c_1b00c:
	cmp.l	a3,d0
	bge.w	c_1afbc
	movea.l	(sp)+,a3
	move.l	-$7cde(a6),-$7cb2(a6)
	move.l	-$7cb2(a6),d0
	rts
c_1b020:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7e52(a6)
	rts
c_1b02a:
	lea	$4(sp),a1
	lea	-$7e52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b020(pc)
	move.l	-$7fe6(a6),d0
	ext.l	d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_1b078
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'Structure too long'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_1b078:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b090
	move.l	-$7e52(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1b090:
	rts
c_1b092:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1b098:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b092(pc)
	move.l	-$7fe6(a6),d0
	ext.l	d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_1b0de
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'Structure too long'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_1b0de:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b0f6
	move.l	-$7e52(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1b0f6:
	addq.l	#2,-$7e52(a6)
	rts
c_1b0fc:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1b102:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b0fc(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b12a
	move.l	-$7e52(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1b12a:
	addq.l	#2,-$7e52(a6)
	rts
c_1b130:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7e52(a6)
	rts
c_1b13a:
	lea	$4(sp),a1
	lea	-$7e52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b130(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b168
	move.l	-$7e52(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
c_1b168:
	rts
c_1b16a:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1b170:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b16a(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b196
	move.l	-$7e52(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
c_1b196:
	addq.l	#4,-$7e52(a6)
	rts
c_1b19c:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1b1a2:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b19c(pc)
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	c_1b1f6
	movea.l	-$7c4a(a6),a2
	moveq	#5,d1
	move.l	-$7d92(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7d92(a6),d2
	moveq	#31,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b1f6
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_1b1f6
	moveq	#1,d0
	move.l	d0,-$7d8a(a6)
c_1b1f6:
	move.l	-$7d92(a6),-(sp)
	jsr	(c_1b22e-code).l
	addq.l	#4,sp
	move.l	#$4ead,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	move.l	-$7d92(a6),d0
	lsl.l	#2,d0
	dc.w	$d0bc,$0000,$1388		; add.l	#$1388,d0
	move.l	d0,-(sp)
	jsr	(c_1b102-code).l
	addq.l	#4,sp
	rts
c_1b228:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1b22e:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b228(pc)
	move.l	-$7d92(a6),d0
	moveq	#31,d2
	and.l	d0,d2
	movea.l	-$7bfa(a6),a2
	moveq	#5,d1
	move.l	-$7d92(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
	rts
c_1b260:
	move.l	(sp)+,-$7d4a(a6)
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1b27e:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b260(pc)
	tst.l	-$7d4e(a6)
	blt.w	c_1b522
	tst.l	-$7d4a(a6)
	blt.w	c_1b3f2
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b2ec
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b2ec:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b310
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b310:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b32e
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b32e:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b366
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b366:
	tst.l	-$7e86(a6)
	bne.w	c_1b3b0
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$6,-(sp)
	move.l	#$6,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b3b0:
	tst.l	-$7e86(a6)
	bge.w	c_1b3ee
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b3ee:
	bra.w	c_1b51e
c_1b3f2:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b410
	move.l	#$ffffffff,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b410:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b438
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b438:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b456
	move.l	#$fffffffc,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b456:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b492
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b492:
	tst.l	-$7e86(a6)
	bne.w	c_1b4e0
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$fffffff6,-(sp)
	move.l	#$6,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b4e0:
	tst.l	-$7e86(a6)
	bge.w	c_1b51e
	move.l	#$fffffffc,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b51e:
	bra.w	c_1b792
c_1b522:
	tst.l	-$7d4a(a6)
	blt.w	c_1b65a
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b548
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b548:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b570
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b570:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b58e
	move.l	#$0,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b58e:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b5ca
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b5ca:
	tst.l	-$7e86(a6)
	bne.w	c_1b618
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$6,-(sp)
	move.l	#$fffffff6,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b618:
	tst.l	-$7e86(a6)
	bge.w	c_1b656
	move.l	#$0,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b656:
	bra.w	c_1b792
c_1b65a:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b678
	move.l	#$ffffffff,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b678:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b6a4
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b6a4:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b6c2
	move.l	#$fffffffc,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b6c2:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b702
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b702:
	tst.l	-$7e86(a6)
	bne.w	c_1b754
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$fffffff6,-(sp)
	move.l	#$fffffff6,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b754:
	tst.l	-$7e86(a6)
	bge.w	c_1b792
	move.l	#$fffffffc,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b792:
	rts
c_1b794:
	move.l	(sp)+,-$7d4a(a6)
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1b7b2:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b794(pc)
	tst.l	-$7d4e(a6)
	blt.w	c_1ba66
	tst.l	-$7d4a(a6)
	blt.w	c_1b92e
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b820
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b820:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b844
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b844:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b862
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b862:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b8a2
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b8a2:
	tst.l	-$7e86(a6)
	bne.w	c_1b8f4
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b8f4:
	tst.l	-$7e86(a6)
	bge.w	c_1b92a
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b92a:
	bra.w	c_1ba62
c_1b92e:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b94c
	move.l	#$ffffffff,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1b94c:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b974
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b974:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b992
	move.l	#$fffffffc,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1b992:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b9d2
	move.l	#$fffffffc,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1b9d2:
	tst.l	-$7e86(a6)
	bne.w	c_1ba28
	move.l	#$fffffffc,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$fffffff8,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1ba28:
	tst.l	-$7e86(a6)
	bge.w	c_1ba62
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1ba62:
	bra.w	c_1bce6
c_1ba66:
	tst.l	-$7d4a(a6)
	blt.w	c_1bba6
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ba8c
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1ba8c:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bab4
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bab4:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bad2
	move.l	#$0,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1bad2:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bb12
	move.l	#$0,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bb12:
	tst.l	-$7e86(a6)
	bne.w	c_1bb68
	move.l	#$0,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	move.l	#$fffffff8,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bb68:
	tst.l	-$7e86(a6)
	bge.w	c_1bba2
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1bba2:
	bra.w	c_1bce6
c_1bba6:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bbc4
	move.l	#$ffffffff,-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f92-code).l
	addq.l	#8,sp
c_1bbc4:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bbf0
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bbf0:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bc0e
	move.l	#$fffffffc,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1bc0e:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bc4e
	move.l	#$fffffffc,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bc4e:
	tst.l	-$7e86(a6)
	bne.w	c_1bca8
	move.l	#$fffffffc,-(sp)
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	#$fffffff8,-(sp)
	move.l	#$fffffff8,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
	move.l	-$7d3e(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bca8:
	tst.l	-$7e86(a6)
	bge.w	c_1bce6
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a09a-code).l
	addq.l	#8,sp
c_1bce6:
	rts
c_1bce8:
	move.l	(sp)+,-$7d4a(a6)
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1bd04:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	move.l	(a1)+,-(a0)
	move.w	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1bce8(pc)
	bra.w	c_1bd4e
c_1bd40:
	move.l	(sp)+,-$7d1e(a6)
	move.l	(sp)+,-$7d2e(a6)
	move.l	(sp)+,-$7d32(a6)
	rts
c_1bd4e:
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d2e(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	pea	c_1bd40(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_1bd7e
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d32(a6)
	bra.w	c_1bdfa
c_1bd7e:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1cc2c-code).l
	lea	$a(sp),sp
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15c4(a5)			; CVI
	move.l	d0,-$7d32(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c78(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7d2e(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#4,d1
	lea	-$7c78(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_1bde6
	moveq	#0,d0
c_1bde6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
c_1bdfa:
	tst.l	-$7d4a(a6)
	blt.w	c_1bf02
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1be26
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_1be26:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1be4a
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1be4a:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1be6a
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1be6a:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bea8
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d3e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d2e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1bea8:
	tst.l	-$7e86(a6)
	bne.w	c_1befe
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d3e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d2e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	move.l	-$7d3e(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1befe:
	bra.w	c_1c016
c_1bf02:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bf2a
	move.l	-$7d3e(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1992e-code).l
	lea	$10(sp),sp
c_1bf2a:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bf52
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1bf52:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bf76
	move.l	-$7d3e(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1bf76:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1bfb8
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d2e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1bfb8:
	tst.l	-$7e86(a6)
	bne.w	c_1c016
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d2e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
	move.l	-$7d3e(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	jsr	(c_19e42-code).l
	lea	$c(sp),sp
c_1c016:
	rts
c_1c018:
	move.l	(sp)+,-$7d4a(a6)
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c02a:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c018(pc)
	tst.l	-$7d4a(a6)
	blt.w	c_1c15e
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c072
	move.l	#$0,-(sp)
	jsr	(c_19f50-code).l
	addq.l	#4,sp
c_1c072:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c098
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c098:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c0b0
	move.l	#$0,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c0b0:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c0e4
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c0e4:
	tst.l	-$7e86(a6)
	bne.w	c_1c124
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	#$6,-(sp)
	jsr	(c_1a058-code).l
	addq.l	#4,sp
c_1c124:
	tst.l	-$7e86(a6)
	bge.w	c_1c15a
	move.l	#$0,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c15a:
	bra.w	c_1c26a
c_1c15e:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c176
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f50-code).l
	addq.l	#4,sp
c_1c176:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c1a0
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c1a0:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c1b8
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c1b8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c1f0
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c1f0:
	tst.l	-$7e86(a6)
	bne.w	c_1c234
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	#$fffffff6,-(sp)
	jsr	(c_1a058-code).l
	addq.l	#4,sp
c_1c234:
	tst.l	-$7e86(a6)
	bge.w	c_1c26a
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c26a:
	rts
c_1c26c:
	move.l	(sp)+,-$7d4a(a6)
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d9e(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c27e:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c26c(pc)
	tst.l	-$7d4a(a6)
	blt.w	c_1c3b6
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c2c6
	move.l	#$0,-(sp)
	jsr	(c_19f50-code).l
	addq.l	#4,sp
c_1c2c6:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c2ec
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c2ec:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c304
	move.l	#$0,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c304:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c33c
	move.l	#$0,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c33c:
	tst.l	-$7e86(a6)
	bne.w	c_1c380
	move.l	#$0,-(sp)
	jsr	(c_1a058-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c380:
	tst.l	-$7e86(a6)
	bge.w	c_1c3b2
	move.l	-$7d3e(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c3b2:
	bra.w	c_1c4c6
c_1c3b6:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c3ce
	move.l	#$ffffffff,-(sp)
	jsr	(c_19f50-code).l
	addq.l	#4,sp
c_1c3ce:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c3f8
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c3f8:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c410
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c410:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c448
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c448:
	tst.l	-$7e86(a6)
	bne.w	c_1c490
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a058-code).l
	addq.l	#4,sp
	move.l	#$fffffff8,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
	move.l	-$7d3e(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c490:
	tst.l	-$7e86(a6)
	bge.w	c_1c4c6
	move.l	-$7d3e(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a01a-code).l
	addq.l	#4,sp
c_1c4c6:
	rts
c_1c4c8:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c4da:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c4c8(pc)
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c512
	jsr	(c_199de-code).l
c_1c512:
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7e86(a6),-(sp)
	jsr	(c_1c55a-code).l
	lea	$10(sp),sp
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c546
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
c_1c546:
	rts
c_1c548:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c55a:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c548(pc)
	tst.l	-$7d4e(a6)
	blt.w	c_1c68e
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c5a2
	move.l	#$0,-(sp)
	jsr	(c_19fdc-code).l
	addq.l	#4,sp
c_1c5a2:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c5c8
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c5c8:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c5e0
	move.l	#$0,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c5e0:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c614
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c614:
	tst.l	-$7e86(a6)
	bne.w	c_1c654
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$6,-(sp)
	jsr	(c_1a0e4-code).l
	addq.l	#4,sp
c_1c654:
	tst.l	-$7e86(a6)
	bge.w	c_1c68a
	move.l	#$0,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c68a:
	bra.w	c_1c79a
c_1c68e:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c6a6
	move.l	#$ffffffff,-(sp)
	jsr	(c_19fdc-code).l
	addq.l	#4,sp
c_1c6a6:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c6d0
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c6d0:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c6e8
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c6e8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c720
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c720:
	tst.l	-$7e86(a6)
	bne.w	c_1c764
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$fffffff6,-(sp)
	jsr	(c_1a0e4-code).l
	addq.l	#4,sp
c_1c764:
	tst.l	-$7e86(a6)
	bge.w	c_1c79a
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c79a:
	rts
c_1c79c:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c7ae:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c79c(pc)
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c7e6
	jsr	(c_199de-code).l
c_1c7e6:
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7e86(a6),-(sp)
	jsr	(c_1c82e-code).l
	lea	$10(sp),sp
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c81a
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_18ee6-code).l
	addq.l	#8,sp
c_1c81a:
	rts
c_1c81c:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1c82e:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c81c(pc)
	tst.l	-$7d4e(a6)
	blt.w	c_1c966
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c876
	move.l	#$0,-(sp)
	jsr	(c_19fdc-code).l
	addq.l	#4,sp
c_1c876:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c89c
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c89c:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c8b4
	move.l	#$0,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c8b4:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c8ec
	move.l	#$0,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c8ec:
	tst.l	-$7e86(a6)
	bne.w	c_1c930
	move.l	#$0,-(sp)
	jsr	(c_1a0e4-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c930:
	tst.l	-$7e86(a6)
	bge.w	c_1c962
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c962:
	bra.w	c_1ca76
c_1c966:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c97e
	move.l	#$ffffffff,-(sp)
	jsr	(c_19fdc-code).l
	addq.l	#4,sp
c_1c97e:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c9a8
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c9a8:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c9c0
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1c9c0:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1c9f8
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1c9f8:
	tst.l	-$7e86(a6)
	bne.w	c_1ca40
	move.l	#$fffffffc,-(sp)
	jsr	(c_1a0e4-code).l
	addq.l	#4,sp
	move.l	#$fffffff8,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
c_1ca40:
	tst.l	-$7e86(a6)
	bge.w	c_1ca76
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d22(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_19988-code).l
	lea	$10(sp),sp
	move.l	#$fffffffa,-(sp)
	jsr	(c_1a122-code).l
	addq.l	#4,sp
c_1ca76:
	rts
	bra.w	c_1caa0
c_1ca7c:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ca86:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ca7c(pc)
c_1caa0:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_1cab4
	move.l	-$7e86(a6),d1
	moveq	#16,d0
	lsr.l	d1,d0
	rts
c_1cab4:
	tst.l	-$7e86(a6)
	bne.w	c_1cac0
	moveq	#10,d0
	rts
c_1cac0:
	moveq	#6,d0
	rts
c_1cac4:
	move.l	-$7df6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7fa2(a6),d0
	move.l	d0,-$7d9e(a6)
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d9e(a6),d0
	bge.w	c_1cae6
	move.l	-$7fa2(a6),-$7d9e(a6)
c_1cae6:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d9e(a6),d0
	bne.w	c_1cb16
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'* Wrong array pointer'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1cb16:
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7eba(a6),-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_18c3c-code).l
	lea	$c(sp),sp
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d46(a6)
	move.l	-$7d9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7d42(a6)
	rts
c_1cb4e:
	move.l	(sp)+,-$7d66(a6)
	move.l	(sp)+,-$7d6a(a6)
	rts
c_1cb58:
	lea	$4(sp),a1
	lea	-$7d6a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d66(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cb4e(pc)
	tst.l	-$7d6a(a6)
	bne.w	c_1cba8
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bne.w	c_1cb90
	move.l	#$5,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1cb90:
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bge.w	c_1cba8
	move.l	#$3,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1cba8:
	moveq	#1,d0
	cmp.l	-$7d6a(a6),d0
	bne.w	c_1cbd8
	tst.l	-$7d66(a6)
	bne.w	c_1cbc0
	jsr	(c_19d92-code).l
c_1cbc0:
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bge.w	c_1cbd8
	move.l	#$4,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1cbd8:
	moveq	#1,d0
	cmp.l	-$7d6a(a6),d0
	bge.w	c_1cc16
	tst.l	-$7d66(a6)
	bne.w	c_1cbfe
	move.l	#$6,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
	jsr	(c_19d92-code).l
c_1cbfe:
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bne.w	c_1cc16
	move.l	#$6,-(sp)
	jsr	(c_1b1a2-code).l
	addq.l	#4,sp
c_1cc16:
	rts
	bra.w	c_1cc4e
c_1cc1c:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_1cc2c:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$8000(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	move.l	(a1)+,-(a0)
	move.w	(a1)+,-(a0)
	pea	c_1cc1c(pc)
c_1cc4e:
	tst.l	-$7daa(a6)
	bne.w	c_1cc6c
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	rts
	move.l	$6c(a5),$68(a5)
c_1cc6c:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_1cc9a
	moveq	#0,d0
	moveq	#10,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	c_1cd10
c_1cc9a:
	moveq	#15,d0
	move.l	d0,-(sp)
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	jsr	$15c4(a5)			; CVI
	move.l	d0,d2
	move.l	(sp)+,d0
	moveq	#1,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#1,d2
	move.l	d1,-(sp)
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	jsr	$15c4(a5)			; CVI
	move.l	(sp)+,d1
	lsr.l	d2,d0
	dc.w	$d0bc,$0000,$3ffe		; add.l	#$3ffe,d0
	add.l	d1,d0
	ext.l	d0
	jsr	$15c0(a5)			; MKI$
	move.w	d1,d3
	move.l	d0,d2
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	moveq	#3,d4
	subq.w	#1,d4
	ext.l	d4
	bmi.s	c_1cd04
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_1cd04
	clr.w	d1
c_1cd04:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_1cd10:
	bra.w	c_1cd46
c_1cd14:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_1cd24:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$8000(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	move.l	(a1)+,-(a0)
	move.w	(a1)+,-(a0)
	pea	c_1cd14(pc)
c_1cd46:
	tst.l	-$7daa(a6)
	bne.w	c_1cd68
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	rts
	move.l	$6c(a5),$68(a5)
c_1cd68:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_1cd96
	moveq	#0,d0
	moveq	#6,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	c_1ce18
c_1cd96:
	moveq	#15,d0
	move.l	d0,-(sp)
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	jsr	$15c4(a5)			; CVI
	move.l	d0,d2
	move.l	(sp)+,d0
	moveq	#1,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#1,d2
	move.l	d1,-(sp)
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	jsr	$15c4(a5)			; CVI
	move.l	(sp)+,d1
	lsr.l	d2,d0
	dc.w	$d0bc,$0000,$3ffe		; add.l	#$3ffe,d0
	add.l	d1,d0
	ext.l	d0
	jsr	$15c0(a5)			; MKI$
	move.w	d1,d3
	move.l	d0,d2
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	moveq	#3,d4
	subq.w	#1,d4
	ext.l	d4
	bmi.s	c_1ce0c
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_1ce0c
	clr.w	d1
c_1ce0c:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_1ce18:
	bra.w	c_1ce56
c_1ce1c:
	lea	-$7c72(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,$6c(a5)
	rts
c_1ce2e:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7c78(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_1ce1c(pc)
c_1ce56:
	move.l	$6c(a5),$68(a5)
	bra.w	c_1ce6e
c_1ce60:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1ce6e:
	moveq	#0,d0
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	pea	c_1ce60(pc)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c74(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1cee6
c_1ce9c:
	lea	-$7c78(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d92(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#9,d1
	cmp.l	-$7d92(a6),d1
	slt	d1
	ext.w	d1
	ext.l	d1
	move.l	d1,d0
	lsl.l	#3,d1
	sub.l	d0,d1
	move.l	-$7fe6(a6),d0
	move.l	d0,d2
	lsl.l	#4,d0
	add.l	-$7d92(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1cee6:
	cmp.l	a3,d0
	ble.w	c_1ce9c
	movea.l	(sp)+,a3
	move.l	-$7fe6(a6),d0
	rts
	bra.w	c_1cf0c
c_1cef8:
	move.l	(sp)+,$6c(a5)
	rts
c_1cefe:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_1cef8(pc)
c_1cf0c:
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$7eba(a6)
	move.l	-$7eba(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$7e9e(a6),d0
	move.l	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	-$7e9e(a6),-$7d92(a6)
	move.l	-$7eba(a6),d0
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
	jsr	(c_1d1d2-code).l
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_1cf80:
	lea	$10(sp),a1
	lea	-$7c66(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_1cf96:
	lea	$4(sp),a1
	lea	-$7c66(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_1cf80(pc)
	move.l	$6c(a5),$68(a5)
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd6(a6)
	move.l	$6c(a5),$68(a5)
c_1cfdc:
	move.l	-$7fd6(a6),d0
	tst.l	d0
	beq.w	c_1d028
	lea	-$7c66(a6),a2
	move.l	-$7fd6(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd6(a6),d4
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd6(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_1cfdc
c_1d028:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1d06a
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_1d028
c_1d06a:
	moveq	#1,d1
	lea	-$7c66(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_1d07a
	moveq	#0,d0
c_1d07a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1d0bc
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c62(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_1d06a
c_1d0bc:
	rts
	bra.w	c_1d104
c_1d0c2:
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_1d0d0:
	lea	$4(sp),a1
	lea	-$7c66(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_1d0c2(pc)
	jsr	(c_1d158-code).l
	move.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_1d104:
	move.l	$6c(a5),$68(a5)
	bra.w	c_1d14e
c_1d10e:
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_1d11c:
	lea	$4(sp),a1
	lea	-$7c66(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_1d10e(pc)
	jsr	(c_1d158-code).l
	addq.l	#2,d0
	moveq	#-1,d1
	lea	-$7c66(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_1d14e:
	move.l	$6c(a5),$68(a5)
	bra.w	c_1d1c2
c_1d158:
	lea	-$7c66(a6),a1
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
	move.l	d0,-(sp)
	lea	-$7c66(a6),a1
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
	move.l	d0,d1
	move.l	(sp)+,d0
	cmp.l	d0,d1
	ble.s	c_1d1b8
	move.l	d0,d1
c_1d1b8:
	moveq	#0,d0
	move.w	-$7c62(a6),d0
	sub.l	d1,d0
	rts
c_1d1c2:
	move.l	$6c(a5),$68(a5)
	bra.w	c_1d1e0
c_1d1cc:
	move.l	(sp)+,$6c(a5)
	rts
c_1d1d2:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_1d1cc(pc)
c_1d1e0:
	bra.w	c_1d1f2
c_1d1e4:
	lea	-$7c60(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts
c_1d1f2:
	moveq	#0,d1
	lea	-$7c66(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_1d1e4(pc)
	move.l	$6c(a5),$68(a5)
c_1d210:
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_1d254
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c66(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7d92(a6)
	bra.w	c_1d210
c_1d254:
	addq.l	#1,-$7d92(a6)
	lea	-$7c66(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
c_1d268:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1d26e:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d268(pc)
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$1000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1d384
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_1d2d2
c_1d2c8:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,-$7e46(a6)
	rts
c_1d2d2:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	lea	-$7e46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d2c8(pc)
	move.l	-$7e46(a6),d0
	subq.l	#4,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	c_1d330
c_1d31c:
	jsr	(c_1d400-code).l
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d31c
	bra.w	c_1d380
c_1d330:
	jsr	(c_1d400-code).l
	moveq	#34,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d330
	moveq	#34,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d370
c_1d35c:
	jsr	(c_1d400-code).l
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1d35c
	bra.w	c_1d380
c_1d370:
	jsr	(c_1d400-code).l
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d370
c_1d380:
	bra.w	c_1d3fe
c_1d384:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7e62(a6)
	bne.w	c_1d3da
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'Undefinded symbol(s): ',$16
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1d3da:
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_177ce-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_1d3fe:
	rts
c_1d400:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d4c8
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_1d4c8
c_1d41e:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1d42e
	bra.w	c_1d4b6
c_1d42e:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1d464
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1d46c
c_1d464:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1d46c:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	move.l	-$7ca6(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d42e
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d4ba
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_1d4ba
c_1d4b6:
	bra.w	c_1d4c6
c_1d4ba:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1d41e
c_1d4c6:
	rts
c_1d4c8:
	cmpi.l	#$ee,-$7e2a(a6)
	sgt	d1
	moveq	#14,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d54a
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7ca2(a6),d0
	add.l	d1,d0
	move.l	d0,-$7e9e(a6)
	moveq	#1,d2
	move.l	-$7e9e(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
	move.l	-$7e9e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#70,d0
	and.l	d1,d0
	moveq	#66,d1
	sub.l	d1,d0
	bne.w	c_1d542
	moveq	#2,d1
	move.l	-$7e9e(a6),d0
	sub.l	-$7ca2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d26e-code).l
	addq.l	#4,sp
c_1d542:
	addq.l	#3,-$7e46(a6)
	bra.w	c_1d588
c_1d54a:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1d580
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1d588
c_1d580:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1d588:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	rts
c_1d598:
	move.l	-$7ca6(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1d676
	move.l	-$7cba(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
	cmpi.l	#$fffe,-$7e66(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7cee(a6)
	move.l	-$7e72(a6),d0
	tst.l	d0
	beq.w	c_1d60c
	cmpi.l	#$fffe,-$7e66(a6)
	bne.w	c_1d60c
	move.l	-$7cba(a6),d0
	sub.l	-$7e96(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_1d600
	divs.w	d1,d0
	bvs.s	c_1d600
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_1d608
c_1d600:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_1d608:
	move.l	d0,-$7e66(a6)
c_1d60c:
	move.l	-$7cba(a6),d0
	moveq	#16,d1
	and.l	d0,d1
	tst.l	d1
	seq	d1
	cmpi.l	#$ffff,-$7e66(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d646
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_1d646:
	addq.l	#6,-$7cba(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cba(a6),d0
	bne.w	c_1d660
	move.l	-$7cae(a6),-$7ca6(a6)
	bra.w	c_1d672
c_1d660:
	move.l	-$7cba(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7ca6(a6)
c_1d672:
	bra.w	c_1d598
c_1d676:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	tst.l	d0
	beq.w	c_1e4ae
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1da76
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1d7ae
	moveq	#4,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1d72e
	moveq	#2,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d6f6
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'ELSE without IF in'
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	bra.w	c_1d72a
c_1d6f6:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'ENDIF without IF in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1d72a:
	bra.w	c_1d7aa
c_1d72e:
	moveq	#4,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d774
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'UNTIL without REPEAT in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	bra.w	c_1d7aa
c_1d774:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'WEND without WHILE in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1d7aa:
	bra.w	c_1da72
c_1d7ae:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1d976
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1d940
	bra.w	c_1d7d4
c_1d7c6:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1d7d4:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d7c6(pc)
	addq.l	#1,-$7e46(a6)
c_1d7fa:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d7fa
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1d864
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'IF without THEN in'
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1d864:
	jsr	(c_1e56a-code).l
	move.l	-$7e46(a6),-$7e32(a6)
c_1d870:
	jsr	(c_1d598-code).l
	move.l	-$7ca6(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#1,d0
	or.l	d2,d0
	subq.l	#3,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d870
	move.l	-$7ca6(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1d8b2
	jsr	(c_1e534-code).l
	rts
c_1d8b2:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	bne.w	c_1d92e
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	move.l	-$7e46(a6),-$7e32(a6)
c_1d8d4:
	jsr	(c_1d598-code).l
	move.l	-$7ca6(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#1,d0
	or.l	d2,d0
	subq.l	#3,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d8d4
	move.l	-$7ca6(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d92e
	jsr	(c_1e534-code).l
	rts
c_1d92e:
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	rts
	bra.w	c_1d972
c_1d940:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'THEN without IF in'
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1d972:
	bra.w	c_1da72
c_1d976:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1da3e
	bra.w	c_1d992
c_1d984:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1d992:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d984(pc)
	addq.l	#3,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
c_1d9be:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#9,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d9be
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1da2c
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'FOR without NEXT in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1da2c:
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	rts
	bra.w	c_1da72
c_1da3e:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'NEXT without FOR in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1da72:
	bra.w	c_1e4ae
c_1da76:
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1de96
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1dc16
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1db58
	bra.w	c_1daa6
c_1da98:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1daa6:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1da98(pc)
	addq.l	#3,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
c_1dad2:
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	sne	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1db00
	jsr	(c_1d598-code).l
	bra.w	c_1dad2
c_1db00:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1db46
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'REPEAT without UNTIL in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1db46:
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	rts
	bra.w	c_1dc12
c_1db58:
	bra.w	c_1db6a
c_1db5c:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1db6a:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1db5c(pc)
	addq.l	#3,-$7e46(a6)
	move.l	-$7e46(a6),-$7e32(a6)
c_1db96:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1db96
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1dc04
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'WHILE without WEND in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1dc04:
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	rts
c_1dc12:
	bra.w	c_1de92
c_1dc16:
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1ddb0
	bra.w	c_1dc32
c_1dc24:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1dc32:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1dc24(pc)
	addq.l	#1,-$7e46(a6)
c_1dc58:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dc58
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1dcc2
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'IF without THEN in'
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1dcc2:
	jsr	(c_1e56a-code).l
	move.l	-$7e46(a6),-$7e32(a6)
c_1dcce:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	moveq	#1,d0
	or.l	d2,d0
	subq.l	#3,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dcce
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	sne	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dd5c
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	move.l	-$7e46(a6),-$7e32(a6)
c_1dd32:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#3,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dd32
c_1dd5c:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1dd9e
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'IF without ENDIF in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1dd9e:
	jsr	(c_1e56a-code).l
	jsr	(c_1e534-code).l
	rts
	bra.w	c_1de92
c_1ddb0:
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#7,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1de58
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	-$7e46(a6),d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7cee(a6)
	bne.w	c_1de58
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_1de58:
	moveq	#6,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1de92
	tst.l	-$7cee(a6)
	bne.w	c_1de92
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$2000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_1de92:
	bra.w	c_1e4ae
c_1de96:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_1e2c0
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1e24e
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	c_1e042
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#5,-$7e46(a6)
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	-$7e46(a6),d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7cee(a6)
	beq.w	c_1e018
	bra.w	c_1df2c
c_1df22:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1df2c:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1df22(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_1df98
	moveq	#0,d1
	jsr	$13e4(a5)
	move.l	-$7e86(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,'DEF PROC inside structure in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1df98:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#52,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1df98
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e00c
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,$09,'DEF PROC without RETURN in'
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1e00c:
	jsr	(c_1e56a-code).l
	rts
	bra.w	c_1e040
c_1e018:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_1e040:
	rts
c_1e042:
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	c_1e24a
	moveq	#2,d0
	move.l	-$7e46(a6),d1
	addq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7e46(a6)
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	-$7e46(a6),d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7cee(a6)
	beq.w	c_1e220
	bra.w	c_1e0ca
c_1e0c0:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7caa(a6)
	rts
c_1e0ca:
	move.l	-$7e66(a6),d0
	lea	-$7caa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e0c0(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_1e134
	moveq	#0,d1
	jsr	$13e4(a5)
	move.l	-$7e86(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,'DEF FN inside structure in',$16
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1e134:
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	sgt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d2
	sub.l	d2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e18e
c_1e15e:
	jsr	(c_1d598-code).l
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	slt	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e15e
c_1e18e:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_1e1a2
	rts
c_1e1a2:
	jsr	(c_1d598-code).l
	move.l	-$7cae(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#52,d2
	sub.l	d2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e1a2
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e214
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'DEF FN without RETURN in'
	jsr	$13e0(a5)
	move.l	-$7caa(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_1e214:
	jsr	(c_1e56a-code).l
	rts
	bra.w	c_1e248
c_1e220:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_1e248:
	rts
c_1e24a:
	bra.w	c_1e2bc
c_1e24e:
	addq.l	#1,-$7e46(a6)
c_1e252:
	jsr	(c_1d598-code).l
	move.l	-$7e46(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#21,d0
	sub.l	d0,d1
	seq	d1
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e252
	moveq	#0,d2
	move.l	-$7e46(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d3
	move.l	-$7e46(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	-$7ca2(a6),d0
	add.l	d1,d0
	movea.l	d0,a2
	bset	d2,(a2)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_1e252
	rts
c_1e2bc:
	bra.w	c_1e4ae
c_1e2c0:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1e438
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_1e434
c_1e2de:
	move.l	-$7ca6(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e38a
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e2fa
	bra.w	c_1e38a
c_1e2fa:
	move.l	-$7cba(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
	cmpi.l	#$fffe,-$7e66(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7cee(a6)
	move.l	-$7cba(a6),d0
	moveq	#16,d1
	and.l	d0,d1
	tst.l	d1
	seq	d1
	cmpi.l	#$ffff,-$7e66(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e35a
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_1e35a:
	addq.l	#6,-$7cba(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cba(a6),d0
	bne.w	c_1e374
	move.l	-$7cae(a6),-$7ca6(a6)
	bra.w	c_1e386
c_1e374:
	move.l	-$7cba(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7ca6(a6)
c_1e386:
	bra.w	c_1e2de
c_1e38a:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e39a
	bra.w	c_1e422
c_1e39a:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1e3d0
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1e3d8
c_1e3d0:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1e3d8:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	move.l	-$7ca6(a6),d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e39a
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1e426
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_1e426
c_1e422:
	bra.w	c_1e432
c_1e426:
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e2de
c_1e432:
	rts
c_1e434:
	bra.w	c_1e4ae
c_1e438:
	tst.l	-$7cee(a6)
	beq.w	c_1e4ae
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'RETURN without DEF ',$16
	jsr	$13e0(a5)
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_1e48a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'PROC',$16
	jsr	$13e0(a5)
	bra.w	c_1e496
c_1e48a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$16
	jsr	$13e0(a5)
c_1e496:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,' in 65534'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_1e4ae:
	cmpi.l	#$ee,-$7e2a(a6)
	ble.w	c_1e4f4
	tst.l	-$7cee(a6)
	bne.w	c_1e4ea
	moveq	#1,d2
	move.l	-$7e46(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d3
	move.l	-$7e46(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	-$7ca2(a6),d0
	add.l	d1,d0
	movea.l	d0,a2
	bset	d2,(a2)
c_1e4ea:
	addq.l	#3,-$7e46(a6)
	rts
	bra.w	c_1e532
c_1e4f4:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1e52a
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1e532
c_1e52a:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1e532:
	rts
c_1e534:
	move.l	-$7e46(a6),d0
	sub.l	-$7e32(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7dc2(a6)
	move.l	-$7e32(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#8,d1
	move.l	-$7dc2(a6),d0
	lsr.l	d1,d0
	move.b	d0,(a0)
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7dc2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.b	d0,(a0)
	rts
c_1e56a:
	move.l	-$7ca6(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e616
	move.l	-$7cae(a6),d0
	cmp.l	-$7e46(a6),d0
	bne.w	c_1e58c
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
	bra.w	c_1e616
c_1e58c:
	move.l	-$7cba(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,-$7e66(a6)
	cmpi.l	#$fffe,-$7e66(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7cee(a6)
	move.l	-$7cba(a6),d0
	moveq	#16,d1
	and.l	d0,d1
	tst.l	d1
	seq	d1
	cmpi.l	#$ffff,-$7e66(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e5e6
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_1e5e6:
	addq.l	#6,-$7cba(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cba(a6),d0
	bne.w	c_1e600
	move.l	-$7cae(a6),-$7ca6(a6)
	bra.w	c_1e612
c_1e600:
	move.l	-$7cba(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7ca6(a6)
c_1e612:
	bra.w	c_1e56a
c_1e616:
	movea.l	-$7c06(a6),a2
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1e652
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1e65a
c_1e652:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1e65a:
	rts
c_1e65c:
	movea.l	-$7c1a(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e46(a6)
	moveq	#0,d1
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	movea.l	-$7c12(a6),a2
	move.l	-$7db2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_1e7ba
c_1e6a4:
	addq.l	#1,-$7e46(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_1e6ca
	addq.l	#1,-$7e46(a6)
	move.l	#$80,-$7fe6(a6)
	bra.w	c_1e6d0
c_1e6ca:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
c_1e6d0:
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
c_1e6de:
	movea.l	-$7c06(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_1e714
	move.l	-$7e46(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e46(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,-$7e46(a6)
	bra.w	c_1e71c
c_1e714:
	move.l	-$7fd6(a6),d0
	add.l	d0,-$7e46(a6)
c_1e71c:
	move.l	-$7e2a(a6),-$7dae(a6)
	move.l	-$7e46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#21,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	cmpi.l	#$d9,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e6de
	cmpi.l	#$f8,-$7dae(a6)
	bge.w	c_1e770
	move.l	-$7dae(a6),d0
	add.l	-$7fe6(a6),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_1e782
c_1e770:
	move.l	-$7dae(a6),d0
	add.l	-$7fe6(a6),d0
	dc.w	$90bc,$0000,$00f9		; sub.l	#$f9,d0
	move.l	d0,-$7fe6(a6)
c_1e782:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c78(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$d9,-$7e2a(a6)
	bne.w	c_1e6a4
c_1e7ba:
	lea	-$7c78(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	movea.l	-$7c0e(a6),a2
	move.l	-$7db2(a6),d2
	add.l	d2,d2
	adda.l	d2,a2
	add.l	d2,d2
	adda.l	d2,a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7db2(a6)
	rts
c_1e7e2:
	move.l	(sp)+,-$7d92(a6)
	rts
c_1e7e8:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e7e2(pc)
	movea.l	-$7c1a(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$ff000000,d1
	and.l	d0,d1
	move.l	-$7e52(a6),d0
	sub.l	-$7e5a(a6),d0
	or.l	d1,d0
	movea.l	-$7c1a(a6),a2
	move.l	-$7d92(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	rts
	bra.w	c_1e854
c_1e830:
	move.l	(sp)+,-$7e66(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1e83a:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e66(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e830(pc)
c_1e854:
	bra.w	c_1e862
c_1e858:
	move.l	(sp)+,-$7e62(a6)
	move.l	(sp)+,-$7dee(a6)
	rts
c_1e862:
	move.l	-$7e96(a6),d0
	lea	-$7dee(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e92(a6),d0
	lea	-$7e62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e858(pc)
	move.l	-$7e66(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
c_1e88c:
	move.l	-$7dee(a6),d0
	cmp.l	-$7e62(a6),d0
	bgt.w	c_1e8ee
	moveq	#1,d1
	move.l	-$7e62(a6),d0
	add.l	-$7dee(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7dc2(a6)
	move.l	-$7dc2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1e8ba
	subq.l	#3,-$7dc2(a6)
c_1e8ba:
	move.l	-$7dc2(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7e66(a6),d0
	bge.w	c_1e8e0
	move.l	-$7dc2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7dee(a6)
	bra.w	c_1e8ea
c_1e8e0:
	move.l	-$7dc2(a6),d0
	subq.l	#6,d0
	move.l	d0,-$7e62(a6)
c_1e8ea:
	bra.w	c_1e88c
c_1e8ee:
	move.l	-$7dee(a6),d0
	sub.l	-$7e96(a6),d0
	rts
	jsr	$1390(a5)			; END
	dc.w	$00ff
	dc.w	$ffff
c_1e900:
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
	dc.l	line_3-code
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
	dc.l	line_8-code
line_table_end:

; The procedure and label table: each name (8 bytes) and its offset in the code.
proc_table:
proc_table_end:

; The relocation list: the offset in the code of the first long the runtime adds the code's address to, then
; the step in words to each next one (0: 255 words on, no long there).
relocations:
	dc.l	$5e
	dc.b	108,12,12,11,12,12,11,12,12,12,12,12,11,11,12,11,11,11,11,11,103,103,103,103
	dc.b	103,103,103,103,103,103,55,10,13,37,79,58,88,97,103,70,64,103,10,13,38,79,57,102
	dc.b	110,106,55,40,0,0,0,207,84,120,18,29,16,23,28,16,0,67,24,23,111,211,26,0
	dc.b	171,122,16,166,17,51,18,20,36,52,32,61,0,75,114,85,8,0,87,24,76,47,8,9
	dc.b	29,217,9,11,12,16,13,16,12,10,7,9,6,97,45,71,249,105,3,25,12,7,7,7
	dc.b	0,151,53,10,26,21,27,6,42,14,11,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,8,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,3,3,17,3,30,59,17,3,3,6,21,31,24,5,9,12,9,3,21,5,5,38
	dc.b	34,3,26,7,8,3,25,11,6,14,26,7,22,14,13,12,13,10,11,9,4,11,6,3
	dc.b	8,3,3,14,5,10,9,11,9,4,11,6,3,3,13,10,23,10,9,6,11,6,18,8
	dc.b	9,14,10,13,16,12,13,10,11,7,4,11,9,4,3,8,3,3,15,5,10,9,11,7
	dc.b	4,11,9,4,3,17,16,12,5,3,13,9,7,6,14,12,14,5,6,11,7,4,6,4
	dc.b	7,3,10,5,3,7,4,6,6,6,14,12,14,5,7,7,11,7,4,6,4,10,14,12
	dc.b	13,10,7,4,11,6,3,8,3,3,15,5,10,9,7,4,11,6,3,8,6,7,4,6
	dc.b	4,7,6,7,4,6,16,9,16,18,3,12,13,45,24,7,3,11,13,6,17,35,6,6
	dc.b	9,16,4,27,3,57,11,3,3,16,7,11,13,9,9,16,11,4,5,15,8,12,16,4
	dc.b	8,10,4,5,3,6,49,6,48,14,64,14,99,158,66,62,92,6,16,16,7,35,17,9
	dc.b	14,10,20,12,5,53,9,10,13,10,26,74,84,31,25,5,7,8,24,17,9,14,18,12
	dc.b	20,17,5,7,8,24,24,17,9,9,13,16,12,20,18,27,19,4,7,6,15,18,21,24
	dc.b	12,13,16,9,14,64,24,15,52,53,18,80,92,15,13,19,13,15,22,19,5,3,5,24
	dc.b	10,15,89,28,18,19,17,9,22,5,3,5,39,24,10,22,5,16,37,90,13,8,11,4
	dc.b	3,13,25,15,13,8,24,11,20,7,90,13,8,11,4,3,13,25,11,12,14,8,24,22
	dc.b	31,8,4,8,3,19,3,6,29,3,6,29,3,6,4,13,4,60,26,3,9,46,40,53
	dc.b	63,85,15,9,22,5,3,5,39,24,29,3,5,16,20,24,90,13,8,11,4,3,13,25
	dc.b	11,12,14,8,24,22,23,14,3,5,13,3,14,11,5,15,4,3,5,7,73,7,18,26
	dc.b	9,8,14,25,10,22,15,18,24,10,22,16,22,15,30,9,8,15,13,18,15,13,20,17
	dc.b	19,7,22,7,18,29,9,8,14,26,10,18,15,17,25,10,18,16,17,15,29,6,10,6
	dc.b	4,73,71,38,23,31,5,41,71,38,23,31,5,141,11,30,31,5,153,13,5,9,5,4
	dc.b	20,5,11,4,20,5,138,13,5,9,5,4,20,5,11,4,3,6,3,7,17,36,5,24
	dc.b	36,8,35,7,6,6,6,14,14,3,6,23,5,6,6,3,58,6,7,6,7,7,7,10
	dc.b	17,16,17,31,8,11,6,15,10,21,7,3,6,4,3,6,7,20,18,15,6,9,24,7
	dc.b	7,7,17,9,12,3,5,26,28,9,16,25,9,11,27,9,9,6,16,11,8,4,13,15
	dc.b	11,8,4,15,5,12,12,11,11,4,17,4,14,15,3,5,22,6,11,7,4,11,6,13
	dc.b	12,14,4,5,7,13,6,10,14,9,4,3,7,7,3,7,26,5,34,59,8,90,106,6
	dc.b	25,28,3,14,3,5,3,3,6,4,3,6,4,3,6,4,7,57,4,48,4,60,9,103
	dc.b	7,8,12,6,4,7,45,27,36,3,3,5,3,13,18,14,18,12,10,6,7,14,10,13
	dc.b	3,6,7,4,3,45,75,235,4,39,4,26,26,33,34,30,31,40,3,9,17,11,5,7
	dc.b	7,14,26,17,20,18,18,5,3,7,14,4,11,35,3,3,5,3,21,14,41,45,7,23
	dc.b	18,13,3,10,21,24,14,10,25,23,3,45,18,7,4,3,13,8,9,29,8,8,14,16
	dc.b	9,8,53,21,24,16,18,14,3,3,36,6,5,4,3,6,14,7,6,3,14,12,9,15
	dc.b	3,10,7,4,6,6,3,14,14,15,8,9,12,6,5,40,13,6,3,3,7,8,7,11
	dc.b	3,8,4,7,55,9,7,4,13,7,5,8,11,3,8,5,6,11,3,14,9,6,10,3
	dc.b	14,9,4,3,3,14,3,15,8,4,3,3,14,3,5,9,16,10,7,4,3,5,3,14
	dc.b	9,11,4,11,4,3,8,111,9,14,9,26,23,15,21,15,15,9,8,6,12,8,6,32
	dc.b	8,14,15,15,9,8,6,8,8,4,20,7,13,4,12,4,18,3,5,16,4,3,16,3
	dc.b	3,31,3,34,10,27,7,29,3,6,32,3,34,10,27,7,4,20,7,7,9,17,26,7
	dc.b	20,4,10,4,5,22,7,11,15,16,7,7,3,29,3,17,7,7,10,7,4,11,3,7
	dc.b	7,4,17,3,6,4,10,3,6,4,10,3,6,4,10,3,6,4,10,12,7,3,6,4
	dc.b	10,3,17,3,40,7,9,10,13,15,9,30,30,18,14,14,9,38,39,8,4,10,42,14
	dc.b	12,8,4,21,8,4,26,6,4,10,14,9,8,7,6,4,26,8,5,16,39,17,7,4
	dc.b	14,6,4,3,7,7,5,7,4,25,16,53,31,51,9,6,10,4,6,4,17,4,24,3
	dc.b	5,4,3,12,5,6,16,6,6,6,7,4,11,14,5,15,9,15,14,7,27,6,4,8
	dc.b	14,17,15,9,8,15,14,32,6,9,6,4,20,13,5,5,3,13,7,3,15,9,6,3
	dc.b	15,23,3,31,10,18,7,4,6,4,34,40,58,3,3,5,3,13,22,12,12,6,17,8
	dc.b	4,12,8,10,9,9,9,9,11,9,12,9,4,20,35,24,9,20,5,18,8,3,6,4
	dc.b	5,3,6,4,6,4,6,4,5,14,9,5,8,15,8,11,6,12,8,4,8,45,8,6
	dc.b	14,22,3,6,3,3,17,6,15,6,6,3,3,5,3,15,3,5,3,12,9,6,9,21
	dc.b	17,7,6,6,22,3,5,3,5,9,11,6,14,3,5,3,7,8,8,4,6,4,6,4
	dc.b	6,4,9,4,9,4,9,4,9,4,14,9,4,20,4,14,4,14,4,3,3,5,3,5
	dc.b	3,14,4,5,28,3,8,28,3,10,6,14,5,6,4,20,4,11,3,5,3,6,4,3
	dc.b	3,5,3,5,6,7,4,5,3,5,52,9,27,7,20,9,20,17,15,10,22,5,6,14
	dc.b	8,14,23,11,17,17,6,15,7,14,19,16,10,4,7,13,7,13,5,28,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,12,5
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,5,5,5,28,3,3,15,12,3,3,3,14,3,5,6,4,7,14,9,7,7,12
	dc.b	17,28,28,3,3,3,3,35,3,5,14,3,5,6,4,3,3,3,3,5,3,6,4,3
	dc.b	3,6,4,3,3,5,3,6,4,3,3,6,4,3,3,6,4,3,3,6,4,3,3,6
	dc.b	4,6,4,5,5,3,3,6,20,8,4,5,5,14,15,7,14,9,6,6,8,4,5,6
	dc.b	4,6,4,18,9,4,6,4,6,4,3,12,8,4,7,5,3,3,6,12,3,5,3,3
	dc.b	14,4,5,3,6,4,3,5,3,3,6,4,15,7,40,6,4,6,14,9,7,17,21,9
	dc.b	7,8,7,4,6,4,6,4,17,28,6,4,3,17,28,3,14,9,4,91,5,42,3,3
	dc.b	6,4,5,3,5,3,3,3,8,5,3,10,10,14,13,26,7,8,11,16,17,36,31,18
	dc.b	12,5,7,8,21,17,37,8,14,5,6,4,3,6,4,3,3,6,7,14,17,6,6,4
	dc.b	3,6,4,3,3,6,7,6,14,17,6,9,4,6,14,3,10,6,5,3,5,7,4,6
	dc.b	5,3,14,3,10,6,12,6,3,6,4,3,3,32,14,9,4,15,9,4,22,7,11,15
	dc.b	7,9,4,12,8,8,11,17,10,11,100,77,21,7,3,0,0,88,14,18,11,14,15,7
	dc.b	6,14,8,33,14,6,14,8,14,19,19,14,9,13,7,8,13,7,6,8,6,27,23,15
	dc.b	4,20,15,4,67,21,16,4,14,16,8,8,8,8,28,18,18,15,19,19,19,12,21,11
	dc.b	11,11,11,11,11,11,33,39,18,18,34,22,39,17,39,16,22,20,27,26,37,19,19,80
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,15,11,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,5,5,15,11,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,11,5
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	15,11,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,15,11,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,5,10,5,5,5,5,5,5,5,5,5,5,5,5,5,5,15,4,15,11,5,5
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,17,33,62,7,85,98,31,16,22,10,26
	dc.b	15,23,6,55,40,5,3,9,8,130,37,10,61,6,4,6,8,6,10,8,4,6,5,33
	dc.b	13,16,16,20,6,14,16,6,12,6,12,5,7,18,15,8,4,6,5,13,10,4,3,4
	dc.b	3,12,5,4,12,5,3,4,12,5,4,15,5,3,4,3,3,4,72,3,47,6,11,40
	dc.b	6,6,13,99,8,19,9,3,6,5,40,6,15,3,47,6,62,41,6,6,13,99,8,30
	dc.b	7,19,9,3,6,7,14,59,57,8,19,9,3,6,36,7,3,57,8,19,9,3,6,6
	dc.b	15,13,10,5,34,6,41,4,8,6,9,3,47,6,6,13,9,51,6,69,4,8,6,45
	dc.b	13,25,16,25,16,22,15,10,58,15,15,15,15,15,6,4,4,10,6,8,10,6,18,10
	dc.b	14,88,19,10,14,19,9,30,3,15,9,34,19,41,9,24,9,32,17,10,10,8,4,3
	dc.b	28,3,15,19,9,4,3,4,15,5,4,15,5,11,4,15,16,7,7,9,7,13,14,9
	dc.b	31,10,13,6,4,6,13,13,4,16,3,3,14,13,4,14,4,13,4,14,4,14,4,14
	dc.b	4,13,4,14,4,14,4,14,4,14,4,13,4,14,4,14,4,15,4,14,4,14,4,13
	dc.b	4,14,4,15,4,13,4,14,4,15,4,14,4,14,4,15,4,15,4,15,4,15,4,15
	dc.b	4,15,4,15,4,3,5,4,13,5,3,13,17,5,7,29,5,4,3,96,21,31,35,23
	dc.b	8,7,4,3,13,14,5,3,9,17,12,5,10,9,4,4,46,15,11,10,7,11,5,6
	dc.b	11,5,15,8,8,14,12,5,10,5,3,15,12,8,4,3,4,7,4,42,24,5,7,4
	dc.b	9,7,4,7,5,3,3,15,24,15,9,16,13,11,11,4,6,11,7,18,8,4,3,9
	dc.b	12,4,4,3,3,15,7,4,3,9,7,13,13,10,11,10,11,15,11,13,9,14,11,13
	dc.b	9,14,12,14,11,15,6,12,21,5,9,7,13,14,9,11,10,11,4,10,14,11,15,6
	dc.b	12,21,5,4,20,15,22,49,18,15,19,3,4,125,27,26,36,33,24,14,17,39,17,19
	dc.b	18,10,4,9,21,12,9,9,13,7,10,10,13,7,11,10,9,7,4,6,9,15,6,24
	dc.b	13,7,7,7,21,13,10,16,5,13,10,5,3,5,12,7,4,3,80,21,5,13,21,17
	dc.b	9,14,9,52,7,15,8,4,13,8,4,13,8,10,8,15,5,12,54,9,7,4,6,5
	dc.b	3,6,4,3,4,3,6,4,3,4,3,6,4,3,7,7,4,6,8,7,4,6,8,7
	dc.b	4,6,8,7,4,6,8,7,4,6,8,7,4,6,8,7,4,6,8,7,4,6,5,6
	dc.b	4,3,4,6,4,3,4,6,4,3,4,6,4,3,4,28,11,9,4,3,4,8,3,21
	dc.b	16,18,16,13,10,16,16,9,4,6,4,6,8,4,6,4,6,8,4,6,4,6,8,4
	dc.b	6,4,6,5,3,6,4,3,4,3,6,4,3,4,3,6,4,3,4,3,6,4,3,4
	dc.b	3,6,4,3,4,3,6,4,3,7,10,7,4,3,4,9,7,4,3,4,3,6,4,3
	dc.b	4,3,6,4,3,4,3,6,4,3,4,15,10,7,4,3,4,3,6,4,3,6,4,10
	dc.b	4,6,11,4,8,14,14,41,10,29,6,5,9,47,10,14,10,5,35,21,9,10,11,17
	dc.b	21,4,20,10,5,19,15,21,17,8,4,15,8,4,6,58,13,10,5,16,5,13,4,6
	dc.b	16,15,54,13,10,15,10,9,6,16,11,6,18,9,4,17,15,27,7,11,12,12,4,3
	dc.b	7,10,7,4,6,8,27,10,14,8,14,5,19,8,4,6,8,4,15,19,10,7,4,6
	dc.b	8,4,15,5,17,19,8,4,6,71,14,15,20,33,12,8,70,16,17,5,5,38,20,15
	dc.b	5,6,4,6,21,37,18,15,5,13,7,4,6,8,10,6,13,7,4,5,3,6,14,8
	dc.b	10,3,10,15,16,14,9,4,3,21,3,15,22,7,11,14,15,9,17,4,7,7,12,4
	dc.b	7,7,3,32,19,14,15,17,15,17,8,8,6,7,11,8,16,15,5,8,7,59,6,12
	dc.b	5,23,15,17,19,3,8,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	5,5,5,31,4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,9
	dc.b	4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,9,4,3,3,4,3,3
	dc.b	14,7,4,3,17,3,9,4,3,17,3,9,4,3,17,3,9,4,3,17,3,9,4,3
	dc.b	9,17,3,7,4,3,17,3,9,4,3,17,3,9,4,3,17,3,3,20,11,4,3,11
	dc.b	13,6,4,3,7,10,7,4,6,5,3,6,4,3,4,3,6,4,3,4,3,6,4,3
	dc.b	4,7,4,16,15,10,4,3,4,8,6,4,27,26,21,3,6,7,9,7,9,19,8,4
	dc.b	6,4,8,6,18,8,4,3,3,166,5,5,5,5,5,5,5,5,5,5,5,5,5,5
	dc.b	44,34,69,71,84,5,5,5,5,5,5,5,5,5,5,5,5,5,5,50,46,71,72,0
	dc.b	26,14,131,30,77,64,13,14,58,13,32,17,31,22,22,21,22,41,15,12,4,60,19,0
	dc.b	0,218,16,114,16,41,11,4,38,11,4,53,55,73,51,40,36,51,42,7,55,22,40,20
	dc.b	4,45,4,36,4,68,4,24,4,17,4,68,4,24,4,60,4,38,27,27,7,41,27,4
	dc.b	30,4,24,4,17,4,38,33,4,30,4,17,4,38,27,27,7,43,36,4,30,4,24,4
	dc.b	17,4,41,47,46,18,10,3,32,9,10,3,32,9,10,3,32,9,10,3,6,8,49,11
	dc.b	4,28,67,81,9,26,9,4,45,13,4,45,13,4,45,13,4,45,15,4,13,4,8,9
	dc.b	9,8,12,13,13,13,10,12,14,11,9,15,12,6,10,4,11,15,5,3,10,29,18,28
	dc.b	27,10,33,18,9,7,16,19,8,8,19,27,17,17,39,19,8,23,8,17,18,17,13,12
	dc.b	10,22,11,10,22,27,45,45,8,7,7,7,28,8,7,7,7,28,8,7,28,29,18,5
	dc.b	11,15,5,7,6,15,9,8,15,15,10,9,9,11,9,9,20,20,9,9,9,34,9,10
	dc.b	8,20,9,33,39,18,17,16,15,34,31,39,31,31,31,39,31,31,45,11,60,73,49,51
	dc.b	19,32,17,32,19,30,19,44,16,33,19,30,18,50,6,48,6,40,14,32,12,13,12,30
	dc.b	18,8,14,32,12,13,57,27,22,22,22,8,27,22,22,22,22,22,22,49,4,48,4,48
	dc.b	4,48,4,48,4,48,4,48,4,48,4,48,4,27,6,0,83,7,11,99,17,16,17,11
	dc.b	16,11,10,14,16,18,19,16,19,11,18,11,10,14,16,22,19,16,19,11,18,11,10,14
	dc.b	16,18,21,16,21,11,20,11,10,14,16,72,17,16,15,16,15,10,16,17,11,17,19,16
	dc.b	15,16,15,10,18,19,11,21,19,16,15,16,15,10,18,19,11,17,21,16,15,16,15,10
	dc.b	20,21,11,88,71,18,16,18,13,17,13,13,22,20,18,20,13,19,13,15,47,18,13,18
	dc.b	8,17,8,7,11,15,15,20,13,20,8,19,8,7,11,15,47,18,13,12,15,12,7,15
	dc.b	18,8,14,20,13,12,15,12,7,17,20,8,39,11,14,46,18,13,18,8,17,8,7,11
	dc.b	15,15,20,13,20,8,19,8,7,11,15,40,11,14,46,18,13,12,15,12,7,15,18,8
	dc.b	14,20,13,12,15,12,7,17,20,8,90,51,12,13,11,16,4,11,0,168,201,38,241,10
	dc.b	22,10,57,172,0,97,53,6,29,12,3,6,41,4,3,69,55,3,98,40,3,37,55,3
	dc.b	39,53,6,41,3,6,54,3,250,58,169,34,57,31
relocations_end:

block9:
	dc.b	'~',$1d,$e0,'GL2',$17,$03,$00,'AT@`',$c9,'m',$00
	dc.b	$00,$ff,$00,$00,$00,$00,$00,$c0,'g@',$08,'@',$00,$02,$91,$00
	dc.b	'` ',$13,$04,$0c,$00,$00,$00
block9_end:
data_end:

	end
