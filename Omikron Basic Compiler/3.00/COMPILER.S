; COMPILER.PRG  -  OMIKRON.BASIC Compiler V3.00
;
; Devpac source of the compiler, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives COMPILER.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o COMPILER.PRG COMPILER.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB_3 (OMIKRON.BASLIB 3.00); from the compiler disk.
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
	dc.b	'BASLIB_3',$00,$00,$00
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
	dc.l	$3a0
	dc.l	$4e
	dc.l	$4c
	dc.l	block9_end-block9		; block 9
	dc.l	$166				; the offset in the code after END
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
	move.l	d0,-$7c86(a6)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	dc.w	$90bc,$0000,$0400		; sub.l	#$400,d0
	move.l	d0,-$7c7a(a6)
line_3:
	move.l	#$12137,-$7c56(a6)
	move.l	#$29a217ff,-$7c52(a6)
line_4:
	lea	(HILFE-code).l,a0
	jsr	$1700(a5)
line_5:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'Serial # '
	lea	-$7c04(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,'OMIKRON.BASIC Compiler V3.00',$00
	lea	-$7bfe(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_6:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.w	-$7bfa(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_000f0
c_000d0:
	lea	-$7bfe(a6),a2
	move.l	-$7fda(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	add.l	d0,-$7c52(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_000f0:
	cmp.l	a3,d0
	ble.w	c_000d0
	movea.l	(sp)+,a3
line_7:
	move.l	-$7c56(a6),d0
	jsr	$1528(a5)			; HEX$
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_0010e
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_0010e:
	lea	-$7c0a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#64,d0
	sub.l	d0,-$7c52(a6)
line_8:
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
line_10:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$00
	lea	-$7c10(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_11:
	moveq	#64,d0
	move.l	d0,-$7cfe(a6)
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	move.l	d0,-$7d7a(a6)
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,-$7d06(a6)
line_12:
	bra.w	line_14
	dc.w	$0000,$017e			; ori.b	#$7e,d0
	move.l	#$10008,d0
	jsr	$13b8(a5)
	jmp	(c_00182-code).l
line_14:
	bra.w	line_15
	dc.w	$0000,$0196			; ori.b	#$96,d0
c_00182:
	move.l	#$1f818,d0
	jsr	$13b8(a5)
	jmp	(c_0019a-code).l
line_15:
	bra.w	line_16
	dc.w	$0000,$01ae			; ori.b	#$ae,d0
c_0019a:
	move.l	#$1c79f,d0
	jsr	$13b8(a5)
	jmp	(c_001b2-code).l
line_16:
	bra.w	line_17
	dc.w	$0000,$01c4			; ori.b	#$c4,d0
c_001b2:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_001c8-code).l
line_17:
	bra.w	line_18
	dc.w	$0000,$01dc			; ori.b	#$dc,d0
c_001c8:
	move.l	#$18086,d0
	jsr	$13b8(a5)
	jmp	(c_001e0-code).l
line_18:
	bra.w	line_19
	dc.w	$0000,$01f4			; ori.b	#$f4,d0
c_001e0:
	move.l	#$10009,d0
	jsr	$13b8(a5)
	jmp	(c_001f8-code).l
line_19:
	bra.w	line_20
	dc.w	$0000,$020a			; ori.b	#$a,d0
c_001f8:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0020e-code).l
line_20:
	bra.w	line_21
	dc.w	$0000,$0222			; ori.b	#$22,d0
c_0020e:
	move.l	#$1ff02,d0
	jsr	$13b8(a5)
	jmp	(c_00226-code).l
line_21:
	bra.w	line_22
	dc.w	$0000,$023a			; ori.b	#$3a,d0
c_00226:
	move.l	#$1000c,d0
	jsr	$13b8(a5)
	jmp	(c_0023e-code).l
line_22:
	bra.w	line_23
	dc.w	$0000,$0252			; ori.b	#$52,d0
c_0023e:
	move.l	#$1fc0f,d0
	jsr	$13b8(a5)
	jmp	(c_00256-code).l
line_23:
	bra.w	line_24
	dc.w	$0000,$026a			; ori.b	#$6a,d0
c_00256:
	move.l	#$1ffff,d0
	jsr	$13b8(a5)
	jmp	(c_0026e-code).l
line_24:
	bra.w	line_25
	dc.w	$0000,$0282			; ori.b	#$82,d0
c_0026e:
	move.l	#$18fff,d0
	jsr	$13b8(a5)
	jmp	(c_00286-code).l
line_25:
	bra.w	line_26
	dc.w	$0000,$0298			; ori.b	#$98,d0
c_00286:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0029c-code).l
line_26:
	bra.w	line_27
	dc.w	$0000,$02ae			; ori.b	#$ae,d0
c_0029c:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002b2-code).l
line_27:
	bra.w	line_28
	dc.w	$0000,$02c6			; ori.b	#$c6,d0
c_002b2:
	move.l	#$10058,d0
	jsr	$13b8(a5)
	jmp	(c_002ca-code).l
line_28:
	bra.w	line_29
	dc.w	$0000,$02dc			; ori.b	#$dc,d0
c_002ca:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002e0-code).l
line_29:
	bra.w	line_30
	dc.w	$0000,$02f2			; ori.b	#$f2,d0
c_002e0:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002f6-code).l
line_30:
	bra.w	line_31
	dc.w	$0000,$0308			; ori.b	#$8,d0
c_002f6:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0030c-code).l
line_31:
	bra.w	line_32
	dc.w	$0000,$031e			; ori.b	#$1e,d0
c_0030c:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00322-code).l
line_32:
	bra.w	line_33
	dc.w	$0000,$0334			; ori.b	#$34,d0
c_00322:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00338-code).l
line_33:
	bra.w	line_36
	dc.w	$0000,$0402			; ori.b	#$2,d0
c_00338:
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
	jmp	(c_00406-code).l
line_36:
	bra.w	line_37
	dc.w	$0000,$04d0			; ori.b	#$d0,d0
c_00406:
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
	jmp	(c_004d4-code).l
line_37:
	bra.w	line_38
	dc.w	$0000,$059e			; ori.b	#$9e,d0
c_004d4:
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
	jmp	(c_005a2-code).l
line_38:
	bra.w	line_39
	dc.w	$0000,$066c			; ori.b	#$6c,d0
c_005a2:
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
	jmp	(c_00670-code).l
line_39:
	bra.w	line_40
	dc.w	$0000,$073a			; ori.b	#$3a,d0
c_00670:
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
	jmp	(c_0073e-code).l
line_40:
	bra.w	line_41
	dc.w	$0000,$0808			; ori.b	#$8,d0
c_0073e:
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
	jmp	(c_0080c-code).l
line_41:
	bra.w	line_42
	dc.w	$0000,$08d6			; ori.b	#$d6,d0
c_0080c:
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
	jmp	(c_008da-code).l
line_42:
	bra.w	line_43
	dc.w	$0000,$09a4			; ori.b	#$a4,d0
c_008da:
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
	jmp	(c_009a8-code).l
line_43:
	bra.w	line_44
	dc.w	$0000,$0a72			; ori.b	#$72,d0
c_009a8:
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
	jmp	(c_00a76-code).l
line_44:
	bra.w	line_45
	dc.w	$0000,$0b40			; ori.b	#$40,d0
c_00a76:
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
	jmp	(c_00b44-code).l
line_45:
	bra.w	line_46
	dc.w	$0000,$0bae			; ori.b	#$ae,d0
c_00b44:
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
	jmp	(c_00bb2-code).l
line_46:
	bra.w	line_49
	dc.w	$0000,$0bc2			; ori.b	#$c2,d0
c_00bb2:
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00bc6-code).l
line_49:
	bra.w	line_50
	dc.w	$0000,$0bdc			; ori.b	#$dc,d0
c_00bc6:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_00be0-code).l
line_50:
	bra.w	line_51
	dc.w	$0000,$0c26			; ori.b	#$26,d0
c_00be0:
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
	jmp	(c_00c2a-code).l
line_51:
	bra.w	line_52
	dc.w	$0000,$0cc4			; ori.b	#$c4,d0
c_00c2a:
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
	jmp	(c_00cc8-code).l
line_52:
	bra.w	line_53
	dc.w	$0000,$0d38			; ori.b	#$38,d0
c_00cc8:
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
	jmp	(c_00d3c-code).l
line_53:
	bra.w	line_54
	dc.w	$0000,$0de8			; ori.b	#$e8,d0
c_00d3c:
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
	jmp	(c_00dec-code).l
line_54:
	bra.w	line_55
	dc.w	$0000,$0eaa			; ori.b	#$aa,d0
c_00dec:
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
	jmp	(c_00eae-code).l
line_55:
	bra.w	line_56
	dc.w	$0000,$0f78			; ori.b	#$78,d0
c_00eae:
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
	jmp	(c_00f7c-code).l
line_56:
	bra.w	line_57
	dc.w	$0000,$1004			; ori.b	#$4,d0
c_00f7c:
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
	jmp	(c_01008-code).l
line_57:
	bra.w	line_59
	dc.w	$0000,$1078			; ori.b	#$78,d0
c_01008:
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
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
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_0107c-code).l
line_59:
	bra.w	line_66
	dc.w	$0000,$1146			; ori.b	#$46,d0
c_0107c:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#6,d0
	jsr	$13b8(a5)
	moveq	#10,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#4,d0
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
	jmp	(c_0114a-code).l
line_66:
	bra.w	line_68
	dc.w	$0000,$115a			; ori.b	#$5a,d0
c_0114a:
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_0115e-code).l
line_68:
	bra.w	line_69
	dc.w	$0000,$1174			; ori.b	#$74,d0
c_0115e:
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_01178-code).l
line_69:
	bra.w	line_70
	dc.w	$0000,$11c0			; ori.b	#$c0,d0
c_01178:
	move.l	-$7fc2(a6),d0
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
	jmp	(c_011c4-code).l
line_70:
	bra.w	line_71
	dc.w	$0000,$125e			; ori.b	#$5e,d0
c_011c4:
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
	jmp	(c_01262-code).l
line_71:
	bra.w	line_72
	dc.w	$0000,$12d0			; ori.b	#$d0,d0
c_01262:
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
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_012d4-code).l
line_72:
	bra.w	line_73
	dc.w	$0000,$139c			; ori.b	#$9c,d0
c_012d4:
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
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
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	jmp	(c_013a0-code).l
line_73:
	bra.w	line_74
	dc.w	$0000,$1478			; ori.b	#$78,d0
c_013a0:
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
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
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_0147c-code).l
line_74:
	bra.w	line_75
	dc.w	$0000,$154c			; ori.b	#$4c,d0
c_0147c:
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
	move.l	-$7fbe(a6),d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	move.l	-$7fbe(a6),d0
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
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	jmp	(c_01550-code).l
line_75:
	bra.w	line_78
	dc.w	$0000,$1560			; ori.b	#$60,d0
c_01550:
	moveq	#71,d0
	jsr	$13b8(a5)
	jmp	(c_01564-code).l
line_78:
	bra.w	line_79
	dc.w	$0000,$15e8			; ori.b	#$e8,d0
c_01564:
	move.l	#$102,d0
	jsr	$13b8(a5)
	move.l	-$7fe2(a6),d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	move.l	#$ffff2a6f,d0
	jsr	$13b8(a5)
	move.l	#$44dfa,d0
	jsr	$13b8(a5)
	move.l	#$fffa284f,d0
	jsr	$13b8(a5)
	move.l	#$47fa00eb,d0
	jsr	$13b8(a5)
	move.l	#$6144538b,d0
	jsr	$13b8(a5)
	move.l	#$16bc005c,d0
	jsr	$13b8(a5)
	move.l	#$613c558b,d0
	jsr	$13b8(a5)
	move.l	#$36bc433a,d0
	jsr	$13b8(a5)
	jmp	(c_015ec-code).l
line_79:
	bra.w	line_80
	dc.w	$0000,$1650			; ori.b	#$50,d0
c_015ec:
	move.l	#$61345213,d0
	jsr	$13b8(a5)
	move.l	#$c130051,d0
	jsr	$13b8(a5)
	move.l	#$66f636bc,d0
	jsr	$13b8(a5)
	move.l	#$2e2e6126,d0
	jsr	$13b8(a5)
	move.l	#$36bc413a,d0
	jsr	$13b8(a5)
	move.l	#$61202d7c,d0
	jsr	$13b8(a5)
	move.l	#$20200842,d0
	jsr	$13b8(a5)
	move.l	#$f4a00a,d0
	jsr	$13b8(a5)
	move.l	#$487a00a8,d0
	jsr	$13b8(a5)
	jmp	(c_01654-code).l
line_80:
	bra.w	line_81
	dc.w	$0000,$16b8			; ori.b	#$b8,d0
c_01654:
	move.l	#$3f3c0009,d0
	jsr	$13b8(a5)
	move.l	#$4e415157,d0
	jsr	$13b8(a5)
	move.l	#$4e412ebc,d0
	jsr	$13b8(a5)
	move.l	#$4cfff5,d0
	jsr	$13b8(a5)
	move.l	#$4e414267,d0
	jsr	$13b8(a5)
	move.l	#$2f0b3f3c,d0
	jsr	$13b8(a5)
	move.l	#$3d4e41,d0
	jsr	$13b8(a5)
	move.l	#$508f2e00,d0
	jsr	$13b8(a5)
	move.l	#$6a024e75,d0
	jsr	$13b8(a5)
	jmp	(c_016bc-code).l
line_81:
	bra.w	line_82
	dc.w	$0000,$172a			; ori.b	#$2a,d0
c_016bc:
	move.l	#$48567c1c,d0
	jsr	$13b8(a5)
	move.l	#$2f063f07,d0
	jsr	$13b8(a5)
	move.l	#$3f3c003f,d0
	jsr	$13b8(a5)
	move.l	#$4e41b086,d0
	jsr	$13b8(a5)
	move.l	#$66bc226e,d0
	jsr	$13b8(a5)
	move.l	#$247ed,d0
	jsr	$13b8(a5)
	move.l	#$c26c9,d0
	jsr	$13b8(a5)
	move.l	#$d3ce2053,d0
	jsr	$13b8(a5)
	move.l	#$26c92449,d0
	jsr	$13b8(a5)
	move.l	#$201bd5c0,d0
	jsr	$13b8(a5)
	jmp	(c_0172e-code).l
line_82:
	bra.w	line_83
	dc.w	$0000,$1792			; ori.b	#$92,d0
c_0172e:
	move.l	#$268ad3c0,d0
	jsr	$13b8(a5)
	move.l	#$d1c0e488,d0
	jsr	$13b8(a5)
	move.l	#$64023320,d0
	jsr	$13b8(a5)
	move.l	#$e2886402,d0
	jsr	$13b8(a5)
	move.l	#$2320e288,d0
	jsr	$13b8(a5)
	move.l	#$640a6004,d0
	jsr	$13b8(a5)
	move.l	#$23202320,d0
	jsr	$13b8(a5)
	move.l	#$23202320,d0
	jsr	$13b8(a5)
	move.l	#$51c8fff6,d0
	jsr	$13b8(a5)
	jmp	(c_01796-code).l
line_83:
	bra.w	line_84
	dc.w	$0000,$17fa			; ori.b	#$fa,d0
c_01796:
	move.l	#$41fa000e,d0
	jsr	$13b8(a5)
	move.l	#$224a703f,d0
	jsr	$13b8(a5)
	move.l	#$22d851c8,d0
	jsr	$13b8(a5)
	move.l	#$fffc4ed2,d0
	jsr	$13b8(a5)
	move.l	#$2f4e0008,d0
	jsr	$13b8(a5)
	move.l	#$2f6e0002,d0
	jsr	$13b8(a5)
	move.l	#$44e41,d0
	jsr	$13b8(a5)
	move.l	#$90ad000c,d0
	jsr	$13b8(a5)
	move.l	#$66103f07,d0
	jsr	$13b8(a5)
	jmp	(c_017fe-code).l
line_84:
	bra.w	line_85
	dc.w	$0000,$1858			; ori.b	#$58,d0
c_017fe:
	move.l	#$3f3c003e,d0
	jsr	$13b8(a5)
	move.l	#$4e414a80,d0
	jsr	$13b8(a5)
	move.l	#$6b042e4c,d0
	jsr	$13b8(a5)
	move.l	#$4ed64eee,d0
	jsr	$13b8(a5)
	move.l	#$341b45,d0
	jsr	$13b8(a5)
	move.l	#$43414e27,d0
	jsr	$13b8(a5)
	move.l	#$54204c4f,d0
	jsr	$13b8(a5)
	move.l	#$41442020,d0
	jsr	$13b8(a5)
	jmp	(c_0185c-code).l
line_85:
	bra.w	line_86
	dc.w	$0002,$20cc			; ori.b	#$cc,d2
c_0185c:
	move.l	#$74f15,d0
	move.l	-$7d5e(a6),d1
	and.l	d0,d1
	move.l	#$34013,d2
	move.l	-$7d5e(a6),d0
	not.l	d0
	and.l	d2,d0
	or.l	d1,d0
	dc.w	$d0bc,$203f,$0140		; add.l	#$203f0140,d0
	jsr	$13b8(a5)
	move.l	#$4c49425f,d0
	jsr	$13b8(a5)
	move.l	#$33000000,d0
	jsr	$13b8(a5)
	jmp	(c_220d0-code).l
line_86:
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$840c,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$8410,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$8414,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8418,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$841c,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#10,d0
	move.l	d0,-(sp)
	move.w	#$844c,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_87:
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8420,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8424,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#127,d0
	move.l	d0,-(sp)
	move.w	#$8428,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$842c,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8430,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#32,d0
	move.l	d0,-(sp)
	move.w	#$8434,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$8450,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$8408,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_88:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01a3a
c_019fc:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7eb2(a6)
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	moveq	#16,d0
	move.l	-$7fe2(a6),d1
	lsl.l	d0,d1
	move.l	-$7eb2(a6),d2
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7bf8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01a3a:
	cmp.l	a3,d0
	ble.w	c_019fc
	movea.l	(sp)+,a3
line_89:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01a9c
c_01a5a:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	movea.l	-$7bf4(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	movea.l	-$7bf0(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01a9c:
	cmp.l	a3,d0
	ble.w	c_01a5a
	movea.l	(sp)+,a3
line_90:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01b06
c_01abc:
	movea.l	-$7bf0(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01aea
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bec(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_01afc
c_01aea:
	movea.l	-$7bec(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.l	d0,(a2)
c_01afc:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01b06:
	cmp.l	a3,d0
	ble.w	c_01abc
	movea.l	(sp)+,a3
line_91:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#16,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01b46
c_01b22:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	movea.l	-$7be8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01b46:
	cmp.l	a3,d0
	ble.w	c_01b22
	movea.l	(sp)+,a3
	movea.l	-$7be8(a6),a0
	lea	$240(a0),a0
	moveq	#1,d0
	move.l	d0,(a0)
line_92:
	moveq	#112,d0
	add.w	d0,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01b96
c_01b72:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	movea.l	-$7be8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01b96:
	cmp.l	a3,d0
	ble.w	c_01b72
	movea.l	(sp)+,a3
line_93:
	moveq	#-1,d0
	move.l	d0,-$7fc2(a6)
	moveq	#-2,d0
	move.l	d0,-$7fbe(a6)
line_94:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01bf4
c_01bc0:
	movea.l	-$7bf0(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01bea
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7be4(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_01bea:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01bf4:
	cmp.l	a3,d0
	ble.w	c_01bc0
	movea.l	(sp)+,a3
line_95:
	moveq	#0,d0
	move.l	d0,-$7fba(a6)
	moveq	#1,d0
	move.l	d0,-$7fb6(a6)
	moveq	#2,d0
	move.l	d0,-$7fb2(a6)
	moveq	#3,d0
	move.l	d0,-$7fae(a6)
	moveq	#4,d0
	move.l	d0,-$7faa(a6)
	moveq	#5,d0
	move.l	d0,-$7fa6(a6)
	moveq	#6,d0
	move.l	d0,-$7fa2(a6)
	moveq	#7,d0
	move.l	d0,-$7f9e(a6)
line_97:
	moveq	#8,d0
	move.l	d0,-$7f9a(a6)
	moveq	#9,d0
	move.l	d0,-$7f96(a6)
	moveq	#10,d0
	move.l	d0,-$7f92(a6)
	moveq	#11,d0
	move.l	d0,-$7f8e(a6)
	moveq	#12,d0
	move.l	d0,-$7f86(a6)
	moveq	#13,d0
	move.l	d0,-$7f8a(a6)
	moveq	#14,d0
	move.l	d0,-$7f72(a6)
	moveq	#15,d0
	move.l	d0,-$7f82(a6)
line_98:
	moveq	#16,d0
	move.l	d0,-$7f7e(a6)
	moveq	#17,d0
	move.l	d0,-$7f7a(a6)
	moveq	#18,d0
	move.l	d0,-$7f76(a6)
	moveq	#19,d0
	move.l	d0,-$7f6e(a6)
	moveq	#20,d0
	move.l	d0,-$7f6a(a6)
	moveq	#21,d0
	move.l	d0,-$7f66(a6)
	moveq	#22,d0
	move.l	d0,-$7f52(a6)
	moveq	#23,d0
	move.l	d0,-$7f62(a6)
line_99:
	moveq	#24,d0
	move.l	d0,-$7f5e(a6)
	moveq	#25,d0
	move.l	d0,-$7f5a(a6)
	moveq	#26,d0
	move.l	d0,-$7f56(a6)
	moveq	#27,d0
	move.l	d0,-$7f4e(a6)
	moveq	#28,d0
	move.l	d0,-$7f4a(a6)
	moveq	#29,d0
	move.l	d0,-$7f46(a6)
	moveq	#30,d0
	move.l	d0,-$7f32(a6)
	moveq	#31,d0
	move.l	d0,-$7f42(a6)
line_100:
	moveq	#32,d0
	move.l	d0,-$7f3e(a6)
	moveq	#33,d0
	move.l	d0,-$7f3a(a6)
	moveq	#34,d0
	move.l	d0,-$7f36(a6)
	moveq	#35,d0
	move.l	d0,-$7f2e(a6)
	moveq	#36,d0
	move.l	d0,-$7f2a(a6)
	moveq	#37,d0
	move.l	d0,-$7f26(a6)
	moveq	#38,d0
	move.l	d0,-$7f1a(a6)
	moveq	#39,d0
	move.l	d0,-$7f22(a6)
line_101:
	moveq	#40,d0
	move.l	d0,-$7f1e(a6)
	moveq	#41,d0
	move.l	d0,-$7f12(a6)
	moveq	#42,d0
	move.l	d0,-$7f16(a6)
	moveq	#43,d0
	move.l	d0,-$7f0e(a6)
	moveq	#44,d0
	move.l	d0,-$7efe(a6)
	moveq	#45,d0
	move.l	d0,-$7f0a(a6)
	moveq	#46,d0
	move.l	d0,-$7f06(a6)
	moveq	#47,d0
	move.l	d0,-$7f02(a6)
line_102:
	moveq	#48,d0
	move.l	d0,-$7efa(a6)
	moveq	#49,d0
	move.l	d0,-$7ef6(a6)
	moveq	#50,d0
	move.l	d0,-$7ef2(a6)
	moveq	#51,d0
	move.l	d0,-$7eee(a6)
	moveq	#52,d0
	move.l	d0,-$7eea(a6)
	moveq	#53,d0
	move.l	d0,-$7ee6(a6)
	moveq	#54,d0
	move.l	d0,-$7ee2(a6)
	moveq	#55,d0
	move.l	d0,-$7d9e(a6)
line_103:
	moveq	#57,d0
	move.l	d0,-$7ede(a6)
	moveq	#58,d0
	move.l	d0,-$7eda(a6)
	moveq	#59,d0
	move.l	d0,-$7ed6(a6)
	moveq	#60,d0
	move.l	d0,-$7ed2(a6)
line_104:
	moveq	#64,d0
	move.l	d0,-$7ece(a6)
line_105:
	moveq	#0,d0
	move.l	d0,-$7eca(a6)
	moveq	#64,d0
	move.l	d0,-$7ec6(a6)
	move.l	#$80,-$7ec2(a6)
line_106:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
	move.l	#$280,-$7ebe(a6)
	move.l	#$190,-$7eba(a6)
	moveq	#1,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#4,d0
	jsr	$17a0(a5)			; FILL STYLE =
line_108:
	moveq	#0,d0
	move.b	$44c.l,d0
	subq.l	#2,d0
	bge.w	line_109
	move.l	#$c8,-$7eba(a6)
	moveq	#3,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#8,d0
	jsr	$17a0(a5)			; FILL STYLE =
line_109:
	moveq	#0,d0
	move.b	$44c.l,d0
	tst.l	d0
	bne.w	line_110
	move.l	#$140,-$7ebe(a6)
line_110:
	moveq	#66,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e9a(a6)
	move.l	-$7e9a(a6),-$7d22(a6)
	jsr	(c_21d5e-code).l
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_111:
	moveq	#-1,d0
	tst.l	d0
	beq.w	line_130
line_112:
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7c92(a6)
line_113:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7c92(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01e86
c_01e42:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7c92(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$14d8(a5)			; UPPER$
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01e86:
	cmp.l	a3,d0
	ble.w	c_01e42
	movea.l	(sp)+,a3
line_114:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21df6-code).l
	lea	-$7c34(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_115:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01eda
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01eda:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -FPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_116
	moveq	#1,d0
	move.l	d0,-$7d2e(a6)
	moveq	#0,d1
	move.w	-$7c36(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c3a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_116:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01f40
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01f40:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -CPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_117
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
	moveq	#0,d1
	move.w	-$7c36(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c3a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_117:
	move.l	$6c(a5),$68(a5)
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21df6-code).l
	lea	-$7c34(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_118:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21f30-code).l
	addq.l	#6,sp
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_119:
	moveq	#0,d0
	move.w	-$7c24(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_120
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_21d5e-code).l
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21f7c-code).l
	addq.l	#6,sp
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_120:
	move.l	-$7c92(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7d46(a6)
line_121:
	move.l	$6c(a5),$68(a5)
line_122:
	jsr	(c_22032-code).l
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_123:
	moveq	#7,d1
	moveq	#1,d0
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'SEGPTR='
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_128
line_124:
	jsr	(c_22032-code).l
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21df6-code).l
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_125:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.w	-$7c12(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_020f4
line_126:
	lea	-$7c16(a6),a2
	move.l	-$7fda(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	move.l	-$7d26(a6),d0
	move.l	d0,d2
	lsl.l	#2,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	d1,d0
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d26(a6)
	move.l	$6c(a5),$68(a5)
line_127:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_020f4:
	cmp.l	a3,d0
	ble.w	line_126
	movea.l	(sp)+,a3
line_128:
	move.l	$6c(a5),$68(a5)
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d1
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_121
	move.l	$6c(a5),$68(a5)
line_130:
	jsr	$1688(a5)			; MOUSEON
	jsr	$168c(a5)			; MOUSEOFF
line_131:
	moveq	#0,d0
	move.w	-$7c36(a6),d0
	tst.l	d0
	bne.w	line_132
	moveq	#0,d2
	moveq	#0,d3
	move.l	-$7ebe(a6),d4
	move.l	-$7eba(a6),d5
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
line_132:
	move.l	$6c(a5),$68(a5)
line_133:
	moveq	#24,d0
	moveq	#3,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	86,$1b,'b1',$1b,'c2  Dieser Compiler wurde mit dem OMIKRON.Compiler (sich selbst) ',$81,'bersetzt. ',$1b,'bo',$1b,'c0',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)

FSEL:
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.BAS'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_139:
	moveq	#0,d0
	move.w	-$7c36(a6),d0
	tst.l	d0
	bne.w	c_0223a
	jsr	$1688(a5)			; MOUSEON
	lea	-$7c40(a6),a0
	lea	-$7c3a(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	c_02240
c_0223a:
	moveq	#1,d0
	move.l	d0,-$7eb2(a6)
c_02240:
	move.l	$6c(a5),$68(a5)
	move.l	$4ba.l,d0
	move.l	d0,-$7d6a(a6)
line_140:
	moveq	#1,d1
	cmp.l	-$7eb2(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7c36(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_141
	jsr	$1390(a5)			; END
line_141:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c3a(a6),a2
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
	lea	-$7c3a(a6),a1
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
	lea	-$7c3a(a6),a1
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
	beq.w	line_143
line_142:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_21d5e-code).l
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21f7c-code).l
	addq.l	#6,sp
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jmp	(FSEL-code).l
line_143:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_149
	tst.l	-$7d2e(a6)
	bne.w	line_149
	jsr	$1688(a5)			; MOUSEON
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'[2][Wer soll die Flie',$9e,'komma-|berechnungen machen?][CPU 68000|FPU 68881]'
	moveq	#2,d2
	jsr	$17c8(a5)			; FORM_ALERT (button d2, text, result)
	move.l	d0,-$7fca(a6)
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#2,d0
	cmp.l	-$7fca(a6),d0
	ble.w	line_149
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
line_149:
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_150
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.BAS',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_150:
	move.l	$6c(a5),$68(a5)
	lea	-$7c40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21f30-code).l
	addq.l	#6,sp
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,d1
	movem.l	(sp)+,d2-d3
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c3a(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c10(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c2e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_151:
	tst.l	-$7d26(a6)
	bne.w	line_159
line_152:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#0,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$151c(a5)			; EOF
	move.l	d0,-$7fc2(a6)
	moveq	#0,d0
	jsr	$14a8(a5)			; CLOSE
	move.l	-$7fc2(a6),d0
	tst.l	d0
	beq.w	line_153
	moveq	#53,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_153:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e9a(a6),d2
	moveq	#16,d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	move.l	-$7e9a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7eae(a6)
	move.l	-$7e9a(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7eaa(a6)
	move.l	-$7e9a(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7ea6(a6)
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$000c		; add.l	#$c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7ea2(a6)
	moveq	#1,d0
	jsr	$1520(a5)			; LOF
	dc.w	$90bc,$0000,$0010		; sub.l	#$10,d0
	move.l	d0,-$7e9e(a6)
line_154:
	moveq	#24,d1
	move.l	-$7eae(a6),d2
	move.l	-$7eaa(a6),d0
	or.l	d2,d0
	move.l	-$7ea6(a6),d2
	or.l	d0,d2
	move.l	-$7ea2(a6),d0
	or.l	d2,d0
	lsr.l	d1,d0
	tst.l	d0
	beq.w	line_155
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$1b,'E? Cannot compile ASCII files',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_155:
	move.l	-$7eaa(a6),d0
	add.l	-$7eae(a6),d0
	add.l	-$7ea6(a6),d0
	add.l	-$7ea2(a6),d0
	cmp.l	-$7e9e(a6),d0
	beq.w	line_156
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	12,$1b,'E? Bad file',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_156:
	move.l	-$7eae(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	add.l	-$7eaa(a6),d0
	add.l	-$7ea6(a6),d0
	add.l	-$7ea2(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e9a(a6)
line_157:
	move.l	-$7e9a(a6),d2
	move.l	-$7e9e(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; GET channel,addr,count
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
line_158:
	bra.w	line_161
line_159:
	move.l	-$7d26(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7e9a(a6)
	move.l	-$7d26(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	-$7e9a(a6),d0
	move.l	d0,-$7eae(a6)
	move.l	-$7d26(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d26(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7eaa(a6)
line_160:
	move.l	-$7d26(a6),d1
	addq.l	#8,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d26(a6),d0
	dc.w	$d0bc,$0000,$000c		; add.l	#$c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7ea6(a6)
	move.l	-$7d26(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d26(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7ea2(a6)
line_161:
	jsr	$17d8(a5)			; CLS
	moveq	#27,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'e'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_163:
	cmpi.l	#$140,-$7ebe(a6)
	bne.w	line_164
	moveq	#0,d1
	moveq	#0,d0
	moveq	#4,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
	move.w	$ff8246.l,d0
	ext.l	d0
	move.l	d0,-$7e96(a6)
	move.w	$ff825e.l,d0
	ext.l	d0
	move.w	d0,$ff8246.l
line_164:
	moveq	#0,d1
	jsr	$13e8(a5)
	lea	-$7c04(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c0a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#13,d0
	jsr	$155c(a5)			; SPACE$
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7bfe(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$04
	jsr	$13e0(a5)
line_165:
	move.l	#$1e0,d1
	move.l	$44e.l,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$be0,d1
	move.l	$44e.l,d0
	add.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	#$a00,d0
	move.l	d0,-(sp)
	lea	c_02816(pc),a0
	moveq	#111,d2
	tst.l	d0
	bpl.s	c_027c6
	moveq	#108,d2
c_027c6:
	move.b	d2,(a0)
	move.l	-$7fe2(a6),d0
	bra.w	c_02814
c_027d0:
	move.l	-$7fe2(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7fe2(a6),d0
	dc.w	$d0bc,$0000,$009f		; add.l	#$9f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02802
c_027ee:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#-1,d0
	move.l	d0,(a0)
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_02802:
	cmp.l	a3,d0
	ble.w	c_027ee
	movea.l	(sp)+,a3
	move.l	-$7fe2(a6),d0
	add.l	(sp),d0
	move.l	d0,-$7fe2(a6)
c_02814:
	cmp.l	a3,d0
c_02816:
	bge.w	c_027d0
	addq.l	#4,sp
	movea.l	(sp)+,a3
line_166:
	move.l	-$7e9a(a6),-$7e92(a6)
	move.l	-$7eae(a6),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7e8e(a6)
	move.l	-$7eaa(a6),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e8a(a6)
	move.l	-$7ea6(a6),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e86(a6)
line_167:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compiling data...'
	jsr	$13e0(a5)
line_169:
	moveq	#2,d1
	move.l	-$7e86(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	move.w	#$8438,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_170:
	move.l	#$10000000,-$7cba(a6)
	move.l	#$20000000,-$7cbe(a6)
	move.l	#$40000000,-$7cb6(a6)
	move.l	#$8000000,-$7c82(a6)
	move.l	#$1000000,-$7e12(a6)
line_171:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e86(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_028e4
c_028c8:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cba(a6),(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_028e4:
	cmp.l	a3,d0
	ble.w	c_028c8
	movea.l	(sp)+,a3
line_172:
	move.l	-$7e8a(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e86(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02a32
line_173:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_192
line_174:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e82(a6)
line_175:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e9a(a6)
c_02934:
	move.l	-$7e9a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_176
	subq.l	#1,-$7e9a(a6)
	bra.w	c_02934
line_176:
	moveq	#6,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_179
line_177:
	addq.l	#1,-$7e7e(a6)
line_178:
	bra.w	line_192
line_179:
	moveq	#8,d0
	cmp.l	-$7e82(a6),d0
	sne	d0
	move.l	-$7e9a(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#70,d2
	sub.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e9a(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#78,d2
	sub.l	d2,d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_182
line_180:
	addq.l	#1,-$7e7a(a6)
line_181:
	bra.w	line_192
line_182:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_185
line_183:
	addq.l	#1,-$7e76(a6)
line_184:
	bra.w	line_192
line_185:
	cmpi.l	#$ff,-$7e82(a6)
	bne.w	line_186
	addq.l	#1,-$7e72(a6)
line_186:
	tst.l	-$7e82(a6)
	bne.w	line_187
	addq.l	#1,-$7e6e(a6)
line_187:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_188
	addq.l	#1,-$7e6a(a6)
line_188:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_189
	addq.l	#1,-$7e66(a6)
line_189:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_190
	addq.l	#1,-$7e62(a6)
line_190:
	moveq	#7,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_191
	addq.l	#1,-$7e5e(a6)
line_191:
	moveq	#8,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_192
	addq.l	#1,-$7e5a(a6)
line_192:
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_02a32:
	cmp.l	a3,d0
	ble.w	line_173
	movea.l	(sp)+,a3
line_197:
	move.l	-$7e76(a6),d1
	add.l	-$7e66(a6),d1
	add.l	d1,d1
	move.l	-$7e6a(a6),d2
	move.l	d2,d0
	add.l	d2,d2
	add.l	d0,d2
	move.l	-$7e6e(a6),d0
	move.l	d0,d3
	lsl.l	#2,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	add.l	-$7e62(a6),d0
	dc.w	$90bc,$0000,$3fff		; sub.l	#$3fff,d0
	ble.w	line_198
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Too many variables',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_198:
	move.l	-$7e8e(a6),d0
	sub.l	-$7e92(a6),d0
	jsr	$13a0(a5)			; long to single
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c0000000,d0
	moveq	#6,d1
	jsr	$1414(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e5e(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e7e(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e7a(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7e56(a6)
	move.l	-$7e7a(a6),d0
	add.l	-$7e7e(a6),d0
	move.l	d0,-$7e52(a6)
line_199:
	move.l	-$7e56(a6),d0
	move.l	d0,-(sp)
	move.w	#$843c,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e56(a6),d0
	move.l	d0,-(sp)
	move.w	#$8440,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	move.w	#$8444,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	move.w	#$8448,d0
	moveq	#1,d1
	move.l	#$ffff0030,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
line_200:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8e(a6),d0
	sub.l	-$7e92(a6),d0
	jsr	$13a0(a5)			; long to single
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c0000000,d0
	moveq	#6,d1
	jsr	$1414(a5)
	jsr	$13d0(a5)			; a single plus 1, minus 1
	jsr	$1398(a5)			; single to long
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02bc6
line_201:
	move.l	-$7fda(a6),d1
	move.l	d1,d0
	add.l	d1,d1
	add.l	d0,d1
	add.l	d1,d1
	move.l	-$7e92(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	movea.l	-$7bc4(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_202:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_02bc6:
	cmp.l	a3,d0
	ble.w	line_201
	movea.l	(sp)+,a3
	move.l	-$7fda(a6),-$7e4e(a6)
line_203:
	move.l	#$ffff8000,-$7e4a(a6)
line_204:
	move.l	-$7e6e(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e4a(a6),d0
	move.l	d0,-$7e46(a6)
line_205:
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e46(a6),d0
	move.l	d0,-$7e42(a6)
line_206:
	move.l	-$7e66(a6),d0
	lsl.l	#2,d0
	add.l	-$7e42(a6),d0
	move.l	d0,-$7e3e(a6)
line_207:
	move.l	-$7e62(a6),d0
	add.l	d0,d0
	add.l	-$7e3e(a6),d0
	move.l	d0,-$7e3a(a6)
line_208:
	move.l	-$7e72(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e3a(a6),d0
	move.l	d0,-$7e36(a6)
line_209:
	move.l	-$7e8a(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e86(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02f5c
c_02c4e:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fde(a6)
line_210:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_233
line_211:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fce(a6)
line_212:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e9a(a6)
c_02c8c:
	move.l	-$7e9a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_214
	subq.l	#1,-$7e9a(a6)
	bra.w	c_02c8c
line_214:
	moveq	#8,d1
	cmp.l	-$7fce(a6),d1
	sne	d1
	move.l	-$7e9a(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#70,d2
	sub.l	d2,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	-$7e9a(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#78,d2
	sub.l	d2,d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#6,d0
	cmp.l	-$7fce(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_217
line_215:
	move.l	-$7cbe(a6),d1
	move.l	-$7cb6(a6),d0
	or.l	d1,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_216:
	bra.w	line_233
line_217:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_220
line_218:
	move.l	-$7e36(a6),d1
	move.l	-$7cb6(a6),d0
	eor.l	d1,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#4,-$7e36(a6)
line_219:
	bra.w	line_233
line_220:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7cba(a6),d0
	bne.w	line_233
line_221:
	tst.l	-$7fce(a6)
	bne.w	line_222
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e4a(a6),(a2)
	moveq	#10,d0
	add.l	d0,-$7e4a(a6)
line_222:
	moveq	#1,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_223
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	addq.l	#6,-$7e46(a6)
line_223:
	moveq	#2,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_224
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e42(a6),(a2)
	addq.l	#4,-$7e42(a6)
line_224:
	moveq	#3,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_225
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e3e(a6),(a2)
	addq.l	#2,-$7e3e(a6)
line_225:
	cmpi.l	#$ff,-$7fce(a6)
	bne.w	line_226
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e3a(a6),(a2)
	addq.l	#6,-$7e3a(a6)
line_226:
	moveq	#7,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_227
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cb6(a6),(a2)
line_227:
	moveq	#8,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_233
line_228:
	move.l	-$7fda(a6),d1
	movea.l	d1,a0
	move.l	(a0),d1
	add.l	-$7e86(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_229:
	move.l	-$7e92(a6),-$7fbe(a6)
c_02e62:
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0000,$0252		; add.l	#$252,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	moveq	#0,d1
	subq.w	#1,d1
	and.l	d0,d1
	cmp.l	-$7fe2(a6),d1
	slt	d1
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0000,$0252		; add.l	#$252,d0
	cmp.l	-$7e8e(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_230
	addi.l	#$258,-$7fbe(a6)
	bra.w	c_02e62
line_230:
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0000,$0036		; add.l	#$36,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	moveq	#0,d1
	subq.w	#1,d1
	and.l	d0,d1
	cmp.l	-$7fe2(a6),d1
	slt	d1
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0000,$0036		; add.l	#$36,d0
	cmp.l	-$7e8e(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_231
	moveq	#60,d0
	add.l	d0,-$7fbe(a6)
	bra.w	line_230
line_231:
	move.l	-$7fbe(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	line_232
	addq.l	#6,-$7fbe(a6)
	bra.w	line_231
line_232:
	move.l	-$7fbe(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	d1,d0
	bne.w	c_02f40
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	line_233
c_02f40:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cb6(a6),(a2)
line_233:
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_02f5c:
	cmp.l	a3,d0
	ble.w	c_02c4e
	movea.l	(sp)+,a3
line_239:
	move.l	-$7e6e(a6),d1
	move.l	d1,d0
	lsl.l	#2,d1
	add.l	d0,d1
	add.l	d1,d1
	dc.w	$92bc,$0000,$8000		; sub.l	#$8000,d1
	cmp.l	-$7e4a(a6),d1
	seq	d1
	move.l	-$7e6a(a6),d0
	move.l	d0,d2
	add.l	d0,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	-$7e4a(a6),d0
	cmp.l	-$7e46(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_243
line_240:
	move.l	-$7e66(a6),d1
	lsl.l	#2,d1
	add.l	-$7e46(a6),d1
	cmp.l	-$7e42(a6),d1
	seq	d1
	move.l	-$7e62(a6),d0
	add.l	d0,d0
	add.l	-$7e42(a6),d0
	cmp.l	-$7e3e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_243
line_241:
	move.l	-$7e72(a6),d1
	move.l	d1,d0
	add.l	d1,d1
	add.l	d0,d1
	add.l	d1,d1
	add.l	-$7e3e(a6),d1
	cmp.l	-$7e3a(a6),d1
	seq	d1
	move.l	-$7e76(a6),d0
	lsl.l	#2,d0
	add.l	-$7e3a(a6),d0
	cmp.l	-$7e36(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_243
line_242:
	jmp	(CHECK01_-code).l
line_243:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Var count mismatch',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l

CHECK01_:
	move.l	-$7e8e(a6),d0
	sub.l	-$7e92(a6),d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$4(a0)
	move.l	-$7e5e(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$8(a0)
	move.l	-$7e6e(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$c(a0)
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$10(a0)
line_246:
	move.l	-$7e3e(a6),d0
	sub.l	-$7e46(a6),d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$14(a0)
	move.l	-$7e76(a6),d0
	lsl.l	#2,d0
	movea.l	-$7bb4(a6),a0
	move.l	d0,$18(a0)
line_247:
	moveq	#0,d1
	jsr	$13e8(a5)
line_248:
	move.l	-$7e92(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8e(a6),d0
	dc.w	$90bc,$0000,$000c		; sub.l	#$c,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_030f8
line_251:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e32(a6)
line_252:
	move.l	-$7fda(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e2e(a6)
line_253:
	move.l	-$7e2e(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	jsr	(c_1ba7c-code).l
	addq.l	#8,sp
line_256:
	move.l	-$7fda(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fda(a6)
c_030f8:
	cmp.l	a3,d0
	ble.w	line_251
	movea.l	(sp)+,a3
line_257:
	move.l	-$7e8e(a6),d0
	subq.l	#6,d0
	move.l	d0,-$7fda(a6)
line_258:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e32(a6)
line_259:
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e2e(a6)
line_260:
	move.l	-$7e2e(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	jsr	(c_1ba7c-code).l
	addq.l	#8,sp
line_261:
	moveq	#0,d0
	move.l	d0,-$7e26(a6)
line_265:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e86(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_032e8
line_266:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
line_267:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.l	-$7fe2(a6),d1
	eor.l	d0,d1
	cmp.l	-$7cb6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	tst.l	-$7fe2(a6)
	sge	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fe2(a6),d2
	and.l	d0,d2
	move.l	-$7cb6(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	tst.l	d0
	beq.w	ZEILE0
line_268:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	ZEILE0
line_269:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e82(a6)
	cmpi.l	#$ff,-$7e82(a6)
	bne.w	line_270
	moveq	#-1,d0
	move.l	d0,-$7e82(a6)
line_270:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_271:
	moveq	#6,d1
	cmp.l	-$7e82(a6),d1
	sgt	d1
	tst.l	-$7fe2(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0324c
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
	addq.l	#4,sp
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_03230
	move.w	d0,d3
c_03230:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$ce
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	beq.w	line_272
	jmp	(ZEILE0-code).l
line_272:
	move.l	$6c(a5),$68(a5)
c_0324c:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
	addq.l	#4,sp
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'0'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_273
	jmp	(ZEILE0-code).l
line_273:
	move.l	$6c(a5),$68(a5)
line_274:
	tst.l	-$7e26(a6)
	bne.w	line_275
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	32,'Undefined statement(s) or DIM',$27,'s:',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
line_275:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'; ',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)

ZEILE0:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_032e8:
	cmp.l	a3,d0
	ble.w	line_266
	movea.l	(sp)+,a3
line_280:
	move.l	-$7e26(a6),d0
	tst.l	d0
	beq.w	line_281
	jmp	(ENDE-code).l
line_281:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e56(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$7fffffff,(a2)
line_282:
	move.l	-$7c56(a6),d0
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
	move.l	-$7c52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ee88-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7c4e(a6)
	move.l	$6c(a5),$68(a5)
line_283:
	moveq	#0,d0
	move.l	d0,-$7cae(a6)
line_284:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e86(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_036d6
line_285:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	line_296
line_286:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
	addq.l	#4,sp
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_287:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MULTITASKING_ALWAYS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_288
	move.l	-$7e12(a6),d0
	addq.l	#1,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_288:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	36,'PROC MULTITASKING_BETWEEN_STATEMENTS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_289
	move.l	-$7e12(a6),d0
	addq.l	#2,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_289:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'PROC TRACE_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_290
	move.l	-$7e12(a6),d0
	addq.l	#3,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_290:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'PROC TRACE_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_291
	move.l	-$7e12(a6),d0
	addq.l	#4,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_291:
	move.l	$6c(a5),$68(a5)
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_0352e
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'PROC FPU_ERRORS_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_292
	move.l	-$7e12(a6),d0
	addq.l	#5,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_292:
	move.l	$6c(a5),$68(a5)
c_0352e:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_03580
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'PROC FPU_ERRORS_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_293
	move.l	-$7e12(a6),d0
	addq.l	#6,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_293:
	move.l	$6c(a5),$68(a5)
c_03580:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'PROC MEMORY_MOVE_BACK'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_294
	move.l	-$7e12(a6),d0
	addq.l	#7,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_294:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MEMORY_MOVE_FORWARD',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_295
	move.l	-$7e12(a6),d0
	addq.l	#8,d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_295:
	move.l	$6c(a5),$68(a5)
line_296:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	sge	d0
	ext.w	d0
	ext.l	d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	(a2),d1
	and.l	d0,d1
	move.l	-$7cbe(a6),d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_304
line_301:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_304
line_302:
	tst.l	-$7cae(a6)
	bne.w	line_303
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Warning: Unused statement(s):'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7cae(a6)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
line_303:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'; ',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_304:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_036d6:
	cmp.l	a3,d0
	ble.w	line_285
	movea.l	(sp)+,a3
line_307:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c0a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21c8e-code).l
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
	sub.l	-$7c4a(a6),d0
	cmp.l	-$7c4e(a6),d0
	beq.w	line_308
	move.l	$4.l,d0
	move.l	d0,-$7fe2(a6)
	movem.l	d6-d7/a3-a6,-(sp)
	movea.l	-$7fe2(a6),a1
	lea	$40(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d6-d7/a3-a6
line_308:
	move.l	$6c(a5),$68(a5)
	move.l	-$7e56(a6),d4
	movea.l	-$7bc4(a6),a0
	moveq	#2,d0
	jsr	$16c4(a5)			; SORT [ASC] a(n) [TO b(0)]: a's address in a0, n in d4 (one dimension), b's in a1
line_309:
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	dc.w	$90bc,$0000,$0400		; sub.l	#$400,d0
	move.l	d0,-$7e22(a6)
	move.l	-$7e22(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e1e(a6)
line_310:
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compiling line...'
	jsr	$13e8(a5)
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
	jsr	(line_351-code).l
	move.l	-$7e16(a6),-$7d16(a6)
line_311:
	move.l	-$7e22(a6),d0
	add.l	-$7e1e(a6),d0
	cmp.l	-$7e16(a6),d0
	bge.w	line_312
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,'Out of system memory by'
	jsr	$13e0(a5)
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	sub.l	-$7e22(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' bytes',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_312:
	move.l	-$7e26(a6),d0
	tst.l	d0
	beq.w	line_313
	jmp	(ENDE-code).l
line_313:
	moveq	#0,d1
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e1a(a6)
	jsr	(line_351-code).l
	move.l	-$7e16(a6),d0
	cmp.l	-$7d16(a6),d0
	beq.w	line_314
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'*1 Phase error',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
line_314:
	move.l	-$7e26(a6),d0
	tst.l	d0
	beq.w	line_315
	jmp	(ENDE-code).l
line_315:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c2e(a6),a1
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
	move.l	d0,-$7fc2(a6)
	moveq	#0,d0
	jsr	$14a8(a5)			; CLOSE
line_316:
	move.l	-$7fc2(a6),d0
	tst.l	d0
	beq.w	line_317
	moveq	#6,d0
	move.l	d0,-$7fda(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_038d6
c_038b8:
	move.l	-$7fda(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#4,sp
	move.l	d0,-$7fca(a6)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_038d6:
	cmp.l	a3,d0
	ble.w	c_038b8
	movea.l	(sp)+,a3
	lea	-$7c2e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$16d4(a5)			; KILL
	move.l	$6c(a5),$68(a5)
line_317:
	moveq	#0,d0
	move.w	-$7c1e(a6),d0
	addq.l	#1,d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7c7e(a6),d2
	move.l	d2,d0
	add.l	d2,d2
	add.l	d0,d2
	lsl.l	#2,d2
	move.l	-$7e8e(a6),d3
	sub.l	-$7e92(a6),d3
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
line_318:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c2e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
line_319:
	move.l	-$7d22(a6),d0
	movea.l	d0,a0
	move.w	#$601a,(a0)
	move.l	-$7d22(a6),d2
	moveq	#2,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
line_320:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7d46(a6)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d46(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_039ba
c_03990:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7eb2(a6)
	move.l	-$7d22(a6),d0
	movea.l	d0,a0
	move.l	-$7eb2(a6),d0
	move.l	d0,(a0)
	move.l	-$7d22(a6),d2
	moveq	#4,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_039ba:
	cmp.l	a3,d0
	ble.w	c_03990
	movea.l	(sp)+,a3
line_321:
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7e8e(a6),d0
	sub.l	-$7e92(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7c7e(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	moveq	#0,d1
	move.w	-$7c1e(a6),d1
	addq.l	#1,d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7e6e(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
line_323:
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7e62(a6),d1
	add.l	d1,d1
	move.l	-$7e66(a6),d0
	lsl.l	#2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7e72(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7e76(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	#$28,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7dfa(a6),d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	-$7c56(a6),-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
line_324:
	move.l	-$7e1e(a6),d2
	move.l	-$7e16(a6),d1
	sub.l	-$7e1e(a6),d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
line_325:
	move.l	-$7e92(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8e(a6),d0
	subq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03b34
line_329:
	move.l	-$7d22(a6),d0
	movea.l	d0,a0
	move.l	-$7fda(a6),d0
	movea.l	d0,a1
	move.w	(a1),d0
	ext.l	d0
	move.w	d0,(a0)
	move.l	-$7d22(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	a0,-(sp)
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1c2a2-code).l
	addq.l	#4,sp
	movea.l	(sp)+,a0
	sub.l	-$7e1e(a6),d0
	move.l	d0,(a0)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d22(a6),d2
	moveq	#6,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
line_330:
	move.l	-$7fda(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fda(a6)
c_03b34:
	cmp.l	a3,d0
	ble.w	line_329
	movea.l	(sp)+,a3
line_331:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e86(a6),d0
	sub.l	-$7e8a(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03bf6
line_332:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ff000000,d0
	and.l	d1,d0
	cmp.l	-$7c82(a6),d0
	bne.w	line_335
line_333:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b66c-code).l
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
	bmi.s	c_03bae
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_03bae
	clr.w	d1
c_03bae:
	moveq	#8,d2
	cmp.w	d1,d2
	bcc.s	c_03bb6
	move.w	d2,d1
c_03bb6:
	move.l	d0,d2
	ext.l	d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
line_334:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
line_335:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_03bf6:
	cmp.l	a3,d0
	ble.w	line_332
	movea.l	(sp)+,a3
line_337:
	lea	-$7c22(a6),a0
	move.l	(a0)+,d2
	moveq	#0,d1
	move.w	(a0)+,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c1e(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_338
	move.l	-$7d22(a6),d2
	moveq	#1,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
line_338:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03c80
c_03c4a:
	movea.l	-$7bb0(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$14e0(a5)			; MIRROR$
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_03e66-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_03c80:
	cmp.l	a3,d0
	ble.w	c_03c4a
	movea.l	(sp)+,a3
line_339:
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
line_340:
	moveq	#0,d1
	jsr	$1534(a5)
	move.l	d0,-$7fe2(a6)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes free:'
	jsr	$13e0(a5)
	move.l	-$7fe2(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7e22(a6),d0
	add.l	-$7e1e(a6),d0
	sub.l	-$7e16(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
line_341:
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes used:'
	jsr	$13e0(a5)
	move.l	-$7c86(a6),d0
	sub.l	-$7fe2(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7c7a(a6),d0
	sub.l	-$7e22(a6),d0
	add.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
line_342:
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compilation time:'
	jsr	$13e0(a5)
	move.l	$4ba.l,d0
	sub.l	-$7d6a(a6),d0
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
	move.l	d0,-$7eba(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7eba(a6),d1
	move.l	-$7e26(a6),d0
	or.l	d1,d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7c76(a6)

ENDE:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
line_344:
	jsr	$1544(a5)			; INKEY$
	move.w	d1,d0
	ext.l	d0
	tst.l	d0
	beq.w	line_345
	move.l	$6c(a5),$68(a5)
	bra.w	line_344
line_345:
	move.l	-$7fd2(a6),d1
	move.l	-$7c76(a6),d0
	not.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_346
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_346:
	cmpi.l	#$140,-$7ebe(a6)
	bne.w	line_347
	moveq	#0,d1
	moveq	#0,d0
	moveq	#16,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	move.l	-$7e96(a6),d0
	move.w	d0,$ff8246.l
line_347:
	moveq	#-1,d0
	tst.l	d0
	beq.w	line_348
	move.l	-$7c92(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_348
	jsr	$1390(a5)			; END
line_348:
	jsr	$138c(a5)			; CLEAR
	jmp	(line_0-code).l
line_349:
	move.l	(sp)+,-$7d46(a6)
	rts
c_03e66:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_349(pc)
	move.l	-$7d22(a6),d0
	movea.l	d0,a0
	move.l	-$7d46(a6),d0
	move.l	d0,(a0)
	move.l	-$7d22(a6),d2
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
	bne.w	c_03eac
	jsr	$17cc(a5)
c_03eac:
	rts
line_351:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,$0d,'#     0',$16
	jsr	$13e0(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	moveq	#0,d0
	move.l	d0,-$7d32(a6)
	moveq	#0,d0
	move.l	d0,-$7d2a(a6)
line_354:
	moveq	#0,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7e0a(a6)
	moveq	#0,d0
	move.l	d0,-$7dfa(a6)
	moveq	#0,d0
	move.l	d0,-$7caa(a6)
	moveq	#1,d0
	move.l	d0,-$7d42(a6)
line_355:
	moveq	#0,d0
	move.l	d0,-$7c62(a6)
	moveq	#0,d0
	move.l	d0,-$7c5e(a6)
line_356:
	move.l	-$7e8e(a6),-$7e06(a6)
	move.l	-$7e8a(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e02(a6)
	move.l	-$7e1e(a6),-$7e16(a6)
line_357:
	move.l	-$7e92(a6),-$7dfe(a6)
line_358:
	jsr	(line_370-code).l
line_359:
	jsr	(line_405-code).l
line_361:
	move.l	-$7e02(a6),d0
	cmp.l	-$7e06(a6),d0
	bge.w	line_359
line_362:
	tst.l	-$7dfa(a6)
	bne.w	line_365
line_363:
	move.l	-$7e16(a6),-$7dfa(a6)
line_364:
	bra.w	line_366
line_365:
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dd6(a6),-(sp)
	jsr	(c_1f060-code).l
	addq.l	#8,sp
	move.l	-$7e16(a6),d0
	addq.l	#4,d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_1f060-code).l
	addq.l	#8,sp
line_366:
	move.l	#$ffffff,-(sp)
	jsr	(c_1f096-code).l
	addq.l	#4,sp
line_368:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_369:
	rts
line_370:
	move.l	-$7e02(a6),d0
	cmp.l	-$7e06(a6),d0
	blt.w	line_403
line_372:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e06(a6),d0
	bge.w	line_373
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*1 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_373:
	subq.l	#1,-$7e06(a6)

CHK_NUL:
	addq.l	#1,-$7e06(a6)
line_377:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e06(a6),d0
	bne.w	line_381
line_378:
	tst.l	-$7e1a(a6)
	bne.w	c_04040
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	bra.w	line_379
c_04040:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e16(a6),d0
	beq.w	line_379
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'*2 Phase error',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_379:
	addq.l	#1,-$7e0e(a6)
line_380:
	bra.w	line_377
line_381:
	move.l	-$7dfe(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7e06(a6),d0
	sub.l	-$7e8e(a6),d0
	cmp.l	d1,d0
	bne.w	line_401
line_382:
	move.l	-$7dfe(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e2a(a6)
	addq.l	#6,-$7dfe(a6)
line_383:
	move.l	-$7e2a(a6),d0
	addq.l	#1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_042a8
line_384:
	tst.l	-$7d3a(a6)
	ble.w	line_387
line_385:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$0d,'#',$16
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e2a(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_040fe
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_040fe:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
line_386:
	bra.w	line_394
line_387:
	move.l	-$7d32(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0412e
	divs.w	d1,d0
	bvs.s	c_0412e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_04136
c_0412e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_04136:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e2a(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_04156
	divs.w	d1,d0
	bvs.s	c_04156
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_0415e
c_04156:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_0415e:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	line_390
line_388:
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_389:
	bra.w	line_394
line_390:
	move.l	-$7d32(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_041ae
	divs.w	d1,d0
	bvs.s	c_041ae
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_041b6
c_041ae:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_041b6:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e2a(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_041d6
	divs.w	d1,d0
	bvs.s	c_041d6
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_041de
c_041d6:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_041de:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	line_393
line_391:
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	moveq	#100,d1
	jsr	$1448(a5)
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0421c
	divs.w	d1,d0
	bvs.s	c_0421c
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_04224
c_0421c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_04224:
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_392:
	bra.w	line_394
line_393:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$0d,'#',$16
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e2a(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_04288
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_04288:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	move.l	-$7e2a(a6),-$7d32(a6)
line_394:
	move.l	-$7e2a(a6),-$7d32(a6)
line_398:
	bra.w	line_399
c_042a8:
	move.l	#$438,-$7dfe(a6)
line_399:
	bra.w	line_381
line_401:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	CHK_NUL
line_402:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	line_403
	addq.l	#1,-$7e06(a6)
	jmp	(CHK_NUL-code).l
line_403:
	rts
line_405:
	bra.w	c_042f4
c_042e6:
	move.l	(sp)+,-$7fd6(a6)
	move.l	(sp)+,-$7dee(a6)
	move.l	(sp)+,-$7df2(a6)
	rts
c_042f4:
	move.l	-$7df2(a6),-(sp)
	move.l	-$7dee(a6),-(sp)
	move.l	-$7fd6(a6),-(sp)
	pea	c_042e6(pc)
line_406:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	addq.l	#1,-$7e06(a6)
line_409:
	moveq	#1,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#18,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_410
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_410:
	moveq	#16,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_411
	addq.l	#1,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_411:
	moveq	#47,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_414
line_412:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	line_413
	moveq	#0,d0
	move.l	d0,-$7d2a(a6)
	addq.l	#1,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_413:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	line_414
	moveq	#1,d0
	move.l	d0,-$7d2a(a6)
	addq.l	#1,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_414:
	move.l	-$7d2a(a6),d0
	tst.l	d0
	beq.w	line_441
line_416:
	cmpi.l	#$94,-$7dea(a6)
	bne.w	line_417
	addq.l	#1,-$7e06(a6)
line_417:
	move.l	-$7e06(a6),-$7e32(a6)
line_418:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_432
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_419:
	movea.l	-$7bf4(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_426
line_420:
	moveq	#18,d0
	cmp.l	-$7d72(a6),d0
	bge.w	line_423
line_421:
	cmpi.l	#$94,-$7d72(a6)
	bne.w	line_422
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_422:
	bra.w	line_424
line_423:
	moveq	#18,d0
	cmp.l	-$7d72(a6),d0
	bne.w	c_0445a
	jsr	(c_1c1be-code).l
	add.l	-$7e32(a6),d0
	move.l	d0,-$7e32(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	line_424
c_0445a:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
	moveq	#15,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_424
	move.l	-$7e32(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f4		; sub.l	#$f4,d1
	seq	d1
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_424
	addq.l	#3,-$7e32(a6)
line_424:
	bra.w	line_430
line_426:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
line_427:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_428
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,-$7e32(a6)
line_428:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_429:
	movea.l	-$7bf0(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_426
	subq.l	#1,-$7e32(a6)
line_430:
	bra.w	line_418
line_432:
	move.l	-$7e32(a6),-$7e06(a6)
line_433:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	cmp.l	-$7e06(a6),d1
	sle	d1
	move.l	-$7e56(a6),d0
	cmp.l	-$7e0e(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_440
line_434:
	tst.l	-$7e1a(a6)
	bne.w	line_437
line_435:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	addq.l	#1,-$7e0e(a6)
line_436:
	bra.w	line_438
line_437:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e16(a6),d0
	beq.w	c_045a0
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'*3 Phase error',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_045a0:
	addq.l	#1,-$7e0e(a6)
line_438:
	bra.w	line_433
line_440:
	jsr	(line_370-code).l
	rts
line_441:
	move.l	-$7caa(a6),d0
	tst.l	d0
	beq.w	line_443
	move.l	#$0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_443:
	moveq	#3,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_444
	jmp	(ENDCOMPI-code).l
line_444:
	moveq	#6,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#12,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_467
line_445:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dee(a6)
line_446:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_447:
	jsr	(line_370-code).l
c_0463e:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	beq.w	line_448
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	15,'IF without THEN'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
	jsr	(line_405-code).l
	bra.w	c_0463e
line_448:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e06(a6),d0
	move.l	d0,-$7df2(a6)
	addq.l	#2,-$7e06(a6)
line_449:
	cmpi.l	#$cb,-$7dee(a6)
	sge	d1
	cmpi.l	#$d1,-$7dee(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_453
line_450:
	subq.l	#6,-$7e16(a6)
	move.l	#$6100,d1
	move.l	-$7e16(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7dee(a6)
	addq.l	#2,-$7e16(a6)
line_451:
	move.l	-$7d02(a6),-$7fd6(a6)
	moveq	#0,d0
	move.l	d0,-$7d02(a6)
line_452:
	bra.w	line_455
line_453:
	move.l	-$7d02(a6),d0
	tst.l	d0
	beq.w	line_454
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d02(a6)
line_454:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	jsr	(line_3686-code).l
	moveq	#0,d0
	move.l	d0,-$7fd6(a6)
line_455:
	jsr	(line_370-code).l
line_457:
	move.l	-$7df2(a6),d1
	cmp.l	-$7e06(a6),d1
	sgt	d1
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_458
	jsr	(line_405-code).l
	bra.w	line_457
line_458:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#2,d1
	seq	d1
	move.l	-$7df2(a6),d0
	cmp.l	-$7e06(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_463
line_459:
	move.l	-$7e16(a6),d0
	addq.l	#4,d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_460:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e06(a6),d0
	move.l	d0,-$7df2(a6)
	jsr	(line_3676-code).l
line_461:
	addq.l	#2,-$7e06(a6)
	jsr	(line_370-code).l
line_462:
	move.l	-$7df2(a6),d0
	cmp.l	-$7e06(a6),d0
	ble.w	line_463
	jsr	(line_405-code).l
	bra.w	line_462
line_463:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_465:
	move.l	-$7fd6(a6),d0
	tst.l	d0
	beq.w	line_466
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_466:
	jmp	(ENDCOMPI-code).l
line_467:
	moveq	#8,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_598
line_469:
	bra.w	c_04878
c_04872:
	move.l	(sp)+,-$7d36(a6)
	rts
c_04878:
	move.l	-$7caa(a6),d0
	lea	-$7d36(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04872(pc)
line_470:
	move.l	-$7e06(a6),-$7df2(a6)
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_471:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e06(a6)
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
line_472:
	bra.w	c_048d6
c_048cc:
	move.l	(sp)+,-$7c5e(a6)
	move.l	(sp)+,-$7c62(a6)
	rts
c_048d6:
	moveq	#8,d0
	lea	-$7c62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c5e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_048cc(pc)
line_473:
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7e06(a6),d1
	subq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f3		; sub.l	#$f3,d1
	seq	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_475
	moveq	#3,d0
	move.l	d0,-$7dde(a6)
line_475:
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
line_476:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_477:
	move.l	-$7de6(a6),d0
	moveq	#1,d1
	or.l	d0,d1
	subq.l	#1,d1
	seq	d1
	moveq	#6,d0
	cmp.l	-$7df2(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_479
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_479:
	move.l	-$7de2(a6),-$7fc2(a6)
	jsr	(line_2156-code).l
	move.l	-$7fe2(a6),-$7de2(a6)
line_481:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_482:
	moveq	#2,d1
	cmp.l	-$7de6(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d36(a6),d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_486
line_483:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_484:
	bra.w	line_487
line_486:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#9,d0
	move.l	d0,-$7fe6(a6)
line_487:
	moveq	#16,d1
	moveq	#4,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	cmp.l	d2,d0
	bge.s	c_04a76
	move.l	d2,d0
c_04a76:
	lsl.l	d1,d0
	add.l	d0,-$7c62(a6)
	move.l	$6c(a5),$68(a5)
line_489:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#45,d1
	sub.l	d1,d0
	bne.w	line_552
line_490:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_491:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	d0,d1
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_509
line_492:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_493:
	moveq	#3,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_500
line_494:
	jsr	(line_594-code).l
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_495:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_496:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04b78
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_497
c_04b78:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_497:
	tst.l	-$7d82(a6)
	bge.w	c_04bb4
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	bra.w	line_498
c_04bb4:
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
line_498:
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04c0c
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_499
c_04c0c:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_499:
	jmp	(EXNEXT-code).l
line_500:
	moveq	#2,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_509
line_502:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_503:
	jsr	(line_594-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_504:
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_505:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04d0a
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_506
c_04d0a:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_506:
	tst.l	-$7d82(a6)
	bge.w	c_04d46
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	bra.w	line_507
c_04d46:
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
line_507:
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04d9e
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_508
c_04d9e:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_508:
	jmp	(EXNEXT-code).l
line_509:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_512:
	moveq	#16,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	lsl.l	d1,d0
	add.l	d0,-$7c62(a6)
	move.l	$6c(a5),$68(a5)
line_513:
	move.l	-$7e16(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7d82(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$6f,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_514:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bge.w	c_04e9e
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	bra.w	line_515
c_04e9e:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_04ed2
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	bra.w	line_515
c_04ed2:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_515:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$6c,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_516:
	moveq	#3,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_523
line_517:
	jsr	(line_594-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_518:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_519:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04ffe
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_520
c_04ffe:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_520:
	move.l	-$7e16(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
line_521:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_0508e
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_522
c_0508e:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_522:
	jmp	(EXNEXT-code).l
line_523:
	moveq	#2,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_532
line_525:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_526:
	jsr	(line_594-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_527:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_528:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_051b0
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_529
c_051b0:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_529:
	move.l	-$7e16(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
line_530:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05240
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_531
c_05240:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_531:
	jmp	(EXNEXT-code).l
line_532:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_541
line_534:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f96(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	jsr	(line_594-code).l
line_535:
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_536:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_537:
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_538:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_539:
	move.l	#$33,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$c,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_540:
	jmp	(EXNEXT-code).l
line_541:
	tst.l	-$7de6(a6)
	bne.w	line_550
line_543:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f96(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	jsr	(line_594-code).l
line_544:
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_545:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_546:
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_547:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_548:
	move.l	#$34,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$14,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_549:
	jmp	(EXNEXT-code).l
line_550:
	bra.w	EXNEXT
line_552:
	moveq	#3,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_559
line_553:
	jsr	(line_594-code).l
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_554:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_555:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05866
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_556
c_05866:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_556:
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
line_557:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_058e0
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_558
c_058e0:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_558:
	jmp	(EXNEXT-code).l
line_559:
	moveq	#2,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_567
line_561:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	jsr	(line_594-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_562:
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_563:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_059e0
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	bra.w	line_564
c_059e0:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_564:
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
line_565:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05a5a
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_566
c_05a5a:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_566:
	jmp	(EXNEXT-code).l
line_567:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_577
line_569:
	jsr	(line_594-code).l
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_570:
	move.l	#$93,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_571:
	jmp	(EXNEXT-code).l
line_577:
	tst.l	-$7de6(a6)
	bne.w	EXNEXT
line_579:
	jsr	(line_594-code).l
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_580:
	move.l	#$92,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	jsr	(line_591-code).l
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp

EXNEXT:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_590
	addq.l	#3,-$7e06(a6)
line_590:
	jmp	(ENDCOMPI-code).l
line_591:
	move.l	-$7c5e(a6),d0
	tst.l	d0
	beq.w	line_593
	move.l	-$7e16(a6),d0
	sub.l	-$7c5e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c5e(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_593:
	rts
line_594:
	bra.w	c_05bfc
c_05bf2:
	move.l	(sp)+,-$7d82(a6)
	move.l	(sp)+,-$7de2(a6)
	rts
c_05bfc:
	move.l	-$7de2(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	pea	c_05bf2(pc)
line_595:
	jsr	(line_3676-code).l
	jsr	(line_370-code).l
c_05c14:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#9,d1
	sub.l	d1,d0
	beq.w	line_596
	jsr	(line_405-code).l
	bra.w	c_05c14
line_596:
	move.l	-$7caa(a6),d0
	tst.l	d0
	beq.w	line_597
	move.l	#$0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_597:
	rts
line_598:
	moveq	#10,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_615
line_600:
	bra.w	c_05c62
c_05c58:
	move.l	(sp)+,-$7c5e(a6)
	move.l	(sp)+,-$7c62(a6)
	rts
c_05c62:
	moveq	#10,d0
	lea	-$7c62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c5e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05c58(pc)
line_601:
	move.l	-$7e06(a6),-$7df2(a6)
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e06(a6),d0
	add.l	d1,d0
	move.l	d0,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e06(a6)
	move.l	-$7e16(a6),-$7dee(a6)
line_602:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_603
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_603
	move.l	#$7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_603:
	move.l	-$7d02(a6),d0
	tst.l	d0
	beq.w	line_604
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d02(a6)
line_604:
	jsr	(line_370-code).l
c_05d16:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	beq.w	line_605
	jsr	(line_405-code).l
	bra.w	c_05d16
line_605:
	move.l	-$7caa(a6),d0
	tst.l	d0
	beq.w	line_606
	move.l	#$0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_606:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_607:
	cmpi.l	#$cb,-$7df2(a6)
	sge	d1
	cmpi.l	#$d1,-$7df2(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_610
line_608:
	subq.l	#6,-$7e16(a6)
	move.l	#$6100,d1
	move.l	-$7e16(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_609:
	bra.w	line_611
line_610:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_611:
	move.l	-$7dee(a6),d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
line_613:
	move.l	-$7c5e(a6),d0
	tst.l	d0
	beq.w	line_614
	move.l	-$7e16(a6),d0
	sub.l	-$7c5e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c5e(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_614:
	jmp	(ENDCOMPI-code).l
line_615:
	moveq	#11,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_631
line_617:
	bra.w	c_05e52
c_05e48:
	move.l	(sp)+,-$7c5e(a6)
	move.l	(sp)+,-$7c62(a6)
	rts
c_05e52:
	moveq	#11,d0
	lea	-$7c62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c5e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05e48(pc)
line_618:
	addq.l	#2,-$7e06(a6)
	move.l	-$7e16(a6),-$7df2(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_619:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	beq.w	line_622
line_620:
	subq.l	#6,-$7e16(a6)
	move.l	#$6100,d1
	move.l	-$7e16(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7dee(a6)
	addq.l	#2,-$7e16(a6)
line_621:
	bra.w	line_623
line_622:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	jsr	(line_3686-code).l
line_623:
	jsr	(line_370-code).l
line_624:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_625
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_625
	move.l	#$7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_625:
	move.l	-$7d02(a6),d0
	tst.l	d0
	beq.w	line_626
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d02(a6)
line_626:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	beq.w	line_627
	jsr	(line_405-code).l
	bra.w	line_626
line_627:
	move.l	-$7caa(a6),d0
	tst.l	d0
	beq.w	line_628
	move.l	#$0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_628:
	addq.l	#1,-$7e06(a6)
	move.l	#$0,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7df2(a6),d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
line_629:
	move.l	-$7c5e(a6),d0
	tst.l	d0
	beq.w	line_630
	move.l	-$7e16(a6),d0
	sub.l	-$7c5e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c5e(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_630:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_631:
	moveq	#13,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_647
line_633:
	addq.l	#3,-$7e06(a6)
	jsr	(line_3676-code).l
line_634:
	tst.l	-$7dfa(a6)
	bne.w	line_637
line_635:
	move.l	-$7e16(a6),-$7dfa(a6)
	move.l	-$7e16(a6),-$7dd6(a6)
	addq.l	#4,-$7e16(a6)
	jsr	(line_640-code).l
	move.l	-$7e16(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7df6(a6)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_636:
	bra.w	line_639
line_637:
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dd6(a6),-(sp)
	jsr	(c_1f060-code).l
	addq.l	#8,sp
	move.l	-$7e16(a6),-$7dd6(a6)
	addq.l	#4,-$7e16(a6)
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7df6(a6),-(sp)
	jsr	(c_1f060-code).l
	addq.l	#8,sp
	jsr	(line_640-code).l
line_638:
	move.l	-$7e16(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7df6(a6)
	move.l	#$0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_639:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_640:
	addq.l	#1,-$7e06(a6)
line_643:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_644:
	move.l	#$c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_645:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_640
line_646:
	rts
line_647:
	moveq	#14,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_785

PROCIN:
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
line_651:
	moveq	#7,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_654
line_652:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_653
	move.l	-$7c82(a6),d1
	move.l	-$7e16(a6),d0
	or.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#1,-$7c7e(a6)
line_653:
	addq.l	#2,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_654:
	moveq	#6,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_785
line_656:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	cmp.l	-$7e12(a6),d1
	sge	d1
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d0
	lsr.l	d2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	move.l	-$7e12(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	d2,d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_674
line_657:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-$7fda(a6)
line_658:
	moveq	#1,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_659
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1eb00-code).l
	addq.l	#8,sp
line_659:
	moveq	#2,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_660
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1ea98-code).l
	addq.l	#8,sp
line_660:
	moveq	#3,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_661
	moveq	#1,d0
	move.l	d0,-$7caa(a6)
line_661:
	moveq	#4,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_662
	moveq	#0,d0
	move.l	d0,-$7caa(a6)
line_662:
	moveq	#5,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_663
	moveq	#1,d0
	move.l	d0,-$7d42(a6)
line_663:
	moveq	#6,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_664
	moveq	#0,d0
	move.l	d0,-$7d42(a6)
line_664:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_665
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_665:
	moveq	#8,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_666
	moveq	#0,d0
	move.l	d0,-$7dda(a6)
line_666:
	addq.l	#2,-$7e06(a6)
line_667:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_672
line_668:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_670:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#62,d1
	sub.l	d1,d0
	ble.w	line_668
line_671:
	addq.l	#1,-$7e06(a6)
line_672:
	jmp	(ENDCOMPI-code).l
line_674:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,-(sp)
	jsr	(c_1c2a2-code).l
	addq.l	#4,sp
	move.l	d0,-$7dd2(a6)
	move.l	$6c(a5),$68(a5)
line_676:
	addq.l	#2,-$7e06(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_770
line_677:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_678:
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
c_0635c:
	movea.l	-$7bbc(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	line_679
	addq.l	#1,-$7dea(a6)
	bra.w	c_0635c
line_679:
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
	moveq	#0,d0
	move.l	d0,-$7dc6(a6)
line_680:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	line_681
	addq.l	#1,-$7e06(a6)
line_681:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_064fc
line_682:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	move.l	$6c(a5),$68(a5)
	jsr	(line_2117-code).l
line_683:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
line_684:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
line_685:
	move.l	-$7df2(a6),d0
	moveq	#0,d1
	subq.b	#2,d1
	and.l	d0,d1
	moveq	#62,d0
	sub.l	d0,d1
	seq	d1
	moveq	#73,d0
	cmp.l	-$7df2(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_688
line_686:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_688
line_687:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	beq.w	line_688
	addq.l	#4,-$7dc6(a6)
line_688:
	moveq	#21,d0
	cmp.l	-$7df2(a6),d0
	seq	d0
	moveq	#62,d1
	cmp.l	-$7df2(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#63,d0
	cmp.l	-$7df2(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#73,d1
	cmp.l	-$7df2(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$d9,-$7df2(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_691
	addq.l	#1,-$7e06(a6)
line_691:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_064fc:
	cmp.l	a3,d0
	ble.w	line_682
	movea.l	(sp)+,a3
line_692:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dba(a6)
line_693:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0694e
line_694:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7de6(a6)
line_695:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_696:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e06(a6),d2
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
	beq.w	line_722
line_697:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_698:
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7db2(a6)
	cmpi.l	#$ff,-$7db2(a6)
	bne.w	line_699
	moveq	#-1,d0
	move.l	d0,-$7db2(a6)
line_699:
	tst.l	-$7db2(a6)
	slt	d1
	tst.l	-$7de6(a6)
	slt	d0
	eor.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_700
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'Type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_700:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_719
line_701:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_716
line_702:
	tst.l	-$7db2(a6)
	bge.w	line_706
line_703:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7dba(a6),d0
	add.l	-$7dca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_704:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_705:
	bra.w	line_713
line_706:
	jsr	(line_3954-code).l
line_707:
	move.l	-$7de6(a6),d1
	cmp.l	-$7db2(a6),d1
	seq	d1
	tst.l	-$7db2(a6)
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_710
line_708:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_709:
	bra.w	line_711
line_710:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_20a1a-code).l
	lea	$10(sp),sp
	move.l	-$7de6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_711:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06812
	move.l	d1,d0
c_06812:
	add.l	-$7dca(a6),d0
	add.l	-$7dba(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_713:
	addq.l	#4,-$7dba(a6)
line_715:
	bra.w	line_717
line_716:
	jsr	(line_773-code).l
line_717:
	bra.w	line_720
line_719:
	jsr	(line_773-code).l
line_720:
	bra.w	line_726
line_722:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e0		; sub.l	#$e0,d0
	sge	d0
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ef		; sub.l	#$ef,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_725
line_723:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_1ffaa-code).l
	lea	$1a(sp),sp
	move.l	$6c(a5),$68(a5)
line_724:
	bra.w	line_726
line_725:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_726:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0693a
	move.l	d1,d0
c_0693a:
	add.l	d0,-$7dca(a6)
	move.l	$6c(a5),$68(a5)
line_729:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0694e:
	cmp.l	a3,d0
	bge.w	line_694
	movea.l	(sp)+,a3
line_730:
	move.l	-$7dd2(a6),-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_731:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.w	$4(a2),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_06e68
line_732:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7de6(a6)
line_733:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_763
line_734:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_735:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e06(a6),d2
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
	beq.w	line_760
line_736:
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7db2(a6)
	cmpi.l	#$ff,-$7db2(a6)
	bne.w	line_737
	moveq	#-1,d0
	move.l	d0,-$7db2(a6)
line_737:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_738:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_746
line_739:
	subq.l	#4,-$7dba(a6)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dba(a6),d0
	add.l	-$7dca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_740:
	move.l	-$7db2(a6),d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_743
line_741:
	tst.l	-$7db2(a6)
	bge.w	c_06b9a
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_742
c_06b9a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_742:
	bra.w	line_744
line_743:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_21166-code).l
	lea	$10(sp),sp
	move.l	-$7db2(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_744:
	bra.w	line_757
line_746:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_747:
	move.l	-$7db2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	add.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
line_748:
	move.l	-$7db2(a6),d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_755
line_749:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	line_752
line_750:
	jsr	(line_3954-code).l
	tst.l	-$7db2(a6)
	bge.w	c_06d0c
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_751
c_06d0c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_751:
	bra.w	line_753
line_752:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_753:
	bra.w	line_757
line_755:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_21166-code).l
	lea	$10(sp),sp
	move.l	-$7db2(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
line_756:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_06dce
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
	bra.w	line_757
c_06dce:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_757:
	bra.w	line_761
line_760:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e08
	move.l	d1,d0
c_06e08:
	add.l	d0,-$7dbe(a6)
	move.l	$6c(a5),$68(a5)
line_761:
	bra.w	line_764
line_763:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e30
	move.l	d1,d0
c_06e30:
	add.l	d0,-$7dbe(a6)
	move.l	$6c(a5),$68(a5)
line_764:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e54
	move.l	d1,d0
c_06e54:
	sub.l	d0,-$7dca(a6)
	move.l	$6c(a5),$68(a5)
line_766:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_06e68:
	cmp.l	a3,d0
	ble.w	line_732
	movea.l	(sp)+,a3
line_767:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7dc6(a6),d0
	add.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_768:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_769:
	bra.w	line_771
line_770:
	move.l	-$7dd2(a6),-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
line_771:
	jmp	(ENDCOMPI-code).l
line_773:
	tst.l	-$7db2(a6)
	bge.w	line_777
line_775:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_776:
	bra.w	line_782
line_777:
	move.l	-$7de6(a6),d0
	cmp.l	-$7db2(a6),d0
	bne.w	line_780
line_778:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_06f60
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
	bra.w	line_779
c_06f60:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_779:
	bra.w	line_782
line_780:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_06fc2
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_20df2-code).l
	lea	$10(sp),sp
	bra.w	line_781
c_06fc2:
	move.l	#$1,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_20a1a-code).l
	lea	$10(sp),sp
line_781:
	move.l	-$7de6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_782:
	rts
line_785:
	moveq	#15,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_953
line_788:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	addq.l	#1,-$7e06(a6)
line_789:
	moveq	#54,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_878
line_790:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_791:
	move.l	-$7e12(a6),d1
	cmp.l	-$7dce(a6),d1
	sle	d1
	move.l	-$7e12(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	-$7dce(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_800
line_792:
	addq.l	#3,-$7e06(a6)
line_793:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_798
line_794:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_796:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_794
line_797:
	move.l	-$7cee(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e06(a6)
line_798:
	jmp	(ENDCOMPI-code).l
line_800:
	addq.l	#3,-$7e06(a6)
	move.l	-$7e06(a6),-$7df2(a6)
	move.l	-$7e16(a6),-$7dee(a6)
line_810:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_874
line_811:
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
	moveq	#4,d0
	move.l	d0,-$7cd2(a6)
	moveq	#0,d0
	move.l	d0,-$7cce(a6)
line_812:
	addq.l	#1,-$7e06(a6)
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	addq.l	#1,-$7eba(a6)
line_814:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_815
	addq.l	#1,-$7e06(a6)
line_815:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_816:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_817
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_817:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_071a8
	move.l	d1,d0
c_071a8:
	add.l	d0,-$7cce(a6)
	move.l	$6c(a5),$68(a5)
line_818:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_071cc
	move.l	d1,d0
c_071cc:
	add.l	d0,-$7cd2(a6)
	move.l	$6c(a5),$68(a5)
line_819:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_820
	addq.l	#4,-$7cd2(a6)
line_820:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_812
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#0,d0
	move.l	d0,-$7ce2(a6)
	moveq	#0,d0
	move.l	d0,-$7cde(a6)
line_821:
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_077d0
line_822:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_823:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_834
line_824:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_825:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_826
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_826:
	tst.l	-$7ce2(a6)
	bne.w	line_827
	move.l	-$7cde(a6),d0
	tst.l	d0
	beq.w	c_0732c
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7cde(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	bra.w	c_07348
c_0732c:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7cce(a6),d0
	add.l	-$7cd2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
c_07348:
	moveq	#1,d0
	move.l	d0,-$7ce2(a6)
line_827:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07368
	move.l	d1,d0
c_07368:
	sub.l	d0,-$7cce(a6)
	move.l	$6c(a5),$68(a5)
line_828:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_073a8
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7cd2(a6)
	bra.w	line_829
c_073a8:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_829:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_830
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_830:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_831:
	tst.l	-$7dde(a6)
	bge.w	c_074ac
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_832
c_074ac:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_832:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_074f4
	move.l	d1,d0
c_074f4:
	sub.l	d0,-$7cd2(a6)
	move.l	$6c(a5),$68(a5)
line_833:
	bra.w	line_841
line_834:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_835:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_836
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_836:
	move.l	-$7ce2(a6),d0
	tst.l	d0
	beq.w	c_075d4
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_075c0
	move.l	d1,d0
c_075c0:
	move.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7ce2(a6)
	bra.w	line_837
c_075d4:
	move.l	-$7cde(a6),d0
	tst.l	d0
	beq.w	line_837
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_075f8
	move.l	d1,d0
c_075f8:
	add.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
line_837:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0761c
	move.l	d1,d0
c_0761c:
	sub.l	d0,-$7cce(a6)
	move.l	$6c(a5),$68(a5)
line_838:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_0765c
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7cd2(a6)
	bra.w	line_839
c_0765c:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_839
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_839:
	tst.l	-$7dde(a6)
	bge.w	c_07726
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_840
c_07726:
	moveq	#2,d1
	cmp.l	-$7dde(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_07776
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
	bra.w	line_840
c_07776:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_840:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_077bc
	move.l	d1,d0
c_077bc:
	sub.l	d0,-$7cd2(a6)
	move.l	$6c(a5),$68(a5)
line_841:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_077d0:
	cmp.l	a3,d0
	bge.w	line_822
	movea.l	(sp)+,a3
line_843:
	jsr	(line_3588-code).l
line_844:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7df2(a6),d0
	beq.w	line_845
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*2 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_845:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	addq.l	#1,-$7e0e(a6)
line_846:
	move.l	-$7eba(a6),d0
	tst.l	d0
	beq.w	line_847
	move.l	-$7f96(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_847:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_07dde
line_848:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_862
line_849:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_850:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_851
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_851:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	tst.l	-$7dde(a6)
	bge.w	c_07986
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_852
c_07986:
	jsr	(line_3954-code).l
line_852:
	tst.l	-$7dde(a6)
	bge.w	c_07a20
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f16(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_853
c_07a20:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_853:
	tst.l	-$7dde(a6)
	bge.w	line_857
line_854:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_855
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_855:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_2153e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_856:
	bra.w	line_859
line_857:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_858:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_859
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_859:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_861
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_861:
	bra.w	line_869
line_862:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_863:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_864
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_864:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	tst.l	-$7dde(a6)
	bge.w	c_07c2a
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_865
c_07c2a:
	jsr	(line_3954-code).l
line_865:
	tst.l	-$7dde(a6)
	bge.w	c_07cc4
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_866
c_07cc4:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_866:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_867
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_867:
	tst.l	-$7dde(a6)
	bge.w	c_07d7a
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_2153e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_868
c_07d7a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_868:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_869
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_869:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_07dde:
	cmp.l	a3,d0
	ble.w	line_848
	movea.l	(sp)+,a3
line_871:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_872:
	move.l	-$7dee(a6),d0
	sub.l	-$7e16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
line_873:
	bra.w	line_876
line_874:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7df2(a6),d0
	beq.w	line_875
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*3 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_875:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	addq.l	#1,-$7e0e(a6)
line_876:
	jmp	(ENDCOMPI-code).l
line_878:
	moveq	#69,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_887
line_880:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e06(a6)
line_881:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_882
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$3a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_882:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_883
	addq.l	#1,-$7e06(a6)
line_883:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_884
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$3b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_884:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_885
	addq.l	#1,-$7e06(a6)
line_885:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_886
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$3c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_886:
	jmp	(ENDCOMPI-code).l
line_887:
	moveq	#121,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_891
line_889:
	addq.l	#1,-$7e06(a6)
	move.l	#$3d,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
line_890:
	jmp	(ENDCOMPI-code).l
line_891:
	move.l	-$7dea(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_953
line_893:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_894:
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_907
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_907:
	move.l	-$7dde(a6),d1
	moveq	#2,d0
	cmp.l	d1,d0
	ble.s	c_08086
	move.l	d1,d0
c_08086:
	move.l	d0,-$7c96(a6)
line_908:
	addq.l	#2,-$7e06(a6)
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_3676-code).l
line_909:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_944
line_910:
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
line_911:
	addq.l	#1,-$7e06(a6)
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	addq.l	#1,-$7eba(a6)
line_913:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_914:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_915
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_915:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0815e
	move.l	d1,d0
c_0815e:
	add.l	d0,-$7cd2(a6)
	move.l	$6c(a5),$68(a5)
line_916:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_917
	addq.l	#4,-$7cd2(a6)
line_917:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_911
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_918:
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_083e8
line_919:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_920:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_921:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_922
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_922:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_08298
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_923
c_08298:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_923
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_923:
	tst.l	-$7dde(a6)
	bge.w	c_08362
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_924
c_08362:
	moveq	#2,d1
	cmp.l	-$7dde(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_083b2
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
	bra.w	line_924
c_083b2:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_924:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_083e8:
	cmp.l	a3,d0
	bge.w	line_919
	movea.l	(sp)+,a3
line_925:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_926
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_926:
	jsr	(line_3588-code).l
line_927:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7df2(a6),d0
	beq.w	line_928
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*4 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_928:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	addq.l	#1,-$7e0e(a6)
line_929:
	move.l	-$7eba(a6),d0
	tst.l	d0
	beq.w	line_930
	move.l	-$7f96(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_930:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_931
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_931:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_087d6
line_932:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_933:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_934:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	d0,-$7dce(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_935
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_935:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	tst.l	-$7dde(a6)
	bge.w	c_08622
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_936
c_08622:
	jsr	(line_3954-code).l
line_936:
	tst.l	-$7dde(a6)
	bge.w	c_086bc
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_937
c_086bc:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_937:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_938
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_938:
	tst.l	-$7dde(a6)
	bge.w	c_08772
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_2153e-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_939
c_08772:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_939:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_940
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_940:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_087d6:
	cmp.l	a3,d0
	ble.w	line_932
	movea.l	(sp)+,a3
line_941:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_942:
	move.l	-$7dee(a6),d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
line_943:
	bra.w	line_948
line_944:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_945
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	jsr	(line_3588-code).l
line_945:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7df2(a6),d0
	beq.w	line_946
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*5 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_946:
	movea.l	-$7bc0(a6),a2
	move.l	-$7e0e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e16(a6),(a2)
	addq.l	#1,-$7e0e(a6)
line_947:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_948
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7dee(a6),d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
line_948:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0894c
line_950:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c96(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	jsr	(line_3588-code).l
line_951:
	bra.w	line_952
c_0894c:
	move.l	-$7c96(a6),-$7cc2(a6)
line_952:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_953:
	moveq	#17,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1048
line_956:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
line_957:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_973
line_958:
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7df2(a6)
	move.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7df2(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7df2(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_959:
	cmpi.l	#$f3,-$7dea(a6)
	bne.w	line_960
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_960:
	cmpi.l	#$f2,-$7dea(a6)
	bne.w	line_961
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d82(a6),d1
	dc.w	$d2bc,$0000,$0080		; add.l	#$80,d1
	moveq	#-1,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08a92
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_961
c_08a92:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_961:
	cmpi.l	#$f1,-$7dea(a6)
	bne.w	line_962
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21b84-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21b84-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08b74
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08b74:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_962:
	cmpi.l	#$f0,-$7dea(a6)
	bne.w	line_963
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_08c34
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_08c34
	clr.w	d1
c_08c34:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08c86
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08c86:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_963:
	cmpi.l	#$ef,-$7dea(a6)
	bne.w	line_964
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	beq.w	c_08d1c
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_964
c_08d1c:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7dce(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_964:
	cmpi.l	#$f8,-$7dea(a6)
	ble.w	line_965
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	cmpi.l	#$fc,-$7dea(a6)
	bge.w	line_965
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_965:
	cmpi.l	#$ff,-$7dea(a6)
	bne.w	line_966
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_08df6
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
	bra.w	line_966
c_08df6:
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
line_966:
	cmpi.l	#$fe,-$7dea(a6)
	bne.w	line_967
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_967:
	cmpi.l	#$fd,-$7dea(a6)
	bne.w	line_968
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_968:
	cmpi.l	#$fc,-$7dea(a6)
	bne.w	line_969
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#-128,d1
	cmp.l	-$7d82(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7d82(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08ef4
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_969
c_08ef4:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_969:
	cmpi.l	#$fb,-$7dea(a6)
	bne.w	line_970
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21b84-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21b84-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08fd6
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08fd6:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_970:
	cmpi.l	#$fa,-$7dea(a6)
	bne.w	line_971
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_09096
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_09096
	clr.w	d1
c_09096:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_090e6
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_090e6:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_971:
	cmpi.l	#$f9,-$7dea(a6)
	bne.w	line_972
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	beq.w	c_09166
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_972
c_09166:
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_972:
	jmp	(ENDCOMPI-code).l
line_973:
	tst.l	-$7dde(a6)
	blt.w	line_1011
line_975:
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7c6e(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7c6a(a6)
line_976:
	cmpi.l	#$f0,-$7c6e(a6)
	sge	d0
	cmpi.l	#$f4,-$7c6e(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c6a(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7c6e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_987
line_977:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_978:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_979:
	cmpi.l	#$f0,-$7c6e(a6)
	seq	d1
	cmpi.l	#$f1,-$7c6e(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_983
line_980:
	jsr	(line_3954-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_092d8
	move.l	-$7f92(a6),-$7c9e(a6)
	bra.w	c_092de
c_092d8:
	move.l	-$7f9a(a6),-$7c9e(a6)
c_092de:
	move.l	-$7c9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5e(a6),d0
	move.l	d0,-$7c66(a6)
line_981:
	move.l	-$7c6e(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dde(a6)
	move.l	-$7c9e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c66(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_982:
	bra.w	line_985
line_983:
	cmpi.l	#$f2,-$7c6e(a6)
	bne.w	c_0935a
	move.l	-$7ec2(a6),-$7dde(a6)
	bra.w	line_984
c_0935a:
	move.l	-$7ec6(a6),-$7dde(a6)
line_984:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_985:
	jmp	(ENDCOMPI-code).l
line_987:
	cmpi.l	#$f0,-$7c6a(a6)
	sge	d0
	cmpi.l	#$f4,-$7c6a(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c6e(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7c6a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_999
line_989:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_990:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_991:
	cmpi.l	#$f0,-$7c6a(a6)
	seq	d1
	cmpi.l	#$f1,-$7c6a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_995
line_992:
	jsr	(line_3954-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_09476
	move.l	-$7f92(a6),-$7c9e(a6)
	bra.w	c_0947c
c_09476:
	move.l	-$7f9a(a6),-$7c9e(a6)
c_0947c:
	move.l	-$7c9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5e(a6),d0
	move.l	d0,-$7c66(a6)
line_993:
	move.l	-$7c6a(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dde(a6)
	move.l	-$7c9e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c66(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_994:
	bra.w	line_997
line_995:
	cmpi.l	#$f2,-$7c6a(a6)
	bne.w	c_094f8
	move.l	-$7ec2(a6),-$7dde(a6)
	bra.w	line_996
c_094f8:
	move.l	-$7ec6(a6),-$7dde(a6)
line_996:
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_997:
	jmp	(ENDCOMPI-code).l
line_999:
	cmpi.l	#$f0,-$7c6e(a6)
	sge	d0
	cmpi.l	#$f4,-$7c6e(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c6e(a6),d0
	cmp.l	-$7c6a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1011
line_1001:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	(a2),-$7fda(a6)
line_1002:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_1003:
	cmpi.l	#$f0,-$7c6e(a6)
	seq	d1
	cmpi.l	#$f1,-$7c6e(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1007
line_1004:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1005:
	move.l	-$7c6e(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dde(a6)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_1006:
	bra.w	line_1009
line_1007:
	cmpi.l	#$f2,-$7c6e(a6)
	bne.w	c_096a4
	move.l	-$7ec2(a6),-$7dde(a6)
	bra.w	line_1008
c_096a4:
	move.l	-$7ec6(a6),-$7dde(a6)
line_1008:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1009:
	jmp	(ENDCOMPI-code).l
line_1011:
	movea.l	-$7bdc(a6),a2
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d0a(a6)
	movea.l	-$7bdc(a6),a0
	move.l	$4(a0),-$7df2(a6)
line_1014:
	move.l	-$7d0a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	bne.w	line_1024
	move.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	seq	d0
	move.l	-$7d0a(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7df2(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d0a(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7df2(a6),d0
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
	beq.w	line_1024
line_1015:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_09766:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	line_1016
	subq.l	#1,-$7d7e(a6)
	bra.w	c_09766
line_1016:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7d0a(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d0a(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1017:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_1024
line_1018:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1019:
	cmpi.l	#$c9,-$7dea(a6)
	bne.w	line_1020
	jsr	(line_1039-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1020:
	cmpi.l	#$ca,-$7dea(a6)
	bne.w	line_1021
	jsr	(line_1039-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1021:
	cmpi.l	#$db,-$7dea(a6)
	bne.w	line_1022
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1022:
	cmpi.l	#$dc,-$7dea(a6)
	bne.w	line_1023
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1023:
	cmpi.l	#$dd,-$7dea(a6)
	bne.w	line_1024
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cb48-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1024:
	move.l	-$7d0a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	bne.w	line_1035
	move.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	seq	d0
	move.l	-$7d0a(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7df2(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d0a(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7df2(a6),d0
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
	beq.w	line_1035
line_1027:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_09966:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	line_1028
	subq.l	#1,-$7d7e(a6)
	bra.w	c_09966
line_1028:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7d0a(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d0a(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1029:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_1035
line_1030:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1031:
	cmpi.l	#$c9,-$7dea(a6)
	bne.w	line_1032
	jsr	(line_1039-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1032:
	cmpi.l	#$ca,-$7dea(a6)
	bne.w	line_1033
	jsr	(line_1039-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1033:
	cmpi.l	#$db,-$7dea(a6)
	bne.w	line_1034
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1034:
	cmpi.l	#$dc,-$7dea(a6)
	bne.w	line_1035
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1035:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1038:
	move.l	-$7de2(a6),-$7fc2(a6)
	jsr	(line_2156-code).l
	jmp	(ENDCOMPI-code).l
line_1039:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	INC2
line_1041:
	move.l	-$7ed2(a6),-$7db6(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
line_1042:
	moveq	#8,d0
	cmp.l	-$7eb6(a6),d0
	slt	d0
	cmpi.l	#$80,-$7eb6(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d2
	cmp.l	-$7eb6(a6),d2
	sle	d2
	moveq	#-8,d0
	cmp.l	-$7eb6(a6),d0
	sgt	d0
	and.w	d2,d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1043
	jmp	(INC2-code).l
line_1043:
	bra.w	line_1046

INC2:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fba(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1046:
	rts
line_1048:
	moveq	#19,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1085

PRINTIN:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	line_1052
	addq.l	#1,-$7e06(a6)
	move.l	#$35,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7daa(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1052
	addq.l	#1,-$7e06(a6)
line_1052:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1053
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1053:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1082
line_1054:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1055
	move.l	-$7c8e(a6),d0
	tst.l	d0
	beq.w	c_09c92
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	c_09c6c
	move.b	(a0),d0
c_09c6c:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	c_09cc2
c_09c92:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$17,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
c_09cc2:
	addq.l	#1,-$7e06(a6)
	jmp	(ENDPRINT-code).l
line_1055:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	line_1056
	addq.l	#1,-$7e06(a6)
	jmp	(ENDPRINT-code).l
line_1056:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	line_1059
line_1057:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$3f,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7da6(a6)
	addq.l	#1,-$7e06(a6)
line_1058:
	bra.w	ENDPRINT
line_1059:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00bd		; sub.l	#$bd,d0
	bne.w	line_1062
line_1060:
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$76,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1061:
	bra.w	ENDPRINT
line_1062:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1063:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0014		; sub.l	#$14,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	moveq	#2,d0
	cmp.l	-$7fe2(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_09dfe
	moveq	#1,d0
	move.l	d0,-$7eb2(a6)
	bra.w	line_1064
c_09dfe:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
line_1064:
	move.l	-$7c8e(a6),d0
	tst.l	d0
	beq.w	line_1065
	moveq	#2,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
line_1065:
	tst.l	-$7dde(a6)
	bge.w	line_1072
line_1066:
	move.l	-$7c8e(a6),d0
	tst.l	d0
	beq.w	line_1071
line_1067:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1068:
	move.l	#$16,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1069:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1070:
	bra.w	line_1072
line_1071:
	moveq	#24,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),d0
	add.l	d0,-$7e06(a6)
line_1072:
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	bge.w	line_1075
	moveq	#10,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),d0
	add.l	d0,-$7e06(a6)
line_1075:
	tst.l	-$7dde(a6)
	bne.w	line_1076
	moveq	#29,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),d0
	add.l	d0,-$7e06(a6)
line_1076:
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1077
	moveq	#32,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),d0
	add.l	d0,-$7e06(a6)
line_1077:
	move.l	-$7c8e(a6),d0
	tst.l	d0
	beq.w	ENDPRINT
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	ENDPRINT
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp

ENDPRINT:
	bra.w	line_1053
line_1082:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	line_1083
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7daa(a6)
line_1083:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	line_1084
	move.l	#$40,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7da6(a6)
line_1084:
	moveq	#0,d0
	move.l	d0,-$7c8e(a6)
	jmp	(ENDCOMPI-code).l
line_1085:
	moveq	#25,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1093
line_1087:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1090
line_1088:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1089:
	bra.w	line_1091
line_1090:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1091:
	move.l	#$3e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1093:
	moveq	#26,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1095
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7daa(a6)
	jmp	(PRINTIN-code).l
line_1095:
	moveq	#28,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1141
line_1096:
	moveq	#0,d0
	move.l	d0,-$7fc6(a6)

INPUTIN:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	line_1099
	addq.l	#1,-$7e06(a6)
	move.l	#$36,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1099
	addq.l	#1,-$7e06(a6)
line_1099:
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
line_1100:
	move.l	-$7fc6(a6),-$7de2(a6)
line_1101:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	line_1106
line_1102:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$16,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1103:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
line_1104:
	moveq	#1,d0
	move.l	d0,-$7de2(a6)
line_1105:
	bra.w	line_1101
line_1106:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	line_1129
line_1107:
	tst.l	-$7de2(a6)
	bne.w	line_1108
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3f,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$20,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1108:
	addq.l	#1,-$7e06(a6)
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1109:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a296
	jsr	(line_2117-code).l
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1110
c_0a296:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1110:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1111
	addq.l	#1,-$7e06(a6)
line_1111:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a2f0
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
	bra.w	line_1112
c_0a2f0:
	moveq	#0,d0
	move.l	d0,-$7df2(a6)
line_1112:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1113
	addq.l	#1,-$7e06(a6)
line_1113:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a34c
	jsr	(line_2117-code).l
	move.l	#$1fcc3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1114
c_0a34c:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$ff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1114:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1115
	addq.l	#1,-$7e06(a6)
line_1115:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a3c4
	jsr	(line_2117-code).l
	move.l	#$1fcc7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1116
c_0a3c4:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$5f,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1116:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1117
	addq.l	#1,-$7e06(a6)
line_1117:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a442
	move.l	-$7e06(a6),-$7dee(a6)
	jsr	(line_2117-code).l
	move.l	#$1fccf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1118
c_0a442:
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1118:
	move.l	#$45,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1119:
	move.l	-$7df2(a6),d0
	tst.l	d0
	beq.w	line_1123
line_1120:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1121
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1121:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
	move.l	-$7df2(a6),-$7e06(a6)
line_1122:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1123
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1123:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1127
line_1125:
	tst.l	-$7df2(a6)
	bne.w	line_1126
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1126:
	lea	-$7e06(a6),a1
	lea	-$7dee(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
	move.l	-$7dee(a6),-$7e06(a6)
line_1127:
	bra.w	line_1139
line_1129:
	move.l	-$7df2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e06(a6)
line_1130:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1132:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1133:
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	bge.w	line_1134
	move.l	#$41,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1134:
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1135
	move.l	#$47,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1135:
	tst.l	-$7dde(a6)
	bne.w	line_1136
	move.l	#$42,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1136:
	tst.l	-$7dde(a6)
	bge.w	line_1137
	move.l	#$43,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1137:
	jsr	(line_2156-code).l
	moveq	#1,d0
	move.l	d0,-$7de2(a6)
line_1138:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1130
	move.l	#$44,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1139:
	jmp	(ENDCOMPI-code).l
line_1141:
	moveq	#29,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1160
line_1143:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1146
line_1144:
	move.l	#$1,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1145:
	bra.w	line_1158
line_1146:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_1149
line_1147:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1148:
	bra.w	line_1150
line_1149:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1150:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1152
	addq.l	#1,-$7e06(a6)
line_1152:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1155
line_1153:
	jsr	(line_2117-code).l
	move.l	#$1f8c1,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1154:
	bra.w	line_1156
line_1155:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1156:
	move.l	#$be,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1158:
	jmp	(ENDCOMPI-code).l
line_1160:
	moveq	#30,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1171
line_1162:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1165
line_1163:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$48,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1164:
	bra.w	line_1169
line_1165:
	subq.l	#1,-$7e06(a6)
line_1166:
	addq.l	#1,-$7e06(a6)
	move.l	#$48,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
line_1168:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1166
line_1169:
	jmp	(ENDCOMPI-code).l
line_1171:
	moveq	#31,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1186
line_1173:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1176
line_1174:
	move.l	#$1,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_1175:
	bra.w	line_1183
line_1176:
	jsr	(line_2117-code).l
line_1177:
	tst.l	-$7dde(a6)
	bge.w	line_1182
line_1178:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1179:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1180
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1180:
	move.l	#$77,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1181:
	bra.w	line_1183
line_1182:
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
	move.l	#$138c,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_1183:
	jmp	(ENDCOMPI-code).l
line_1186:
	moveq	#32,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1209
line_1188:
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1189:
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7ede(a6),d1
	cmp.l	-$7db6(a6),d1
	seq	d1
	move.l	-$7e1e(a6),d0
	cmp.l	-$7eb6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1191
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_1191:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1192:
	rts
line_1193:
	move.l	(sp)+,-$7d86(a6)
	lea	$14(sp),a1
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0a968:
	lea	$4(sp),a1
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1193(pc)
line_1194:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_1195
c_0a990:
	lea	$14(sp),a1
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0a9a6:
	lea	$4(sp),a1
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0a990(pc)
	move.l	#$1f8c0,-$7d86(a6)
line_1195:
	tst.l	-$7dde(a6)
	bge.w	line_1196
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$4b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7f7e(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
	rts
line_1196:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f6		; sub.l	#$f6,d0
	bne.w	line_1201
line_1197:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	move.l	d0,-$7db6(a6)
line_1198:
	move.l	-$7db6(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7db6(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7db6(a6)
line_1199:
	move.l	-$7e92(a6),-$7eb6(a6)
c_0aaa0:
	move.l	-$7eb6(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7db6(a6),d0
	bge.w	line_1200
	addq.l	#6,-$7eb6(a6)
	bra.w	c_0aaa0
line_1200:
	move.l	-$7ede(a6),-$7db6(a6)
	move.l	-$7eb6(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1c2a2-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	rts
line_1201:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f7		; sub.l	#$f7,d0
	bne.w	line_1206
line_1203:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	(a2),-$7eb6(a6)
line_1204:
	move.l	-$7ede(a6),-$7db6(a6)
	move.l	-$7eb6(a6),d1
	move.l	#$ff000000,d0
	and.l	d1,d0
	cmp.l	-$7c82(a6),d0
	bne.w	line_1205
	move.l	-$7eb6(a6),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-$7eb6(a6)
	rts
line_1205:
	move.l	-$7eb6(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1c2a2-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	rts
line_1206:
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$4a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7f7e(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1208:
	rts
line_1209:
	moveq	#33,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1216

LISTIN:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1213
	jsr	(line_2117-code).l
line_1213:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1214
	addq.l	#1,-$7e06(a6)
line_1214:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1215
	jsr	(line_2117-code).l
line_1215:
	jmp	(ENDCOMPI-code).l
line_1216:
	moveq	#35,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1221
line_1218:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#33,d1
	sub.l	d1,d0
	bne.w	line_1219
	addq.l	#1,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_1219:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1220:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$4c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1221:
	moveq	#36,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1223
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1223:
	moveq	#37,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1224
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1224:
	moveq	#38,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1253
line_1225:
	subq.l	#1,-$7e06(a6)
line_1226:
	addq.l	#1,-$7e06(a6)
line_1228:
	jsr	(line_2117-code).l
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1229:
	movea.l	-$7be0(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7be0(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0ae32
line_1230:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_0adc2:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_1231
	subq.l	#1,-$7d7e(a6)
	bra.w	c_0adc2
line_1231:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	addq.l	#1,-$7eb6(a6)
line_1232:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0ae32:
	cmp.l	a3,d0
	bge.w	line_1230
	movea.l	(sp)+,a3
line_1233:
	movea.l	-$7be0(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_1234:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_0ae58:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_1235
	subq.l	#1,-$7d7e(a6)
	bra.w	c_0ae58
line_1235:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	addq.l	#1,-$7eb6(a6)
line_1236:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_1237:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1238:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1239:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1240:
	cmpi.l	#$f8,-$7dea(a6)
	ble.w	c_0af90
	move.l	-$7dea(a6),d0
	dc.w	$90bc,$0000,$00fa		; sub.l	#$fa,d0
	move.l	d0,-$7dde(a6)
	bra.w	line_1241
c_0af90:
	move.l	-$7dea(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dde(a6)
line_1241:
	tst.l	-$7dde(a6)
	bge.w	line_1242
	moveq	#48,d0
	move.l	d0,-$7eb2(a6)
line_1242:
	tst.l	-$7dde(a6)
	bne.w	line_1243
	moveq	#80,d0
	move.l	d0,-$7eb2(a6)
line_1243:
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1244
	moveq	#48,d0
	move.l	d0,-$7eb2(a6)
line_1244:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1245
	moveq	#32,d0
	move.l	d0,-$7eb2(a6)
line_1245:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1246
	moveq	#16,d0
	move.l	d0,-$7eb2(a6)
line_1246:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1247
	moveq	#8,d0
	move.l	d0,-$7eb2(a6)
line_1247:
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_1248
	moveq	#1,d0
	move.l	d0,-$7eb2(a6)
line_1248:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	moveq	#16,d1
	move.l	-$7dde(a6),d0
	lsl.l	d1,d0
	add.l	-$7eb2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1249:
	move.l	#$1a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1250:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7eb6(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_1251:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1226
line_1252:
	jmp	(ENDCOMPI-code).l
line_1253:
	moveq	#39,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1255
	move.l	#$38,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1255:
	moveq	#42,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1281
line_1256:
	movea.l	-$7bcc(a6),a0
	move.l	-$7e06(a6),(a0)
	jsr	(line_2117-code).l
	moveq	#0,d0
	move.l	d0,-$7df2(a6)
	moveq	#1,d0
	move.l	d0,-$7eba(a6)
line_1257:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	blt.w	line_1264
line_1258:
	addq.l	#1,-$7e06(a6)
	addq.l	#2,-$7df2(a6)
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	addq.l	#1,-$7eba(a6)
line_1260:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	line_1261
	addq.l	#1,-$7e06(a6)
	addq.l	#2,-$7df2(a6)
line_1261:
	jsr	(line_2117-code).l
line_1262:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_1258
line_1263:
	addq.l	#1,-$7e06(a6)
line_1264:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
line_1266:
	move.l	#$78c0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_1267:
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0b22a
line_1268:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_1269:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	line_1272
line_1270:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1271:
	bra.w	line_1273
line_1272:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1273:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0b22a:
	cmp.l	a3,d0
	bge.w	line_1268
	movea.l	(sp)+,a3
line_1275:
	movea.l	-$7bcc(a6),a0
	move.l	(a0),-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1276:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1277:
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
line_1278:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_1279:
	move.l	#$78c0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_1280:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_1281:
	moveq	#43,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1283
	jmp	(ENDCOMPI-code).l
line_1283:
	moveq	#46,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1284
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$21,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1284:
	moveq	#47,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1307
line_1285:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7df2(a6)
line_1286:
	move.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	beq.w	line_1287
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'Bad COMPILER statement',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
	jmp	(ENDCOMPI-code).l
line_1287:
	addq.l	#1,-$7df2(a6)
	move.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e9e(a6)
	move.l	-$7e9e(a6),d0
	jsr	$155c(a5)			; SPACE$
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e9e(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0b432
c_0b402:
	lea	-$7c28(a6),a2
	move.l	-$7fda(a6),d2
	moveq	#1,d3
	move.l	-$7fda(a6),d0
	add.l	-$7df2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0b432:
	cmp.l	a3,d0
	ble.w	c_0b402
	movea.l	(sp)+,a3
line_1288:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21df6-code).l
	lea	-$7c22(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
line_1289:
	moveq	#0,d0
	move.w	-$7c24(a6),d0
	tst.l	d0
	beq.w	line_1306
line_1290:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7e9e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e9e(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c28(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$14d8(a5)			; UPPER$
	lea	-$7c1c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e9e(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7c28(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_1291:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c1c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1292
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c1c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c1c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_1291
line_1292:
	moveq	#1,d1
	lea	-$7c1c(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0b524
	moveq	#0,d0
c_0b524:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1293
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c18(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c1c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c1c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_1292
line_1293:
	moveq	#0,d0
	move.w	-$7c18(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	OP2F
line_1294:
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7e9e(a6)
	move.l	$6c(a5),$68(a5)
c_0b59a:
	move.l	-$7e9e(a6),d0
	tst.l	d0
	beq.w	line_1295
	lea	-$7c1c(a6),a2
	move.l	-$7e9e(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'_'
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7e9e(a6),d4
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7e9e(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0b59a
line_1295:
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MULTITASKING_ALWAYS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1296
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1eb00-code).l
	addq.l	#8,sp
	jmp	(OP2F-code).l
line_1296:
	move.l	$6c(a5),$68(a5)
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	31,'MULTITASKING_BETWEEN_STATEMENTS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1297
	move.l	-$7cfe(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(c_1ea98-code).l
	addq.l	#8,sp
	jmp	(OP2F-code).l
line_1297:
	move.l	$6c(a5),$68(a5)
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'TRACE_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1298
	moveq	#1,d0
	move.l	d0,-$7caa(a6)
	jmp	(OP2F-code).l
line_1298:
	move.l	$6c(a5),$68(a5)
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'TRACE_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1299
	moveq	#0,d0
	move.l	d0,-$7caa(a6)
	jmp	(OP2F-code).l
line_1299:
	move.l	$6c(a5),$68(a5)
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_0b73c
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'FPU_ERRORS_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1300
	moveq	#1,d0
	move.l	d0,-$7d42(a6)
	jmp	(OP2F-code).l
line_1300:
	move.l	$6c(a5),$68(a5)
c_0b73c:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_0b780
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'FPU_ERRORS_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1301
	moveq	#0,d0
	move.l	d0,-$7d42(a6)
	jmp	(OP2F-code).l
line_1301:
	move.l	$6c(a5),$68(a5)
c_0b780:
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,'MEMORY_MOVE_BACK',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1302
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
	jmp	(OP2F-code).l
line_1302:
	move.l	$6c(a5),$68(a5)
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MEMORY_MOVE_FORWARD'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_1303
	moveq	#0,d0
	move.l	d0,-$7dda(a6)
	jmp	(OP2F-code).l
line_1303:
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'Bad COMPILER statement: ',$16
	jsr	$13e0(a5)
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)

OP2F:
	bra.w	line_1289
line_1306:
	jmp	(ENDCOMPI-code).l
line_1307:
	moveq	#48,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	moveq	#49,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#50,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1326
line_1309:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
line_1310:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1313
line_1311:
	move.l	-$7ede(a6),-$7d52(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7ce6(a6)
	move.l	$6c(a5),$68(a5)
line_1312:
	bra.w	line_1314
line_1313:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f7e(a6),-$7d52(a6)
line_1314:
	jsr	(line_2117-code).l
line_1316:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1320
line_1317:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7cca(a6)
	move.l	$6c(a5),$68(a5)
line_1318:
	moveq	#-128,d1
	cmp.l	-$7cca(a6),d1
	sle	d1
	cmpi.l	#$80,-$7cca(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b98e
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-$7d4e(a6)
	bra.w	line_1319
c_0b98e:
	move.l	-$7ed2(a6),-$7d4e(a6)
line_1319:
	bra.w	line_1321
line_1320:
	move.l	#$1f9c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fba(a6),-$7d4e(a6)
line_1321:
	moveq	#48,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1323
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1323:
	moveq	#49,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1324
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1324:
	moveq	#50,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1325
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1325:
	jmp	(ENDCOMPI-code).l
line_1326:
	moveq	#51,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1328
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1328:
	moveq	#52,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1334
line_1329:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1332
line_1330:
	jsr	(line_2117-code).l
	move.l	-$7cc2(a6),d0
	cmp.l	-$7dde(a6),d0
	beq.w	line_1331
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Warning: RETURN type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1331:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1332:
	jsr	(line_3588-code).l
	jmp	(ENDCOMPI-code).l
line_1334:
	moveq	#54,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1336
	addq.l	#1,-$7e06(a6)
	jmp	(PROCIN-code).l
line_1336:
	moveq	#55,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1399
line_1337:
	jsr	(line_3676-code).l
line_1338:
	subq.l	#1,-$7e06(a6)
	moveq	#0,d0
	move.l	d0,-$7eba(a6)
line_1339:
	addq.l	#1,-$7e06(a6)
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	addq.l	#1,-$7eba(a6)
	jsr	(line_2117-code).l
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	line_1341
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1341:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1339
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
line_1342:
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0be8c
line_1343:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	jsr	(line_2117-code).l
line_1344:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_1345
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_1345:
	move.l	-$7e06(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1353
line_1346:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1347:
	tst.l	-$7dde(a6)
	bge.w	line_1350
line_1348:
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1349:
	bra.w	line_1351
line_1350:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_1351:
	bra.w	line_1362
line_1353:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_1354:
	tst.l	-$7dde(a6)
	bge.w	line_1358
line_1355:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	add.l	-$7eb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_1356:
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1357:
	bra.w	line_1362
line_1358:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_1361
line_1359:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	add.l	-$7eb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_1360:
	bra.w	line_1362
line_1361:
	move.l	#$1,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_1362:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0be8c:
	cmp.l	a3,d0
	bge.w	line_1343
	movea.l	(sp)+,a3
line_1366:
	jsr	(line_3588-code).l
line_1367:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_1368:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0c2c2
line_1369:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7fc2(a6),-$7de2(a6)
	move.l	-$7dde(a6),-$7de6(a6)
	move.l	-$7e06(a6),-$7df2(a6)
line_1370:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0bf60
line_1371:
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1372:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bge.w	c_0bf44
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_1373
c_0bf44:
	tst.l	-$7de6(a6)
	bne.w	c_0bf56
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_1373
c_0bf56:
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
line_1373:
	bra.w	line_1374
c_0bf60:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
line_1374:
	move.l	#$1f8c0,d1
	move.l	-$7fe2(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_1375:
	tst.l	-$7dde(a6)
	bge.w	line_1388
line_1376:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	line_1382
line_1377:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1378:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1379:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f16(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1380:
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	-$7f92(a6),-$7d52(a6)
line_1381:
	bra.w	line_1384
line_1382:
	jsr	(line_3954-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_0c07a
	move.l	-$7f92(a6),-$7c9e(a6)
	bra.w	c_0c080
c_0c07a:
	move.l	-$7f9a(a6),-$7c9e(a6)
c_0c080:
	move.l	-$7c9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3e(a6),d0
	move.l	d0,-$7c9a(a6)
line_1383:
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7c9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1384:
	move.l	-$7df2(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1386
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1386:
	tst.l	-$7fe2(a6)
	bne.w	line_1387
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1387:
	bra.w	line_1396
line_1388:
	move.l	-$7df2(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7df2(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
line_1389:
	move.l	-$7df2(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fe2(a6),d1
	or.l	d0,d1
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1392
line_1390:
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_1391:
	bra.w	line_1393
line_1392:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_1393:
	move.l	-$7df2(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1395
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1395:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	line_1396
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_1396:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0c2c2:
	cmp.l	a3,d0
	ble.w	line_1369
	movea.l	(sp)+,a3
line_1398:
	move.l	-$7dee(a6),d0
	sub.l	-$7e16(a6),d0
	move.l	d0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1399:
	moveq	#56,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1406
line_1401:
	jsr	(line_2117-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	bne.w	c_0c354
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_1402
c_0c354:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1402:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1403:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c498
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1404
c_0c498:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1404:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c4fe
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1405
c_0c4fe:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$80,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1405:
	move.l	#$c6,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1406:
	moveq	#57,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1417
line_1408:
	move.l	#$c7,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
line_1409:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1411:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#24,d1
	sub.l	d1,d0
	bne.w	line_1414
line_1412:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$c8,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1413:
	bra.w	line_1415
line_1414:
	move.l	#$c9,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1415:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1409
	jmp	(ENDCOMPI-code).l
line_1417:
	moveq	#58,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#59,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1449
line_1419:
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1420:
	tst.l	-$7dde(a6)
	slt	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_1444
line_1421:
	tst.l	-$7dde(a6)
	bge.w	line_1438
line_1422:
	moveq	#58,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1429
line_1423:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
line_1424:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1425:
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1426:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-$7e06(a6)
line_1427:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1428:
	bra.w	line_1436
line_1429:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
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
	beq.w	line_1433
line_1430:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	jsr	(line_3954-code).l
line_1431:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1432:
	bra.w	line_1434
line_1433:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_1434:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-$7e06(a6)
line_1436:
	bra.w	line_1441
line_1438:
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1439:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1440:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-$7e06(a6)
line_1441:
	moveq	#58,d0
	cmp.l	-$7dea(a6),d0
	bne.w	c_0ca1a
	move.l	#$122,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_1443
c_0ca1a:
	move.l	#$123,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1443:
	bra.w	line_1447
line_1444:
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1445:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-$7e06(a6)
line_1446:
	moveq	#58,d0
	cmp.l	-$7dea(a6),d0
	bne.w	c_0caaa
	move.l	#$ca,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_1447
c_0caaa:
	move.l	#$cb,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1447:
	jmp	(ENDCOMPI-code).l
line_1449:
	moveq	#60,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1454
line_1451:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1452:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cb36
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1453
c_0cb36:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1453:
	move.l	#$cc,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1454:
	moveq	#61,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1465
line_1456:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1457:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1461
line_1458:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1459:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1460:
	bra.w	line_1463
line_1461:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1462:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$7d00,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1463:
	move.l	#$cd,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1465:
	move.l	-$7dea(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#65,d1
	sub.l	d1,d0
	bne.w	line_1472
line_1467:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
line_1468:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1469:
	move.l	#$1f8c3,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1470:
	moveq	#64,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1471
	move.l	#$d5,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1471:
	moveq	#65,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1472
	move.l	#$d6,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1472:
	moveq	#66,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1496
line_1474:
	jsr	(line_2117-code).l
	move.l	-$7e06(a6),-$7df2(a6)
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
line_1475:
	move.l	-$7df2(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7df2(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	cmpi.l	#$ff,-$7de6(a6)
	bne.w	line_1476
	moveq	#-1,d0
	move.l	d0,-$7de6(a6)
line_1476:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7ca6(a6)
	cmpi.l	#$ff,-$7ca6(a6)
	bne.w	line_1477
	moveq	#-1,d0
	move.l	d0,-$7ca6(a6)
line_1477:
	move.l	-$7ca6(a6),d1
	cmp.l	-$7de6(a6),d1
	sne	d1
	moveq	#5,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1478
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'SWAP type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1478:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1479:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	jsr	(line_3954-code).l
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f7e(a6),d0
	move.l	d0,-$7ca2(a6)
line_1480:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bge.w	line_1483
line_1481:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20df2-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
line_1482:
	bra.w	line_1493
line_1483:
	tst.l	-$7de6(a6)
	blt.w	line_1488
line_1484:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1485:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1486:
	tst.l	-$7de6(a6)
	bne.w	line_1487
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1487:
	bra.w	line_1493
line_1488:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_0d060
	move.l	-$7f92(a6),-$7c9e(a6)
	bra.w	c_0d066
c_0d060:
	move.l	-$7f9a(a6),-$7c9e(a6)
c_0d066:
	move.l	-$7c9e(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3e(a6),d0
	move.l	d0,-$7c9a(a6)
line_1489:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1490:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1491:
	move.l	#$0,-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7c9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1492:
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c9e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7c9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1493:
	jmp	(ENDCOMPI-code).l
line_1496:
	moveq	#67,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1507
line_1498:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	addq.l	#1,-$7e06(a6)
line_1499:
	moveq	#28,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1500
	move.l	#$46,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fc6(a6)
	jmp	(INPUTIN-code).l
line_1500:
	addq.l	#1,-$7e06(a6)
line_1501:
	moveq	#88,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1502
	move.l	#$d7,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1502:
	cmpi.l	#$a4,-$7dea(a6)
	bne.w	line_1503
	move.l	#$d8,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1503:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_1507
line_1504:
	move.l	(sp)+,-$7c8a(a6)
	rts
c_0d260:
	lea	$4(sp),a1
	lea	-$7c8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1504(pc)
line_1505:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7c8a(a6),-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1506:
	rts
line_1507:
	moveq	#68,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1514
line_1510:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0d2f6
line_1511:
	move.l	#$bf,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2117-code).l
	jsr	(line_2156-code).l
line_1512:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1513
	addq.l	#1,-$7e06(a6)
line_1513:
	bra.w	line_1510
c_0d2f6:
	jmp	(ENDCOMPI-code).l
line_1514:
	moveq	#69,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1538
line_1516:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1517:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1518
	addq.l	#1,-$7e06(a6)
line_1518:
	moveq	#0,d0
	move.l	d0,-$7de2(a6)
line_1519:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1520
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7de2(a6)
line_1520:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1521
	addq.l	#1,-$7e06(a6)
line_1521:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1522
	jsr	(line_2117-code).l
	move.l	#$1f8e0,d1
	move.l	-$7de2(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7de2(a6)
line_1522:
	move.l	-$7de2(a6),d0
	tst.l	d0
	beq.w	line_1525
line_1523:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	ble.w	line_1524
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1524:
	move.l	#$d9,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1525:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1527
	addq.l	#1,-$7e06(a6)
line_1527:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1528
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$da,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1528:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1529
	addq.l	#1,-$7e06(a6)
line_1529:
	moveq	#0,d0
	move.l	d0,-$7de2(a6)
line_1530:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1531
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7de2(a6)
line_1531:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1532
	addq.l	#1,-$7e06(a6)
line_1532:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1533
	jsr	(line_2117-code).l
	move.l	#$1f8e0,d1
	move.l	-$7de2(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7de2(a6)
line_1533:
	move.l	-$7de2(a6),d0
	tst.l	d0
	beq.w	line_1536
line_1534:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	ble.w	line_1535
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1535:
	move.l	#$db,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1536:
	jmp	(ENDCOMPI-code).l
line_1538:
	moveq	#70,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1572
line_1540:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d674
	jsr	(line_2117-code).l
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	tst.l	d0
	bne.w	c_0d63e
	jmp	(NOEXIT-code).l
	bra.w	line_1541
c_0d63e:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_0d662
	neg.l	d0
c_0d662:
	subq.l	#1,d0
	beq.w	line_1541
	jmp	(NOEXIT-code).l
line_1541:
	move.l	$6c(a5),$68(a5)
c_0d674:
	tst.l	-$7fe2(a6)
	ble.w	line_1563
line_1542:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1555
line_1543:
	move.l	-$7c62(a6),d0
	tst.l	d0
	beq.w	line_1552
line_1544:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
line_1545:
	move.l	-$7c62(a6),d0
	ext.l	d0
	subq.l	#8,d0
	bne.w	line_1548
line_1546:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7c62(a6),d0
	swap	d0
	ext.l	d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1547:
	bra.w	line_1549
line_1548:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7c62(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_1549:
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_1551:
	bra.w	line_1553
line_1552:
	jmp	(NOEXIT-code).l
line_1553:
	bra.w	line_1560
line_1555:
	move.l	-$7c62(a6),d0
	tst.l	d0
	beq.w	line_1559
line_1556:
	move.l	-$7c5e(a6),d0
	tst.l	d0
	beq.w	line_1557
	move.l	-$7e16(a6),d0
	sub.l	-$7c5e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c5e(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_1557:
	move.l	#$0,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7c5e(a6)
	addq.l	#2,-$7e16(a6)
line_1558:
	bra.w	line_1560
line_1559:
	jsr	(line_3588-code).l
line_1560:
	bra.w	line_1566
line_1563:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$3c,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1564:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1566
line_1565:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_1566:
	jmp	(ENDCOMPI-code).l

NOEXIT:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'Bad EXIT',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1570:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1571
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1571:
	jmp	(ENDCOMPI-code).l
line_1572:
	moveq	#71,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1580
line_1574:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1577
line_1575:
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1576:
	bra.w	line_1578
line_1577:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_1578:
	move.l	#$dc,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1580:
	moveq	#72,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1588
line_1582:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1585
line_1583:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1584:
	bra.w	line_1586
line_1585:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_1586:
	move.l	#$dd,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1588:
	moveq	#74,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1614
line_1590:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cb2(a6)
line_1591:
	moveq	#39,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1592
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	jsr	(line_1189-code).l
	move.l	#$51,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1592:
	moveq	#87,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1593
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	jsr	(line_1189-code).l
	move.l	#$de,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1593:
	moveq	#35,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1594
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	jsr	(line_1189-code).l
	move.l	#$df,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1594:
	moveq	#107,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1595
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	jsr	(line_1189-code).l
	move.l	#$e0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1595:
	moveq	#104,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1596
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	jsr	(line_1189-code).l
	move.l	#$e1,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1596:
	moveq	#43,d0
	cmp.l	-$7cb2(a6),d0
	bne.w	line_1597
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	jmp	(ENDCOMPI-code).l
line_1597:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1614
line_1598:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1599:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
	moveq	#0,d0
	move.l	d0,-$7df2(a6)
line_1600:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1602
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_1602
	move.l	-$7dee(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.b	d0,(a0)
line_1602:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7dee(a6)
line_1603:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8e0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a968-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_1604:
	moveq	#32,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1605
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_1605:
	moveq	#51,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1606
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
line_1606:
	moveq	#71,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1607
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1607:
	move.l	-$7df2(a6),d0
	tst.l	d0
	beq.w	line_1608
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_1608
	move.l	-$7df2(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e16(a6),d0
	sub.l	-$7df2(a6),d0
	move.b	d0,(a0)
line_1608:
	moveq	#32,d0
	cmp.l	-$7dea(a6),d0
	beq.w	line_1609
	move.l	#$0,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7df2(a6)
line_1609:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1600
line_1610:
	move.l	-$7df2(a6),d0
	tst.l	d0
	beq.w	line_1611
	subq.l	#2,-$7e16(a6)
line_1611:
	moveq	#71,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1612
	move.l	#$dc,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1612:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_1613
	move.l	-$7dee(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.b	d0,(a0)
line_1613:
	jmp	(ENDCOMPI-code).l
line_1614:
	moveq	#75,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1635
line_1617:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#29,d1
	sub.l	d1,d0
	bne.w	line_1622
line_1618:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1619:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_1620
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_1620:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1621:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$e5,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1622:
	move.l	#$1f8c0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_0dfac-code).l
	lea	$c(sp),sp
line_1624:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e06(a6)
	cmpi.l	#$ff,-$7de6(a6)
	bne.w	line_1625
	moveq	#-1,d0
	move.l	d0,-$7de6(a6)
line_1625:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1626:
	move.l	-$7e06(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#76,d1
	sub.l	d1,d0
	bne.w	line_1627
	jsr	(line_2117-code).l
	move.l	#$1f9c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$e3,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1627:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#77,d1
	sub.l	d1,d0
	bne.w	line_1628
	addq.l	#1,-$7e06(a6)
	move.l	#$1f9c3,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f96(a6),-(sp)
	jsr	(c_0dfac-code).l
	lea	$c(sp),sp
	move.l	#$e6,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1628:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00e0		; sub.l	#$e0,d1
	seq	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_1629
	jsr	(line_2117-code).l
	move.l	#$e2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1629:
	move.l	#$1f9c3,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f96(a6),-(sp)
	jsr	(c_0dfac-code).l
	lea	$c(sp),sp
	addq.l	#1,-$7e06(a6)
	move.l	#$1fbcf,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7f92(a6),-(sp)
	jsr	(c_0dfac-code).l
	lea	$c(sp),sp
line_1630:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$e4,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1631:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7d12(a6)
	rts
c_0dfac:
	lea	$4(sp),a1
	lea	-$7d12(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1631(pc)
line_1632:
	jsr	(line_2117-code).l
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d92(a6)
	jsr	(line_2739-code).l
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fe2(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1633:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1634:
	rts
line_1635:
	moveq	#79,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1640
line_1637:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1638
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1638:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1639
	addq.l	#1,-$7e06(a6)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1639:
	jsr	(line_2117-code).l
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0a9a6-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1640:
	moveq	#80,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1652
line_1642:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$008c		; sub.l	#$8c,d1
	seq	d1
	ext.w	d1
	ext.l	d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-$7de2(a6)
	move.l	-$7de2(a6),d0
	tst.l	d0
	beq.w	line_1643
	addq.l	#1,-$7e06(a6)
line_1643:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1644:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1645:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1646:
	move.l	-$7de2(a6),d1
	move.l	-$7e06(a6),d2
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
	move.l	d0,-$7de2(a6)
	move.l	-$7de2(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1649
line_1647:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1648:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1649:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1651:
	move.l	-$7de2(a6),d0
	dc.w	$d0bc,$0000,$00cf		; add.l	#$cf,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1652:
	moveq	#81,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1654
	move.l	#$37,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1654:
	moveq	#82,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1658
line_1655:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	line_1656
	addq.l	#1,-$7e06(a6)
	move.l	#$e9,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1656:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#26,d1
	sub.l	d1,d0
	bne.w	c_0e3c0
	addq.l	#1,-$7e06(a6)
	move.l	#$bc,-$7de6(a6)
	bra.w	line_1657
c_0e3c0:
	move.l	#$e8,-$7de6(a6)
line_1657:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de6(a6),-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1658:
	moveq	#85,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1699
line_1660:
	jsr	(line_2117-code).l
line_1661:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1674
line_1662:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1663:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1664:
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#88,d1
	sub.l	d1,d0
	bne.w	line_1669
line_1665:
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
line_1666:
	move.l	#$1fbcc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$57,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1667:
	jmp	(ENDCOMPI-code).l
line_1668:
	bra.w	line_1672
line_1669:
	move.l	#$1f9f0,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e83c-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1670:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1671:
	moveq	#14,d0
	move.l	d0,-$7df2(a6)
line_1672:
	bra.w	line_1684
line_1674:
	move.l	#$1f9cc,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0e83c-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1675:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1676:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	slt	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_1682
line_1677:
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1678:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$44c,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1679:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1680:
	moveq	#13,d0
	move.l	d0,-$7df2(a6)
line_1681:
	bra.w	line_1684
line_1682:
	move.l	#$1f9fc,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e83c-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1683:
	moveq	#88,d0
	move.l	d0,-$7df2(a6)
line_1684:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#21,d0
	sub.l	d0,d1
	seq	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_1689
line_1687:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1fbfc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1688:
	bra.w	line_1690
line_1689:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1690:
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1692:
	jmp	(ENDCOMPI-code).l
line_1693:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	rts
c_0e83c:
	lea	$4(sp),a1
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1693(pc)
line_1694:
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
line_1695:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1696:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
line_1697:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1698:
	rts
line_1699:
	moveq	#86,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1707
line_1701:
	moveq	#0,d0
	move.l	d0,-$7de2(a6)
line_1702:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1703
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	moveq	#2,d0
	move.l	d0,-$7de2(a6)
line_1703:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1704
	addq.l	#1,-$7e06(a6)
line_1704:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1705
	jsr	(line_2117-code).l
	move.l	#$1f8c0,d1
	move.l	-$7de2(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7de2(a6)
line_1705:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	ble.w	line_1706
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1706:
	move.l	#$ea,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1707:
	moveq	#96,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1709
	move.l	#$eb,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1709:
	moveq	#99,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	moveq	#102,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#103,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1734
line_1710:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	line_1711
	addq.l	#1,-$7e06(a6)
line_1711:
	moveq	#0,d0
	move.l	d0,-$7df2(a6)
	movea.l	-$7bcc(a6),a0
	move.l	-$7e06(a6),(a0)
	moveq	#1,d0
	move.l	d0,-$7eba(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_1712
	jsr	(line_2117-code).l
line_1712:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1717
line_1713:
	addq.l	#1,-$7e06(a6)
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	addq.l	#1,-$7eba(a6)
	addq.l	#2,-$7df2(a6)
line_1714:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	line_1715
	addq.l	#1,-$7e06(a6)
	addq.l	#2,-$7df2(a6)
line_1715:
	jsr	(line_2117-code).l
line_1716:
	bra.w	line_1712
line_1717:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_1718
	addq.l	#1,-$7e06(a6)
line_1718:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
line_1719:
	move.l	-$7eba(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0eca0
line_1720:
	movea.l	-$7bcc(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_1721:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	line_1724
line_1722:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1723:
	bra.w	line_1725
line_1724:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1725:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0eca0:
	cmp.l	a3,d0
	bge.w	line_1720
	movea.l	(sp)+,a3
line_1727:
	moveq	#99,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1728
	move.l	#$c2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1728:
	moveq	#102,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1729
	move.l	#$c3,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1729:
	moveq	#103,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1730
	move.l	#$c4,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1730:
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_1731:
	movea.l	-$7bcc(a6),a0
	move.l	(a0),-$7e06(a6)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_1732
	jsr	(line_2117-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
line_1732:
	movea.l	-$7bcc(a6),a2
	move.l	-$7eba(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e06(a6)
line_1733:
	jmp	(ENDCOMPI-code).l
line_1734:
	move.l	-$7dea(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#101,d1
	sub.l	d1,d0
	bne.w	line_1754
line_1736:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
line_1737:
	move.l	#$fcc0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_0ee56-code).l
	addq.l	#8,sp
line_1738:
	move.l	#$fcc2,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_0ee56-code).l
	addq.l	#8,sp
line_1739:
	move.l	#$fcc6,-(sp)
	move.l	-$7fae(a6),-(sp)
	jsr	(c_0ee56-code).l
	addq.l	#8,sp
line_1740:
	move.l	#$fcce,-(sp)
	move.l	-$7faa(a6),-(sp)
	jsr	(c_0ee56-code).l
	addq.l	#8,sp
line_1741:
	move.l	#$fcde,-(sp)
	move.l	-$7fa6(a6),-(sp)
	jsr	(c_0ee56-code).l
	addq.l	#8,sp
line_1742:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),-$7e06(a6)
	move.l	#$1f8fe,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1743:
	moveq	#100,d0
	cmp.l	-$7dea(a6),d0
	bne.w	c_0ee38
	move.l	#$ec,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_1744
c_0ee38:
	move.l	#$ed,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1744:
	jmp	(ENDCOMPI-code).l
line_1745:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	rts
c_0ee56:
	lea	$4(sp),a1
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1745(pc)
line_1746:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
line_1747:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1748:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1751
line_1749:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	moveq	#0,d1
	subq.w	#1,d1
	and.l	d0,d1
	moveq	#16,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_1750:
	bra.w	line_1752
line_1751:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d1
	ext.l	d1
	move.l	#$ff00000,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1752:
	rts
line_1754:
	moveq	#108,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1756
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$ee,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1756:
	moveq	#109,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1757
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$ef,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1757:
	cmpi.l	#$141,-$7dea(a6)
	seq	d0
	moveq	#110,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#111,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1758
	move.l	#$2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1758:
	moveq	#118,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1759
	move.l	#$108,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1759:
	cmpi.l	#$81,-$7dea(a6)
	seq	d1
	cmpi.l	#$82,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1765
line_1760:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1761:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1fcc0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1762:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0f13a
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1fcc4,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1763
c_0f13a:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1763:
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1fccc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1764:
	move.l	#$f0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1765:
	cmpi.l	#$91,-$7dea(a6)
	bne.w	line_1778
line_1767:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$ffff8240,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_1768:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1777
line_1769:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1773
line_1770:
	move.l	-$7dbe(a6),d0
	tst.l	d0
	beq.w	line_1771
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_1771:
	jsr	(line_2117-code).l
	move.l	#$1fac0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1772:
	bra.w	line_1774
line_1773:
	addq.l	#2,-$7dbe(a6)
line_1774:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1776
	addq.l	#1,-$7e06(a6)
line_1776:
	bra.w	line_1768
line_1777:
	jmp	(ENDCOMPI-code).l
line_1778:
	cmpi.l	#$92,-$7dea(a6)
	bne.w	line_1780
	jmp	(LISTIN-code).l
line_1780:
	cmpi.l	#$93,-$7dea(a6)
	bne.w	line_1781
	moveq	#1,d0
	move.l	d0,-$7c8e(a6)
	jmp	(PRINTIN-code).l
line_1781:
	cmpi.l	#$94,-$7dea(a6)
	bne.w	line_1782
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7dea(a6)
	addq.l	#1,-$7e06(a6)
line_1782:
	cmpi.l	#$95,-$7dea(a6)
	bne.w	line_1783
	jsr	(line_2117-code).l
	jmp	(ENDCOMPI-code).l
line_1783:
	cmpi.l	#$96,-$7dea(a6)
	bne.w	line_1817
line_1784:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1785
	jsr	(line_1788-code).l
	move.l	#$f1,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1785:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0f372
line_1786:
	addq.l	#1,-$7e06(a6)
	jsr	(line_1788-code).l
	move.l	#$f2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1787:
	bra.w	line_1785
c_0f372:
	jmp	(ENDCOMPI-code).l
line_1788:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e06(a6)
line_1790:
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1791:
	rts
line_1792:
	move.l	(sp)+,-$7c8a(a6)
	rts
c_0f3d8:
	lea	$4(sp),a1
	lea	-$7c8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1792(pc)
line_1793:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1794:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1795:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1796:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1797:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8dc,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1798:
	moveq	#21,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1801
line_1799:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_1800:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_1801:
	move.l	-$7c8a(a6),-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1803:
	rts
line_1804:
	move.l	(sp)+,-$7c8a(a6)
	move.l	(sp)+,-$7cae(a6)
	rts
c_0f554:
	lea	$4(sp),a1
	lea	-$7cae(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7c8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1804(pc)
line_1805:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1806:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1807:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1808:
	move.l	-$7cae(a6),d0
	tst.l	d0
	beq.w	line_1809
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8ce,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1809:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1814
line_1810:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1811:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1812:
	move.l	-$7c8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1813:
	bra.w	line_1815
line_1814:
	move.l	-$7c8a(a6),-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1815:
	rts
line_1817:
	cmpi.l	#$97,-$7dea(a6)
	bne.w	line_1819
	move.l	#$f3,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1819:
	cmpi.l	#$98,-$7dea(a6)
	bne.w	line_1820
	move.l	#$f4,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1820:
	cmpi.l	#$99,-$7dea(a6)
	bne.w	line_1821
	move.l	#$f5,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1821:
	cmpi.l	#$9a,-$7dea(a6)
	bne.w	line_1822
	move.l	#$f6,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1822:
	cmpi.l	#$9b,-$7dea(a6)
	bne.w	line_1823
	move.l	#$f8,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0f554-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1823:
	cmpi.l	#$9c,-$7dea(a6)
	bne.w	line_1824
	move.l	#$fa,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0f554-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1824:
	cmpi.l	#$9d,-$7dea(a6)
	bne.w	line_1825
	move.l	#$fc,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0f554-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1825:
	cmpi.l	#$9e,-$7dea(a6)
	bne.w	line_1826
	move.l	#$fe,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0f554-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1826:
	cmpi.l	#$9f,-$7dea(a6)
	bne.w	line_1827
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0f7fe
	move.l	#$10c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	c_0f80c
c_0f7fe:
	move.l	#$f7,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
c_0f80c:
	jmp	(ENDCOMPI-code).l
line_1827:
	cmpi.l	#$a1,-$7dea(a6)
	bne.w	line_1844
line_1828:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1829:
	moveq	#88,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1830
	addq.l	#2,-$7e06(a6)
	move.l	#$100,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1830:
	cmpi.l	#$a3,-$7dea(a6)
	bne.w	line_1831
	addq.l	#2,-$7e06(a6)
	move.l	#$101,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1831:
	cmpi.l	#$a4,-$7dea(a6)
	bne.w	line_1832
	addq.l	#2,-$7e06(a6)
	move.l	#$102,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1832:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1833:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1834:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1835:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1836
	move.l	#$103,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1836:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1837:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1838
	addq.l	#1,-$7e06(a6)
line_1838:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0f9b0
	jsr	(c_11e00-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),-$7fc2(a6)
	bra.w	line_1839
c_0f9b0:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1839:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1840
	addq.l	#1,-$7e06(a6)
line_1840:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0fa38
	jsr	(c_11e00-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),-$7fc2(a6)
	bra.w	line_1841
c_0fa38:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1841:
	move.l	-$7faa(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1842:
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1843:
	move.l	#$104,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1844:
	cmpi.l	#$a2,-$7dea(a6)
	bne.w	line_1853
line_1846:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_1847:
	moveq	#88,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_1848
	addq.l	#2,-$7e06(a6)
	move.l	#$105,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1848:
	cmpi.l	#$a4,-$7dea(a6)
	bne.w	line_1849
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$106,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1849:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1850:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1851:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1852:
	move.l	#$107,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1853:
	cmpi.l	#$b7,-$7dea(a6)
	bne.w	line_1883
line_1855:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1856:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	blt.w	line_1869
line_1857:
	move.l	#$1f8c4,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1858:
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
line_1859:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1864
line_1860:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_20df2-code).l
	lea	$10(sp),sp
line_1861:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fd64
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
	bra.w	line_1862
c_0fd64:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
line_1862:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_206a6-code).l
	lea	$10(sp),sp
line_1863:
	bra.w	line_1867
line_1864:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_1f1a4-code).l
	lea	$1c(sp),sp
line_1865:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
line_1866:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7de6(a6),-(sp)
	jsr	(c_1f8a8-code).l
	lea	$1c(sp),sp
line_1867:
	bra.w	line_1880
line_1869:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1872
line_1870:
	move.l	-$7ede(a6),-$7db6(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#6,d0
	move.l	d0,-$7e82(a6)
line_1871:
	bra.w	line_1873
line_1872:
	move.l	#$1f8c4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f76(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
	moveq	#2,d0
	move.l	d0,-$7e82(a6)
line_1873:
	addq.l	#2,-$7e06(a6)
	jsr	(line_2117-code).l
line_1875:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1878
line_1876:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0ff98
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
	bra.w	line_1877
c_0ff98:
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
line_1877:
	bra.w	line_1880
line_1878:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1879:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	-$7e82(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
	move.l	-$7e82(a6),-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
line_1880:
	jmp	(ENDCOMPI-code).l
line_1883:
	cmpi.l	#$115,-$7dea(a6)
	bne.w	line_1885
	jsr	(line_3587-code).l
	jmp	(ENDCOMPI-code).l
line_1885:
	cmpi.l	#$116,-$7dea(a6)
	bne.w	line_1890
line_1886:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0095		; sub.l	#$95,d0
	bne.w	line_1887
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_100a8
	jsr	(line_2117-code).l
c_100a8:
	jmp	(ENDCOMPI-code).l
line_1887:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1888:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_1011c
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1889
c_1011c:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1889:
	move.l	#$49,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1890:
	cmpi.l	#$117,-$7dea(a6)
	bne.w	line_1901
line_1892:
	subq.l	#1,-$7e06(a6)
line_1893:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
line_1895:
	move.l	#$1f8d3,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1897:
	move.l	#$109,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1898:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1893
line_1900:
	jmp	(ENDCOMPI-code).l
line_1901:
	cmpi.l	#$118,-$7dea(a6)
	bne.w	line_1909
line_1903:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1904
	jsr	(line_2117-code).l
line_1904:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1905
	addq.l	#1,-$7e06(a6)
line_1905:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1906
	jsr	(line_2117-code).l
line_1906:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1907
	addq.l	#1,-$7e06(a6)
line_1907:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1908
	jsr	(line_2117-code).l
line_1908:
	jmp	(ENDCOMPI-code).l
line_1909:
	cmpi.l	#$119,-$7dea(a6)
	seq	d1
	cmpi.l	#$11a,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1911
	jmp	(ENDCOMPI-code).l
line_1911:
	cmpi.l	#$11b,-$7dea(a6)
	bne.w	line_1917
line_1912:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1913:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1914
	addq.l	#1,-$7e06(a6)
line_1914:
	move.l	-$7e06(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e06(a6),d0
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
	beq.w	c_1035c
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1915
c_1035c:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1915:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_103c2
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	bra.w	line_1916
c_103c2:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1916:
	move.l	#$ce,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1917:
	cmpi.l	#$11c,-$7dea(a6)
	sge	d1
	cmpi.l	#$121,-$7dea(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1919
	jsr	(line_2117-code).l
	jmp	(ENDCOMPI-code).l
line_1919:
	cmpi.l	#$121,-$7dea(a6)
	bne.w	line_1923
line_1920:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1921:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1922:
	move.l	#$d4,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1923:
	cmpi.l	#$122,-$7dea(a6)
	bne.w	line_1925
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$10a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1925:
	cmpi.l	#$123,-$7dea(a6)
	bne.w	line_1929
line_1926:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1927:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1928:
	move.l	#$10b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1929:
	cmpi.l	#$124,-$7dea(a6)
	bne.w	line_1931
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$d3,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1931:
	cmpi.l	#$125,-$7dea(a6)
	bne.w	line_1932
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$10d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1932:
	cmpi.l	#$126,-$7dea(a6)
	bne.w	line_1933
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$10e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1933:
	cmpi.l	#$127,-$7dea(a6)
	bne.w	line_1934
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$10f,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1934:
	cmpi.l	#$128,-$7dea(a6)
	bne.w	line_1935
	move.l	#$2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1935:
	cmpi.l	#$129,-$7dea(a6)
	bne.w	line_1940
line_1936:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	jsr	(c_11e00-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_1937:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7de2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$110,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e06(a6)
line_1938:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1939
	jsr	(line_2117-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
	addq.l	#1,-$7e06(a6)
line_1939:
	jmp	(ENDCOMPI-code).l
line_1940:
	cmpi.l	#$12a,-$7dea(a6)
	seq	d1
	cmpi.l	#$12b,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1946
line_1942:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1943:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f9c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_1944:
	move.l	#$c5,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
	addq.l	#1,-$7e06(a6)
line_1945:
	jmp	(ENDCOMPI-code).l
line_1946:
	cmpi.l	#$12c,-$7dea(a6)
	bne.w	line_1948
	move.l	#$c0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1948:
	cmpi.l	#$12d,-$7dea(a6)
	bne.w	line_1949
	move.l	#$c1,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1949:
	cmpi.l	#$12e,-$7dea(a6)
	bne.w	line_1950
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00a1		; sub.l	#$a1,d0
	bne.w	c_108c4
	addq.l	#1,-$7e06(a6)
	move.l	#$111,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	c_108d2
c_108c4:
	move.l	#$112,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
c_108d2:
	jmp	(ENDCOMPI-code).l
line_1950:
	cmpi.l	#$12f,-$7dea(a6)
	bne.w	line_1951
	move.l	#$113,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1951:
	cmpi.l	#$130,-$7dea(a6)
	bne.w	line_1952
	move.l	#$114,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1952:
	cmpi.l	#$131,-$7dea(a6)
	bne.w	line_1953
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$115,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1953:
	cmpi.l	#$132,-$7dea(a6)
	bne.w	line_1960
line_1954:
	subq.l	#1,-$7e06(a6)
line_1955:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	jsr	(line_2117-code).l
line_1957:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$116,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1958:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1955
line_1959:
	jmp	(ENDCOMPI-code).l
line_1960:
	cmpi.l	#$133,-$7dea(a6)
	bne.w	line_1965
line_1962:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	jsr	(line_2117-code).l
line_1963:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1964
	move.l	#$117,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1964:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$118,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1965:
	cmpi.l	#$134,-$7dea(a6)
	bne.w	line_1969
line_1967:
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	jsr	(line_2117-code).l
line_1968:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$119,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1969:
	cmpi.l	#$136,-$7dea(a6)
	bne.w	line_1973
line_1971:
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	addq.l	#2,-$7e06(a6)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_1972:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	33,'Tokenizer error line - error code'
	jsr	$13e0(a5)
	move.l	-$7e06(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
	jmp	(ENDCOMPI-code).l
line_1973:
	cmpi.l	#$137,-$7dea(a6)
	bne.w	line_1976
line_1975:
	move.l	#$11b,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1976:
	cmpi.l	#$138,-$7dea(a6)
	bne.w	line_1984
line_1978:
	moveq	#1,d0
	move.l	d0,-$7df2(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1979:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1983
line_1980:
	addq.l	#1,-$7df2(a6)
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c1,d1
	moveq	#32,d2
	moveq	#-1,d0
	lsr.l	d2,d0
	sub.l	-$7df2(a6),d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_1981:
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	-$7df2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_1982:
	bra.w	line_1979
line_1983:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$11c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1984:
	cmpi.l	#$139,-$7dea(a6)
	bne.w	line_1986
	move.l	#$11d,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1986:
	cmpi.l	#$13a,-$7dea(a6)
	bne.w	line_1987
	move.l	#$11e,-(sp)
	jsr	(c_0d260-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1987:
	cmpi.l	#$13b,-$7dea(a6)
	seq	d1
	cmpi.l	#$13c,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1992
line_1988:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1989
	jsr	(line_2117-code).l
line_1989:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1990
	addq.l	#1,-$7e06(a6)
line_1990:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1991
	jsr	(line_2117-code).l
line_1991:
	move.l	#$2,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1992:
	cmpi.l	#$13e,-$7dea(a6)
	bne.w	line_1994
	jmp	(ENDCOMPI-code).l
line_1994:
	cmpi.l	#$13e,-$7dea(a6)
	seq	d0
	cmpi.l	#$13f,-$7dea(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$140,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1999
line_1995:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1996
	jsr	(line_2117-code).l
line_1996:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1997
	addq.l	#1,-$7e06(a6)
line_1997:
	movea.l	-$7bf0(a6),a2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1998
	jsr	(line_2117-code).l
line_1998:
	jmp	(ENDCOMPI-code).l
line_1999:
	cmpi.l	#$142,-$7dea(a6)
	bne.w	line_2001
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_10eb0
	move.l	#$129,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	c_10ebe
c_10eb0:
	move.l	#$11f,-(sp)
	jsr	(c_0f3d8-code).l
	addq.l	#4,sp
c_10ebe:
	jmp	(ENDCOMPI-code).l
line_2001:
	cmpi.l	#$143,-$7dea(a6)
	bne.w	line_2014
line_2002:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	bne.w	line_2011
line_2003:
	move.l	-$7e06(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	-$7e06(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_2011
line_2004:
	addq.l	#2,-$7e06(a6)
	move.l	-$7e06(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
line_2005:
	moveq	#4,d0
	cmp.l	-$7df2(a6),d0
	bgt.w	line_2009
line_2006:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e06(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e06(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$14d8(a5)			; UPPER$
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21c8e-code).l
	addq.l	#6,sp
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
line_2007:
	addq.l	#4,-$7e06(a6)
	subq.l	#4,-$7df2(a6)
line_2008:
	bra.w	line_2005
line_2009:
	move.l	-$7df2(a6),d0
	tst.l	d0
	beq.w	line_2010
	move.l	-$7df2(a6),d0
	add.l	d0,-$7e06(a6)
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Odd INLINE length'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_2010:
	jmp	(ENDCOMPI-code).l
line_2011:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$128,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_2014:
	cmpi.l	#$144,-$7dea(a6)
	bne.w	line_2016
	addq.l	#4,-$7e06(a6)
	jsr	(line_2117-code).l
	jmp	(ENDCOMPI-code).l
line_2016:
	cmpi.l	#$145,-$7dea(a6)
	bne.w	line_2017
	addq.l	#3,-$7e06(a6)
	jmp	(ENDCOMPI-code).l
line_2017:
	cmpi.l	#$146,-$7dea(a6)
	bne.w	line_2018
	jmp	(ENDCOMPI-code).l
line_2018:
	cmpi.l	#$147,-$7dea(a6)
	seq	d1
	cmpi.l	#$148,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2059
line_2019:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2020:
	addq.l	#1,-$7e06(a6)
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
line_2021:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$fc62,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2022:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),-$7e06(a6)
line_2023:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	NO_MOV
line_2024:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
line_2025:
	tst.l	-$7fe2(a6)
	bgt.w	line_2026
	jmp	(ENDCOMPI-code).l
line_2026:
	moveq	#32,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	cmpi.l	#$148,-$7dea(a6)
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$80,-$7fe2(a6)
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2027
	jmp	(NO_MOV-code).l
line_2027:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2028:
	move.l	-$7dda(a6),d0
	tst.l	d0
	beq.w	line_2032
line_2029:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2030:
	move.l	-$7f3a(a6),-$7d4e(a6)
	move.l	-$7f36(a6),-$7d52(a6)
line_2031:
	bra.w	line_2033
line_2032:
	move.l	-$7f5a(a6),-$7d4e(a6)
	move.l	-$7f56(a6),-$7d52(a6)
line_2033:
	cmpi.l	#$148,-$7dea(a6)
	bne.w	line_2035
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7fe2(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_11280
c_11254:
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_11280:
	cmp.l	a3,d0
	ble.w	c_11254
	movea.l	(sp)+,a3
	jmp	(ENDCOMPI-code).l
line_2035:
	move.l	-$7fe2(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_2036
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_11304
c_112d8:
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_11304:
	cmp.l	a3,d0
	ble.w	c_112d8
	movea.l	(sp)+,a3
line_2036:
	bra.w	line_2056

NO_MOV:
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2039:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2040:
	move.l	-$7dda(a6),d0
	tst.l	d0
	beq.w	line_2044
line_2041:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2042:
	move.l	-$7f3a(a6),-$7d4e(a6)
	move.l	-$7f36(a6),-$7d52(a6)
line_2043:
	bra.w	line_2045
line_2044:
	move.l	-$7f5a(a6),-$7d4e(a6)
	move.l	-$7f56(a6),-$7d52(a6)
line_2045:
	cmpi.l	#$147,-$7dea(a6)
	bne.w	line_2052
line_2047:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2048:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2049:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2050:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$a,-(sp)
	jsr	(c_1e8ee-code).l
	addq.l	#4,sp
	move.l	#$10,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7df2(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7df2(a6),d0
	bra.w	c_11584
c_11558:
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7df2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7df2(a6)
c_11584:
	cmp.l	a3,d0
	ble.w	c_11558
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1ee40-code).l
	addq.l	#8,sp
line_2051:
	bra.w	line_2056
line_2052:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2053:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2054:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$c,-(sp)
	jsr	(c_1e8ee-code).l
	addq.l	#4,sp
	move.l	#$12,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
line_2055:
	moveq	#1,d0
	move.l	d0,-$7df2(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7df2(a6),d0
	bra.w	c_116f2
c_116c6:
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7df2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7df2(a6)
c_116f2:
	cmp.l	a3,d0
	ble.w	c_116c6
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1ee40-code).l
	addq.l	#8,sp
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$ffffffe8,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1ee40-code).l
	addq.l	#8,sp
line_2056:
	jmp	(ENDCOMPI-code).l
line_2059:
	cmpi.l	#$149,-$7dea(a6)
	bne.w	line_2069
line_2061:
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
line_2062:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_2066
line_2063:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2064:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),-$7e06(a6)
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2065:
	bra.w	line_2067
line_2066:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2067:
	move.l	#$120,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_2069:
	cmpi.l	#$14a,-$7dea(a6)
	bne.w	line_2081
line_2071:
	move.l	-$7e06(a6),-$7df2(a6)
	jsr	(line_2117-code).l
	addq.l	#1,-$7e06(a6)
line_2072:
	jsr	(line_2117-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2073:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_2077
line_2074:
	addq.l	#1,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2075:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),-$7e06(a6)
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2076:
	bra.w	line_2079
line_2077:
	lea	-$7e06(a6),a1
	lea	-$7df2(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_2117-code).l
	move.l	-$7df2(a6),-$7e06(a6)
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2078:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2079:
	move.l	#$121,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_2081:
	cmpi.l	#$14b,-$7dea(a6)
	seq	d1
	cmpi.l	#$14c,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2087
line_2083:
	jsr	(line_2117-code).l
line_2084:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2085:
	move.l	-$7f9a(a6),-(sp)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_2086:
	cmpi.l	#$14b,-$7dea(a6)
	bne.w	c_11a2a
	move.l	#$124,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_2087
c_11a2a:
	move.l	#$125,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_2087:
	cmpi.l	#$14d,-$7dea(a6)
	bne.w	line_2089
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7e06(a6),d0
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
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	addq.l	#1,-$7e06(a6)
	move.l	#$126,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_2089:
	cmpi.l	#$14e,-$7dea(a6)
	bne.w	line_2107
line_2090:
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7df2(a6)
	addq.l	#4,-$7e06(a6)
	jsr	(line_2117-code).l
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7de2(a6)
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7e06(a6)
line_2091:
	jsr	(line_2117-code).l
	move.l	-$7e16(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7dee(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7dde(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
	jsr	(line_2156-code).l
line_2092:
	cmpi.l	#$7ffe,-$7de2(a6)
	bge.w	line_2095
line_2093:
	move.l	#$0,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7de2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_2094:
	bra.w	line_2096
line_2095:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_1da32-code).l
	addq.l	#8,sp
line_2096:
	move.l	-$7e16(a6),d0
	sub.l	-$7dee(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dee(a6),-(sp)
	jsr	(c_1ef44-code).l
	addq.l	#8,sp
line_2098:
	move.l	-$7df2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	move.l	d0,-$7dce(a6)
line_2099:
	move.l	-$7dce(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	cmp.l	-$7de2(a6),d0
	beq.w	line_2100
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	49,'MEMORY_BLOCK size error (may be multiple defined)'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_2100:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_2102
line_2101:
	move.l	-$7dce(a6),d1
	addq.l	#8,d1
	move.l	-$7e16(a6),d2
	move.l	-$7de2(a6),d0
	movea.l	d1,a1
	movea.l	d2,a2
	lsr.l	#2,d0
	bcc.s	c_11c92
	move.w	(a1)+,(a2)+
c_11c92:
	lsr.l	#1,d0
	bcc.s	c_11c98
	move.l	(a1)+,(a2)+
c_11c98:
	lsr.l	#1,d0
	bcc.s	c_11ca0
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_11ca0:
	lsr.l	#1,d0
	bcs.s	c_11cae
	bcc.s	c_11cb6
c_11ca6:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_11cae:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_11cb6:
	dbra	d0,c_11ca6
line_2102:
	move.l	-$7de2(a6),d0
	add.l	d0,-$7e16(a6)
	jmp	(ENDCOMPI-code).l
line_2107:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'* Uncompiled statement $',$16
	jsr	$13e0(a5)
	move.l	-$7dea(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_11d0c
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_11d0c:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_2110:
	cmpi.l	#$438,-$7dfe(a6)
	bne.w	c_11d3c
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7da2(a6)
	bra.w	line_2111
c_11d3c:
	move.l	-$7dfe(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7da2(a6)
line_2111:
	subq.l	#1,-$7e06(a6)
c_11d52:
	move.l	-$7da2(a6),d0
	cmp.l	-$7e06(a6),d0
	ble.w	c_11d6c
	addq.l	#1,-$7e06(a6)
	jsr	(line_370-code).l
	bra.w	c_11d52
c_11d6c:
	move.l	-$7da2(a6),-$7e06(a6)

ENDCOMPI:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2114
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_2114
	move.l	#$7,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_2114:
	move.l	-$7d02(a6),d0
	tst.l	d0
	beq.w	line_2115
	move.l	-$7d06(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d02(a6)
line_2115:
	jsr	(line_370-code).l
line_2116:
	rts
line_2117:
	bra.w	c_11de2
c_11dd4:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7dea(a6)
	rts
c_11de2:
	move.l	-$7dea(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	pea	c_11dd4(pc)
	moveq	#0,d0
	move.l	d0,-$7fc2(a6)
line_2118:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2119
c_11e00:
	bra.w	c_11e12
c_11e04:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7dea(a6)
	rts
c_11e12:
	move.l	-$7dea(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	pea	c_11e04(pc)
	move.l	-$7fc2(a6),-$7de2(a6)
	move.l	-$7dde(a6),-$7de6(a6)
line_2119:
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
line_2120:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	movea.l	-$7bf0(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_2121
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,'* Command-token in formula',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2121:
	cmpi.l	#$f4,-$7dea(a6)
	seq	d1
	cmpi.l	#$f5,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2123
	moveq	#1,d0
	move.l	d0,-$7d02(a6)
line_2123:
	movea.l	-$7be4(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	bne.w	line_2124
	cmpi.l	#$e5,-$7dea(a6)
	beq.w	line_2124
	moveq	#1,d0
	move.l	d0,-$7d02(a6)
line_2124:
	movea.l	-$7be4(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#2,d0
	bne.w	line_2125
	movea.l	-$7bd8(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7bec(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.l	(a0),d1
	move.l	-$7d9a(a6),d0
	sub.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	line_2125
	moveq	#1,d0
	move.l	d0,-$7d02(a6)
line_2125:
	movea.l	-$7bec(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	line_2129
line_2126:
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e8a(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_2127:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d96(a6)
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_2128
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_2128:
	bra.w	line_2145
line_2129:
	movea.l	-$7bec(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d96(a6)
line_2130:
	movea.l	-$7be4(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	ble.w	line_2133
line_2131:
	movea.l	-$7be4(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-$7dde(a6)
line_2132:
	bra.w	line_2145
line_2133:
	movea.l	-$7be4(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	line_2143
line_2134:
	cmpi.l	#$90,-$7dea(a6)
	seq	d1
	move.l	-$7e06(a6),d0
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
	beq.w	line_2137
line_2135:
	moveq	#2,d0
	move.l	d0,-$7dde(a6)
line_2136:
	bra.w	line_2141
line_2137:
	moveq	#1,d0
	move.l	d0,-$7dde(a6)
line_2138:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d96(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_12066
line_2139:
	movea.l	-$7bd8(a6),a2
	move.l	-$7d9a(a6),d0
	sub.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_2140
	moveq	#0,d0
	move.l	d0,-$7dde(a6)
line_2140:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_12066:
	cmp.l	a3,d0
	ble.w	line_2139
	movea.l	(sp)+,a3
line_2141:
	bra.w	line_2145
line_2143:
	movea.l	-$7bd8(a6),a2
	move.l	-$7d9a(a6),d0
	sub.l	-$7d96(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dde(a6)
line_2144:
	tst.l	-$7dde(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d96(a6),d0
	subq.l	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_2145
	move.l	-$7dde(a6),d1
	movea.l	-$7bd8(a6),a2
	move.l	-$7d9a(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_120bc
	move.l	d1,d0
c_120bc:
	move.l	d0,-$7dde(a6)
line_2145:
	move.l	-$7d9a(a6),d0
	sub.l	-$7d96(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d9a(a6)
line_2149:
	movea.l	-$7bdc(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e06(a6),(a2)
	movea.l	-$7be0(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7d9a(a6),(a2)
	movea.l	-$7bd8(a6),a2
	move.l	-$7d9a(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dde(a6),(a2)
	movea.l	-$7bd4(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dde(a6),(a2)
	movea.l	-$7bd0(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7d96(a6),(a2)
	addq.l	#1,-$7fc2(a6)
line_2150:
	movea.l	-$7be8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e06(a6)
line_2151:
	cmpi.l	#$e5,-$7dea(a6)
	bne.w	line_2152
	move.l	-$7e06(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,-$7e06(a6)
line_2152:
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
line_2153:
	movea.l	-$7bf0(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_2121
line_2154:
	moveq	#1,d0
	cmp.l	-$7d9a(a6),d0
	beq.w	line_2155
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'* Formula stack incorrect'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2155:
	rts
line_2156:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d92(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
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
	move.l	d0,-$7fe2(a6)
line_2158:
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e82(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	cmpi.l	#$ff,-$7e82(a6)
	bne.w	line_2159
	moveq	#-1,d0
	move.l	d0,-$7e82(a6)
line_2159:
	movea.l	-$7bd0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_2166
line_2160:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2161
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2161:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2162
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2162:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2163
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2163:
	tst.l	-$7e82(a6)
	bne.w	line_2164
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2164:
	tst.l	-$7e82(a6)
	bge.w	line_2165
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2165:
	bra.w	line_2176
line_2166:
	move.l	#$1f8c1,d0
	moveq	#3,d2
	moveq	#2,d1
	cmp.l	-$7e82(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d2,d1
	or.l	d0,d1
	moveq	#16,d2
	tst.l	-$7e82(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb6(a6)
	addq.l	#4,sp
line_2167:
	moveq	#5,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2168
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	jsr	(c_1dd7e-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	jsr	(c_1de5c-code).l
	lea	$10(sp),sp
line_2168:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2170
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2170:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2171
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2171:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2172
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2172:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_2173
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2173:
	tst.l	-$7e82(a6)
	bne.w	line_2174
	jsr	(line_3954-code).l
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2174:
	tst.l	-$7e82(a6)
	bge.w	line_2176
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2176:
	rts
line_2178:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7d8e(a6)
	move.l	(sp)+,-$7d92(a6)
	rts
c_125f4:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_2178(pc)
	bra.w	c_12636
c_12620:
	move.l	(sp)+,-$7d0e(a6)
	move.l	(sp)+,-$7d12(a6)
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7dea(a6)
	rts
c_12636:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7dea(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7d0e(a6),-(sp)
	pea	c_12620(pc)
line_2183:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2185
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*1 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2185:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2188
line_2186:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	addq.l	#1,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2187
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*2 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2187:
	tst.l	-$7d8e(a6)
	bne.w	line_2188
	move.l	-$7d86(a6),d0
	moveq	#1,d2
	move.l	-$7d8a(a6),d1
	lsr.l	d2,d1
	addq.l	#4,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2188
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*3 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2188:
	cmpi.l	#$e0,-$7dea(a6)
	seq	d1
	cmpi.l	#$e6,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2191
line_2190:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d82(a6)
	jmp	(CONSTANT-code).l
line_2191:
	cmpi.l	#$e1,-$7dea(a6)
	seq	d1
	cmpi.l	#$e7,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2194
line_2193:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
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
	move.l	d0,-$7d82(a6)
	jmp	(CONSTANT-code).l
line_2194:
	cmpi.l	#$e2,-$7dea(a6)
	seq	d1
	cmpi.l	#$e8,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2199
line_2196:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	-$7fe2(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d0
	move.l	-$7fe2(a6),d2
	addq.l	#3,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	lsl.l	d0,d2
	moveq	#16,d0
	move.l	-$7fe2(a6),d3
	addq.l	#2,d3
	movea.l	d3,a0
	moveq	#0,d3
	move.b	(a0),d3
	lsl.l	d0,d3
	moveq	#24,d4
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d4,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7d82(a6)

CONSTANT:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2198
	move.l	-$7d82(a6),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	jmp	(CONSTANT_2-code).l
line_2198:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2199:
	cmpi.l	#$e3,-$7dea(a6)
	bne.w	line_2203
line_2201:
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1299c
c_12966:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1299c:
	cmp.l	a3,d0
	ble.w	c_12966
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2202:
	jmp	(CONSTANT_2-code).l
line_2203:
	cmpi.l	#$e4,-$7dea(a6)
	bne.w	line_2212
line_2205:
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_12a52
c_12a1c:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_12a52:
	cmp.l	a3,d0
	ble.w	c_12a1c
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)

CONSTANT_2:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2207
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d82(a6)
	jmp	(CONSTANT-code).l
line_2207:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_2208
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
line_2208:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_12af0
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_12af0
	clr.w	d1
c_12af0:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2209:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2210:
	tst.l	-$7d8e(a6)
	bne.w	line_2211
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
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
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_12b96
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_12b96:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2211:
	rts
line_2212:
	cmpi.l	#$e5,-$7dea(a6)
	bne.w	line_2231
line_2214:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_2228
line_2215:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2216:
	move.l	#$19,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2217:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7dce(a6)
line_2218:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_2223
line_2219:
	move.l	-$7dce(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7dce(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	-$7dce(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_12c78
line_2220:
	move.l	-$7fda(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_2221:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7fda(a6)
c_12c78:
	cmp.l	a3,d0
	ble.w	line_2220
	movea.l	(sp)+,a3
line_2222:
	bra.w	line_2224
line_2223:
	move.l	-$7dce(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	-$7e16(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e16(a6)
line_2224:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2226:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2227:
	bra.w	line_2229
line_2228:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2229:
	rts
line_2231:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7d8e(a6),d0
	beq.w	line_2242
line_2233:
	moveq	#3,d1
	moveq	#16,d2
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d3
	tst.l	d3
	seq	d3
	tst.l	-$7d8e(a6)
	seq	d0
	or.w	d3,d0
	ext.w	d0
	ext.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7fda(a6)
line_2234:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2235:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2236:
	move.l	-$7d8e(a6),-(sp)
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	jsr	(c_21980-code).l
	addq.l	#8,sp
line_2237:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2238:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2239
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2239:
	tst.l	-$7d8e(a6)
	bne.w	line_2240
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2240:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2241:
	rts
line_2242:
	cmpi.l	#$f4,-$7dea(a6)
	seq	d1
	cmpi.l	#$f5,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2258
line_2244:
	move.l	-$7d86(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2245:
	moveq	#0,d0
	move.l	d0,-$7d12(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2246:
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
c_12ee8:
	movea.l	-$7bbc(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	line_2247
	addq.l	#1,-$7dea(a6)
	bra.w	c_12ee8
line_2247:
	movea.l	-$7bd0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1302a
line_2248:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_12f36:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fda(a6),d0
	cmp.l	d1,d0
	bge.w	line_2249
	subq.l	#1,-$7d7e(a6)
	bra.w	c_12f36
line_2249:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
line_2250:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2251:
	movea.l	-$7bb8(a6),a2
	move.l	-$7dea(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	moveq	#127,d0
	and.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
line_2252:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_20332-code).l
	lea	$10(sp),sp
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_218ae-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_13016
	move.l	d1,d0
c_13016:
	add.l	d0,-$7d12(a6)
	move.l	$6c(a5),$68(a5)
line_2253:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1302a:
	cmp.l	a3,d0
	bge.w	line_2248
	movea.l	(sp)+,a3
line_2254:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2255:
	move.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1c2a2-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(c_1daa6-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2256:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7d02(a6)
line_2257:
	rts
line_2258:
	cmpi.l	#$ef,-$7dea(a6)
	blt.w	line_2299
line_2260:
	cmpi.l	#$f4,-$7dea(a6)
	bge.w	line_2279
line_2261:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2262:
	cmpi.l	#$f3,-$7dea(a6)
	bne.w	line_2263
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2263:
	cmpi.l	#$f2,-$7dea(a6)
	bne.w	line_2264
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2264:
	cmpi.l	#$f1,-$7dea(a6)
	bne.w	line_2265
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2265:
	cmpi.l	#$f0,-$7dea(a6)
	bne.w	line_2272
line_2266:
	move.l	-$7f9a(a6),-$7d12(a6)
c_13202:
	move.l	-$7d86(a6),d0
	move.l	-$7d12(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2267
	addq.l	#1,-$7d12(a6)
	bra.w	c_13202
line_2267:
	move.l	-$7f8e(a6),d0
	cmp.l	-$7d12(a6),d0
	ble.w	line_2271
line_2268:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7d12(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f5e(a6),d0
	move.l	d0,-$7d12(a6)
line_2269:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2270:
	bra.w	line_2272
line_2271:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2272:
	cmpi.l	#$ef,-$7dea(a6)
	bne.w	line_2277
line_2275:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_2276:
	move.l	#$39,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2277:
	bra.w	line_2297
line_2279:
	cmpi.l	#$f9,-$7dea(a6)
	bne.w	line_2285
line_2280:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2281:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2282:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_2283:
	move.l	#$39,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2284:
	rts
line_2285:
	move.l	-$7f9a(a6),-$7d12(a6)
c_1343a:
	move.l	-$7d86(a6),d0
	move.l	-$7d12(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2287
	addq.l	#1,-$7d12(a6)
	bra.w	c_1343a
line_2287:
	move.l	-$7f92(a6),d0
	cmp.l	-$7d12(a6),d0
	bge.w	c_1348c
	move.l	-$7f9a(a6),-$7d12(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
c_1348c:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_2288:
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2289:
	cmpi.l	#$ff,-$7dea(a6)
	bne.w	line_2290
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1df3a-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1eb68-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2290:
	cmpi.l	#$fe,-$7dea(a6)
	bne.w	line_2291
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2291:
	cmpi.l	#$fd,-$7dea(a6)
	bne.w	line_2292
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2292:
	cmpi.l	#$fc,-$7dea(a6)
	bne.w	line_2293
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2293:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2294
	move.l	-$7d12(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7d12(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f5e(a6),d0
	move.l	d0,-$7d12(a6)
line_2294:
	cmpi.l	#$fb,-$7dea(a6)
	bne.w	line_2295
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2295:
	cmpi.l	#$fa,-$7dea(a6)
	bne.w	line_2296
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2296:
	move.l	-$7d0e(a6),d0
	cmp.l	-$7d86(a6),d0
	beq.w	line_2297
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2297:
	rts
line_2299:
	cmpi.l	#$cb,-$7dea(a6)
	sge	d1
	cmpi.l	#$d0,-$7dea(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2440
line_2301:
	jsr	(line_2739-code).l
line_2302:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bd4(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_13754
	move.l	d1,d0
c_13754:
	move.l	d0,-$7d8e(a6)
line_2303:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2423
line_2304:
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_2305:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dce(a6)
line_2306:
	cmpi.l	#$f2,-$7fda(a6)
	bne.w	line_2333
line_2307:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2311
line_2308:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2309:
	jsr	(line_2739-code).l
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2310:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2311:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2316
line_2313:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2314:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d7e(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7d7e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d7e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2315:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2316:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2328
line_2318:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2319:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2320
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7dea(a6)
line_2320:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2321
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7dea(a6)
line_2321:
	tst.l	-$7fda(a6)
	bne.w	line_2322
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2322:
	moveq	#-128,d1
	cmp.l	-$7fda(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2325
line_2323:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2324:
	bra.w	line_2326
line_2325:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2326:
	jmp	(CMPOK-code).l
line_2328:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2330:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2331:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2332:
	jmp	(CMPOK-code).l
line_2333:
	cmpi.l	#$f3,-$7fda(a6)
	bne.w	line_2358
line_2335:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2339
line_2336:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2337:
	jsr	(line_2739-code).l
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2338:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2339:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2345
line_2341:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2342:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2343:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d7e(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7d7e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d7e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2344:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2345:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2358
line_2347:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2348:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2349
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7dea(a6)
line_2349:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2350
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7dea(a6)
line_2350:
	tst.l	-$7fda(a6)
	bne.w	line_2351
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2351:
	cmpi.l	#$ffff8000,-$7fda(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fda(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2352
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_13de8
	bpl.s	c_13de6
	moveq	#-1,d0
	bra.s	c_13de8
c_13de6:
	moveq	#1,d0
c_13de8:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2352:
	moveq	#-128,d1
	cmp.l	-$7fda(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2355
line_2353:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2354:
	bra.w	line_2356
line_2355:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2356:
	jmp	(CMPOK-code).l
line_2358:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2398
line_2361:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2362:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2363
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7dea(a6)
line_2363:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2364
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7dea(a6)
line_2364:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2373
line_2365:
	jsr	(line_2739-code).l
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2366:
	tst.l	-$7fda(a6)
	bne.w	line_2367
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2367:
	moveq	#-128,d1
	cmp.l	-$7fda(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2370
line_2368:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2369:
	bra.w	line_2371
line_2370:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2371:
	jmp	(CMPOK-code).l
line_2373:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2384
line_2375:
	cmpi.l	#$ffff8000,-$7fda(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fda(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2376
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_1408c
	bpl.s	c_1408a
	moveq	#-1,d0
	bra.s	c_1408c
c_1408a:
	moveq	#1,d0
c_1408c:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2376:
	jsr	(line_2739-code).l
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2377:
	tst.l	-$7fda(a6)
	bne.w	line_2378
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2378:
	moveq	#-128,d1
	cmp.l	-$7fda(a6),d1
	sgt	d1
	moveq	#127,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2381
line_2379:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2380:
	bra.w	line_2382
line_2381:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2382:
	jmp	(CMPOK-code).l
line_2384:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2388
line_2386:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	sub.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_14202
	bpl.s	c_14200
	moveq	#-1,d0
	bra.s	c_14202
c_14200:
	moveq	#1,d0
c_14202:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2387:
	jmp	(CMPOK-code).l
line_2388:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2390:
	move.l	-$7fba(a6),-$7d12(a6)
c_1424a:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d12(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2391
	addq.l	#1,-$7d12(a6)
	bra.w	c_1424a
line_2391:
	tst.l	-$7fda(a6)
	bne.w	line_2392
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2392:
	move.l	-$7fa2(a6),d1
	cmp.l	-$7d12(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d0
	cmp.l	-$7fda(a6),d0
	sle	d0
	moveq	#-8,d2
	cmp.l	-$7fda(a6),d2
	sgt	d2
	and.w	d0,d2
	ext.w	d2
	ext.l	d2
	moveq	#8,d3
	cmp.l	-$7fda(a6),d3
	slt	d3
	moveq	#127,d0
	cmp.l	-$7fda(a6),d0
	sge	d0
	and.w	d3,d0
	ext.w	d0
	ext.l	d0
	or.l	d2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_2395
line_2393:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2394:
	bra.w	line_2396
line_2395:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2396:
	jmp	(CMPOK-code).l
line_2398:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2403
line_2400:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2401:
	jsr	(line_2739-code).l
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2402:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2403:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2416
line_2405:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2406:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2407
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7dea(a6)
line_2407:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7dea(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2408
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7dea(a6)
line_2408:
	tst.l	-$7fda(a6)
	bne.w	line_2409
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2409:
	move.l	-$7fba(a6),-$7d12(a6)
c_144ee:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d12(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2410
	addq.l	#1,-$7d12(a6)
	bra.w	c_144ee
line_2410:
	move.l	-$7fa2(a6),d1
	cmp.l	-$7d12(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$ffff8000,-$7fda(a6)
	sge	d0
	moveq	#-8,d2
	cmp.l	-$7fda(a6),d2
	sgt	d2
	and.w	d0,d2
	ext.w	d2
	ext.l	d2
	moveq	#8,d3
	cmp.l	-$7fda(a6),d3
	slt	d3
	cmpi.l	#$7fff,-$7fda(a6)
	sle	d0
	and.w	d3,d0
	ext.w	d0
	ext.l	d0
	or.l	d2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_2413
line_2411:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2412:
	bra.w	line_2414
line_2413:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2414:
	jmp	(CMPOK-code).l
line_2416:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2418:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
c_145f4:
	move.l	-$7dce(a6),d0
	move.l	-$7fda(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14612
	addq.l	#1,-$7fda(a6)
	bra.w	c_145f4
c_14612:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2419
	move.l	-$7d8a(a6),-$7fda(a6)
line_2419:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2420:
	move.l	-$7d8a(a6),d0
	cmp.l	-$7fda(a6),d0
	bne.w	c_1467c
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ece(a6),-$7fda(a6)
	move.l	-$7d86(a6),-$7dce(a6)
	bra.w	line_2421
c_1467c:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2421:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2422:
	bra.w	CMPOK
line_2423:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_146ee
	moveq	#15,d0
	move.l	d0,-$7d0e(a6)
	bra.w	line_2424
c_146ee:
	moveq	#63,d0
	move.l	d0,-$7d0e(a6)
line_2424:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2425:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2426:
	move.l	-$7d86(a6),d0
	move.l	-$7d0e(a6),d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7d0e(a6),d2
	moveq	#44,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2427:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	tst.l	-$7d8e(a6)
	bge.w	c_14782
	move.l	#$4e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	CMPOK
c_14782:
	moveq	#52,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp

CMPOK:
	cmpi.l	#$cb,-$7dea(a6)
	sne	d1
	cmpi.l	#$ce,-$7dea(a6)
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2431
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2431
	cmpi.l	#$cc,-$7dea(a6)
	seq	d1
	cmpi.l	#$cf,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_147e4
	addq.l	#1,-$7dea(a6)
	bra.w	line_2431
c_147e4:
	subq.l	#1,-$7dea(a6)
line_2431:
	cmpi.l	#$cb,-$7dea(a6)
	bne.w	line_2432
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1ebd0-code).l
	addq.l	#8,sp
line_2432:
	cmpi.l	#$cc,-$7dea(a6)
	bne.w	line_2433
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1ed70-code).l
	addq.l	#8,sp
line_2433:
	cmpi.l	#$cd,-$7dea(a6)
	bne.w	line_2434
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1ed08-code).l
	addq.l	#8,sp
line_2434:
	cmpi.l	#$ce,-$7dea(a6)
	bne.w	line_2435
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1eb68-code).l
	addq.l	#8,sp
line_2435:
	cmpi.l	#$cf,-$7dea(a6)
	bne.w	line_2436
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1edd8-code).l
	addq.l	#8,sp
line_2436:
	cmpi.l	#$d0,-$7dea(a6)
	bne.w	line_2437
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1eca0-code).l
	addq.l	#8,sp
line_2437:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2438:
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2439:
	rts
line_2440:
	cmpi.l	#$c0,-$7dea(a6)
	bne.w	line_2442
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c5da-code).l
	lea	$c(sp),sp
	rts
line_2442:
	cmpi.l	#$c1,-$7dea(a6)
	bne.w	line_2447
line_2443:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2444:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2445
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
	rts
line_2445:
	move.l	-$7d5e(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	line_2446
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_2446:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	moveq	#15,d1
	move.l	-$7d5e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1e018-code).l
	lea	$10(sp),sp
	rts
line_2447:
	cmpi.l	#$c2,-$7dea(a6)
	bne.w	line_2477
line_2449:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2471
line_2450:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2451:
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
	move.l	-$7d5e(a6),d1
	and.l	d0,d1
	moveq	#19,d4
	move.l	-$7d5e(a6),d0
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
	beq.w	line_2471
line_2452:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2453
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_14ab2
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	c_14ad8
c_14ab2:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
c_14ad8:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$80000000,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	tst.l	-$7d8e(a6)
	bne.w	c_14b2c
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsl.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
c_14b2c:
	rts
line_2453:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2454
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_2454:
	tst.l	-$7d8e(a6)
	bne.w	c_14b8a
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	moveq	#19,d0
	move.l	d0,-$7dce(a6)
	moveq	#44,d0
	move.l	d0,-$7d12(a6)
	bra.w	line_2455
c_14b8a:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d0
	move.l	d0,-$7dce(a6)
	moveq	#12,d0
	move.l	d0,-$7d12(a6)
line_2455:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2456:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2457:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1aa86-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2458:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#4,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2461
line_2459:
	move.l	-$7d8a(a6),-$7d12(a6)
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2741-code).l
	move.l	-$7d12(a6),-$7d8a(a6)
line_2460:
	bra.w	line_2467
line_2461:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
line_2462:
	moveq	#1,d0
	move.l	d0,-$7dce(a6)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#4,d1
	moveq	#0,d4
	jsr	$1410(a5)
	jsr	$1394(a5)			; double to long
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dce(a6),d0
	bra.w	c_14cbc
line_2463:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
line_2464:
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2465:
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dce(a6)
c_14cbc:
	cmp.l	a3,d0
	ble.w	line_2463
	movea.l	(sp)+,a3
line_2466:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
line_2467:
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
line_2469:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2470:
	rts
line_2471:
	tst.l	-$7d8e(a6)
	bne.w	c_14d2e
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	moveq	#19,d0
	move.l	d0,-$7dce(a6)
	moveq	#44,d0
	move.l	d0,-$7d12(a6)
	bra.w	line_2474
c_14d2e:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d0
	move.l	d0,-$7dce(a6)
	moveq	#12,d0
	move.l	d0,-$7d12(a6)
line_2474:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2475:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d86(a6),d0
	move.l	-$7fda(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#19,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2476:
	moveq	#80,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2477:
	cmpi.l	#$c3,-$7dea(a6)
	bne.w	line_2479
	jsr	(line_2656-code).l
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1cb48-code).l
	lea	$14(sp),sp
	jsr	(line_2670-code).l
	rts
line_2479:
	cmpi.l	#$c4,-$7dea(a6)
	bne.w	line_2480
	jsr	(line_2656-code).l
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	jsr	(line_2670-code).l
	rts
line_2480:
	cmpi.l	#$c5,-$7dea(a6)
	bne.w	line_2582
line_2481:
	tst.l	-$7d8e(a6)
	bge.w	line_2487
line_2482:
	move.l	-$7d86(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2483:
	jsr	(line_2739-code).l
line_2484:
	move.l	-$7d86(a6),d1
	moveq	#0,d0
	subq.w	#8,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2485:
	move.l	-$7d86(a6),d0
	moveq	#0,d1
	subq.w	#8,d1
	and.l	d0,d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2486:
	move.l	#$31,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#7,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2670-code).l
	rts
line_2487:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2572
line_2489:
	jsr	(line_2739-code).l
line_2490:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2498
line_2491:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2495
line_2492:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	tst.l	d1
	smi	-(sp)
	bpl.s	c_14f60
	neg.l	d1
c_14f60:
	tst.l	d0
	bpl.s	c_14f68
	not.w	(sp)
	neg.l	d0
c_14f68:
	cmp.l	d1,d0
	bcc.s	c_14f6e
	exg	d0,d1
c_14f6e:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_14f82
	neg.l	d0
c_14f82:
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2493:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2494:
	bra.w	line_2498
line_2495:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fda(a6)
	bne.w	line_2496
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2496:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2497:
	jmp	(INMULI-code).l
line_2498:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2562
line_2501:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fda(a6)
	bne.w	line_2502
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2502:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp

INMULI:
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_150a2
	neg.l	d0
c_150a2:
	move.l	d0,-$7d7e(a6)
line_2504:
	cmpi.l	#$10000,-$7d7e(a6)
	bne.w	line_2505
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
	jmp	(ENDMULI-code).l
line_2505:
	cmpi.l	#$10000,-$7d7e(a6)
	bge.w	line_2557
line_2506:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2507
	jmp	(ENDMULI-code).l
line_2507:
	moveq	#2,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2508
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2508:
	moveq	#3,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2509
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'1+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2509:
	moveq	#4,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2510
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2510:
	moveq	#5,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2511
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'2+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2511:
	moveq	#6,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2512
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2512:
	moveq	#7,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2513
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2513:
	moveq	#8,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2514
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2514:
	moveq	#9,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2515
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2515:
	moveq	#10,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2516
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2516:
	moveq	#12,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2517
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2517:
	moveq	#15,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2518
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'4-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2518:
	moveq	#16,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2519
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2519:
	moveq	#20,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2520
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2520:
	moveq	#24,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2521
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2521:
	moveq	#25,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2522
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'1+3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2522:
	moveq	#30,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2523
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'4-1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2523:
	moveq	#31,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2524
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'5-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2524:
	moveq	#32,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2525
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'5'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2525:
	moveq	#40,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2526
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2526:
	moveq	#50,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2527
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2527:
	moveq	#64,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2528
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'6'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2528:
	moveq	#80,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2529
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2529:
	moveq	#100,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2530
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_1566c-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2530:
	cmpi.l	#$80,-$7d7e(a6)
	bne.w	line_2531
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'7'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2531:
	cmpi.l	#$100,-$7d7e(a6)
	bne.w	line_2532
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'8'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2532:
	cmpi.l	#$200,-$7d7e(a6)
	bne.w	line_2533
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'81',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2533:
	cmpi.l	#$400,-$7d7e(a6)
	bne.w	line_2534
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'82',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2534:
	cmpi.l	#$800,-$7d7e(a6)
	bne.w	line_2535
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'83',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2535:
	cmpi.l	#$1000,-$7d7e(a6)
	bne.w	line_2536
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'84',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2536:
	cmpi.l	#$2000,-$7d7e(a6)
	bne.w	line_2537
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'85',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2537:
	cmpi.l	#$3574,-$7d7e(a6)
	bne.w	line_2538
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'86',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2538:
	cmpi.l	#$8000,-$7d7e(a6)
	bne.w	line_2539
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'87',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_156dc-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2539:
	jsr	(line_2574-code).l
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2541:
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_155c2
	neg.l	d0
c_155c2:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_2542:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_15604
	neg.l	d0
c_15604:
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	jsr	(line_2579-code).l

ENDMULI:
	tst.l	-$7fda(a6)
	bge.w	line_2545
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2545:
	rts
line_2546:
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_1566c:
	lea	$4(sp),a1
	lea	-$7c16(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	line_2546(pc)
	move.l	$6c(a5),$68(a5)
	jsr	(line_2574-code).l
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	jsr	(line_2548-code).l
	jsr	(line_2579-code).l
	rts
line_2547:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2548
c_156ce:
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_156dc:
	lea	$4(sp),a1
	lea	-$7c16(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_156ce(pc)
	move.l	$6c(a5),$68(a5)
	bra.w	line_2548
line_2548:
	moveq	#1,d0
	move.l	d0,-$7d7e(a6)
	moveq	#0,d0
	move.w	-$7c12(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d7e(a6),d0
	bra.w	c_15868
line_2549:
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7d7e(a6),d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_15736
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_15736
	clr.w	d1
c_15736:
	moveq	#1,d2
	cmp.w	d1,d2
	bcc.s	c_1573e
	move.w	d2,d1
c_1573e:
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_2550:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'+'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2551
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2551:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2552
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2552:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2553
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2553:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	moveq	#49,d1
	sub.l	d1,d0
	ble.w	line_2554
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	lea	-$7c28(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1cb48-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2554:
	move.l	$6c(a5),$68(a5)
	move.l	-$7d7e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_15868:
	cmp.l	a3,d0
	ble.w	line_2549
	movea.l	(sp)+,a3
line_2555:
	rts
line_2556:
	bra.w	line_2562
line_2557:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1ec38-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2558:
	jsr	(line_2574-code).l
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d7e(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_2559:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
line_2560:
	jsr	(line_2579-code).l
	tst.l	-$7fda(a6)
	ble.w	c_1599e
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	bra.w	c_159ac
c_1599e:
	move.l	#$2,-(sp)
	jsr	(c_1ea10-code).l
	addq.l	#4,sp
c_159ac:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2561:
	rts
line_2562:
	jsr	(line_2574-code).l
	move.l	-$7d12(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_159d6:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7fda(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_15a04
	addq.l	#1,-$7fda(a6)
	bra.w	c_159d6
c_15a04:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2565
	move.l	-$7ece(a6),-$7fda(a6)
line_2565:
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d0e(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2566:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1ec38-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2567:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c5da-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2568:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	jsr	(c_1ccc2-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2569:
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2570:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_2571:
	jsr	(line_2579-code).l
	rts
line_2572:
	jsr	(line_2656-code).l
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2670-code).l
	rts
line_2574:
	move.l	-$7fba(a6),-$7d12(a6)
c_15c50:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d12(a6),d0
	cmp.l	-$7d8a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2576
	addq.l	#1,-$7d12(a6)
	bra.w	c_15c50
line_2576:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_2577
	move.l	-$7d8a(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7d12(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2577:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_2578:
	rts
line_2579:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2581
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2581:
	rts
line_2582:
	cmpi.l	#$c6,-$7dea(a6)
	bne.w	line_2584
	jsr	(line_2656-code).l
	moveq	#36,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2670-code).l
	rts
line_2584:
	cmpi.l	#$c7,-$7dea(a6)
	bne.w	line_2594
line_2585:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2586
	jsr	(line_2656-code).l
	moveq	#36,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2670-code).l
	moveq	#44,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	rts
line_2586:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2587:
	jsr	(line_2739-code).l
line_2588:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2589:
	move.l	-$7d86(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2590:
	move.l	-$7d86(a6),d1
	moveq	#4,d0
	and.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7fda(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
line_2591:
	moveq	#1,d1
	move.l	-$7fda(a6),d0
	lsr.l	d1,d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	d0,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1cecc-code).l
	lea	$c(sp),sp
	moveq	#1,d1
	move.l	-$7fda(a6),d0
	lsr.l	d1,d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	jsr	(c_1e9b8-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2592
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2592:
	move.l	#$8,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	-$7fda(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
	move.l	#$2d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2593:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2594:
	cmpi.l	#$c8,-$7dea(a6)
	bne.w	line_2603
line_2596:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2597
	jsr	(line_2656-code).l
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2597
	moveq	#47,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2670-code).l
	rts
line_2597:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2598:
	jsr	(line_2739-code).l
line_2599:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2600:
	move.l	-$7d86(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2601:
	move.l	#$30,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2602:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2603:
	cmpi.l	#$c9,-$7dea(a6)
	bne.w	line_2634
line_2605:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2625
line_2606:
	jsr	(line_2739-code).l
line_2607:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2616
line_2608:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2612
line_2609:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	add.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2610:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2611:
	bra.w	line_2614
line_2612:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2613:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2614:
	bra.w	line_2625
line_2616:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2620
line_2617:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2618:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2619:
	bra.w	line_2625
line_2620:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ad96-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2623
line_2621:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ade2-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2622:
	bra.w	line_2625
line_2623:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ad96-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2625
line_2624:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ade2-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2625:
	jsr	(line_2656-code).l
line_2631:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2632
	moveq	#20,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2632:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2633
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2633:
	jsr	(line_2670-code).l
	rts
line_2634:
	cmpi.l	#$ca,-$7dea(a6)
	bne.w	line_2674
line_2636:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2649
line_2637:
	jsr	(line_2739-code).l
line_2638:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2647
line_2639:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2643
line_2640:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2641:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2642:
	bra.w	line_2645
line_2643:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2644:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_2645:
	bra.w	line_2649
line_2647:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ad96-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2649
line_2648:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ade2-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_2649:
	jsr	(line_2656-code).l
line_2653:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2654
	moveq	#34,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2654:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2655
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2655:
	jsr	(line_2670-code).l
	rts
line_2656:
	jsr	(line_2739-code).l
line_2658:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2664
line_2659:
	tst.l	-$7d8e(a6)
	bne.w	c_1651c
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2660
c_1651c:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
line_2660:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2661:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2662:
	move.l	-$7d86(a6),d0
	move.l	-$7fda(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#44,d2
	move.l	-$7fda(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2663:
	bra.w	line_2668
line_2664:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2665:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
c_165ac:
	move.l	-$7dce(a6),d0
	move.l	-$7fda(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_165ca
	addq.l	#1,-$7fda(a6)
	bra.w	c_165ac
c_165ca:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2666
	move.l	-$7d8a(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2666:
	move.l	-$7d7e(a6),-$7dce(a6)
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7dce(a6),-$7d7e(a6)
line_2667:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),-$7dce(a6)
	move.l	-$7fda(a6),d1
	moveq	#1,d0
	lsl.l	d1,d0
	move.l	d0,-$7fda(a6)
line_2668:
	rts
line_2670:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2672
	jsr	(line_2741-code).l
line_2672:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2673:
	rts
line_2674:
	cmpi.l	#$d1,-$7dea(a6)
	sge	d1
	cmpi.l	#$d7,-$7dea(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2691
line_2676:
	jsr	(line_2739-code).l
line_2677:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
	cmpi.l	#$cb,-$7fda(a6)
	sge	d1
	cmpi.l	#$d0,-$7fda(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1675a
line_2678:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
	cmpi.l	#$cb,-$7fda(a6)
	sge	d1
	cmpi.l	#$d0,-$7fda(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1674a
	moveq	#4,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ec6(a6),-$7dce(a6)
	bra.w	line_2679
c_1674a:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ec2(a6),-$7dce(a6)
line_2679:
	bra.w	line_2680
c_1675a:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ec2(a6),-$7dce(a6)
line_2680:
	moveq	#0,d0
	move.l	d0,-$7d12(a6)
c_1676c:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d12(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1679a
	addq.l	#1,-$7d12(a6)
	bra.w	c_1676c
c_1679a:
	moveq	#7,d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_2681
	move.l	-$7d8a(a6),-$7d12(a6)
line_2681:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),d0
	sub.l	d0,-$7e16(a6)
line_2682:
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d12(a6),d0
	bne.w	c_1680c
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ece(a6),-$7d12(a6)
	move.l	-$7d86(a6),-$7d0e(a6)
	bra.w	line_2683
c_1680c:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_2683:
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),d0
	sub.l	d0,-$7e16(a6)
line_2684:
	cmpi.l	#$d1,-$7dea(a6)
	seq	d1
	cmpi.l	#$d6,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2685
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
line_2685:
	cmpi.l	#$d2,-$7dea(a6)
	seq	d1
	cmpi.l	#$d7,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2686
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d0d2-code).l
	lea	$14(sp),sp
line_2686:
	cmpi.l	#$d3,-$7dea(a6)
	bne.w	line_2687
	move.l	-$7ece(a6),d0
	cmp.l	-$7d12(a6),d0
	bne.w	c_168fe
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1c5da-code).l
	lea	$c(sp),sp
	bra.w	c_16916
c_168fe:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1c5da-code).l
	lea	$c(sp),sp
c_16916:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d0d2-code).l
	lea	$14(sp),sp
line_2687:
	cmpi.l	#$d4,-$7dea(a6)
	seq	d1
	cmpi.l	#$d5,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2688
	move.l	-$7ece(a6),d0
	cmp.l	-$7d12(a6),d0
	bne.w	c_169ac
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d206-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_2688
c_169ac:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d206-code).l
	lea	$14(sp),sp
line_2688:
	cmpi.l	#$d5,-$7dea(a6)
	blt.w	line_2689
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1c5da-code).l
	lea	$c(sp),sp
line_2689:
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2690
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2690:
	rts
line_2691:
	cmpi.l	#$d8,-$7dea(a6)
	bne.w	line_2693
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_2693:
	cmpi.l	#$db,-$7dea(a6)
	seq	d1
	cmpi.l	#$dc,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2709
line_2694:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2697
line_2695:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2696:
	cmpi.l	#$db,-$7dea(a6)
	bne.w	c_16ac6
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	bra.w	line_2697
c_16ac6:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2697:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_2702
line_2699:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2700:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2701:
	move.l	-$7dea(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2670-code).l
line_2702:
	tst.l	-$7d8e(a6)
	bne.w	line_2707
line_2704:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2705:
	move.l	-$7d86(a6),d1
	move.l	#$1ffec,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2706:
	move.l	-$7dea(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$000f		; add.l	#$f,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2670-code).l
line_2707:
	rts
line_2709:
	cmpi.l	#$dd,-$7dea(a6)
	seq	d1
	cmpi.l	#$de,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2732
line_2711:
	tst.l	-$7d8e(a6)
	bge.w	line_2715
line_2712:
	move.l	-$7d86(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2713:
	move.l	-$7d86(a6),d1
	moveq	#7,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2714:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$31,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	moveq	#7,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2670-code).l
	rts
line_2715:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2719
line_2717:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2718:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2719:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2721:
	cmpi.l	#$dd,-$7dea(a6)
	bne.w	line_2726
line_2722:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2723:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2724
	move.l	#$2,-(sp)
	jsr	(c_1e8ee-code).l
	addq.l	#4,sp
line_2724:
	move.l	#$6,-(sp)
	jsr	(c_1e98c-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2725:
	bra.w	line_2731
line_2726:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2727:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2728
	move.l	#$2,-(sp)
	jsr	(c_1e8ee-code).l
	addq.l	#4,sp
line_2728:
	move.l	-$7d8e(a6),d1
	add.l	d1,d1
	moveq	#8,d0
	sub.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1e98c-code).l
	addq.l	#4,sp
line_2729:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$8000,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2730:
	tst.l	-$7d8e(a6)
	bne.w	line_2731
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2731:
	rts
line_2732:
	cmpi.l	#$df,-$7dea(a6)
	bne.w	line_2734
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3e7,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2734:
	moveq	#20,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2751
line_2736:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2737:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2738:
	move.l	#$52,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2739:
	move.l	-$7d92(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_16f00:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_16f2e
	subq.l	#1,-$7d7e(a6)
	bra.w	c_16f00
c_16f2e:
	rts
line_2740:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_16f3a:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	cmp.l	d1,d0
	bge.w	c_16f6a
	subq.l	#1,-$7d7e(a6)
	bra.w	c_16f3a
c_16f6a:
	rts
line_2741:
	move.l	-$7fba(a6),d0
	cmp.l	-$7d8a(a6),d0
	bne.w	line_2742
	rts
line_2742:
	tst.l	-$7d8e(a6)
	bne.w	line_2743
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2743:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2744
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2744:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2745:
	rts
line_2746:
	move.l	-$7fba(a6),d0
	cmp.l	-$7d8a(a6),d0
	bne.w	line_2747
	rts
line_2747:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2748:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2749
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2749:
	tst.l	-$7d8e(a6)
	bne.w	line_2750
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2750:
	rts
line_2751:
	moveq	#41,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2766
line_2753:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2761
line_2754:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2755:
	tst.l	-$7fda(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2758
line_2756:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'Bad JOYSTICK number'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_2757:
	bra.w	line_2759
line_2758:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7cfe(a6),d0
	subq.l	#2,d0
	add.l	-$7fda(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2759:
	bra.w	line_2764
line_2761:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c9c2-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1e8ee-code).l
	addq.l	#4,sp
line_2762:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7cfe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$6,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
line_2763:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7cfe(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2764:
	move.l	#$127,-(sp)
	jsr	(c_1f154-code).l
	addq.l	#4,sp
	rts
line_2766:
	moveq	#47,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2768
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2768:
	moveq	#78,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2775
line_2769:
	move.l	-$7d86(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
	subq.l	#1,-$7d92(a6)
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
	jsr	(line_2739-code).l
line_2770:
	move.l	-$7d0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d0e(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2771:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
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
	move.l	(a2),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2772:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2773:
	move.l	#$53,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2775:
	moveq	#83,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	moveq	#84,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$8b,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2782
line_2777:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2778:
	moveq	#83,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2779
	move.l	#$54,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2779:
	moveq	#84,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2780
	move.l	#$55,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2780:
	cmpi.l	#$8b,-$7dea(a6)
	bne.w	line_2781
	move.l	#$56,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2781:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2782:
	moveq	#89,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#90,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#91,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#105,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#106,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#107,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#119,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#120,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2794
line_2784:
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2785:
	moveq	#89,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2786
	move.l	#$59,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2786:
	moveq	#90,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2787
	move.l	#$5b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2787:
	moveq	#91,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2788
	move.l	#$5c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2788:
	moveq	#105,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2789
	move.l	#$60,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2789:
	moveq	#106,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2790
	move.l	#$61,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2790:
	moveq	#107,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2791
	move.l	#$62,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2791:
	moveq	#119,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2792
	move.l	#$6c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2792:
	moveq	#120,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2793
	move.l	#$5a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2793:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2794:
	moveq	#92,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#108,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#109,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#127,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2802
line_2796:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2797:
	moveq	#92,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2798
	move.l	#$5d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2798:
	moveq	#108,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2799
	move.l	#$63,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2799:
	moveq	#109,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2800
	move.l	#$64,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2800:
	moveq	#127,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2801
	move.l	#$6f,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2801:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2802:
	moveq	#93,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2809
line_2804:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2805:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_176fc
	moveq	#-1,d0
	move.l	d0,-$7d12(a6)
	bra.w	line_2806
c_176fc:
	moveq	#2,d0
	move.l	d0,-$7d12(a6)
line_2806:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2807:
	tst.l	-$7d12(a6)
	bge.w	c_17744
	move.l	#$5f,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	bra.w	line_2808
c_17744:
	move.l	#$5e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2808:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2809:
	moveq	#94,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#95,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2814
line_2811:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2812:
	moveq	#94,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2813
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
line_2813:
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	rts
line_2814:
	moveq	#97,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2822
line_2816:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2819
line_2817:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4000,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2818:
	bra.w	line_2820
line_2819:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2820:
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$2168c236,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2822:
	moveq	#98,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2824
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_2824:
	moveq	#104,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2825
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$4ba,-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2825:
	moveq	#112,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#113,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#114,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#121,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2833
line_2826:
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2827:
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2828:
	moveq	#112,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2829
	move.l	#$65,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2829:
	moveq	#113,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2830
	move.l	#$66,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2830:
	moveq	#114,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2831
	move.l	#$67,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2831:
	moveq	#121,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2832
	move.l	#$6d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2832:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2833:
	cmpi.l	#$af,-$7dea(a6)
	bne.w	line_2839
line_2835:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2836:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2837:
	move.l	#$88,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2838:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2839:
	cmpi.l	#$b0,-$7dea(a6)
	bne.w	line_2845
line_2841:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2842:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2843:
	move.l	#$8a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2844:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2845:
	moveq	#115,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	moveq	#116,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#117,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#122,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$af,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b0,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$b1,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b2,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bc,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$be,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$80,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$a9,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2862
line_2847:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2848:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2849:
	moveq	#115,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2850
	move.l	#$68,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2850:
	moveq	#116,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2851
	move.l	#$69,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2851:
	moveq	#117,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2852
	move.l	#$6a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2852:
	moveq	#122,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2853
	move.l	#$6e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2853:
	cmpi.l	#$80,-$7dea(a6)
	bne.w	line_2854
	move.l	#$70,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2854:
	cmpi.l	#$a9,-$7dea(a6)
	bne.w	line_2855
	move.l	#$90,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2855:
	cmpi.l	#$af,-$7dea(a6)
	bne.w	line_2856
	move.l	#$88,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2856:
	cmpi.l	#$b0,-$7dea(a6)
	bne.w	line_2857
	move.l	#$8a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2857:
	cmpi.l	#$b1,-$7dea(a6)
	bne.w	line_2858
	move.l	#$8c,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2858:
	cmpi.l	#$b2,-$7dea(a6)
	bne.w	line_2859
	move.l	#$8e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2859:
	cmpi.l	#$bc,-$7dea(a6)
	bne.w	line_2860
	move.l	#$75,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2860:
	cmpi.l	#$be,-$7dea(a6)
	bne.w	line_2861
	move.l	#$75,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2861:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2862:
	moveq	#118,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2872
line_2864:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2865:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	line_2868
line_2866:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2867:
	bra.w	line_2869
line_2868:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2869:
	move.l	#$6b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2871:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2872:
	moveq	#123,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2880
line_2874:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2875:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$36,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2876:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$6e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2877:
	jsr	(line_2741-code).l
line_2878:
	tst.l	-$7d8a(a6)
	bne.w	c_17e9a
	move.l	#$1,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
c_17e9a:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$36,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	tst.l	-$7d8a(a6)
	bne.w	line_2879
	move.l	#$1,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_2879:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2880:
	moveq	#124,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	moveq	#125,d1
	cmp.l	-$7dea(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#126,d0
	cmp.l	-$7dea(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2897
line_2882:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2888
line_2883:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2884:
	moveq	#124,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2885
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2885:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ede(a6),-(sp)
	move.l	-$7dea(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7ec6(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_17fa8
	neg.l	d1
c_17fa8:
	tst.l	d0
	bpl.s	c_17fb0
	not.w	(sp)
	neg.l	d0
c_17fb0:
	cmp.l	d1,d0
	bcc.s	c_17fb6
	exg	d0,d1
c_17fb6:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_17fca
	neg.l	d0
c_17fca:
	move.l	d0,-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2886:
	moveq	#125,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2887
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2887:
	bra.w	line_2895
line_2888:
	move.l	-$7f9a(a6),-$7dce(a6)
c_17ffa:
	move.l	-$7d86(a6),d0
	move.l	-$7dce(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_18018
	addq.l	#1,-$7dce(a6)
	bra.w	c_17ffa
c_18018:
	move.l	-$7f92(a6),d0
	cmp.l	-$7dce(a6),d0
	bge.w	line_2889
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7f9a(a6),-$7dce(a6)
line_2889:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2890:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2891:
	moveq	#124,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2892
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2892:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7ec6(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_180ee
	neg.l	d1
c_180ee:
	tst.l	d0
	bpl.s	c_180f6
	not.w	(sp)
	neg.l	d0
c_180f6:
	cmp.l	d1,d0
	bcc.s	c_180fc
	exg	d0,d1
c_180fc:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_18110
	neg.l	d0
c_18110:
	move.l	d0,-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2893:
	moveq	#125,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_2894
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_2894:
	move.l	-$7d86(a6),d1
	move.l	#$700,d0
	and.l	d1,d0
	dc.w	$90bc,$0000,$0700		; sub.l	#$700,d0
	bne.w	line_2895
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2895:
	rts
line_2897:
	cmpi.l	#$81,-$7dea(a6)
	sge	d1
	cmpi.l	#$84,-$7dea(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2925
line_2899:
	cmpi.l	#$82,-$7dea(a6)
	bne.w	c_181a6
	jsr	(line_2740-code).l
	bra.w	line_2900
c_181a6:
	jsr	(line_2739-code).l
line_2900:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_2901:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2925
line_2902:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2903:
	cmpi.l	#$81,-$7dea(a6)
	bne.w	line_2906
line_2904:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2905:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2906:
	cmpi.l	#$82,-$7dea(a6)
	bne.w	line_2910
line_2908:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2909:
	move.l	-$7d86(a6),d0
	move.l	#$402,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2910:
	cmpi.l	#$83,-$7dea(a6)
	bne.w	line_2914
line_2912:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2913:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2914:
	cmpi.l	#$84,-$7dea(a6)
	bne.w	line_2917
line_2916:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2917:
	cmpi.l	#$82,-$7dea(a6)
	bne.w	c_18372
	jsr	(line_2740-code).l
	bra.w	line_2920
c_18372:
	jsr	(line_2739-code).l
line_2920:
	move.l	-$7d86(a6),d0
	move.l	#$400,d1
	not.l	d1
	and.l	d0,d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2921:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
line_2922:
	cmpi.l	#$84,-$7dea(a6)
	bne.w	line_2923
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f16(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2923:
	move.l	#$11a,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
line_2924:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2925:
	cmpi.l	#$81,-$7dea(a6)
	seq	d0
	cmpi.l	#$83,-$7dea(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$84,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2945
line_2928:
	move.l	-$7fba(a6),-$7d12(a6)
c_184c4:
	move.l	-$7d86(a6),d0
	move.l	-$7d12(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d12(a6),d1
	cmp.l	-$7d8a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d12(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2929
	addq.l	#1,-$7d12(a6)
	bra.w	c_184c4
line_2929:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_2930
	move.l	-$7d8a(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d12(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2930:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_2931:
	jsr	(line_2739-code).l
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d0e(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2932:
	cmpi.l	#$81,-$7dea(a6)
	bne.w	line_2935
line_2933:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1ea10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2934:
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_2935:
	cmpi.l	#$83,-$7dea(a6)
	bne.w	line_2938
line_2937:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2938:
	cmpi.l	#$84,-$7dea(a6)
	bne.w	line_2942
line_2940:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2941:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_2942:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2944
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2944:
	rts
line_2945:
	cmpi.l	#$82,-$7dea(a6)
	bne.w	line_2957
line_2947:
	move.l	-$7fba(a6),-$7d12(a6)
c_187c8:
	move.l	-$7d86(a6),d0
	move.l	-$7d12(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d12(a6),d1
	cmp.l	-$7d8a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d12(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2948
	addq.l	#1,-$7d12(a6)
	bra.w	c_187c8
line_2948:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_2949
	move.l	-$7d8a(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d12(a6)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2949:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_2950:
	jsr	(line_2739-code).l
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	jsr	(line_2740-code).l
	move.l	-$7d0e(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2951:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1ea10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_2952:
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cdae-code).l
	lea	$c(sp),sp
line_2953:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2954:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e8c2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2955:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2956
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2956:
	rts
line_2957:
	cmpi.l	#$85,-$7dea(a6)
	bne.w	line_2965
line_2959:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d12(a6)
	tst.l	-$7d12(a6)
	bne.w	c_18a44
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
	bra.w	c_18a4a
c_18a44:
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
c_18a4a:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2960:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2961:
	tst.l	-$7d12(a6)
	bne.w	line_2962
	move.l	#$28,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2962:
	moveq	#1,d0
	cmp.l	-$7d12(a6),d0
	bne.w	line_2963
	move.l	#$27,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2963:
	moveq	#1,d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_2964
	move.l	#$26,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2964:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2965:
	cmpi.l	#$86,-$7dea(a6)
	bne.w	line_2972
line_2967:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2969:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2970:
	move.l	#$71,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_2971:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2972:
	cmpi.l	#$87,-$7dea(a6)
	bne.w	line_2979
line_2974:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_2975:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	tst.l	-$7fda(a6)
	slt	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2976:
	tst.l	-$7fda(a6)
	bge.w	line_2977
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_2977:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d0
	move.l	#$403,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2978:
	move.l	#$72,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2979:
	cmpi.l	#$88,-$7dea(a6)
	bne.w	line_2985
line_2981:
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2982:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2983:
	move.l	-$7d86(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#12,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2984:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$73,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2985:
	cmpi.l	#$89,-$7dea(a6)
	bne.w	line_2992
line_2987:
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_2988:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2989:
	jsr	(line_2740-code).l
	move.l	-$7d86(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#16,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2990:
	move.l	-$7d86(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#28,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_2991:
	move.l	#$73,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_2992:
	cmpi.l	#$8a,-$7dea(a6)
	bne.w	line_3010
line_2994:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_2995:
	cmpi.l	#$ef,-$7fda(a6)
	bne.w	line_2998
line_2996:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d1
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
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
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
	move.l	(a2),-$7dce(a6)
line_2997:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_2998:
	cmpi.l	#$f9,-$7fda(a6)
	bne.w	line_3003
line_3000:
	move.l	-$7d86(a6),d1
	move.l	#$500,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_3001:
	move.l	-$7dce(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f02(a6),d0
	bne.w	c_18f64
	addq.l	#4,-$7fda(a6)
	bra.w	line_3002
c_18f64:
	move.l	-$7dce(a6),d0
	moveq	#7,d1
	and.l	d0,d1
	move.l	-$7f1e(a6),d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
	moveq	#4,d0
	move.l	d0,-$7fda(a6)
line_3002:
	cmpi.l	#$8a,-$7dea(a6)
	bne.w	line_3003
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_3003:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	cmp.l	-$7fda(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	add.l	d0,-$7fda(a6)
	moveq	#2,d0
	move.l	-$7d86(a6),d1
	lsr.l	d0,d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-$7d82(a6)
	moveq	#1,d0
	cmp.l	-$7d82(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	add.l	d0,-$7d82(a6)
line_3005:
	move.l	-$7d82(a6),d0
	cmp.l	-$7fda(a6),d0
	seq	d0
	moveq	#2,d1
	cmp.l	-$7d8a(a6),d1
	sgt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d82(a6),d0
	cmp.l	-$7fda(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	add.l	d0,d0
	addq.l	#2,d0
	move.l	d0,-$7d12(a6)
line_3006:
	move.l	-$7d86(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	and.l	d1,d0
	move.l	d0,-$7d0e(a6)
	move.l	-$7d0e(a6),-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3007:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3008:
	cmpi.l	#$8a,-$7dea(a6)
	bne.w	line_3009
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3009:
	move.l	-$7d0e(a6),-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3010:
	cmpi.l	#$8c,-$7dea(a6)
	bne.w	line_3035
line_3012:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_3013:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3018
line_3014:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3015:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_3016:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
line_3017:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3018:
	cmpi.l	#$81,-$7fda(a6)
	seq	d1
	cmpi.l	#$82,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3027
line_3020:
	jsr	(line_2739-code).l
	movea.l	-$7bdc(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_3021:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3027
line_3022:
	subq.l	#1,-$7d92(a6)
line_3023:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3024:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_1ae70-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_3025:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	jsr	(line_2740-code).l
	move.l	-$7d86(a6),d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	#$400,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
line_3026:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3027:
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3030:
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3031:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3032:
	moveq	#1,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_19396
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	bra.w	line_3033
c_19396:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_3033:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3034:
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3035:
	cmpi.l	#$8d,-$7dea(a6)
	seq	d1
	cmpi.l	#$8e,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3060
line_3037:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_3041
line_3038:
	jsr	(line_2574-code).l
	jsr	(line_2739-code).l
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d0e(a6),d1
	move.l	-$7d12(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3039:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d530-code).l
	lea	$14(sp),sp
	cmpi.l	#$8d,-$7dea(a6)
	bne.w	c_194d6
	move.l	#$2,-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	bra.w	c_194e4
c_194d6:
	move.l	#$2,-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
c_194e4:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3040:
	jsr	(line_2579-code).l
line_3041:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_3058
line_3043:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_1952a
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_3044
c_1952a:
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
line_3044:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3045:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3046:
	move.l	-$7d86(a6),d0
	move.l	-$7fda(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#44,d2
	move.l	-$7fda(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3047:
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3048:
	tst.l	-$7d8e(a6)
	bge.w	line_3049
	move.l	#$4e,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7dce(a6)
line_3049:
	tst.l	-$7d8e(a6)
	bne.w	line_3050
	move.l	#$34,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#6,d0
	move.l	d0,-$7dce(a6)
line_3050:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_3051
	move.l	#$33,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7dce(a6)
line_3051:
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_3052:
	cmpi.l	#$8d,-$7dea(a6)
	bne.w	line_3055
line_3053:
	moveq	#2,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_1963e
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	bra.w	line_3054
c_1963e:
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2746-code).l
line_3054:
	bra.w	line_3056
line_3055:
	moveq	#2,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_1967a
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ea68-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	bra.w	line_3056
c_1967a:
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ea3c-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2746-code).l
line_3056:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3058:
	rts
line_3060:
	cmpi.l	#$8f,-$7dea(a6)
	bne.w	line_3088
line_3062:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_3063:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$006a		; sub.l	#$6a,d0
	tst.l	d0
	bpl.s	c_196e0
	neg.l	d0
c_196e0:
	subq.l	#2,d0
	bge.w	line_3078
line_3064:
	move.l	-$7d86(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3065:
	tst.l	-$7d8a(a6)
	bne.w	c_1970e
	moveq	#1,d0
	move.l	d0,-$7d12(a6)
	bra.w	line_3066
c_1970e:
	moveq	#0,d0
	move.l	d0,-$7d12(a6)
line_3066:
	move.l	#$a000,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$28,-(sp)
	move.l	-$7f16(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3067:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$f1ff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3068:
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$41f8,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$10,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_3069:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	move.l	#$c,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_3070:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e91a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3071:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3072:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
line_3073:
	move.l	-$7d86(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_3074:
	rts
line_3078:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7fda(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_3081:
	move.l	-$7f9a(a6),-$7d12(a6)
c_19916:
	move.l	-$7d86(a6),d0
	move.l	-$7d12(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3082
	addq.l	#1,-$7d12(a6)
	bra.w	c_19916
line_3082:
	move.l	-$7f92(a6),d0
	cmp.l	-$7d12(a6),d0
	bge.w	line_3085
line_3083:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d9be-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3084:
	bra.w	line_3086
line_3085:
	move.l	-$7d12(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3086:
	rts
line_3088:
	cmpi.l	#$90,-$7dea(a6)
	bne.w	line_3117
line_3090:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dea(a6)
	moveq	#20,d0
	cmp.l	-$7dea(a6),d0
	bge.w	line_3091
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Bad extended token',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3091:
	moveq	#5,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3092
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7cfe(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3092:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_19a96
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_3093
c_19a96:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
line_3093:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3094:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3095:
	tst.l	-$7dea(a6)
	bne.w	line_3096
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0096		; add.l	#$96,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3096:
	moveq	#1,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3097
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0098		; add.l	#$98,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3097:
	moveq	#2,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3098
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009a		; add.l	#$9a,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3098:
	moveq	#3,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3099
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009c		; add.l	#$9c,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3099:
	moveq	#4,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3100
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3100:
	moveq	#6,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3102
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009e		; add.l	#$9e,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3102:
	moveq	#7,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3103
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a0		; add.l	#$a0,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3103:
	moveq	#8,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3104
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3104:
	moveq	#9,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3105
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a4		; add.l	#$a4,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3105:
	moveq	#10,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3106
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a6		; add.l	#$a6,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3106:
	moveq	#11,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3107
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a8		; add.l	#$a8,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3107:
	moveq	#12,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3108
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00aa		; add.l	#$aa,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3108:
	moveq	#13,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3109
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ac		; add.l	#$ac,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3109:
	moveq	#14,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3110
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ae		; add.l	#$ae,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3110:
	moveq	#15,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3111
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b0		; add.l	#$b0,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3111:
	moveq	#16,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3112
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b2		; add.l	#$b2,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3112:
	moveq	#17,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3113
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b4		; add.l	#$b4,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3113:
	moveq	#18,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3114
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b6		; add.l	#$b6,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3114:
	moveq	#19,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3115
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b8		; add.l	#$b8,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3115:
	moveq	#20,d0
	cmp.l	-$7dea(a6),d0
	bne.w	line_3116
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ba		; add.l	#$ba,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3116:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3117:
	cmpi.l	#$a0,-$7dea(a6)
	bne.w	line_3123
line_3119:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3120:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3121:
	move.l	-$7d86(a6),d0
	moveq	#3,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3122:
	move.l	#$74,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3123:
	cmpi.l	#$b8,-$7dea(a6)
	bne.w	line_3125
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_3125
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_3125:
	cmpi.l	#$a5,-$7dea(a6)
	seq	d0
	cmpi.l	#$a6,-$7dea(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$a8,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$aa,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b8,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bb,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$bf,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3137
line_3126:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_19ea8
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_3127
c_19ea8:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
line_3127:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3128:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3129:
	cmpi.l	#$a5,-$7dea(a6)
	bne.w	line_3130
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0078		; add.l	#$78,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3130:
	cmpi.l	#$a6,-$7dea(a6)
	bne.w	line_3131
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007a		; add.l	#$7a,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3131:
	cmpi.l	#$a8,-$7dea(a6)
	bne.w	line_3132
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007e		; add.l	#$7e,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3132:
	cmpi.l	#$aa,-$7dea(a6)
	bne.w	line_3133
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0082		; add.l	#$82,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3133:
	cmpi.l	#$b8,-$7dea(a6)
	bne.w	line_3134
	moveq	#44,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3134:
	cmpi.l	#$bb,-$7dea(a6)
	bne.w	line_3135
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0084		; add.l	#$84,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3135:
	cmpi.l	#$bf,-$7dea(a6)
	bne.w	line_3136
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0086		; add.l	#$86,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3136:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3137:
	cmpi.l	#$a7,-$7dea(a6)
	bne.w	line_3145
line_3139:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_1a004
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_3140
c_1a004:
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
line_3140:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3141:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3142:
	jsr	(line_2739-code).l
	move.l	-$7d86(a6),d0
	move.l	-$7fda(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#19,d2
	move.l	-$7fda(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3143:
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007c		; add.l	#$7c,d0
	move.l	d0,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3144:
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3145:
	cmpi.l	#$ab,-$7dea(a6)
	bne.w	line_3148
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_3148:
	cmpi.l	#$ac,-$7dea(a6)
	bne.w	line_3149
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_3149:
	cmpi.l	#$ad,-$7dea(a6)
	bne.w	line_3150
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	rts
line_3150:
	cmpi.l	#$ae,-$7dea(a6)
	bne.w	line_3151
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	rts
line_3151:
	cmpi.l	#$b3,-$7dea(a6)
	bne.w	line_3155
line_3152:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3153:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3154:
	move.l	#$89,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3155:
	cmpi.l	#$b4,-$7dea(a6)
	bne.w	line_3160
line_3157:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3158:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3159:
	move.l	#$8b,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3160:
	cmpi.l	#$b5,-$7dea(a6)
	bne.w	line_3165
line_3162:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3163:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3164:
	move.l	#$8d,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3165:
	cmpi.l	#$b6,-$7dea(a6)
	bne.w	line_3170
line_3167:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3168:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3169:
	move.l	#$8f,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
	rts
line_3170:
	cmpi.l	#$b7,-$7dea(a6)
	bne.w	line_3176
line_3172:
	jsr	(line_2574-code).l
	move.l	-$7d0e(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3173:
	jsr	(line_2739-code).l
	move.l	-$7d0e(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3174:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d12(a6),-(sp)
	jsr	(c_1df3a-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1eb68-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3175:
	jsr	(line_2579-code).l
	rts
line_3176:
	cmpi.l	#$b9,-$7dea(a6)
	bne.w	line_3186
line_3178:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3179:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_3180
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c644-code).l
	lea	$c(sp),sp
line_3180:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_3183
line_3181:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_3182
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$7fff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
line_3182:
	bra.w	line_3184
line_3183:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_3184
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
line_3184:
	rts
line_3186:
	cmpi.l	#$ba,-$7dea(a6)
	bne.w	line_3203
line_3188:
	movea.l	-$7bd4(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_3189:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	line_3193
line_3190:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3191:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e896-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3192:
	bra.w	line_3202
line_3193:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_1a5b8
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	c_1a5be
c_1a5b8:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
c_1a5be:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3194:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
line_3195:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3196:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_3199
line_3197:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1db3e-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e9e4-code).l
	addq.l	#4,sp
line_3198:
	bra.w	line_3200
line_3199:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1cf76-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1e960-code).l
	addq.l	#4,sp
line_3200:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	jsr	(line_2741-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_3202:
	rts
line_3203:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,'* Uncompiled formula: $'
	jsr	$13e0(a5)
	move.l	-$7dea(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_1a72a
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_1a72a:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3205:
	rts
line_3206:
	bra.w	c_1a76a
c_1a746:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a750:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a746(pc)
c_1a76a:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d92(a6)
	cmpi.l	#$e0,-$7d92(a6)
	sge	d0
	cmpi.l	#$ef,-$7d92(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$e5,-$7d92(a6)
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	rts
line_3207:
	bra.w	c_1a7d8
c_1a7b4:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a7be:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a7b4(pc)
c_1a7d8:
	bra.w	c_1a7ea
c_1a7dc:
	move.l	(sp)+,-$7dea(a6)
	move.l	(sp)+,-$7e06(a6)
	move.l	(sp)+,-$7d82(a6)
	rts
c_1a7ea:
	move.l	-$7d82(a6),-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7dea(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1a7dc(pc)
line_3208:
	cmpi.l	#$e0,-$7dea(a6)
	seq	d1
	cmpi.l	#$e6,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3209
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d82(a6)
line_3209:
	cmpi.l	#$e1,-$7dea(a6)
	seq	d1
	cmpi.l	#$e7,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3210
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	move.l	d0,-$7d82(a6)
line_3210:
	cmpi.l	#$e2,-$7dea(a6)
	seq	d1
	cmpi.l	#$e8,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3211
	move.l	-$7e06(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a930
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7d82(a6)
	bra.w	line_3211
c_1a930:
	move.l	-$7e06(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3211:
	cmpi.l	#$e3,-$7dea(a6)
	bne.w	line_3212
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e06(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_1a9bc
c_1a986:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_1a9bc:
	cmp.l	a3,d0
	ble.w	c_1a986
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3212:
	cmpi.l	#$e4,-$7dea(a6)
	bne.w	line_3213
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e06(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_1aa50
c_1aa1a:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_1aa50:
	cmp.l	a3,d0
	ble.w	c_1aa1a
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3213:
	move.l	-$7d82(a6),d0
	rts
line_3214:
	bra.w	c_1aaa0
c_1aa7c:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1aa86:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1aa7c(pc)
c_1aaa0:
	bra.w	c_1aab8
c_1aaa4:
	move.l	(sp)+,-$7dea(a6)
	move.l	(sp)+,-$7e06(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	rts
c_1aab8:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e06(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7dea(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1aaa4(pc)
line_3215:
	cmpi.l	#$e0,-$7dea(a6)
	seq	d1
	cmpi.l	#$e6,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3216
	move.l	-$7e06(a6),d0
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
line_3216:
	cmpi.l	#$e1,-$7dea(a6)
	seq	d1
	cmpi.l	#$e7,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3217
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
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
line_3217:
	cmpi.l	#$e2,-$7dea(a6)
	seq	d1
	cmpi.l	#$e8,-$7dea(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7dea(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7dea(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3218
	move.l	-$7e06(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1ac28
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	bra.w	line_3218
c_1ac28:
	move.l	-$7e06(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e06(a6),d0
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
line_3218:
	cmpi.l	#$e3,-$7dea(a6)
	bne.w	line_3219
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e06(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_1acc0
c_1ac8a:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_1acc0:
	cmp.l	a3,d0
	ble.w	c_1ac8a
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_3219:
	cmpi.l	#$e4,-$7dea(a6)
	bne.w	line_3220
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e06(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e06(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_1ad58
c_1ad22:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_1ad58:
	cmp.l	a3,d0
	ble.w	c_1ad22
	movea.l	(sp)+,a3
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_3220:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	rts
line_3221:
	bra.w	c_1adb0
c_1ad8c:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ad96:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ad8c(pc)
c_1adb0:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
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
line_3222:
	bra.w	c_1adfc
c_1add8:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ade2:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1add8(pc)
c_1adfc:
	bra.w	c_1ae06
c_1ae00:
	move.l	(sp)+,-$7e06(a6)
	rts
c_1ae06:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ae00(pc)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d0
	move.l	-$7e06(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e06(a6),d0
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
	rts
line_3223:
	move.l	(sp)+,-$7d86(a6)
	lea	$1c(sp),a1
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7d92(a6)
	rts
c_1ae70:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3223(pc)
	bra.w	c_1aeb6
c_1ae9c:
	move.l	(sp)+,-$7d0e(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7d76(a6)
	move.l	(sp)+,-$7dde(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_1aeb6:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7d76(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d0e(a6),-(sp)
	pea	c_1ae9c(pc)
line_3224:
	movea.l	-$7bdc(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	move.l	-$7dce(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7dce(a6)
line_3225:
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dde(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d76(a6)
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dde(a6)
	bne.w	line_3226
	moveq	#-1,d0
	move.l	d0,-$7dde(a6)
line_3226:
	tst.l	-$7d76(a6)
	bne.w	line_3229
line_3227:
	move.l	-$7f06(a6),-$7db6(a6)
	move.l	-$7dce(a6),-$7eb6(a6)
line_3228:
	bra.w	line_3279
line_3229:
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bne.w	line_3245
line_3230:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a750-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_3245
line_3231:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a7be-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3232:
	tst.l	-$7dde(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7dde(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3233
	move.l	-$7d82(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3233:
	tst.l	-$7dde(a6)
	bne.w	line_3234
	move.l	-$7d82(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3234:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_3235
	moveq	#2,d1
	move.l	-$7d82(a6),d0
	lsl.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3235:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_3236
	move.l	-$7d82(a6),d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3236:
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_3237
	move.l	-$7d82(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d1
	move.l	-$7d82(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3237:
	moveq	#8,d0
	move.l	d0,-$7d8a(a6)
c_1b048:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b066
	addq.l	#1,-$7d8a(a6)
	bra.w	c_1b048
c_1b066:
	moveq	#15,d0
	cmp.l	-$7d8a(a6),d0
	bge.w	line_3238
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*1 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3238:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3239:
	moveq	#118,d1
	cmp.l	-$7d82(a6),d1
	sle	d1
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b10c
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f7e(a6),d0
	move.l	d0,-$7db6(a6)
	bra.w	line_3240
c_1b10c:
	move.l	-$7d8a(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f1e(a6),d0
	move.l	d0,-$7db6(a6)
	move.l	-$7d82(a6),-$7eb6(a6)
line_3240:
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_3243
line_3241:
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_1b132:
	move.l	-$7d86(a6),d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b150
	addq.l	#1,-$7eb6(a6)
	bra.w	c_1b132
c_1b150:
	moveq	#7,d0
	cmp.l	-$7eb6(a6),d0
	bge.w	line_3242
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*2 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3242:
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3243:
	rts
line_3245:
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_1b1ae:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b1cc
	addq.l	#1,-$7d8a(a6)
	bra.w	c_1b1ae
c_1b1cc:
	moveq	#7,d0
	cmp.l	-$7d8a(a6),d0
	bge.w	c_1b1e6
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
	bra.w	line_3248
c_1b1e6:
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_3248:
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bne.w	c_1b20a
	move.l	#$400,d1
	move.l	-$7d0e(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d0e(a6)
	bra.w	line_3249
c_1b20a:
	move.l	#$600,d1
	move.l	-$7d0e(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d0e(a6)
line_3249:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c39e-code).l
	addq.l	#4,sp
line_3250:
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bge.w	line_3251
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3251:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d76(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1b338
line_3252:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_1b29c:
	movea.l	-$7be0(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be0(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fda(a6),d0
	cmp.l	d1,d0
	bge.w	line_3253
	subq.l	#1,-$7d7e(a6)
	bra.w	c_1b29c
line_3253:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d2
	move.l	-$7d8a(a6),d3
	moveq	#1,d0
	lsl.l	d3,d0
	not.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_125f4-code).l
	lea	$10(sp),sp
	move.l	-$7d76(a6),d0
	subq.l	#1,d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_3254
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3254:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1b338:
	cmp.l	a3,d0
	ble.w	line_3252
	movea.l	(sp)+,a3
line_3255:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d76(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1b39c
line_3256:
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	jsr	(c_1ce2a-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3257:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1b39c:
	cmp.l	a3,d0
	ble.w	line_3256
	movea.l	(sp)+,a3
line_3258:
	moveq	#4,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_3259
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3259:
	moveq	#2,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_3260
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3260:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_3261
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3261:
	tst.l	-$7dde(a6)
	bne.w	line_3262
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3262:
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_3263
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3263:
	moveq	#5,d0
	cmp.l	-$7dde(a6),d0
	bne.w	line_3269
line_3264:
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_1b48e:
	move.l	-$7d86(a6),d0
	move.l	-$7d0e(a6),d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3265
	addq.l	#1,-$7eb6(a6)
	bra.w	c_1b48e
line_3265:
	moveq	#7,d0
	cmp.l	-$7eb6(a6),d0
	bge.w	line_3268
line_3266:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c6b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c83c-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-$7eb6(a6)
line_3267:
	bra.w	line_3269
line_3268:
	move.l	#$0,-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c6b6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
line_3269:
	move.l	-$7d86(a6),d0
	move.l	-$7f92(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3276
line_3272:
	move.l	-$7f9a(a6),-$7db6(a6)
c_1b5b8:
	move.l	-$7d86(a6),d0
	move.l	-$7db6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b5d6
	addq.l	#1,-$7db6(a6)
	bra.w	c_1b5b8
c_1b5d6:
	moveq	#10,d0
	cmp.l	-$7db6(a6),d0
	bge.w	line_3273
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*3 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3273:
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3274:
	move.l	-$7db6(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f7e(a6),d0
	move.l	d0,-$7db6(a6)
line_3275:
	bra.w	line_3277
line_3276:
	move.l	-$7f76(a6),-$7db6(a6)
line_3277:
	move.l	-$7d86(a6),d1
	move.l	-$7d0e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1c4b8-code).l
	addq.l	#4,sp
line_3279:
	rts
line_3281:
	bra.w	c_1b686
c_1b662:
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1b66c:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7fda(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b662(pc)
c_1b686:
	bra.w	c_1b6a4
c_1b68a:
	move.l	(sp)+,-$7e82(a6)
	move.l	(sp)+,-$7fda(a6)
	lea	-$7c22(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b6a4:
	move.l	-$7fda(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e86(a6),d0
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d1
	lea	-$7c28(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	-$7e9a(a6),d0
	subq.l	#2,d0
	lea	-$7fda(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#24,d1
	move.l	-$7e9a(a6),d0
	lsr.l	d1,d0
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1b68a(pc)
	move.l	$6c(a5),$68(a5)
line_3282:
	moveq	#8,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3285
line_3283:
	move.l	-$7e9a(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e9a(a6),d0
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
	bmi.s	c_1b734
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_1b734
	clr.w	d1
c_1b734:
	rts
	move.l	$6c(a5),$68(a5)
line_3284:
	bra.w	line_3301
line_3285:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_3286
	subq.l	#1,-$7fda(a6)
	bra.w	line_3285
line_3286:
	move.l	-$7fda(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e9a(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1b7aa
line_3287:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3288:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1b7aa:
	cmp.l	a3,d0
	ble.w	line_3287
	movea.l	(sp)+,a3
line_3289:
	cmpi.l	#$ff,-$7e82(a6)
	bne.w	line_3290
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'$'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3290:
	tst.l	-$7e82(a6)
	bne.w	line_3291
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3291:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3292
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'!'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3292:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3293
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%L',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3293:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3294
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%W',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3294:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3295
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%B',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3295:
	moveq	#5,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3296
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%F',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3296:
	move.l	-$7e9a(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_3297
	lea	-$7c28(a6),a1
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
	move.l	-$7e9a(a6),d2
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
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3297:
	moveq	#6,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3298
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'PROC '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3298:
	moveq	#7,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3299
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3299:
	moveq	#2,d1
	moveq	#1,d0
	lea	-$7c28(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1ba16
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'FN '
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c28(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_3300
c_1ba16:
	moveq	#6,d1
	cmp.l	-$7e82(a6),d1
	sgt	d1
	cmpi.l	#$ff,-$7e82(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3300
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'DIM ',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3300:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
line_3301:
	move.l	(sp)+,-$7e2e(a6)
	move.l	(sp)+,-$7e32(a6)
	rts
c_1ba7c:
	lea	$4(sp),a1
	lea	-$7e32(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7e2e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3301(pc)
	bra.w	c_1ba9e
c_1ba98:
	move.l	(sp)+,-$7fda(a6)
	rts
c_1ba9e:
	move.l	-$7fda(a6),-(sp)
	pea	c_1ba98(pc)
line_3324:
	move.l	-$7e2e(a6),d0
	cmp.l	-$7e32(a6),d0
	ble.w	line_3386
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3325:
	movea.l	-$7bf4(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_3374
line_3326:
	moveq	#18,d0
	cmp.l	-$7d72(a6),d0
	bge.w	line_3346
line_3327:
	cmpi.l	#$94,-$7d72(a6)
	bne.w	line_3328
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3328:
	moveq	#38,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3344
line_3329:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3331:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
line_3332:
	move.l	-$7d72(a6),d1
	moveq	#17,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3338
line_3333:
	move.l	-$7d72(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3336
line_3334:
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
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3335:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cbe(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3336:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3338
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e32(a6),d0
	move.l	d0,-$7e32(a6)
line_3338:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3340:
	movea.l	-$7bf0(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3331
line_3341:
	moveq	#2,d0
	move.l	-$7e32(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fda(a6)
line_3342:
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	movea.l	-$7bc8(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3343:
	moveq	#21,d0
	cmp.l	-$7d72(a6),d0
	beq.w	line_3329
	subq.l	#1,-$7e32(a6)
line_3344:
	bra.w	line_3372
line_3346:
	moveq	#14,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3353
line_3347:
	moveq	#8,d0
	move.l	-$7e32(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3348:
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	bne.w	line_3350
line_3349:
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	movea.l	-$7bc4(a6),a2
	move.l	-$7e4e(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#1,-$7e4e(a6)
	addq.l	#1,-$7d6e(a6)
line_3350:
	move.l	-$7fe2(a6),d0
	add.l	-$7e8a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	line_3353
line_3352:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cbe(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3353:
	moveq	#15,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3369
line_3356:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	line_3363
line_3357:
	moveq	#8,d0
	move.l	-$7e32(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e32(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7e32(a6)
line_3358:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	cmp.l	-$7e12(a6),d1
	sge	d1
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d0
	lsr.l	d2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	move.l	-$7e12(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	d2,d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3361
line_3359:
	bra.w	line_3363
line_3361:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7cbe(a6),d1
	and.l	d0,d1
	move.l	-$7e32(a6),d0
	or.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bc4(a6),a2
	move.l	-$7e4e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e32(a6),(a2)
	addq.l	#1,-$7e4e(a6)
line_3362:
	jsr	(PARMLIST-code).l
line_3363:
	move.l	-$7e32(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f4		; sub.l	#$f4,d1
	seq	d1
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3369
line_3366:
	moveq	#8,d0
	move.l	-$7e32(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#3,-$7e32(a6)
line_3367:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7cbe(a6),d1
	and.l	d0,d1
	move.l	-$7e32(a6),d0
	or.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bc4(a6),a2
	move.l	-$7e4e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e32(a6),(a2)
	addq.l	#1,-$7e4e(a6)
line_3368:
	jsr	(PARMLIST-code).l
line_3369:
	moveq	#1,d1
	cmp.l	-$7d72(a6),d1
	seq	d1
	moveq	#18,d0
	cmp.l	-$7d72(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1bec2
	jsr	(c_1c1be-code).l
	add.l	-$7e32(a6),d0
	move.l	d0,-$7e32(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	line_3372
c_1bec2:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
	moveq	#15,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3372
	move.l	-$7e32(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f4		; sub.l	#$f4,d1
	seq	d1
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3372
	addq.l	#3,-$7e32(a6)
line_3372:
	bra.w	line_3384
line_3374:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
line_3375:
	move.l	-$7d72(a6),d1
	moveq	#17,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3381
line_3376:
	move.l	-$7d72(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3379
line_3377:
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
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3378:
	movea.l	-$7bc8(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cbe(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bc8(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3379:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3381
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e32(a6),d0
	move.l	d0,-$7e32(a6)
line_3381:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3383:
	movea.l	-$7bf0(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3374
	subq.l	#1,-$7e32(a6)
line_3384:
	bra.w	line_3324
line_3386:
	move.l	-$7e2e(a6),d0
	cmp.l	-$7e32(a6),d0
	bge.w	line_3387
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'* Unexpected end of line',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3387:
	rts

PARMLIST:
	moveq	#0,d1
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bbc(a6),a2
	move.l	-$7d66(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e32(a6),(a2)
line_3390:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	line_3403
line_3391:
	addq.l	#1,-$7e32(a6)
line_3393:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_1c090
	addq.l	#1,-$7e32(a6)
	move.l	#$80,-$7fe2(a6)
	bra.w	line_3394
c_1c090:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
line_3394:
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3395:
	movea.l	-$7be8(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e32(a6)
line_3396:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3397
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,-$7e32(a6)
line_3397:
	move.l	-$7d72(a6),-$7d62(a6)
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e32(a6)
line_3398:
	movea.l	-$7bf0(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3395
	subq.l	#1,-$7e32(a6)
line_3399:
	cmpi.l	#$f8,-$7d62(a6)
	bge.w	c_1c12c
	move.l	-$7d62(a6),d0
	add.l	-$7fe2(a6),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_3400
c_1c12c:
	move.l	-$7d62(a6),d0
	add.l	-$7fe2(a6),d0
	dc.w	$90bc,$0000,$00f9		; sub.l	#$f9,d0
	move.l	d0,-$7fe2(a6)
line_3400:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3401:
	moveq	#63,d1
	cmp.l	-$7d72(a6),d1
	seq	d1
	cmpi.l	#$d9,-$7d72(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3391
line_3402:
	addq.l	#1,-$7e32(a6)
line_3403:
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	movea.l	-$7bb8(a6),a2
	move.l	-$7d66(a6),d2
	add.l	d2,d2
	adda.l	d2,a2
	add.l	d2,d2
	adda.l	d2,a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7d66(a6)
line_3405:
	rts
line_3406:
	bra.w	c_1c1cc
c_1c1b8:
	move.l	(sp)+,$6c(a5)
	rts
c_1c1be:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_1c1b8(pc)
c_1c1cc:
	addq.l	#1,-$7e32(a6)
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	rts
line_3407:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3417
line_3411:
	tst.l	-$7e0a(a6)
	bne.w	line_3414
line_3412:
	move.l	-$7e16(a6),d0
	sub.l	-$7e1e(a6),d0
	jsr	$15b8(a5)			; MKIL$
	lea	-$7c22(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e16(a6),-$7e0a(a6)
line_3413:
	bra.w	line_3417
line_3414:
	moveq	#1,d1
	move.l	-$7e16(a6),d0
	sub.l	-$7e0a(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	-$7e16(a6),-$7e0a(a6)
line_3415:
	cmpi.l	#$ff,-$7d5a(a6)
	ble.w	line_3416
	lea	-$7c22(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c22(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	subi.l	#$ff,-$7d5a(a6)
	bra.w	line_3415
line_3416:
	lea	-$7c22(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d5a(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c22(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3417:
	rts
line_3420:
	bra.w	c_1c2bc
c_1c298:
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1c2a2:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c298(pc)
c_1c2bc:
	bra.w	c_1c2ce
c_1c2c0:
	move.l	(sp)+,-$7e9a(a6)
	move.l	(sp)+,-$7e26(a6)
	move.l	(sp)+,-$7dae(a6)
	rts
c_1c2ce:
	moveq	#0,d0
	lea	-$7dae(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e56(a6),d0
	subq.l	#1,d0
	lea	-$7e26(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e9a(a6),-(sp)
	pea	c_1c2c0(pc)
line_3421:
	move.l	-$7e26(a6),d0
	cmp.l	-$7dae(a6),d0
	blt.w	line_3425
line_3422:
	move.l	-$7e26(a6),d0
	add.l	-$7dae(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_1c31a
	divs.w	d1,d0
	bvs.s	c_1c31a
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_1c322
c_1c31a:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_1c322:
	move.l	d0,-$7e9a(a6)
line_3423:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e9a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1c34c
	move.l	-$7e9a(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e26(a6)
	bra.w	line_3424
c_1c34c:
	movea.l	-$7bc4(a6),a2
	move.l	-$7e9a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1c372
	move.l	-$7e9a(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dae(a6)
	bra.w	line_3424
c_1c372:
	move.l	-$7e9a(a6),-$7dae(a6)
	move.l	-$7dae(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e26(a6)
line_3424:
	bra.w	line_3421
line_3425:
	movea.l	-$7bc0(a6),a2
	move.l	-$7dae(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	rts
line_3426:
	move.l	(sp)+,-$7d56(a6)
	rts
c_1c39e:
	lea	$4(sp),a1
	lea	-$7d56(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3426(pc)
	bra.w	c_1c3bc
c_1c3b2:
	move.l	(sp)+,-$7fca(a6)
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1c3bc:
	move.l	-$7d56(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7fca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c3b2(pc)
line_3427:
	tst.l	-$7d56(a6)
	bne.w	line_3428
	rts
line_3428:
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3429
	moveq	#8,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#8,d0
	move.l	d0,-$7fca(a6)
line_3429:
	move.l	-$7fe2(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3430
	moveq	#4,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7fca(a6)
line_3430:
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3431
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#2,-$7fca(a6)
line_3431:
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3432
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#1,-$7fca(a6)
line_3432:
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	line_3433
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_3433:
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7d56(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
line_3434:
	rts
line_3435:
	move.l	(sp)+,-$7d56(a6)
	rts
c_1c4b8:
	lea	$4(sp),a1
	lea	-$7d56(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3435(pc)
	bra.w	c_1c4d6
c_1c4cc:
	move.l	(sp)+,-$7fca(a6)
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1c4d6:
	move.l	-$7d56(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7fca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c4cc(pc)
line_3436:
	tst.l	-$7d56(a6)
	bne.w	line_3437
	rts
line_3437:
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3438
	moveq	#8,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#8,d0
	move.l	d0,-$7fca(a6)
line_3438:
	move.l	-$7fe2(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3439
	moveq	#4,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7fca(a6)
line_3439:
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3440
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#2,-$7fca(a6)
line_3440:
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3441
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#1,-$7fca(a6)
line_3441:
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	line_3442
	move.l	#$0,-(sp)
	move.l	-$7fca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	rts
line_3442:
	move.l	-$7d56(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbfe-code).l
	lea	$14(sp),sp
line_3443:
	rts
line_3444:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1c5da:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3444(pc)
	bra.w	c_1c604
c_1c5fe:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c604:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c5fe(pc)
line_3445:
	jsr	(line_3672-code).l
line_3446:
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$4600		; add.l	#$4600,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3447:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1c644:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3447(pc)
	bra.w	c_1c66e
c_1c668:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c66e:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c668(pc)
line_3448:
	jsr	(line_3672-code).l
line_3449:
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$4400		; add.l	#$4400,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3450:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1c6b6:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3450(pc)
line_3451:
	jsr	(line_3672-code).l
line_3452:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3453
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e038		; add.l	#$e038,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3453:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fb6(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3454
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e018		; add.l	#$e018,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3454:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3455
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e6c0		; add.l	#$e6c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3455:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*1 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3456:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1c83c:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3456(pc)
line_3457:
	jsr	(line_3672-code).l
line_3458:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3459
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e138		; add.l	#$e138,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3459:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fb6(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3460
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e118		; add.l	#$e118,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3460:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3461
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e7c0		; add.l	#$e7c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3461:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*2 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3462:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1c9c2:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3462(pc)
line_3463:
	jsr	(line_3672-code).l
line_3464:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3465
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e028		; add.l	#$e028,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3465:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fb6(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3466
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e008		; add.l	#$e008,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3466:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3467
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e2c0		; add.l	#$e2c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3467:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*3 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3468:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1cb48:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3468(pc)
line_3469:
	jsr	(line_3672-code).l
line_3470:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3471
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e128		; add.l	#$e128,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3471:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fb6(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3472
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$e108		; add.l	#$e108,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3472:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3473
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e3c0		; add.l	#$e3c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3473:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*4 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3474:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ccc2:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3474(pc)
line_3475:
	move.l	-$7f82(a6),d1
	cmp.l	-$7d4e(a6),d1
	sge	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3478
line_3476:
	move.l	-$7d52(a6),d0
	cmp.l	-$7d4e(a6),d0
	bge.w	line_3477
	lea	-$7d4e(a6),a1
	lea	-$7d52(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
line_3477:
	moveq	#3,d0
	move.l	-$7d4e(a6),d1
	move.l	-$7d52(a6),d2
	eor.l	d1,d2
	moveq	#8,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d2
	move.l	-$7d4e(a6),d3
	moveq	#7,d0
	and.l	d3,d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$c140		; add.l	#$c140,d0
	add.l	-$7d52(a6),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3478:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*5 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3480:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cd7a:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3480(pc)
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3481:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1cdae:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3481(pc)
	bra.w	c_1cdd8
c_1cdd2:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cdd8:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cdd2(pc)
line_3482:
	jsr	(line_3672-code).l
line_3483:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3484
	move.l	-$7f22(a6),-$7d52(a6)
line_3484:
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$4200		; add.l	#$4200,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3485:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ce2a:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3485(pc)
line_3486:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3487
	move.l	-$7f42(a6),-$7d4e(a6)
line_3487:
	jsr	(line_3672-code).l
line_3488:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3489
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$c0c0		; add.l	#$c0c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3489:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*6 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3490:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cecc:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3490(pc)
line_3491:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3492
	move.l	-$7f42(a6),-$7d4e(a6)
line_3492:
	jsr	(line_3672-code).l
line_3493:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3494
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$81c0		; add.l	#$81c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3494:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*7 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3495:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1cf76:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3495(pc)
line_3496:
	jsr	(line_3672-code).l
line_3497:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3498
	move.l	-$7f42(a6),-$7d4e(a6)
line_3498:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3499
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$c000		; add.l	#$c000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3499:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3500
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*8 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3500:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3501
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$c100		; add.l	#$c100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3501:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3502
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$0200		; add.l	#$200,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3502:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*9 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3503:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1d0d2:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3503(pc)
line_3505:
	jsr	(line_3672-code).l
line_3506:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3507
	move.l	-$7f42(a6),-$7d4e(a6)
line_3507:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3508
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$8000		; add.l	#$8000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3508:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3509
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3509:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3510
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$8100		; add.l	#$8100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3510:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3511
	move.l	-$7d52(a6),d0
	add.l	-$7e9e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3511:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*10 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3512:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1d206:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3512(pc)
line_3514:
	jsr	(line_3672-code).l
line_3515:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3516
	move.l	-$7f42(a6),-$7d4e(a6)
line_3516:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3517
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3517:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3518
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$b100		; add.l	#$b100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3518:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3519
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$0a00		; add.l	#$a00,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3519:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*11 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3520:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1d308:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3520(pc)
line_3522:
	jsr	(line_3672-code).l
line_3523:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3524
	move.l	-$7f42(a6),-$7d4e(a6)
line_3524:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3530
line_3525:
	tst.l	-$7fb6(a6)
	bge.w	line_3526
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-$7fb6(a6)
	jmp	(IMMSUB-code).l
line_3526:
	tst.l	-$7fb6(a6)
	bne.w	IMMADD
	rts

IMMADD:
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	ble.w	line_3529
	moveq	#9,d1
	move.l	-$7fb6(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5000		; add.l	#$5000,d0
	add.l	-$7e9e(a6),d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3529:
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	move.l	-$7d52(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f82(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fb6(a6),d0
	ext.l	d0
	cmp.l	-$7fb6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3530
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	rts
line_3530:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3532
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$d000		; add.l	#$d000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3532:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3533
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$d0c0		; add.l	#$d0c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3533:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3534
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$d100		; add.l	#$d100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3534:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3535
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$0600		; add.l	#$600,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3535:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*12 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3536:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1d530:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3536(pc)
line_3538:
	jsr	(line_3672-code).l
line_3539:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3540
	move.l	-$7f42(a6),-$7d4e(a6)
line_3540:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3541
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$b000		; add.l	#$b000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3541:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3542
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$b0c0		; add.l	#$b0c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3542:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3543
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$0c00		; add.l	#$c00,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3543:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*13 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3544:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1d660:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3544(pc)
line_3546:
	jsr	(line_3672-code).l
line_3547:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3548
	move.l	-$7f42(a6),-$7d4e(a6)
line_3548:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3554
line_3549:
	tst.l	-$7fb6(a6)
	bge.w	line_3550
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-$7fb6(a6)
	jmp	(IMMADD-code).l
line_3550:
	tst.l	-$7fb6(a6)
	bne.w	IMMSUB
	rts

IMMSUB:
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	ble.w	line_3553
	moveq	#9,d1
	move.l	-$7fb6(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5100		; add.l	#$5100,d0
	add.l	-$7e9e(a6),d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3553:
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	move.l	-$7d52(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f82(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fb6(a6),d0
	ext.l	d0
	cmp.l	-$7fb6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3554
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	rts
line_3554:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3556
	move.l	-$7f42(a6),-$7d52(a6)
line_3556:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3557
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$9000		; add.l	#$9000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3557:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3558
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$90c0		; add.l	#$90c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3558:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3559
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$9100		; add.l	#$9100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3559:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3560
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3560:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f42(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f42(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3561
	move.l	-$7d4e(a6),d1
	sub.l	-$7f5e(a6),d1
	moveq	#9,d0
	move.l	-$7d52(a6),d2
	sub.l	-$7f5e(a6),d2
	lsl.l	d0,d2
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$b108		; add.l	#$b108,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3561:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*14 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3562:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d8ec:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3562(pc)
line_3564:
	jsr	(line_3672-code).l
line_3565:
	move.l	-$7d4e(a6),d1
	sub.l	-$7f7e(a6),d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	cmp.l	d1,d0
	bne.w	line_3566
	rts
line_3566:
	move.l	-$7d4e(a6),d1
	sub.l	-$7f1e(a6),d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	cmp.l	d1,d0
	bne.w	line_3568
line_3567:
	move.l	-$7fb6(a6),d0
	tst.l	d0
	bpl.s	c_1d94a
	neg.l	d0
c_1d94a:
	moveq	#9,d1
	sub.l	d1,d0
	bgt.w	line_3568
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3568:
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$41c0		; add.l	#$41c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3570:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3571
	move.l	-$7e1e(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3407-code).l
line_3571:
	jmp	(EXTENDED-code).l
line_3572:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d9be:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3572(pc)
	bra.w	c_1d9e0
c_1d9da:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d9e0:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d9da(pc)
line_3573:
	jsr	(line_3672-code).l
line_3574:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3575:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3576
	move.l	-$7e1e(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3407-code).l
line_3576:
	jmp	(EXTENDED-code).l
line_3577:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1da32:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3577(pc)
	bra.w	c_1da54
c_1da4e:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1da54:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1da4e(pc)
line_3578:
	jsr	(line_3672-code).l
line_3579:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4ec0		; add.l	#$4ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3580:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3581
	move.l	-$7e1e(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3407-code).l
line_3581:
	jmp	(EXTENDED-code).l
line_3582:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1daa6:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3582(pc)
	bra.w	c_1dac8
c_1dac2:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1dac8:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1dac2(pc)
line_3583:
	jsr	(line_3672-code).l
line_3584:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4e80		; add.l	#$4e80,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3585:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3586
	move.l	-$7e1e(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3407-code).l
line_3586:
	jmp	(EXTENDED-code).l
line_3587:
	move.l	#$4afc,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3588:
	move.l	#$4e75,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3589:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1db3e:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3589(pc)
	bra.w	c_1db68
c_1db62:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1db68:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1db62(pc)
line_3590:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3591
	move.l	-$7f42(a6),-$7d4e(a6)
line_3591:
	jsr	(line_3672-code).l
line_3592:
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$4a00		; add.l	#$4a00,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3593:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1dbb6:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3593(pc)
	move.l	-$7e9e(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3594:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1dbfe:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3594(pc)
line_3595:
	bra.w	c_1dc38
c_1dc32:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1dc38:
	move.l	-$7fe2(a6),-(sp)
	pea	c_1dc32(pc)
line_3596:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3597
	move.l	-$7f42(a6),-$7d4e(a6)
line_3597:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3598
	move.l	-$7f22(a6),-$7d52(a6)
line_3598:
	jsr	(line_3672-code).l
line_3599:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3603
line_3600:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f22(a6),d0
	bne.w	line_3601
	moveq	#0,d0
	move.l	d0,-$7fb2(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#15,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1dcd0
c_1dca0:
	move.l	-$7fb6(a6),d0
	move.l	-$7fe2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dcc6
	moveq	#15,d2
	sub.l	-$7fe2(a6),d2
	lea	-$7fb2(a6),a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
c_1dcc6:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1dcd0:
	cmp.l	a3,d0
	ble.w	c_1dca0
	movea.l	(sp)+,a3
	move.l	-$7fb2(a6),-$7fb6(a6)
line_3601:
	move.l	-$7e9e(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1dcf0
	move.w	#$8000,d1
	moveq	#0,d0
c_1dcf0:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4880		; add.l	#$4880,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3602:
	bra.w	line_3604
line_3603:
	move.l	-$7e9e(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1dd36
	move.w	#$8000,d1
	moveq	#0,d0
c_1dd36:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4c80		; add.l	#$4c80,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d52(a6)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3604:
	jmp	(EXTENDED-code).l
line_3606:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1dd7e:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3606(pc)
	bra.w	c_1ddb0
c_1ddaa:
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1ddb0:
	move.l	-$7ec6(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ddaa(pc)
line_3607:
	jsr	(line_3672-code).l
line_3608:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3609
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0880		; add.l	#$880,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3609:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3610
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0180		; add.l	#$180,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3610:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*15 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3611:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1de5c:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3611(pc)
	bra.w	c_1de8e
c_1de88:
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1de8e:
	move.l	-$7ec6(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1de88(pc)
line_3612:
	jsr	(line_3672-code).l
line_3613:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3614
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$08c0		; add.l	#$8c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3614:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3615
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$01c0		; add.l	#$1c0,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3615:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*16 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3616:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1df3a:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3616(pc)
	bra.w	c_1df6c
c_1df66:
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1df6c:
	move.l	-$7ec6(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1df66(pc)
line_3617:
	jsr	(line_3672-code).l
line_3618:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3619
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3619:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3620
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3620:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*17 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3621:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1e018:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3621(pc)
	bra.w	c_1e04a
c_1e044:
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1e04a:
	move.l	-$7ec6(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e044(pc)
line_3622:
	jsr	(line_3672-code).l
line_3623:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3624
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0840		; add.l	#$840,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3624:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3625
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3625:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*18 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3626:
	rts
line_3628:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1e0fc:
	lea	$4(sp),a1
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3628(pc)
line_3629:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3630
	move.l	-$7f42(a6),-$7d4e(a6)
line_3630:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3631
	move.l	-$7f22(a6),-$7d52(a6)
line_3631:
	jsr	(line_3672-code).l
line_3632:
	move.l	-$7d52(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d4e(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3633
	rts
line_3633:
	move.l	-$7ed2(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f82(a6),d0
	cmp.l	-$7d52(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3655
line_3634:
	moveq	#-128,d0
	cmp.l	-$7fb6(a6),d0
	sle	d0
	cmpi.l	#$80,-$7fb6(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d52(a6),d0
	sge	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3635
	move.l	-$7fb6(a6),d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d52(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3635:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f82(a6),d0
	bne.w	line_3639
line_3637:
	move.l	-$7fb6(a6),d1
	ext.l	d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3638
	move.l	-$7ec6(a6),-$7e9e(a6)
line_3638:
	tst.l	-$7fb6(a6)
	bne.w	line_3639
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_3639:
	move.l	-$7d52(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3655
line_3641:
	cmpi.l	#$ffffff00,-$7fb6(a6)
	sge	d1
	cmpi.l	#$ffffff08,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3642
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$d0bc,$0000,$0101		; add.l	#$101,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3642:
	cmpi.l	#$ffffff78,-$7fb6(a6)
	sge	d1
	moveq	#-128,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3643
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	moveq	#-128,d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_3643:
	moveq	#127,d1
	cmp.l	-$7fb6(a6),d1
	slt	d1
	cmpi.l	#$87,-$7fb6(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3644
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$007f		; add.l	#$7f,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$007f		; sub.l	#$7f,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3644:
	cmpi.l	#$f8,-$7fb6(a6)
	sge	d1
	cmpi.l	#$100,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3645
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$100,d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_3645:
	cmpi.l	#$ffffff00,-$7fb6(a6)
	sge	d1
	cmpi.l	#$100,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fb6(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3647
line_3646:
	moveq	#1,d1
	move.l	-$7fb6(a6),d0
	lsr.l	d1,d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d52(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3647:
	cmpi.l	#$ffff0000,-$7fb6(a6)
	sge	d1
	cmpi.l	#$ffff0008,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3649
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$d0bc,$0001,$0001		; add.l	#$10001,d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d308-code).l
	lea	$14(sp),sp
	rts
line_3649:
	cmpi.l	#$fff8,-$7fb6(a6)
	sge	d1
	cmpi.l	#$10000,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3650
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	moveq	#1,d0
	swap	d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d660-code).l
	lea	$14(sp),sp
	rts
line_3650:
	move.l	-$7fb6(a6),d0
	ext.l	d0
	tst.l	d0
	seq	d0
	move.l	-$7fb6(a6),d1
	swap	d1
	ext.l	d1
	tst.l	d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fb6(a6),d0
	swap	d0
	ext.l	d0
	dc.w	$90bc,$0000,$0080		; sub.l	#$80,d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3652
line_3651:
	move.l	-$7fb6(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d52(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7d52(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	rts
line_3652:
	move.l	-$7fb6(a6),d0
	ext.l	d0
	addq.l	#1,d0
	seq	d0
	move.l	-$7fb6(a6),d1
	swap	d1
	ext.l	d1
	moveq	#-128,d2
	sub.l	d2,d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fb6(a6),d0
	swap	d0
	ext.l	d0
	tst.l	d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3655
line_3654:
	move.l	-$7fb6(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d52(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7d52(a6),-(sp)
	jsr	(c_1cd7a-code).l
	addq.l	#4,sp
	rts
line_3655:
	moveq	#3,d0
	move.l	-$7d52(a6),d2
	moveq	#56,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d0
	move.l	-$7d52(a6),d3
	moveq	#7,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#6,d3
	move.l	-$7e9e(a6),d4
	dc.w	$d8bc,$0000,$0040		; add.l	#$40,d4
	moveq	#6,d5
	move.l	-$7e9e(a6),d0
	tst.l	d0
	beq.s	c_1e656
	bpl.s	c_1e654
	moveq	#-1,d0
	bra.s	c_1e656
c_1e654:
	moveq	#1,d0
c_1e656:
	lsl.l	d5,d0
	eor.l	d4,d0
	lsl.l	d3,d0
	add.l	-$7d4e(a6),d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp

EXTENDED:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f02(a6),d0
	bne.w	line_3661
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3661:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d4a(a6),d0
	bne.w	line_3662
	moveq	#16,d0
	move.l	-$7fb6(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fb6(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fb6(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3662:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3663
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f096-code).l
	addq.l	#4,sp
line_3663:
	move.l	-$7ede(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3664
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3664:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3665
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3665:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3666
	moveq	#16,d0
	move.l	-$7fb6(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fb6(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fb6(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3666:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3667
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9e(a6),d0
	bne.w	c_1e778
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f096-code).l
	addq.l	#4,sp
	bra.w	line_3667
c_1e778:
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3667:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f02(a6),d0
	bne.w	line_3668
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3668:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d4a(a6),d0
	bne.w	line_3669
	moveq	#16,d0
	move.l	-$7fb2(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fb2(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fb2(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3669:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3670
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1f096-code).l
	addq.l	#4,sp
line_3670:
	move.l	-$7ede(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3671
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3671:
	rts
line_3672:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f02(a6),d1
	seq	d1
	tst.l	-$7fb6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3674
	move.l	-$7d4e(a6),d0
	sub.l	-$7f1e(a6),d0
	add.l	-$7f7e(a6),d0
	move.l	d0,-$7d4e(a6)
line_3674:
	move.l	-$7d52(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f02(a6),d1
	seq	d1
	tst.l	-$7fb2(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3675
	move.l	-$7d52(a6),d0
	sub.l	-$7f1e(a6),d0
	add.l	-$7f7e(a6),d0
	move.l	d0,-$7d52(a6)
line_3675:
	rts
line_3676:
	move.l	#$6000,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7dee(a6)
	addq.l	#2,-$7e16(a6)
	rts
c_1e890:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e896:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e890(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6000		; add.l	#$6000,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3677:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e8c2:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3677(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6400		; add.l	#$6400,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3682:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e8ee:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3682(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6500		; add.l	#$6500,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3684:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e91a:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3684(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6600		; add.l	#$6600,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3686:
	move.l	#$6700,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7e16(a6),-$7dee(a6)
	addq.l	#2,-$7e16(a6)
	rts
c_1e95a:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e960:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e95a(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6700		; add.l	#$6700,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3687:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e98c:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3687(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6800		; add.l	#$6800,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3689:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e9b8:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3689(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6900		; add.l	#$6900,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3691:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1e9e4:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3691(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6a00		; add.l	#$6a00,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3693:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ea10:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3693(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6b00		; add.l	#$6b00,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3695:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ea3c:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3695(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6c00		; add.l	#$6c00,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3697:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ea68:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3697(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6f00		; add.l	#$6f00,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	rts
line_3701:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ea98:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3701(pc)
	bra.w	c_1eaba
c_1eab4:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1eaba:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1eab4(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1eada
	move.l	-$7f22(a6),-$7d52(a6)
c_1eada:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$50c0		; add.l	#$50c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3702:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1eb00:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3702(pc)
	bra.w	c_1eb22
c_1eb1c:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1eb22:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1eb1c(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1eb42
	move.l	-$7f22(a6),-$7d52(a6)
c_1eb42:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$51c0		; add.l	#$51c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3703:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1eb68:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3703(pc)
	bra.w	c_1eb8a
c_1eb84:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1eb8a:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1eb84(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ebaa
	move.l	-$7f22(a6),-$7d52(a6)
c_1ebaa:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$56c0		; add.l	#$56c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3708:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ebd0:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3708(pc)
	bra.w	c_1ebf2
c_1ebec:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ebf2:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ebec(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ec12
	move.l	-$7f22(a6),-$7d52(a6)
c_1ec12:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$57c0		; add.l	#$57c0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3709:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ec38:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3709(pc)
	bra.w	c_1ec5a
c_1ec54:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ec5a:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ec54(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ec7a
	move.l	-$7f22(a6),-$7d52(a6)
c_1ec7a:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5bc0		; add.l	#$5bc0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3713:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1eca0:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3713(pc)
	bra.w	c_1ecc2
c_1ecbc:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ecc2:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ecbc(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ece2
	move.l	-$7f22(a6),-$7d52(a6)
c_1ece2:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5cc0		; add.l	#$5cc0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3714:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ed08:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3714(pc)
	bra.w	c_1ed2a
c_1ed24:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ed2a:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ed24(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ed4a
	move.l	-$7f22(a6),-$7d52(a6)
c_1ed4a:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5dc0		; add.l	#$5dc0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3715:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ed70:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3715(pc)
	bra.w	c_1ed92
c_1ed8c:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1ed92:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ed8c(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1edb2
	move.l	-$7f22(a6),-$7d52(a6)
c_1edb2:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5ec0		; add.l	#$5ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3716:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1edd8:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3716(pc)
	bra.w	c_1edfa
c_1edf4:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1edfa:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1edf4(pc)
	move.l	-$7ece(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1ee1a
	move.l	-$7f22(a6),-$7d52(a6)
c_1ee1a:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5fc0		; add.l	#$5fc0,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3717:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7db6(a6)
	rts
c_1ee40:
	lea	$4(sp),a1
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3717(pc)
	move.l	-$7db6(a6),d0
	dc.w	$d0bc,$0000,$51c8		; add.l	#$51c8,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1efb8-code).l
	addq.l	#4,sp
	rts
line_3718:
	bra.w	line_3720
c_1ee7e:
	move.l	(sp)+,-$7c72(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ee88:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7c72(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ee7e(pc)
line_3720:
	bra.w	c_1eeb0
c_1eea6:
	move.l	(sp)+,-$7eb2(a6)
	move.l	(sp)+,-$7c5a(a6)
	rts
c_1eeb0:
	moveq	#0,d0
	lea	-$7c5a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7eb2(a6),-(sp)
	pea	c_1eea6(pc)
line_3721:
	moveq	#31,d0
	move.l	d0,-$7eb2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7eb2(a6),d0
	bra.w	c_1ef26
line_3722:
	move.l	-$7c5a(a6),d0
	tst.l	d0
	beq.w	line_3723
	move.l	-$7eb2(a6),d2
	lea	-$7c72(a6),a2
	move.l	-$7c72(a6),d0
	move.l	-$7eb2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	(a2)+,d1
	tst.l	d0
	bne.s	c_1ef04
	bclr	d2,d1
	bra.s	c_1ef06
c_1ef04:
	bset	d2,d1
c_1ef06:
	move.l	d1,-(a2)
line_3723:
	move.l	-$7c72(a6),d0
	move.l	-$7eb2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7c5a(a6)
line_3724:
	move.l	-$7eb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7eb2(a6)
c_1ef26:
	cmp.l	a3,d0
	bge.w	line_3722
	movea.l	(sp)+,a3
line_3725:
	move.l	-$7c72(a6),-$7c4a(a6)
line_3726:
	move.l	-$7c4a(a6),d0
	rts
line_3727:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e16(a6)
	rts
c_1ef44:
	lea	$4(sp),a1
	lea	-$7e16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3727(pc)
line_3735:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	-$7fe2(a6),d0
	beq.w	line_3736
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Structure too long',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3736:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3737
	move.l	-$7e16(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3737:
	rts
line_3738:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1efb8:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3738(pc)
line_3739:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	-$7fe2(a6),d0
	beq.w	line_3740
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Structure too long',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e26(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3740:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3741
	move.l	-$7e16(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3741:
	addq.l	#2,-$7e16(a6)
line_3742:
	rts
line_3743:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1f028:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3743(pc)
line_3744:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3745
	move.l	-$7e16(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3745:
	addq.l	#2,-$7e16(a6)
line_3746:
	rts
line_3747:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e16(a6)
	rts
c_1f060:
	lea	$4(sp),a1
	lea	-$7e16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3747(pc)
line_3748:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3749
	move.l	-$7e16(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	move.l	d0,(a0)
line_3749:
	rts
line_3750:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1f096:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3750(pc)
line_3751:
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	line_3752
	move.l	-$7e16(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	move.l	d0,(a0)
line_3752:
	addq.l	#4,-$7e16(a6)
line_3753:
	rts
line_3754:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1f0c8:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3754(pc)
line_3755:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_3756
	movea.l	-$7bf8(a6),a2
	moveq	#5,d1
	move.l	-$7d46(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7d46(a6),d2
	moveq	#31,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3756
	move.l	-$7d42(a6),d0
	tst.l	d0
	beq.w	line_3756
	moveq	#1,d0
	move.l	d0,-$7d3e(a6)
line_3756:
	move.l	-$7d46(a6),-(sp)
	jsr	(c_1f154-code).l
	addq.l	#4,sp
	move.l	#$4ead,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
	move.l	-$7d46(a6),d0
	lsl.l	#2,d0
	dc.w	$d0bc,$0000,$1388		; add.l	#$1388,d0
	move.l	d0,-(sp)
	jsr	(c_1f028-code).l
	addq.l	#4,sp
line_3757:
	rts
line_3758:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1f154:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3758(pc)
line_3759:
	move.l	-$7d46(a6),d0
	moveq	#31,d2
	and.l	d0,d2
	movea.l	-$7bb0(a6),a2
	moveq	#5,d1
	move.l	-$7d46(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
line_3760:
	rts
line_3761:
	move.l	(sp)+,-$7cf6(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_1f1a4:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3761(pc)
line_3762:
	tst.l	-$7cfa(a6)
	blt.w	line_3779
line_3763:
	tst.l	-$7cf6(a6)
	blt.w	line_3771
line_3764:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3765
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3765:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3766
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3766:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3767
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3767:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3768
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3768:
	tst.l	-$7e82(a6)
	bne.w	line_3769
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3769:
	tst.l	-$7e82(a6)
	bge.w	line_3770
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3770:
	bra.w	line_3777
line_3771:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3772
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3772:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3773
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3773:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3774
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3774:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3775
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3775:
	tst.l	-$7e82(a6)
	bne.w	line_3776
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3776:
	tst.l	-$7e82(a6)
	bge.w	line_3777
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3777:
	bra.w	line_3793
line_3779:
	tst.l	-$7cf6(a6)
	blt.w	line_3787
line_3780:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3781
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3781:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3782
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3782:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3783
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3783:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3784
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3784:
	tst.l	-$7e82(a6)
	bne.w	line_3785
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3785:
	tst.l	-$7e82(a6)
	bge.w	line_3786
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3786:
	bra.w	line_3793
line_3787:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3788
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3788:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3789
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3789:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3790
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3790:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3791
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3791:
	tst.l	-$7e82(a6)
	bne.w	line_3792
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3792:
	tst.l	-$7e82(a6)
	bge.w	line_3793
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3793:
	rts
line_3796:
	move.l	(sp)+,-$7cf6(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_1f8a8:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3796(pc)
line_3797:
	tst.l	-$7cfa(a6)
	blt.w	line_3814
line_3798:
	tst.l	-$7cf6(a6)
	blt.w	line_3806
line_3799:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3800
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3800:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3801
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3801:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3802
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3802:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3803
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3803:
	tst.l	-$7e82(a6)
	bne.w	line_3804
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3804:
	tst.l	-$7e82(a6)
	bge.w	line_3805
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3805:
	bra.w	line_3812
line_3806:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3807
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3807:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3808
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3808:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3809
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3809:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3810
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3810:
	tst.l	-$7e82(a6)
	bne.w	line_3811
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3811:
	tst.l	-$7e82(a6)
	bge.w	line_3812
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3812:
	bra.w	line_3828
line_3814:
	tst.l	-$7cf6(a6)
	blt.w	line_3822
line_3815:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3816
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3816:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3817
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3817:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3818
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3818:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3819
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3819:
	tst.l	-$7e82(a6)
	bne.w	line_3820
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3820:
	tst.l	-$7e82(a6)
	bge.w	line_3821
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3821:
	bra.w	line_3828
line_3822:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3823
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3823:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3824
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3824:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3825
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3825:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3826
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3826:
	tst.l	-$7e82(a6)
	bne.w	line_3827
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3827:
	tst.l	-$7e82(a6)
	bge.w	line_3828
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3828:
	rts
line_3831:
	move.l	(sp)+,-$7cf6(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,-$7e82(a6)
	rts
c_1ffaa:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	move.l	(a1)+,-(a0)
	move.w	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3831(pc)
line_3832:
	bra.w	c_1fff4
c_1ffe6:
	move.l	(sp)+,-$7cc6(a6)
	move.l	(sp)+,-$7cd6(a6)
	move.l	(sp)+,-$7cda(a6)
	rts
c_1fff4:
	move.l	-$7cda(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7cc6(a6),-(sp)
	pea	c_1ffe6(pc)
line_3833:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bge.w	c_20024
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7cda(a6)
	bra.w	line_3834
c_20024:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21a8c-code).l
	lea	$a(sp),sp
	lea	-$7c28(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15c4(a5)			; CVI
	move.l	d0,-$7cda(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c28(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7cd6(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#4,d1
	lea	-$7c28(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_2008c
	moveq	#0,d0
c_2008c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7cc6(a6)
	move.l	$6c(a5),$68(a5)
line_3834:
	tst.l	-$7cf6(a6)
	blt.w	line_3841
line_3835:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3836
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3836:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3837
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3837:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3838
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3838:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3839
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3839:
	tst.l	-$7e82(a6)
	bne.w	line_3840
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cc6(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3840:
	bra.w	line_3846
line_3841:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3842
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3842:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3843
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3843:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3844
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3844:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3845
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3845:
	tst.l	-$7e82(a6)
	bne.w	line_3846
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cda(a6),-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3846:
	rts
line_3848:
	move.l	(sp)+,-$7cf6(a6)
	move.l	(sp)+,-$7ce6(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_20332:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7ce6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3848(pc)
line_3849:
	tst.l	-$7cf6(a6)
	blt.w	line_3857
line_3850:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3851
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3851:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3852
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3852:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3853
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3853:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3854
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3854:
	tst.l	-$7e82(a6)
	bne.w	line_3855
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3855:
	tst.l	-$7e82(a6)
	bge.w	line_3856
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3856:
	bra.w	line_3863
line_3857:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3858
	move.l	-$7ce6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3858:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3859
	move.l	-$7ce6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3859:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3860
	move.l	-$7ce6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3860:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3861
	move.l	-$7ce6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3861:
	tst.l	-$7e82(a6)
	bne.w	line_3862
	move.l	-$7ce6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3862:
	tst.l	-$7e82(a6)
	bge.w	line_3863
	move.l	-$7ce6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3863:
	rts
line_3865:
	move.l	(sp)+,-$7cf6(a6)
	move.l	(sp)+,-$7ce6(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_206a6:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7ce6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3865(pc)
line_3866:
	tst.l	-$7cf6(a6)
	blt.w	line_3874
line_3867:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3868
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3868:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3869
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3869:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3870
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3870:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3871
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3871:
	tst.l	-$7e82(a6)
	bne.w	line_3872
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3872:
	tst.l	-$7e82(a6)
	bge.w	line_3873
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3873:
	bra.w	line_3880
line_3874:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3875
	move.l	-$7ce6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3875:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3876
	move.l	-$7ce6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3876:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3877
	move.l	-$7ce6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3877:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3878
	move.l	-$7ce6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3878:
	tst.l	-$7e82(a6)
	bne.w	line_3879
	move.l	-$7ce6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3879:
	tst.l	-$7e82(a6)
	bge.w	line_3880
	move.l	-$7ce6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7ce6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3880:
	rts
line_3882:
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_20a1a:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3882(pc)
line_3883:
	tst.l	-$7cfa(a6)
	blt.w	line_3891
line_3884:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3885
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3885:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3886
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3886:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3887
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3887:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3888
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3888:
	tst.l	-$7e82(a6)
	bne.w	line_3889
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3889:
	tst.l	-$7e82(a6)
	bge.w	line_3890
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3890:
	bra.w	line_3897
line_3891:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3892
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3892:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3893
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3893:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3894
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3894:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3895
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3895:
	tst.l	-$7e82(a6)
	bne.w	line_3896
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3896:
	tst.l	-$7e82(a6)
	bge.w	line_3897
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3897:
	rts
line_3899:
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_20df2:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3899(pc)
line_3900:
	tst.l	-$7cfa(a6)
	blt.w	line_3908
line_3901:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3902
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3902:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3903
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3903:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3904
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3904:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3905
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3905:
	tst.l	-$7e82(a6)
	bne.w	line_3906
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3906:
	tst.l	-$7e82(a6)
	bge.w	line_3907
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3907:
	bra.w	line_3914
line_3908:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3909
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3909:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3910
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3910:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3911
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3911:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3912
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3912:
	tst.l	-$7e82(a6)
	bne.w	line_3913
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3913:
	tst.l	-$7e82(a6)
	bge.w	line_3914
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3914:
	rts
line_3916:
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_21166:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3916(pc)
line_3917:
	tst.l	-$7cfa(a6)
	blt.w	line_3925
line_3918:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3919
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3919:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3920
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3920:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3921
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3921:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3922
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3922:
	tst.l	-$7e82(a6)
	bne.w	line_3923
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3923:
	tst.l	-$7e82(a6)
	bge.w	line_3924
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3924:
	bra.w	line_3931
line_3925:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3926
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3926:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3927
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1dbb6-code).l
	addq.l	#8,sp
line_3927:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3928
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3928:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3929
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3929:
	tst.l	-$7e82(a6)
	bne.w	line_3930
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3930:
	tst.l	-$7e82(a6)
	bge.w	line_3931
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3931:
	rts
line_3933:
	move.l	(sp)+,-$7cfa(a6)
	move.l	(sp)+,-$7cca(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e82(a6)
	rts
c_2153e:
	lea	$4(sp),a1
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cfa(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3933(pc)
line_3934:
	tst.l	-$7cfa(a6)
	blt.w	line_3942
line_3935:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3936
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3936:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3937
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3937:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3938
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3938:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3939
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3939:
	tst.l	-$7e82(a6)
	bne.w	line_3940
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3940:
	tst.l	-$7e82(a6)
	bge.w	line_3941
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3941:
	bra.w	line_3948
line_3942:
	moveq	#4,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3943
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3943:
	moveq	#3,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3944
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3944:
	moveq	#2,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3945
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3945:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bne.w	line_3946
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3946:
	tst.l	-$7e82(a6)
	bne.w	line_3947
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3947:
	tst.l	-$7e82(a6)
	bge.w	line_3948
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cca(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3948:
	rts
line_3950:
	bra.w	line_3951
c_218a4:
	move.l	(sp)+,-$7e82(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_218ae:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e82(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_218a4(pc)
line_3951:
	moveq	#1,d0
	cmp.l	-$7e82(a6),d0
	bge.w	line_3952
	move.l	-$7e82(a6),d1
	moveq	#16,d0
	lsr.l	d1,d0
	rts
line_3952:
	tst.l	-$7e82(a6)
	bne.w	line_3953
	moveq	#10,d0
	rts
line_3953:
	moveq	#6,d0
	rts
line_3954:
	move.l	-$7db6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f9a(a6),d0
	move.l	d0,-$7d52(a6)
	move.l	-$7f92(a6),d0
	cmp.l	-$7d52(a6),d0
	bge.w	line_3956
	move.l	-$7f9a(a6),-$7d52(a6)
line_3956:
	move.l	-$7f96(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3957
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'* Wrong array pointer'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3957:
	move.l	-$7d52(a6),-(sp)
	move.l	-$7eb6(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1d8ec-code).l
	lea	$c(sp),sp
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5e(a6),d0
	move.l	d0,-$7cf2(a6)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3e(a6),d0
	move.l	d0,-$7cea(a6)
line_3958:
	rts
line_3959:
	move.l	(sp)+,-$7d1a(a6)
	move.l	(sp)+,-$7d1e(a6)
	rts
c_21980:
	lea	$4(sp),a1
	lea	-$7d1e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d1a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3959(pc)
line_3962:
	tst.l	-$7d1e(a6)
	bne.w	line_3965
line_3963:
	moveq	#1,d0
	cmp.l	-$7d1a(a6),d0
	bne.w	line_3964
	move.l	#$5,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3964:
	moveq	#1,d0
	cmp.l	-$7d1a(a6),d0
	bge.w	line_3965
	move.l	#$3,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3965:
	moveq	#1,d0
	cmp.l	-$7d1e(a6),d0
	bne.w	line_3969
line_3967:
	tst.l	-$7d1a(a6)
	bne.w	line_3968
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3968:
	moveq	#1,d0
	cmp.l	-$7d1a(a6),d0
	bge.w	line_3969
	move.l	#$4,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3969:
	moveq	#1,d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_3973
line_3971:
	tst.l	-$7d1a(a6)
	bne.w	line_3972
	move.l	#$6,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1e0fc-code).l
	lea	$14(sp),sp
line_3972:
	moveq	#1,d0
	cmp.l	-$7d1a(a6),d0
	bne.w	line_3973
	move.l	#$6,-(sp)
	jsr	(c_1f0c8-code).l
	addq.l	#4,sp
line_3973:
	rts
line_3975:
	bra.w	line_3976
c_21a7c:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_21a8c:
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
	pea	c_21a7c(pc)
line_3976:
	tst.l	-$7d5e(a6)
	bne.w	line_3977
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3977:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_3980
line_3978:
	moveq	#0,d0
	moveq	#10,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3979:
	bra.w	line_3981
line_3980:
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
	bmi.s	c_21b64
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_21b64
	clr.w	d1
c_21b64:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_3981:
	bra.w	line_3983
c_21b74:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_21b84:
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
	pea	c_21b74(pc)
line_3983:
	tst.l	-$7d5e(a6)
	bne.w	line_3984
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3984:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_3987
line_3985:
	moveq	#0,d0
	moveq	#6,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3986:
	bra.w	line_3988
line_3987:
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
	bmi.s	c_21c6c
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_21c6c
	clr.w	d1
c_21c6c:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_3988:
	bra.w	c_21cb6
c_21c7c:
	lea	-$7c22(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,$6c(a5)
	rts
c_21c8e:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7c28(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21c7c(pc)
c_21cb6:
	move.l	$6c(a5),$68(a5)
line_3990:
	bra.w	c_21cce
c_21cc0:
	move.l	(sp)+,-$7d46(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7fe2(a6)
	rts
c_21cce:
	moveq	#0,d0
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	pea	c_21cc0(pc)
line_3991:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.w	-$7c24(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_21d46
c_21cfc:
	lea	-$7c28(a6),a2
	move.l	-$7fda(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d46(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#9,d1
	cmp.l	-$7d46(a6),d1
	slt	d1
	ext.w	d1
	ext.l	d1
	move.l	d1,d0
	lsl.l	#3,d1
	sub.l	d0,d1
	move.l	-$7fe2(a6),d0
	move.l	d0,d2
	lsl.l	#4,d0
	add.l	-$7d46(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_21d46:
	cmp.l	a3,d0
	ble.w	c_21cfc
	movea.l	(sp)+,a3
line_3992:
	move.l	-$7fe2(a6),d0
	rts
line_3993:
	bra.w	line_3994
c_21d58:
	move.l	(sp)+,$6c(a5)
	rts
c_21d5e:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_21d58(pc)
line_3994:
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$7eb6(a6)
	move.l	-$7eb6(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$7e9a(a6),d0
	move.l	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	-$7e9a(a6),-$7d46(a6)
line_3995:
	move.l	-$7eb6(a6),d0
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
	jsr	(c_22032-code).l
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_3996:
	lea	$10(sp),a1
	lea	-$7c16(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_21df6:
	lea	$4(sp),a1
	lea	-$7c16(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	line_3996(pc)
	move.l	$6c(a5),$68(a5)
line_3997:
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fce(a6)
	move.l	$6c(a5),$68(a5)
c_21e3c:
	move.l	-$7fce(a6),d0
	tst.l	d0
	beq.w	line_3998
	lea	-$7c16(a6),a2
	move.l	-$7fce(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fce(a6),d4
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fce(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_21e3c
line_3998:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_3999
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_3998
line_3999:
	moveq	#1,d1
	lea	-$7c16(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_21eda
	moveq	#0,d0
c_21eda:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_4000
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c12(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_3999
line_4000:
	rts
line_4001:
	bra.w	c_21f64
c_21f22:
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_21f30:
	lea	$4(sp),a1
	lea	-$7c16(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21f22(pc)
	jsr	(c_21fb8-code).l
	move.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_21f64:
	move.l	$6c(a5),$68(a5)
line_4002:
	bra.w	c_21fae
c_21f6e:
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_21f7c:
	lea	$4(sp),a1
	lea	-$7c16(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21f6e(pc)
	jsr	(c_21fb8-code).l
	addq.l	#2,d0
	moveq	#-1,d1
	lea	-$7c16(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_21fae:
	move.l	$6c(a5),$68(a5)
line_4003:
	bra.w	c_22022
c_21fb8:
	lea	-$7c16(a6),a1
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
	lea	-$7c16(a6),a1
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
	ble.s	c_22018
	move.l	d0,d1
c_22018:
	moveq	#0,d0
	move.w	-$7c12(a6),d0
	sub.l	d1,d0
	rts
c_22022:
	move.l	$6c(a5),$68(a5)
line_4004:
	bra.w	c_22040
c_2202c:
	move.l	(sp)+,$6c(a5)
	rts
c_22032:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_2202c(pc)
c_22040:
	bra.w	c_22052
c_22044:
	lea	-$7c10(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts
c_22052:
	moveq	#0,d1
	lea	-$7c16(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_22044(pc)
	move.l	$6c(a5),$68(a5)
c_22070:
	move.l	-$7d46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_220b4
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d46(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7d46(a6)
	bra.w	c_22070
c_220b4:
	addq.l	#1,-$7d46(a6)
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
line_ffff:
	jsr	$1390(a5)			; END
	dc.w	$00ff
	dc.w	$ffff
c_220d0:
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
	dc.w	$000a
	dc.l	line_10-code
	dc.w	$000b
	dc.l	line_11-code
	dc.w	$000c
	dc.l	line_12-code
	dc.w	$000d
	dc.l	line_12-code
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
	dc.l	line_33-code
	dc.w	$0023
	dc.l	line_33-code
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
	dc.l	line_46-code
	dc.w	$0030
	dc.l	line_46-code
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
	dc.l	line_57-code
	dc.w	$003b
	dc.l	line_59-code
	dc.w	$003c
	dc.l	line_59-code
	dc.w	$003d
	dc.l	line_59-code
	dc.w	$003e
	dc.l	line_59-code
	dc.w	$003f
	dc.l	line_59-code
	dc.w	$0040
	dc.l	line_59-code
	dc.w	$0041
	dc.l	line_59-code
	dc.w	$0042
	dc.l	line_66-code
	dc.w	$0043
	dc.l	line_66-code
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
	dc.l	line_75-code
	dc.w	$004d
	dc.l	line_75-code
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
	dc.l	line_93-code
	dc.w	$005e
	dc.l	line_94-code
	dc.w	$005f
	dc.l	line_95-code
	dc.w	$0060
	dc.l	line_95-code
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
	dc.l	line_106-code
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
	dc.l	line_128-code
	dc.w	$0082
	dc.l	line_130-code
	dc.w	$0083
	dc.l	line_131-code
	dc.w	$0084
	dc.l	line_132-code
	dc.w	$0085
	dc.l	line_133-code
	dc.w	$0086
	dc.l	line_133-code
	dc.w	$0087
	dc.l	line_133-code
	dc.w	$0088
	dc.l	line_133-code
	dc.w	$0089
	dc.l	FSEL-code
	dc.w	$008a
	dc.l	FSEL-code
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
	dc.l	line_143-code
	dc.w	$0091
	dc.l	line_143-code
	dc.w	$0092
	dc.l	line_143-code
	dc.w	$0093
	dc.l	line_143-code
	dc.w	$0094
	dc.l	line_143-code
	dc.w	$0095
	dc.l	line_149-code
	dc.w	$0096
	dc.l	line_150-code
	dc.w	$0097
	dc.l	line_151-code
	dc.w	$0098
	dc.l	line_152-code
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
	dc.l	line_161-code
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
	dc.l	line_167-code
	dc.w	$00a9
	dc.l	line_169-code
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
	dc.l	line_176-code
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
	dc.l	line_192-code
	dc.w	$00c2
	dc.l	line_192-code
	dc.w	$00c3
	dc.l	line_192-code
	dc.w	$00c4
	dc.l	line_192-code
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
	dc.l	line_210-code
	dc.w	$00d3
	dc.l	line_211-code
	dc.w	$00d4
	dc.l	line_212-code
	dc.w	$00d5
	dc.l	line_212-code
	dc.w	$00d6
	dc.l	line_214-code
	dc.w	$00d7
	dc.l	line_215-code
	dc.w	$00d8
	dc.l	line_216-code
	dc.w	$00d9
	dc.l	line_217-code
	dc.w	$00da
	dc.l	line_218-code
	dc.w	$00db
	dc.l	line_219-code
	dc.w	$00dc
	dc.l	line_220-code
	dc.w	$00dd
	dc.l	line_221-code
	dc.w	$00de
	dc.l	line_222-code
	dc.w	$00df
	dc.l	line_223-code
	dc.w	$00e0
	dc.l	line_224-code
	dc.w	$00e1
	dc.l	line_225-code
	dc.w	$00e2
	dc.l	line_226-code
	dc.w	$00e3
	dc.l	line_227-code
	dc.w	$00e4
	dc.l	line_228-code
	dc.w	$00e5
	dc.l	line_229-code
	dc.w	$00e6
	dc.l	line_230-code
	dc.w	$00e7
	dc.l	line_231-code
	dc.w	$00e8
	dc.l	line_232-code
	dc.w	$00e9
	dc.l	line_233-code
	dc.w	$00ea
	dc.l	line_233-code
	dc.w	$00eb
	dc.l	line_233-code
	dc.w	$00ec
	dc.l	line_233-code
	dc.w	$00ed
	dc.l	line_233-code
	dc.w	$00ee
	dc.l	line_233-code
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
	dc.l	CHECK01_-code
	dc.w	$00f5
	dc.l	CHECK01_-code
	dc.w	$00f6
	dc.l	line_246-code
	dc.w	$00f7
	dc.l	line_247-code
	dc.w	$00f8
	dc.l	line_248-code
	dc.w	$00f9
	dc.l	line_248-code
	dc.w	$00fa
	dc.l	line_248-code
	dc.w	$00fb
	dc.l	line_251-code
	dc.w	$00fc
	dc.l	line_252-code
	dc.w	$00fd
	dc.l	line_253-code
	dc.w	$00fe
	dc.l	line_253-code
	dc.w	$00ff
	dc.l	line_253-code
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
	dc.l	line_261-code
	dc.w	$0107
	dc.l	line_261-code
	dc.w	$0108
	dc.l	line_261-code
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
	dc.l	ZEILE0-code
	dc.w	$0115
	dc.l	ZEILE0-code
	dc.w	$0116
	dc.l	ZEILE0-code
	dc.w	$0117
	dc.l	ZEILE0-code
	dc.w	$0118
	dc.l	line_280-code
	dc.w	$0119
	dc.l	line_281-code
	dc.w	$011a
	dc.l	line_282-code
	dc.w	$011b
	dc.l	line_283-code
	dc.w	$011c
	dc.l	line_284-code
	dc.w	$011d
	dc.l	line_285-code
	dc.w	$011e
	dc.l	line_286-code
	dc.w	$011f
	dc.l	line_287-code
	dc.w	$0120
	dc.l	line_288-code
	dc.w	$0121
	dc.l	line_289-code
	dc.w	$0122
	dc.l	line_290-code
	dc.w	$0123
	dc.l	line_291-code
	dc.w	$0124
	dc.l	line_292-code
	dc.w	$0125
	dc.l	line_293-code
	dc.w	$0126
	dc.l	line_294-code
	dc.w	$0127
	dc.l	line_295-code
	dc.w	$0128
	dc.l	line_296-code
	dc.w	$0129
	dc.l	line_296-code
	dc.w	$012a
	dc.l	line_296-code
	dc.w	$012b
	dc.l	line_296-code
	dc.w	$012c
	dc.l	line_296-code
	dc.w	$012d
	dc.l	line_301-code
	dc.w	$012e
	dc.l	line_302-code
	dc.w	$012f
	dc.l	line_303-code
	dc.w	$0130
	dc.l	line_304-code
	dc.w	$0131
	dc.l	line_304-code
	dc.w	$0132
	dc.l	line_304-code
	dc.w	$0133
	dc.l	line_307-code
	dc.w	$0134
	dc.l	line_308-code
	dc.w	$0135
	dc.l	line_309-code
	dc.w	$0136
	dc.l	line_310-code
	dc.w	$0137
	dc.l	line_311-code
	dc.w	$0138
	dc.l	line_312-code
	dc.w	$0139
	dc.l	line_313-code
	dc.w	$013a
	dc.l	line_314-code
	dc.w	$013b
	dc.l	line_315-code
	dc.w	$013c
	dc.l	line_316-code
	dc.w	$013d
	dc.l	line_317-code
	dc.w	$013e
	dc.l	line_318-code
	dc.w	$013f
	dc.l	line_319-code
	dc.w	$0140
	dc.l	line_320-code
	dc.w	$0141
	dc.l	line_321-code
	dc.w	$0142
	dc.l	line_321-code
	dc.w	$0143
	dc.l	line_323-code
	dc.w	$0144
	dc.l	line_324-code
	dc.w	$0145
	dc.l	line_325-code
	dc.w	$0146
	dc.l	line_325-code
	dc.w	$0147
	dc.l	line_325-code
	dc.w	$0148
	dc.l	line_325-code
	dc.w	$0149
	dc.l	line_329-code
	dc.w	$014a
	dc.l	line_330-code
	dc.w	$014b
	dc.l	line_331-code
	dc.w	$014c
	dc.l	line_332-code
	dc.w	$014d
	dc.l	line_333-code
	dc.w	$014e
	dc.l	line_334-code
	dc.w	$014f
	dc.l	line_335-code
	dc.w	$0150
	dc.l	line_335-code
	dc.w	$0151
	dc.l	line_337-code
	dc.w	$0152
	dc.l	line_338-code
	dc.w	$0153
	dc.l	line_339-code
	dc.w	$0154
	dc.l	line_340-code
	dc.w	$0155
	dc.l	line_341-code
	dc.w	$0156
	dc.l	line_342-code
	dc.w	$0157
	dc.l	ENDE-code
	dc.w	$0158
	dc.l	line_344-code
	dc.w	$0159
	dc.l	line_345-code
	dc.w	$015a
	dc.l	line_346-code
	dc.w	$015b
	dc.l	line_347-code
	dc.w	$015c
	dc.l	line_348-code
	dc.w	$015d
	dc.l	line_349-code
	dc.w	$015e
	dc.l	HILFE-code
	dc.w	$015f
	dc.l	line_351-code
	dc.w	$0160
	dc.l	line_351-code
	dc.w	$0161
	dc.l	line_351-code
	dc.w	$0162
	dc.l	line_354-code
	dc.w	$0163
	dc.l	line_355-code
	dc.w	$0164
	dc.l	line_356-code
	dc.w	$0165
	dc.l	line_357-code
	dc.w	$0166
	dc.l	line_358-code
	dc.w	$0167
	dc.l	line_359-code
	dc.w	$0168
	dc.l	line_359-code
	dc.w	$0169
	dc.l	line_361-code
	dc.w	$016a
	dc.l	line_362-code
	dc.w	$016b
	dc.l	line_363-code
	dc.w	$016c
	dc.l	line_364-code
	dc.w	$016d
	dc.l	line_365-code
	dc.w	$016e
	dc.l	line_366-code
	dc.w	$016f
	dc.l	line_366-code
	dc.w	$0170
	dc.l	line_368-code
	dc.w	$0171
	dc.l	line_369-code
	dc.w	$0172
	dc.l	line_370-code
	dc.w	$0173
	dc.l	line_370-code
	dc.w	$0174
	dc.l	line_372-code
	dc.w	$0175
	dc.l	line_373-code
	dc.w	$0176
	dc.l	CHK_NUL-code
	dc.w	$0177
	dc.l	CHK_NUL-code
	dc.w	$0178
	dc.l	CHK_NUL-code
	dc.w	$0179
	dc.l	line_377-code
	dc.w	$017a
	dc.l	line_378-code
	dc.w	$017b
	dc.l	line_379-code
	dc.w	$017c
	dc.l	line_380-code
	dc.w	$017d
	dc.l	line_381-code
	dc.w	$017e
	dc.l	line_382-code
	dc.w	$017f
	dc.l	line_383-code
	dc.w	$0180
	dc.l	line_384-code
	dc.w	$0181
	dc.l	line_385-code
	dc.w	$0182
	dc.l	line_386-code
	dc.w	$0183
	dc.l	line_387-code
	dc.w	$0184
	dc.l	line_388-code
	dc.w	$0185
	dc.l	line_389-code
	dc.w	$0186
	dc.l	line_390-code
	dc.w	$0187
	dc.l	line_391-code
	dc.w	$0188
	dc.l	line_392-code
	dc.w	$0189
	dc.l	line_393-code
	dc.w	$018a
	dc.l	line_394-code
	dc.w	$018b
	dc.l	line_394-code
	dc.w	$018c
	dc.l	line_394-code
	dc.w	$018d
	dc.l	line_394-code
	dc.w	$018e
	dc.l	line_398-code
	dc.w	$018f
	dc.l	line_399-code
	dc.w	$0190
	dc.l	line_399-code
	dc.w	$0191
	dc.l	line_401-code
	dc.w	$0192
	dc.l	line_402-code
	dc.w	$0193
	dc.l	line_403-code
	dc.w	$0194
	dc.l	line_403-code
	dc.w	$0195
	dc.l	line_405-code
	dc.w	$0196
	dc.l	line_406-code
	dc.w	$0197
	dc.l	line_406-code
	dc.w	$0198
	dc.l	line_406-code
	dc.w	$0199
	dc.l	line_409-code
	dc.w	$019a
	dc.l	line_410-code
	dc.w	$019b
	dc.l	line_411-code
	dc.w	$019c
	dc.l	line_412-code
	dc.w	$019d
	dc.l	line_413-code
	dc.w	$019e
	dc.l	line_414-code
	dc.w	$019f
	dc.l	line_414-code
	dc.w	$01a0
	dc.l	line_416-code
	dc.w	$01a1
	dc.l	line_417-code
	dc.w	$01a2
	dc.l	line_418-code
	dc.w	$01a3
	dc.l	line_419-code
	dc.w	$01a4
	dc.l	line_420-code
	dc.w	$01a5
	dc.l	line_421-code
	dc.w	$01a6
	dc.l	line_422-code
	dc.w	$01a7
	dc.l	line_423-code
	dc.w	$01a8
	dc.l	line_424-code
	dc.w	$01a9
	dc.l	line_424-code
	dc.w	$01aa
	dc.l	line_426-code
	dc.w	$01ab
	dc.l	line_427-code
	dc.w	$01ac
	dc.l	line_428-code
	dc.w	$01ad
	dc.l	line_429-code
	dc.w	$01ae
	dc.l	line_430-code
	dc.w	$01af
	dc.l	line_430-code
	dc.w	$01b0
	dc.l	line_432-code
	dc.w	$01b1
	dc.l	line_433-code
	dc.w	$01b2
	dc.l	line_434-code
	dc.w	$01b3
	dc.l	line_435-code
	dc.w	$01b4
	dc.l	line_436-code
	dc.w	$01b5
	dc.l	line_437-code
	dc.w	$01b6
	dc.l	line_438-code
	dc.w	$01b7
	dc.l	line_438-code
	dc.w	$01b8
	dc.l	line_440-code
	dc.w	$01b9
	dc.l	line_441-code
	dc.w	$01ba
	dc.l	line_441-code
	dc.w	$01bb
	dc.l	line_443-code
	dc.w	$01bc
	dc.l	line_444-code
	dc.w	$01bd
	dc.l	line_445-code
	dc.w	$01be
	dc.l	line_446-code
	dc.w	$01bf
	dc.l	line_447-code
	dc.w	$01c0
	dc.l	line_448-code
	dc.w	$01c1
	dc.l	line_449-code
	dc.w	$01c2
	dc.l	line_450-code
	dc.w	$01c3
	dc.l	line_451-code
	dc.w	$01c4
	dc.l	line_452-code
	dc.w	$01c5
	dc.l	line_453-code
	dc.w	$01c6
	dc.l	line_454-code
	dc.w	$01c7
	dc.l	line_455-code
	dc.w	$01c8
	dc.l	line_455-code
	dc.w	$01c9
	dc.l	line_457-code
	dc.w	$01ca
	dc.l	line_458-code
	dc.w	$01cb
	dc.l	line_459-code
	dc.w	$01cc
	dc.l	line_460-code
	dc.w	$01cd
	dc.l	line_461-code
	dc.w	$01ce
	dc.l	line_462-code
	dc.w	$01cf
	dc.l	line_463-code
	dc.w	$01d0
	dc.l	line_463-code
	dc.w	$01d1
	dc.l	line_465-code
	dc.w	$01d2
	dc.l	line_466-code
	dc.w	$01d3
	dc.l	line_467-code
	dc.w	$01d4
	dc.l	line_467-code
	dc.w	$01d5
	dc.l	line_469-code
	dc.w	$01d6
	dc.l	line_470-code
	dc.w	$01d7
	dc.l	line_471-code
	dc.w	$01d8
	dc.l	line_472-code
	dc.w	$01d9
	dc.l	line_473-code
	dc.w	$01da
	dc.l	line_473-code
	dc.w	$01db
	dc.l	line_475-code
	dc.w	$01dc
	dc.l	line_476-code
	dc.w	$01dd
	dc.l	line_477-code
	dc.w	$01de
	dc.l	line_477-code
	dc.w	$01df
	dc.l	line_479-code
	dc.w	$01e0
	dc.l	line_479-code
	dc.w	$01e1
	dc.l	line_481-code
	dc.w	$01e2
	dc.l	line_482-code
	dc.w	$01e3
	dc.l	line_483-code
	dc.w	$01e4
	dc.l	line_484-code
	dc.w	$01e5
	dc.l	line_484-code
	dc.w	$01e6
	dc.l	line_486-code
	dc.w	$01e7
	dc.l	line_487-code
	dc.w	$01e8
	dc.l	line_487-code
	dc.w	$01e9
	dc.l	line_489-code
	dc.w	$01ea
	dc.l	line_490-code
	dc.w	$01eb
	dc.l	line_491-code
	dc.w	$01ec
	dc.l	line_492-code
	dc.w	$01ed
	dc.l	line_493-code
	dc.w	$01ee
	dc.l	line_494-code
	dc.w	$01ef
	dc.l	line_495-code
	dc.w	$01f0
	dc.l	line_496-code
	dc.w	$01f1
	dc.l	line_497-code
	dc.w	$01f2
	dc.l	line_498-code
	dc.w	$01f3
	dc.l	line_499-code
	dc.w	$01f4
	dc.l	line_500-code
	dc.w	$01f5
	dc.l	line_500-code
	dc.w	$01f6
	dc.l	line_502-code
	dc.w	$01f7
	dc.l	line_503-code
	dc.w	$01f8
	dc.l	line_504-code
	dc.w	$01f9
	dc.l	line_505-code
	dc.w	$01fa
	dc.l	line_506-code
	dc.w	$01fb
	dc.l	line_507-code
	dc.w	$01fc
	dc.l	line_508-code
	dc.w	$01fd
	dc.l	line_509-code
	dc.w	$01fe
	dc.l	line_509-code
	dc.w	$01ff
	dc.l	line_509-code
	dc.w	$0200
	dc.l	line_512-code
	dc.w	$0201
	dc.l	line_513-code
	dc.w	$0202
	dc.l	line_514-code
	dc.w	$0203
	dc.l	line_515-code
	dc.w	$0204
	dc.l	line_516-code
	dc.w	$0205
	dc.l	line_517-code
	dc.w	$0206
	dc.l	line_518-code
	dc.w	$0207
	dc.l	line_519-code
	dc.w	$0208
	dc.l	line_520-code
	dc.w	$0209
	dc.l	line_521-code
	dc.w	$020a
	dc.l	line_522-code
	dc.w	$020b
	dc.l	line_523-code
	dc.w	$020c
	dc.l	line_523-code
	dc.w	$020d
	dc.l	line_525-code
	dc.w	$020e
	dc.l	line_526-code
	dc.w	$020f
	dc.l	line_527-code
	dc.w	$0210
	dc.l	line_528-code
	dc.w	$0211
	dc.l	line_529-code
	dc.w	$0212
	dc.l	line_530-code
	dc.w	$0213
	dc.l	line_531-code
	dc.w	$0214
	dc.l	line_532-code
	dc.w	$0215
	dc.l	line_532-code
	dc.w	$0216
	dc.l	line_534-code
	dc.w	$0217
	dc.l	line_535-code
	dc.w	$0218
	dc.l	line_536-code
	dc.w	$0219
	dc.l	line_537-code
	dc.w	$021a
	dc.l	line_538-code
	dc.w	$021b
	dc.l	line_539-code
	dc.w	$021c
	dc.l	line_540-code
	dc.w	$021d
	dc.l	line_541-code
	dc.w	$021e
	dc.l	line_541-code
	dc.w	$021f
	dc.l	line_543-code
	dc.w	$0220
	dc.l	line_544-code
	dc.w	$0221
	dc.l	line_545-code
	dc.w	$0222
	dc.l	line_546-code
	dc.w	$0223
	dc.l	line_547-code
	dc.w	$0224
	dc.l	line_548-code
	dc.w	$0225
	dc.l	line_549-code
	dc.w	$0226
	dc.l	line_550-code
	dc.w	$0227
	dc.l	line_550-code
	dc.w	$0228
	dc.l	line_552-code
	dc.w	$0229
	dc.l	line_553-code
	dc.w	$022a
	dc.l	line_554-code
	dc.w	$022b
	dc.l	line_555-code
	dc.w	$022c
	dc.l	line_556-code
	dc.w	$022d
	dc.l	line_557-code
	dc.w	$022e
	dc.l	line_558-code
	dc.w	$022f
	dc.l	line_559-code
	dc.w	$0230
	dc.l	line_559-code
	dc.w	$0231
	dc.l	line_561-code
	dc.w	$0232
	dc.l	line_562-code
	dc.w	$0233
	dc.l	line_563-code
	dc.w	$0234
	dc.l	line_564-code
	dc.w	$0235
	dc.l	line_565-code
	dc.w	$0236
	dc.l	line_566-code
	dc.w	$0237
	dc.l	line_567-code
	dc.w	$0238
	dc.l	line_567-code
	dc.w	$0239
	dc.l	line_569-code
	dc.w	$023a
	dc.l	line_570-code
	dc.w	$023b
	dc.l	line_571-code
	dc.w	$023c
	dc.l	line_571-code
	dc.w	$023d
	dc.l	line_571-code
	dc.w	$023e
	dc.l	line_571-code
	dc.w	$023f
	dc.l	line_571-code
	dc.w	$0240
	dc.l	line_571-code
	dc.w	$0241
	dc.l	line_577-code
	dc.w	$0242
	dc.l	line_577-code
	dc.w	$0243
	dc.l	line_579-code
	dc.w	$0244
	dc.l	line_580-code
	dc.w	$0245
	dc.l	EXNEXT-code
	dc.w	$0246
	dc.l	EXNEXT-code
	dc.w	$0247
	dc.l	EXNEXT-code
	dc.w	$0248
	dc.l	EXNEXT-code
	dc.w	$0249
	dc.l	EXNEXT-code
	dc.w	$024a
	dc.l	EXNEXT-code
	dc.w	$024b
	dc.l	EXNEXT-code
	dc.w	$024c
	dc.l	EXNEXT-code
	dc.w	$024d
	dc.l	EXNEXT-code
	dc.w	$024e
	dc.l	line_590-code
	dc.w	$024f
	dc.l	line_591-code
	dc.w	$0250
	dc.l	line_591-code
	dc.w	$0251
	dc.l	line_593-code
	dc.w	$0252
	dc.l	line_594-code
	dc.w	$0253
	dc.l	line_595-code
	dc.w	$0254
	dc.l	line_596-code
	dc.w	$0255
	dc.l	line_597-code
	dc.w	$0256
	dc.l	line_598-code
	dc.w	$0257
	dc.l	line_598-code
	dc.w	$0258
	dc.l	line_600-code
	dc.w	$0259
	dc.l	line_601-code
	dc.w	$025a
	dc.l	line_602-code
	dc.w	$025b
	dc.l	line_603-code
	dc.w	$025c
	dc.l	line_604-code
	dc.w	$025d
	dc.l	line_605-code
	dc.w	$025e
	dc.l	line_606-code
	dc.w	$025f
	dc.l	line_607-code
	dc.w	$0260
	dc.l	line_608-code
	dc.w	$0261
	dc.l	line_609-code
	dc.w	$0262
	dc.l	line_610-code
	dc.w	$0263
	dc.l	line_611-code
	dc.w	$0264
	dc.l	line_611-code
	dc.w	$0265
	dc.l	line_613-code
	dc.w	$0266
	dc.l	line_614-code
	dc.w	$0267
	dc.l	line_615-code
	dc.w	$0268
	dc.l	line_615-code
	dc.w	$0269
	dc.l	line_617-code
	dc.w	$026a
	dc.l	line_618-code
	dc.w	$026b
	dc.l	line_619-code
	dc.w	$026c
	dc.l	line_620-code
	dc.w	$026d
	dc.l	line_621-code
	dc.w	$026e
	dc.l	line_622-code
	dc.w	$026f
	dc.l	line_623-code
	dc.w	$0270
	dc.l	line_624-code
	dc.w	$0271
	dc.l	line_625-code
	dc.w	$0272
	dc.l	line_626-code
	dc.w	$0273
	dc.l	line_627-code
	dc.w	$0274
	dc.l	line_628-code
	dc.w	$0275
	dc.l	line_629-code
	dc.w	$0276
	dc.l	line_630-code
	dc.w	$0277
	dc.l	line_631-code
	dc.w	$0278
	dc.l	line_631-code
	dc.w	$0279
	dc.l	line_633-code
	dc.w	$027a
	dc.l	line_634-code
	dc.w	$027b
	dc.l	line_635-code
	dc.w	$027c
	dc.l	line_636-code
	dc.w	$027d
	dc.l	line_637-code
	dc.w	$027e
	dc.l	line_638-code
	dc.w	$027f
	dc.l	line_639-code
	dc.w	$0280
	dc.l	line_640-code
	dc.w	$0281
	dc.l	line_640-code
	dc.w	$0282
	dc.l	line_640-code
	dc.w	$0283
	dc.l	line_643-code
	dc.w	$0284
	dc.l	line_644-code
	dc.w	$0285
	dc.l	line_645-code
	dc.w	$0286
	dc.l	line_646-code
	dc.w	$0287
	dc.l	line_647-code
	dc.w	$0288
	dc.l	line_647-code
	dc.w	$0289
	dc.l	PROCIN-code
	dc.w	$028a
	dc.l	PROCIN-code
	dc.w	$028b
	dc.l	line_651-code
	dc.w	$028c
	dc.l	line_652-code
	dc.w	$028d
	dc.l	line_653-code
	dc.w	$028e
	dc.l	line_654-code
	dc.w	$028f
	dc.l	line_654-code
	dc.w	$0290
	dc.l	line_656-code
	dc.w	$0291
	dc.l	line_657-code
	dc.w	$0292
	dc.l	line_658-code
	dc.w	$0293
	dc.l	line_659-code
	dc.w	$0294
	dc.l	line_660-code
	dc.w	$0295
	dc.l	line_661-code
	dc.w	$0296
	dc.l	line_662-code
	dc.w	$0297
	dc.l	line_663-code
	dc.w	$0298
	dc.l	line_664-code
	dc.w	$0299
	dc.l	line_665-code
	dc.w	$029a
	dc.l	line_666-code
	dc.w	$029b
	dc.l	line_667-code
	dc.w	$029c
	dc.l	line_668-code
	dc.w	$029d
	dc.l	line_668-code
	dc.w	$029e
	dc.l	line_670-code
	dc.w	$029f
	dc.l	line_671-code
	dc.w	$02a0
	dc.l	line_672-code
	dc.w	$02a1
	dc.l	line_672-code
	dc.w	$02a2
	dc.l	line_674-code
	dc.w	$02a3
	dc.l	line_674-code
	dc.w	$02a4
	dc.l	line_676-code
	dc.w	$02a5
	dc.l	line_677-code
	dc.w	$02a6
	dc.l	line_678-code
	dc.w	$02a7
	dc.l	line_679-code
	dc.w	$02a8
	dc.l	line_680-code
	dc.w	$02a9
	dc.l	line_681-code
	dc.w	$02aa
	dc.l	line_682-code
	dc.w	$02ab
	dc.l	line_683-code
	dc.w	$02ac
	dc.l	line_684-code
	dc.w	$02ad
	dc.l	line_685-code
	dc.w	$02ae
	dc.l	line_686-code
	dc.w	$02af
	dc.l	line_687-code
	dc.w	$02b0
	dc.l	line_688-code
	dc.w	$02b1
	dc.l	line_688-code
	dc.w	$02b2
	dc.l	line_688-code
	dc.w	$02b3
	dc.l	line_691-code
	dc.w	$02b4
	dc.l	line_692-code
	dc.w	$02b5
	dc.l	line_693-code
	dc.w	$02b6
	dc.l	line_694-code
	dc.w	$02b7
	dc.l	line_695-code
	dc.w	$02b8
	dc.l	line_696-code
	dc.w	$02b9
	dc.l	line_697-code
	dc.w	$02ba
	dc.l	line_698-code
	dc.w	$02bb
	dc.l	line_699-code
	dc.w	$02bc
	dc.l	line_700-code
	dc.w	$02bd
	dc.l	line_701-code
	dc.w	$02be
	dc.l	line_702-code
	dc.w	$02bf
	dc.l	line_703-code
	dc.w	$02c0
	dc.l	line_704-code
	dc.w	$02c1
	dc.l	line_705-code
	dc.w	$02c2
	dc.l	line_706-code
	dc.w	$02c3
	dc.l	line_707-code
	dc.w	$02c4
	dc.l	line_708-code
	dc.w	$02c5
	dc.l	line_709-code
	dc.w	$02c6
	dc.l	line_710-code
	dc.w	$02c7
	dc.l	line_711-code
	dc.w	$02c8
	dc.l	line_711-code
	dc.w	$02c9
	dc.l	line_713-code
	dc.w	$02ca
	dc.l	line_713-code
	dc.w	$02cb
	dc.l	line_715-code
	dc.w	$02cc
	dc.l	line_716-code
	dc.w	$02cd
	dc.l	line_717-code
	dc.w	$02ce
	dc.l	line_717-code
	dc.w	$02cf
	dc.l	line_719-code
	dc.w	$02d0
	dc.l	line_720-code
	dc.w	$02d1
	dc.l	line_720-code
	dc.w	$02d2
	dc.l	line_722-code
	dc.w	$02d3
	dc.l	line_723-code
	dc.w	$02d4
	dc.l	line_724-code
	dc.w	$02d5
	dc.l	line_725-code
	dc.w	$02d6
	dc.l	line_726-code
	dc.w	$02d7
	dc.l	line_726-code
	dc.w	$02d8
	dc.l	line_726-code
	dc.w	$02d9
	dc.l	line_729-code
	dc.w	$02da
	dc.l	line_730-code
	dc.w	$02db
	dc.l	line_731-code
	dc.w	$02dc
	dc.l	line_732-code
	dc.w	$02dd
	dc.l	line_733-code
	dc.w	$02de
	dc.l	line_734-code
	dc.w	$02df
	dc.l	line_735-code
	dc.w	$02e0
	dc.l	line_736-code
	dc.w	$02e1
	dc.l	line_737-code
	dc.w	$02e2
	dc.l	line_738-code
	dc.w	$02e3
	dc.l	line_739-code
	dc.w	$02e4
	dc.l	line_740-code
	dc.w	$02e5
	dc.l	line_741-code
	dc.w	$02e6
	dc.l	line_742-code
	dc.w	$02e7
	dc.l	line_743-code
	dc.w	$02e8
	dc.l	line_744-code
	dc.w	$02e9
	dc.l	line_744-code
	dc.w	$02ea
	dc.l	line_746-code
	dc.w	$02eb
	dc.l	line_747-code
	dc.w	$02ec
	dc.l	line_748-code
	dc.w	$02ed
	dc.l	line_749-code
	dc.w	$02ee
	dc.l	line_750-code
	dc.w	$02ef
	dc.l	line_751-code
	dc.w	$02f0
	dc.l	line_752-code
	dc.w	$02f1
	dc.l	line_753-code
	dc.w	$02f2
	dc.l	line_753-code
	dc.w	$02f3
	dc.l	line_755-code
	dc.w	$02f4
	dc.l	line_756-code
	dc.w	$02f5
	dc.l	line_757-code
	dc.w	$02f6
	dc.l	line_757-code
	dc.w	$02f7
	dc.l	line_757-code
	dc.w	$02f8
	dc.l	line_760-code
	dc.w	$02f9
	dc.l	line_761-code
	dc.w	$02fa
	dc.l	line_761-code
	dc.w	$02fb
	dc.l	line_763-code
	dc.w	$02fc
	dc.l	line_764-code
	dc.w	$02fd
	dc.l	line_764-code
	dc.w	$02fe
	dc.l	line_766-code
	dc.w	$02ff
	dc.l	line_767-code
	dc.w	$0300
	dc.l	line_768-code
	dc.w	$0301
	dc.l	line_769-code
	dc.w	$0302
	dc.l	line_770-code
	dc.w	$0303
	dc.l	line_771-code
	dc.w	$0304
	dc.l	line_771-code
	dc.w	$0305
	dc.l	line_773-code
	dc.w	$0306
	dc.l	line_773-code
	dc.w	$0307
	dc.l	line_775-code
	dc.w	$0308
	dc.l	line_776-code
	dc.w	$0309
	dc.l	line_777-code
	dc.w	$030a
	dc.l	line_778-code
	dc.w	$030b
	dc.l	line_779-code
	dc.w	$030c
	dc.l	line_780-code
	dc.w	$030d
	dc.l	line_781-code
	dc.w	$030e
	dc.l	line_782-code
	dc.w	$030f
	dc.l	line_782-code
	dc.w	$0310
	dc.l	line_782-code
	dc.w	$0311
	dc.l	line_785-code
	dc.w	$0312
	dc.l	line_785-code
	dc.w	$0313
	dc.l	line_785-code
	dc.w	$0314
	dc.l	line_788-code
	dc.w	$0315
	dc.l	line_789-code
	dc.w	$0316
	dc.l	line_790-code
	dc.w	$0317
	dc.l	line_791-code
	dc.w	$0318
	dc.l	line_792-code
	dc.w	$0319
	dc.l	line_793-code
	dc.w	$031a
	dc.l	line_794-code
	dc.w	$031b
	dc.l	line_794-code
	dc.w	$031c
	dc.l	line_796-code
	dc.w	$031d
	dc.l	line_797-code
	dc.w	$031e
	dc.l	line_798-code
	dc.w	$031f
	dc.l	line_798-code
	dc.w	$0320
	dc.l	line_800-code
	dc.w	$0321
	dc.l	line_800-code
	dc.w	$0322
	dc.l	line_800-code
	dc.w	$0323
	dc.l	line_800-code
	dc.w	$0324
	dc.l	line_800-code
	dc.w	$0325
	dc.l	line_800-code
	dc.w	$0326
	dc.l	line_800-code
	dc.w	$0327
	dc.l	line_800-code
	dc.w	$0328
	dc.l	line_800-code
	dc.w	$0329
	dc.l	line_800-code
	dc.w	$032a
	dc.l	line_810-code
	dc.w	$032b
	dc.l	line_811-code
	dc.w	$032c
	dc.l	line_812-code
	dc.w	$032d
	dc.l	line_812-code
	dc.w	$032e
	dc.l	line_814-code
	dc.w	$032f
	dc.l	line_815-code
	dc.w	$0330
	dc.l	line_816-code
	dc.w	$0331
	dc.l	line_817-code
	dc.w	$0332
	dc.l	line_818-code
	dc.w	$0333
	dc.l	line_819-code
	dc.w	$0334
	dc.l	line_820-code
	dc.w	$0335
	dc.l	line_821-code
	dc.w	$0336
	dc.l	line_822-code
	dc.w	$0337
	dc.l	line_823-code
	dc.w	$0338
	dc.l	line_824-code
	dc.w	$0339
	dc.l	line_825-code
	dc.w	$033a
	dc.l	line_826-code
	dc.w	$033b
	dc.l	line_827-code
	dc.w	$033c
	dc.l	line_828-code
	dc.w	$033d
	dc.l	line_829-code
	dc.w	$033e
	dc.l	line_830-code
	dc.w	$033f
	dc.l	line_831-code
	dc.w	$0340
	dc.l	line_832-code
	dc.w	$0341
	dc.l	line_833-code
	dc.w	$0342
	dc.l	line_834-code
	dc.w	$0343
	dc.l	line_835-code
	dc.w	$0344
	dc.l	line_836-code
	dc.w	$0345
	dc.l	line_837-code
	dc.w	$0346
	dc.l	line_838-code
	dc.w	$0347
	dc.l	line_839-code
	dc.w	$0348
	dc.l	line_840-code
	dc.w	$0349
	dc.l	line_841-code
	dc.w	$034a
	dc.l	line_841-code
	dc.w	$034b
	dc.l	line_843-code
	dc.w	$034c
	dc.l	line_844-code
	dc.w	$034d
	dc.l	line_845-code
	dc.w	$034e
	dc.l	line_846-code
	dc.w	$034f
	dc.l	line_847-code
	dc.w	$0350
	dc.l	line_848-code
	dc.w	$0351
	dc.l	line_849-code
	dc.w	$0352
	dc.l	line_850-code
	dc.w	$0353
	dc.l	line_851-code
	dc.w	$0354
	dc.l	line_852-code
	dc.w	$0355
	dc.l	line_853-code
	dc.w	$0356
	dc.l	line_854-code
	dc.w	$0357
	dc.l	line_855-code
	dc.w	$0358
	dc.l	line_856-code
	dc.w	$0359
	dc.l	line_857-code
	dc.w	$035a
	dc.l	line_858-code
	dc.w	$035b
	dc.l	line_859-code
	dc.w	$035c
	dc.l	line_859-code
	dc.w	$035d
	dc.l	line_861-code
	dc.w	$035e
	dc.l	line_862-code
	dc.w	$035f
	dc.l	line_863-code
	dc.w	$0360
	dc.l	line_864-code
	dc.w	$0361
	dc.l	line_865-code
	dc.w	$0362
	dc.l	line_866-code
	dc.w	$0363
	dc.l	line_867-code
	dc.w	$0364
	dc.l	line_868-code
	dc.w	$0365
	dc.l	line_869-code
	dc.w	$0366
	dc.l	line_869-code
	dc.w	$0367
	dc.l	line_871-code
	dc.w	$0368
	dc.l	line_872-code
	dc.w	$0369
	dc.l	line_873-code
	dc.w	$036a
	dc.l	line_874-code
	dc.w	$036b
	dc.l	line_875-code
	dc.w	$036c
	dc.l	line_876-code
	dc.w	$036d
	dc.l	line_876-code
	dc.w	$036e
	dc.l	line_878-code
	dc.w	$036f
	dc.l	line_878-code
	dc.w	$0370
	dc.l	line_880-code
	dc.w	$0371
	dc.l	line_881-code
	dc.w	$0372
	dc.l	line_882-code
	dc.w	$0373
	dc.l	line_883-code
	dc.w	$0374
	dc.l	line_884-code
	dc.w	$0375
	dc.l	line_885-code
	dc.w	$0376
	dc.l	line_886-code
	dc.w	$0377
	dc.l	line_887-code
	dc.w	$0378
	dc.l	line_887-code
	dc.w	$0379
	dc.l	line_889-code
	dc.w	$037a
	dc.l	line_890-code
	dc.w	$037b
	dc.l	line_891-code
	dc.w	$037c
	dc.l	line_891-code
	dc.w	$037d
	dc.l	line_893-code
	dc.w	$037e
	dc.l	line_894-code
	dc.w	$037f
	dc.l	line_894-code
	dc.w	$0380
	dc.l	line_894-code
	dc.w	$0381
	dc.l	line_894-code
	dc.w	$0382
	dc.l	line_894-code
	dc.w	$0383
	dc.l	line_894-code
	dc.w	$0384
	dc.l	line_894-code
	dc.w	$0385
	dc.l	line_894-code
	dc.w	$0386
	dc.l	line_894-code
	dc.w	$0387
	dc.l	line_894-code
	dc.w	$0388
	dc.l	line_894-code
	dc.w	$0389
	dc.l	line_894-code
	dc.w	$038a
	dc.l	line_894-code
	dc.w	$038b
	dc.l	line_907-code
	dc.w	$038c
	dc.l	line_908-code
	dc.w	$038d
	dc.l	line_909-code
	dc.w	$038e
	dc.l	line_910-code
	dc.w	$038f
	dc.l	line_911-code
	dc.w	$0390
	dc.l	line_911-code
	dc.w	$0391
	dc.l	line_913-code
	dc.w	$0392
	dc.l	line_914-code
	dc.w	$0393
	dc.l	line_915-code
	dc.w	$0394
	dc.l	line_916-code
	dc.w	$0395
	dc.l	line_917-code
	dc.w	$0396
	dc.l	line_918-code
	dc.w	$0397
	dc.l	line_919-code
	dc.w	$0398
	dc.l	line_920-code
	dc.w	$0399
	dc.l	line_921-code
	dc.w	$039a
	dc.l	line_922-code
	dc.w	$039b
	dc.l	line_923-code
	dc.w	$039c
	dc.l	line_924-code
	dc.w	$039d
	dc.l	line_925-code
	dc.w	$039e
	dc.l	line_926-code
	dc.w	$039f
	dc.l	line_927-code
	dc.w	$03a0
	dc.l	line_928-code
	dc.w	$03a1
	dc.l	line_929-code
	dc.w	$03a2
	dc.l	line_930-code
	dc.w	$03a3
	dc.l	line_931-code
	dc.w	$03a4
	dc.l	line_932-code
	dc.w	$03a5
	dc.l	line_933-code
	dc.w	$03a6
	dc.l	line_934-code
	dc.w	$03a7
	dc.l	line_935-code
	dc.w	$03a8
	dc.l	line_936-code
	dc.w	$03a9
	dc.l	line_937-code
	dc.w	$03aa
	dc.l	line_938-code
	dc.w	$03ab
	dc.l	line_939-code
	dc.w	$03ac
	dc.l	line_940-code
	dc.w	$03ad
	dc.l	line_941-code
	dc.w	$03ae
	dc.l	line_942-code
	dc.w	$03af
	dc.l	line_943-code
	dc.w	$03b0
	dc.l	line_944-code
	dc.w	$03b1
	dc.l	line_945-code
	dc.w	$03b2
	dc.l	line_946-code
	dc.w	$03b3
	dc.l	line_947-code
	dc.w	$03b4
	dc.l	line_948-code
	dc.w	$03b5
	dc.l	line_948-code
	dc.w	$03b6
	dc.l	line_950-code
	dc.w	$03b7
	dc.l	line_951-code
	dc.w	$03b8
	dc.l	line_952-code
	dc.w	$03b9
	dc.l	line_953-code
	dc.w	$03ba
	dc.l	line_953-code
	dc.w	$03bb
	dc.l	line_953-code
	dc.w	$03bc
	dc.l	line_956-code
	dc.w	$03bd
	dc.l	line_957-code
	dc.w	$03be
	dc.l	line_958-code
	dc.w	$03bf
	dc.l	line_959-code
	dc.w	$03c0
	dc.l	line_960-code
	dc.w	$03c1
	dc.l	line_961-code
	dc.w	$03c2
	dc.l	line_962-code
	dc.w	$03c3
	dc.l	line_963-code
	dc.w	$03c4
	dc.l	line_964-code
	dc.w	$03c5
	dc.l	line_965-code
	dc.w	$03c6
	dc.l	line_966-code
	dc.w	$03c7
	dc.l	line_967-code
	dc.w	$03c8
	dc.l	line_968-code
	dc.w	$03c9
	dc.l	line_969-code
	dc.w	$03ca
	dc.l	line_970-code
	dc.w	$03cb
	dc.l	line_971-code
	dc.w	$03cc
	dc.l	line_972-code
	dc.w	$03cd
	dc.l	line_973-code
	dc.w	$03ce
	dc.l	line_973-code
	dc.w	$03cf
	dc.l	line_975-code
	dc.w	$03d0
	dc.l	line_976-code
	dc.w	$03d1
	dc.l	line_977-code
	dc.w	$03d2
	dc.l	line_978-code
	dc.w	$03d3
	dc.l	line_979-code
	dc.w	$03d4
	dc.l	line_980-code
	dc.w	$03d5
	dc.l	line_981-code
	dc.w	$03d6
	dc.l	line_982-code
	dc.w	$03d7
	dc.l	line_983-code
	dc.w	$03d8
	dc.l	line_984-code
	dc.w	$03d9
	dc.l	line_985-code
	dc.w	$03da
	dc.l	line_985-code
	dc.w	$03db
	dc.l	line_987-code
	dc.w	$03dc
	dc.l	line_987-code
	dc.w	$03dd
	dc.l	line_989-code
	dc.w	$03de
	dc.l	line_990-code
	dc.w	$03df
	dc.l	line_991-code
	dc.w	$03e0
	dc.l	line_992-code
	dc.w	$03e1
	dc.l	line_993-code
	dc.w	$03e2
	dc.l	line_994-code
	dc.w	$03e3
	dc.l	line_995-code
	dc.w	$03e4
	dc.l	line_996-code
	dc.w	$03e5
	dc.l	line_997-code
	dc.w	$03e6
	dc.l	line_997-code
	dc.w	$03e7
	dc.l	line_999-code
	dc.w	$03e8
	dc.l	line_999-code
	dc.w	$03e9
	dc.l	line_1001-code
	dc.w	$03ea
	dc.l	line_1002-code
	dc.w	$03eb
	dc.l	line_1003-code
	dc.w	$03ec
	dc.l	line_1004-code
	dc.w	$03ed
	dc.l	line_1005-code
	dc.w	$03ee
	dc.l	line_1006-code
	dc.w	$03ef
	dc.l	line_1007-code
	dc.w	$03f0
	dc.l	line_1008-code
	dc.w	$03f1
	dc.l	line_1009-code
	dc.w	$03f2
	dc.l	line_1009-code
	dc.w	$03f3
	dc.l	line_1011-code
	dc.w	$03f4
	dc.l	line_1011-code
	dc.w	$03f5
	dc.l	line_1011-code
	dc.w	$03f6
	dc.l	line_1014-code
	dc.w	$03f7
	dc.l	line_1015-code
	dc.w	$03f8
	dc.l	line_1016-code
	dc.w	$03f9
	dc.l	line_1017-code
	dc.w	$03fa
	dc.l	line_1018-code
	dc.w	$03fb
	dc.l	line_1019-code
	dc.w	$03fc
	dc.l	line_1020-code
	dc.w	$03fd
	dc.l	line_1021-code
	dc.w	$03fe
	dc.l	line_1022-code
	dc.w	$03ff
	dc.l	line_1023-code
	dc.w	$0400
	dc.l	line_1024-code
	dc.w	$0401
	dc.l	line_1024-code
	dc.w	$0402
	dc.l	line_1024-code
	dc.w	$0403
	dc.l	line_1027-code
	dc.w	$0404
	dc.l	line_1028-code
	dc.w	$0405
	dc.l	line_1029-code
	dc.w	$0406
	dc.l	line_1030-code
	dc.w	$0407
	dc.l	line_1031-code
	dc.w	$0408
	dc.l	line_1032-code
	dc.w	$0409
	dc.l	line_1033-code
	dc.w	$040a
	dc.l	line_1034-code
	dc.w	$040b
	dc.l	line_1035-code
	dc.w	$040c
	dc.l	line_1035-code
	dc.w	$040d
	dc.l	line_1035-code
	dc.w	$040e
	dc.l	line_1038-code
	dc.w	$040f
	dc.l	line_1039-code
	dc.w	$0410
	dc.l	line_1039-code
	dc.w	$0411
	dc.l	line_1041-code
	dc.w	$0412
	dc.l	line_1042-code
	dc.w	$0413
	dc.l	line_1043-code
	dc.w	$0414
	dc.l	INC2-code
	dc.w	$0415
	dc.l	INC2-code
	dc.w	$0416
	dc.l	line_1046-code
	dc.w	$0417
	dc.l	line_1046-code
	dc.w	$0418
	dc.l	line_1048-code
	dc.w	$0419
	dc.l	line_1048-code
	dc.w	$041a
	dc.l	PRINTIN-code
	dc.w	$041b
	dc.l	PRINTIN-code
	dc.w	$041c
	dc.l	line_1052-code
	dc.w	$041d
	dc.l	line_1053-code
	dc.w	$041e
	dc.l	line_1054-code
	dc.w	$041f
	dc.l	line_1055-code
	dc.w	$0420
	dc.l	line_1056-code
	dc.w	$0421
	dc.l	line_1057-code
	dc.w	$0422
	dc.l	line_1058-code
	dc.w	$0423
	dc.l	line_1059-code
	dc.w	$0424
	dc.l	line_1060-code
	dc.w	$0425
	dc.l	line_1061-code
	dc.w	$0426
	dc.l	line_1062-code
	dc.w	$0427
	dc.l	line_1063-code
	dc.w	$0428
	dc.l	line_1064-code
	dc.w	$0429
	dc.l	line_1065-code
	dc.w	$042a
	dc.l	line_1066-code
	dc.w	$042b
	dc.l	line_1067-code
	dc.w	$042c
	dc.l	line_1068-code
	dc.w	$042d
	dc.l	line_1069-code
	dc.w	$042e
	dc.l	line_1070-code
	dc.w	$042f
	dc.l	line_1071-code
	dc.w	$0430
	dc.l	line_1072-code
	dc.w	$0431
	dc.l	line_1072-code
	dc.w	$0432
	dc.l	line_1072-code
	dc.w	$0433
	dc.l	line_1075-code
	dc.w	$0434
	dc.l	line_1076-code
	dc.w	$0435
	dc.l	line_1077-code
	dc.w	$0436
	dc.l	ENDPRINT-code
	dc.w	$0437
	dc.l	ENDPRINT-code
	dc.w	$0438
	dc.l	ENDPRINT-code
	dc.w	$0439
	dc.l	ENDPRINT-code
	dc.w	$043a
	dc.l	line_1082-code
	dc.w	$043b
	dc.l	line_1083-code
	dc.w	$043c
	dc.l	line_1084-code
	dc.w	$043d
	dc.l	line_1085-code
	dc.w	$043e
	dc.l	line_1085-code
	dc.w	$043f
	dc.l	line_1087-code
	dc.w	$0440
	dc.l	line_1088-code
	dc.w	$0441
	dc.l	line_1089-code
	dc.w	$0442
	dc.l	line_1090-code
	dc.w	$0443
	dc.l	line_1091-code
	dc.w	$0444
	dc.l	line_1091-code
	dc.w	$0445
	dc.l	line_1093-code
	dc.w	$0446
	dc.l	line_1093-code
	dc.w	$0447
	dc.l	line_1095-code
	dc.w	$0448
	dc.l	line_1096-code
	dc.w	$0449
	dc.l	INPUTIN-code
	dc.w	$044a
	dc.l	INPUTIN-code
	dc.w	$044b
	dc.l	line_1099-code
	dc.w	$044c
	dc.l	line_1100-code
	dc.w	$044d
	dc.l	line_1101-code
	dc.w	$044e
	dc.l	line_1102-code
	dc.w	$044f
	dc.l	line_1103-code
	dc.w	$0450
	dc.l	line_1104-code
	dc.w	$0451
	dc.l	line_1105-code
	dc.w	$0452
	dc.l	line_1106-code
	dc.w	$0453
	dc.l	line_1107-code
	dc.w	$0454
	dc.l	line_1108-code
	dc.w	$0455
	dc.l	line_1109-code
	dc.w	$0456
	dc.l	line_1110-code
	dc.w	$0457
	dc.l	line_1111-code
	dc.w	$0458
	dc.l	line_1112-code
	dc.w	$0459
	dc.l	line_1113-code
	dc.w	$045a
	dc.l	line_1114-code
	dc.w	$045b
	dc.l	line_1115-code
	dc.w	$045c
	dc.l	line_1116-code
	dc.w	$045d
	dc.l	line_1117-code
	dc.w	$045e
	dc.l	line_1118-code
	dc.w	$045f
	dc.l	line_1119-code
	dc.w	$0460
	dc.l	line_1120-code
	dc.w	$0461
	dc.l	line_1121-code
	dc.w	$0462
	dc.l	line_1122-code
	dc.w	$0463
	dc.l	line_1123-code
	dc.w	$0464
	dc.l	line_1123-code
	dc.w	$0465
	dc.l	line_1125-code
	dc.w	$0466
	dc.l	line_1126-code
	dc.w	$0467
	dc.l	line_1127-code
	dc.w	$0468
	dc.l	line_1127-code
	dc.w	$0469
	dc.l	line_1129-code
	dc.w	$046a
	dc.l	line_1130-code
	dc.w	$046b
	dc.l	line_1130-code
	dc.w	$046c
	dc.l	line_1132-code
	dc.w	$046d
	dc.l	line_1133-code
	dc.w	$046e
	dc.l	line_1134-code
	dc.w	$046f
	dc.l	line_1135-code
	dc.w	$0470
	dc.l	line_1136-code
	dc.w	$0471
	dc.l	line_1137-code
	dc.w	$0472
	dc.l	line_1138-code
	dc.w	$0473
	dc.l	line_1139-code
	dc.w	$0474
	dc.l	line_1139-code
	dc.w	$0475
	dc.l	line_1141-code
	dc.w	$0476
	dc.l	line_1141-code
	dc.w	$0477
	dc.l	line_1143-code
	dc.w	$0478
	dc.l	line_1144-code
	dc.w	$0479
	dc.l	line_1145-code
	dc.w	$047a
	dc.l	line_1146-code
	dc.w	$047b
	dc.l	line_1147-code
	dc.w	$047c
	dc.l	line_1148-code
	dc.w	$047d
	dc.l	line_1149-code
	dc.w	$047e
	dc.l	line_1150-code
	dc.w	$047f
	dc.l	line_1150-code
	dc.w	$0480
	dc.l	line_1152-code
	dc.w	$0481
	dc.l	line_1153-code
	dc.w	$0482
	dc.l	line_1154-code
	dc.w	$0483
	dc.l	line_1155-code
	dc.w	$0484
	dc.l	line_1156-code
	dc.w	$0485
	dc.l	line_1156-code
	dc.w	$0486
	dc.l	line_1158-code
	dc.w	$0487
	dc.l	line_1158-code
	dc.w	$0488
	dc.l	line_1160-code
	dc.w	$0489
	dc.l	line_1160-code
	dc.w	$048a
	dc.l	line_1162-code
	dc.w	$048b
	dc.l	line_1163-code
	dc.w	$048c
	dc.l	line_1164-code
	dc.w	$048d
	dc.l	line_1165-code
	dc.w	$048e
	dc.l	line_1166-code
	dc.w	$048f
	dc.l	line_1166-code
	dc.w	$0490
	dc.l	line_1168-code
	dc.w	$0491
	dc.l	line_1169-code
	dc.w	$0492
	dc.l	line_1169-code
	dc.w	$0493
	dc.l	line_1171-code
	dc.w	$0494
	dc.l	line_1171-code
	dc.w	$0495
	dc.l	line_1173-code
	dc.w	$0496
	dc.l	line_1174-code
	dc.w	$0497
	dc.l	line_1175-code
	dc.w	$0498
	dc.l	line_1176-code
	dc.w	$0499
	dc.l	line_1177-code
	dc.w	$049a
	dc.l	line_1178-code
	dc.w	$049b
	dc.l	line_1179-code
	dc.w	$049c
	dc.l	line_1180-code
	dc.w	$049d
	dc.l	line_1181-code
	dc.w	$049e
	dc.l	line_1182-code
	dc.w	$049f
	dc.l	line_1183-code
	dc.w	$04a0
	dc.l	line_1183-code
	dc.w	$04a1
	dc.l	line_1183-code
	dc.w	$04a2
	dc.l	line_1186-code
	dc.w	$04a3
	dc.l	line_1186-code
	dc.w	$04a4
	dc.l	line_1188-code
	dc.w	$04a5
	dc.l	line_1189-code
	dc.w	$04a6
	dc.l	line_1189-code
	dc.w	$04a7
	dc.l	line_1191-code
	dc.w	$04a8
	dc.l	line_1192-code
	dc.w	$04a9
	dc.l	line_1193-code
	dc.w	$04aa
	dc.l	line_1194-code
	dc.w	$04ab
	dc.l	line_1195-code
	dc.w	$04ac
	dc.l	line_1196-code
	dc.w	$04ad
	dc.l	line_1197-code
	dc.w	$04ae
	dc.l	line_1198-code
	dc.w	$04af
	dc.l	line_1199-code
	dc.w	$04b0
	dc.l	line_1200-code
	dc.w	$04b1
	dc.l	line_1201-code
	dc.w	$04b2
	dc.l	line_1201-code
	dc.w	$04b3
	dc.l	line_1203-code
	dc.w	$04b4
	dc.l	line_1204-code
	dc.w	$04b5
	dc.l	line_1205-code
	dc.w	$04b6
	dc.l	line_1206-code
	dc.w	$04b7
	dc.l	line_1206-code
	dc.w	$04b8
	dc.l	line_1208-code
	dc.w	$04b9
	dc.l	line_1209-code
	dc.w	$04ba
	dc.l	line_1209-code
	dc.w	$04bb
	dc.l	LISTIN-code
	dc.w	$04bc
	dc.l	LISTIN-code
	dc.w	$04bd
	dc.l	line_1213-code
	dc.w	$04be
	dc.l	line_1214-code
	dc.w	$04bf
	dc.l	line_1215-code
	dc.w	$04c0
	dc.l	line_1216-code
	dc.w	$04c1
	dc.l	line_1216-code
	dc.w	$04c2
	dc.l	line_1218-code
	dc.w	$04c3
	dc.l	line_1219-code
	dc.w	$04c4
	dc.l	line_1220-code
	dc.w	$04c5
	dc.l	line_1221-code
	dc.w	$04c6
	dc.l	line_1221-code
	dc.w	$04c7
	dc.l	line_1223-code
	dc.w	$04c8
	dc.l	line_1224-code
	dc.w	$04c9
	dc.l	line_1225-code
	dc.w	$04ca
	dc.l	line_1226-code
	dc.w	$04cb
	dc.l	line_1226-code
	dc.w	$04cc
	dc.l	line_1228-code
	dc.w	$04cd
	dc.l	line_1229-code
	dc.w	$04ce
	dc.l	line_1230-code
	dc.w	$04cf
	dc.l	line_1231-code
	dc.w	$04d0
	dc.l	line_1232-code
	dc.w	$04d1
	dc.l	line_1233-code
	dc.w	$04d2
	dc.l	line_1234-code
	dc.w	$04d3
	dc.l	line_1235-code
	dc.w	$04d4
	dc.l	line_1236-code
	dc.w	$04d5
	dc.l	line_1237-code
	dc.w	$04d6
	dc.l	line_1238-code
	dc.w	$04d7
	dc.l	line_1239-code
	dc.w	$04d8
	dc.l	line_1240-code
	dc.w	$04d9
	dc.l	line_1241-code
	dc.w	$04da
	dc.l	line_1242-code
	dc.w	$04db
	dc.l	line_1243-code
	dc.w	$04dc
	dc.l	line_1244-code
	dc.w	$04dd
	dc.l	line_1245-code
	dc.w	$04de
	dc.l	line_1246-code
	dc.w	$04df
	dc.l	line_1247-code
	dc.w	$04e0
	dc.l	line_1248-code
	dc.w	$04e1
	dc.l	line_1249-code
	dc.w	$04e2
	dc.l	line_1250-code
	dc.w	$04e3
	dc.l	line_1251-code
	dc.w	$04e4
	dc.l	line_1252-code
	dc.w	$04e5
	dc.l	line_1253-code
	dc.w	$04e6
	dc.l	line_1253-code
	dc.w	$04e7
	dc.l	line_1255-code
	dc.w	$04e8
	dc.l	line_1256-code
	dc.w	$04e9
	dc.l	line_1257-code
	dc.w	$04ea
	dc.l	line_1258-code
	dc.w	$04eb
	dc.l	line_1258-code
	dc.w	$04ec
	dc.l	line_1260-code
	dc.w	$04ed
	dc.l	line_1261-code
	dc.w	$04ee
	dc.l	line_1262-code
	dc.w	$04ef
	dc.l	line_1263-code
	dc.w	$04f0
	dc.l	line_1264-code
	dc.w	$04f1
	dc.l	line_1264-code
	dc.w	$04f2
	dc.l	line_1266-code
	dc.w	$04f3
	dc.l	line_1267-code
	dc.w	$04f4
	dc.l	line_1268-code
	dc.w	$04f5
	dc.l	line_1269-code
	dc.w	$04f6
	dc.l	line_1270-code
	dc.w	$04f7
	dc.l	line_1271-code
	dc.w	$04f8
	dc.l	line_1272-code
	dc.w	$04f9
	dc.l	line_1273-code
	dc.w	$04fa
	dc.l	line_1273-code
	dc.w	$04fb
	dc.l	line_1275-code
	dc.w	$04fc
	dc.l	line_1276-code
	dc.w	$04fd
	dc.l	line_1277-code
	dc.w	$04fe
	dc.l	line_1278-code
	dc.w	$04ff
	dc.l	line_1279-code
	dc.w	$0500
	dc.l	line_1280-code
	dc.w	$0501
	dc.l	line_1281-code
	dc.w	$0502
	dc.l	line_1281-code
	dc.w	$0503
	dc.l	line_1283-code
	dc.w	$0504
	dc.l	line_1284-code
	dc.w	$0505
	dc.l	line_1285-code
	dc.w	$0506
	dc.l	line_1286-code
	dc.w	$0507
	dc.l	line_1287-code
	dc.w	$0508
	dc.l	line_1288-code
	dc.w	$0509
	dc.l	line_1289-code
	dc.w	$050a
	dc.l	line_1290-code
	dc.w	$050b
	dc.l	line_1291-code
	dc.w	$050c
	dc.l	line_1292-code
	dc.w	$050d
	dc.l	line_1293-code
	dc.w	$050e
	dc.l	line_1294-code
	dc.w	$050f
	dc.l	line_1295-code
	dc.w	$0510
	dc.l	line_1296-code
	dc.w	$0511
	dc.l	line_1297-code
	dc.w	$0512
	dc.l	line_1298-code
	dc.w	$0513
	dc.l	line_1299-code
	dc.w	$0514
	dc.l	line_1300-code
	dc.w	$0515
	dc.l	line_1301-code
	dc.w	$0516
	dc.l	line_1302-code
	dc.w	$0517
	dc.l	line_1303-code
	dc.w	$0518
	dc.l	OP2F-code
	dc.w	$0519
	dc.l	OP2F-code
	dc.w	$051a
	dc.l	line_1306-code
	dc.w	$051b
	dc.l	line_1307-code
	dc.w	$051c
	dc.l	line_1307-code
	dc.w	$051d
	dc.l	line_1309-code
	dc.w	$051e
	dc.l	line_1310-code
	dc.w	$051f
	dc.l	line_1311-code
	dc.w	$0520
	dc.l	line_1312-code
	dc.w	$0521
	dc.l	line_1313-code
	dc.w	$0522
	dc.l	line_1314-code
	dc.w	$0523
	dc.l	line_1314-code
	dc.w	$0524
	dc.l	line_1316-code
	dc.w	$0525
	dc.l	line_1317-code
	dc.w	$0526
	dc.l	line_1318-code
	dc.w	$0527
	dc.l	line_1319-code
	dc.w	$0528
	dc.l	line_1320-code
	dc.w	$0529
	dc.l	line_1321-code
	dc.w	$052a
	dc.l	line_1321-code
	dc.w	$052b
	dc.l	line_1323-code
	dc.w	$052c
	dc.l	line_1324-code
	dc.w	$052d
	dc.l	line_1325-code
	dc.w	$052e
	dc.l	line_1326-code
	dc.w	$052f
	dc.l	line_1326-code
	dc.w	$0530
	dc.l	line_1328-code
	dc.w	$0531
	dc.l	line_1329-code
	dc.w	$0532
	dc.l	line_1330-code
	dc.w	$0533
	dc.l	line_1331-code
	dc.w	$0534
	dc.l	line_1332-code
	dc.w	$0535
	dc.l	line_1332-code
	dc.w	$0536
	dc.l	line_1334-code
	dc.w	$0537
	dc.l	line_1334-code
	dc.w	$0538
	dc.l	line_1336-code
	dc.w	$0539
	dc.l	line_1337-code
	dc.w	$053a
	dc.l	line_1338-code
	dc.w	$053b
	dc.l	line_1339-code
	dc.w	$053c
	dc.l	line_1339-code
	dc.w	$053d
	dc.l	line_1341-code
	dc.w	$053e
	dc.l	line_1342-code
	dc.w	$053f
	dc.l	line_1343-code
	dc.w	$0540
	dc.l	line_1344-code
	dc.w	$0541
	dc.l	line_1345-code
	dc.w	$0542
	dc.l	line_1346-code
	dc.w	$0543
	dc.l	line_1347-code
	dc.w	$0544
	dc.l	line_1348-code
	dc.w	$0545
	dc.l	line_1349-code
	dc.w	$0546
	dc.l	line_1350-code
	dc.w	$0547
	dc.l	line_1351-code
	dc.w	$0548
	dc.l	line_1351-code
	dc.w	$0549
	dc.l	line_1353-code
	dc.w	$054a
	dc.l	line_1354-code
	dc.w	$054b
	dc.l	line_1355-code
	dc.w	$054c
	dc.l	line_1356-code
	dc.w	$054d
	dc.l	line_1357-code
	dc.w	$054e
	dc.l	line_1358-code
	dc.w	$054f
	dc.l	line_1359-code
	dc.w	$0550
	dc.l	line_1360-code
	dc.w	$0551
	dc.l	line_1361-code
	dc.w	$0552
	dc.l	line_1362-code
	dc.w	$0553
	dc.l	line_1362-code
	dc.w	$0554
	dc.l	line_1362-code
	dc.w	$0555
	dc.l	line_1362-code
	dc.w	$0556
	dc.l	line_1366-code
	dc.w	$0557
	dc.l	line_1367-code
	dc.w	$0558
	dc.l	line_1368-code
	dc.w	$0559
	dc.l	line_1369-code
	dc.w	$055a
	dc.l	line_1370-code
	dc.w	$055b
	dc.l	line_1371-code
	dc.w	$055c
	dc.l	line_1372-code
	dc.w	$055d
	dc.l	line_1373-code
	dc.w	$055e
	dc.l	line_1374-code
	dc.w	$055f
	dc.l	line_1375-code
	dc.w	$0560
	dc.l	line_1376-code
	dc.w	$0561
	dc.l	line_1377-code
	dc.w	$0562
	dc.l	line_1378-code
	dc.w	$0563
	dc.l	line_1379-code
	dc.w	$0564
	dc.l	line_1380-code
	dc.w	$0565
	dc.l	line_1381-code
	dc.w	$0566
	dc.l	line_1382-code
	dc.w	$0567
	dc.l	line_1383-code
	dc.w	$0568
	dc.l	line_1384-code
	dc.w	$0569
	dc.l	line_1384-code
	dc.w	$056a
	dc.l	line_1386-code
	dc.w	$056b
	dc.l	line_1387-code
	dc.w	$056c
	dc.l	line_1388-code
	dc.w	$056d
	dc.l	line_1389-code
	dc.w	$056e
	dc.l	line_1390-code
	dc.w	$056f
	dc.l	line_1391-code
	dc.w	$0570
	dc.l	line_1392-code
	dc.w	$0571
	dc.l	line_1393-code
	dc.w	$0572
	dc.l	line_1393-code
	dc.w	$0573
	dc.l	line_1395-code
	dc.w	$0574
	dc.l	line_1396-code
	dc.w	$0575
	dc.l	line_1396-code
	dc.w	$0576
	dc.l	line_1398-code
	dc.w	$0577
	dc.l	line_1399-code
	dc.w	$0578
	dc.l	line_1399-code
	dc.w	$0579
	dc.l	line_1401-code
	dc.w	$057a
	dc.l	line_1402-code
	dc.w	$057b
	dc.l	line_1403-code
	dc.w	$057c
	dc.l	line_1404-code
	dc.w	$057d
	dc.l	line_1405-code
	dc.w	$057e
	dc.l	line_1406-code
	dc.w	$057f
	dc.l	line_1406-code
	dc.w	$0580
	dc.l	line_1408-code
	dc.w	$0581
	dc.l	line_1409-code
	dc.w	$0582
	dc.l	line_1409-code
	dc.w	$0583
	dc.l	line_1411-code
	dc.w	$0584
	dc.l	line_1412-code
	dc.w	$0585
	dc.l	line_1413-code
	dc.w	$0586
	dc.l	line_1414-code
	dc.w	$0587
	dc.l	line_1415-code
	dc.w	$0588
	dc.l	line_1415-code
	dc.w	$0589
	dc.l	line_1417-code
	dc.w	$058a
	dc.l	line_1417-code
	dc.w	$058b
	dc.l	line_1419-code
	dc.w	$058c
	dc.l	line_1420-code
	dc.w	$058d
	dc.l	line_1421-code
	dc.w	$058e
	dc.l	line_1422-code
	dc.w	$058f
	dc.l	line_1423-code
	dc.w	$0590
	dc.l	line_1424-code
	dc.w	$0591
	dc.l	line_1425-code
	dc.w	$0592
	dc.l	line_1426-code
	dc.w	$0593
	dc.l	line_1427-code
	dc.w	$0594
	dc.l	line_1428-code
	dc.w	$0595
	dc.l	line_1429-code
	dc.w	$0596
	dc.l	line_1430-code
	dc.w	$0597
	dc.l	line_1431-code
	dc.w	$0598
	dc.l	line_1432-code
	dc.w	$0599
	dc.l	line_1433-code
	dc.w	$059a
	dc.l	line_1434-code
	dc.w	$059b
	dc.l	line_1434-code
	dc.w	$059c
	dc.l	line_1436-code
	dc.w	$059d
	dc.l	line_1436-code
	dc.w	$059e
	dc.l	line_1438-code
	dc.w	$059f
	dc.l	line_1439-code
	dc.w	$05a0
	dc.l	line_1440-code
	dc.w	$05a1
	dc.l	line_1441-code
	dc.w	$05a2
	dc.l	line_1441-code
	dc.w	$05a3
	dc.l	line_1443-code
	dc.w	$05a4
	dc.l	line_1444-code
	dc.w	$05a5
	dc.l	line_1445-code
	dc.w	$05a6
	dc.l	line_1446-code
	dc.w	$05a7
	dc.l	line_1447-code
	dc.w	$05a8
	dc.l	line_1447-code
	dc.w	$05a9
	dc.l	line_1449-code
	dc.w	$05aa
	dc.l	line_1449-code
	dc.w	$05ab
	dc.l	line_1451-code
	dc.w	$05ac
	dc.l	line_1452-code
	dc.w	$05ad
	dc.l	line_1453-code
	dc.w	$05ae
	dc.l	line_1454-code
	dc.w	$05af
	dc.l	line_1454-code
	dc.w	$05b0
	dc.l	line_1456-code
	dc.w	$05b1
	dc.l	line_1457-code
	dc.w	$05b2
	dc.l	line_1458-code
	dc.w	$05b3
	dc.l	line_1459-code
	dc.w	$05b4
	dc.l	line_1460-code
	dc.w	$05b5
	dc.l	line_1461-code
	dc.w	$05b6
	dc.l	line_1462-code
	dc.w	$05b7
	dc.l	line_1463-code
	dc.w	$05b8
	dc.l	line_1463-code
	dc.w	$05b9
	dc.l	line_1465-code
	dc.w	$05ba
	dc.l	line_1465-code
	dc.w	$05bb
	dc.l	line_1467-code
	dc.w	$05bc
	dc.l	line_1468-code
	dc.w	$05bd
	dc.l	line_1469-code
	dc.w	$05be
	dc.l	line_1470-code
	dc.w	$05bf
	dc.l	line_1471-code
	dc.w	$05c0
	dc.l	line_1472-code
	dc.w	$05c1
	dc.l	line_1472-code
	dc.w	$05c2
	dc.l	line_1474-code
	dc.w	$05c3
	dc.l	line_1475-code
	dc.w	$05c4
	dc.l	line_1476-code
	dc.w	$05c5
	dc.l	line_1477-code
	dc.w	$05c6
	dc.l	line_1478-code
	dc.w	$05c7
	dc.l	line_1479-code
	dc.w	$05c8
	dc.l	line_1480-code
	dc.w	$05c9
	dc.l	line_1481-code
	dc.w	$05ca
	dc.l	line_1482-code
	dc.w	$05cb
	dc.l	line_1483-code
	dc.w	$05cc
	dc.l	line_1484-code
	dc.w	$05cd
	dc.l	line_1485-code
	dc.w	$05ce
	dc.l	line_1486-code
	dc.w	$05cf
	dc.l	line_1487-code
	dc.w	$05d0
	dc.l	line_1488-code
	dc.w	$05d1
	dc.l	line_1489-code
	dc.w	$05d2
	dc.l	line_1490-code
	dc.w	$05d3
	dc.l	line_1491-code
	dc.w	$05d4
	dc.l	line_1492-code
	dc.w	$05d5
	dc.l	line_1493-code
	dc.w	$05d6
	dc.l	line_1493-code
	dc.w	$05d7
	dc.l	line_1493-code
	dc.w	$05d8
	dc.l	line_1496-code
	dc.w	$05d9
	dc.l	line_1496-code
	dc.w	$05da
	dc.l	line_1498-code
	dc.w	$05db
	dc.l	line_1499-code
	dc.w	$05dc
	dc.l	line_1500-code
	dc.w	$05dd
	dc.l	line_1501-code
	dc.w	$05de
	dc.l	line_1502-code
	dc.w	$05df
	dc.l	line_1503-code
	dc.w	$05e0
	dc.l	line_1504-code
	dc.w	$05e1
	dc.l	line_1505-code
	dc.w	$05e2
	dc.l	line_1506-code
	dc.w	$05e3
	dc.l	line_1507-code
	dc.w	$05e4
	dc.l	line_1507-code
	dc.w	$05e5
	dc.l	line_1507-code
	dc.w	$05e6
	dc.l	line_1510-code
	dc.w	$05e7
	dc.l	line_1511-code
	dc.w	$05e8
	dc.l	line_1512-code
	dc.w	$05e9
	dc.l	line_1513-code
	dc.w	$05ea
	dc.l	line_1514-code
	dc.w	$05eb
	dc.l	line_1514-code
	dc.w	$05ec
	dc.l	line_1516-code
	dc.w	$05ed
	dc.l	line_1517-code
	dc.w	$05ee
	dc.l	line_1518-code
	dc.w	$05ef
	dc.l	line_1519-code
	dc.w	$05f0
	dc.l	line_1520-code
	dc.w	$05f1
	dc.l	line_1521-code
	dc.w	$05f2
	dc.l	line_1522-code
	dc.w	$05f3
	dc.l	line_1523-code
	dc.w	$05f4
	dc.l	line_1524-code
	dc.w	$05f5
	dc.l	line_1525-code
	dc.w	$05f6
	dc.l	line_1525-code
	dc.w	$05f7
	dc.l	line_1527-code
	dc.w	$05f8
	dc.l	line_1528-code
	dc.w	$05f9
	dc.l	line_1529-code
	dc.w	$05fa
	dc.l	line_1530-code
	dc.w	$05fb
	dc.l	line_1531-code
	dc.w	$05fc
	dc.l	line_1532-code
	dc.w	$05fd
	dc.l	line_1533-code
	dc.w	$05fe
	dc.l	line_1534-code
	dc.w	$05ff
	dc.l	line_1535-code
	dc.w	$0600
	dc.l	line_1536-code
	dc.w	$0601
	dc.l	line_1536-code
	dc.w	$0602
	dc.l	line_1538-code
	dc.w	$0603
	dc.l	line_1538-code
	dc.w	$0604
	dc.l	line_1540-code
	dc.w	$0605
	dc.l	line_1541-code
	dc.w	$0606
	dc.l	line_1542-code
	dc.w	$0607
	dc.l	line_1543-code
	dc.w	$0608
	dc.l	line_1544-code
	dc.w	$0609
	dc.l	line_1545-code
	dc.w	$060a
	dc.l	line_1546-code
	dc.w	$060b
	dc.l	line_1547-code
	dc.w	$060c
	dc.l	line_1548-code
	dc.w	$060d
	dc.l	line_1549-code
	dc.w	$060e
	dc.l	line_1549-code
	dc.w	$060f
	dc.l	line_1551-code
	dc.w	$0610
	dc.l	line_1552-code
	dc.w	$0611
	dc.l	line_1553-code
	dc.w	$0612
	dc.l	line_1553-code
	dc.w	$0613
	dc.l	line_1555-code
	dc.w	$0614
	dc.l	line_1556-code
	dc.w	$0615
	dc.l	line_1557-code
	dc.w	$0616
	dc.l	line_1558-code
	dc.w	$0617
	dc.l	line_1559-code
	dc.w	$0618
	dc.l	line_1560-code
	dc.w	$0619
	dc.l	line_1560-code
	dc.w	$061a
	dc.l	line_1560-code
	dc.w	$061b
	dc.l	line_1563-code
	dc.w	$061c
	dc.l	line_1564-code
	dc.w	$061d
	dc.l	line_1565-code
	dc.w	$061e
	dc.l	line_1566-code
	dc.w	$061f
	dc.l	line_1566-code
	dc.w	$0620
	dc.l	line_1566-code
	dc.w	$0621
	dc.l	NOEXIT-code
	dc.w	$0622
	dc.l	line_1570-code
	dc.w	$0623
	dc.l	line_1571-code
	dc.w	$0624
	dc.l	line_1572-code
	dc.w	$0625
	dc.l	line_1572-code
	dc.w	$0626
	dc.l	line_1574-code
	dc.w	$0627
	dc.l	line_1575-code
	dc.w	$0628
	dc.l	line_1576-code
	dc.w	$0629
	dc.l	line_1577-code
	dc.w	$062a
	dc.l	line_1578-code
	dc.w	$062b
	dc.l	line_1578-code
	dc.w	$062c
	dc.l	line_1580-code
	dc.w	$062d
	dc.l	line_1580-code
	dc.w	$062e
	dc.l	line_1582-code
	dc.w	$062f
	dc.l	line_1583-code
	dc.w	$0630
	dc.l	line_1584-code
	dc.w	$0631
	dc.l	line_1585-code
	dc.w	$0632
	dc.l	line_1586-code
	dc.w	$0633
	dc.l	line_1586-code
	dc.w	$0634
	dc.l	line_1588-code
	dc.w	$0635
	dc.l	line_1588-code
	dc.w	$0636
	dc.l	line_1590-code
	dc.w	$0637
	dc.l	line_1591-code
	dc.w	$0638
	dc.l	line_1592-code
	dc.w	$0639
	dc.l	line_1593-code
	dc.w	$063a
	dc.l	line_1594-code
	dc.w	$063b
	dc.l	line_1595-code
	dc.w	$063c
	dc.l	line_1596-code
	dc.w	$063d
	dc.l	line_1597-code
	dc.w	$063e
	dc.l	line_1598-code
	dc.w	$063f
	dc.l	line_1599-code
	dc.w	$0640
	dc.l	line_1600-code
	dc.w	$0641
	dc.l	line_1600-code
	dc.w	$0642
	dc.l	line_1602-code
	dc.w	$0643
	dc.l	line_1603-code
	dc.w	$0644
	dc.l	line_1604-code
	dc.w	$0645
	dc.l	line_1605-code
	dc.w	$0646
	dc.l	line_1606-code
	dc.w	$0647
	dc.l	line_1607-code
	dc.w	$0648
	dc.l	line_1608-code
	dc.w	$0649
	dc.l	line_1609-code
	dc.w	$064a
	dc.l	line_1610-code
	dc.w	$064b
	dc.l	line_1611-code
	dc.w	$064c
	dc.l	line_1612-code
	dc.w	$064d
	dc.l	line_1613-code
	dc.w	$064e
	dc.l	line_1614-code
	dc.w	$064f
	dc.l	line_1614-code
	dc.w	$0650
	dc.l	line_1614-code
	dc.w	$0651
	dc.l	line_1617-code
	dc.w	$0652
	dc.l	line_1618-code
	dc.w	$0653
	dc.l	line_1619-code
	dc.w	$0654
	dc.l	line_1620-code
	dc.w	$0655
	dc.l	line_1621-code
	dc.w	$0656
	dc.l	line_1622-code
	dc.w	$0657
	dc.l	line_1622-code
	dc.w	$0658
	dc.l	line_1624-code
	dc.w	$0659
	dc.l	line_1625-code
	dc.w	$065a
	dc.l	line_1626-code
	dc.w	$065b
	dc.l	line_1627-code
	dc.w	$065c
	dc.l	line_1628-code
	dc.w	$065d
	dc.l	line_1629-code
	dc.w	$065e
	dc.l	line_1630-code
	dc.w	$065f
	dc.l	line_1631-code
	dc.w	$0660
	dc.l	line_1632-code
	dc.w	$0661
	dc.l	line_1633-code
	dc.w	$0662
	dc.l	line_1634-code
	dc.w	$0663
	dc.l	line_1635-code
	dc.w	$0664
	dc.l	line_1635-code
	dc.w	$0665
	dc.l	line_1637-code
	dc.w	$0666
	dc.l	line_1638-code
	dc.w	$0667
	dc.l	line_1639-code
	dc.w	$0668
	dc.l	line_1640-code
	dc.w	$0669
	dc.l	line_1640-code
	dc.w	$066a
	dc.l	line_1642-code
	dc.w	$066b
	dc.l	line_1643-code
	dc.w	$066c
	dc.l	line_1644-code
	dc.w	$066d
	dc.l	line_1645-code
	dc.w	$066e
	dc.l	line_1646-code
	dc.w	$066f
	dc.l	line_1647-code
	dc.w	$0670
	dc.l	line_1648-code
	dc.w	$0671
	dc.l	line_1649-code
	dc.w	$0672
	dc.l	line_1649-code
	dc.w	$0673
	dc.l	line_1651-code
	dc.w	$0674
	dc.l	line_1652-code
	dc.w	$0675
	dc.l	line_1652-code
	dc.w	$0676
	dc.l	line_1654-code
	dc.w	$0677
	dc.l	line_1655-code
	dc.w	$0678
	dc.l	line_1656-code
	dc.w	$0679
	dc.l	line_1657-code
	dc.w	$067a
	dc.l	line_1658-code
	dc.w	$067b
	dc.l	line_1658-code
	dc.w	$067c
	dc.l	line_1660-code
	dc.w	$067d
	dc.l	line_1661-code
	dc.w	$067e
	dc.l	line_1662-code
	dc.w	$067f
	dc.l	line_1663-code
	dc.w	$0680
	dc.l	line_1664-code
	dc.w	$0681
	dc.l	line_1665-code
	dc.w	$0682
	dc.l	line_1666-code
	dc.w	$0683
	dc.l	line_1667-code
	dc.w	$0684
	dc.l	line_1668-code
	dc.w	$0685
	dc.l	line_1669-code
	dc.w	$0686
	dc.l	line_1670-code
	dc.w	$0687
	dc.l	line_1671-code
	dc.w	$0688
	dc.l	line_1672-code
	dc.w	$0689
	dc.l	line_1672-code
	dc.w	$068a
	dc.l	line_1674-code
	dc.w	$068b
	dc.l	line_1675-code
	dc.w	$068c
	dc.l	line_1676-code
	dc.w	$068d
	dc.l	line_1677-code
	dc.w	$068e
	dc.l	line_1678-code
	dc.w	$068f
	dc.l	line_1679-code
	dc.w	$0690
	dc.l	line_1680-code
	dc.w	$0691
	dc.l	line_1681-code
	dc.w	$0692
	dc.l	line_1682-code
	dc.w	$0693
	dc.l	line_1683-code
	dc.w	$0694
	dc.l	line_1684-code
	dc.w	$0695
	dc.l	line_1684-code
	dc.w	$0696
	dc.l	line_1684-code
	dc.w	$0697
	dc.l	line_1687-code
	dc.w	$0698
	dc.l	line_1688-code
	dc.w	$0699
	dc.l	line_1689-code
	dc.w	$069a
	dc.l	line_1690-code
	dc.w	$069b
	dc.l	line_1690-code
	dc.w	$069c
	dc.l	line_1692-code
	dc.w	$069d
	dc.l	line_1693-code
	dc.w	$069e
	dc.l	line_1694-code
	dc.w	$069f
	dc.l	line_1695-code
	dc.w	$06a0
	dc.l	line_1696-code
	dc.w	$06a1
	dc.l	line_1697-code
	dc.w	$06a2
	dc.l	line_1698-code
	dc.w	$06a3
	dc.l	line_1699-code
	dc.w	$06a4
	dc.l	line_1699-code
	dc.w	$06a5
	dc.l	line_1701-code
	dc.w	$06a6
	dc.l	line_1702-code
	dc.w	$06a7
	dc.l	line_1703-code
	dc.w	$06a8
	dc.l	line_1704-code
	dc.w	$06a9
	dc.l	line_1705-code
	dc.w	$06aa
	dc.l	line_1706-code
	dc.w	$06ab
	dc.l	line_1707-code
	dc.w	$06ac
	dc.l	line_1707-code
	dc.w	$06ad
	dc.l	line_1709-code
	dc.w	$06ae
	dc.l	line_1710-code
	dc.w	$06af
	dc.l	line_1711-code
	dc.w	$06b0
	dc.l	line_1712-code
	dc.w	$06b1
	dc.l	line_1713-code
	dc.w	$06b2
	dc.l	line_1714-code
	dc.w	$06b3
	dc.l	line_1715-code
	dc.w	$06b4
	dc.l	line_1716-code
	dc.w	$06b5
	dc.l	line_1717-code
	dc.w	$06b6
	dc.l	line_1718-code
	dc.w	$06b7
	dc.l	line_1719-code
	dc.w	$06b8
	dc.l	line_1720-code
	dc.w	$06b9
	dc.l	line_1721-code
	dc.w	$06ba
	dc.l	line_1722-code
	dc.w	$06bb
	dc.l	line_1723-code
	dc.w	$06bc
	dc.l	line_1724-code
	dc.w	$06bd
	dc.l	line_1725-code
	dc.w	$06be
	dc.l	line_1725-code
	dc.w	$06bf
	dc.l	line_1727-code
	dc.w	$06c0
	dc.l	line_1728-code
	dc.w	$06c1
	dc.l	line_1729-code
	dc.w	$06c2
	dc.l	line_1730-code
	dc.w	$06c3
	dc.l	line_1731-code
	dc.w	$06c4
	dc.l	line_1732-code
	dc.w	$06c5
	dc.l	line_1733-code
	dc.w	$06c6
	dc.l	line_1734-code
	dc.w	$06c7
	dc.l	line_1734-code
	dc.w	$06c8
	dc.l	line_1736-code
	dc.w	$06c9
	dc.l	line_1737-code
	dc.w	$06ca
	dc.l	line_1738-code
	dc.w	$06cb
	dc.l	line_1739-code
	dc.w	$06cc
	dc.l	line_1740-code
	dc.w	$06cd
	dc.l	line_1741-code
	dc.w	$06ce
	dc.l	line_1742-code
	dc.w	$06cf
	dc.l	line_1743-code
	dc.w	$06d0
	dc.l	line_1744-code
	dc.w	$06d1
	dc.l	line_1745-code
	dc.w	$06d2
	dc.l	line_1746-code
	dc.w	$06d3
	dc.l	line_1747-code
	dc.w	$06d4
	dc.l	line_1748-code
	dc.w	$06d5
	dc.l	line_1749-code
	dc.w	$06d6
	dc.l	line_1750-code
	dc.w	$06d7
	dc.l	line_1751-code
	dc.w	$06d8
	dc.l	line_1752-code
	dc.w	$06d9
	dc.l	line_1752-code
	dc.w	$06da
	dc.l	line_1754-code
	dc.w	$06db
	dc.l	line_1754-code
	dc.w	$06dc
	dc.l	line_1756-code
	dc.w	$06dd
	dc.l	line_1757-code
	dc.w	$06de
	dc.l	line_1758-code
	dc.w	$06df
	dc.l	line_1759-code
	dc.w	$06e0
	dc.l	line_1760-code
	dc.w	$06e1
	dc.l	line_1761-code
	dc.w	$06e2
	dc.l	line_1762-code
	dc.w	$06e3
	dc.l	line_1763-code
	dc.w	$06e4
	dc.l	line_1764-code
	dc.w	$06e5
	dc.l	line_1765-code
	dc.w	$06e6
	dc.l	line_1765-code
	dc.w	$06e7
	dc.l	line_1767-code
	dc.w	$06e8
	dc.l	line_1768-code
	dc.w	$06e9
	dc.l	line_1769-code
	dc.w	$06ea
	dc.l	line_1770-code
	dc.w	$06eb
	dc.l	line_1771-code
	dc.w	$06ec
	dc.l	line_1772-code
	dc.w	$06ed
	dc.l	line_1773-code
	dc.w	$06ee
	dc.l	line_1774-code
	dc.w	$06ef
	dc.l	line_1774-code
	dc.w	$06f0
	dc.l	line_1776-code
	dc.w	$06f1
	dc.l	line_1777-code
	dc.w	$06f2
	dc.l	line_1778-code
	dc.w	$06f3
	dc.l	line_1778-code
	dc.w	$06f4
	dc.l	line_1780-code
	dc.w	$06f5
	dc.l	line_1781-code
	dc.w	$06f6
	dc.l	line_1782-code
	dc.w	$06f7
	dc.l	line_1783-code
	dc.w	$06f8
	dc.l	line_1784-code
	dc.w	$06f9
	dc.l	line_1785-code
	dc.w	$06fa
	dc.l	line_1786-code
	dc.w	$06fb
	dc.l	line_1787-code
	dc.w	$06fc
	dc.l	line_1788-code
	dc.w	$06fd
	dc.l	line_1788-code
	dc.w	$06fe
	dc.l	line_1790-code
	dc.w	$06ff
	dc.l	line_1791-code
	dc.w	$0700
	dc.l	line_1792-code
	dc.w	$0701
	dc.l	line_1793-code
	dc.w	$0702
	dc.l	line_1794-code
	dc.w	$0703
	dc.l	line_1795-code
	dc.w	$0704
	dc.l	line_1796-code
	dc.w	$0705
	dc.l	line_1797-code
	dc.w	$0706
	dc.l	line_1798-code
	dc.w	$0707
	dc.l	line_1799-code
	dc.w	$0708
	dc.l	line_1800-code
	dc.w	$0709
	dc.l	line_1801-code
	dc.w	$070a
	dc.l	line_1801-code
	dc.w	$070b
	dc.l	line_1803-code
	dc.w	$070c
	dc.l	line_1804-code
	dc.w	$070d
	dc.l	line_1805-code
	dc.w	$070e
	dc.l	line_1806-code
	dc.w	$070f
	dc.l	line_1807-code
	dc.w	$0710
	dc.l	line_1808-code
	dc.w	$0711
	dc.l	line_1809-code
	dc.w	$0712
	dc.l	line_1810-code
	dc.w	$0713
	dc.l	line_1811-code
	dc.w	$0714
	dc.l	line_1812-code
	dc.w	$0715
	dc.l	line_1813-code
	dc.w	$0716
	dc.l	line_1814-code
	dc.w	$0717
	dc.l	line_1815-code
	dc.w	$0718
	dc.l	line_1815-code
	dc.w	$0719
	dc.l	line_1817-code
	dc.w	$071a
	dc.l	line_1817-code
	dc.w	$071b
	dc.l	line_1819-code
	dc.w	$071c
	dc.l	line_1820-code
	dc.w	$071d
	dc.l	line_1821-code
	dc.w	$071e
	dc.l	line_1822-code
	dc.w	$071f
	dc.l	line_1823-code
	dc.w	$0720
	dc.l	line_1824-code
	dc.w	$0721
	dc.l	line_1825-code
	dc.w	$0722
	dc.l	line_1826-code
	dc.w	$0723
	dc.l	line_1827-code
	dc.w	$0724
	dc.l	line_1828-code
	dc.w	$0725
	dc.l	line_1829-code
	dc.w	$0726
	dc.l	line_1830-code
	dc.w	$0727
	dc.l	line_1831-code
	dc.w	$0728
	dc.l	line_1832-code
	dc.w	$0729
	dc.l	line_1833-code
	dc.w	$072a
	dc.l	line_1834-code
	dc.w	$072b
	dc.l	line_1835-code
	dc.w	$072c
	dc.l	line_1836-code
	dc.w	$072d
	dc.l	line_1837-code
	dc.w	$072e
	dc.l	line_1838-code
	dc.w	$072f
	dc.l	line_1839-code
	dc.w	$0730
	dc.l	line_1840-code
	dc.w	$0731
	dc.l	line_1841-code
	dc.w	$0732
	dc.l	line_1842-code
	dc.w	$0733
	dc.l	line_1843-code
	dc.w	$0734
	dc.l	line_1844-code
	dc.w	$0735
	dc.l	line_1844-code
	dc.w	$0736
	dc.l	line_1846-code
	dc.w	$0737
	dc.l	line_1847-code
	dc.w	$0738
	dc.l	line_1848-code
	dc.w	$0739
	dc.l	line_1849-code
	dc.w	$073a
	dc.l	line_1850-code
	dc.w	$073b
	dc.l	line_1851-code
	dc.w	$073c
	dc.l	line_1852-code
	dc.w	$073d
	dc.l	line_1853-code
	dc.w	$073e
	dc.l	line_1853-code
	dc.w	$073f
	dc.l	line_1855-code
	dc.w	$0740
	dc.l	line_1856-code
	dc.w	$0741
	dc.l	line_1857-code
	dc.w	$0742
	dc.l	line_1858-code
	dc.w	$0743
	dc.l	line_1859-code
	dc.w	$0744
	dc.l	line_1860-code
	dc.w	$0745
	dc.l	line_1861-code
	dc.w	$0746
	dc.l	line_1862-code
	dc.w	$0747
	dc.l	line_1863-code
	dc.w	$0748
	dc.l	line_1864-code
	dc.w	$0749
	dc.l	line_1865-code
	dc.w	$074a
	dc.l	line_1866-code
	dc.w	$074b
	dc.l	line_1867-code
	dc.w	$074c
	dc.l	line_1867-code
	dc.w	$074d
	dc.l	line_1869-code
	dc.w	$074e
	dc.l	line_1870-code
	dc.w	$074f
	dc.l	line_1871-code
	dc.w	$0750
	dc.l	line_1872-code
	dc.w	$0751
	dc.l	line_1873-code
	dc.w	$0752
	dc.l	line_1873-code
	dc.w	$0753
	dc.l	line_1875-code
	dc.w	$0754
	dc.l	line_1876-code
	dc.w	$0755
	dc.l	line_1877-code
	dc.w	$0756
	dc.l	line_1878-code
	dc.w	$0757
	dc.l	line_1879-code
	dc.w	$0758
	dc.l	line_1880-code
	dc.w	$0759
	dc.l	line_1880-code
	dc.w	$075a
	dc.l	line_1880-code
	dc.w	$075b
	dc.l	line_1883-code
	dc.w	$075c
	dc.l	line_1883-code
	dc.w	$075d
	dc.l	line_1885-code
	dc.w	$075e
	dc.l	line_1886-code
	dc.w	$075f
	dc.l	line_1887-code
	dc.w	$0760
	dc.l	line_1888-code
	dc.w	$0761
	dc.l	line_1889-code
	dc.w	$0762
	dc.l	line_1890-code
	dc.w	$0763
	dc.l	line_1890-code
	dc.w	$0764
	dc.l	line_1892-code
	dc.w	$0765
	dc.l	line_1893-code
	dc.w	$0766
	dc.l	line_1893-code
	dc.w	$0767
	dc.l	line_1895-code
	dc.w	$0768
	dc.l	line_1895-code
	dc.w	$0769
	dc.l	line_1897-code
	dc.w	$076a
	dc.l	line_1898-code
	dc.w	$076b
	dc.l	line_1898-code
	dc.w	$076c
	dc.l	line_1900-code
	dc.w	$076d
	dc.l	line_1901-code
	dc.w	$076e
	dc.l	line_1901-code
	dc.w	$076f
	dc.l	line_1903-code
	dc.w	$0770
	dc.l	line_1904-code
	dc.w	$0771
	dc.l	line_1905-code
	dc.w	$0772
	dc.l	line_1906-code
	dc.w	$0773
	dc.l	line_1907-code
	dc.w	$0774
	dc.l	line_1908-code
	dc.w	$0775
	dc.l	line_1909-code
	dc.w	$0776
	dc.l	line_1909-code
	dc.w	$0777
	dc.l	line_1911-code
	dc.w	$0778
	dc.l	line_1912-code
	dc.w	$0779
	dc.l	line_1913-code
	dc.w	$077a
	dc.l	line_1914-code
	dc.w	$077b
	dc.l	line_1915-code
	dc.w	$077c
	dc.l	line_1916-code
	dc.w	$077d
	dc.l	line_1917-code
	dc.w	$077e
	dc.l	line_1917-code
	dc.w	$077f
	dc.l	line_1919-code
	dc.w	$0780
	dc.l	line_1920-code
	dc.w	$0781
	dc.l	line_1921-code
	dc.w	$0782
	dc.l	line_1922-code
	dc.w	$0783
	dc.l	line_1923-code
	dc.w	$0784
	dc.l	line_1923-code
	dc.w	$0785
	dc.l	line_1925-code
	dc.w	$0786
	dc.l	line_1926-code
	dc.w	$0787
	dc.l	line_1927-code
	dc.w	$0788
	dc.l	line_1928-code
	dc.w	$0789
	dc.l	line_1929-code
	dc.w	$078a
	dc.l	line_1929-code
	dc.w	$078b
	dc.l	line_1931-code
	dc.w	$078c
	dc.l	line_1932-code
	dc.w	$078d
	dc.l	line_1933-code
	dc.w	$078e
	dc.l	line_1934-code
	dc.w	$078f
	dc.l	line_1935-code
	dc.w	$0790
	dc.l	line_1936-code
	dc.w	$0791
	dc.l	line_1937-code
	dc.w	$0792
	dc.l	line_1938-code
	dc.w	$0793
	dc.l	line_1939-code
	dc.w	$0794
	dc.l	line_1940-code
	dc.w	$0795
	dc.l	line_1940-code
	dc.w	$0796
	dc.l	line_1942-code
	dc.w	$0797
	dc.l	line_1943-code
	dc.w	$0798
	dc.l	line_1944-code
	dc.w	$0799
	dc.l	line_1945-code
	dc.w	$079a
	dc.l	line_1946-code
	dc.w	$079b
	dc.l	line_1946-code
	dc.w	$079c
	dc.l	line_1948-code
	dc.w	$079d
	dc.l	line_1949-code
	dc.w	$079e
	dc.l	line_1950-code
	dc.w	$079f
	dc.l	line_1951-code
	dc.w	$07a0
	dc.l	line_1952-code
	dc.w	$07a1
	dc.l	line_1953-code
	dc.w	$07a2
	dc.l	line_1954-code
	dc.w	$07a3
	dc.l	line_1955-code
	dc.w	$07a4
	dc.l	line_1955-code
	dc.w	$07a5
	dc.l	line_1957-code
	dc.w	$07a6
	dc.l	line_1958-code
	dc.w	$07a7
	dc.l	line_1959-code
	dc.w	$07a8
	dc.l	line_1960-code
	dc.w	$07a9
	dc.l	line_1960-code
	dc.w	$07aa
	dc.l	line_1962-code
	dc.w	$07ab
	dc.l	line_1963-code
	dc.w	$07ac
	dc.l	line_1964-code
	dc.w	$07ad
	dc.l	line_1965-code
	dc.w	$07ae
	dc.l	line_1965-code
	dc.w	$07af
	dc.l	line_1967-code
	dc.w	$07b0
	dc.l	line_1968-code
	dc.w	$07b1
	dc.l	line_1969-code
	dc.w	$07b2
	dc.l	line_1969-code
	dc.w	$07b3
	dc.l	line_1971-code
	dc.w	$07b4
	dc.l	line_1972-code
	dc.w	$07b5
	dc.l	line_1973-code
	dc.w	$07b6
	dc.l	line_1973-code
	dc.w	$07b7
	dc.l	line_1975-code
	dc.w	$07b8
	dc.l	line_1976-code
	dc.w	$07b9
	dc.l	line_1976-code
	dc.w	$07ba
	dc.l	line_1978-code
	dc.w	$07bb
	dc.l	line_1979-code
	dc.w	$07bc
	dc.l	line_1980-code
	dc.w	$07bd
	dc.l	line_1981-code
	dc.w	$07be
	dc.l	line_1982-code
	dc.w	$07bf
	dc.l	line_1983-code
	dc.w	$07c0
	dc.l	line_1984-code
	dc.w	$07c1
	dc.l	line_1984-code
	dc.w	$07c2
	dc.l	line_1986-code
	dc.w	$07c3
	dc.l	line_1987-code
	dc.w	$07c4
	dc.l	line_1988-code
	dc.w	$07c5
	dc.l	line_1989-code
	dc.w	$07c6
	dc.l	line_1990-code
	dc.w	$07c7
	dc.l	line_1991-code
	dc.w	$07c8
	dc.l	line_1992-code
	dc.w	$07c9
	dc.l	line_1992-code
	dc.w	$07ca
	dc.l	line_1994-code
	dc.w	$07cb
	dc.l	line_1995-code
	dc.w	$07cc
	dc.l	line_1996-code
	dc.w	$07cd
	dc.l	line_1997-code
	dc.w	$07ce
	dc.l	line_1998-code
	dc.w	$07cf
	dc.l	line_1999-code
	dc.w	$07d0
	dc.l	line_1999-code
	dc.w	$07d1
	dc.l	line_2001-code
	dc.w	$07d2
	dc.l	line_2002-code
	dc.w	$07d3
	dc.l	line_2003-code
	dc.w	$07d4
	dc.l	line_2004-code
	dc.w	$07d5
	dc.l	line_2005-code
	dc.w	$07d6
	dc.l	line_2006-code
	dc.w	$07d7
	dc.l	line_2007-code
	dc.w	$07d8
	dc.l	line_2008-code
	dc.w	$07d9
	dc.l	line_2009-code
	dc.w	$07da
	dc.l	line_2010-code
	dc.w	$07db
	dc.l	line_2011-code
	dc.w	$07dc
	dc.l	line_2011-code
	dc.w	$07dd
	dc.l	line_2011-code
	dc.w	$07de
	dc.l	line_2014-code
	dc.w	$07df
	dc.l	line_2014-code
	dc.w	$07e0
	dc.l	line_2016-code
	dc.w	$07e1
	dc.l	line_2017-code
	dc.w	$07e2
	dc.l	line_2018-code
	dc.w	$07e3
	dc.l	line_2019-code
	dc.w	$07e4
	dc.l	line_2020-code
	dc.w	$07e5
	dc.l	line_2021-code
	dc.w	$07e6
	dc.l	line_2022-code
	dc.w	$07e7
	dc.l	line_2023-code
	dc.w	$07e8
	dc.l	line_2024-code
	dc.w	$07e9
	dc.l	line_2025-code
	dc.w	$07ea
	dc.l	line_2026-code
	dc.w	$07eb
	dc.l	line_2027-code
	dc.w	$07ec
	dc.l	line_2028-code
	dc.w	$07ed
	dc.l	line_2029-code
	dc.w	$07ee
	dc.l	line_2030-code
	dc.w	$07ef
	dc.l	line_2031-code
	dc.w	$07f0
	dc.l	line_2032-code
	dc.w	$07f1
	dc.l	line_2033-code
	dc.w	$07f2
	dc.l	line_2033-code
	dc.w	$07f3
	dc.l	line_2035-code
	dc.w	$07f4
	dc.l	line_2036-code
	dc.w	$07f5
	dc.l	NO_MOV-code
	dc.w	$07f6
	dc.l	NO_MOV-code
	dc.w	$07f7
	dc.l	line_2039-code
	dc.w	$07f8
	dc.l	line_2040-code
	dc.w	$07f9
	dc.l	line_2041-code
	dc.w	$07fa
	dc.l	line_2042-code
	dc.w	$07fb
	dc.l	line_2043-code
	dc.w	$07fc
	dc.l	line_2044-code
	dc.w	$07fd
	dc.l	line_2045-code
	dc.w	$07fe
	dc.l	line_2045-code
	dc.w	$07ff
	dc.l	line_2047-code
	dc.w	$0800
	dc.l	line_2048-code
	dc.w	$0801
	dc.l	line_2049-code
	dc.w	$0802
	dc.l	line_2050-code
	dc.w	$0803
	dc.l	line_2051-code
	dc.w	$0804
	dc.l	line_2052-code
	dc.w	$0805
	dc.l	line_2053-code
	dc.w	$0806
	dc.l	line_2054-code
	dc.w	$0807
	dc.l	line_2055-code
	dc.w	$0808
	dc.l	line_2056-code
	dc.w	$0809
	dc.l	line_2056-code
	dc.w	$080a
	dc.l	line_2056-code
	dc.w	$080b
	dc.l	line_2059-code
	dc.w	$080c
	dc.l	line_2059-code
	dc.w	$080d
	dc.l	line_2061-code
	dc.w	$080e
	dc.l	line_2062-code
	dc.w	$080f
	dc.l	line_2063-code
	dc.w	$0810
	dc.l	line_2064-code
	dc.w	$0811
	dc.l	line_2065-code
	dc.w	$0812
	dc.l	line_2066-code
	dc.w	$0813
	dc.l	line_2067-code
	dc.w	$0814
	dc.l	line_2067-code
	dc.w	$0815
	dc.l	line_2069-code
	dc.w	$0816
	dc.l	line_2069-code
	dc.w	$0817
	dc.l	line_2071-code
	dc.w	$0818
	dc.l	line_2072-code
	dc.w	$0819
	dc.l	line_2073-code
	dc.w	$081a
	dc.l	line_2074-code
	dc.w	$081b
	dc.l	line_2075-code
	dc.w	$081c
	dc.l	line_2076-code
	dc.w	$081d
	dc.l	line_2077-code
	dc.w	$081e
	dc.l	line_2078-code
	dc.w	$081f
	dc.l	line_2079-code
	dc.w	$0820
	dc.l	line_2079-code
	dc.w	$0821
	dc.l	line_2081-code
	dc.w	$0822
	dc.l	line_2081-code
	dc.w	$0823
	dc.l	line_2083-code
	dc.w	$0824
	dc.l	line_2084-code
	dc.w	$0825
	dc.l	line_2085-code
	dc.w	$0826
	dc.l	line_2086-code
	dc.w	$0827
	dc.l	line_2087-code
	dc.w	$0828
	dc.l	line_2087-code
	dc.w	$0829
	dc.l	line_2089-code
	dc.w	$082a
	dc.l	line_2090-code
	dc.w	$082b
	dc.l	line_2091-code
	dc.w	$082c
	dc.l	line_2092-code
	dc.w	$082d
	dc.l	line_2093-code
	dc.w	$082e
	dc.l	line_2094-code
	dc.w	$082f
	dc.l	line_2095-code
	dc.w	$0830
	dc.l	line_2096-code
	dc.w	$0831
	dc.l	line_2096-code
	dc.w	$0832
	dc.l	line_2098-code
	dc.w	$0833
	dc.l	line_2099-code
	dc.w	$0834
	dc.l	line_2100-code
	dc.w	$0835
	dc.l	line_2101-code
	dc.w	$0836
	dc.l	line_2102-code
	dc.w	$0837
	dc.l	line_2102-code
	dc.w	$0838
	dc.l	line_2102-code
	dc.w	$0839
	dc.l	line_2102-code
	dc.w	$083a
	dc.l	line_2102-code
	dc.w	$083b
	dc.l	line_2107-code
	dc.w	$083c
	dc.l	line_2107-code
	dc.w	$083d
	dc.l	line_2107-code
	dc.w	$083e
	dc.l	line_2110-code
	dc.w	$083f
	dc.l	line_2111-code
	dc.w	$0840
	dc.l	ENDCOMPI-code
	dc.w	$0841
	dc.l	ENDCOMPI-code
	dc.w	$0842
	dc.l	line_2114-code
	dc.w	$0843
	dc.l	line_2115-code
	dc.w	$0844
	dc.l	line_2116-code
	dc.w	$0845
	dc.l	line_2117-code
	dc.w	$0846
	dc.l	line_2118-code
	dc.w	$0847
	dc.l	line_2119-code
	dc.w	$0848
	dc.l	line_2120-code
	dc.w	$0849
	dc.l	line_2121-code
	dc.w	$084a
	dc.l	line_2121-code
	dc.w	$084b
	dc.l	line_2123-code
	dc.w	$084c
	dc.l	line_2124-code
	dc.w	$084d
	dc.l	line_2125-code
	dc.w	$084e
	dc.l	line_2126-code
	dc.w	$084f
	dc.l	line_2127-code
	dc.w	$0850
	dc.l	line_2128-code
	dc.w	$0851
	dc.l	line_2129-code
	dc.w	$0852
	dc.l	line_2130-code
	dc.w	$0853
	dc.l	line_2131-code
	dc.w	$0854
	dc.l	line_2132-code
	dc.w	$0855
	dc.l	line_2133-code
	dc.w	$0856
	dc.l	line_2134-code
	dc.w	$0857
	dc.l	line_2135-code
	dc.w	$0858
	dc.l	line_2136-code
	dc.w	$0859
	dc.l	line_2137-code
	dc.w	$085a
	dc.l	line_2138-code
	dc.w	$085b
	dc.l	line_2139-code
	dc.w	$085c
	dc.l	line_2140-code
	dc.w	$085d
	dc.l	line_2141-code
	dc.w	$085e
	dc.l	line_2141-code
	dc.w	$085f
	dc.l	line_2143-code
	dc.w	$0860
	dc.l	line_2144-code
	dc.w	$0861
	dc.l	line_2145-code
	dc.w	$0862
	dc.l	line_2145-code
	dc.w	$0863
	dc.l	line_2145-code
	dc.w	$0864
	dc.l	line_2145-code
	dc.w	$0865
	dc.l	line_2149-code
	dc.w	$0866
	dc.l	line_2150-code
	dc.w	$0867
	dc.l	line_2151-code
	dc.w	$0868
	dc.l	line_2152-code
	dc.w	$0869
	dc.l	line_2153-code
	dc.w	$086a
	dc.l	line_2154-code
	dc.w	$086b
	dc.l	line_2155-code
	dc.w	$086c
	dc.l	line_2156-code
	dc.w	$086d
	dc.l	line_2156-code
	dc.w	$086e
	dc.l	line_2158-code
	dc.w	$086f
	dc.l	line_2159-code
	dc.w	$0870
	dc.l	line_2160-code
	dc.w	$0871
	dc.l	line_2161-code
	dc.w	$0872
	dc.l	line_2162-code
	dc.w	$0873
	dc.l	line_2163-code
	dc.w	$0874
	dc.l	line_2164-code
	dc.w	$0875
	dc.l	line_2165-code
	dc.w	$0876
	dc.l	line_2166-code
	dc.w	$0877
	dc.l	line_2167-code
	dc.w	$0878
	dc.l	line_2168-code
	dc.w	$0879
	dc.l	line_2168-code
	dc.w	$087a
	dc.l	line_2170-code
	dc.w	$087b
	dc.l	line_2171-code
	dc.w	$087c
	dc.l	line_2172-code
	dc.w	$087d
	dc.l	line_2173-code
	dc.w	$087e
	dc.l	line_2174-code
	dc.w	$087f
	dc.l	line_2174-code
	dc.w	$0880
	dc.l	line_2176-code
	dc.w	$0881
	dc.l	line_2176-code
	dc.w	$0882
	dc.l	line_2178-code
	dc.w	$0883
	dc.l	line_2178-code
	dc.w	$0884
	dc.l	line_2178-code
	dc.w	$0885
	dc.l	line_2178-code
	dc.w	$0886
	dc.l	line_2178-code
	dc.w	$0887
	dc.l	line_2183-code
	dc.w	$0888
	dc.l	line_2183-code
	dc.w	$0889
	dc.l	line_2185-code
	dc.w	$088a
	dc.l	line_2186-code
	dc.w	$088b
	dc.l	line_2187-code
	dc.w	$088c
	dc.l	line_2188-code
	dc.w	$088d
	dc.l	line_2188-code
	dc.w	$088e
	dc.l	line_2190-code
	dc.w	$088f
	dc.l	line_2191-code
	dc.w	$0890
	dc.l	line_2191-code
	dc.w	$0891
	dc.l	line_2193-code
	dc.w	$0892
	dc.l	line_2194-code
	dc.w	$0893
	dc.l	line_2194-code
	dc.w	$0894
	dc.l	line_2196-code
	dc.w	$0895
	dc.l	CONSTANT-code
	dc.w	$0896
	dc.l	line_2198-code
	dc.w	$0897
	dc.l	line_2199-code
	dc.w	$0898
	dc.l	line_2199-code
	dc.w	$0899
	dc.l	line_2201-code
	dc.w	$089a
	dc.l	line_2202-code
	dc.w	$089b
	dc.l	line_2203-code
	dc.w	$089c
	dc.l	line_2203-code
	dc.w	$089d
	dc.l	line_2205-code
	dc.w	$089e
	dc.l	CONSTANT_2-code
	dc.w	$089f
	dc.l	line_2207-code
	dc.w	$08a0
	dc.l	line_2208-code
	dc.w	$08a1
	dc.l	line_2209-code
	dc.w	$08a2
	dc.l	line_2210-code
	dc.w	$08a3
	dc.l	line_2211-code
	dc.w	$08a4
	dc.l	line_2212-code
	dc.w	$08a5
	dc.l	line_2212-code
	dc.w	$08a6
	dc.l	line_2214-code
	dc.w	$08a7
	dc.l	line_2215-code
	dc.w	$08a8
	dc.l	line_2216-code
	dc.w	$08a9
	dc.l	line_2217-code
	dc.w	$08aa
	dc.l	line_2218-code
	dc.w	$08ab
	dc.l	line_2219-code
	dc.w	$08ac
	dc.l	line_2220-code
	dc.w	$08ad
	dc.l	line_2221-code
	dc.w	$08ae
	dc.l	line_2222-code
	dc.w	$08af
	dc.l	line_2223-code
	dc.w	$08b0
	dc.l	line_2224-code
	dc.w	$08b1
	dc.l	line_2224-code
	dc.w	$08b2
	dc.l	line_2226-code
	dc.w	$08b3
	dc.l	line_2227-code
	dc.w	$08b4
	dc.l	line_2228-code
	dc.w	$08b5
	dc.l	line_2229-code
	dc.w	$08b6
	dc.l	line_2229-code
	dc.w	$08b7
	dc.l	line_2231-code
	dc.w	$08b8
	dc.l	line_2231-code
	dc.w	$08b9
	dc.l	line_2233-code
	dc.w	$08ba
	dc.l	line_2234-code
	dc.w	$08bb
	dc.l	line_2235-code
	dc.w	$08bc
	dc.l	line_2236-code
	dc.w	$08bd
	dc.l	line_2237-code
	dc.w	$08be
	dc.l	line_2238-code
	dc.w	$08bf
	dc.l	line_2239-code
	dc.w	$08c0
	dc.l	line_2240-code
	dc.w	$08c1
	dc.l	line_2241-code
	dc.w	$08c2
	dc.l	line_2242-code
	dc.w	$08c3
	dc.l	line_2242-code
	dc.w	$08c4
	dc.l	line_2244-code
	dc.w	$08c5
	dc.l	line_2245-code
	dc.w	$08c6
	dc.l	line_2246-code
	dc.w	$08c7
	dc.l	line_2247-code
	dc.w	$08c8
	dc.l	line_2248-code
	dc.w	$08c9
	dc.l	line_2249-code
	dc.w	$08ca
	dc.l	line_2250-code
	dc.w	$08cb
	dc.l	line_2251-code
	dc.w	$08cc
	dc.l	line_2252-code
	dc.w	$08cd
	dc.l	line_2253-code
	dc.w	$08ce
	dc.l	line_2254-code
	dc.w	$08cf
	dc.l	line_2255-code
	dc.w	$08d0
	dc.l	line_2256-code
	dc.w	$08d1
	dc.l	line_2257-code
	dc.w	$08d2
	dc.l	line_2258-code
	dc.w	$08d3
	dc.l	line_2258-code
	dc.w	$08d4
	dc.l	line_2260-code
	dc.w	$08d5
	dc.l	line_2261-code
	dc.w	$08d6
	dc.l	line_2262-code
	dc.w	$08d7
	dc.l	line_2263-code
	dc.w	$08d8
	dc.l	line_2264-code
	dc.w	$08d9
	dc.l	line_2265-code
	dc.w	$08da
	dc.l	line_2266-code
	dc.w	$08db
	dc.l	line_2267-code
	dc.w	$08dc
	dc.l	line_2268-code
	dc.w	$08dd
	dc.l	line_2269-code
	dc.w	$08de
	dc.l	line_2270-code
	dc.w	$08df
	dc.l	line_2271-code
	dc.w	$08e0
	dc.l	line_2272-code
	dc.w	$08e1
	dc.l	line_2272-code
	dc.w	$08e2
	dc.l	line_2272-code
	dc.w	$08e3
	dc.l	line_2275-code
	dc.w	$08e4
	dc.l	line_2276-code
	dc.w	$08e5
	dc.l	line_2277-code
	dc.w	$08e6
	dc.l	line_2277-code
	dc.w	$08e7
	dc.l	line_2279-code
	dc.w	$08e8
	dc.l	line_2280-code
	dc.w	$08e9
	dc.l	line_2281-code
	dc.w	$08ea
	dc.l	line_2282-code
	dc.w	$08eb
	dc.l	line_2283-code
	dc.w	$08ec
	dc.l	line_2284-code
	dc.w	$08ed
	dc.l	line_2285-code
	dc.w	$08ee
	dc.l	line_2285-code
	dc.w	$08ef
	dc.l	line_2287-code
	dc.w	$08f0
	dc.l	line_2288-code
	dc.w	$08f1
	dc.l	line_2289-code
	dc.w	$08f2
	dc.l	line_2290-code
	dc.w	$08f3
	dc.l	line_2291-code
	dc.w	$08f4
	dc.l	line_2292-code
	dc.w	$08f5
	dc.l	line_2293-code
	dc.w	$08f6
	dc.l	line_2294-code
	dc.w	$08f7
	dc.l	line_2295-code
	dc.w	$08f8
	dc.l	line_2296-code
	dc.w	$08f9
	dc.l	line_2297-code
	dc.w	$08fa
	dc.l	line_2297-code
	dc.w	$08fb
	dc.l	line_2299-code
	dc.w	$08fc
	dc.l	line_2299-code
	dc.w	$08fd
	dc.l	line_2301-code
	dc.w	$08fe
	dc.l	line_2302-code
	dc.w	$08ff
	dc.l	line_2303-code
	dc.w	$0900
	dc.l	line_2304-code
	dc.w	$0901
	dc.l	line_2305-code
	dc.w	$0902
	dc.l	line_2306-code
	dc.w	$0903
	dc.l	line_2307-code
	dc.w	$0904
	dc.l	line_2308-code
	dc.w	$0905
	dc.l	line_2309-code
	dc.w	$0906
	dc.l	line_2310-code
	dc.w	$0907
	dc.l	line_2311-code
	dc.w	$0908
	dc.l	line_2311-code
	dc.w	$0909
	dc.l	line_2313-code
	dc.w	$090a
	dc.l	line_2314-code
	dc.w	$090b
	dc.l	line_2315-code
	dc.w	$090c
	dc.l	line_2316-code
	dc.w	$090d
	dc.l	line_2316-code
	dc.w	$090e
	dc.l	line_2318-code
	dc.w	$090f
	dc.l	line_2319-code
	dc.w	$0910
	dc.l	line_2320-code
	dc.w	$0911
	dc.l	line_2321-code
	dc.w	$0912
	dc.l	line_2322-code
	dc.w	$0913
	dc.l	line_2323-code
	dc.w	$0914
	dc.l	line_2324-code
	dc.w	$0915
	dc.l	line_2325-code
	dc.w	$0916
	dc.l	line_2326-code
	dc.w	$0917
	dc.l	line_2326-code
	dc.w	$0918
	dc.l	line_2328-code
	dc.w	$0919
	dc.l	line_2328-code
	dc.w	$091a
	dc.l	line_2330-code
	dc.w	$091b
	dc.l	line_2331-code
	dc.w	$091c
	dc.l	line_2332-code
	dc.w	$091d
	dc.l	line_2333-code
	dc.w	$091e
	dc.l	line_2333-code
	dc.w	$091f
	dc.l	line_2335-code
	dc.w	$0920
	dc.l	line_2336-code
	dc.w	$0921
	dc.l	line_2337-code
	dc.w	$0922
	dc.l	line_2338-code
	dc.w	$0923
	dc.l	line_2339-code
	dc.w	$0924
	dc.l	line_2339-code
	dc.w	$0925
	dc.l	line_2341-code
	dc.w	$0926
	dc.l	line_2342-code
	dc.w	$0927
	dc.l	line_2343-code
	dc.w	$0928
	dc.l	line_2344-code
	dc.w	$0929
	dc.l	line_2345-code
	dc.w	$092a
	dc.l	line_2345-code
	dc.w	$092b
	dc.l	line_2347-code
	dc.w	$092c
	dc.l	line_2348-code
	dc.w	$092d
	dc.l	line_2349-code
	dc.w	$092e
	dc.l	line_2350-code
	dc.w	$092f
	dc.l	line_2351-code
	dc.w	$0930
	dc.l	line_2352-code
	dc.w	$0931
	dc.l	line_2353-code
	dc.w	$0932
	dc.l	line_2354-code
	dc.w	$0933
	dc.l	line_2355-code
	dc.w	$0934
	dc.l	line_2356-code
	dc.w	$0935
	dc.l	line_2356-code
	dc.w	$0936
	dc.l	line_2358-code
	dc.w	$0937
	dc.l	line_2358-code
	dc.w	$0938
	dc.l	line_2358-code
	dc.w	$0939
	dc.l	line_2361-code
	dc.w	$093a
	dc.l	line_2362-code
	dc.w	$093b
	dc.l	line_2363-code
	dc.w	$093c
	dc.l	line_2364-code
	dc.w	$093d
	dc.l	line_2365-code
	dc.w	$093e
	dc.l	line_2366-code
	dc.w	$093f
	dc.l	line_2367-code
	dc.w	$0940
	dc.l	line_2368-code
	dc.w	$0941
	dc.l	line_2369-code
	dc.w	$0942
	dc.l	line_2370-code
	dc.w	$0943
	dc.l	line_2371-code
	dc.w	$0944
	dc.l	line_2371-code
	dc.w	$0945
	dc.l	line_2373-code
	dc.w	$0946
	dc.l	line_2373-code
	dc.w	$0947
	dc.l	line_2375-code
	dc.w	$0948
	dc.l	line_2376-code
	dc.w	$0949
	dc.l	line_2377-code
	dc.w	$094a
	dc.l	line_2378-code
	dc.w	$094b
	dc.l	line_2379-code
	dc.w	$094c
	dc.l	line_2380-code
	dc.w	$094d
	dc.l	line_2381-code
	dc.w	$094e
	dc.l	line_2382-code
	dc.w	$094f
	dc.l	line_2382-code
	dc.w	$0950
	dc.l	line_2384-code
	dc.w	$0951
	dc.l	line_2384-code
	dc.w	$0952
	dc.l	line_2386-code
	dc.w	$0953
	dc.l	line_2387-code
	dc.w	$0954
	dc.l	line_2388-code
	dc.w	$0955
	dc.l	line_2388-code
	dc.w	$0956
	dc.l	line_2390-code
	dc.w	$0957
	dc.l	line_2391-code
	dc.w	$0958
	dc.l	line_2392-code
	dc.w	$0959
	dc.l	line_2393-code
	dc.w	$095a
	dc.l	line_2394-code
	dc.w	$095b
	dc.l	line_2395-code
	dc.w	$095c
	dc.l	line_2396-code
	dc.w	$095d
	dc.l	line_2396-code
	dc.w	$095e
	dc.l	line_2398-code
	dc.w	$095f
	dc.l	line_2398-code
	dc.w	$0960
	dc.l	line_2400-code
	dc.w	$0961
	dc.l	line_2401-code
	dc.w	$0962
	dc.l	line_2402-code
	dc.w	$0963
	dc.l	line_2403-code
	dc.w	$0964
	dc.l	line_2403-code
	dc.w	$0965
	dc.l	line_2405-code
	dc.w	$0966
	dc.l	line_2406-code
	dc.w	$0967
	dc.l	line_2407-code
	dc.w	$0968
	dc.l	line_2408-code
	dc.w	$0969
	dc.l	line_2409-code
	dc.w	$096a
	dc.l	line_2410-code
	dc.w	$096b
	dc.l	line_2411-code
	dc.w	$096c
	dc.l	line_2412-code
	dc.w	$096d
	dc.l	line_2413-code
	dc.w	$096e
	dc.l	line_2414-code
	dc.w	$096f
	dc.l	line_2414-code
	dc.w	$0970
	dc.l	line_2416-code
	dc.w	$0971
	dc.l	line_2416-code
	dc.w	$0972
	dc.l	line_2418-code
	dc.w	$0973
	dc.l	line_2419-code
	dc.w	$0974
	dc.l	line_2420-code
	dc.w	$0975
	dc.l	line_2421-code
	dc.w	$0976
	dc.l	line_2422-code
	dc.w	$0977
	dc.l	line_2423-code
	dc.w	$0978
	dc.l	line_2424-code
	dc.w	$0979
	dc.l	line_2425-code
	dc.w	$097a
	dc.l	line_2426-code
	dc.w	$097b
	dc.l	line_2427-code
	dc.w	$097c
	dc.l	CMPOK-code
	dc.w	$097d
	dc.l	CMPOK-code
	dc.w	$097e
	dc.l	CMPOK-code
	dc.w	$097f
	dc.l	line_2431-code
	dc.w	$0980
	dc.l	line_2432-code
	dc.w	$0981
	dc.l	line_2433-code
	dc.w	$0982
	dc.l	line_2434-code
	dc.w	$0983
	dc.l	line_2435-code
	dc.w	$0984
	dc.l	line_2436-code
	dc.w	$0985
	dc.l	line_2437-code
	dc.w	$0986
	dc.l	line_2438-code
	dc.w	$0987
	dc.l	line_2439-code
	dc.w	$0988
	dc.l	line_2440-code
	dc.w	$0989
	dc.l	line_2440-code
	dc.w	$098a
	dc.l	line_2442-code
	dc.w	$098b
	dc.l	line_2443-code
	dc.w	$098c
	dc.l	line_2444-code
	dc.w	$098d
	dc.l	line_2445-code
	dc.w	$098e
	dc.l	line_2446-code
	dc.w	$098f
	dc.l	line_2447-code
	dc.w	$0990
	dc.l	line_2447-code
	dc.w	$0991
	dc.l	line_2449-code
	dc.w	$0992
	dc.l	line_2450-code
	dc.w	$0993
	dc.l	line_2451-code
	dc.w	$0994
	dc.l	line_2452-code
	dc.w	$0995
	dc.l	line_2453-code
	dc.w	$0996
	dc.l	line_2454-code
	dc.w	$0997
	dc.l	line_2455-code
	dc.w	$0998
	dc.l	line_2456-code
	dc.w	$0999
	dc.l	line_2457-code
	dc.w	$099a
	dc.l	line_2458-code
	dc.w	$099b
	dc.l	line_2459-code
	dc.w	$099c
	dc.l	line_2460-code
	dc.w	$099d
	dc.l	line_2461-code
	dc.w	$099e
	dc.l	line_2462-code
	dc.w	$099f
	dc.l	line_2463-code
	dc.w	$09a0
	dc.l	line_2464-code
	dc.w	$09a1
	dc.l	line_2465-code
	dc.w	$09a2
	dc.l	line_2466-code
	dc.w	$09a3
	dc.l	line_2467-code
	dc.w	$09a4
	dc.l	line_2467-code
	dc.w	$09a5
	dc.l	line_2469-code
	dc.w	$09a6
	dc.l	line_2470-code
	dc.w	$09a7
	dc.l	line_2471-code
	dc.w	$09a8
	dc.l	line_2471-code
	dc.w	$09a9
	dc.l	line_2471-code
	dc.w	$09aa
	dc.l	line_2474-code
	dc.w	$09ab
	dc.l	line_2475-code
	dc.w	$09ac
	dc.l	line_2476-code
	dc.w	$09ad
	dc.l	line_2477-code
	dc.w	$09ae
	dc.l	line_2477-code
	dc.w	$09af
	dc.l	line_2479-code
	dc.w	$09b0
	dc.l	line_2480-code
	dc.w	$09b1
	dc.l	line_2481-code
	dc.w	$09b2
	dc.l	line_2482-code
	dc.w	$09b3
	dc.l	line_2483-code
	dc.w	$09b4
	dc.l	line_2484-code
	dc.w	$09b5
	dc.l	line_2485-code
	dc.w	$09b6
	dc.l	line_2486-code
	dc.w	$09b7
	dc.l	line_2487-code
	dc.w	$09b8
	dc.l	line_2487-code
	dc.w	$09b9
	dc.l	line_2489-code
	dc.w	$09ba
	dc.l	line_2490-code
	dc.w	$09bb
	dc.l	line_2491-code
	dc.w	$09bc
	dc.l	line_2492-code
	dc.w	$09bd
	dc.l	line_2493-code
	dc.w	$09be
	dc.l	line_2494-code
	dc.w	$09bf
	dc.l	line_2495-code
	dc.w	$09c0
	dc.l	line_2496-code
	dc.w	$09c1
	dc.l	line_2497-code
	dc.w	$09c2
	dc.l	line_2498-code
	dc.w	$09c3
	dc.l	line_2498-code
	dc.w	$09c4
	dc.l	line_2498-code
	dc.w	$09c5
	dc.l	line_2501-code
	dc.w	$09c6
	dc.l	line_2502-code
	dc.w	$09c7
	dc.l	INMULI-code
	dc.w	$09c8
	dc.l	line_2504-code
	dc.w	$09c9
	dc.l	line_2505-code
	dc.w	$09ca
	dc.l	line_2506-code
	dc.w	$09cb
	dc.l	line_2507-code
	dc.w	$09cc
	dc.l	line_2508-code
	dc.w	$09cd
	dc.l	line_2509-code
	dc.w	$09ce
	dc.l	line_2510-code
	dc.w	$09cf
	dc.l	line_2511-code
	dc.w	$09d0
	dc.l	line_2512-code
	dc.w	$09d1
	dc.l	line_2513-code
	dc.w	$09d2
	dc.l	line_2514-code
	dc.w	$09d3
	dc.l	line_2515-code
	dc.w	$09d4
	dc.l	line_2516-code
	dc.w	$09d5
	dc.l	line_2517-code
	dc.w	$09d6
	dc.l	line_2518-code
	dc.w	$09d7
	dc.l	line_2519-code
	dc.w	$09d8
	dc.l	line_2520-code
	dc.w	$09d9
	dc.l	line_2521-code
	dc.w	$09da
	dc.l	line_2522-code
	dc.w	$09db
	dc.l	line_2523-code
	dc.w	$09dc
	dc.l	line_2524-code
	dc.w	$09dd
	dc.l	line_2525-code
	dc.w	$09de
	dc.l	line_2526-code
	dc.w	$09df
	dc.l	line_2527-code
	dc.w	$09e0
	dc.l	line_2528-code
	dc.w	$09e1
	dc.l	line_2529-code
	dc.w	$09e2
	dc.l	line_2530-code
	dc.w	$09e3
	dc.l	line_2531-code
	dc.w	$09e4
	dc.l	line_2532-code
	dc.w	$09e5
	dc.l	line_2533-code
	dc.w	$09e6
	dc.l	line_2534-code
	dc.w	$09e7
	dc.l	line_2535-code
	dc.w	$09e8
	dc.l	line_2536-code
	dc.w	$09e9
	dc.l	line_2537-code
	dc.w	$09ea
	dc.l	line_2538-code
	dc.w	$09eb
	dc.l	line_2539-code
	dc.w	$09ec
	dc.l	line_2539-code
	dc.w	$09ed
	dc.l	line_2541-code
	dc.w	$09ee
	dc.l	line_2542-code
	dc.w	$09ef
	dc.l	ENDMULI-code
	dc.w	$09f0
	dc.l	ENDMULI-code
	dc.w	$09f1
	dc.l	line_2545-code
	dc.w	$09f2
	dc.l	line_2546-code
	dc.w	$09f3
	dc.l	line_2547-code
	dc.w	$09f4
	dc.l	line_2548-code
	dc.w	$09f5
	dc.l	line_2549-code
	dc.w	$09f6
	dc.l	line_2550-code
	dc.w	$09f7
	dc.l	line_2551-code
	dc.w	$09f8
	dc.l	line_2552-code
	dc.w	$09f9
	dc.l	line_2553-code
	dc.w	$09fa
	dc.l	line_2554-code
	dc.w	$09fb
	dc.l	line_2555-code
	dc.w	$09fc
	dc.l	line_2556-code
	dc.w	$09fd
	dc.l	line_2557-code
	dc.w	$09fe
	dc.l	line_2558-code
	dc.w	$09ff
	dc.l	line_2559-code
	dc.w	$0a00
	dc.l	line_2560-code
	dc.w	$0a01
	dc.l	line_2561-code
	dc.w	$0a02
	dc.l	line_2562-code
	dc.w	$0a03
	dc.l	line_2562-code
	dc.w	$0a04
	dc.l	line_2562-code
	dc.w	$0a05
	dc.l	line_2565-code
	dc.w	$0a06
	dc.l	line_2566-code
	dc.w	$0a07
	dc.l	line_2567-code
	dc.w	$0a08
	dc.l	line_2568-code
	dc.w	$0a09
	dc.l	line_2569-code
	dc.w	$0a0a
	dc.l	line_2570-code
	dc.w	$0a0b
	dc.l	line_2571-code
	dc.w	$0a0c
	dc.l	line_2572-code
	dc.w	$0a0d
	dc.l	line_2572-code
	dc.w	$0a0e
	dc.l	line_2574-code
	dc.w	$0a0f
	dc.l	line_2574-code
	dc.w	$0a10
	dc.l	line_2576-code
	dc.w	$0a11
	dc.l	line_2577-code
	dc.w	$0a12
	dc.l	line_2578-code
	dc.w	$0a13
	dc.l	line_2579-code
	dc.w	$0a14
	dc.l	line_2579-code
	dc.w	$0a15
	dc.l	line_2581-code
	dc.w	$0a16
	dc.l	line_2582-code
	dc.w	$0a17
	dc.l	line_2582-code
	dc.w	$0a18
	dc.l	line_2584-code
	dc.w	$0a19
	dc.l	line_2585-code
	dc.w	$0a1a
	dc.l	line_2586-code
	dc.w	$0a1b
	dc.l	line_2587-code
	dc.w	$0a1c
	dc.l	line_2588-code
	dc.w	$0a1d
	dc.l	line_2589-code
	dc.w	$0a1e
	dc.l	line_2590-code
	dc.w	$0a1f
	dc.l	line_2591-code
	dc.w	$0a20
	dc.l	line_2592-code
	dc.w	$0a21
	dc.l	line_2593-code
	dc.w	$0a22
	dc.l	line_2594-code
	dc.w	$0a23
	dc.l	line_2594-code
	dc.w	$0a24
	dc.l	line_2596-code
	dc.w	$0a25
	dc.l	line_2597-code
	dc.w	$0a26
	dc.l	line_2598-code
	dc.w	$0a27
	dc.l	line_2599-code
	dc.w	$0a28
	dc.l	line_2600-code
	dc.w	$0a29
	dc.l	line_2601-code
	dc.w	$0a2a
	dc.l	line_2602-code
	dc.w	$0a2b
	dc.l	line_2603-code
	dc.w	$0a2c
	dc.l	line_2603-code
	dc.w	$0a2d
	dc.l	line_2605-code
	dc.w	$0a2e
	dc.l	line_2606-code
	dc.w	$0a2f
	dc.l	line_2607-code
	dc.w	$0a30
	dc.l	line_2608-code
	dc.w	$0a31
	dc.l	line_2609-code
	dc.w	$0a32
	dc.l	line_2610-code
	dc.w	$0a33
	dc.l	line_2611-code
	dc.w	$0a34
	dc.l	line_2612-code
	dc.w	$0a35
	dc.l	line_2613-code
	dc.w	$0a36
	dc.l	line_2614-code
	dc.w	$0a37
	dc.l	line_2614-code
	dc.w	$0a38
	dc.l	line_2616-code
	dc.w	$0a39
	dc.l	line_2617-code
	dc.w	$0a3a
	dc.l	line_2618-code
	dc.w	$0a3b
	dc.l	line_2619-code
	dc.w	$0a3c
	dc.l	line_2620-code
	dc.w	$0a3d
	dc.l	line_2621-code
	dc.w	$0a3e
	dc.l	line_2622-code
	dc.w	$0a3f
	dc.l	line_2623-code
	dc.w	$0a40
	dc.l	line_2624-code
	dc.w	$0a41
	dc.l	line_2625-code
	dc.w	$0a42
	dc.l	line_2625-code
	dc.w	$0a43
	dc.l	line_2625-code
	dc.w	$0a44
	dc.l	line_2625-code
	dc.w	$0a45
	dc.l	line_2625-code
	dc.w	$0a46
	dc.l	line_2625-code
	dc.w	$0a47
	dc.l	line_2631-code
	dc.w	$0a48
	dc.l	line_2632-code
	dc.w	$0a49
	dc.l	line_2633-code
	dc.w	$0a4a
	dc.l	line_2634-code
	dc.w	$0a4b
	dc.l	line_2634-code
	dc.w	$0a4c
	dc.l	line_2636-code
	dc.w	$0a4d
	dc.l	line_2637-code
	dc.w	$0a4e
	dc.l	line_2638-code
	dc.w	$0a4f
	dc.l	line_2639-code
	dc.w	$0a50
	dc.l	line_2640-code
	dc.w	$0a51
	dc.l	line_2641-code
	dc.w	$0a52
	dc.l	line_2642-code
	dc.w	$0a53
	dc.l	line_2643-code
	dc.w	$0a54
	dc.l	line_2644-code
	dc.w	$0a55
	dc.l	line_2645-code
	dc.w	$0a56
	dc.l	line_2645-code
	dc.w	$0a57
	dc.l	line_2647-code
	dc.w	$0a58
	dc.l	line_2648-code
	dc.w	$0a59
	dc.l	line_2649-code
	dc.w	$0a5a
	dc.l	line_2649-code
	dc.w	$0a5b
	dc.l	line_2649-code
	dc.w	$0a5c
	dc.l	line_2649-code
	dc.w	$0a5d
	dc.l	line_2653-code
	dc.w	$0a5e
	dc.l	line_2654-code
	dc.w	$0a5f
	dc.l	line_2655-code
	dc.w	$0a60
	dc.l	line_2656-code
	dc.w	$0a61
	dc.l	line_2656-code
	dc.w	$0a62
	dc.l	line_2658-code
	dc.w	$0a63
	dc.l	line_2659-code
	dc.w	$0a64
	dc.l	line_2660-code
	dc.w	$0a65
	dc.l	line_2661-code
	dc.w	$0a66
	dc.l	line_2662-code
	dc.w	$0a67
	dc.l	line_2663-code
	dc.w	$0a68
	dc.l	line_2664-code
	dc.w	$0a69
	dc.l	line_2665-code
	dc.w	$0a6a
	dc.l	line_2666-code
	dc.w	$0a6b
	dc.l	line_2667-code
	dc.w	$0a6c
	dc.l	line_2668-code
	dc.w	$0a6d
	dc.l	line_2668-code
	dc.w	$0a6e
	dc.l	line_2670-code
	dc.w	$0a6f
	dc.l	line_2670-code
	dc.w	$0a70
	dc.l	line_2672-code
	dc.w	$0a71
	dc.l	line_2673-code
	dc.w	$0a72
	dc.l	line_2674-code
	dc.w	$0a73
	dc.l	line_2674-code
	dc.w	$0a74
	dc.l	line_2676-code
	dc.w	$0a75
	dc.l	line_2677-code
	dc.w	$0a76
	dc.l	line_2678-code
	dc.w	$0a77
	dc.l	line_2679-code
	dc.w	$0a78
	dc.l	line_2680-code
	dc.w	$0a79
	dc.l	line_2681-code
	dc.w	$0a7a
	dc.l	line_2682-code
	dc.w	$0a7b
	dc.l	line_2683-code
	dc.w	$0a7c
	dc.l	line_2684-code
	dc.w	$0a7d
	dc.l	line_2685-code
	dc.w	$0a7e
	dc.l	line_2686-code
	dc.w	$0a7f
	dc.l	line_2687-code
	dc.w	$0a80
	dc.l	line_2688-code
	dc.w	$0a81
	dc.l	line_2689-code
	dc.w	$0a82
	dc.l	line_2690-code
	dc.w	$0a83
	dc.l	line_2691-code
	dc.w	$0a84
	dc.l	line_2691-code
	dc.w	$0a85
	dc.l	line_2693-code
	dc.w	$0a86
	dc.l	line_2694-code
	dc.w	$0a87
	dc.l	line_2695-code
	dc.w	$0a88
	dc.l	line_2696-code
	dc.w	$0a89
	dc.l	line_2697-code
	dc.w	$0a8a
	dc.l	line_2697-code
	dc.w	$0a8b
	dc.l	line_2699-code
	dc.w	$0a8c
	dc.l	line_2700-code
	dc.w	$0a8d
	dc.l	line_2701-code
	dc.w	$0a8e
	dc.l	line_2702-code
	dc.w	$0a8f
	dc.l	line_2702-code
	dc.w	$0a90
	dc.l	line_2704-code
	dc.w	$0a91
	dc.l	line_2705-code
	dc.w	$0a92
	dc.l	line_2706-code
	dc.w	$0a93
	dc.l	line_2707-code
	dc.w	$0a94
	dc.l	line_2707-code
	dc.w	$0a95
	dc.l	line_2709-code
	dc.w	$0a96
	dc.l	line_2709-code
	dc.w	$0a97
	dc.l	line_2711-code
	dc.w	$0a98
	dc.l	line_2712-code
	dc.w	$0a99
	dc.l	line_2713-code
	dc.w	$0a9a
	dc.l	line_2714-code
	dc.w	$0a9b
	dc.l	line_2715-code
	dc.w	$0a9c
	dc.l	line_2715-code
	dc.w	$0a9d
	dc.l	line_2717-code
	dc.w	$0a9e
	dc.l	line_2718-code
	dc.w	$0a9f
	dc.l	line_2719-code
	dc.w	$0aa0
	dc.l	line_2719-code
	dc.w	$0aa1
	dc.l	line_2721-code
	dc.w	$0aa2
	dc.l	line_2722-code
	dc.w	$0aa3
	dc.l	line_2723-code
	dc.w	$0aa4
	dc.l	line_2724-code
	dc.w	$0aa5
	dc.l	line_2725-code
	dc.w	$0aa6
	dc.l	line_2726-code
	dc.w	$0aa7
	dc.l	line_2727-code
	dc.w	$0aa8
	dc.l	line_2728-code
	dc.w	$0aa9
	dc.l	line_2729-code
	dc.w	$0aaa
	dc.l	line_2730-code
	dc.w	$0aab
	dc.l	line_2731-code
	dc.w	$0aac
	dc.l	line_2732-code
	dc.w	$0aad
	dc.l	line_2732-code
	dc.w	$0aae
	dc.l	line_2734-code
	dc.w	$0aaf
	dc.l	line_2734-code
	dc.w	$0ab0
	dc.l	line_2736-code
	dc.w	$0ab1
	dc.l	line_2737-code
	dc.w	$0ab2
	dc.l	line_2738-code
	dc.w	$0ab3
	dc.l	line_2739-code
	dc.w	$0ab4
	dc.l	line_2740-code
	dc.w	$0ab5
	dc.l	line_2741-code
	dc.w	$0ab6
	dc.l	line_2742-code
	dc.w	$0ab7
	dc.l	line_2743-code
	dc.w	$0ab8
	dc.l	line_2744-code
	dc.w	$0ab9
	dc.l	line_2745-code
	dc.w	$0aba
	dc.l	line_2746-code
	dc.w	$0abb
	dc.l	line_2747-code
	dc.w	$0abc
	dc.l	line_2748-code
	dc.w	$0abd
	dc.l	line_2749-code
	dc.w	$0abe
	dc.l	line_2750-code
	dc.w	$0abf
	dc.l	line_2751-code
	dc.w	$0ac0
	dc.l	line_2751-code
	dc.w	$0ac1
	dc.l	line_2753-code
	dc.w	$0ac2
	dc.l	line_2754-code
	dc.w	$0ac3
	dc.l	line_2755-code
	dc.w	$0ac4
	dc.l	line_2756-code
	dc.w	$0ac5
	dc.l	line_2757-code
	dc.w	$0ac6
	dc.l	line_2758-code
	dc.w	$0ac7
	dc.l	line_2759-code
	dc.w	$0ac8
	dc.l	line_2759-code
	dc.w	$0ac9
	dc.l	line_2761-code
	dc.w	$0aca
	dc.l	line_2762-code
	dc.w	$0acb
	dc.l	line_2763-code
	dc.w	$0acc
	dc.l	line_2764-code
	dc.w	$0acd
	dc.l	line_2764-code
	dc.w	$0ace
	dc.l	line_2766-code
	dc.w	$0acf
	dc.l	line_2766-code
	dc.w	$0ad0
	dc.l	line_2768-code
	dc.w	$0ad1
	dc.l	line_2769-code
	dc.w	$0ad2
	dc.l	line_2770-code
	dc.w	$0ad3
	dc.l	line_2771-code
	dc.w	$0ad4
	dc.l	line_2772-code
	dc.w	$0ad5
	dc.l	line_2773-code
	dc.w	$0ad6
	dc.l	line_2773-code
	dc.w	$0ad7
	dc.l	line_2775-code
	dc.w	$0ad8
	dc.l	line_2775-code
	dc.w	$0ad9
	dc.l	line_2777-code
	dc.w	$0ada
	dc.l	line_2778-code
	dc.w	$0adb
	dc.l	line_2779-code
	dc.w	$0adc
	dc.l	line_2780-code
	dc.w	$0add
	dc.l	line_2781-code
	dc.w	$0ade
	dc.l	line_2782-code
	dc.w	$0adf
	dc.l	line_2782-code
	dc.w	$0ae0
	dc.l	line_2784-code
	dc.w	$0ae1
	dc.l	line_2785-code
	dc.w	$0ae2
	dc.l	line_2786-code
	dc.w	$0ae3
	dc.l	line_2787-code
	dc.w	$0ae4
	dc.l	line_2788-code
	dc.w	$0ae5
	dc.l	line_2789-code
	dc.w	$0ae6
	dc.l	line_2790-code
	dc.w	$0ae7
	dc.l	line_2791-code
	dc.w	$0ae8
	dc.l	line_2792-code
	dc.w	$0ae9
	dc.l	line_2793-code
	dc.w	$0aea
	dc.l	line_2794-code
	dc.w	$0aeb
	dc.l	line_2794-code
	dc.w	$0aec
	dc.l	line_2796-code
	dc.w	$0aed
	dc.l	line_2797-code
	dc.w	$0aee
	dc.l	line_2798-code
	dc.w	$0aef
	dc.l	line_2799-code
	dc.w	$0af0
	dc.l	line_2800-code
	dc.w	$0af1
	dc.l	line_2801-code
	dc.w	$0af2
	dc.l	line_2802-code
	dc.w	$0af3
	dc.l	line_2802-code
	dc.w	$0af4
	dc.l	line_2804-code
	dc.w	$0af5
	dc.l	line_2805-code
	dc.w	$0af6
	dc.l	line_2806-code
	dc.w	$0af7
	dc.l	line_2807-code
	dc.w	$0af8
	dc.l	line_2808-code
	dc.w	$0af9
	dc.l	line_2809-code
	dc.w	$0afa
	dc.l	line_2809-code
	dc.w	$0afb
	dc.l	line_2811-code
	dc.w	$0afc
	dc.l	line_2812-code
	dc.w	$0afd
	dc.l	line_2813-code
	dc.w	$0afe
	dc.l	line_2814-code
	dc.w	$0aff
	dc.l	line_2814-code
	dc.w	$0b00
	dc.l	line_2816-code
	dc.w	$0b01
	dc.l	line_2817-code
	dc.w	$0b02
	dc.l	line_2818-code
	dc.w	$0b03
	dc.l	line_2819-code
	dc.w	$0b04
	dc.l	line_2820-code
	dc.w	$0b05
	dc.l	line_2820-code
	dc.w	$0b06
	dc.l	line_2822-code
	dc.w	$0b07
	dc.l	line_2822-code
	dc.w	$0b08
	dc.l	line_2824-code
	dc.w	$0b09
	dc.l	line_2825-code
	dc.w	$0b0a
	dc.l	line_2826-code
	dc.w	$0b0b
	dc.l	line_2827-code
	dc.w	$0b0c
	dc.l	line_2828-code
	dc.w	$0b0d
	dc.l	line_2829-code
	dc.w	$0b0e
	dc.l	line_2830-code
	dc.w	$0b0f
	dc.l	line_2831-code
	dc.w	$0b10
	dc.l	line_2832-code
	dc.w	$0b11
	dc.l	line_2833-code
	dc.w	$0b12
	dc.l	line_2833-code
	dc.w	$0b13
	dc.l	line_2835-code
	dc.w	$0b14
	dc.l	line_2836-code
	dc.w	$0b15
	dc.l	line_2837-code
	dc.w	$0b16
	dc.l	line_2838-code
	dc.w	$0b17
	dc.l	line_2839-code
	dc.w	$0b18
	dc.l	line_2839-code
	dc.w	$0b19
	dc.l	line_2841-code
	dc.w	$0b1a
	dc.l	line_2842-code
	dc.w	$0b1b
	dc.l	line_2843-code
	dc.w	$0b1c
	dc.l	line_2844-code
	dc.w	$0b1d
	dc.l	line_2845-code
	dc.w	$0b1e
	dc.l	line_2845-code
	dc.w	$0b1f
	dc.l	line_2847-code
	dc.w	$0b20
	dc.l	line_2848-code
	dc.w	$0b21
	dc.l	line_2849-code
	dc.w	$0b22
	dc.l	line_2850-code
	dc.w	$0b23
	dc.l	line_2851-code
	dc.w	$0b24
	dc.l	line_2852-code
	dc.w	$0b25
	dc.l	line_2853-code
	dc.w	$0b26
	dc.l	line_2854-code
	dc.w	$0b27
	dc.l	line_2855-code
	dc.w	$0b28
	dc.l	line_2856-code
	dc.w	$0b29
	dc.l	line_2857-code
	dc.w	$0b2a
	dc.l	line_2858-code
	dc.w	$0b2b
	dc.l	line_2859-code
	dc.w	$0b2c
	dc.l	line_2860-code
	dc.w	$0b2d
	dc.l	line_2861-code
	dc.w	$0b2e
	dc.l	line_2862-code
	dc.w	$0b2f
	dc.l	line_2862-code
	dc.w	$0b30
	dc.l	line_2864-code
	dc.w	$0b31
	dc.l	line_2865-code
	dc.w	$0b32
	dc.l	line_2866-code
	dc.w	$0b33
	dc.l	line_2867-code
	dc.w	$0b34
	dc.l	line_2868-code
	dc.w	$0b35
	dc.l	line_2869-code
	dc.w	$0b36
	dc.l	line_2869-code
	dc.w	$0b37
	dc.l	line_2871-code
	dc.w	$0b38
	dc.l	line_2872-code
	dc.w	$0b39
	dc.l	line_2872-code
	dc.w	$0b3a
	dc.l	line_2874-code
	dc.w	$0b3b
	dc.l	line_2875-code
	dc.w	$0b3c
	dc.l	line_2876-code
	dc.w	$0b3d
	dc.l	line_2877-code
	dc.w	$0b3e
	dc.l	line_2878-code
	dc.w	$0b3f
	dc.l	line_2879-code
	dc.w	$0b40
	dc.l	line_2880-code
	dc.w	$0b41
	dc.l	line_2880-code
	dc.w	$0b42
	dc.l	line_2882-code
	dc.w	$0b43
	dc.l	line_2883-code
	dc.w	$0b44
	dc.l	line_2884-code
	dc.w	$0b45
	dc.l	line_2885-code
	dc.w	$0b46
	dc.l	line_2886-code
	dc.w	$0b47
	dc.l	line_2887-code
	dc.w	$0b48
	dc.l	line_2888-code
	dc.w	$0b49
	dc.l	line_2889-code
	dc.w	$0b4a
	dc.l	line_2890-code
	dc.w	$0b4b
	dc.l	line_2891-code
	dc.w	$0b4c
	dc.l	line_2892-code
	dc.w	$0b4d
	dc.l	line_2893-code
	dc.w	$0b4e
	dc.l	line_2894-code
	dc.w	$0b4f
	dc.l	line_2895-code
	dc.w	$0b50
	dc.l	line_2895-code
	dc.w	$0b51
	dc.l	line_2897-code
	dc.w	$0b52
	dc.l	line_2897-code
	dc.w	$0b53
	dc.l	line_2899-code
	dc.w	$0b54
	dc.l	line_2900-code
	dc.w	$0b55
	dc.l	line_2901-code
	dc.w	$0b56
	dc.l	line_2902-code
	dc.w	$0b57
	dc.l	line_2903-code
	dc.w	$0b58
	dc.l	line_2904-code
	dc.w	$0b59
	dc.l	line_2905-code
	dc.w	$0b5a
	dc.l	line_2906-code
	dc.w	$0b5b
	dc.l	line_2906-code
	dc.w	$0b5c
	dc.l	line_2908-code
	dc.w	$0b5d
	dc.l	line_2909-code
	dc.w	$0b5e
	dc.l	line_2910-code
	dc.w	$0b5f
	dc.l	line_2910-code
	dc.w	$0b60
	dc.l	line_2912-code
	dc.w	$0b61
	dc.l	line_2913-code
	dc.w	$0b62
	dc.l	line_2914-code
	dc.w	$0b63
	dc.l	line_2914-code
	dc.w	$0b64
	dc.l	line_2916-code
	dc.w	$0b65
	dc.l	line_2917-code
	dc.w	$0b66
	dc.l	line_2917-code
	dc.w	$0b67
	dc.l	line_2917-code
	dc.w	$0b68
	dc.l	line_2920-code
	dc.w	$0b69
	dc.l	line_2921-code
	dc.w	$0b6a
	dc.l	line_2922-code
	dc.w	$0b6b
	dc.l	line_2923-code
	dc.w	$0b6c
	dc.l	line_2924-code
	dc.w	$0b6d
	dc.l	line_2925-code
	dc.w	$0b6e
	dc.l	line_2925-code
	dc.w	$0b6f
	dc.l	line_2925-code
	dc.w	$0b70
	dc.l	line_2928-code
	dc.w	$0b71
	dc.l	line_2929-code
	dc.w	$0b72
	dc.l	line_2930-code
	dc.w	$0b73
	dc.l	line_2931-code
	dc.w	$0b74
	dc.l	line_2932-code
	dc.w	$0b75
	dc.l	line_2933-code
	dc.w	$0b76
	dc.l	line_2934-code
	dc.w	$0b77
	dc.l	line_2935-code
	dc.w	$0b78
	dc.l	line_2935-code
	dc.w	$0b79
	dc.l	line_2937-code
	dc.w	$0b7a
	dc.l	line_2938-code
	dc.w	$0b7b
	dc.l	line_2938-code
	dc.w	$0b7c
	dc.l	line_2940-code
	dc.w	$0b7d
	dc.l	line_2941-code
	dc.w	$0b7e
	dc.l	line_2942-code
	dc.w	$0b7f
	dc.l	line_2942-code
	dc.w	$0b80
	dc.l	line_2944-code
	dc.w	$0b81
	dc.l	line_2945-code
	dc.w	$0b82
	dc.l	line_2945-code
	dc.w	$0b83
	dc.l	line_2947-code
	dc.w	$0b84
	dc.l	line_2948-code
	dc.w	$0b85
	dc.l	line_2949-code
	dc.w	$0b86
	dc.l	line_2950-code
	dc.w	$0b87
	dc.l	line_2951-code
	dc.w	$0b88
	dc.l	line_2952-code
	dc.w	$0b89
	dc.l	line_2953-code
	dc.w	$0b8a
	dc.l	line_2954-code
	dc.w	$0b8b
	dc.l	line_2955-code
	dc.w	$0b8c
	dc.l	line_2956-code
	dc.w	$0b8d
	dc.l	line_2957-code
	dc.w	$0b8e
	dc.l	line_2957-code
	dc.w	$0b8f
	dc.l	line_2959-code
	dc.w	$0b90
	dc.l	line_2960-code
	dc.w	$0b91
	dc.l	line_2961-code
	dc.w	$0b92
	dc.l	line_2962-code
	dc.w	$0b93
	dc.l	line_2963-code
	dc.w	$0b94
	dc.l	line_2964-code
	dc.w	$0b95
	dc.l	line_2965-code
	dc.w	$0b96
	dc.l	line_2965-code
	dc.w	$0b97
	dc.l	line_2967-code
	dc.w	$0b98
	dc.l	line_2967-code
	dc.w	$0b99
	dc.l	line_2969-code
	dc.w	$0b9a
	dc.l	line_2970-code
	dc.w	$0b9b
	dc.l	line_2971-code
	dc.w	$0b9c
	dc.l	line_2972-code
	dc.w	$0b9d
	dc.l	line_2972-code
	dc.w	$0b9e
	dc.l	line_2974-code
	dc.w	$0b9f
	dc.l	line_2975-code
	dc.w	$0ba0
	dc.l	line_2976-code
	dc.w	$0ba1
	dc.l	line_2977-code
	dc.w	$0ba2
	dc.l	line_2978-code
	dc.w	$0ba3
	dc.l	line_2979-code
	dc.w	$0ba4
	dc.l	line_2979-code
	dc.w	$0ba5
	dc.l	line_2981-code
	dc.w	$0ba6
	dc.l	line_2982-code
	dc.w	$0ba7
	dc.l	line_2983-code
	dc.w	$0ba8
	dc.l	line_2984-code
	dc.w	$0ba9
	dc.l	line_2985-code
	dc.w	$0baa
	dc.l	line_2985-code
	dc.w	$0bab
	dc.l	line_2987-code
	dc.w	$0bac
	dc.l	line_2988-code
	dc.w	$0bad
	dc.l	line_2989-code
	dc.w	$0bae
	dc.l	line_2990-code
	dc.w	$0baf
	dc.l	line_2991-code
	dc.w	$0bb0
	dc.l	line_2992-code
	dc.w	$0bb1
	dc.l	line_2992-code
	dc.w	$0bb2
	dc.l	line_2994-code
	dc.w	$0bb3
	dc.l	line_2995-code
	dc.w	$0bb4
	dc.l	line_2996-code
	dc.w	$0bb5
	dc.l	line_2997-code
	dc.w	$0bb6
	dc.l	line_2998-code
	dc.w	$0bb7
	dc.l	line_2998-code
	dc.w	$0bb8
	dc.l	line_3000-code
	dc.w	$0bb9
	dc.l	line_3001-code
	dc.w	$0bba
	dc.l	line_3002-code
	dc.w	$0bbb
	dc.l	line_3003-code
	dc.w	$0bbc
	dc.l	line_3003-code
	dc.w	$0bbd
	dc.l	line_3005-code
	dc.w	$0bbe
	dc.l	line_3006-code
	dc.w	$0bbf
	dc.l	line_3007-code
	dc.w	$0bc0
	dc.l	line_3008-code
	dc.w	$0bc1
	dc.l	line_3009-code
	dc.w	$0bc2
	dc.l	line_3010-code
	dc.w	$0bc3
	dc.l	line_3010-code
	dc.w	$0bc4
	dc.l	line_3012-code
	dc.w	$0bc5
	dc.l	line_3013-code
	dc.w	$0bc6
	dc.l	line_3014-code
	dc.w	$0bc7
	dc.l	line_3015-code
	dc.w	$0bc8
	dc.l	line_3016-code
	dc.w	$0bc9
	dc.l	line_3017-code
	dc.w	$0bca
	dc.l	line_3018-code
	dc.w	$0bcb
	dc.l	line_3018-code
	dc.w	$0bcc
	dc.l	line_3020-code
	dc.w	$0bcd
	dc.l	line_3021-code
	dc.w	$0bce
	dc.l	line_3022-code
	dc.w	$0bcf
	dc.l	line_3023-code
	dc.w	$0bd0
	dc.l	line_3024-code
	dc.w	$0bd1
	dc.l	line_3025-code
	dc.w	$0bd2
	dc.l	line_3026-code
	dc.w	$0bd3
	dc.l	line_3027-code
	dc.w	$0bd4
	dc.l	line_3027-code
	dc.w	$0bd5
	dc.l	line_3027-code
	dc.w	$0bd6
	dc.l	line_3030-code
	dc.w	$0bd7
	dc.l	line_3031-code
	dc.w	$0bd8
	dc.l	line_3032-code
	dc.w	$0bd9
	dc.l	line_3033-code
	dc.w	$0bda
	dc.l	line_3034-code
	dc.w	$0bdb
	dc.l	line_3035-code
	dc.w	$0bdc
	dc.l	line_3035-code
	dc.w	$0bdd
	dc.l	line_3037-code
	dc.w	$0bde
	dc.l	line_3038-code
	dc.w	$0bdf
	dc.l	line_3039-code
	dc.w	$0be0
	dc.l	line_3040-code
	dc.w	$0be1
	dc.l	line_3041-code
	dc.w	$0be2
	dc.l	line_3041-code
	dc.w	$0be3
	dc.l	line_3043-code
	dc.w	$0be4
	dc.l	line_3044-code
	dc.w	$0be5
	dc.l	line_3045-code
	dc.w	$0be6
	dc.l	line_3046-code
	dc.w	$0be7
	dc.l	line_3047-code
	dc.w	$0be8
	dc.l	line_3048-code
	dc.w	$0be9
	dc.l	line_3049-code
	dc.w	$0bea
	dc.l	line_3050-code
	dc.w	$0beb
	dc.l	line_3051-code
	dc.w	$0bec
	dc.l	line_3052-code
	dc.w	$0bed
	dc.l	line_3053-code
	dc.w	$0bee
	dc.l	line_3054-code
	dc.w	$0bef
	dc.l	line_3055-code
	dc.w	$0bf0
	dc.l	line_3056-code
	dc.w	$0bf1
	dc.l	line_3056-code
	dc.w	$0bf2
	dc.l	line_3058-code
	dc.w	$0bf3
	dc.l	line_3058-code
	dc.w	$0bf4
	dc.l	line_3060-code
	dc.w	$0bf5
	dc.l	line_3060-code
	dc.w	$0bf6
	dc.l	line_3062-code
	dc.w	$0bf7
	dc.l	line_3063-code
	dc.w	$0bf8
	dc.l	line_3064-code
	dc.w	$0bf9
	dc.l	line_3065-code
	dc.w	$0bfa
	dc.l	line_3066-code
	dc.w	$0bfb
	dc.l	line_3067-code
	dc.w	$0bfc
	dc.l	line_3068-code
	dc.w	$0bfd
	dc.l	line_3069-code
	dc.w	$0bfe
	dc.l	line_3070-code
	dc.w	$0bff
	dc.l	line_3071-code
	dc.w	$0c00
	dc.l	line_3072-code
	dc.w	$0c01
	dc.l	line_3073-code
	dc.w	$0c02
	dc.l	line_3074-code
	dc.w	$0c03
	dc.l	line_3074-code
	dc.w	$0c04
	dc.l	line_3074-code
	dc.w	$0c05
	dc.l	line_3074-code
	dc.w	$0c06
	dc.l	line_3078-code
	dc.w	$0c07
	dc.l	line_3078-code
	dc.w	$0c08
	dc.l	line_3078-code
	dc.w	$0c09
	dc.l	line_3081-code
	dc.w	$0c0a
	dc.l	line_3082-code
	dc.w	$0c0b
	dc.l	line_3083-code
	dc.w	$0c0c
	dc.l	line_3084-code
	dc.w	$0c0d
	dc.l	line_3085-code
	dc.w	$0c0e
	dc.l	line_3086-code
	dc.w	$0c0f
	dc.l	line_3086-code
	dc.w	$0c10
	dc.l	line_3088-code
	dc.w	$0c11
	dc.l	line_3088-code
	dc.w	$0c12
	dc.l	line_3090-code
	dc.w	$0c13
	dc.l	line_3091-code
	dc.w	$0c14
	dc.l	line_3092-code
	dc.w	$0c15
	dc.l	line_3093-code
	dc.w	$0c16
	dc.l	line_3094-code
	dc.w	$0c17
	dc.l	line_3095-code
	dc.w	$0c18
	dc.l	line_3096-code
	dc.w	$0c19
	dc.l	line_3097-code
	dc.w	$0c1a
	dc.l	line_3098-code
	dc.w	$0c1b
	dc.l	line_3099-code
	dc.w	$0c1c
	dc.l	line_3100-code
	dc.w	$0c1d
	dc.l	line_3100-code
	dc.w	$0c1e
	dc.l	line_3102-code
	dc.w	$0c1f
	dc.l	line_3103-code
	dc.w	$0c20
	dc.l	line_3104-code
	dc.w	$0c21
	dc.l	line_3105-code
	dc.w	$0c22
	dc.l	line_3106-code
	dc.w	$0c23
	dc.l	line_3107-code
	dc.w	$0c24
	dc.l	line_3108-code
	dc.w	$0c25
	dc.l	line_3109-code
	dc.w	$0c26
	dc.l	line_3110-code
	dc.w	$0c27
	dc.l	line_3111-code
	dc.w	$0c28
	dc.l	line_3112-code
	dc.w	$0c29
	dc.l	line_3113-code
	dc.w	$0c2a
	dc.l	line_3114-code
	dc.w	$0c2b
	dc.l	line_3115-code
	dc.w	$0c2c
	dc.l	line_3116-code
	dc.w	$0c2d
	dc.l	line_3117-code
	dc.w	$0c2e
	dc.l	line_3117-code
	dc.w	$0c2f
	dc.l	line_3119-code
	dc.w	$0c30
	dc.l	line_3120-code
	dc.w	$0c31
	dc.l	line_3121-code
	dc.w	$0c32
	dc.l	line_3122-code
	dc.w	$0c33
	dc.l	line_3123-code
	dc.w	$0c34
	dc.l	line_3123-code
	dc.w	$0c35
	dc.l	line_3125-code
	dc.w	$0c36
	dc.l	line_3126-code
	dc.w	$0c37
	dc.l	line_3127-code
	dc.w	$0c38
	dc.l	line_3128-code
	dc.w	$0c39
	dc.l	line_3129-code
	dc.w	$0c3a
	dc.l	line_3130-code
	dc.w	$0c3b
	dc.l	line_3131-code
	dc.w	$0c3c
	dc.l	line_3132-code
	dc.w	$0c3d
	dc.l	line_3133-code
	dc.w	$0c3e
	dc.l	line_3134-code
	dc.w	$0c3f
	dc.l	line_3135-code
	dc.w	$0c40
	dc.l	line_3136-code
	dc.w	$0c41
	dc.l	line_3137-code
	dc.w	$0c42
	dc.l	line_3137-code
	dc.w	$0c43
	dc.l	line_3139-code
	dc.w	$0c44
	dc.l	line_3140-code
	dc.w	$0c45
	dc.l	line_3141-code
	dc.w	$0c46
	dc.l	line_3142-code
	dc.w	$0c47
	dc.l	line_3143-code
	dc.w	$0c48
	dc.l	line_3144-code
	dc.w	$0c49
	dc.l	line_3145-code
	dc.w	$0c4a
	dc.l	line_3145-code
	dc.w	$0c4b
	dc.l	line_3145-code
	dc.w	$0c4c
	dc.l	line_3148-code
	dc.w	$0c4d
	dc.l	line_3149-code
	dc.w	$0c4e
	dc.l	line_3150-code
	dc.w	$0c4f
	dc.l	line_3151-code
	dc.w	$0c50
	dc.l	line_3152-code
	dc.w	$0c51
	dc.l	line_3153-code
	dc.w	$0c52
	dc.l	line_3154-code
	dc.w	$0c53
	dc.l	line_3155-code
	dc.w	$0c54
	dc.l	line_3155-code
	dc.w	$0c55
	dc.l	line_3157-code
	dc.w	$0c56
	dc.l	line_3158-code
	dc.w	$0c57
	dc.l	line_3159-code
	dc.w	$0c58
	dc.l	line_3160-code
	dc.w	$0c59
	dc.l	line_3160-code
	dc.w	$0c5a
	dc.l	line_3162-code
	dc.w	$0c5b
	dc.l	line_3163-code
	dc.w	$0c5c
	dc.l	line_3164-code
	dc.w	$0c5d
	dc.l	line_3165-code
	dc.w	$0c5e
	dc.l	line_3165-code
	dc.w	$0c5f
	dc.l	line_3167-code
	dc.w	$0c60
	dc.l	line_3168-code
	dc.w	$0c61
	dc.l	line_3169-code
	dc.w	$0c62
	dc.l	line_3170-code
	dc.w	$0c63
	dc.l	line_3170-code
	dc.w	$0c64
	dc.l	line_3172-code
	dc.w	$0c65
	dc.l	line_3173-code
	dc.w	$0c66
	dc.l	line_3174-code
	dc.w	$0c67
	dc.l	line_3175-code
	dc.w	$0c68
	dc.l	line_3176-code
	dc.w	$0c69
	dc.l	line_3176-code
	dc.w	$0c6a
	dc.l	line_3178-code
	dc.w	$0c6b
	dc.l	line_3179-code
	dc.w	$0c6c
	dc.l	line_3180-code
	dc.w	$0c6d
	dc.l	line_3181-code
	dc.w	$0c6e
	dc.l	line_3182-code
	dc.w	$0c6f
	dc.l	line_3183-code
	dc.w	$0c70
	dc.l	line_3184-code
	dc.w	$0c71
	dc.l	line_3184-code
	dc.w	$0c72
	dc.l	line_3186-code
	dc.w	$0c73
	dc.l	line_3186-code
	dc.w	$0c74
	dc.l	line_3188-code
	dc.w	$0c75
	dc.l	line_3189-code
	dc.w	$0c76
	dc.l	line_3190-code
	dc.w	$0c77
	dc.l	line_3191-code
	dc.w	$0c78
	dc.l	line_3192-code
	dc.w	$0c79
	dc.l	line_3193-code
	dc.w	$0c7a
	dc.l	line_3194-code
	dc.w	$0c7b
	dc.l	line_3195-code
	dc.w	$0c7c
	dc.l	line_3196-code
	dc.w	$0c7d
	dc.l	line_3197-code
	dc.w	$0c7e
	dc.l	line_3198-code
	dc.w	$0c7f
	dc.l	line_3199-code
	dc.w	$0c80
	dc.l	line_3200-code
	dc.w	$0c81
	dc.l	line_3200-code
	dc.w	$0c82
	dc.l	line_3202-code
	dc.w	$0c83
	dc.l	line_3203-code
	dc.w	$0c84
	dc.l	line_3203-code
	dc.w	$0c85
	dc.l	line_3205-code
	dc.w	$0c86
	dc.l	line_3206-code
	dc.w	$0c87
	dc.l	line_3207-code
	dc.w	$0c88
	dc.l	line_3208-code
	dc.w	$0c89
	dc.l	line_3209-code
	dc.w	$0c8a
	dc.l	line_3210-code
	dc.w	$0c8b
	dc.l	line_3211-code
	dc.w	$0c8c
	dc.l	line_3212-code
	dc.w	$0c8d
	dc.l	line_3213-code
	dc.w	$0c8e
	dc.l	line_3214-code
	dc.w	$0c8f
	dc.l	line_3215-code
	dc.w	$0c90
	dc.l	line_3216-code
	dc.w	$0c91
	dc.l	line_3217-code
	dc.w	$0c92
	dc.l	line_3218-code
	dc.w	$0c93
	dc.l	line_3219-code
	dc.w	$0c94
	dc.l	line_3220-code
	dc.w	$0c95
	dc.l	line_3221-code
	dc.w	$0c96
	dc.l	line_3222-code
	dc.w	$0c97
	dc.l	line_3223-code
	dc.w	$0c98
	dc.l	line_3224-code
	dc.w	$0c99
	dc.l	line_3225-code
	dc.w	$0c9a
	dc.l	line_3226-code
	dc.w	$0c9b
	dc.l	line_3227-code
	dc.w	$0c9c
	dc.l	line_3228-code
	dc.w	$0c9d
	dc.l	line_3229-code
	dc.w	$0c9e
	dc.l	line_3230-code
	dc.w	$0c9f
	dc.l	line_3231-code
	dc.w	$0ca0
	dc.l	line_3232-code
	dc.w	$0ca1
	dc.l	line_3233-code
	dc.w	$0ca2
	dc.l	line_3234-code
	dc.w	$0ca3
	dc.l	line_3235-code
	dc.w	$0ca4
	dc.l	line_3236-code
	dc.w	$0ca5
	dc.l	line_3237-code
	dc.w	$0ca6
	dc.l	line_3238-code
	dc.w	$0ca7
	dc.l	line_3239-code
	dc.w	$0ca8
	dc.l	line_3240-code
	dc.w	$0ca9
	dc.l	line_3241-code
	dc.w	$0caa
	dc.l	line_3242-code
	dc.w	$0cab
	dc.l	line_3243-code
	dc.w	$0cac
	dc.l	line_3243-code
	dc.w	$0cad
	dc.l	line_3245-code
	dc.w	$0cae
	dc.l	line_3245-code
	dc.w	$0caf
	dc.l	line_3245-code
	dc.w	$0cb0
	dc.l	line_3248-code
	dc.w	$0cb1
	dc.l	line_3249-code
	dc.w	$0cb2
	dc.l	line_3250-code
	dc.w	$0cb3
	dc.l	line_3251-code
	dc.w	$0cb4
	dc.l	line_3252-code
	dc.w	$0cb5
	dc.l	line_3253-code
	dc.w	$0cb6
	dc.l	line_3254-code
	dc.w	$0cb7
	dc.l	line_3255-code
	dc.w	$0cb8
	dc.l	line_3256-code
	dc.w	$0cb9
	dc.l	line_3257-code
	dc.w	$0cba
	dc.l	line_3258-code
	dc.w	$0cbb
	dc.l	line_3259-code
	dc.w	$0cbc
	dc.l	line_3260-code
	dc.w	$0cbd
	dc.l	line_3261-code
	dc.w	$0cbe
	dc.l	line_3262-code
	dc.w	$0cbf
	dc.l	line_3263-code
	dc.w	$0cc0
	dc.l	line_3264-code
	dc.w	$0cc1
	dc.l	line_3265-code
	dc.w	$0cc2
	dc.l	line_3266-code
	dc.w	$0cc3
	dc.l	line_3267-code
	dc.w	$0cc4
	dc.l	line_3268-code
	dc.w	$0cc5
	dc.l	line_3269-code
	dc.w	$0cc6
	dc.l	line_3269-code
	dc.w	$0cc7
	dc.l	line_3269-code
	dc.w	$0cc8
	dc.l	line_3272-code
	dc.w	$0cc9
	dc.l	line_3273-code
	dc.w	$0cca
	dc.l	line_3274-code
	dc.w	$0ccb
	dc.l	line_3275-code
	dc.w	$0ccc
	dc.l	line_3276-code
	dc.w	$0ccd
	dc.l	line_3277-code
	dc.w	$0cce
	dc.l	line_3277-code
	dc.w	$0ccf
	dc.l	line_3279-code
	dc.w	$0cd0
	dc.l	line_3279-code
	dc.w	$0cd1
	dc.l	line_3281-code
	dc.w	$0cd2
	dc.l	line_3282-code
	dc.w	$0cd3
	dc.l	line_3283-code
	dc.w	$0cd4
	dc.l	line_3284-code
	dc.w	$0cd5
	dc.l	line_3285-code
	dc.w	$0cd6
	dc.l	line_3286-code
	dc.w	$0cd7
	dc.l	line_3287-code
	dc.w	$0cd8
	dc.l	line_3288-code
	dc.w	$0cd9
	dc.l	line_3289-code
	dc.w	$0cda
	dc.l	line_3290-code
	dc.w	$0cdb
	dc.l	line_3291-code
	dc.w	$0cdc
	dc.l	line_3292-code
	dc.w	$0cdd
	dc.l	line_3293-code
	dc.w	$0cde
	dc.l	line_3294-code
	dc.w	$0cdf
	dc.l	line_3295-code
	dc.w	$0ce0
	dc.l	line_3296-code
	dc.w	$0ce1
	dc.l	line_3297-code
	dc.w	$0ce2
	dc.l	line_3298-code
	dc.w	$0ce3
	dc.l	line_3299-code
	dc.w	$0ce4
	dc.l	line_3300-code
	dc.w	$0ce5
	dc.l	line_3301-code
	dc.w	$0ce6
	dc.l	line_3301-code
	dc.w	$0ce7
	dc.l	line_3301-code
	dc.w	$0ce8
	dc.l	line_3301-code
	dc.w	$0ce9
	dc.l	line_3301-code
	dc.w	$0cea
	dc.l	line_3301-code
	dc.w	$0ceb
	dc.l	line_3301-code
	dc.w	$0cec
	dc.l	line_3301-code
	dc.w	$0ced
	dc.l	line_3301-code
	dc.w	$0cee
	dc.l	line_3301-code
	dc.w	$0cef
	dc.l	line_3301-code
	dc.w	$0cf0
	dc.l	line_3301-code
	dc.w	$0cf1
	dc.l	line_3301-code
	dc.w	$0cf2
	dc.l	line_3301-code
	dc.w	$0cf3
	dc.l	line_3301-code
	dc.w	$0cf4
	dc.l	line_3301-code
	dc.w	$0cf5
	dc.l	line_3301-code
	dc.w	$0cf6
	dc.l	line_3301-code
	dc.w	$0cf7
	dc.l	line_3301-code
	dc.w	$0cf8
	dc.l	line_3301-code
	dc.w	$0cf9
	dc.l	line_3301-code
	dc.w	$0cfa
	dc.l	line_3301-code
	dc.w	$0cfb
	dc.l	line_3301-code
	dc.w	$0cfc
	dc.l	line_3324-code
	dc.w	$0cfd
	dc.l	line_3325-code
	dc.w	$0cfe
	dc.l	line_3326-code
	dc.w	$0cff
	dc.l	line_3327-code
	dc.w	$0d00
	dc.l	line_3328-code
	dc.w	$0d01
	dc.l	line_3329-code
	dc.w	$0d02
	dc.l	line_3329-code
	dc.w	$0d03
	dc.l	line_3331-code
	dc.w	$0d04
	dc.l	line_3332-code
	dc.w	$0d05
	dc.l	line_3333-code
	dc.w	$0d06
	dc.l	line_3334-code
	dc.w	$0d07
	dc.l	line_3335-code
	dc.w	$0d08
	dc.l	line_3336-code
	dc.w	$0d09
	dc.l	line_3336-code
	dc.w	$0d0a
	dc.l	line_3338-code
	dc.w	$0d0b
	dc.l	line_3338-code
	dc.w	$0d0c
	dc.l	line_3340-code
	dc.w	$0d0d
	dc.l	line_3341-code
	dc.w	$0d0e
	dc.l	line_3342-code
	dc.w	$0d0f
	dc.l	line_3343-code
	dc.w	$0d10
	dc.l	line_3344-code
	dc.w	$0d11
	dc.l	line_3344-code
	dc.w	$0d12
	dc.l	line_3346-code
	dc.w	$0d13
	dc.l	line_3347-code
	dc.w	$0d14
	dc.l	line_3348-code
	dc.w	$0d15
	dc.l	line_3349-code
	dc.w	$0d16
	dc.l	line_3350-code
	dc.w	$0d17
	dc.l	line_3350-code
	dc.w	$0d18
	dc.l	line_3352-code
	dc.w	$0d19
	dc.l	line_3353-code
	dc.w	$0d1a
	dc.l	line_3353-code
	dc.w	$0d1b
	dc.l	line_3353-code
	dc.w	$0d1c
	dc.l	line_3356-code
	dc.w	$0d1d
	dc.l	line_3357-code
	dc.w	$0d1e
	dc.l	line_3358-code
	dc.w	$0d1f
	dc.l	line_3359-code
	dc.w	$0d20
	dc.l	line_3359-code
	dc.w	$0d21
	dc.l	line_3361-code
	dc.w	$0d22
	dc.l	line_3362-code
	dc.w	$0d23
	dc.l	line_3363-code
	dc.w	$0d24
	dc.l	line_3363-code
	dc.w	$0d25
	dc.l	line_3363-code
	dc.w	$0d26
	dc.l	line_3366-code
	dc.w	$0d27
	dc.l	line_3367-code
	dc.w	$0d28
	dc.l	line_3368-code
	dc.w	$0d29
	dc.l	line_3369-code
	dc.w	$0d2a
	dc.l	line_3369-code
	dc.w	$0d2b
	dc.l	line_3369-code
	dc.w	$0d2c
	dc.l	line_3372-code
	dc.w	$0d2d
	dc.l	line_3372-code
	dc.w	$0d2e
	dc.l	line_3374-code
	dc.w	$0d2f
	dc.l	line_3375-code
	dc.w	$0d30
	dc.l	line_3376-code
	dc.w	$0d31
	dc.l	line_3377-code
	dc.w	$0d32
	dc.l	line_3378-code
	dc.w	$0d33
	dc.l	line_3379-code
	dc.w	$0d34
	dc.l	line_3379-code
	dc.w	$0d35
	dc.l	line_3381-code
	dc.w	$0d36
	dc.l	line_3381-code
	dc.w	$0d37
	dc.l	line_3383-code
	dc.w	$0d38
	dc.l	line_3384-code
	dc.w	$0d39
	dc.l	line_3384-code
	dc.w	$0d3a
	dc.l	line_3386-code
	dc.w	$0d3b
	dc.l	line_3387-code
	dc.w	$0d3c
	dc.l	PARMLIST-code
	dc.w	$0d3d
	dc.l	PARMLIST-code
	dc.w	$0d3e
	dc.l	line_3390-code
	dc.w	$0d3f
	dc.l	line_3391-code
	dc.w	$0d40
	dc.l	line_3391-code
	dc.w	$0d41
	dc.l	line_3393-code
	dc.w	$0d42
	dc.l	line_3394-code
	dc.w	$0d43
	dc.l	line_3395-code
	dc.w	$0d44
	dc.l	line_3396-code
	dc.w	$0d45
	dc.l	line_3397-code
	dc.w	$0d46
	dc.l	line_3398-code
	dc.w	$0d47
	dc.l	line_3399-code
	dc.w	$0d48
	dc.l	line_3400-code
	dc.w	$0d49
	dc.l	line_3401-code
	dc.w	$0d4a
	dc.l	line_3402-code
	dc.w	$0d4b
	dc.l	line_3403-code
	dc.w	$0d4c
	dc.l	line_3403-code
	dc.w	$0d4d
	dc.l	line_3405-code
	dc.w	$0d4e
	dc.l	line_3406-code
	dc.w	$0d4f
	dc.l	line_3407-code
	dc.w	$0d50
	dc.l	line_3407-code
	dc.w	$0d51
	dc.l	line_3407-code
	dc.w	$0d52
	dc.l	line_3407-code
	dc.w	$0d53
	dc.l	line_3411-code
	dc.w	$0d54
	dc.l	line_3412-code
	dc.w	$0d55
	dc.l	line_3413-code
	dc.w	$0d56
	dc.l	line_3414-code
	dc.w	$0d57
	dc.l	line_3415-code
	dc.w	$0d58
	dc.l	line_3416-code
	dc.w	$0d59
	dc.l	line_3417-code
	dc.w	$0d5a
	dc.l	line_3417-code
	dc.w	$0d5b
	dc.l	line_3417-code
	dc.w	$0d5c
	dc.l	line_3420-code
	dc.w	$0d5d
	dc.l	line_3421-code
	dc.w	$0d5e
	dc.l	line_3422-code
	dc.w	$0d5f
	dc.l	line_3423-code
	dc.w	$0d60
	dc.l	line_3424-code
	dc.w	$0d61
	dc.l	line_3425-code
	dc.w	$0d62
	dc.l	line_3426-code
	dc.w	$0d63
	dc.l	line_3427-code
	dc.w	$0d64
	dc.l	line_3428-code
	dc.w	$0d65
	dc.l	line_3429-code
	dc.w	$0d66
	dc.l	line_3430-code
	dc.w	$0d67
	dc.l	line_3431-code
	dc.w	$0d68
	dc.l	line_3432-code
	dc.w	$0d69
	dc.l	line_3433-code
	dc.w	$0d6a
	dc.l	line_3434-code
	dc.w	$0d6b
	dc.l	line_3435-code
	dc.w	$0d6c
	dc.l	line_3436-code
	dc.w	$0d6d
	dc.l	line_3437-code
	dc.w	$0d6e
	dc.l	line_3438-code
	dc.w	$0d6f
	dc.l	line_3439-code
	dc.w	$0d70
	dc.l	line_3440-code
	dc.w	$0d71
	dc.l	line_3441-code
	dc.w	$0d72
	dc.l	line_3442-code
	dc.w	$0d73
	dc.l	line_3443-code
	dc.w	$0d74
	dc.l	line_3444-code
	dc.w	$0d75
	dc.l	line_3445-code
	dc.w	$0d76
	dc.l	line_3446-code
	dc.w	$0d77
	dc.l	line_3447-code
	dc.w	$0d78
	dc.l	line_3448-code
	dc.w	$0d79
	dc.l	line_3449-code
	dc.w	$0d7a
	dc.l	line_3450-code
	dc.w	$0d7b
	dc.l	line_3451-code
	dc.w	$0d7c
	dc.l	line_3452-code
	dc.w	$0d7d
	dc.l	line_3453-code
	dc.w	$0d7e
	dc.l	line_3454-code
	dc.w	$0d7f
	dc.l	line_3455-code
	dc.w	$0d80
	dc.l	line_3456-code
	dc.w	$0d81
	dc.l	line_3457-code
	dc.w	$0d82
	dc.l	line_3458-code
	dc.w	$0d83
	dc.l	line_3459-code
	dc.w	$0d84
	dc.l	line_3460-code
	dc.w	$0d85
	dc.l	line_3461-code
	dc.w	$0d86
	dc.l	line_3462-code
	dc.w	$0d87
	dc.l	line_3463-code
	dc.w	$0d88
	dc.l	line_3464-code
	dc.w	$0d89
	dc.l	line_3465-code
	dc.w	$0d8a
	dc.l	line_3466-code
	dc.w	$0d8b
	dc.l	line_3467-code
	dc.w	$0d8c
	dc.l	line_3468-code
	dc.w	$0d8d
	dc.l	line_3469-code
	dc.w	$0d8e
	dc.l	line_3470-code
	dc.w	$0d8f
	dc.l	line_3471-code
	dc.w	$0d90
	dc.l	line_3472-code
	dc.w	$0d91
	dc.l	line_3473-code
	dc.w	$0d92
	dc.l	line_3474-code
	dc.w	$0d93
	dc.l	line_3475-code
	dc.w	$0d94
	dc.l	line_3476-code
	dc.w	$0d95
	dc.l	line_3477-code
	dc.w	$0d96
	dc.l	line_3478-code
	dc.w	$0d97
	dc.l	line_3478-code
	dc.w	$0d98
	dc.l	line_3480-code
	dc.w	$0d99
	dc.l	line_3481-code
	dc.w	$0d9a
	dc.l	line_3482-code
	dc.w	$0d9b
	dc.l	line_3483-code
	dc.w	$0d9c
	dc.l	line_3484-code
	dc.w	$0d9d
	dc.l	line_3485-code
	dc.w	$0d9e
	dc.l	line_3486-code
	dc.w	$0d9f
	dc.l	line_3487-code
	dc.w	$0da0
	dc.l	line_3488-code
	dc.w	$0da1
	dc.l	line_3489-code
	dc.w	$0da2
	dc.l	line_3490-code
	dc.w	$0da3
	dc.l	line_3491-code
	dc.w	$0da4
	dc.l	line_3492-code
	dc.w	$0da5
	dc.l	line_3493-code
	dc.w	$0da6
	dc.l	line_3494-code
	dc.w	$0da7
	dc.l	line_3495-code
	dc.w	$0da8
	dc.l	line_3496-code
	dc.w	$0da9
	dc.l	line_3497-code
	dc.w	$0daa
	dc.l	line_3498-code
	dc.w	$0dab
	dc.l	line_3499-code
	dc.w	$0dac
	dc.l	line_3500-code
	dc.w	$0dad
	dc.l	line_3501-code
	dc.w	$0dae
	dc.l	line_3502-code
	dc.w	$0daf
	dc.l	line_3503-code
	dc.w	$0db0
	dc.l	line_3503-code
	dc.w	$0db1
	dc.l	line_3505-code
	dc.w	$0db2
	dc.l	line_3506-code
	dc.w	$0db3
	dc.l	line_3507-code
	dc.w	$0db4
	dc.l	line_3508-code
	dc.w	$0db5
	dc.l	line_3509-code
	dc.w	$0db6
	dc.l	line_3510-code
	dc.w	$0db7
	dc.l	line_3511-code
	dc.w	$0db8
	dc.l	line_3512-code
	dc.w	$0db9
	dc.l	line_3512-code
	dc.w	$0dba
	dc.l	line_3514-code
	dc.w	$0dbb
	dc.l	line_3515-code
	dc.w	$0dbc
	dc.l	line_3516-code
	dc.w	$0dbd
	dc.l	line_3517-code
	dc.w	$0dbe
	dc.l	line_3518-code
	dc.w	$0dbf
	dc.l	line_3519-code
	dc.w	$0dc0
	dc.l	line_3520-code
	dc.w	$0dc1
	dc.l	line_3520-code
	dc.w	$0dc2
	dc.l	line_3522-code
	dc.w	$0dc3
	dc.l	line_3523-code
	dc.w	$0dc4
	dc.l	line_3524-code
	dc.w	$0dc5
	dc.l	line_3525-code
	dc.w	$0dc6
	dc.l	line_3526-code
	dc.w	$0dc7
	dc.l	IMMADD-code
	dc.w	$0dc8
	dc.l	IMMADD-code
	dc.w	$0dc9
	dc.l	line_3529-code
	dc.w	$0dca
	dc.l	line_3530-code
	dc.w	$0dcb
	dc.l	line_3530-code
	dc.w	$0dcc
	dc.l	line_3532-code
	dc.w	$0dcd
	dc.l	line_3533-code
	dc.w	$0dce
	dc.l	line_3534-code
	dc.w	$0dcf
	dc.l	line_3535-code
	dc.w	$0dd0
	dc.l	line_3536-code
	dc.w	$0dd1
	dc.l	line_3536-code
	dc.w	$0dd2
	dc.l	line_3538-code
	dc.w	$0dd3
	dc.l	line_3539-code
	dc.w	$0dd4
	dc.l	line_3540-code
	dc.w	$0dd5
	dc.l	line_3541-code
	dc.w	$0dd6
	dc.l	line_3542-code
	dc.w	$0dd7
	dc.l	line_3543-code
	dc.w	$0dd8
	dc.l	line_3544-code
	dc.w	$0dd9
	dc.l	line_3544-code
	dc.w	$0dda
	dc.l	line_3546-code
	dc.w	$0ddb
	dc.l	line_3547-code
	dc.w	$0ddc
	dc.l	line_3548-code
	dc.w	$0ddd
	dc.l	line_3549-code
	dc.w	$0dde
	dc.l	line_3550-code
	dc.w	$0ddf
	dc.l	IMMSUB-code
	dc.w	$0de0
	dc.l	IMMSUB-code
	dc.w	$0de1
	dc.l	line_3553-code
	dc.w	$0de2
	dc.l	line_3554-code
	dc.w	$0de3
	dc.l	line_3554-code
	dc.w	$0de4
	dc.l	line_3556-code
	dc.w	$0de5
	dc.l	line_3557-code
	dc.w	$0de6
	dc.l	line_3558-code
	dc.w	$0de7
	dc.l	line_3559-code
	dc.w	$0de8
	dc.l	line_3560-code
	dc.w	$0de9
	dc.l	line_3561-code
	dc.w	$0dea
	dc.l	line_3562-code
	dc.w	$0deb
	dc.l	line_3562-code
	dc.w	$0dec
	dc.l	line_3564-code
	dc.w	$0ded
	dc.l	line_3565-code
	dc.w	$0dee
	dc.l	line_3566-code
	dc.w	$0def
	dc.l	line_3567-code
	dc.w	$0df0
	dc.l	line_3568-code
	dc.w	$0df1
	dc.l	line_3568-code
	dc.w	$0df2
	dc.l	line_3570-code
	dc.w	$0df3
	dc.l	line_3571-code
	dc.w	$0df4
	dc.l	line_3572-code
	dc.w	$0df5
	dc.l	line_3573-code
	dc.w	$0df6
	dc.l	line_3574-code
	dc.w	$0df7
	dc.l	line_3575-code
	dc.w	$0df8
	dc.l	line_3576-code
	dc.w	$0df9
	dc.l	line_3577-code
	dc.w	$0dfa
	dc.l	line_3578-code
	dc.w	$0dfb
	dc.l	line_3579-code
	dc.w	$0dfc
	dc.l	line_3580-code
	dc.w	$0dfd
	dc.l	line_3581-code
	dc.w	$0dfe
	dc.l	line_3582-code
	dc.w	$0dff
	dc.l	line_3583-code
	dc.w	$0e00
	dc.l	line_3584-code
	dc.w	$0e01
	dc.l	line_3585-code
	dc.w	$0e02
	dc.l	line_3586-code
	dc.w	$0e03
	dc.l	line_3587-code
	dc.w	$0e04
	dc.l	line_3588-code
	dc.w	$0e05
	dc.l	line_3589-code
	dc.w	$0e06
	dc.l	line_3590-code
	dc.w	$0e07
	dc.l	line_3591-code
	dc.w	$0e08
	dc.l	line_3592-code
	dc.w	$0e09
	dc.l	line_3593-code
	dc.w	$0e0a
	dc.l	line_3594-code
	dc.w	$0e0b
	dc.l	line_3595-code
	dc.w	$0e0c
	dc.l	line_3596-code
	dc.w	$0e0d
	dc.l	line_3597-code
	dc.w	$0e0e
	dc.l	line_3598-code
	dc.w	$0e0f
	dc.l	line_3599-code
	dc.w	$0e10
	dc.l	line_3600-code
	dc.w	$0e11
	dc.l	line_3601-code
	dc.w	$0e12
	dc.l	line_3602-code
	dc.w	$0e13
	dc.l	line_3603-code
	dc.w	$0e14
	dc.l	line_3604-code
	dc.w	$0e15
	dc.l	line_3604-code
	dc.w	$0e16
	dc.l	line_3606-code
	dc.w	$0e17
	dc.l	line_3607-code
	dc.w	$0e18
	dc.l	line_3608-code
	dc.w	$0e19
	dc.l	line_3609-code
	dc.w	$0e1a
	dc.l	line_3610-code
	dc.w	$0e1b
	dc.l	line_3611-code
	dc.w	$0e1c
	dc.l	line_3612-code
	dc.w	$0e1d
	dc.l	line_3613-code
	dc.w	$0e1e
	dc.l	line_3614-code
	dc.w	$0e1f
	dc.l	line_3615-code
	dc.w	$0e20
	dc.l	line_3616-code
	dc.w	$0e21
	dc.l	line_3617-code
	dc.w	$0e22
	dc.l	line_3618-code
	dc.w	$0e23
	dc.l	line_3619-code
	dc.w	$0e24
	dc.l	line_3620-code
	dc.w	$0e25
	dc.l	line_3621-code
	dc.w	$0e26
	dc.l	line_3622-code
	dc.w	$0e27
	dc.l	line_3623-code
	dc.w	$0e28
	dc.l	line_3624-code
	dc.w	$0e29
	dc.l	line_3625-code
	dc.w	$0e2a
	dc.l	line_3626-code
	dc.w	$0e2b
	dc.l	line_3626-code
	dc.w	$0e2c
	dc.l	line_3628-code
	dc.w	$0e2d
	dc.l	line_3629-code
	dc.w	$0e2e
	dc.l	line_3630-code
	dc.w	$0e2f
	dc.l	line_3631-code
	dc.w	$0e30
	dc.l	line_3632-code
	dc.w	$0e31
	dc.l	line_3633-code
	dc.w	$0e32
	dc.l	line_3634-code
	dc.w	$0e33
	dc.l	line_3635-code
	dc.w	$0e34
	dc.l	line_3635-code
	dc.w	$0e35
	dc.l	line_3637-code
	dc.w	$0e36
	dc.l	line_3638-code
	dc.w	$0e37
	dc.l	line_3639-code
	dc.w	$0e38
	dc.l	line_3639-code
	dc.w	$0e39
	dc.l	line_3641-code
	dc.w	$0e3a
	dc.l	line_3642-code
	dc.w	$0e3b
	dc.l	line_3643-code
	dc.w	$0e3c
	dc.l	line_3644-code
	dc.w	$0e3d
	dc.l	line_3645-code
	dc.w	$0e3e
	dc.l	line_3646-code
	dc.w	$0e3f
	dc.l	line_3647-code
	dc.w	$0e40
	dc.l	line_3647-code
	dc.w	$0e41
	dc.l	line_3649-code
	dc.w	$0e42
	dc.l	line_3650-code
	dc.w	$0e43
	dc.l	line_3651-code
	dc.w	$0e44
	dc.l	line_3652-code
	dc.w	$0e45
	dc.l	line_3652-code
	dc.w	$0e46
	dc.l	line_3654-code
	dc.w	$0e47
	dc.l	line_3655-code
	dc.w	$0e48
	dc.l	line_3655-code
	dc.w	$0e49
	dc.l	line_3655-code
	dc.w	$0e4a
	dc.l	line_3655-code
	dc.w	$0e4b
	dc.l	EXTENDED-code
	dc.w	$0e4c
	dc.l	EXTENDED-code
	dc.w	$0e4d
	dc.l	line_3661-code
	dc.w	$0e4e
	dc.l	line_3662-code
	dc.w	$0e4f
	dc.l	line_3663-code
	dc.w	$0e50
	dc.l	line_3664-code
	dc.w	$0e51
	dc.l	line_3665-code
	dc.w	$0e52
	dc.l	line_3666-code
	dc.w	$0e53
	dc.l	line_3667-code
	dc.w	$0e54
	dc.l	line_3668-code
	dc.w	$0e55
	dc.l	line_3669-code
	dc.w	$0e56
	dc.l	line_3670-code
	dc.w	$0e57
	dc.l	line_3671-code
	dc.w	$0e58
	dc.l	line_3672-code
	dc.w	$0e59
	dc.l	line_3672-code
	dc.w	$0e5a
	dc.l	line_3674-code
	dc.w	$0e5b
	dc.l	line_3675-code
	dc.w	$0e5c
	dc.l	line_3676-code
	dc.w	$0e5d
	dc.l	line_3677-code
	dc.w	$0e5e
	dc.l	line_3677-code
	dc.w	$0e5f
	dc.l	line_3677-code
	dc.w	$0e60
	dc.l	line_3677-code
	dc.w	$0e61
	dc.l	line_3677-code
	dc.w	$0e62
	dc.l	line_3682-code
	dc.w	$0e63
	dc.l	line_3682-code
	dc.w	$0e64
	dc.l	line_3684-code
	dc.w	$0e65
	dc.l	line_3684-code
	dc.w	$0e66
	dc.l	line_3686-code
	dc.w	$0e67
	dc.l	line_3687-code
	dc.w	$0e68
	dc.l	line_3687-code
	dc.w	$0e69
	dc.l	line_3689-code
	dc.w	$0e6a
	dc.l	line_3689-code
	dc.w	$0e6b
	dc.l	line_3691-code
	dc.w	$0e6c
	dc.l	line_3691-code
	dc.w	$0e6d
	dc.l	line_3693-code
	dc.w	$0e6e
	dc.l	line_3693-code
	dc.w	$0e6f
	dc.l	line_3695-code
	dc.w	$0e70
	dc.l	line_3695-code
	dc.w	$0e71
	dc.l	line_3697-code
	dc.w	$0e72
	dc.l	line_3697-code
	dc.w	$0e73
	dc.l	line_3697-code
	dc.w	$0e74
	dc.l	line_3697-code
	dc.w	$0e75
	dc.l	line_3701-code
	dc.w	$0e76
	dc.l	line_3702-code
	dc.w	$0e77
	dc.l	line_3703-code
	dc.w	$0e78
	dc.l	line_3703-code
	dc.w	$0e79
	dc.l	line_3703-code
	dc.w	$0e7a
	dc.l	line_3703-code
	dc.w	$0e7b
	dc.l	line_3703-code
	dc.w	$0e7c
	dc.l	line_3708-code
	dc.w	$0e7d
	dc.l	line_3709-code
	dc.w	$0e7e
	dc.l	line_3709-code
	dc.w	$0e7f
	dc.l	line_3709-code
	dc.w	$0e80
	dc.l	line_3709-code
	dc.w	$0e81
	dc.l	line_3713-code
	dc.w	$0e82
	dc.l	line_3714-code
	dc.w	$0e83
	dc.l	line_3715-code
	dc.w	$0e84
	dc.l	line_3716-code
	dc.w	$0e85
	dc.l	line_3717-code
	dc.w	$0e86
	dc.l	line_3718-code
	dc.w	$0e87
	dc.l	line_3718-code
	dc.w	$0e88
	dc.l	line_3720-code
	dc.w	$0e89
	dc.l	line_3721-code
	dc.w	$0e8a
	dc.l	line_3722-code
	dc.w	$0e8b
	dc.l	line_3723-code
	dc.w	$0e8c
	dc.l	line_3724-code
	dc.w	$0e8d
	dc.l	line_3725-code
	dc.w	$0e8e
	dc.l	line_3726-code
	dc.w	$0e8f
	dc.l	line_3727-code
	dc.w	$0e90
	dc.l	line_3727-code
	dc.w	$0e91
	dc.l	line_3727-code
	dc.w	$0e92
	dc.l	line_3727-code
	dc.w	$0e93
	dc.l	line_3727-code
	dc.w	$0e94
	dc.l	line_3727-code
	dc.w	$0e95
	dc.l	line_3727-code
	dc.w	$0e96
	dc.l	line_3727-code
	dc.w	$0e97
	dc.l	line_3735-code
	dc.w	$0e98
	dc.l	line_3736-code
	dc.w	$0e99
	dc.l	line_3737-code
	dc.w	$0e9a
	dc.l	line_3738-code
	dc.w	$0e9b
	dc.l	line_3739-code
	dc.w	$0e9c
	dc.l	line_3740-code
	dc.w	$0e9d
	dc.l	line_3741-code
	dc.w	$0e9e
	dc.l	line_3742-code
	dc.w	$0e9f
	dc.l	line_3743-code
	dc.w	$0ea0
	dc.l	line_3744-code
	dc.w	$0ea1
	dc.l	line_3745-code
	dc.w	$0ea2
	dc.l	line_3746-code
	dc.w	$0ea3
	dc.l	line_3747-code
	dc.w	$0ea4
	dc.l	line_3748-code
	dc.w	$0ea5
	dc.l	line_3749-code
	dc.w	$0ea6
	dc.l	line_3750-code
	dc.w	$0ea7
	dc.l	line_3751-code
	dc.w	$0ea8
	dc.l	line_3752-code
	dc.w	$0ea9
	dc.l	line_3753-code
	dc.w	$0eaa
	dc.l	line_3754-code
	dc.w	$0eab
	dc.l	line_3755-code
	dc.w	$0eac
	dc.l	line_3756-code
	dc.w	$0ead
	dc.l	line_3757-code
	dc.w	$0eae
	dc.l	line_3758-code
	dc.w	$0eaf
	dc.l	line_3759-code
	dc.w	$0eb0
	dc.l	line_3760-code
	dc.w	$0eb1
	dc.l	line_3761-code
	dc.w	$0eb2
	dc.l	line_3762-code
	dc.w	$0eb3
	dc.l	line_3763-code
	dc.w	$0eb4
	dc.l	line_3764-code
	dc.w	$0eb5
	dc.l	line_3765-code
	dc.w	$0eb6
	dc.l	line_3766-code
	dc.w	$0eb7
	dc.l	line_3767-code
	dc.w	$0eb8
	dc.l	line_3768-code
	dc.w	$0eb9
	dc.l	line_3769-code
	dc.w	$0eba
	dc.l	line_3770-code
	dc.w	$0ebb
	dc.l	line_3771-code
	dc.w	$0ebc
	dc.l	line_3772-code
	dc.w	$0ebd
	dc.l	line_3773-code
	dc.w	$0ebe
	dc.l	line_3774-code
	dc.w	$0ebf
	dc.l	line_3775-code
	dc.w	$0ec0
	dc.l	line_3776-code
	dc.w	$0ec1
	dc.l	line_3777-code
	dc.w	$0ec2
	dc.l	line_3777-code
	dc.w	$0ec3
	dc.l	line_3779-code
	dc.w	$0ec4
	dc.l	line_3780-code
	dc.w	$0ec5
	dc.l	line_3781-code
	dc.w	$0ec6
	dc.l	line_3782-code
	dc.w	$0ec7
	dc.l	line_3783-code
	dc.w	$0ec8
	dc.l	line_3784-code
	dc.w	$0ec9
	dc.l	line_3785-code
	dc.w	$0eca
	dc.l	line_3786-code
	dc.w	$0ecb
	dc.l	line_3787-code
	dc.w	$0ecc
	dc.l	line_3788-code
	dc.w	$0ecd
	dc.l	line_3789-code
	dc.w	$0ece
	dc.l	line_3790-code
	dc.w	$0ecf
	dc.l	line_3791-code
	dc.w	$0ed0
	dc.l	line_3792-code
	dc.w	$0ed1
	dc.l	line_3793-code
	dc.w	$0ed2
	dc.l	line_3793-code
	dc.w	$0ed3
	dc.l	line_3793-code
	dc.w	$0ed4
	dc.l	line_3796-code
	dc.w	$0ed5
	dc.l	line_3797-code
	dc.w	$0ed6
	dc.l	line_3798-code
	dc.w	$0ed7
	dc.l	line_3799-code
	dc.w	$0ed8
	dc.l	line_3800-code
	dc.w	$0ed9
	dc.l	line_3801-code
	dc.w	$0eda
	dc.l	line_3802-code
	dc.w	$0edb
	dc.l	line_3803-code
	dc.w	$0edc
	dc.l	line_3804-code
	dc.w	$0edd
	dc.l	line_3805-code
	dc.w	$0ede
	dc.l	line_3806-code
	dc.w	$0edf
	dc.l	line_3807-code
	dc.w	$0ee0
	dc.l	line_3808-code
	dc.w	$0ee1
	dc.l	line_3809-code
	dc.w	$0ee2
	dc.l	line_3810-code
	dc.w	$0ee3
	dc.l	line_3811-code
	dc.w	$0ee4
	dc.l	line_3812-code
	dc.w	$0ee5
	dc.l	line_3812-code
	dc.w	$0ee6
	dc.l	line_3814-code
	dc.w	$0ee7
	dc.l	line_3815-code
	dc.w	$0ee8
	dc.l	line_3816-code
	dc.w	$0ee9
	dc.l	line_3817-code
	dc.w	$0eea
	dc.l	line_3818-code
	dc.w	$0eeb
	dc.l	line_3819-code
	dc.w	$0eec
	dc.l	line_3820-code
	dc.w	$0eed
	dc.l	line_3821-code
	dc.w	$0eee
	dc.l	line_3822-code
	dc.w	$0eef
	dc.l	line_3823-code
	dc.w	$0ef0
	dc.l	line_3824-code
	dc.w	$0ef1
	dc.l	line_3825-code
	dc.w	$0ef2
	dc.l	line_3826-code
	dc.w	$0ef3
	dc.l	line_3827-code
	dc.w	$0ef4
	dc.l	line_3828-code
	dc.w	$0ef5
	dc.l	line_3828-code
	dc.w	$0ef6
	dc.l	line_3828-code
	dc.w	$0ef7
	dc.l	line_3831-code
	dc.w	$0ef8
	dc.l	line_3832-code
	dc.w	$0ef9
	dc.l	line_3833-code
	dc.w	$0efa
	dc.l	line_3834-code
	dc.w	$0efb
	dc.l	line_3835-code
	dc.w	$0efc
	dc.l	line_3836-code
	dc.w	$0efd
	dc.l	line_3837-code
	dc.w	$0efe
	dc.l	line_3838-code
	dc.w	$0eff
	dc.l	line_3839-code
	dc.w	$0f00
	dc.l	line_3840-code
	dc.w	$0f01
	dc.l	line_3841-code
	dc.w	$0f02
	dc.l	line_3842-code
	dc.w	$0f03
	dc.l	line_3843-code
	dc.w	$0f04
	dc.l	line_3844-code
	dc.w	$0f05
	dc.l	line_3845-code
	dc.w	$0f06
	dc.l	line_3846-code
	dc.w	$0f07
	dc.l	line_3846-code
	dc.w	$0f08
	dc.l	line_3848-code
	dc.w	$0f09
	dc.l	line_3849-code
	dc.w	$0f0a
	dc.l	line_3850-code
	dc.w	$0f0b
	dc.l	line_3851-code
	dc.w	$0f0c
	dc.l	line_3852-code
	dc.w	$0f0d
	dc.l	line_3853-code
	dc.w	$0f0e
	dc.l	line_3854-code
	dc.w	$0f0f
	dc.l	line_3855-code
	dc.w	$0f10
	dc.l	line_3856-code
	dc.w	$0f11
	dc.l	line_3857-code
	dc.w	$0f12
	dc.l	line_3858-code
	dc.w	$0f13
	dc.l	line_3859-code
	dc.w	$0f14
	dc.l	line_3860-code
	dc.w	$0f15
	dc.l	line_3861-code
	dc.w	$0f16
	dc.l	line_3862-code
	dc.w	$0f17
	dc.l	line_3863-code
	dc.w	$0f18
	dc.l	line_3863-code
	dc.w	$0f19
	dc.l	line_3865-code
	dc.w	$0f1a
	dc.l	line_3866-code
	dc.w	$0f1b
	dc.l	line_3867-code
	dc.w	$0f1c
	dc.l	line_3868-code
	dc.w	$0f1d
	dc.l	line_3869-code
	dc.w	$0f1e
	dc.l	line_3870-code
	dc.w	$0f1f
	dc.l	line_3871-code
	dc.w	$0f20
	dc.l	line_3872-code
	dc.w	$0f21
	dc.l	line_3873-code
	dc.w	$0f22
	dc.l	line_3874-code
	dc.w	$0f23
	dc.l	line_3875-code
	dc.w	$0f24
	dc.l	line_3876-code
	dc.w	$0f25
	dc.l	line_3877-code
	dc.w	$0f26
	dc.l	line_3878-code
	dc.w	$0f27
	dc.l	line_3879-code
	dc.w	$0f28
	dc.l	line_3880-code
	dc.w	$0f29
	dc.l	line_3880-code
	dc.w	$0f2a
	dc.l	line_3882-code
	dc.w	$0f2b
	dc.l	line_3883-code
	dc.w	$0f2c
	dc.l	line_3884-code
	dc.w	$0f2d
	dc.l	line_3885-code
	dc.w	$0f2e
	dc.l	line_3886-code
	dc.w	$0f2f
	dc.l	line_3887-code
	dc.w	$0f30
	dc.l	line_3888-code
	dc.w	$0f31
	dc.l	line_3889-code
	dc.w	$0f32
	dc.l	line_3890-code
	dc.w	$0f33
	dc.l	line_3891-code
	dc.w	$0f34
	dc.l	line_3892-code
	dc.w	$0f35
	dc.l	line_3893-code
	dc.w	$0f36
	dc.l	line_3894-code
	dc.w	$0f37
	dc.l	line_3895-code
	dc.w	$0f38
	dc.l	line_3896-code
	dc.w	$0f39
	dc.l	line_3897-code
	dc.w	$0f3a
	dc.l	line_3897-code
	dc.w	$0f3b
	dc.l	line_3899-code
	dc.w	$0f3c
	dc.l	line_3900-code
	dc.w	$0f3d
	dc.l	line_3901-code
	dc.w	$0f3e
	dc.l	line_3902-code
	dc.w	$0f3f
	dc.l	line_3903-code
	dc.w	$0f40
	dc.l	line_3904-code
	dc.w	$0f41
	dc.l	line_3905-code
	dc.w	$0f42
	dc.l	line_3906-code
	dc.w	$0f43
	dc.l	line_3907-code
	dc.w	$0f44
	dc.l	line_3908-code
	dc.w	$0f45
	dc.l	line_3909-code
	dc.w	$0f46
	dc.l	line_3910-code
	dc.w	$0f47
	dc.l	line_3911-code
	dc.w	$0f48
	dc.l	line_3912-code
	dc.w	$0f49
	dc.l	line_3913-code
	dc.w	$0f4a
	dc.l	line_3914-code
	dc.w	$0f4b
	dc.l	line_3914-code
	dc.w	$0f4c
	dc.l	line_3916-code
	dc.w	$0f4d
	dc.l	line_3917-code
	dc.w	$0f4e
	dc.l	line_3918-code
	dc.w	$0f4f
	dc.l	line_3919-code
	dc.w	$0f50
	dc.l	line_3920-code
	dc.w	$0f51
	dc.l	line_3921-code
	dc.w	$0f52
	dc.l	line_3922-code
	dc.w	$0f53
	dc.l	line_3923-code
	dc.w	$0f54
	dc.l	line_3924-code
	dc.w	$0f55
	dc.l	line_3925-code
	dc.w	$0f56
	dc.l	line_3926-code
	dc.w	$0f57
	dc.l	line_3927-code
	dc.w	$0f58
	dc.l	line_3928-code
	dc.w	$0f59
	dc.l	line_3929-code
	dc.w	$0f5a
	dc.l	line_3930-code
	dc.w	$0f5b
	dc.l	line_3931-code
	dc.w	$0f5c
	dc.l	line_3931-code
	dc.w	$0f5d
	dc.l	line_3933-code
	dc.w	$0f5e
	dc.l	line_3934-code
	dc.w	$0f5f
	dc.l	line_3935-code
	dc.w	$0f60
	dc.l	line_3936-code
	dc.w	$0f61
	dc.l	line_3937-code
	dc.w	$0f62
	dc.l	line_3938-code
	dc.w	$0f63
	dc.l	line_3939-code
	dc.w	$0f64
	dc.l	line_3940-code
	dc.w	$0f65
	dc.l	line_3941-code
	dc.w	$0f66
	dc.l	line_3942-code
	dc.w	$0f67
	dc.l	line_3943-code
	dc.w	$0f68
	dc.l	line_3944-code
	dc.w	$0f69
	dc.l	line_3945-code
	dc.w	$0f6a
	dc.l	line_3946-code
	dc.w	$0f6b
	dc.l	line_3947-code
	dc.w	$0f6c
	dc.l	line_3948-code
	dc.w	$0f6d
	dc.l	line_3948-code
	dc.w	$0f6e
	dc.l	line_3950-code
	dc.w	$0f6f
	dc.l	line_3951-code
	dc.w	$0f70
	dc.l	line_3952-code
	dc.w	$0f71
	dc.l	line_3953-code
	dc.w	$0f72
	dc.l	line_3954-code
	dc.w	$0f73
	dc.l	line_3954-code
	dc.w	$0f74
	dc.l	line_3956-code
	dc.w	$0f75
	dc.l	line_3957-code
	dc.w	$0f76
	dc.l	line_3958-code
	dc.w	$0f77
	dc.l	line_3959-code
	dc.w	$0f78
	dc.l	line_3959-code
	dc.w	$0f79
	dc.l	line_3959-code
	dc.w	$0f7a
	dc.l	line_3962-code
	dc.w	$0f7b
	dc.l	line_3963-code
	dc.w	$0f7c
	dc.l	line_3964-code
	dc.w	$0f7d
	dc.l	line_3965-code
	dc.w	$0f7e
	dc.l	line_3965-code
	dc.w	$0f7f
	dc.l	line_3967-code
	dc.w	$0f80
	dc.l	line_3968-code
	dc.w	$0f81
	dc.l	line_3969-code
	dc.w	$0f82
	dc.l	line_3969-code
	dc.w	$0f83
	dc.l	line_3971-code
	dc.w	$0f84
	dc.l	line_3972-code
	dc.w	$0f85
	dc.l	line_3973-code
	dc.w	$0f86
	dc.l	line_3973-code
	dc.w	$0f87
	dc.l	line_3975-code
	dc.w	$0f88
	dc.l	line_3976-code
	dc.w	$0f89
	dc.l	line_3977-code
	dc.w	$0f8a
	dc.l	line_3978-code
	dc.w	$0f8b
	dc.l	line_3979-code
	dc.w	$0f8c
	dc.l	line_3980-code
	dc.w	$0f8d
	dc.l	line_3981-code
	dc.w	$0f8e
	dc.l	line_3981-code
	dc.w	$0f8f
	dc.l	line_3983-code
	dc.w	$0f90
	dc.l	line_3984-code
	dc.w	$0f91
	dc.l	line_3985-code
	dc.w	$0f92
	dc.l	line_3986-code
	dc.w	$0f93
	dc.l	line_3987-code
	dc.w	$0f94
	dc.l	line_3988-code
	dc.w	$0f95
	dc.l	line_3988-code
	dc.w	$0f96
	dc.l	line_3990-code
	dc.w	$0f97
	dc.l	line_3991-code
	dc.w	$0f98
	dc.l	line_3992-code
	dc.w	$0f99
	dc.l	line_3993-code
	dc.w	$0f9a
	dc.l	line_3994-code
	dc.w	$0f9b
	dc.l	line_3995-code
	dc.w	$0f9c
	dc.l	line_3996-code
	dc.w	$0f9d
	dc.l	line_3997-code
	dc.w	$0f9e
	dc.l	line_3998-code
	dc.w	$0f9f
	dc.l	line_3999-code
	dc.w	$0fa0
	dc.l	line_4000-code
	dc.w	$0fa1
	dc.l	line_4001-code
	dc.w	$0fa2
	dc.l	line_4002-code
	dc.w	$0fa3
	dc.l	line_4003-code
	dc.w	$0fa4
	dc.l	line_4004-code
	dc.w	$ffff
	dc.l	line_ffff-code
line_table_end:

; The procedure and label table: each name (8 bytes) and its offset in the code.
proc_table:
	dc.b	'ENDE',$00,$00,$00,$00
	dc.l	ENDE-code
	dc.b	'CHECK01_'
	dc.l	CHECK01_-code
	dc.b	'ENDCOMPI'
	dc.l	ENDCOMPI-code
	dc.b	'PRINTIN',$00
	dc.l	PRINTIN-code
	dc.b	'ENDPRINT'
	dc.l	ENDPRINT-code
	dc.b	'INPUTIN',$00
	dc.l	INPUTIN-code
	dc.b	'INC2',$00,$00,$00,$00
	dc.l	INC2-code
	dc.b	'CONSTANT'
	dc.l	CONSTANT-code
	dc.b	'CONSTANT'
	dc.l	CONSTANT_2-code
	dc.b	'ZEILE0',$00,$00
	dc.l	ZEILE0-code
	dc.b	'PARMLIST'
	dc.l	PARMLIST-code
	dc.b	'EXTENDED'
	dc.l	EXTENDED-code
	dc.b	'IMMSUB',$00,$00
	dc.l	IMMSUB-code
	dc.b	'HILFE',$00,$00,$00
	dc.l	HILFE-code
	dc.b	'CHK_NUL',$00
	dc.l	CHK_NUL-code
	dc.b	'OP2F',$00,$00,$00,$00
	dc.l	OP2F-code
	dc.b	'NO_MOV',$00,$00
	dc.l	NO_MOV-code
	dc.b	'FSEL',$00,$00,$00,$00
	dc.l	FSEL-code
	dc.b	'IMMADD',$00,$00
	dc.l	IMMADD-code
	dc.b	'ENDMULI',$00
	dc.l	ENDMULI-code
	dc.b	'INMULI',$00,$00
	dc.l	INMULI-code
	dc.b	'CMPOK',$00,$00,$00
	dc.l	CMPOK-code
	dc.b	'EXNEXT',$00,$00
	dc.l	EXNEXT-code
	dc.b	'PROCIN',$00,$00
	dc.l	PROCIN-code
	dc.b	'LISTIN',$00,$00
	dc.l	LISTIN-code
	dc.b	'NOEXIT',$00,$00
	dc.l	NOEXIT-code
proc_table_end:

; The relocation list: the offset in the code of the first long the runtime adds the code's address to, then
; the step in words to each next one (0: 255 words on, no long there).
relocations:
	dc.l	$64
	dc.b	137,12,12,11,12,12,11,12,12,12,12,12,11,11,12,11,11,11,11,11,103,103,103,103
	dc.b	103,103,103,103,103,103,55,10,13,37,79,58,88,97,103,70,58,103,10,13,38,79,57,102
	dc.b	110,106,10,68,52,52,57,52,52,47,36,0,0,176,84,120,18,29,16,23,28,16,0,67
	dc.b	24,15,111,219,26,0,0,53,0,0,185,21,96,36,119,18,10,13,41,29,32,47,0,140
	dc.b	37,81,49,8,9,32,183,9,11,12,14,11,12,11,8,7,9,6,48,63,47,66,249,95
	dc.b	3,25,12,7,16,8,0,155,54,10,22,17,77,179,12,9,17,29,5,32,59,32,15,5
	dc.b	6,21,31,24,5,9,12,19,5,26,5,5,38,34,15,28,7,8,15,27,19,17,15,26
	dc.b	7,22,14,13,12,15,22,19,12,9,10,4,20,19,5,19,5,14,16,16,12,21,19,12
	dc.b	9,10,4,20,19,5,15,15,10,23,17,17,8,18,8,18,8,16,17,10,15,16,12,15
	dc.b	22,19,12,7,10,4,20,19,17,5,19,5,14,17,16,12,21,19,12,7,10,4,20,19
	dc.b	17,5,19,18,12,5,10,17,17,11,17,17,8,16,17,12,16,17,8,11,7,10,4,15
	dc.b	5,13,17,17,17,12,5,10,17,17,17,11,17,17,17,8,16,17,17,12,16,17,17,8
	dc.b	11,7,10,4,15,5,10,14,12,15,22,19,8,10,4,20,19,5,19,5,14,17,16,12
	dc.b	21,19,8,10,4,20,19,5,8,10,10,8,7,10,4,15,5,7,10,10,8,7,10,4
	dc.b	15,17,15,18,3,12,13,50,24,22,8,11,13,6,29,37,13,8,9,16,4,32,15,59
	dc.b	18,5,3,16,22,16,13,9,9,16,11,4,10,15,12,13,16,4,13,11,4,5,15,8
	dc.b	73,71,17,64,14,14,100,165,67,62,100,8,18,16,7,35,17,9,14,10,22,12,5,53
	dc.b	9,22,15,10,26,74,93,34,27,17,17,17,25,17,9,14,18,12,20,19,17,17,17,25
	dc.b	24,17,9,9,13,16,12,20,18,36,20,4,13,8,15,18,21,24,12,13,16,9,14,80
	dc.b	18,52,53,18,80,97,16,13,31,15,22,23,21,17,17,17,25,10,15,87,28,18,31,19
	dc.b	9,24,17,17,17,40,24,10,22,61,37,88,19,10,19,17,17,17,25,27,15,8,24,23
	dc.b	22,7,88,19,10,19,17,17,17,25,23,21,15,8,24,22,31,52,8,16,21,16,8,29
	dc.b	16,8,29,16,8,4,13,4,78,40,53,63,95,17,9,24,17,17,17,40,24,40,5,61
	dc.b	31,15,26,88,19,10,19,17,17,17,25,23,21,15,8,24,22,30,26,5,69,15,12,15
	dc.b	15,5,15,4,8,5,7,65,9,18,30,18,16,15,25,12,22,19,18,24,12,22,20,22
	dc.b	19,43,11,8,17,13,22,21,15,20,17,19,9,22,9,18,33,18,16,15,26,12,21,19
	dc.b	18,25,12,21,20,21,19,43,8,18,12,5,73,69,38,23,31,5,41,69,38,23,31,5
	dc.b	137,11,30,31,5,151,13,5,9,13,5,20,5,20,5,20,5,136,13,5,9,13,5,20
	dc.b	5,20,5,15,8,3,7,17,36,18,31,38,8,44,8,18,8,6,14,14,16,8,23,18
	dc.b	8,6,15,72,17,8,16,8,16,8,10,17,16,17,33,8,23,8,15,10,28,7,16,8
	dc.b	4,20,8,7,25,18,28,8,9,33,8,16,8,17,15,14,16,19,28,28,16,19,25,16
	dc.b	19,28,16,22,8,26,12,8,4,23,26,12,8,4,15,14,13,12,11,11,4,17,4,19
	dc.b	15,16,19,24,16,19,8,4,28,8,13,12,19,8,6,20,15,6,10,11,9,4,8,7
	dc.b	11,4,7,35,12,82,8,112,96,22,8,30,28,3,19,3,5,16,18,8,4,20,8,4
	dc.b	20,8,4,12,65,17,58,17,62,16,111,8,17,13,11,4,12,45,27,36,16,17,7,16
	dc.b	17,18,14,20,11,10,15,8,13,8,20,8,4,8,48,75,238,4,42,4,26,26,33,34
	dc.b	30,31,43,24,9,17,24,17,8,7,14,35,28,23,20,20,5,8,7,11,4,16,49,5
	dc.b	3,10,8,21,14,41,57,21,17,17,17,25,18,18,9,20,17,17,17,17,9,26,24,14
	dc.b	10,25,23,15,47,24,17,17,17,17,8,9,37,17,17,17,28,16,17,54,21,24,28,20
	dc.b	21,4,8,43,20,17,17,12,8,16,17,7,16,16,16,19,16,16,19,8,4,11,6,16
	dc.b	16,14,15,8,9,12,20,5,40,13,6,16,17,17,17,8,11,16,20,17,17,56,9,15
	dc.b	17,17,20,17,9,11,16,23,7,16,12,16,16,9,19,12,16,16,9,4,8,16,16,16
	dc.b	19,8,4,8,16,16,16,7,16,19,17,8,4,11,5,16,16,15,13,4,11,4,8,8
	dc.b	114,15,16,9,26,23,15,23,17,17,17,17,17,21,17,17,41,17,17,17,17,17,17,17
	dc.b	17,17,5,25,7,13,4,12,4,18,16,7,21,4,3,16,8,16,33,16,36,20,35,8
	dc.b	29,16,8,32,16,36,20,35,8,4,25,7,7,9,17,26,7,28,17,21,9,6,22,7
	dc.b	11,17,16,7,11,4,32,3,22,7,13,19,8,4,16,16,14,8,4,22,3,6,4,10
	dc.b	3,6,4,10,3,6,4,10,3,6,4,10,16,7,3,6,4,10,3,17,16,49,8,9
	dc.b	10,17,13,15,32,30,18,19,14,15,47,40,8,4,10,49,15,16,8,4,21,8,4,26
	dc.b	6,4,10,14,17,16,8,16,5,26,8,12,24,40,31,8,4,26,8,4,3,7,13,17
	dc.b	8,4,30,16,53,31,51,16,16,11,4,11,4,22,4,24,16,7,4,8,25,17,7,26
	dc.b	17,7,16,8,4,11,16,17,17,17,16,16,7,37,17,17,17,17,17,17,17,17,16,16
	dc.b	32,16,19,7,4,32,17,7,6,15,17,7,15,19,9,6,15,19,28,16,33,20,26,8
	dc.b	4,11,4,55,40,58,16,17,7,16,17,22,12,12,15,18,8,4,12,16,10,9,9,9
	dc.b	9,11,19,13,9,4,20,33,27,13,21,7,21,13,16,8,4,10,16,8,4,28,4,11
	dc.b	4,21,14,15,7,15,16,15,19,7,16,8,4,21,46,8,16,17,22,9,12,27,3,23
	dc.b	6,15,6,6,3,16,7,16,17,16,7,16,14,16,7,16,22,17,17,17,7,22,16,7
	dc.b	16,7,16,12,16,15,16,7,16,9,8,14,4,12,4,12,4,12,4,15,4,15,4,15
	dc.b	4,15,4,20,9,4,26,4,14,4,14,4,3,16,7,16,7,16,16,4,5,28,16,22
	dc.b	30,16,22,7,16,18,8,4,26,4,11,16,7,16,8,4,3,16,7,16,7,16,8,4
	dc.b	11,16,7,31,15,29,7,20,9,20,17,15,20,23,12,8,14,8,14,23,11,17,27,17
	dc.b	16,7,14,19,16,20,12,9,13,7,13,5,9,3,21,12,3,3,16,16,16,19,8,4
	dc.b	13,14,15,16,8,12,23,28,28,3,19,9,16,37,16,19,16,16,19,8,4,19,3,9
	dc.b	16,7,16,8,4,9,16,8,4,9,16,7,16,8,4,9,16,8,4,9,16,8,4,9
	dc.b	16,8,4,9,16,8,4,12,4,11,5,16,18,8,20,8,4,5,21,14,15,7,14,15
	dc.b	8,6,8,4,5,12,4,12,4,24,9,4,12,4,12,4,9,16,8,4,13,18,5,16
	dc.b	8,12,9,18,5,16,16,4,5,16,8,4,9,18,5,16,8,4,30,8,42,12,4,12
	dc.b	14,9,15,18,21,9,15,18,8,4,12,4,12,4,33,28,6,4,9,41,28,3,20,9
	dc.b	4,97,5,44,3,16,8,4,11,3,11,9,19,16,10,5,16,12,10,14,13,26,15,17
	dc.b	22,17,48,14,22,30,29,17,17,22,17,37,8,16,17,8,16,17,8,16,17,17,8,7
	dc.b	26,19,18,8,16,17,8,16,17,17,8,7,6,26,19,6,9,4,12,14,16,12,19,20
	dc.b	17,17,8,4,12,5,16,16,16,12,19,14,19,17,8,4,19,16,32,14,9,4,30,10
	dc.b	4,28,7,11,15,17,10,4,12,8,17,12,17,10,11,102,80,21,22,8,0,0,89,21
	dc.b	21,18,15,17,17,17,15,8,33,21,8,14,8,14,21,21,21,10,15,17,9,15,17,17
	dc.b	15,8,236,65,94,14,92,104,34,20,23,12,29,19,35,7,55,42,17,10,20,46,24,15
	dc.b	16,24,25,11,28,139,37,10,58,7,18,5,10,70,9,21,24,18,41,27,17,21,20,18
	dc.b	22,18,10,8,4,10,19,18,15,8,4,10,44,23,25,10,8,8,22,16,22,9,21,16
	dc.b	33,17,25,17,21,23,22,83,5,56,8,18,50,8,6,13,97,8,27,21,16,8,12,50
	dc.b	8,26,5,56,8,62,50,8,6,13,97,8,37,8,27,21,16,8,7,14,59,55,8,27
	dc.b	21,16,8,43,8,3,55,8,27,21,16,8,6,18,17,11,12,42,8,48,17,21,8,20
	dc.b	5,56,8,6,13,20,60,8,76,17,21,8,47,23,33,17,29,18,26,15,10,58,15,15
	dc.b	15,15,15,10,8,8,22,12,22,17,19,8,18,16,14,90,21,17,25,20,11,36,4,17
	dc.b	9,32,19,39,9,24,9,4,9,35,4,17,23,9,4,9,11,15,5,10,15,5,19,4
	dc.b	17,23,8,7,9,7,13,14,9,42,12,25,15,5,6,13,25,17,20,11,5,14,13,4
	dc.b	14,4,13,4,14,4,14,4,14,4,13,4,14,4,14,4,14,4,14,4,13,4,14,4
	dc.b	14,4,15,4,14,4,14,4,13,4,14,4,15,4,13,4,14,4,15,4,14,4,14,4
	dc.b	15,4,15,4,15,4,15,4,15,4,15,4,15,4,3,15,7,14,7,11,15,17,5,14
	dc.b	31,15,5,3,96,33,33,35,30,10,7,11,5,15,14,7,11,11,17,12,5,10,9,11
	dc.b	6,48,22,12,10,7,11,12,8,11,12,17,8,8,16,12,7,11,7,11,17,12,8,11
	dc.b	5,4,7,4,54,36,12,7,4,15,7,4,7,10,4,18,24,25,17,9,16,13,11,11
	dc.b	8,16,22,8,18,8,16,10,16,12,4,9,4,18,24,8,16,10,16,7,13,13,10,22
	dc.b	12,18,16,11,13,20,16,11,13,20,16,12,14,18,16,6,12,21,5,15,7,13,14,9
	dc.b	22,12,18,16,12,14,18,16,6,12,21,5,4,26,18,26,57,26,23,20,9,21,127,27
	dc.b	33,37,33,24,14,17,39,17,19,18,14,8,21,38,23,19,15,21,14,7,12,21,14,7
	dc.b	29,20,17,8,4,6,20,17,16,26,13,7,16,8,21,13,10,18,17,25,24,16,4,13
	dc.b	20,8,4,8,91,24,17,25,24,25,15,14,21,58,18,17,8,16,18,8,16,18,8,22
	dc.b	18,15,13,20,55,16,8,4,10,32,20,13,12,13,4,8,66,12,12,12,12,12,12,12
	dc.b	12,4,8,38,12,12,12,12,4,8,15,39,12,9,4,8,30,12,8,29,23,21,23,21
	dc.b	22,17,23,39,20,13,12,12,12,4,8,16,20,8,4,8,16,20,8,4,8,102,20,13
	dc.b	12,12,12,13,13,13,13,13,13,13,13,4,8,15,32,19,8,4,8,15,20,8,4,17
	dc.b	8,4,10,16,8,11,9,30,14,26,43,14,42,19,17,22,49,14,27,28,5,39,28,17
	dc.b	11,19,25,29,17,29,11,5,19,15,23,17,8,16,17,8,4,10,88,15,12,22,23,9
	dc.b	7,16,19,8,13,25,8,18,25,8,18,9,16,19,25,71,15,12,5,18,17,9,7,16
	dc.b	19,8,13,22,19,8,18,25,40,20,12,12,12,4,9,16,20,8,4,8,18,39,21,17
	dc.b	8,16,5,21,8,4,10,16,4,17,23,17,8,4,8,16,4,17,5,19,23,8,4,8
	dc.b	87,18,28,51,16,71,20,25,9,6,48,20,15,17,8,4,10,21,41,18,15,5,21,8
	dc.b	4,10,12,22,17,14,7,16,19,12,8,16,12,26,3,12,22,17,14,9,16,5,27,4
	dc.b	17,26,7,11,14,15,9,17,4,7,7,12,4,7,7,9,43,19,16,17,17,17,17,8
	dc.b	16,17,8,11,8,16,17,9,16,12,57,16,13,17,68,17,20,25,20,15,15,15,15,15
	dc.b	15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,4,9,16,4,17,23,8,4,8
	dc.b	27,81,20,17,16,16,16,14,16,16,4,9,30,20,5,22,11,4,9,22,23,23,23,9
	dc.b	16,20,8,4,8,16,20,8,4,8,16,20,8,4,8,16,20,8,4,8,11,14,5,18
	dc.b	15,10,8,8,4,20,17,8,11,29,26,38,12,8,7,16,8,16,26,21,12,8,16,17
	dc.b	8,18,8,16,5,9,0,0,0,0,88,14,136,30,87,69,15,22,66,24,33,17,31,22
	dc.b	22,21,22,53,17,17,22,17,17,73,24,0,0,0,202,83,17,0,0,239,17,124,17,41
	dc.b	11,4,38,11,4,38,36,51,42,7,59,36,51,42,7,59,36,51,42,7,59,36,51,42
	dc.b	7,92,43,40,20,4,35,21,4,56,21,4,59,33,4,53,4,17,4,59,33,4,35,4
	dc.b	14,4,60,44,4,17,4,60,27,27,7,41,27,4,30,4,24,4,17,4,60,33,4,30
	dc.b	4,17,4,60,27,27,7,43,36,4,30,4,24,4,17,4,41,50,46,18,14,3,32,9
	dc.b	14,3,32,9,14,3,32,9,14,3,6,8,49,11,4,28,67,81,9,26,9,4,45,15
	dc.b	4,21,4,67,15,4,21,4,67,15,4,21,4,67,15,4,21,4,79,73,49,51,19,32
	dc.b	17,32,19,30,19,44,16,33,19,30,18,50,6,48,6,40,14,32,12,13,12,30,18,8
	dc.b	14,32,12,13,57,27,22,22,22,8,27,22,22,22,22,22,22,49,4,48,4,48,4,48
	dc.b	4,48,4,48,4,48,4,48,4,48,4,27,6,0,89,7,11,103,20,20,20,19,19,19
	dc.b	19,19,19,24,22,22,22,19,21,19,21,21,19,28,22,22,22,19,21,19,21,21,19,26
	dc.b	24,24,24,19,23,19,23,23,19,76,20,20,20,19,19,19,19,19,19,24,22,22,22,19
	dc.b	21,19,21,21,19,28,22,22,22,19,21,19,21,21,19,26,24,24,24,19,23,19,23,23
	dc.b	19,89,73,20,20,20,17,19,17,17,24,22,22,22,17,21,17,20,55,21,21,21,18,20
	dc.b	18,18,20,18,25,23,23,23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18
	dc.b	25,23,23,23,18,22,18,20,22,18,56,16,21,9,20,21,18,20,18,18,20,18,24,18
	dc.b	23,9,22,23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18,25,23,23,23
	dc.b	18,22,18,20,22,18,56,16,21,9,20,21,18,20,18,18,20,18,24,18,23,9,22,23
	dc.b	18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18,25,23,23,23,18,22,18,20
	dc.b	22,18,91,51,12,25,13,16,16,13,0,168,201,38
relocations_end:

block9:
	dc.b	'~',$1d,$ec,'GL2',$17,$03,$00,'AT@`',$c9,'m',$00
	dc.b	$00,$ff,$00,$00,$00,$00,$00,$c0,'g',$c0,$08,'@',$00,$02,$91,$00
	dc.b	'` ',$13,$04,$0c,$00,$00,$00
block9_end:
data_end:

	end
