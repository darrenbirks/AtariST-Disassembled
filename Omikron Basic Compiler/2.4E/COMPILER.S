; COMPILER.PRG  -  OMIKRON.BASIC Compiler V2.4E
;
; Devpac source of the compiler, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives COMPILER.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o COMPILER.PRG COMPILER.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB (OMIKRON.BASLIB 2.4).
;
; The compiler is itself a compiled Omikron BASIC program.  Its text segment is the start-up every program of the
; compiler has when it does not carry its library: it loads the runtime (BASLIB) from the program's folder (or C:\,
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
	dc.b	'BASLIB',$00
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
	dc.l	$394
	dc.l	$48
	dc.l	$4c
	dc.l	block9_end-block9		; block 9
	dc.l	$164				; the offset in the code after END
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
	move.l	d0,-$7c92(a6)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	dc.w	$90bc,$0000,$0400		; sub.l	#$400,d0
	move.l	d0,-$7c86(a6)
line_3:
	move.l	#$11410,-$7c62(a6)
	move.l	#$29ad963c,-$7c5e(a6)
line_4:
	lea	(HILFE-code).l,a0
	jsr	$1700(a5)
line_5:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'Serial # '
	lea	-$7c16(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'OMIKRON.BASIC Compiler V2.4'
	lea	-$7c10(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_6:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.w	-$7c0c(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_000ee
c_000ce:
	lea	-$7c10(a6),a2
	move.l	-$7fda(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	add.l	d0,-$7c5e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_000ee:
	cmp.l	a3,d0
	ble.w	c_000ce
	movea.l	(sp)+,a3
line_7:
	move.l	-$7c62(a6),d0
	jsr	$1528(a5)			; HEX$
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_0010c
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_0010c:
	lea	-$7c1c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#19,d0
	sub.l	d0,-$7c5e(a6)
line_8:
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
line_10:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$00
	lea	-$7c22(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_11:
	moveq	#64,d0
	move.l	d0,-$7d0a(a6)
	move.l	-$7d0a(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	move.l	d0,-$7d7a(a6)
	move.l	-$7d0a(a6),d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,-$7d12(a6)
line_12:
	bra.w	line_93
	dc.w	$0000,$017c			; ori.b	#$7c,d0
	move.l	#$10008,d0
	jsr	$13b8(a5)
	jmp	(c_00180-code).l
line_93:
	bra.w	line_94
	dc.w	$0000,$0194			; ori.b	#$94,d0
c_00180:
	move.l	#$1f818,d0
	jsr	$13b8(a5)
	jmp	(c_00198-code).l
line_94:
	bra.w	line_95
	dc.w	$0000,$01ac			; ori.b	#$ac,d0
c_00198:
	move.l	#$1c79f,d0
	jsr	$13b8(a5)
	jmp	(c_001b0-code).l
line_95:
	bra.w	line_96
	dc.w	$0000,$01c2			; ori.b	#$c2,d0
c_001b0:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_001c6-code).l
line_96:
	bra.w	line_97
	dc.w	$0000,$01da			; ori.b	#$da,d0
c_001c6:
	move.l	#$18086,d0
	jsr	$13b8(a5)
	jmp	(c_001de-code).l
line_97:
	bra.w	line_98
	dc.w	$0000,$01f2			; ori.b	#$f2,d0
c_001de:
	move.l	#$10009,d0
	jsr	$13b8(a5)
	jmp	(c_001f6-code).l
line_98:
	bra.w	line_99
	dc.w	$0000,$0208			; ori.b	#$8,d0
c_001f6:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0020c-code).l
line_99:
	bra.w	line_100
	dc.w	$0000,$0220			; ori.b	#$20,d0
c_0020c:
	move.l	#$1ff02,d0
	jsr	$13b8(a5)
	jmp	(c_00224-code).l
line_100:
	bra.w	line_101
	dc.w	$0000,$0238			; ori.b	#$38,d0
c_00224:
	move.l	#$1000c,d0
	jsr	$13b8(a5)
	jmp	(c_0023c-code).l
line_101:
	bra.w	line_102
	dc.w	$0000,$0250			; ori.b	#$50,d0
c_0023c:
	move.l	#$1fc0f,d0
	jsr	$13b8(a5)
	jmp	(c_00254-code).l
line_102:
	bra.w	line_103
	dc.w	$0000,$0268			; ori.b	#$68,d0
c_00254:
	move.l	#$1ffff,d0
	jsr	$13b8(a5)
	jmp	(c_0026c-code).l
line_103:
	bra.w	line_104
	dc.w	$0000,$0280			; ori.b	#$80,d0
c_0026c:
	move.l	#$18fff,d0
	jsr	$13b8(a5)
	jmp	(c_00284-code).l
line_104:
	bra.w	line_105
	dc.w	$0000,$0296			; ori.b	#$96,d0
c_00284:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0029a-code).l
line_105:
	bra.w	line_106
	dc.w	$0000,$02ac			; ori.b	#$ac,d0
c_0029a:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002b0-code).l
line_106:
	bra.w	line_107
	dc.w	$0000,$02c4			; ori.b	#$c4,d0
c_002b0:
	move.l	#$10058,d0
	jsr	$13b8(a5)
	jmp	(c_002c8-code).l
line_107:
	bra.w	line_108
	dc.w	$0000,$02da			; ori.b	#$da,d0
c_002c8:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002de-code).l
line_108:
	bra.w	line_109
	dc.w	$0000,$02f0			; ori.b	#$f0,d0
c_002de:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002f4-code).l
line_109:
	bra.w	line_110
	dc.w	$0000,$0306			; ori.b	#$6,d0
c_002f4:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0030a-code).l
line_110:
	bra.w	line_111
	dc.w	$0000,$031c			; ori.b	#$1c,d0
c_0030a:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00320-code).l
line_111:
	bra.w	line_112
	dc.w	$0000,$0332			; ori.b	#$32,d0
c_00320:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00336-code).l
line_112:
	bra.w	line_114
	dc.w	$0000,$0400			; ori.b	#$0,d0
c_00336:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_00404-code).l
line_114:
	bra.w	line_115
	dc.w	$0000,$04ce			; ori.b	#$ce,d0
c_00404:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_004d2-code).l
line_115:
	bra.w	line_116
	dc.w	$0000,$059c			; ori.b	#$9c,d0
c_004d2:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_005a0-code).l
line_116:
	bra.w	line_117
	dc.w	$0000,$066a			; ori.b	#$6a,d0
c_005a0:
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
	jmp	(c_0066e-code).l
line_117:
	bra.w	line_118
	dc.w	$0000,$0738			; ori.b	#$38,d0
c_0066e:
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
	jmp	(c_0073c-code).l
line_118:
	bra.w	line_119
	dc.w	$0000,$0806			; ori.b	#$6,d0
c_0073c:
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
	jmp	(c_0080a-code).l
line_119:
	bra.w	line_120
	dc.w	$0000,$08d4			; ori.b	#$d4,d0
c_0080a:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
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
	jmp	(c_008d8-code).l
line_120:
	bra.w	line_121
	dc.w	$0000,$09a2			; ori.b	#$a2,d0
c_008d8:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_009a6-code).l
line_121:
	bra.w	line_122
	dc.w	$0000,$0a70			; ori.b	#$70,d0
c_009a6:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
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
	jmp	(c_00a74-code).l
line_122:
	bra.w	line_123
	dc.w	$0000,$0afc			; ori.b	#$fc,d0
c_00a74:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00b00-code).l
line_123:
	bra.w	line_125
	dc.w	$0000,$0b10			; ori.b	#$10,d0
c_00b00:
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00b14-code).l
line_125:
	bra.w	line_126
	dc.w	$0000,$0b5a			; ori.b	#$5a,d0
c_00b14:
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
	jmp	(c_00b5e-code).l
line_126:
	bra.w	line_127
	dc.w	$0000,$0bf8			; ori.b	#$f8,d0
c_00b5e:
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
	jmp	(c_00bfc-code).l
line_127:
	bra.w	line_128
	dc.w	$0000,$0c6c			; ori.b	#$6c,d0
c_00bfc:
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
	jmp	(c_00c70-code).l
line_128:
	bra.w	line_129
	dc.w	$0000,$0d1c			; ori.b	#$1c,d0
c_00c70:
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
	jmp	(c_00d20-code).l
line_129:
	bra.w	line_130
	dc.w	$0000,$0dde			; ori.b	#$de,d0
c_00d20:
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
	jmp	(c_00de2-code).l
line_130:
	bra.w	line_131
	dc.w	$0000,$0eac			; ori.b	#$ac,d0
c_00de2:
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
	jmp	(c_00eb0-code).l
line_131:
	bra.w	line_132
	dc.w	$0000,$0f38			; ori.b	#$38,d0
c_00eb0:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00f3c-code).l
line_132:
	bra.w	line_133
	dc.w	$0000,$1006			; ori.b	#$6,d0
c_00f3c:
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
	jmp	(c_0100a-code).l
line_133:
	bra.w	line_134
	dc.w	$0000,$10d4			; ori.b	#$d4,d0
c_0100a:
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
	jmp	(c_010d8-code).l
line_134:
	bra.w	line_135
	dc.w	$0000,$11a2			; ori.b	#$a2,d0
c_010d8:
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
	jmp	(c_011a6-code).l
line_135:
	bra.w	line_136
	dc.w	$0000,$1270			; ori.b	#$70,d0
c_011a6:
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
	jmp	(c_01274-code).l
line_136:
	bra.w	line_137
	dc.w	$0000,$133e			; ori.b	#$3e,d0
c_01274:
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
	jmp	(c_01342-code).l
line_137:
	bra.w	line_138
	dc.w	$0000,$140c			; ori.b	#$c,d0
c_01342:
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
	jmp	(c_01410-code).l
line_138:
	bra.w	line_139
	dc.w	$0000,$14da			; ori.b	#$da,d0
c_01410:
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
	jmp	(c_014de-code).l
line_139:
	bra.w	line_140
	dc.w	$0000,$15a8			; ori.b	#$a8,d0
c_014de:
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
	jmp	(c_015ac-code).l
line_140:
	bra.w	line_142
	dc.w	$0000,$15bc			; ori.b	#$bc,d0
c_015ac:
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_015c0-code).l
line_142:
	bra.w	line_144
	dc.w	$0000,$1608			; ori.b	#$8,d0
c_015c0:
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
	jmp	(c_0160c-code).l
line_144:
	bra.w	line_145
	dc.w	$0000,$16a6			; ori.b	#$a6,d0
c_0160c:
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
	jmp	(c_016aa-code).l
line_145:
	bra.w	line_146
	dc.w	$0000,$1720			; ori.b	#$20,d0
c_016aa:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	move.l	-$7fc2(a6),d0
	jsr	$13b8(a5)
	jmp	(c_01724-code).l
line_146:
	bra.w	line_147
	dc.w	$0000,$17e4			; ori.b	#$e4,d0
c_01724:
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
	jmp	(c_017e8-code).l
line_147:
	bra.w	line_148
	dc.w	$0000,$18c0			; ori.b	#$c0,d0
c_017e8:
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
	jmp	(c_018c4-code).l
line_148:
	bra.w	line_149
	dc.w	$0000,$1994			; ori.b	#$94,d0
c_018c4:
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
	jmp	(c_01998-code).l
line_149:
	bra.w	line_151
	dc.w	$0000,$19a8			; ori.b	#$a8,d0
c_01998:
	moveq	#70,d0
	jsr	$13b8(a5)
	jmp	(c_019ac-code).l
line_151:
	bra.w	line_152
	dc.w	$0000,$1aba			; ori.b	#$ba,d0
c_019ac:
	moveq	#0,d0
	subq.b	#2,d0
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
	jmp	(c_01abe-code).l
line_152:
	bra.w	line_153
	dc.w	$0000,$1bae			; ori.b	#$ae,d0
c_01abe:
	move.l	#$2f0b3f3c,d0
	jsr	$13b8(a5)
	move.l	#$3d4e41,d0
	jsr	$13b8(a5)
	move.l	#$508f2e00,d0
	jsr	$13b8(a5)
	move.l	#$6a024e75,d0
	jsr	$13b8(a5)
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
	jmp	(c_01bb2-code).l
line_153:
	bra.w	line_154
	ori.b	#$6a,d2
c_01bb2:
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
	move.l	#$4c494200,d0
	jsr	$13b8(a5)
	jmp	(c_2006e-code).l
line_154:
	move.l	#$134,d0
	move.l	d0,-(sp)
	move.w	#$83fa,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$134,d0
	move.l	d0,-(sp)
	move.w	#$83fe,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$134,d0
	move.l	d0,-(sp)
	move.w	#$8402,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8406,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$840a,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#10,d0
	move.l	d0,-(sp)
	move.w	#$843a,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_161:
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$840e,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8412,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#127,d0
	move.l	d0,-(sp)
	move.w	#$8416,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$841a,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$841e,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#32,d0
	move.l	d0,-(sp)
	move.w	#$8422,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$843e,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$83f6,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_162:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01e30
c_01df2:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7eae(a6)
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	moveq	#16,d0
	move.l	-$7fe2(a6),d1
	lsl.l	d0,d1
	move.l	-$7eae(a6),d2
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7c0a(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01e30:
	cmp.l	a3,d0
	ble.w	c_01df2
	movea.l	(sp)+,a3
line_164:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$134,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01e92
c_01e50:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	movea.l	-$7c06(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	movea.l	-$7c02(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01e92:
	cmp.l	a3,d0
	ble.w	c_01e50
	movea.l	(sp)+,a3
line_165:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$134,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01efc
c_01eb2:
	movea.l	-$7c02(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01ee0
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bfe(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_01ef2
c_01ee0:
	movea.l	-$7bfe(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.l	d0,(a2)
c_01ef2:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01efc:
	cmp.l	a3,d0
	ble.w	c_01eb2
	movea.l	(sp)+,a3
line_166:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01f3e
c_01f1a:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe2(a6)
	movea.l	-$7bfa(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7fe2(a6),(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01f3e:
	cmp.l	a3,d0
	ble.w	c_01f1a
	movea.l	(sp)+,a3
line_167:
	moveq	#-1,d0
	move.l	d0,-$7fc2(a6)
	moveq	#-2,d0
	move.l	d0,-$7fbe(a6)
line_168:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_01f9c
c_01f68:
	movea.l	-$7c02(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01f92
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bf6(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_01f92:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_01f9c:
	cmp.l	a3,d0
	ble.w	c_01f68
	movea.l	(sp)+,a3
line_169:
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
line_171:
	moveq	#8,d0
	move.l	d0,-$7f9a(a6)
	moveq	#9,d0
	move.l	d0,-$7f96(a6)
	moveq	#10,d0
	move.l	d0,-$7f92(a6)
	moveq	#11,d0
	move.l	d0,-$7f8e(a6)
	moveq	#12,d0
	move.l	d0,-$7f8a(a6)
	moveq	#13,d0
	move.l	d0,-$7f86(a6)
	moveq	#14,d0
	move.l	d0,-$7f82(a6)
	moveq	#15,d0
	move.l	d0,-$7f7e(a6)
line_172:
	moveq	#16,d0
	move.l	d0,-$7f7a(a6)
	moveq	#17,d0
	move.l	d0,-$7f76(a6)
	moveq	#18,d0
	move.l	d0,-$7f72(a6)
	moveq	#19,d0
	move.l	d0,-$7f6e(a6)
	moveq	#20,d0
	move.l	d0,-$7f6a(a6)
	moveq	#21,d0
	move.l	d0,-$7f66(a6)
	moveq	#22,d0
	move.l	d0,-$7f62(a6)
	moveq	#23,d0
	move.l	d0,-$7f5e(a6)
line_173:
	moveq	#24,d0
	move.l	d0,-$7f5a(a6)
	moveq	#25,d0
	move.l	d0,-$7f56(a6)
	moveq	#26,d0
	move.l	d0,-$7f52(a6)
	moveq	#27,d0
	move.l	d0,-$7f4e(a6)
	moveq	#28,d0
	move.l	d0,-$7f4a(a6)
	moveq	#29,d0
	move.l	d0,-$7f46(a6)
	moveq	#30,d0
	move.l	d0,-$7f42(a6)
	moveq	#31,d0
	move.l	d0,-$7f3e(a6)
line_174:
	moveq	#32,d0
	move.l	d0,-$7f3a(a6)
	moveq	#33,d0
	move.l	d0,-$7f36(a6)
	moveq	#34,d0
	move.l	d0,-$7f32(a6)
	moveq	#35,d0
	move.l	d0,-$7f2e(a6)
	moveq	#36,d0
	move.l	d0,-$7f2a(a6)
	moveq	#37,d0
	move.l	d0,-$7f26(a6)
	moveq	#38,d0
	move.l	d0,-$7f22(a6)
	moveq	#39,d0
	move.l	d0,-$7f1e(a6)
line_175:
	moveq	#40,d0
	move.l	d0,-$7f1a(a6)
	moveq	#41,d0
	move.l	d0,-$7f16(a6)
	moveq	#42,d0
	move.l	d0,-$7f12(a6)
	moveq	#43,d0
	move.l	d0,-$7f0e(a6)
	moveq	#44,d0
	move.l	d0,-$7f0a(a6)
	moveq	#45,d0
	move.l	d0,-$7f06(a6)
	moveq	#46,d0
	move.l	d0,-$7f02(a6)
	moveq	#47,d0
	move.l	d0,-$7efe(a6)
line_176:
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
	move.l	d0,-$7ede(a6)
line_177:
	moveq	#57,d0
	move.l	d0,-$7eda(a6)
	moveq	#58,d0
	move.l	d0,-$7ed6(a6)
	moveq	#59,d0
	move.l	d0,-$7ed2(a6)
	moveq	#60,d0
	move.l	d0,-$7ece(a6)
line_178:
	moveq	#64,d0
	move.l	d0,-$7eca(a6)
line_179:
	moveq	#0,d0
	move.l	d0,-$7ec6(a6)
	moveq	#64,d0
	move.l	d0,-$7ec2(a6)
	move.l	#$80,-$7ebe(a6)
line_180:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)
	move.l	#$280,-$7eba(a6)
	move.l	#$190,-$7eb6(a6)
	moveq	#1,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#4,d0
	jsr	$17a0(a5)			; FILL STYLE =
line_182:
	moveq	#0,d0
	move.b	$44c.l,d0
	subq.l	#2,d0
	bge.w	line_183
	move.l	#$c8,-$7eb6(a6)
	moveq	#3,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#8,d0
	jsr	$17a0(a5)			; FILL STYLE =
line_183:
	moveq	#0,d0
	move.b	$44c.l,d0
	tst.l	d0
	bne.w	line_184
	move.l	#$140,-$7eba(a6)
line_184:
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,-$7eb2(a6)
	moveq	#66,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7eae(a6)
	move.l	-$7eae(a6),-$7fe2(a6)
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fe2(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fca(a6)
line_185:
	move.l	-$7eb2(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_021f6:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0223a
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7fe2(a6)
	bra.w	c_021f6
c_0223a:
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_186:
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7d9e(a6)
line_187:
	move.l	-$7d9e(a6),d0
	tst.l	d0
	beq.w	line_206
line_188:
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7c9e(a6)
line_189:
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7c9e(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_022f6
c_022b6:
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7c9e(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_022f6:
	cmp.l	a3,d0
	ble.w	c_022b6
	movea.l	(sp)+,a3
line_190:
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$14d8(a5)			; UPPER$
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_191:
	moveq	#1,d1
	lea	-$7c46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_02328
	moveq	#0,d0
c_02328:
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
	lea	-$7c46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_02350
	moveq	#0,d0
c_02350:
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
	beq.w	line_192
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c42(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_191
line_192:
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fce(a6)
	move.l	$6c(a5),$68(a5)
c_023c0:
	move.l	-$7fce(a6),d0
	tst.l	d0
	beq.w	line_193
	lea	-$7c46(a6),a2
	move.l	-$7fce(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fce(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_023c0
line_193:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_02432
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_02432:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -FPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_194
	moveq	#1,d0
	move.l	d0,-$7d2e(a6)
	moveq	#0,d1
	move.w	-$7c42(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_194:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_02498
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_02498:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -CPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_195
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
	moveq	#0,d1
	move.w	-$7c42(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_195:
	move.l	$6c(a5),$68(a5)
c_024d6:
	moveq	#1,d1
	lea	-$7c46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_024e6
	moveq	#0,d0
c_024e6:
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
	lea	-$7c46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0250e
	moveq	#0,d0
c_0250e:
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
	beq.w	line_196
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c42(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_024d6
line_196:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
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
	lea	-$7c46(a6),a2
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
	beq.w	line_197
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_196
line_197:
	lea	-$7c46(a6),a1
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
	lea	-$7c46(a6),a1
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
	ble.s	c_02628
	move.l	d1,d0
c_02628:
	subq.l	#1,d0
	move.l	d0,-$7fce(a6)
	move.l	$6c(a5),$68(a5)
line_198:
	moveq	#0,d1
	move.w	-$7c42(a6),d1
	sub.l	-$7fce(a6),d1
	moveq	#1,d0
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fce(a6),d1
	lea	-$7c46(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_02668
	moveq	#0,d0
c_02668:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_199:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	c_02698
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	c_02698
	clr.w	d3
c_02698:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	c_026a0
	move.w	d0,d3
c_026a0:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_203
line_200:
	lea	-$7c34(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_201:
	move.l	-$7eae(a6),-$7fe2(a6)
	move.l	-$7eb2(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	-$7fe2(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	d0,-$7fca(a6)
line_202:
	move.l	-$7eb2(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,':'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0273a:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_0277e
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7fe2(a6)
	bra.w	c_0273a
c_0277e:
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_203:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_205
	moveq	#3,d1
	moveq	#1,d0
	lea	-$7c52(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_205:
	move.l	$6c(a5),$68(a5)
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_206:
	jsr	$1688(a5)			; MOUSEON
	jsr	$168c(a5)			; MOUSEOFF
line_207:
	moveq	#0,d0
	move.w	-$7c42(a6),d0
	tst.l	d0
	bne.w	line_208
	moveq	#0,d2
	moveq	#0,d3
	move.l	-$7eba(a6),d4
	move.l	-$7eb6(a6),d5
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
line_208:
	move.l	$6c(a5),$68(a5)
line_209:
	moveq	#24,d0
	moveq	#3,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	86,$1b,'b1',$1b,'c2  Dieser Compiler wurde mit dem OMIKRON.Compiler (sich selbst) ',$81,'bersetzt. ',$1b,'bo',$1b,'c0',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_212:
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.BAS'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c4c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_213:
	moveq	#0,d0
	move.w	-$7c42(a6),d0
	tst.l	d0
	bne.w	c_02942
	jsr	$1688(a5)			; MOUSEON
	lea	-$7c4c(a6),a0
	lea	-$7c46(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7eae(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	c_02948
c_02942:
	moveq	#1,d0
	move.l	d0,-$7eae(a6)
c_02948:
	move.l	$6c(a5),$68(a5)
	move.l	$4ba.l,d0
	move.l	d0,-$7d6a(a6)
line_214:
	moveq	#1,d1
	cmp.l	-$7eae(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7c42(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_215
	jsr	$1390(a5)			; END
line_215:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_219
	tst.l	-$7d2e(a6)
	bne.w	line_219
	jsr	$1688(a5)			; MOUSEON
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'[2][Wer soll die Flie',$9e,'komma-|berechnungen machen?][CPU 68000|FPU 68881]'
	moveq	#2,d2
	jsr	$17c8(a5)			; FORM_ALERT (button d2, text, result)
	move.l	d0,-$7fca(a6)
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#2,d0
	cmp.l	-$7fca(a6),d0
	ble.w	line_219
	moveq	#0,d0
	move.l	d0,-$7d5e(a6)
line_219:
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	line_220
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.BAS',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_220:
	move.l	$6c(a5),$68(a5)
	lea	-$7c4c(a6),a1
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
	move.w	-$7c48(a6),d1
	sub.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	-$7c4c(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_221:
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c46(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c40(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c46(a6),a1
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
	lea	-$7c46(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c22(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c3a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_222:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c40(a6),a1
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
	beq.w	line_223
	moveq	#53,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_223:
	moveq	#82,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#4,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$16a4(a5)			; FIELD channel (d0); its items follow
	moveq	#4,d1
	lea	-$7c34(a6),a0
	jsr	$16a8(a5)			; FIELD's item: size (d1) AS the string variable at a0
	move.l	$6c(a5),$68(a5)
line_224:
	moveq	#1,d1
	moveq	#1,d0
	jsr	$16b0(a5)			; PUT, GET channel (d0), record (d1)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7eaa(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#2,d1
	moveq	#1,d0
	jsr	$16b0(a5)			; PUT, GET channel (d0), record (d1)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7ea6(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d1
	moveq	#1,d0
	jsr	$16b0(a5)			; PUT, GET channel (d0), record (d1)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#4,d1
	moveq	#1,d0
	jsr	$16b0(a5)			; PUT, GET channel (d0), record (d1)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7e9e(a6)
	move.l	$6c(a5),$68(a5)
line_225:
	moveq	#1,d0
	jsr	$1520(a5)			; LOF
	add.l	d0,d0
	add.l	d0,d0
	move.l	d0,-$7e9a(a6)
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
line_226:
	moveq	#24,d1
	move.l	-$7eaa(a6),d2
	move.l	-$7ea6(a6),d0
	or.l	d2,d0
	move.l	-$7ea2(a6),d2
	or.l	d0,d2
	move.l	-$7e9e(a6),d0
	or.l	d2,d0
	lsr.l	d1,d0
	tst.l	d0
	beq.w	line_227
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$1b,'E? Cannot compile ASCII files',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_227:
	move.l	-$7ea6(a6),d1
	add.l	-$7eaa(a6),d1
	add.l	-$7ea2(a6),d1
	add.l	-$7e9e(a6),d1
	dc.w	$d2bc,$0000,$0010		; add.l	#$10,d1
	sub.l	-$7e9a(a6),d1
	moveq	#-4,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_228
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	12,$1b,'E? Bad file',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_228:
	move.l	-$7eaa(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	add.l	-$7ea6(a6),d0
	add.l	-$7ea2(a6),d0
	add.l	-$7e9e(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e96(a6)
line_229:
	lea	-$7c40(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7e96(a6),d2
	jsr	$16b8(a5)			; BLOAD name (d0), address (d2)
	move.l	$6c(a5),$68(a5)
	jsr	$17d8(a5)			; CLS
	moveq	#27,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'e'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_230:
	cmpi.l	#$140,-$7eba(a6)
	bne.w	line_231
	moveq	#0,d1
	moveq	#0,d0
	moveq	#4,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
	move.w	$ff8246.l,d0
	ext.l	d0
	move.l	d0,-$7e92(a6)
	move.w	$ff825e.l,d0
	ext.l	d0
	move.w	d0,$ff8246.l
line_231:
	moveq	#0,d1
	jsr	$13e8(a5)
	lea	-$7c16(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#13,d0
	jsr	$155c(a5)			; SPACE$
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c10(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$04
	jsr	$13e0(a5)
line_232:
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
	lea	c_02e2e(pc),a0
	moveq	#111,d2
	tst.l	d0
	bpl.s	c_02dde
	moveq	#108,d2
c_02dde:
	move.b	d2,(a0)
	move.l	-$7fe2(a6),d0
	bra.w	c_02e2c
c_02de8:
	move.l	-$7fe2(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7fe2(a6),d0
	dc.w	$d0bc,$0000,$009f		; add.l	#$9f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02e1a
c_02e06:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#-1,d0
	move.l	d0,(a0)
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_02e1a:
	cmp.l	a3,d0
	ble.w	c_02e06
	movea.l	(sp)+,a3
	move.l	-$7fe2(a6),d0
	add.l	(sp),d0
	move.l	d0,-$7fe2(a6)
c_02e2c:
	cmp.l	a3,d0
c_02e2e:
	bge.w	c_02de8
	addq.l	#4,sp
	movea.l	(sp)+,a3
line_233:
	move.l	-$7e96(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	move.l	d0,-$7e8e(a6)
	move.l	-$7eaa(a6),d0
	add.l	-$7e8e(a6),d0
	move.l	d0,-$7e8a(a6)
	move.l	-$7ea6(a6),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e86(a6)
	move.l	-$7ea2(a6),d0
	add.l	-$7e86(a6),d0
	move.l	d0,-$7e82(a6)
line_234:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compiling data...'
	jsr	$13e0(a5)
line_236:
	moveq	#2,d1
	move.l	-$7e82(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	move.w	#$8426,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
line_237:
	move.l	#$10000000,-$7cc6(a6)
	move.l	#$20000000,-$7cca(a6)
	move.l	#$40000000,-$7cc2(a6)
	move.l	#$8000000,-$7c8e(a6)
line_238:
	move.l	#$1000000,-$7e0e(a6)
line_239:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e82(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_02f04
c_02ee8:
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cc6(a6),(a2)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_02f04:
	cmp.l	a3,d0
	ble.w	c_02ee8
	movea.l	(sp)+,a3
line_240:
	move.l	-$7e86(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e82(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03052
line_241:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_260
line_242:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e7e(a6)
line_243:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e96(a6)
c_02f54:
	move.l	-$7e96(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_244
	subq.l	#1,-$7e96(a6)
	bra.w	c_02f54
line_244:
	moveq	#6,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_247
line_245:
	addq.l	#1,-$7e7a(a6)
line_246:
	bra.w	line_260
line_247:
	moveq	#8,d0
	cmp.l	-$7e7e(a6),d0
	sne	d0
	move.l	-$7e96(a6),d1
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
	move.l	-$7e96(a6),d0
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
	beq.w	line_250
line_248:
	addq.l	#1,-$7e76(a6)
line_249:
	bra.w	line_260
line_250:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_253
line_251:
	addq.l	#1,-$7e72(a6)
line_252:
	bra.w	line_260
line_253:
	cmpi.l	#$ff,-$7e7e(a6)
	bne.w	line_254
	addq.l	#1,-$7e6e(a6)
line_254:
	tst.l	-$7e7e(a6)
	bne.w	line_255
	addq.l	#1,-$7e6a(a6)
line_255:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_256
	addq.l	#1,-$7e66(a6)
line_256:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_257
	addq.l	#1,-$7e62(a6)
line_257:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_258
	addq.l	#1,-$7e5e(a6)
line_258:
	moveq	#7,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_259
	addq.l	#1,-$7e5a(a6)
line_259:
	moveq	#8,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_260
	addq.l	#1,-$7e56(a6)
line_260:
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_03052:
	cmp.l	a3,d0
	ble.w	line_241
	movea.l	(sp)+,a3
line_265:
	move.l	-$7e72(a6),d1
	add.l	-$7e62(a6),d1
	add.l	d1,d1
	move.l	-$7e66(a6),d2
	move.l	d2,d0
	add.l	d2,d2
	add.l	d0,d2
	move.l	-$7e6a(a6),d0
	move.l	d0,d3
	lsl.l	#2,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	add.l	-$7e5e(a6),d0
	dc.w	$90bc,$0000,$3fff		; sub.l	#$3fff,d0
	ble.w	line_266
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Too many variables',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_266:
	move.l	-$7e8a(a6),d0
	sub.l	-$7e8e(a6),d0
	jsr	$13a0(a5)			; long to single
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c0000000,d0
	moveq	#6,d1
	jsr	$1414(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e5a(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e7a(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e76(a6),d0
	jsr	$13a0(a5)			; long to single
	jsr	$13d4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7e52(a6)
	move.l	-$7e76(a6),d0
	add.l	-$7e7a(a6),d0
	move.l	d0,-$7e4e(a6)
line_267:
	move.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	move.w	#$842a,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e52(a6),d0
	move.l	d0,-(sp)
	move.w	#$842e,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e4e(a6),d0
	move.l	d0,-(sp)
	move.w	#$8432,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e4e(a6),d0
	move.l	d0,-(sp)
	move.w	#$8436,d0
	moveq	#1,d1
	move.l	#$ffff0030,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
line_268:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8a(a6),d0
	sub.l	-$7e8e(a6),d0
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
	bra.w	c_031e6
line_269:
	move.l	-$7fda(a6),d1
	move.l	d1,d0
	add.l	d1,d1
	add.l	d0,d1
	add.l	d1,d1
	move.l	-$7e8e(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	movea.l	-$7bd6(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_270:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_031e6:
	cmp.l	a3,d0
	ble.w	line_269
	movea.l	(sp)+,a3
	move.l	-$7fda(a6),-$7e4a(a6)
line_271:
	move.l	#$ffff8000,-$7e46(a6)
line_272:
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e46(a6),d0
	move.l	d0,-$7e42(a6)
line_273:
	move.l	-$7e66(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e42(a6),d0
	move.l	d0,-$7e3e(a6)
line_274:
	move.l	-$7e62(a6),d0
	lsl.l	#2,d0
	add.l	-$7e3e(a6),d0
	move.l	d0,-$7e3a(a6)
line_275:
	move.l	-$7e5e(a6),d0
	add.l	d0,d0
	add.l	-$7e3a(a6),d0
	move.l	d0,-$7e36(a6)
line_276:
	move.l	-$7e6e(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	-$7e36(a6),d0
	move.l	d0,-$7e32(a6)
line_277:
	move.l	-$7e86(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e82(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0357c
c_0326e:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fde(a6)
line_278:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_301
line_279:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fce(a6)
line_280:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e96(a6)
c_032ac:
	move.l	-$7e96(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_282
	subq.l	#1,-$7e96(a6)
	bra.w	c_032ac
line_282:
	moveq	#8,d1
	cmp.l	-$7fce(a6),d1
	sne	d1
	move.l	-$7e96(a6),d0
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
	move.l	-$7e96(a6),d1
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
	beq.w	line_285
line_283:
	move.l	-$7cca(a6),d1
	move.l	-$7cc2(a6),d0
	or.l	d1,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_284:
	bra.w	line_301
line_285:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_288
line_286:
	move.l	-$7e32(a6),d1
	move.l	-$7cc2(a6),d0
	eor.l	d1,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#4,-$7e32(a6)
line_287:
	bra.w	line_301
line_288:
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7cc6(a6),d0
	bne.w	line_301
line_289:
	tst.l	-$7fce(a6)
	bne.w	line_290
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e46(a6),(a2)
	moveq	#10,d0
	add.l	d0,-$7e46(a6)
line_290:
	moveq	#1,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_291
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e42(a6),(a2)
	addq.l	#6,-$7e42(a6)
line_291:
	moveq	#2,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_292
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e3e(a6),(a2)
	addq.l	#4,-$7e3e(a6)
line_292:
	moveq	#3,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_293
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e3a(a6),(a2)
	addq.l	#2,-$7e3a(a6)
line_293:
	cmpi.l	#$ff,-$7fce(a6)
	bne.w	line_294
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e36(a6),(a2)
	addq.l	#6,-$7e36(a6)
line_294:
	moveq	#7,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_295
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cc2(a6),(a2)
line_295:
	moveq	#8,d0
	cmp.l	-$7fce(a6),d0
	bne.w	line_301
line_296:
	move.l	-$7fda(a6),d1
	movea.l	d1,a0
	move.l	(a0),d1
	add.l	-$7e82(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_297:
	move.l	-$7e8e(a6),-$7fbe(a6)
c_03482:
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
	cmp.l	-$7e8a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_298
	addi.l	#$258,-$7fbe(a6)
	bra.w	c_03482
line_298:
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
	cmp.l	-$7e8a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_299
	moveq	#60,d0
	add.l	d0,-$7fbe(a6)
	bra.w	line_298
line_299:
	move.l	-$7fbe(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	line_300
	addq.l	#6,-$7fbe(a6)
	bra.w	line_299
line_300:
	move.l	-$7fbe(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	d1,d0
	bne.w	c_03560
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	line_301
c_03560:
	movea.l	-$7bda(a6),a2
	move.l	-$7fde(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7cc2(a6),(a2)
line_301:
	move.l	-$7fda(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fda(a6)
c_0357c:
	cmp.l	a3,d0
	ble.w	c_0326e
	movea.l	(sp)+,a3
line_307:
	move.l	-$7e6a(a6),d1
	move.l	d1,d0
	lsl.l	#2,d1
	add.l	d0,d1
	add.l	d1,d1
	dc.w	$92bc,$0000,$8000		; sub.l	#$8000,d1
	cmp.l	-$7e46(a6),d1
	seq	d1
	move.l	-$7e66(a6),d0
	move.l	d0,d2
	add.l	d0,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	-$7e46(a6),d0
	cmp.l	-$7e42(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_311
line_308:
	move.l	-$7e62(a6),d1
	lsl.l	#2,d1
	add.l	-$7e42(a6),d1
	cmp.l	-$7e3e(a6),d1
	seq	d1
	move.l	-$7e5e(a6),d0
	add.l	d0,d0
	add.l	-$7e3e(a6),d0
	cmp.l	-$7e3a(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_311
line_309:
	move.l	-$7e6e(a6),d1
	move.l	d1,d0
	add.l	d1,d1
	add.l	d0,d1
	add.l	d1,d1
	add.l	-$7e3a(a6),d1
	cmp.l	-$7e36(a6),d1
	seq	d1
	move.l	-$7e72(a6),d0
	lsl.l	#2,d0
	add.l	-$7e36(a6),d0
	cmp.l	-$7e32(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_311
line_310:
	jmp	(CHECK01_-code).l
line_311:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Var count mismatch',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l

CHECK01_:
	move.l	-$7e8a(a6),d0
	sub.l	-$7e8e(a6),d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$4(a0)
	move.l	-$7e5a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$8(a0)
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$c(a0)
	move.l	-$7e66(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$10(a0)
line_314:
	move.l	-$7e3a(a6),d0
	sub.l	-$7e42(a6),d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$14(a0)
	move.l	-$7e72(a6),d0
	lsl.l	#2,d0
	movea.l	-$7bc6(a6),a0
	move.l	d0,$18(a0)
line_315:
	moveq	#0,d1
	jsr	$13e8(a5)
line_316:
	move.l	-$7e8e(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8a(a6),d0
	dc.w	$90bc,$0000,$000c		; sub.l	#$c,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03718
line_319:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e2e(a6)
line_320:
	move.l	-$7fda(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e2a(a6)
line_321:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_19efc-code).l
	addq.l	#8,sp
line_324:
	move.l	-$7fda(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fda(a6)
c_03718:
	cmp.l	a3,d0
	ble.w	line_319
	movea.l	(sp)+,a3
line_325:
	move.l	-$7e8a(a6),d0
	subq.l	#6,d0
	move.l	d0,-$7fda(a6)
line_326:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7e2e(a6)
line_327:
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e2a(a6)
line_328:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_19efc-code).l
	addq.l	#8,sp
line_329:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
line_333:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e82(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03908
line_334:
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
line_335:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.l	-$7fe2(a6),d1
	eor.l	d0,d1
	cmp.l	-$7cc2(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	tst.l	-$7fe2(a6)
	sge	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fe2(a6),d2
	and.l	d0,d2
	move.l	-$7cc2(a6),d0
	and.l	d2,d0
	or.l	d1,d0
	tst.l	d0
	beq.w	ZEILE0
line_336:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	ZEILE0
line_337:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e7e(a6)
	cmpi.l	#$ff,-$7e7e(a6)
	bne.w	line_338
	moveq	#-1,d0
	move.l	d0,-$7e7e(a6)
line_338:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fe2(a6)
line_339:
	moveq	#6,d1
	cmp.l	-$7e7e(a6),d1
	sgt	d1
	tst.l	-$7fe2(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0386c
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
	addq.l	#4,sp
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	c_03850
	move.w	d0,d3
c_03850:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$ce
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	beq.w	line_340
	jmp	(ZEILE0-code).l
line_340:
	move.l	$6c(a5),$68(a5)
c_0386c:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
	addq.l	#4,sp
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'0'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_341
	jmp	(ZEILE0-code).l
line_341:
	move.l	$6c(a5),$68(a5)
line_342:
	tst.l	-$7e22(a6)
	bne.w	line_343
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	32,'Undefined statement(s) or DIM',$27,'s:',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
line_343:
	move.l	-$7fda(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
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
c_03908:
	cmp.l	a3,d0
	ble.w	line_334
	movea.l	(sp)+,a3
line_348:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	line_349
	jmp	(ENDE-code).l
line_349:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e52(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$7fffffff,(a2)
line_350:
	move.l	-$7c62(a6),d0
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
	move.l	-$7c5e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d29a-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7c5a(a6)
	move.l	$6c(a5),$68(a5)
line_351:
	moveq	#0,d0
	move.l	d0,-$7cba(a6)
line_352:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e82(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03c5e
line_353:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	line_362
line_354:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
	addq.l	#4,sp
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_355:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MULTITASKING_ALWAYS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_356
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_356:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	36,'PROC MULTITASKING_BETWEEN_STATEMENTS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_357
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_357:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'PROC TRACE_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_358
	move.l	-$7e0e(a6),d0
	addq.l	#3,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_358:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'PROC TRACE_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_359
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_359:
	move.l	$6c(a5),$68(a5)
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_03b4e
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'PROC FPU_ERRORS_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_360
	move.l	-$7e0e(a6),d0
	addq.l	#5,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_360:
	move.l	$6c(a5),$68(a5)
c_03b4e:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_362
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'PROC FPU_ERRORS_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_361
	move.l	-$7e0e(a6),d0
	addq.l	#6,d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_361:
	move.l	$6c(a5),$68(a5)
line_362:
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	sge	d0
	ext.w	d0
	ext.l	d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	(a2),d1
	and.l	d0,d1
	move.l	-$7cca(a6),d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_370
line_367:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	beq.w	line_370
line_368:
	tst.l	-$7cba(a6)
	bne.w	line_369
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Warning: Unused statement(s):'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7cba(a6)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
line_369:
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'; ',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_370:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_03c5e:
	cmp.l	a3,d0
	ble.w	line_353
	movea.l	(sp)+,a3
line_373:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'$1',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c1c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$154c(a5)			; VAL
	move.l	d4,d5
	move.w	d1,d3
	move.l	d0,d2
	move.l	#$de000000,d0
	moveq	#14,d1
	moveq	#0,d4
	jsr	$1430(a5)
	jsr	$1394(a5)			; double to long
	move.l	d0,d1
	move.l	#$31415926,d0
	eor.l	d1,d0
	sub.l	-$7c56(a6),d0
	cmp.l	-$7c5a(a6),d0
	beq.w	line_374
	move.l	$4.l,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7fe2(a6),a0
	movea.l	$4a2.w,a1
	movem.l	d6-d7/a3-a6,-(a1)
	move.l	a1,$4a2.w
	jsr	(a0)
	movea.l	$4a2.w,a1
	movem.l	(a1)+,d6-d7/a3-a6
	move.l	a1,$4a2.w
line_374:
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bd6(a6),a0
	moveq	#2,d0
	jsr	$16c4(a5)			; SORT [ASC] a(n) [TO b(0)]: a's address in a0, n in d4 (one dimension), b's in a1
line_375:
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	dc.w	$90bc,$0000,$0400		; sub.l	#$400,d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7e1e(a6),d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e1a(a6)
line_376:
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	17,'Compiling line...'
	jsr	$13e8(a5)
	moveq	#0,d0
	move.l	d0,-$7e16(a6)
	jsr	(line_409-code).l
	move.l	-$7e12(a6),-$7d22(a6)
line_377:
	move.l	-$7e1e(a6),d0
	add.l	-$7e1a(a6),d0
	cmp.l	-$7e12(a6),d0
	bge.w	line_378
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,'Out of system memory by'
	jsr	$13e0(a5)
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	sub.l	-$7e1e(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' bytes',$00
	jsr	$13e8(a5)
	jmp	(ENDE-code).l
line_378:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	line_379
	jmp	(ENDE-code).l
line_379:
	moveq	#0,d1
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e16(a6)
	jsr	(line_409-code).l
	move.l	-$7e12(a6),d0
	cmp.l	-$7d22(a6),d0
	beq.w	line_380
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'*1 Phase error',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
line_380:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	line_381
	jmp	(ENDE-code).l
line_381:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c3a(a6),a1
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
line_382:
	move.l	-$7fc2(a6),d0
	tst.l	d0
	beq.w	line_383
	moveq	#6,d0
	move.l	d0,-$7fda(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03e66
c_03e48:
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
c_03e66:
	cmp.l	a3,d0
	ble.w	c_03e48
	movea.l	(sp)+,a3
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$16d4(a5)			; KILL
	move.l	$6c(a5),$68(a5)
line_383:
	moveq	#0,d0
	move.w	-$7c2a(a6),d0
	addq.l	#1,d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7c8a(a6),d2
	move.l	d2,d0
	add.l	d2,d2
	add.l	d0,d2
	lsl.l	#2,d2
	move.l	-$7e8a(a6),d3
	sub.l	-$7e8e(a6),d3
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
line_384:
	moveq	#79,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c3a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; OPEN mode (d1, a character), channel (d0), name (d2), record length (d4; 128 if left out)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	#$601a,d0
	jsr	$15c0(a5)			; MKI$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
line_385:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7d46(a6)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d46(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_03f5a
c_03f2a:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7eae(a6)
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	-$7eae(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_03f5a:
	cmp.l	a3,d0
	ble.w	c_03f2a
	movea.l	(sp)+,a3
line_386:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e8a(a6),d0
	sub.l	-$7e8e(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7c8a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	lsl.l	#2,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d1
	move.w	-$7c2a(a6),d1
	addq.l	#1,d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e6a(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e5e(a6),d1
	add.l	d1,d1
	move.l	-$7e62(a6),d0
	lsl.l	#2,d0
	add.l	d1,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e6e(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7e72(a6),d0
	lsl.l	#2,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
line_388:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	moveq	#40,d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7df6(a6),d0
	sub.l	-$7e1a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	move.l	-$7c62(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
line_389:
	move.l	-$7e1a(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e12(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0409e
c_04070:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	jsr	$15c0(a5)			; MKI$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7fda(a6)
c_0409e:
	cmp.l	a3,d0
	ble.w	c_04070
	movea.l	(sp)+,a3
line_390:
	move.l	-$7e8e(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e8a(a6),d0
	subq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_04112
c_040c0:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	jsr	$15c0(a5)			; MKI$
	jsr	$13e0(a5)
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a722-code).l
	addq.l	#4,sp
	sub.l	-$7e1a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fda(a6)
c_04112:
	cmp.l	a3,d0
	ble.w	c_040c0
	movea.l	(sp)+,a3
line_391:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#2,d1
	move.l	-$7e82(a6),d0
	sub.l	-$7e86(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_041d8
line_392:
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ff000000,d0
	and.l	d1,d0
	cmp.l	-$7c8e(a6),d0
	bne.w	line_394
line_393:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	moveq	#2,d1
	move.l	-$7fda(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_19aec-code).l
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
	bmi.s	c_04192
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_04192
	clr.w	d1
c_04192:
	moveq	#8,d2
	cmp.w	d1,d2
	bcc.s	c_0419a
	move.w	d2,d1
c_0419a:
	jsr	$13e0(a5)
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	sub.l	-$7e1a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
line_394:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_041d8:
	cmp.l	a3,d0
	ble.w	line_392
	movea.l	(sp)+,a3
line_396:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	lea	-$7c2e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c2a(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_397
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
line_397:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0427c
c_04244:
	moveq	#1,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	movea.l	-$7bc2(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$14e0(a5)			; MIRROR$
	jsr	$13e0(a5)
	moveq	#0,d0
	jsr	$145c(a5)			; PRINT #: the channel for the PRINTs after it (0: the screen again)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0427c:
	cmp.l	a3,d0
	ble.w	c_04244
	movea.l	(sp)+,a3
line_398:
	moveq	#1,d0
	jsr	$14a8(a5)			; CLOSE
line_399:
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
	move.l	-$7e1e(a6),d0
	add.l	-$7e1a(a6),d0
	sub.l	-$7e12(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
line_400:
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes used:'
	jsr	$13e0(a5)
	move.l	-$7c92(a6),d0
	sub.l	-$7fe2(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7c86(a6),d0
	sub.l	-$7e1e(a6),d0
	add.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
line_401:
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
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7eb6(a6),d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7c82(a6)

ENDE:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
line_403:
	jsr	$1544(a5)			; INKEY$
	move.w	d1,d0
	ext.l	d0
	tst.l	d0
	beq.w	line_404
	move.l	$6c(a5),$68(a5)
	bra.w	line_403
line_404:
	move.l	-$7fd2(a6),d1
	move.l	-$7c82(a6),d0
	not.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_405
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_405:
	cmpi.l	#$140,-$7eba(a6)
	bne.w	line_406
	moveq	#0,d1
	moveq	#0,d0
	moveq	#16,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	move.l	-$7e92(a6),d0
	move.w	d0,$ff8246.l
line_406:
	move.l	-$7d9e(a6),d0
	tst.l	d0
	beq.w	line_407
	move.l	-$7c9e(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_407
	jsr	$1390(a5)			; END
line_407:
	jsr	$138c(a5)			; CLEAR
	jmp	(line_0-code).l

HILFE:
	moveq	#0,d0
	move.b	$fffa01.l,d0
	moveq	#0,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	bne.w	c_0447a
	jsr	$17cc(a5)
c_0447a:
	rts
line_409:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,$0d,'#     0',$16
	jsr	$13e0(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	moveq	#0,d0
	move.l	d0,-$7d32(a6)
line_412:
	moveq	#0,d0
	move.l	d0,-$7e0a(a6)
	moveq	#0,d0
	move.l	d0,-$7e06(a6)
	moveq	#0,d0
	move.l	d0,-$7df6(a6)
	moveq	#0,d0
	move.l	d0,-$7cb6(a6)
	moveq	#1,d0
	move.l	d0,-$7d42(a6)
line_413:
	moveq	#0,d0
	move.l	d0,-$7c6e(a6)
	moveq	#0,d0
	move.l	d0,-$7c6a(a6)
line_414:
	move.l	-$7e8a(a6),-$7e02(a6)
	move.l	-$7e86(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dfe(a6)
	move.l	-$7e1a(a6),-$7e12(a6)
line_415:
	move.l	-$7e8e(a6),-$7dfa(a6)
line_416:
	jsr	(line_428-code).l
line_417:
	jsr	(line_461-code).l
line_419:
	move.l	-$7dfe(a6),d0
	cmp.l	-$7e02(a6),d0
	bge.w	line_417
line_420:
	tst.l	-$7df6(a6)
	bne.w	line_423
line_421:
	move.l	-$7e12(a6),-$7df6(a6)
line_422:
	bra.w	line_424
line_423:
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dd6(a6),-(sp)
	jsr	(c_1d472-code).l
	addq.l	#8,sp
	move.l	-$7e12(a6),d0
	addq.l	#4,d0
	sub.l	-$7e1a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1d472-code).l
	addq.l	#8,sp
line_424:
	move.l	#$ffffff,-(sp)
	jsr	(c_1d4a8-code).l
	addq.l	#4,sp
line_426:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_427:
	rts
line_428:
	move.l	-$7dfe(a6),d0
	cmp.l	-$7e02(a6),d0
	blt.w	line_459
line_430:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e02(a6),d0
	bge.w	line_431
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*1 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_431:
	subq.l	#1,-$7e02(a6)
line_432:
	addq.l	#1,-$7e02(a6)
line_434:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e02(a6),d0
	bne.w	line_438
line_435:
	tst.l	-$7e16(a6)
	bne.w	c_04608
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e12(a6),(a2)
	bra.w	line_436
c_04608:
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e12(a6),d0
	beq.w	line_436
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'*2 Phase error',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_436:
	addq.l	#1,-$7e0a(a6)
line_437:
	bra.w	line_434
line_438:
	move.l	-$7dfa(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7e02(a6),d0
	sub.l	-$7e8a(a6),d0
	cmp.l	d1,d0
	bne.w	line_458
line_439:
	move.l	-$7dfa(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e26(a6)
	addq.l	#6,-$7dfa(a6)
line_440:
	move.l	-$7e26(a6),d0
	addq.l	#1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04870
line_441:
	tst.l	-$7d3a(a6)
	ble.w	line_444
line_442:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$0d,'#',$16
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e26(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_046c6
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_046c6:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
line_443:
	bra.w	line_451
line_444:
	move.l	-$7d32(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_046f6
	divs.w	d1,d0
	bvs.s	c_046f6
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_046fe
c_046f6:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_046fe:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0471e
	divs.w	d1,d0
	bvs.s	c_0471e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_04726
c_0471e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_04726:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	line_447
line_445:
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e26(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_446:
	bra.w	line_451
line_447:
	move.l	-$7d32(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_04776
	divs.w	d1,d0
	bvs.s	c_04776
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_0477e
c_04776:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_0477e:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0479e
	divs.w	d1,d0
	bvs.s	c_0479e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_047a6
c_0479e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_047a6:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	line_450
line_448:
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	moveq	#8,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e26(a6),d0
	moveq	#100,d1
	jsr	$1448(a5)
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_047e4
	divs.w	d1,d0
	bvs.s	c_047e4
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_047ec
c_047e4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_047ec:
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	-$7e26(a6),d0
	moveq	#10,d1
	jsr	$1448(a5)
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
line_449:
	bra.w	line_451
line_450:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,$0d,'#',$16
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'    ',$f2
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7e26(a6),d0
	jsr	$1420(a5)			; STR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	moveq	#6,d2
	cmp.w	d1,d2
	bcc.s	c_04850
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_04850:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d3a(a6)
	move.l	-$7e26(a6),-$7d32(a6)
line_451:
	move.l	-$7e26(a6),-$7d32(a6)
line_455:
	bra.w	line_456
c_04870:
	move.l	#$438,-$7dfa(a6)
line_456:
	bra.w	line_438
line_458:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_432
line_459:
	rts
line_461:
	bra.w	c_048a0
c_04892:
	move.l	(sp)+,-$7fd6(a6)
	move.l	(sp)+,-$7dea(a6)
	move.l	(sp)+,-$7dee(a6)
	rts
c_048a0:
	move.l	-$7dee(a6),-(sp)
	move.l	-$7dea(a6),-(sp)
	move.l	-$7fd6(a6),-(sp)
	pea	c_04892(pc)
line_462:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e02(a6)
line_465:
	moveq	#1,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#18,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_466
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e02(a6)
	jmp	(ENDCOMPI-code).l
line_466:
	moveq	#16,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_467
	addq.l	#1,-$7e02(a6)
	jmp	(ENDCOMPI-code).l
line_467:
	move.l	-$7cb6(a6),d0
	tst.l	d0
	beq.w	line_468
	move.l	#$0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_468:
	moveq	#3,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_469
	jmp	(ENDCOMPI-code).l
line_469:
	moveq	#6,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#12,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_492
line_470:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_471:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_472:
	jsr	(line_428-code).l
c_0499a:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	beq.w	line_473
	jsr	(line_461-code).l
	bra.w	c_0499a
line_473:
	addq.l	#1,-$7e02(a6)
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e02(a6),d0
	move.l	d0,-$7dee(a6)
	addq.l	#2,-$7e02(a6)
line_474:
	cmpi.l	#$cb,-$7dea(a6)
	sge	d1
	cmpi.l	#$d1,-$7dea(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_478
line_475:
	subq.l	#6,-$7e12(a6)
	move.l	#$6100,d1
	move.l	-$7e12(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dea(a6)
	addq.l	#2,-$7e12(a6)
line_476:
	move.l	-$7d0e(a6),-$7fd6(a6)
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_477:
	bra.w	line_480
line_478:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	line_479
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_479:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	jsr	(line_3476-code).l
	moveq	#0,d0
	move.l	d0,-$7fd6(a6)
line_480:
	jsr	(line_428-code).l
line_482:
	move.l	-$7dee(a6),d1
	cmp.l	-$7e02(a6),d1
	sgt	d1
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_483
	jsr	(line_461-code).l
	bra.w	line_482
line_483:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#2,d1
	seq	d1
	move.l	-$7dee(a6),d0
	cmp.l	-$7e02(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_488
line_484:
	move.l	-$7e12(a6),d0
	addq.l	#4,d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_485:
	addq.l	#1,-$7e02(a6)
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	-$7e02(a6),d0
	move.l	d0,-$7dee(a6)
	jsr	(line_3466-code).l
line_486:
	addq.l	#2,-$7e02(a6)
	jsr	(line_428-code).l
line_487:
	move.l	-$7dee(a6),d0
	cmp.l	-$7e02(a6),d0
	ble.w	line_488
	jsr	(line_461-code).l
	bra.w	line_487
line_488:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_490:
	move.l	-$7fd6(a6),d0
	tst.l	d0
	beq.w	line_491
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_491:
	jmp	(ENDCOMPI-code).l
line_492:
	moveq	#8,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_623
line_494:
	bra.w	c_04baa
c_04ba4:
	move.l	(sp)+,-$7d36(a6)
	rts
c_04baa:
	move.l	-$7cb6(a6),d0
	lea	-$7d36(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04ba4(pc)
line_495:
	move.l	-$7e02(a6),-$7dee(a6)
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_496:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e02(a6)
	lea	-$7e02(a6),a1
	lea	-$7dee(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
line_497:
	bra.w	c_04c08
c_04bfe:
	move.l	(sp)+,-$7c6a(a6)
	move.l	(sp)+,-$7c6e(a6)
	rts
c_04c08:
	moveq	#8,d0
	lea	-$7c6e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c6a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04bfe(pc)
line_498:
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),d1
	subq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f3		; sub.l	#$f3,d1
	seq	d1
	move.l	-$7e02(a6),d0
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
	beq.w	line_500
	moveq	#3,d0
	move.l	d0,-$7dda(a6)
line_500:
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
line_501:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_502:
	move.l	-$7de2(a6),d0
	moveq	#1,d1
	or.l	d0,d1
	subq.l	#1,d1
	seq	d1
	moveq	#6,d0
	cmp.l	-$7dee(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_504
	move.l	-$7de2(a6),d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_504:
	move.l	-$7dde(a6),-$7fc2(a6)
	jsr	(line_1974-code).l
	move.l	-$7fe2(a6),-$7dde(a6)
line_506:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_507:
	moveq	#2,d1
	cmp.l	-$7de2(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d36(a6),d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_511
line_508:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_509:
	bra.w	line_512
line_511:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#9,d0
	move.l	d0,-$7fe6(a6)
line_512:
	moveq	#16,d1
	moveq	#4,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	cmp.l	d2,d0
	bge.s	c_04da8
	move.l	d2,d0
c_04da8:
	lsl.l	d1,d0
	add.l	d0,-$7c6e(a6)
	move.l	$6c(a5),$68(a5)
line_514:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#45,d1
	sub.l	d1,d0
	bne.w	line_577
line_515:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_516:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	d0,d1
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_534
line_517:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_518:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_525
line_519:
	jsr	(line_619-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_520:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_521:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04eaa
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_522
c_04eaa:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_522:
	tst.l	-$7d82(a6)
	bge.w	c_04ee6
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	bra.w	line_523
c_04ee6:
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
line_523:
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_04f3e
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_524
c_04f3e:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_524:
	jmp	(EXNEXT-code).l
line_525:
	moveq	#2,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_534
line_527:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_528:
	jsr	(line_619-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_529:
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_530:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_0503c
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_531
c_0503c:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_531:
	tst.l	-$7d82(a6)
	bge.w	c_05078
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	bra.w	line_532
c_05078:
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
line_532:
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_050d0
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_533
c_050d0:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_533:
	jmp	(EXNEXT-code).l
line_534:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_537:
	moveq	#16,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	lsl.l	d1,d0
	add.l	d0,-$7c6e(a6)
	move.l	$6c(a5),$68(a5)
line_538:
	move.l	-$7e12(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7d82(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$6f,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_539:
	moveq	#1,d0
	cmp.l	-$7de2(a6),d0
	bge.w	c_051d0
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	bra.w	line_540
c_051d0:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_05204
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	bra.w	line_540
c_05204:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b3f6-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
line_540:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$6c,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_541:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_548
line_542:
	jsr	(line_619-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_543:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_544:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05330
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7efe(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_545
c_05330:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_545:
	move.l	-$7e12(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
line_546:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_053c0
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_547
c_053c0:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_547:
	jmp	(EXNEXT-code).l
line_548:
	moveq	#2,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_557
line_550:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_551:
	jsr	(line_619-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_552:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_553:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_054e2
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7efe(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_554
c_054e2:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_554:
	move.l	-$7e12(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
line_555:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05572
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_556
c_05572:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_556:
	jmp	(EXNEXT-code).l
line_557:
	moveq	#1,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_566
line_559:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f96(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7efe(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	jsr	(line_619-code).l
line_560:
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_561:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_562:
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_563:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_564:
	move.l	#$33,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$c,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_565:
	jmp	(EXNEXT-code).l
line_566:
	tst.l	-$7de2(a6)
	bne.w	line_575
line_568:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f96(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7efe(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	jsr	(line_619-code).l
line_569:
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_570:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_571:
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_572:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_573:
	move.l	#$34,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),d0
	sub.l	-$7d82(a6),d0
	move.l	d0,-(sp)
	move.l	-$7d82(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$14,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_574:
	jmp	(EXNEXT-code).l
line_575:
	bra.w	EXNEXT
line_577:
	moveq	#3,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_584
line_578:
	jsr	(line_619-code).l
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_579:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_580:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05b98
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_581
c_05b98:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_581:
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
line_582:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05c12
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_583
c_05c12:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_583:
	jmp	(EXNEXT-code).l
line_584:
	moveq	#2,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_592
line_586:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	jsr	(line_619-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_587:
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_588:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05d12
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	bra.w	line_589
c_05d12:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_589:
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
line_590:
	move.l	-$7d36(a6),d0
	tst.l	d0
	beq.w	c_05d8c
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_591
c_05d8c:
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_591:
	jmp	(EXNEXT-code).l
line_592:
	moveq	#1,d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_602
line_594:
	jsr	(line_619-code).l
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_595:
	move.l	#$93,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_596:
	jmp	(EXNEXT-code).l
line_602:
	tst.l	-$7de2(a6)
	bne.w	EXNEXT
line_604:
	jsr	(line_619-code).l
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_605:
	move.l	#$92,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	move.l	-$7dea(a6),d0
	addq.l	#2,d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
	jsr	(line_616-code).l
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp

EXNEXT:
	addq.l	#1,-$7e02(a6)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_615
	addq.l	#3,-$7e02(a6)
line_615:
	jmp	(ENDCOMPI-code).l
line_616:
	move.l	-$7c6a(a6),d0
	tst.l	d0
	beq.w	line_618
	move.l	-$7e12(a6),d0
	sub.l	-$7c6a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c6a(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_618:
	rts
line_619:
	bra.w	c_05f2e
c_05f24:
	move.l	(sp)+,-$7d82(a6)
	move.l	(sp)+,-$7dde(a6)
	rts
c_05f2e:
	move.l	-$7dde(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	pea	c_05f24(pc)
line_620:
	jsr	(line_3466-code).l
	jsr	(line_428-code).l
c_05f46:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#9,d1
	sub.l	d1,d0
	beq.w	line_621
	jsr	(line_461-code).l
	bra.w	c_05f46
line_621:
	move.l	-$7cb6(a6),d0
	tst.l	d0
	beq.w	line_622
	move.l	#$0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_622:
	rts
line_623:
	moveq	#10,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_640
line_625:
	bra.w	c_05f94
c_05f8a:
	move.l	(sp)+,-$7c6a(a6)
	move.l	(sp)+,-$7c6e(a6)
	rts
c_05f94:
	moveq	#10,d0
	lea	-$7c6e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c6a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05f8a(pc)
line_626:
	move.l	-$7e02(a6),-$7dee(a6)
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e02(a6),d0
	add.l	d1,d0
	move.l	d0,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7dee(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e02(a6)
	move.l	-$7e12(a6),-$7dea(a6)
line_627:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_628
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_628
	move.l	#$7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_628:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	line_629
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_629:
	jsr	(line_428-code).l
c_06048:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	beq.w	line_630
	jsr	(line_461-code).l
	bra.w	c_06048
line_630:
	move.l	-$7cb6(a6),d0
	tst.l	d0
	beq.w	line_631
	move.l	#$0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_631:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_632:
	cmpi.l	#$cb,-$7dee(a6)
	sge	d1
	cmpi.l	#$d1,-$7dee(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_635
line_633:
	subq.l	#6,-$7e12(a6)
	move.l	#$6100,d1
	move.l	-$7e12(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_634:
	bra.w	line_636
line_635:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
line_636:
	move.l	-$7dea(a6),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
line_638:
	move.l	-$7c6a(a6),d0
	tst.l	d0
	beq.w	line_639
	move.l	-$7e12(a6),d0
	sub.l	-$7c6a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c6a(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_639:
	jmp	(ENDCOMPI-code).l
line_640:
	moveq	#11,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_656
line_642:
	bra.w	c_06184
c_0617a:
	move.l	(sp)+,-$7c6a(a6)
	move.l	(sp)+,-$7c6e(a6)
	rts
c_06184:
	moveq	#11,d0
	lea	-$7c6e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7c6a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_0617a(pc)
line_643:
	addq.l	#2,-$7e02(a6)
	move.l	-$7e12(a6),-$7dee(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_644:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	beq.w	line_647
line_645:
	subq.l	#6,-$7e12(a6)
	move.l	#$6100,d1
	move.l	-$7e12(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dea(a6)
	addq.l	#2,-$7e12(a6)
line_646:
	bra.w	line_648
line_647:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	jsr	(line_3476-code).l
line_648:
	jsr	(line_428-code).l
line_649:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_650
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_650
	move.l	#$7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_650:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	line_651
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_651:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	beq.w	line_652
	jsr	(line_461-code).l
	bra.w	line_651
line_652:
	move.l	-$7cb6(a6),d0
	tst.l	d0
	beq.w	line_653
	move.l	#$0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_653:
	addq.l	#1,-$7e02(a6)
	move.l	#$0,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	-$7dee(a6),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d3ca-code).l
	addq.l	#4,sp
line_654:
	move.l	-$7c6a(a6),d0
	tst.l	d0
	beq.w	line_655
	move.l	-$7e12(a6),d0
	sub.l	-$7c6a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c6a(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_655:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_656:
	moveq	#13,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_672
line_658:
	addq.l	#3,-$7e02(a6)
	jsr	(line_3466-code).l
line_659:
	tst.l	-$7df6(a6)
	bne.w	line_662
line_660:
	move.l	-$7e12(a6),-$7df6(a6)
	move.l	-$7e12(a6),-$7dd6(a6)
	addq.l	#4,-$7e12(a6)
	jsr	(line_665-code).l
	move.l	-$7e12(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7df2(a6)
	move.l	-$7e1a(a6),-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_661:
	bra.w	line_664
line_662:
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dd6(a6),-(sp)
	jsr	(c_1d472-code).l
	addq.l	#8,sp
	move.l	-$7e12(a6),-$7dd6(a6)
	addq.l	#4,-$7e12(a6)
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1d472-code).l
	addq.l	#8,sp
	jsr	(line_665-code).l
line_663:
	move.l	-$7e12(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7df2(a6)
	move.l	#$0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_664:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_665:
	addq.l	#1,-$7e02(a6)
line_668:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_669:
	move.l	#$c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_670:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_665
line_671:
	rts
line_672:
	moveq	#14,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_807

PROCIN:
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
line_676:
	moveq	#7,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_679
line_677:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_678
	move.l	-$7c8e(a6),d1
	move.l	-$7e12(a6),d0
	or.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#1,-$7c8a(a6)
line_678:
	addq.l	#2,-$7e02(a6)
	jmp	(ENDCOMPI-code).l
line_679:
	moveq	#6,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_807
line_681:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	cmp.l	-$7e0e(a6),d1
	sge	d1
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d0
	lsr.l	d2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	move.l	-$7e0e(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	d2,d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_697
line_682:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	sub.l	-$7e0e(a6),d0
	move.l	d0,-$7fda(a6)
line_683:
	moveq	#1,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_684
	move.l	-$7d0a(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1cf56-code).l
	addq.l	#8,sp
line_684:
	moveq	#2,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_685
	move.l	-$7d0a(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1ceee-code).l
	addq.l	#8,sp
line_685:
	moveq	#3,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_686
	moveq	#1,d0
	move.l	d0,-$7cb6(a6)
line_686:
	moveq	#4,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_687
	moveq	#0,d0
	move.l	d0,-$7cb6(a6)
line_687:
	moveq	#5,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_688
	moveq	#1,d0
	move.l	d0,-$7d42(a6)
line_688:
	moveq	#6,d0
	cmp.l	-$7fda(a6),d0
	bne.w	line_689
	moveq	#0,d0
	move.l	d0,-$7d42(a6)
line_689:
	addq.l	#2,-$7e02(a6)
line_690:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_695
line_691:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_693:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#62,d1
	sub.l	d1,d0
	ble.w	line_691
line_694:
	addq.l	#1,-$7e02(a6)
line_695:
	jmp	(ENDCOMPI-code).l
line_697:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,-(sp)
	jsr	(c_1a722-code).l
	addq.l	#4,sp
	move.l	d0,-$7dd2(a6)
	move.l	$6c(a5),$68(a5)
line_699:
	addq.l	#2,-$7e02(a6)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_792
line_700:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_701:
	moveq	#0,d0
	move.l	d0,-$7de6(a6)
c_0666e:
	movea.l	-$7bce(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	line_702
	addq.l	#1,-$7de6(a6)
	bra.w	c_0666e
line_702:
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
	moveq	#0,d0
	move.l	d0,-$7dc6(a6)
	move.l	-$7e02(a6),-$7dee(a6)
line_703:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
	bra.w	c_0679a
line_704:
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	jsr	(line_1951-code).l
line_705:
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
line_706:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#0,d0
	subq.b	#2,d0
	and.l	d1,d0
	moveq	#62,d1
	sub.l	d1,d0
	bne.w	line_709
line_707:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_709
line_708:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	beq.w	line_709
	addq.l	#4,-$7dc6(a6)
line_709:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0679a:
	cmp.l	a3,d0
	ble.w	line_704
	movea.l	(sp)+,a3
line_712:
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_713:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_714:
	moveq	#0,d0
	move.l	d0,-$7dba(a6)
line_715:
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
	bra.w	c_06bf6
line_716:
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
	move.l	d0,-$7de2(a6)
line_717:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_718:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e02(a6),d2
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
	beq.w	line_744
line_719:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_720:
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7db2(a6)
	cmpi.l	#$ff,-$7db2(a6)
	bne.w	line_721
	moveq	#-1,d0
	move.l	d0,-$7db2(a6)
line_721:
	tst.l	-$7db2(a6)
	slt	d1
	tst.l	-$7de2(a6)
	slt	d0
	eor.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_722
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'Type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_722:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_741
line_723:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_738
line_724:
	tst.l	-$7db2(a6)
	bge.w	line_728
line_725:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7dba(a6),d0
	add.l	-$7dca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7efe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_726:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_727:
	bra.w	line_735
line_728:
	jsr	(line_3739-code).l
line_729:
	move.l	-$7de2(a6),d1
	cmp.l	-$7db2(a6),d1
	seq	d1
	tst.l	-$7db2(a6)
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_732
line_730:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_731:
	bra.w	line_733
line_732:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1ee08-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_733:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06aba
	move.l	d1,d0
c_06aba:
	add.l	-$7dca(a6),d0
	add.l	-$7dba(a6),d0
	move.l	d0,-(sp)
	move.l	-$7efe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_735:
	addq.l	#4,-$7dba(a6)
line_737:
	bra.w	line_739
line_738:
	jsr	(line_795-code).l
line_739:
	bra.w	line_742
line_741:
	jsr	(line_795-code).l
line_742:
	bra.w	line_748
line_744:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e0		; sub.l	#$e0,d0
	sge	d0
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ef		; sub.l	#$ef,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_747
line_745:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1e398-code).l
	lea	$1a(sp),sp
	move.l	$6c(a5),$68(a5)
line_746:
	bra.w	line_748
line_747:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_748:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06be2
	move.l	d1,d0
c_06be2:
	add.l	d0,-$7dca(a6)
	move.l	$6c(a5),$68(a5)
line_751:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_06bf6:
	cmp.l	a3,d0
	bge.w	line_716
	movea.l	(sp)+,a3
line_752:
	move.l	-$7dd2(a6),-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_753:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
	bra.w	c_07116
line_754:
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
	move.l	d0,-$7de2(a6)
line_755:
	move.l	-$7dc2(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_785
line_756:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_757:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e02(a6),d2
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
	beq.w	line_782
line_758:
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7db2(a6)
	cmpi.l	#$ff,-$7db2(a6)
	bne.w	line_759
	moveq	#-1,d0
	move.l	d0,-$7db2(a6)
line_759:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_760:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_768
line_761:
	subq.l	#4,-$7dba(a6)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dba(a6),d0
	add.l	-$7dca(a6),d0
	move.l	d0,-(sp)
	move.l	-$7efe(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_762:
	move.l	-$7db2(a6),d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_765
line_763:
	tst.l	-$7db2(a6)
	bge.w	c_06e48
	move.l	#$0,-(sp)
	move.l	-$7f72(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_764
c_06e48:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_764:
	bra.w	line_766
line_765:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1f554-code).l
	lea	$10(sp),sp
	move.l	-$7db2(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_766:
	bra.w	line_779
line_768:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_769:
	move.l	-$7db2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	add.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
line_770:
	move.l	-$7db2(a6),d0
	cmp.l	-$7de2(a6),d0
	bne.w	line_777
line_771:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	line_774
line_772:
	jsr	(line_3739-code).l
	tst.l	-$7db2(a6)
	bge.w	c_06fba
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_773
c_06fba:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_773:
	bra.w	line_775
line_774:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_775:
	bra.w	line_779
line_777:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1f554-code).l
	lea	$10(sp),sp
	move.l	-$7db2(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
line_778:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_0707c
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
	bra.w	line_779
c_0707c:
	move.l	#$ffffffff,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_779:
	bra.w	line_783
line_782:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_070b6
	move.l	d1,d0
c_070b6:
	add.l	d0,-$7dbe(a6)
	move.l	$6c(a5),$68(a5)
line_783:
	bra.w	line_786
line_785:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_070de
	move.l	d1,d0
c_070de:
	add.l	d0,-$7dbe(a6)
	move.l	$6c(a5),$68(a5)
line_786:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7de2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07102
	move.l	d1,d0
c_07102:
	sub.l	d0,-$7dca(a6)
	move.l	$6c(a5),$68(a5)
line_788:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_07116:
	cmp.l	a3,d0
	ble.w	line_754
	movea.l	(sp)+,a3
line_789:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7dc6(a6),d0
	add.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_790:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_791:
	bra.w	line_793
line_792:
	move.l	-$7dd2(a6),-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
line_793:
	jmp	(ENDCOMPI-code).l
line_795:
	tst.l	-$7db2(a6)
	bge.w	line_799
line_797:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_798:
	bra.w	line_804
line_799:
	move.l	-$7de2(a6),d0
	cmp.l	-$7db2(a6),d0
	bne.w	line_802
line_800:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_0720e
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
	bra.w	line_801
c_0720e:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_801:
	bra.w	line_804
line_802:
	moveq	#2,d0
	cmp.l	-$7db2(a6),d0
	ble.w	c_07270
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1f1e0-code).l
	lea	$10(sp),sp
	bra.w	line_803
c_07270:
	move.l	#$1,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1ee08-code).l
	lea	$10(sp),sp
line_803:
	move.l	-$7de2(a6),-(sp)
	move.l	-$7db2(a6),-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_804:
	rts
line_807:
	moveq	#15,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_975
line_810:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e02(a6)
line_811:
	moveq	#54,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_900
line_812:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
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
line_813:
	move.l	-$7e0e(a6),d1
	cmp.l	-$7dce(a6),d1
	sle	d1
	move.l	-$7e0e(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	-$7dce(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_822
line_814:
	addq.l	#3,-$7e02(a6)
line_815:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_820
line_816:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_818:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_816
line_819:
	move.l	-$7cfa(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e02(a6)
line_820:
	jmp	(ENDCOMPI-code).l
line_822:
	addq.l	#3,-$7e02(a6)
	move.l	-$7e02(a6),-$7dee(a6)
	move.l	-$7e12(a6),-$7dea(a6)
line_832:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_896
line_833:
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
	moveq	#4,d0
	move.l	d0,-$7cde(a6)
	moveq	#0,d0
	move.l	d0,-$7cda(a6)
line_834:
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	addq.l	#1,-$7eb6(a6)
line_836:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_837
	addq.l	#1,-$7e02(a6)
line_837:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_838:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_839
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_839:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07456
	move.l	d1,d0
c_07456:
	add.l	d0,-$7cda(a6)
	move.l	$6c(a5),$68(a5)
line_840:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0747a
	move.l	d1,d0
c_0747a:
	add.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
line_841:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_842
	addq.l	#4,-$7cde(a6)
line_842:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_834
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#0,d0
	move.l	d0,-$7cee(a6)
	moveq	#0,d0
	move.l	d0,-$7cea(a6)
line_843:
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_07a7e
line_844:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_845:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_856
line_846:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_847:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_848
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_848:
	tst.l	-$7cee(a6)
	bne.w	line_849
	move.l	-$7cea(a6),d0
	tst.l	d0
	beq.w	c_075da
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7cea(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	bra.w	c_075f6
c_075da:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7cda(a6),d0
	add.l	-$7cde(a6),d0
	move.l	d0,-(sp)
	move.l	-$7efe(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
c_075f6:
	moveq	#1,d0
	move.l	d0,-$7cee(a6)
line_849:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07616
	move.l	d1,d0
c_07616:
	sub.l	d0,-$7cda(a6)
	move.l	$6c(a5),$68(a5)
line_850:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_07656
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7cde(a6)
	bra.w	line_851
c_07656:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_851:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_852
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_852:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_853:
	tst.l	-$7dda(a6)
	bge.w	c_0775a
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_854
c_0775a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_854:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_077a2
	move.l	d1,d0
c_077a2:
	sub.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
line_855:
	bra.w	line_863
line_856:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_857:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_858
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_858:
	move.l	-$7cee(a6),d0
	tst.l	d0
	beq.w	c_07882
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0786e
	move.l	d1,d0
c_0786e:
	move.l	d0,-$7cea(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7cee(a6)
	bra.w	line_859
c_07882:
	move.l	-$7cea(a6),d0
	tst.l	d0
	beq.w	line_859
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_078a6
	move.l	d1,d0
c_078a6:
	add.l	d0,-$7cea(a6)
	move.l	$6c(a5),$68(a5)
line_859:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_078ca
	move.l	d1,d0
c_078ca:
	sub.l	d0,-$7cda(a6)
	move.l	$6c(a5),$68(a5)
line_860:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_0790a
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7cde(a6)
	bra.w	line_861
c_0790a:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_861
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_861:
	tst.l	-$7dda(a6)
	bge.w	c_079d4
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_862
c_079d4:
	moveq	#2,d1
	cmp.l	-$7dda(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_07a24
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
	bra.w	line_862
c_07a24:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_862:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07a6a
	move.l	d1,d0
c_07a6a:
	sub.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
line_863:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_07a7e:
	cmp.l	a3,d0
	bge.w	line_844
	movea.l	(sp)+,a3
line_865:
	jsr	(line_3379-code).l
line_866:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dee(a6),d0
	beq.w	line_867
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*2 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_867:
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e12(a6),(a2)
	addq.l	#1,-$7e0a(a6)
line_868:
	move.l	-$7eb6(a6),d0
	tst.l	d0
	beq.w	line_869
	move.l	-$7f96(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7efe(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_869:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0808c
line_870:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	line_884
line_871:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_872:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_873
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_873:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	tst.l	-$7dda(a6)
	bge.w	c_07c34
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_874
c_07c34:
	jsr	(line_3739-code).l
line_874:
	tst.l	-$7dda(a6)
	bge.w	c_07cce
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f72(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_875
c_07cce:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_875:
	tst.l	-$7dda(a6)
	bge.w	line_879
line_876:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_877
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_877:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1f92c-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_878:
	bra.w	line_881
line_879:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_880:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_881
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_881:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_883
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_883:
	bra.w	line_891
line_884:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_885:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_886
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_886:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	tst.l	-$7dda(a6)
	bge.w	c_07ed8
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_887
c_07ed8:
	jsr	(line_3739-code).l
line_887:
	tst.l	-$7dda(a6)
	bge.w	c_07f72
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_888
c_07f72:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_888:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_889
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_889:
	tst.l	-$7dda(a6)
	bge.w	c_08028
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1f92c-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_890
c_08028:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_890:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_891
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_891:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0808c:
	cmp.l	a3,d0
	ble.w	line_870
	movea.l	(sp)+,a3
line_893:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_894:
	move.l	-$7dea(a6),d0
	sub.l	-$7e12(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
line_895:
	bra.w	line_898
line_896:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dee(a6),d0
	beq.w	line_897
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*3 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_897:
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e12(a6),(a2)
	addq.l	#1,-$7e0a(a6)
line_898:
	jmp	(ENDCOMPI-code).l
line_900:
	moveq	#69,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_909
line_902:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e02(a6)
line_903:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_904
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$3a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_904:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_905
	addq.l	#1,-$7e02(a6)
line_905:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_906
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$3b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_906:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_907
	addq.l	#1,-$7e02(a6)
line_907:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_908
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$3c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_908:
	jmp	(ENDCOMPI-code).l
line_909:
	moveq	#121,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_913
line_911:
	addq.l	#1,-$7e02(a6)
	move.l	#$3d,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
line_912:
	jmp	(ENDCOMPI-code).l
line_913:
	move.l	-$7de6(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_975
line_915:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_916:
	move.l	-$7e02(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_929
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_929:
	move.l	-$7dda(a6),d1
	moveq	#2,d0
	cmp.l	d1,d0
	ble.s	c_08334
	move.l	d1,d0
c_08334:
	move.l	d0,-$7ca2(a6)
line_930:
	addq.l	#2,-$7e02(a6)
	move.l	-$7e02(a6),-$7dee(a6)
	jsr	(line_3466-code).l
line_931:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e02(a6),d0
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
	beq.w	line_966
line_932:
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_933:
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	addq.l	#1,-$7eb6(a6)
line_935:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_936:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_937
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_937:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0840c
	move.l	d1,d0
c_0840c:
	add.l	d0,-$7cde(a6)
	move.l	$6c(a5),$68(a5)
line_938:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_939
	addq.l	#4,-$7cde(a6)
line_939:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_933
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_940:
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_08696
line_941:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_942:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_943:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_944
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_944:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	c_08546
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_945
c_08546:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_945
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_945:
	tst.l	-$7dda(a6)
	bge.w	c_08610
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_946
c_08610:
	moveq	#2,d1
	cmp.l	-$7dda(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08660
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
	bra.w	line_946
c_08660:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_946:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_08696:
	cmp.l	a3,d0
	bge.w	line_941
	movea.l	(sp)+,a3
line_947:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_948
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_948:
	jsr	(line_3379-code).l
line_949:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dee(a6),d0
	beq.w	line_950
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*4 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_950:
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e12(a6),(a2)
	addq.l	#1,-$7e0a(a6)
line_951:
	move.l	-$7eb6(a6),d0
	tst.l	d0
	beq.w	line_952
	move.l	-$7f96(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7efe(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_952:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_953
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_953:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_08a84
line_954:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_955:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
line_956:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_957
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_957:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	tst.l	-$7dda(a6)
	bge.w	c_088d0
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7f92(a6),-$7d52(a6)
	bra.w	line_958
c_088d0:
	jsr	(line_3739-code).l
line_958:
	tst.l	-$7dda(a6)
	bge.w	c_0896a
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_959
c_0896a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_959:
	cmpi.l	#$f8,-$7fe2(a6)
	ble.w	line_960
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_960:
	tst.l	-$7dda(a6)
	bge.w	c_08a20
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1f92c-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_961
c_08a20:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_961:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_962
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_962:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_08a84:
	cmp.l	a3,d0
	ble.w	line_954
	movea.l	(sp)+,a3
line_963:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_964:
	move.l	-$7dea(a6),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
line_965:
	bra.w	line_970
line_966:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_967
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	jsr	(line_3379-code).l
line_967:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dee(a6),d0
	beq.w	line_968
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'*5 Unassigned sourcelabel'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_968:
	movea.l	-$7bd2(a6),a2
	move.l	-$7e0a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e12(a6),(a2)
	addq.l	#1,-$7e0a(a6)
line_969:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	line_970
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7dea(a6),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
line_970:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_08bfa
line_972:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ca2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	jsr	(line_3379-code).l
line_973:
	bra.w	line_974
c_08bfa:
	move.l	-$7ca2(a6),-$7cce(a6)
line_974:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_975:
	moveq	#17,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1070
line_978:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
line_979:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_995
line_980:
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dee(a6)
	move.l	-$7dee(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7dee(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7dee(a6),d0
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
line_981:
	cmpi.l	#$f3,-$7de6(a6)
	bne.w	line_982
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_982:
	cmpi.l	#$f2,-$7de6(a6)
	bne.w	line_983
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d82(a6),d1
	dc.w	$d2bc,$0000,$0080		; add.l	#$80,d1
	moveq	#-1,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08d40
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_983
c_08d40:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_983:
	cmpi.l	#$f1,-$7de6(a6)
	bne.w	line_984
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1ff72-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1ff72-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08e22
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08e22:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_984:
	cmpi.l	#$f0,-$7de6(a6)
	bne.w	line_985
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_08ee2
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_08ee2
	clr.w	d1
c_08ee2:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7dce(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08f34
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08f34:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_985:
	cmpi.l	#$ef,-$7de6(a6)
	bne.w	line_986
	movea.l	-$7bee(a6),a2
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
	beq.w	c_08fca
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_986
c_08fca:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7dce(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_986:
	cmpi.l	#$f8,-$7de6(a6)
	ble.w	line_987
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	cmpi.l	#$fc,-$7de6(a6)
	bge.w	line_987
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_987:
	cmpi.l	#$ff,-$7de6(a6)
	bne.w	line_988
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_090a4
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
	bra.w	line_988
c_090a4:
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
line_988:
	cmpi.l	#$fe,-$7de6(a6)
	bne.w	line_989
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_989:
	cmpi.l	#$fd,-$7de6(a6)
	bne.w	line_990
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_990:
	cmpi.l	#$fc,-$7de6(a6)
	bne.w	line_991
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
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
	beq.w	c_091a2
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_991
c_091a2:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_991:
	cmpi.l	#$fb,-$7de6(a6)
	bne.w	line_992
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	jsr	$139c(a5)			; double to single
	move.w	d1,-$7fec(a6)
	move.l	d0,-$7fea(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1ff72-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1ff72-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_09284
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_09284:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_992:
	cmpi.l	#$fa,-$7de6(a6)
	bne.w	line_993
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_09344
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_09344
	clr.w	d1
c_09344:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_09394
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_09394:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_993:
	cmpi.l	#$f9,-$7de6(a6)
	bne.w	line_994
	movea.l	-$7bee(a6),a2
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
	beq.w	c_09414
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_994
c_09414:
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_994:
	jmp	(ENDCOMPI-code).l
line_995:
	tst.l	-$7dda(a6)
	blt.w	line_1033
line_997:
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7c7a(a6)
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7c76(a6)
line_998:
	cmpi.l	#$f0,-$7c7a(a6)
	sge	d0
	cmpi.l	#$f4,-$7c7a(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c76(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7c7a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1009
line_999:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1000:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d1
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
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d0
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
line_1001:
	cmpi.l	#$f0,-$7c7a(a6)
	seq	d1
	cmpi.l	#$f1,-$7c7a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1005
line_1002:
	jsr	(line_3739-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_09586
	move.l	-$7f92(a6),-$7caa(a6)
	bra.w	c_0958c
c_09586:
	move.l	-$7f9a(a6),-$7caa(a6)
c_0958c:
	move.l	-$7caa(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5a(a6),d0
	move.l	d0,-$7c72(a6)
line_1003:
	move.l	-$7c7a(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dda(a6)
	move.l	-$7caa(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c72(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1004:
	bra.w	line_1007
line_1005:
	cmpi.l	#$f2,-$7c7a(a6)
	bne.w	c_09608
	move.l	-$7ebe(a6),-$7dda(a6)
	bra.w	line_1006
c_09608:
	move.l	-$7ec2(a6),-$7dda(a6)
line_1006:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1007:
	jmp	(ENDCOMPI-code).l
line_1009:
	cmpi.l	#$f0,-$7c76(a6)
	sge	d0
	cmpi.l	#$f4,-$7c76(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c7a(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7c76(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1021
line_1011:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1012:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_1013:
	cmpi.l	#$f0,-$7c76(a6)
	seq	d1
	cmpi.l	#$f1,-$7c76(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1017
line_1014:
	jsr	(line_3739-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_09724
	move.l	-$7f92(a6),-$7caa(a6)
	bra.w	c_0972a
c_09724:
	move.l	-$7f9a(a6),-$7caa(a6)
c_0972a:
	move.l	-$7caa(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5a(a6),d0
	move.l	d0,-$7c72(a6)
line_1015:
	move.l	-$7c76(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dda(a6)
	move.l	-$7caa(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7c72(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1016:
	bra.w	line_1019
line_1017:
	cmpi.l	#$f2,-$7c76(a6)
	bne.w	c_097a6
	move.l	-$7ebe(a6),-$7dda(a6)
	bra.w	line_1018
c_097a6:
	move.l	-$7ec2(a6),-$7dda(a6)
line_1018:
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1019:
	jmp	(ENDCOMPI-code).l
line_1021:
	cmpi.l	#$f0,-$7c7a(a6)
	sge	d0
	cmpi.l	#$f4,-$7c7a(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7c7a(a6),d0
	cmp.l	-$7c76(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1033
line_1023:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_1024:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d1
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
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d0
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
line_1025:
	cmpi.l	#$f0,-$7c7a(a6)
	seq	d1
	cmpi.l	#$f1,-$7c7a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1029
line_1026:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1027:
	move.l	-$7c7a(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dda(a6)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1028:
	bra.w	line_1031
line_1029:
	cmpi.l	#$f2,-$7c7a(a6)
	bne.w	c_09952
	move.l	-$7ebe(a6),-$7dda(a6)
	bra.w	line_1030
c_09952:
	move.l	-$7ec2(a6),-$7dda(a6)
line_1030:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1031:
	jmp	(ENDCOMPI-code).l
line_1033:
	movea.l	-$7bee(a6),a2
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d16(a6)
	movea.l	-$7bee(a6),a0
	move.l	$4(a0),-$7dee(a6)
line_1036:
	move.l	-$7d16(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	bne.w	line_1046
	move.l	-$7dee(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	seq	d0
	move.l	-$7d16(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7dee(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d16(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7dee(a6),d0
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
	beq.w	line_1046
line_1037:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_09a14:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	line_1038
	subq.l	#1,-$7d7e(a6)
	bra.w	c_09a14
line_1038:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7d16(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d16(a6),d0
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
line_1039:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_1046
line_1040:
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1041:
	cmpi.l	#$c9,-$7de6(a6)
	bne.w	line_1042
	jsr	(line_1061-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1042:
	cmpi.l	#$ca,-$7de6(a6)
	bne.w	line_1043
	jsr	(line_1061-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1043:
	cmpi.l	#$db,-$7de6(a6)
	bne.w	line_1044
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1044:
	cmpi.l	#$dc,-$7de6(a6)
	bne.w	line_1045
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1045:
	cmpi.l	#$dd,-$7de6(a6)
	bne.w	line_1046
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1afc8-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1046:
	move.l	-$7d16(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	bne.w	line_1057
	move.l	-$7dee(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	seq	d0
	move.l	-$7d16(a6),d2
	addq.l	#1,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7dee(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	cmp.l	d2,d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d16(a6),d2
	addq.l	#2,d2
	movea.l	d2,a0
	moveq	#0,d2
	move.b	(a0),d2
	move.l	-$7dee(a6),d0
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
	beq.w	line_1057
line_1049:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_09c14:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	line_1050
	subq.l	#1,-$7d7e(a6)
	bra.w	c_09c14
line_1050:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7d16(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d16(a6),d0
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
line_1051:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_1057
line_1052:
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1053:
	cmpi.l	#$c9,-$7de6(a6)
	bne.w	line_1054
	jsr	(line_1061-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1054:
	cmpi.l	#$ca,-$7de6(a6)
	bne.w	line_1055
	jsr	(line_1061-code).l
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1055:
	cmpi.l	#$db,-$7de6(a6)
	bne.w	line_1056
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1056:
	cmpi.l	#$dc,-$7de6(a6)
	bne.w	line_1057
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1057:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1060:
	move.l	-$7dde(a6),-$7fc2(a6)
	jsr	(line_1974-code).l
	jmp	(ENDCOMPI-code).l
line_1061:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	INC2
line_1063:
	move.l	-$7ece(a6),-$7db6(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
line_1064:
	moveq	#8,d0
	cmp.l	-$7eb2(a6),d0
	slt	d0
	cmpi.l	#$80,-$7eb2(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d2
	cmp.l	-$7eb2(a6),d2
	sle	d2
	moveq	#-8,d0
	cmp.l	-$7eb2(a6),d0
	sgt	d0
	and.w	d2,d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1065
	jmp	(INC2-code).l
line_1065:
	bra.w	line_1068

INC2:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7fba(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
line_1068:
	rts
line_1070:
	moveq	#19,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1107

PRINTIN:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	line_1074
	addq.l	#1,-$7e02(a6)
	move.l	#$35,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7daa(a6)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1074
	addq.l	#1,-$7e02(a6)
line_1074:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1075
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1075:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1104
line_1076:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1077
	move.l	-$7c9a(a6),d0
	tst.l	d0
	beq.w	c_09f40
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	c_09f1a
	move.b	(a0),d0
c_09f1a:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	c_09f70
c_09f40:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$17,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
c_09f70:
	addq.l	#1,-$7e02(a6)
	jmp	(ENDPRINT-code).l
line_1077:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	line_1078
	addq.l	#1,-$7e02(a6)
	jmp	(ENDPRINT-code).l
line_1078:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	line_1081
line_1079:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$3f,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7da6(a6)
	addq.l	#1,-$7e02(a6)
line_1080:
	bra.w	ENDPRINT
line_1081:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00bd		; sub.l	#$bd,d0
	bne.w	line_1084
line_1082:
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$76,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1083:
	bra.w	ENDPRINT
line_1084:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1085:
	move.l	-$7e02(a6),d0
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
	beq.w	c_0a0ac
	moveq	#1,d0
	move.l	d0,-$7eae(a6)
	bra.w	line_1086
c_0a0ac:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	d0,-$7eae(a6)
line_1086:
	move.l	-$7c9a(a6),d0
	tst.l	d0
	beq.w	line_1087
	moveq	#2,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	d0,-$7eae(a6)
line_1087:
	tst.l	-$7dda(a6)
	bge.w	line_1094
line_1088:
	move.l	-$7c9a(a6),d0
	tst.l	d0
	beq.w	line_1093
line_1089:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1090:
	move.l	#$16,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1091:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1092:
	bra.w	line_1094
line_1093:
	moveq	#24,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7eae(a6),d0
	add.l	d0,-$7e02(a6)
line_1094:
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	bge.w	line_1097
	moveq	#10,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7eae(a6),d0
	add.l	d0,-$7e02(a6)
line_1097:
	tst.l	-$7dda(a6)
	bne.w	line_1098
	moveq	#29,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7eae(a6),d0
	add.l	d0,-$7e02(a6)
line_1098:
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1099
	moveq	#32,d0
	sub.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7eae(a6),d0
	add.l	d0,-$7e02(a6)
line_1099:
	move.l	-$7c9a(a6),d0
	tst.l	d0
	beq.w	ENDPRINT
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	ENDPRINT
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp

ENDPRINT:
	bra.w	line_1075
line_1104:
	move.l	-$7daa(a6),d0
	tst.l	d0
	beq.w	line_1105
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7daa(a6)
line_1105:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	line_1106
	move.l	#$40,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7da6(a6)
line_1106:
	moveq	#0,d0
	move.l	d0,-$7c9a(a6)
	jmp	(ENDCOMPI-code).l
line_1107:
	moveq	#25,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1115
line_1109:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1112
line_1110:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1111:
	bra.w	line_1113
line_1112:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1113:
	move.l	#$3e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1115:
	moveq	#26,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1117
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7daa(a6)
	jmp	(PRINTIN-code).l
line_1117:
	moveq	#28,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1163
line_1118:
	moveq	#0,d0
	move.l	d0,-$7fc6(a6)

INPUTIN:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	line_1121
	addq.l	#1,-$7e02(a6)
	move.l	#$36,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1121
	addq.l	#1,-$7e02(a6)
line_1121:
	move.l	-$7e02(a6),-$7dee(a6)
	jsr	(line_1951-code).l
line_1122:
	move.l	-$7fc6(a6),-$7dde(a6)
line_1123:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	line_1128
line_1124:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$16,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1125:
	addq.l	#1,-$7e02(a6)
	move.l	-$7e02(a6),-$7dee(a6)
	jsr	(line_1951-code).l
line_1126:
	moveq	#1,d0
	move.l	d0,-$7dde(a6)
line_1127:
	bra.w	line_1123
line_1128:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	line_1151
line_1129:
	tst.l	-$7dde(a6)
	bne.w	line_1130
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3f,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$20,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1130:
	addq.l	#1,-$7e02(a6)
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1131:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a544
	jsr	(line_1951-code).l
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1132
c_0a544:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1132:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1133
	addq.l	#1,-$7e02(a6)
line_1133:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a59e
	move.l	-$7e02(a6),-$7dee(a6)
	jsr	(line_1951-code).l
	bra.w	line_1134
c_0a59e:
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
line_1134:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1135
	addq.l	#1,-$7e02(a6)
line_1135:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a5fa
	jsr	(line_1951-code).l
	move.l	#$1fcc3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1136
c_0a5fa:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$ff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1136:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1137
	addq.l	#1,-$7e02(a6)
line_1137:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a672
	jsr	(line_1951-code).l
	move.l	#$1fcc7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1138
c_0a672:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$5f,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1138:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1139
	addq.l	#1,-$7e02(a6)
line_1139:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a6f0
	move.l	-$7e02(a6),-$7dea(a6)
	jsr	(line_1951-code).l
	move.l	#$1fccf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1140
c_0a6f0:
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1140:
	move.l	#$45,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1141:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1145
line_1142:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	line_1143
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1143:
	lea	-$7e02(a6),a1
	lea	-$7dee(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_1951-code).l
	move.l	-$7dda(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	jsr	(line_1974-code).l
	move.l	-$7dee(a6),-$7e02(a6)
line_1144:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	line_1145
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1145:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	line_1149
line_1147:
	tst.l	-$7dee(a6)
	bne.w	line_1148
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1148:
	lea	-$7e02(a6),a1
	lea	-$7dea(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_1951-code).l
	move.l	-$7dda(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	jsr	(line_1974-code).l
	move.l	-$7dea(a6),-$7e02(a6)
line_1149:
	bra.w	line_1161
line_1151:
	move.l	-$7dee(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e02(a6)
line_1152:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1154:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dde(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1155:
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	bge.w	line_1156
	move.l	#$41,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1156:
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1157
	move.l	#$47,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1157:
	tst.l	-$7dda(a6)
	bne.w	line_1158
	move.l	#$42,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1158:
	tst.l	-$7dda(a6)
	bge.w	line_1159
	move.l	#$43,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1159:
	jsr	(line_1974-code).l
	moveq	#1,d0
	move.l	d0,-$7dde(a6)
line_1160:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1152
	move.l	#$44,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1161:
	jmp	(ENDCOMPI-code).l
line_1163:
	moveq	#29,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1182
line_1165:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1168
line_1166:
	move.l	#$1,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1167:
	bra.w	line_1180
line_1168:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	line_1171
line_1169:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1170:
	bra.w	line_1172
line_1171:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1172:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1174
	addq.l	#1,-$7e02(a6)
line_1174:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1177
line_1175:
	jsr	(line_1951-code).l
	move.l	#$1f8c1,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1176:
	bra.w	line_1178
line_1177:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1178:
	move.l	#$be,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1180:
	jmp	(ENDCOMPI-code).l
line_1182:
	moveq	#30,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1193
line_1184:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1187
line_1185:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$48,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1186:
	bra.w	line_1191
line_1187:
	subq.l	#1,-$7e02(a6)
line_1188:
	addq.l	#1,-$7e02(a6)
	move.l	#$48,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
line_1190:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1188
line_1191:
	jmp	(ENDCOMPI-code).l
line_1193:
	moveq	#31,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1208
line_1195:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1198
line_1196:
	move.l	#$1,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7e1a(a6),-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_1197:
	bra.w	line_1205
line_1198:
	jsr	(line_1951-code).l
line_1199:
	tst.l	-$7dda(a6)
	bge.w	line_1204
line_1200:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1201:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1202
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1202:
	move.l	#$77,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1203:
	bra.w	line_1205
line_1204:
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
	move.l	#$138c,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_1205:
	jmp	(ENDCOMPI-code).l
line_1208:
	moveq	#32,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1231
line_1210:
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1211:
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7eda(a6),d1
	cmp.l	-$7db6(a6),d1
	seq	d1
	move.l	-$7e1a(a6),d0
	cmp.l	-$7eb2(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1213
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_1213:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1214:
	rts
line_1215:
	move.l	(sp)+,-$7d86(a6)
	lea	$14(sp),a1
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0ac16:
	lea	$4(sp),a1
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1215(pc)
line_1216:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_1217
c_0ac3e:
	lea	$14(sp),a1
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts
c_0ac54:
	lea	$4(sp),a1
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0ac3e(pc)
	move.l	#$1f8c0,-$7d86(a6)
line_1217:
	tst.l	-$7dda(a6)
	bge.w	line_1218
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$4b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7f7a(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
	rts
line_1218:
	movea.l	-$7bee(a6),a2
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
	bne.w	line_1223
line_1219:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	move.l	d0,-$7db6(a6)
line_1220:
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
line_1221:
	move.l	-$7e8e(a6),-$7eb2(a6)
c_0ad4e:
	move.l	-$7eb2(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7db6(a6),d0
	bge.w	line_1222
	addq.l	#6,-$7eb2(a6)
	bra.w	c_0ad4e
line_1222:
	move.l	-$7eda(a6),-$7db6(a6)
	move.l	-$7eb2(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a722-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
	rts
line_1223:
	movea.l	-$7bee(a6),a2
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
	bne.w	line_1228
line_1225:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	move.l	(a2),-$7eb2(a6)
line_1226:
	move.l	-$7eda(a6),-$7db6(a6)
	move.l	-$7eb2(a6),d1
	move.l	#$ff000000,d0
	and.l	d1,d0
	cmp.l	-$7c8e(a6),d0
	bne.w	line_1227
	move.l	-$7eb2(a6),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-$7eb2(a6)
	rts
line_1227:
	move.l	-$7eb2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a722-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
	rts
line_1228:
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$4a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7f7a(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
line_1230:
	rts
line_1231:
	moveq	#33,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1238

LISTIN:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1235
	jsr	(line_1951-code).l
line_1235:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1236
	addq.l	#1,-$7e02(a6)
line_1236:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1237
	jsr	(line_1951-code).l
line_1237:
	jmp	(ENDCOMPI-code).l
line_1238:
	moveq	#35,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1243
line_1240:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#33,d1
	sub.l	d1,d0
	bne.w	line_1241
	addq.l	#1,-$7e02(a6)
	jmp	(ENDCOMPI-code).l
line_1241:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1242:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$4c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1243:
	moveq	#36,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1245
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1245:
	moveq	#37,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1246
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1246:
	moveq	#38,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1275
line_1247:
	subq.l	#1,-$7e02(a6)
line_1248:
	addq.l	#1,-$7e02(a6)
line_1250:
	jsr	(line_1951-code).l
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
line_1251:
	movea.l	-$7bf2(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bf2(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0b0e0
line_1252:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_0b070:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_1253
	subq.l	#1,-$7d7e(a6)
	bra.w	c_0b070
line_1253:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	addq.l	#1,-$7eb2(a6)
line_1254:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0b0e0:
	cmp.l	a3,d0
	bge.w	line_1252
	movea.l	(sp)+,a3
line_1255:
	movea.l	-$7bf2(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_1256:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_0b106:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_1257
	subq.l	#1,-$7d7e(a6)
	bra.w	c_0b106
line_1257:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	addq.l	#1,-$7eb2(a6)
line_1258:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_1259:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1260:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1261:
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1262:
	cmpi.l	#$f8,-$7de6(a6)
	ble.w	c_0b23e
	move.l	-$7de6(a6),d0
	dc.w	$90bc,$0000,$00fa		; sub.l	#$fa,d0
	move.l	d0,-$7dda(a6)
	bra.w	line_1263
c_0b23e:
	move.l	-$7de6(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7dda(a6)
line_1263:
	tst.l	-$7dda(a6)
	bge.w	line_1264
	moveq	#48,d0
	move.l	d0,-$7eae(a6)
line_1264:
	tst.l	-$7dda(a6)
	bne.w	line_1265
	moveq	#80,d0
	move.l	d0,-$7eae(a6)
line_1265:
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1266
	moveq	#48,d0
	move.l	d0,-$7eae(a6)
line_1266:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1267
	moveq	#32,d0
	move.l	d0,-$7eae(a6)
line_1267:
	moveq	#3,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1268
	moveq	#16,d0
	move.l	d0,-$7eae(a6)
line_1268:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1269
	moveq	#8,d0
	move.l	d0,-$7eae(a6)
line_1269:
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_1270
	moveq	#1,d0
	move.l	d0,-$7eae(a6)
line_1270:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	moveq	#16,d1
	move.l	-$7dda(a6),d0
	lsl.l	d1,d0
	add.l	-$7eae(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1271:
	move.l	#$1a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1272:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eb2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_1273:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1248
line_1274:
	jmp	(ENDCOMPI-code).l
line_1275:
	moveq	#39,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1277
	move.l	#$38,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1277:
	moveq	#40,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1278
	jsr	(line_1951-code).l
	jmp	(ENDCOMPI-code).l
line_1278:
	moveq	#41,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1282
line_1279:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1280
	jsr	(line_1951-code).l
line_1280:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1281
	addq.l	#4,-$7e02(a6)
line_1281:
	jmp	(ENDCOMPI-code).l
line_1282:
	moveq	#42,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1302
line_1284:
	move.l	-$7e02(a6),-$7dee(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1285:
	subq.l	#1,-$7e02(a6)
line_1286:
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	addq.l	#1,-$7eb6(a6)
	jsr	(line_1951-code).l
line_1288:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00d9		; sub.l	#$d9,d1
	seq	d1
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1286
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00d9		; sub.l	#$d9,d1
	seq	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7e02(a6),d0
	sub.l	d1,d0
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_1289:
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0b4ac
line_1290:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1291:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0b4ac:
	cmp.l	a3,d0
	bge.w	line_1290
	movea.l	(sp)+,a3
line_1292:
	movea.l	-$7bde(a6),a0
	move.l	(a0),-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1293:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$4a2,-(sp)
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1294:
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$78c0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_1295:
	move.l	#$4a2,-(sp)
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1296:
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
line_1297:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$4a2,-(sp)
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1298:
	move.l	#$78c0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_1299:
	move.l	#$4a2,-(sp)
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1300:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_1301:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jmp	(ENDCOMPI-code).l
line_1302:
	moveq	#43,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1304
	jmp	(ENDCOMPI-code).l
line_1304:
	moveq	#44,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1305
	jmp	(ENDCOMPI-code).l
line_1305:
	moveq	#46,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1306
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$21,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1306:
	moveq	#47,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1311
line_1307:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1308
	jsr	(line_1951-code).l
line_1308:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1309
	addq.l	#1,-$7e02(a6)
line_1309:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1310
	jsr	(line_1951-code).l
line_1310:
	jmp	(ENDCOMPI-code).l
line_1311:
	moveq	#48,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	moveq	#49,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#50,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1330
line_1313:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
line_1314:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1317
line_1315:
	move.l	-$7eda(a6),-$7d52(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7cf2(a6)
	move.l	$6c(a5),$68(a5)
line_1316:
	bra.w	line_1318
line_1317:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f7a(a6),-$7d52(a6)
line_1318:
	jsr	(line_1951-code).l
line_1320:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1324
line_1321:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7cd6(a6)
	move.l	$6c(a5),$68(a5)
line_1322:
	moveq	#-128,d1
	cmp.l	-$7cd6(a6),d1
	sle	d1
	cmpi.l	#$80,-$7cd6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b844
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-$7d4e(a6)
	bra.w	line_1323
c_0b844:
	move.l	-$7ece(a6),-$7d4e(a6)
line_1323:
	bra.w	line_1325
line_1324:
	move.l	#$1f9c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7fba(a6),-$7d4e(a6)
line_1325:
	moveq	#48,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1327
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1327:
	moveq	#49,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1328
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1328:
	moveq	#50,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1329
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1329:
	jmp	(ENDCOMPI-code).l
line_1330:
	moveq	#51,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1332
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1332:
	moveq	#52,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1338
line_1333:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1336
line_1334:
	jsr	(line_1951-code).l
	move.l	-$7cce(a6),d0
	cmp.l	-$7dda(a6),d0
	beq.w	line_1335
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Warning: RETURN type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fd2(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1335:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1336:
	jsr	(line_3379-code).l
	jmp	(ENDCOMPI-code).l
line_1338:
	moveq	#54,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1340
	addq.l	#1,-$7e02(a6)
	jmp	(PROCIN-code).l
line_1340:
	moveq	#55,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1403
line_1341:
	jsr	(line_3466-code).l
line_1342:
	subq.l	#1,-$7e02(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1343:
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	addq.l	#1,-$7eb6(a6)
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	line_1345
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1345:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1343
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
line_1346:
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0bd42
line_1347:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
line_1348:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_1349
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_1349:
	move.l	-$7e02(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1357
line_1350:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1351:
	tst.l	-$7dda(a6)
	bge.w	line_1354
line_1352:
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1353:
	bra.w	line_1355
line_1354:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_1355:
	bra.w	line_1366
line_1357:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1358:
	tst.l	-$7dda(a6)
	bge.w	line_1362
line_1359:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	add.l	-$7eb2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
line_1360:
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1361:
	bra.w	line_1366
line_1362:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_1365
line_1363:
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dda(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	add.l	-$7eb2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_1364:
	bra.w	line_1366
line_1365:
	move.l	#$1,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1366:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0bd42:
	cmp.l	a3,d0
	bge.w	line_1347
	movea.l	(sp)+,a3
line_1370:
	jsr	(line_3379-code).l
line_1371:
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dea(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_1372:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0c178
line_1373:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7fc2(a6),-$7dde(a6)
	move.l	-$7dda(a6),-$7de2(a6)
	move.l	-$7e02(a6),-$7dee(a6)
line_1374:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0be16
line_1375:
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1376:
	moveq	#1,d0
	cmp.l	-$7de2(a6),d0
	bge.w	c_0bdfa
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_1377
c_0bdfa:
	tst.l	-$7de2(a6)
	bne.w	c_0be0c
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_1377
c_0be0c:
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
line_1377:
	bra.w	line_1378
c_0be16:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
line_1378:
	move.l	#$1f8c0,d1
	move.l	-$7fe2(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1379:
	tst.l	-$7dda(a6)
	bge.w	line_1392
line_1380:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	line_1386
line_1381:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1382:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f72(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1383:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1384:
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	-$7f92(a6),-$7d52(a6)
line_1385:
	bra.w	line_1388
line_1386:
	jsr	(line_3739-code).l
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_0bf30
	move.l	-$7f92(a6),-$7caa(a6)
	bra.w	c_0bf36
c_0bf30:
	move.l	-$7f9a(a6),-$7caa(a6)
c_0bf36:
	move.l	-$7caa(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3a(a6),d0
	move.l	d0,-$7ca6(a6)
line_1387:
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ca6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1388:
	move.l	-$7dee(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1390
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1390:
	tst.l	-$7fe2(a6)
	bne.w	line_1391
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1391:
	bra.w	line_1400
line_1392:
	move.l	-$7dee(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7dee(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
line_1393:
	move.l	-$7dee(a6),d0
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
	cmp.l	-$7dda(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1396
line_1394:
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1395:
	bra.w	line_1397
line_1396:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1397:
	move.l	-$7dee(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	line_1399
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1399:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	line_1400
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_1400:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0c178:
	cmp.l	a3,d0
	ble.w	line_1373
	movea.l	(sp)+,a3
line_1402:
	move.l	-$7dea(a6),d0
	sub.l	-$7e12(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1403:
	moveq	#56,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1410
line_1405:
	jsr	(line_1951-code).l
	movea.l	-$7bee(a6),a2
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
	bne.w	c_0c20a
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	movea.l	-$7bee(a6),a2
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
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_1406
c_0c20a:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1406:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1407:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c34e
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1408
c_0c34e:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1408:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c3b4
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1409
c_0c3b4:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$80,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1409:
	move.l	#$c6,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1410:
	moveq	#57,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1421
line_1412:
	move.l	#$c7,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
line_1413:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1415:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#24,d1
	sub.l	d1,d0
	bne.w	line_1418
line_1416:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$c8,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1417:
	bra.w	line_1419
line_1418:
	move.l	#$c9,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1419:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1413
	jmp	(ENDCOMPI-code).l
line_1421:
	moveq	#58,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#59,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1426
line_1423:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1424:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1425:
	moveq	#58,d0
	cmp.l	-$7de6(a6),d0
	bne.w	c_0c550
	move.l	#$ca,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	c_0c55e
c_0c550:
	move.l	#$cb,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
c_0c55e:
	jmp	(ENDCOMPI-code).l
line_1426:
	moveq	#60,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1431
line_1428:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1429:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c5dc
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1430
c_0c5dc:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1430:
	move.l	#$cc,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1431:
	moveq	#61,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1442
line_1433:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1434:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1438
line_1435:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1436:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1437:
	bra.w	line_1440
line_1438:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1439:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$7d00,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1440:
	move.l	#$cd,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1442:
	move.l	-$7de6(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#65,d1
	sub.l	d1,d0
	bne.w	line_1449
line_1444:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
line_1445:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1446:
	move.l	#$1f8c3,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1447:
	moveq	#64,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1448
	move.l	#$d5,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1448:
	moveq	#65,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1449
	move.l	#$d6,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1449:
	moveq	#66,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1473
line_1451:
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),-$7dee(a6)
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
line_1452:
	move.l	-$7dee(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7dee(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de2(a6)
	cmpi.l	#$ff,-$7de2(a6)
	bne.w	line_1453
	moveq	#-1,d0
	move.l	d0,-$7de2(a6)
line_1453:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cb2(a6)
	cmpi.l	#$ff,-$7cb2(a6)
	bne.w	line_1454
	moveq	#-1,d0
	move.l	d0,-$7cb2(a6)
line_1454:
	move.l	-$7cb2(a6),d1
	cmp.l	-$7de2(a6),d1
	sne	d1
	moveq	#5,d0
	cmp.l	-$7de2(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1455
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'SWAP type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1455:
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1456:
	move.l	#$1fac0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	jsr	(line_3739-code).l
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f7a(a6),d0
	move.l	d0,-$7cae(a6)
line_1457:
	moveq	#1,d0
	cmp.l	-$7de2(a6),d0
	bge.w	line_1460
line_1458:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1f1e0-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
line_1459:
	bra.w	line_1470
line_1460:
	tst.l	-$7de2(a6)
	blt.w	line_1465
line_1461:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cae(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1462:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cae(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1463:
	tst.l	-$7de2(a6)
	bne.w	line_1464
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cae(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1464:
	bra.w	line_1470
line_1465:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_0cb06
	move.l	-$7f92(a6),-$7caa(a6)
	bra.w	c_0cb0c
c_0cb06:
	move.l	-$7f9a(a6),-$7caa(a6)
c_0cb0c:
	move.l	-$7caa(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3a(a6),d0
	move.l	d0,-$7ca6(a6)
line_1466:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1467:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f76(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cae(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1468:
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ca6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1469:
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7caa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ca6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1470:
	jmp	(ENDCOMPI-code).l
line_1473:
	moveq	#67,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1484
line_1475:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e02(a6)
line_1476:
	moveq	#28,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1477
	move.l	#$46,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fc6(a6)
	jmp	(INPUTIN-code).l
line_1477:
	addq.l	#1,-$7e02(a6)
line_1478:
	moveq	#88,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1479
	move.l	#$d7,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1479:
	cmpi.l	#$a4,-$7de6(a6)
	bne.w	line_1480
	move.l	#$d8,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1480:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_1484
line_1481:
	move.l	(sp)+,-$7c96(a6)
	rts
c_0cd06:
	lea	$4(sp),a1
	lea	-$7c96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1481(pc)
line_1482:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7c96(a6),-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1483:
	rts
line_1484:
	moveq	#68,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1491
line_1487:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0cd9c
line_1488:
	move.l	#$bf,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_1951-code).l
	jsr	(line_1974-code).l
line_1489:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1490
	addq.l	#1,-$7e02(a6)
line_1490:
	bra.w	line_1487
c_0cd9c:
	jmp	(ENDCOMPI-code).l
line_1491:
	moveq	#69,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1515
line_1493:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1494:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1495
	addq.l	#1,-$7e02(a6)
line_1495:
	moveq	#0,d0
	move.l	d0,-$7dde(a6)
line_1496:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1497
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7dde(a6)
line_1497:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1498
	addq.l	#1,-$7e02(a6)
line_1498:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1499
	jsr	(line_1951-code).l
	move.l	#$1f8e0,d1
	move.l	-$7dde(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7dde(a6)
line_1499:
	move.l	-$7dde(a6),d0
	tst.l	d0
	beq.w	line_1502
line_1500:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_1501
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1501:
	move.l	#$d9,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1502:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1504
	addq.l	#1,-$7e02(a6)
line_1504:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1505
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$da,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1505:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1506
	addq.l	#1,-$7e02(a6)
line_1506:
	moveq	#0,d0
	move.l	d0,-$7dde(a6)
line_1507:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1508
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7dde(a6)
line_1508:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1509
	addq.l	#1,-$7e02(a6)
line_1509:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1510
	jsr	(line_1951-code).l
	move.l	#$1f8e0,d1
	move.l	-$7dde(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7dde(a6)
line_1510:
	move.l	-$7dde(a6),d0
	tst.l	d0
	beq.w	line_1513
line_1511:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_1512
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1512:
	move.l	#$db,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1513:
	jmp	(ENDCOMPI-code).l
line_1515:
	moveq	#70,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1549
line_1517:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d11a
	jsr	(line_1951-code).l
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	tst.l	d0
	bne.w	c_0d0e4
	jmp	(NOEXIT-code).l
	bra.w	line_1518
c_0d0e4:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_0d108
	neg.l	d0
c_0d108:
	subq.l	#1,d0
	beq.w	line_1518
	jmp	(NOEXIT-code).l
line_1518:
	move.l	$6c(a5),$68(a5)
c_0d11a:
	tst.l	-$7fe2(a6)
	ble.w	line_1540
line_1519:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1532
line_1520:
	move.l	-$7c6e(a6),d0
	tst.l	d0
	beq.w	line_1529
line_1521:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
line_1522:
	move.l	-$7c6e(a6),d0
	ext.l	d0
	subq.l	#8,d0
	bne.w	line_1525
line_1523:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7c6e(a6),d0
	swap	d0
	ext.l	d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1524:
	bra.w	line_1526
line_1525:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7c6e(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_1526:
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_1528:
	bra.w	line_1530
line_1529:
	jmp	(NOEXIT-code).l
line_1530:
	bra.w	line_1537
line_1532:
	move.l	-$7c6e(a6),d0
	tst.l	d0
	beq.w	line_1536
line_1533:
	move.l	-$7c6a(a6),d0
	tst.l	d0
	beq.w	line_1534
	move.l	-$7e12(a6),d0
	sub.l	-$7c6a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7c6a(a6),-(sp)
	jsr	(c_1d356-code).l
	addq.l	#8,sp
line_1534:
	move.l	#$0,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7c6a(a6)
	addq.l	#2,-$7e12(a6)
line_1535:
	bra.w	line_1537
line_1536:
	jsr	(line_3379-code).l
line_1537:
	bra.w	line_1543
line_1540:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$3c,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1541:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1543
line_1542:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_1543:
	jmp	(ENDCOMPI-code).l

NOEXIT:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'Bad EXIT',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1547:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1548
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1548:
	jmp	(ENDCOMPI-code).l
line_1549:
	moveq	#71,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1557
line_1551:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1554
line_1552:
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1553:
	bra.w	line_1555
line_1554:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_1555:
	move.l	#$dc,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1557:
	moveq	#72,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1565
line_1559:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1562
line_1560:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1561:
	bra.w	line_1563
line_1562:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_1563:
	move.l	#$dd,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1565:
	moveq	#73,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1569
line_1567:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1568
	jsr	(line_1951-code).l
line_1568:
	jmp	(ENDCOMPI-code).l
line_1569:
	moveq	#74,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1595
line_1571:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cbe(a6)
line_1572:
	moveq	#39,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1573
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	jsr	(line_1211-code).l
	move.l	#$51,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1573:
	moveq	#87,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1574
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	jsr	(line_1211-code).l
	move.l	#$de,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1574:
	moveq	#35,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1575
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	jsr	(line_1211-code).l
	move.l	#$df,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1575:
	moveq	#107,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1576
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	jsr	(line_1211-code).l
	move.l	#$e0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1576:
	moveq	#104,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1577
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	jsr	(line_1211-code).l
	move.l	#$e1,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1577:
	moveq	#43,d0
	cmp.l	-$7cbe(a6),d0
	bne.w	line_1578
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	jmp	(ENDCOMPI-code).l
line_1578:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1595
line_1579:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1580:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
line_1581:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	line_1583
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_1583
	move.l	-$7dea(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.b	d0,(a0)
line_1583:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dea(a6)
line_1584:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8e0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac16-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1585:
	moveq	#32,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1586
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1beb2-code).l
	addq.l	#8,sp
line_1586:
	moveq	#51,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1587
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
line_1587:
	moveq	#71,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1588
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1588:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1589
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_1589
	move.l	-$7dee(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e12(a6),d0
	sub.l	-$7dee(a6),d0
	move.b	d0,(a0)
line_1589:
	moveq	#32,d0
	cmp.l	-$7de6(a6),d0
	beq.w	line_1590
	move.l	#$0,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dee(a6)
line_1590:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1581
line_1591:
	move.l	-$7dee(a6),d0
	tst.l	d0
	beq.w	line_1592
	subq.l	#2,-$7e12(a6)
line_1592:
	moveq	#71,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1593
	move.l	#$dc,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1593:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_1594
	move.l	-$7dea(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	-$7e12(a6),d0
	sub.l	-$7dea(a6),d0
	move.b	d0,(a0)
line_1594:
	jmp	(ENDCOMPI-code).l
line_1595:
	moveq	#75,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1616
line_1598:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#29,d1
	sub.l	d1,d0
	bne.w	line_1603
line_1599:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1600:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_1601
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_1601:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1602:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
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
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$e5,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1603:
	move.l	#$1f8c0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_0da78-code).l
	lea	$c(sp),sp
line_1605:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de2(a6)
	addq.l	#1,-$7e02(a6)
	cmpi.l	#$ff,-$7de2(a6)
	bne.w	line_1606
	moveq	#-1,d0
	move.l	d0,-$7de2(a6)
line_1606:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1607:
	move.l	-$7e02(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#76,d1
	sub.l	d1,d0
	bne.w	line_1608
	jsr	(line_1951-code).l
	move.l	#$1f9c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$e3,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1608:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#77,d1
	sub.l	d1,d0
	bne.w	line_1609
	addq.l	#1,-$7e02(a6)
	move.l	#$1f9c3,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f96(a6),-(sp)
	jsr	(c_0da78-code).l
	lea	$c(sp),sp
	move.l	#$e6,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1609:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00e0		; sub.l	#$e0,d1
	seq	d1
	move.l	-$7e02(a6),d0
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
	beq.w	line_1610
	jsr	(line_1951-code).l
	move.l	#$e2,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1610:
	move.l	#$1f9c3,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f96(a6),-(sp)
	jsr	(c_0da78-code).l
	lea	$c(sp),sp
	addq.l	#1,-$7e02(a6)
	move.l	#$1fbcf,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7f92(a6),-(sp)
	jsr	(c_0da78-code).l
	lea	$c(sp),sp
line_1611:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$e4,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	jmp	(ENDCOMPI-code).l
line_1612:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7d1e(a6)
	rts
c_0da78:
	lea	$4(sp),a1
	lea	-$7d1e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1612(pc)
line_1613:
	jsr	(line_1951-code).l
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d92(a6)
	jsr	(line_2556-code).l
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1614:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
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
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1615:
	rts
line_1616:
	moveq	#79,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1621
line_1618:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1619
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1619:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1620
	addq.l	#1,-$7e02(a6)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1620:
	jsr	(line_1951-code).l
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_0ac54-code).l
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1621:
	moveq	#80,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1632
line_1623:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$008c		; sub.l	#$8c,d1
	seq	d1
	ext.w	d1
	ext.l	d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-$7dde(a6)
	move.l	-$7dde(a6),d0
	tst.l	d0
	beq.w	line_1624
	addq.l	#1,-$7e02(a6)
line_1624:
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de2(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1625:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1626:
	move.l	-$7dde(a6),d1
	move.l	-$7e02(a6),d2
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
	move.l	d0,-$7dde(a6)
	move.l	-$7dde(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1629
line_1627:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_1628:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1629:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1631:
	move.l	-$7dde(a6),d0
	dc.w	$d0bc,$0000,$00cf		; add.l	#$cf,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1632:
	moveq	#81,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1634
	move.l	#$37,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1634:
	moveq	#82,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1638
line_1635:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	line_1636
	addq.l	#1,-$7e02(a6)
	move.l	#$e9,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1636:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#26,d1
	sub.l	d1,d0
	bne.w	c_0de68
	addq.l	#1,-$7e02(a6)
	move.l	#$bc,-$7de2(a6)
	bra.w	line_1637
c_0de68:
	move.l	#$e8,-$7de2(a6)
line_1637:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1638:
	moveq	#85,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1681
line_1640:
	jsr	(line_1951-code).l
line_1641:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	line_1658
line_1642:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1643:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1644:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1645:
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#88,d1
	sub.l	d1,d0
	bne.w	line_1649
line_1646:
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
line_1647:
	move.l	#$1fbcc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$57,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1648:
	bra.w	line_1656
line_1649:
	move.l	#$1f9fc,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e272-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1650:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1653
line_1651:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1fbfc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1652:
	bra.w	line_1654
line_1653:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1654:
	move.l	#$e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1656:
	bra.w	line_1672
line_1658:
	move.l	#$1f9cc,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0e272-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1659:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1660:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1665
line_1661:
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1662:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1663:
	move.l	#$d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1664:
	bra.w	line_1672
line_1665:
	move.l	#$1f9fc,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e272-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1666:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1669
line_1667:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1fbfc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1668:
	bra.w	line_1670
line_1669:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1670:
	move.l	#$58,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1672:
	jmp	(ENDCOMPI-code).l
line_1675:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	rts
c_0e272:
	lea	$4(sp),a1
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1675(pc)
line_1676:
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
line_1677:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1678:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
line_1679:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1680:
	rts
line_1681:
	moveq	#86,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1689
line_1683:
	moveq	#0,d0
	move.l	d0,-$7dde(a6)
line_1684:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1685
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	moveq	#2,d0
	move.l	d0,-$7dde(a6)
line_1685:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1686
	addq.l	#1,-$7e02(a6)
line_1686:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1687
	jsr	(line_1951-code).l
	move.l	#$1f8c0,d1
	move.l	-$7dde(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7dde(a6)
line_1687:
	moveq	#3,d0
	cmp.l	-$7dde(a6),d0
	ble.w	line_1688
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7dde(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1688:
	move.l	#$ea,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1689:
	moveq	#96,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1691
	move.l	#$eb,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1691:
	moveq	#99,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	moveq	#102,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#103,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_1705
line_1692:
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
line_1693:
	addq.l	#1,-$7e02(a6)
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	addq.l	#1,-$7eb6(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1694
	jsr	(line_1951-code).l
line_1694:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	line_1693
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_1695:
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_0e61a
line_1696:
	movea.l	-$7bde(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1697:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_0e61a:
	cmp.l	a3,d0
	bge.w	line_1696
	movea.l	(sp)+,a3
line_1698:
	moveq	#99,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1699
	move.l	#$c2,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1699:
	moveq	#102,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1700
	move.l	#$c3,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1700:
	moveq	#103,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1701
	move.l	#$c4,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1701:
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_1702:
	movea.l	-$7bde(a6),a0
	move.l	(a0),-$7e02(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1703
	jsr	(line_1951-code).l
	move.l	-$7dda(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	jsr	(line_1974-code).l
line_1703:
	movea.l	-$7bde(a6),a2
	move.l	-$7eb6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e02(a6)
line_1704:
	jmp	(ENDCOMPI-code).l
line_1705:
	move.l	-$7de6(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#101,d1
	sub.l	d1,d0
	bne.w	line_1725
line_1707:
	addq.l	#1,-$7e02(a6)
	move.l	-$7e02(a6),-$7dee(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
line_1708:
	move.l	#$fcc0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_0e7e0-code).l
	addq.l	#8,sp
line_1709:
	move.l	#$fcc2,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_0e7e0-code).l
	addq.l	#8,sp
line_1710:
	move.l	#$fcc6,-(sp)
	move.l	-$7fae(a6),-(sp)
	jsr	(c_0e7e0-code).l
	addq.l	#8,sp
line_1711:
	move.l	#$fcce,-(sp)
	move.l	-$7faa(a6),-(sp)
	jsr	(c_0e7e0-code).l
	addq.l	#8,sp
line_1712:
	move.l	#$fcde,-(sp)
	move.l	-$7fa6(a6),-(sp)
	jsr	(c_0e7e0-code).l
	addq.l	#8,sp
line_1713:
	lea	-$7e02(a6),a1
	lea	-$7dee(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(line_1951-code).l
	move.l	-$7dee(a6),-$7e02(a6)
	move.l	#$1f8fe,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1714:
	moveq	#100,d0
	cmp.l	-$7de6(a6),d0
	bne.w	c_0e7c2
	move.l	#$ec,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_1715
c_0e7c2:
	move.l	#$ed,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1715:
	jmp	(ENDCOMPI-code).l
line_1716:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	rts
c_0e7e0:
	lea	$4(sp),a1
	lea	-$7d8a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1716(pc)
line_1717:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
line_1718:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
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
line_1719:
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1722
line_1720:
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
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_1721:
	bra.w	line_1723
line_1722:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d1
	ext.l	d1
	move.l	#$ff00000,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1723:
	rts
line_1725:
	moveq	#108,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1727
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$ee,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1727:
	moveq	#109,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1728
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$ef,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1728:
	moveq	#110,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#111,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1729
	move.l	#$2,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1729:
	moveq	#118,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1730
	move.l	#$108,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1730:
	cmpi.l	#$81,-$7de6(a6)
	seq	d1
	cmpi.l	#$82,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1736
line_1731:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1732:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1fcc0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1733:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0eab4
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1fcc4,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1734
c_0eab4:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1734:
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1fccc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1735:
	move.l	#$f0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1736:
	cmpi.l	#$91,-$7de6(a6)
	bne.w	line_1749
line_1738:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$ffff8240,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_1739:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1748
line_1740:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1744
line_1741:
	move.l	-$7dbe(a6),d0
	tst.l	d0
	beq.w	line_1742
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dbe(a6)
line_1742:
	jsr	(line_1951-code).l
	move.l	#$1fac0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1743:
	bra.w	line_1745
line_1744:
	addq.l	#2,-$7dbe(a6)
line_1745:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1747
	addq.l	#1,-$7e02(a6)
line_1747:
	bra.w	line_1739
line_1748:
	jmp	(ENDCOMPI-code).l
line_1749:
	cmpi.l	#$92,-$7de6(a6)
	bne.w	line_1751
	jmp	(LISTIN-code).l
line_1751:
	cmpi.l	#$93,-$7de6(a6)
	bne.w	line_1752
	moveq	#1,d0
	move.l	d0,-$7c9a(a6)
	jmp	(PRINTIN-code).l
line_1752:
	cmpi.l	#$94,-$7de6(a6)
	bne.w	line_1753
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,-$7e02(a6)
line_1753:
	cmpi.l	#$95,-$7de6(a6)
	bne.w	line_1754
	jsr	(line_1951-code).l
	jmp	(ENDCOMPI-code).l
line_1754:
	cmpi.l	#$96,-$7de6(a6)
	bne.w	line_1788
line_1755:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1756
	jsr	(line_1759-code).l
	move.l	#$f1,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1756:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0ecec
line_1757:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1759-code).l
	move.l	#$f2,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1758:
	bra.w	line_1756
c_0ecec:
	jmp	(ENDCOMPI-code).l
line_1759:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e02(a6)
line_1761:
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1762:
	rts
line_1763:
	move.l	(sp)+,-$7c96(a6)
	rts
c_0ed52:
	lea	$4(sp),a1
	lea	-$7c96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1763(pc)
line_1764:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1765:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1766:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1767:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1768:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8dc,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1769:
	moveq	#21,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1772
line_1770:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_1771:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_1772:
	move.l	-$7c96(a6),-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1774:
	rts
line_1775:
	move.l	(sp)+,-$7c96(a6)
	move.l	(sp)+,-$7cba(a6)
	rts
c_0eece:
	lea	$4(sp),a1
	lea	-$7cba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7c96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_1775(pc)
line_1776:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1777:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1778:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1779:
	move.l	-$7cba(a6),d0
	tst.l	d0
	beq.w	line_1780
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8ce,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1780:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	line_1785
line_1781:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1782:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1783:
	move.l	-$7c96(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1784:
	bra.w	line_1786
line_1785:
	move.l	-$7c96(a6),-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1786:
	rts
line_1788:
	cmpi.l	#$97,-$7de6(a6)
	bne.w	line_1790
	move.l	#$f3,-(sp)
	jsr	(c_0ed52-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1790:
	cmpi.l	#$98,-$7de6(a6)
	bne.w	line_1791
	move.l	#$f4,-(sp)
	jsr	(c_0ed52-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1791:
	cmpi.l	#$99,-$7de6(a6)
	bne.w	line_1792
	move.l	#$f5,-(sp)
	jsr	(c_0ed52-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1792:
	cmpi.l	#$9a,-$7de6(a6)
	bne.w	line_1793
	move.l	#$f6,-(sp)
	jsr	(c_0ed52-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1793:
	cmpi.l	#$9b,-$7de6(a6)
	bne.w	line_1794
	move.l	#$f8,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0eece-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1794:
	cmpi.l	#$9c,-$7de6(a6)
	bne.w	line_1795
	move.l	#$fa,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0eece-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1795:
	cmpi.l	#$9d,-$7de6(a6)
	bne.w	line_1796
	move.l	#$fc,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0eece-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1796:
	cmpi.l	#$9e,-$7de6(a6)
	bne.w	line_1797
	move.l	#$fe,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0eece-code).l
	addq.l	#8,sp
	jmp	(ENDCOMPI-code).l
line_1797:
	cmpi.l	#$9f,-$7de6(a6)
	bne.w	line_1798
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0f178
	move.l	#$10c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	c_0f186
c_0f178:
	move.l	#$f7,-(sp)
	jsr	(c_0ed52-code).l
	addq.l	#4,sp
c_0f186:
	jmp	(ENDCOMPI-code).l
line_1798:
	cmpi.l	#$a1,-$7de6(a6)
	bne.w	line_1815
line_1799:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1800:
	moveq	#88,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1801
	addq.l	#2,-$7e02(a6)
	move.l	#$100,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1801:
	cmpi.l	#$a3,-$7de6(a6)
	bne.w	line_1802
	addq.l	#2,-$7e02(a6)
	move.l	#$101,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1802:
	cmpi.l	#$a4,-$7de6(a6)
	bne.w	line_1803
	addq.l	#2,-$7e02(a6)
	move.l	#$102,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1803:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1804:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1805:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1806:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1807
	move.l	#$103,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1807:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1808:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1809
	addq.l	#1,-$7e02(a6)
line_1809:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0f32a
	jsr	(c_105e6-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),-$7fc2(a6)
	bra.w	line_1810
c_0f32a:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1810:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1811
	addq.l	#1,-$7e02(a6)
line_1811:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0f3b2
	jsr	(c_105e6-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dde(a6),-$7fc2(a6)
	bra.w	line_1812
c_0f3b2:
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1812:
	move.l	-$7faa(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1813:
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1814:
	move.l	#$104,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1815:
	cmpi.l	#$a2,-$7de6(a6)
	bne.w	line_1824
line_1817:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1818:
	moveq	#88,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_1819
	addq.l	#2,-$7e02(a6)
	move.l	#$105,-(sp)
	jsr	(c_0cd06-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1819:
	cmpi.l	#$a4,-$7de6(a6)
	bne.w	line_1820
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$106,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1820:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1821:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1822:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1823:
	move.l	#$107,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1824:
	cmpi.l	#$b7,-$7de6(a6)
	bne.w	line_1854
line_1826:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1827:
	movea.l	-$7bee(a6),a2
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
	blt.w	line_1840
line_1828:
	move.l	#$1f8c4,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1829:
	move.l	-$7e02(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de2(a6)
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
line_1830:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1835
line_1831:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1f1e0-code).l
	lea	$10(sp),sp
line_1832:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0f6de
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
	bra.w	line_1833
c_0f6de:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
line_1833:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1ea94-code).l
	lea	$10(sp),sp
line_1834:
	bra.w	line_1838
line_1835:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1d592-code).l
	lea	$1c(sp),sp
line_1836:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
line_1837:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7de2(a6),-(sp)
	jsr	(c_1dc96-code).l
	lea	$1c(sp),sp
line_1838:
	bra.w	line_1851
line_1840:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1843
line_1841:
	move.l	-$7eda(a6),-$7db6(a6)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7eb2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#6,d0
	move.l	d0,-$7e7e(a6)
line_1842:
	bra.w	line_1844
line_1843:
	move.l	#$1f8c4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f72(a6),-$7db6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
	moveq	#2,d0
	move.l	d0,-$7e7e(a6)
line_1844:
	addq.l	#2,-$7e02(a6)
	jsr	(line_1951-code).l
line_1846:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_1849
line_1847:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0f912
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
	bra.w	line_1848
c_0f912:
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
line_1848:
	bra.w	line_1851
line_1849:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1850:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	-$7e7e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
	move.l	-$7e7e(a6),-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
line_1851:
	jmp	(ENDCOMPI-code).l
line_1854:
	cmpi.l	#$115,-$7de6(a6)
	bne.w	line_1856
	jsr	(line_3378-code).l
	jmp	(ENDCOMPI-code).l
line_1856:
	cmpi.l	#$116,-$7de6(a6)
	bne.w	line_1861
line_1857:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0095		; sub.l	#$95,d0
	bne.w	line_1858
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fa22
	jsr	(line_1951-code).l
c_0fa22:
	jmp	(ENDCOMPI-code).l
line_1858:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1859:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fa96
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1860
c_0fa96:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1860:
	move.l	#$49,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1861:
	cmpi.l	#$117,-$7de6(a6)
	bne.w	line_1872
line_1863:
	subq.l	#1,-$7e02(a6)
line_1864:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
line_1866:
	move.l	#$1f8d3,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1868:
	move.l	#$109,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1869:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1864
line_1871:
	jmp	(ENDCOMPI-code).l
line_1872:
	cmpi.l	#$118,-$7de6(a6)
	bne.w	line_1880
line_1874:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1875
	jsr	(line_1951-code).l
line_1875:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1876
	addq.l	#1,-$7e02(a6)
line_1876:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1877
	jsr	(line_1951-code).l
line_1877:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1878
	addq.l	#1,-$7e02(a6)
line_1878:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1879
	jsr	(line_1951-code).l
line_1879:
	jmp	(ENDCOMPI-code).l
line_1880:
	cmpi.l	#$119,-$7de6(a6)
	seq	d1
	cmpi.l	#$11a,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1882
	jmp	(ENDCOMPI-code).l
line_1882:
	cmpi.l	#$11b,-$7de6(a6)
	bne.w	line_1888
line_1883:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1884:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	line_1885
	addq.l	#1,-$7e02(a6)
line_1885:
	move.l	-$7e02(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	-$7e02(a6),d0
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
	beq.w	c_0fcd6
	jsr	(line_1951-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1886
c_0fcd6:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1886:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fd3c
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	bra.w	line_1887
c_0fd3c:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1887:
	move.l	#$ce,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1888:
	cmpi.l	#$11c,-$7de6(a6)
	sge	d1
	cmpi.l	#$121,-$7de6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1890
	jsr	(line_1951-code).l
	jmp	(ENDCOMPI-code).l
line_1890:
	cmpi.l	#$121,-$7de6(a6)
	bne.w	line_1894
line_1891:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1892:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1893:
	move.l	#$d4,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1894:
	cmpi.l	#$122,-$7de6(a6)
	bne.w	line_1896
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$10a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1896:
	cmpi.l	#$123,-$7de6(a6)
	bne.w	line_1900
line_1897:
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1898:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1899:
	move.l	#$10b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1900:
	cmpi.l	#$124,-$7de6(a6)
	bne.w	line_1902
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$d3,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1902:
	cmpi.l	#$125,-$7de6(a6)
	bne.w	line_1903
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$10d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1903:
	cmpi.l	#$126,-$7de6(a6)
	bne.w	line_1904
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$10e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1904:
	cmpi.l	#$127,-$7de6(a6)
	bne.w	line_1905
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$10f,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1905:
	cmpi.l	#$128,-$7de6(a6)
	bne.w	line_1906
	move.l	#$2,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1906:
	cmpi.l	#$129,-$7de6(a6)
	bne.w	line_1911
line_1907:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	jsr	(c_105e6-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_1908:
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dde(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$110,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e02(a6)
line_1909:
	movea.l	-$7c02(a6),a2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_1910
	jsr	(line_1951-code).l
	move.l	-$7dda(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	jsr	(line_1974-code).l
	addq.l	#1,-$7e02(a6)
line_1910:
	jmp	(ENDCOMPI-code).l
line_1911:
	cmpi.l	#$12a,-$7de6(a6)
	seq	d1
	cmpi.l	#$12b,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1917
line_1913:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1914:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f9c0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_1915:
	move.l	#$c5,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	-$7dda(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
	jsr	(line_1974-code).l
	addq.l	#1,-$7e02(a6)
line_1916:
	jmp	(ENDCOMPI-code).l
line_1917:
	cmpi.l	#$12c,-$7de6(a6)
	bne.w	line_1919
	move.l	#$c0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1919:
	cmpi.l	#$12d,-$7de6(a6)
	bne.w	line_1920
	move.l	#$c1,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1920:
	cmpi.l	#$12e,-$7de6(a6)
	bne.w	line_1921
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00a1		; sub.l	#$a1,d0
	bne.w	c_1023e
	addq.l	#1,-$7e02(a6)
	move.l	#$111,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	c_1024c
c_1023e:
	move.l	#$112,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
c_1024c:
	jmp	(ENDCOMPI-code).l
line_1921:
	cmpi.l	#$12f,-$7de6(a6)
	bne.w	line_1922
	move.l	#$113,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1922:
	cmpi.l	#$130,-$7de6(a6)
	bne.w	line_1923
	move.l	#$114,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1923:
	cmpi.l	#$131,-$7de6(a6)
	bne.w	line_1924
	jsr	(line_1951-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$115,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1924:
	cmpi.l	#$132,-$7de6(a6)
	bne.w	line_1931
line_1925:
	subq.l	#1,-$7e02(a6)
line_1926:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	jsr	(line_1951-code).l
line_1928:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$116,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1929:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1926
line_1930:
	jmp	(ENDCOMPI-code).l
line_1931:
	cmpi.l	#$133,-$7de6(a6)
	bne.w	line_1936
line_1933:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	jsr	(line_1951-code).l
line_1934:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	line_1935
	move.l	#$117,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1935:
	addq.l	#1,-$7e02(a6)
	jsr	(line_1951-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$118,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1936:
	cmpi.l	#$134,-$7de6(a6)
	bne.w	line_1940
line_1938:
	jsr	(line_1951-code).l
	addq.l	#1,-$7e02(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	jsr	(line_1951-code).l
line_1939:
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$119,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jmp	(ENDCOMPI-code).l
line_1940:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'* Uncompiled statement $',$16
	jsr	$13e0(a5)
	move.l	-$7de6(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_104f2
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_104f2:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_1944:
	cmpi.l	#$438,-$7dfa(a6)
	bne.w	c_10522
	move.l	-$7dfe(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7da2(a6)
	bra.w	line_1945
c_10522:
	move.l	-$7dfa(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e8a(a6),d0
	move.l	d0,-$7da2(a6)
line_1945:
	subq.l	#1,-$7e02(a6)
c_10538:
	move.l	-$7da2(a6),d0
	cmp.l	-$7e02(a6),d0
	ble.w	c_10552
	addq.l	#1,-$7e02(a6)
	jsr	(line_428-code).l
	bra.w	c_10538
c_10552:
	move.l	-$7da2(a6),-$7e02(a6)

ENDCOMPI:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_1948
	move.l	-$7d3e(a6),d0
	tst.l	d0
	beq.w	line_1948
	move.l	#$7,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d3e(a6)
line_1948:
	move.l	-$7d0e(a6),d0
	tst.l	d0
	beq.w	line_1949
	move.l	-$7d12(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7d7a(a6),-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7d0e(a6)
line_1949:
	jsr	(line_428-code).l
line_1950:
	rts
line_1951:
	bra.w	c_105c8
c_105ba:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7de6(a6)
	rts
c_105c8:
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	pea	c_105ba(pc)
	moveq	#0,d0
	move.l	d0,-$7fc2(a6)
line_1952:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_1953
c_105e6:
	bra.w	c_105f8
c_105ea:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7de6(a6)
	rts
c_105f8:
	move.l	-$7de6(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	pea	c_105ea(pc)
	move.l	-$7fc2(a6),-$7dde(a6)
	move.l	-$7dda(a6),-$7de2(a6)
line_1953:
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
line_1954:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	movea.l	-$7c02(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_1955
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,'* Command-token in formula',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_1955:
	cmpi.l	#$f4,-$7de6(a6)
	seq	d1
	cmpi.l	#$f5,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_1957
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
line_1957:
	movea.l	-$7bf6(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	bne.w	line_1958
	cmpi.l	#$e5,-$7de6(a6)
	beq.w	line_1958
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
line_1958:
	movea.l	-$7bf6(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#2,d0
	bne.w	line_1959
	movea.l	-$7bea(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7bfe(a6),a2
	move.l	-$7de6(a6),d0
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
	bne.w	line_1959
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
line_1959:
	movea.l	-$7bfe(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	line_1963
line_1960:
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7e86(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_1961:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d96(a6)
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_1962
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_1962:
	bra.w	line_1965
line_1963:
	movea.l	-$7bfe(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d96(a6)
line_1964:
	movea.l	-$7bf6(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	ble.w	c_107c0
	movea.l	-$7bf6(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-$7dda(a6)
	bra.w	line_1965
c_107c0:
	movea.l	-$7bf6(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	c_10828
	moveq	#1,d0
	move.l	d0,-$7dda(a6)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d96(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1081c
c_107f2:
	movea.l	-$7bea(a6),a2
	move.l	-$7d9a(a6),d0
	sub.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_10812
	moveq	#0,d0
	move.l	d0,-$7dda(a6)
c_10812:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1081c:
	cmp.l	a3,d0
	ble.w	c_107f2
	movea.l	(sp)+,a3
	bra.w	line_1965
c_10828:
	movea.l	-$7bea(a6),a2
	move.l	-$7d9a(a6),d0
	sub.l	-$7d96(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dda(a6)
	tst.l	-$7dda(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d96(a6),d0
	subq.l	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_1965
	move.l	-$7dda(a6),d1
	movea.l	-$7bea(a6),a2
	move.l	-$7d9a(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_10872
	move.l	d1,d0
c_10872:
	move.l	d0,-$7dda(a6)
line_1965:
	move.l	-$7d9a(a6),d0
	sub.l	-$7d96(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d9a(a6)
line_1967:
	movea.l	-$7bee(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e02(a6),(a2)
	movea.l	-$7bf2(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7d9a(a6),(a2)
	movea.l	-$7bea(a6),a2
	move.l	-$7d9a(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dda(a6),(a2)
	movea.l	-$7be6(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dda(a6),(a2)
	movea.l	-$7be2(a6),a2
	move.l	-$7fc2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7d96(a6),(a2)
	addq.l	#1,-$7fc2(a6)
line_1968:
	movea.l	-$7bfa(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e02(a6)
line_1969:
	cmpi.l	#$e5,-$7de6(a6)
	bne.w	line_1970
	move.l	-$7e02(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,-$7e02(a6)
line_1970:
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
line_1971:
	movea.l	-$7c02(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_1955
line_1972:
	moveq	#1,d0
	cmp.l	-$7d9a(a6),d0
	beq.w	line_1973
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,'* Formula stack incorrect'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_1973:
	rts
line_1974:
	move.l	-$7fc2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d92(a6)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_1976:
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e7e(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	cmpi.l	#$ff,-$7e7e(a6)
	bne.w	line_1977
	moveq	#-1,d0
	move.l	d0,-$7e7e(a6)
line_1977:
	movea.l	-$7be2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_1984
line_1978:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1979
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1979:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1980
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1980:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1981
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1981:
	tst.l	-$7e7e(a6)
	bne.w	line_1982
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1982:
	tst.l	-$7e7e(a6)
	bge.w	line_1983
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1983:
	bra.w	line_1994
line_1984:
	move.l	#$1f8c1,d0
	moveq	#3,d2
	moveq	#2,d1
	cmp.l	-$7e7e(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d2,d1
	or.l	d0,d1
	moveq	#16,d2
	tst.l	-$7e7e(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7eb2(a6)
	addq.l	#4,sp
line_1985:
	moveq	#5,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1986
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	jsr	(c_1c1d4-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	jsr	(c_1c2b2-code).l
	lea	$10(sp),sp
line_1986:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1988
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1988:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1989
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1989:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1990
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1990:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_1991
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1991:
	tst.l	-$7e7e(a6)
	bne.w	line_1992
	jsr	(line_3739-code).l
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_1992:
	tst.l	-$7e7e(a6)
	bge.w	line_1994
	move.l	-$7f92(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_1994:
	rts
line_1996:
	move.l	(sp)+,-$7d86(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7d8e(a6)
	move.l	(sp)+,-$7d92(a6)
	rts
c_10daa:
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
	pea	line_1996(pc)
	bra.w	c_10dec
c_10dd6:
	move.l	(sp)+,-$7d1a(a6)
	move.l	(sp)+,-$7d1e(a6)
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7de6(a6)
	rts
c_10dec:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7de6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7d1a(a6),-(sp)
	pea	c_10dd6(pc)
line_2001:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2003
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*1 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2003:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2006
line_2004:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	addq.l	#1,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2005
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*2 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2005:
	tst.l	-$7d8e(a6)
	bne.w	line_2006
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
	beq.w	line_2006
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,'*3 Target register occupied'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2006:
	cmpi.l	#$e0,-$7de6(a6)
	seq	d1
	cmpi.l	#$e6,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2009
line_2008:
	movea.l	-$7bee(a6),a2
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
line_2009:
	cmpi.l	#$e1,-$7de6(a6)
	seq	d1
	cmpi.l	#$e7,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2012
line_2011:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2012:
	cmpi.l	#$e2,-$7de6(a6)
	seq	d1
	cmpi.l	#$e8,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2017
line_2014:
	movea.l	-$7bee(a6),a2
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
	ble.w	line_2016
	move.l	-$7d82(a6),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	jmp	(CONSTANT_2-code).l
line_2016:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2017:
	cmpi.l	#$e3,-$7de6(a6)
	bne.w	line_2021
line_2019:
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_11152
c_1111c:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_11152:
	cmp.l	a3,d0
	ble.w	c_1111c
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2020:
	jmp	(CONSTANT_2-code).l
line_2021:
	cmpi.l	#$e4,-$7de6(a6)
	bne.w	line_2030
line_2023:
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_11208
c_111d2:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_11208:
	cmp.l	a3,d0
	ble.w	c_111d2
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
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
	bge.w	line_2025
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d82(a6)
	jmp	(CONSTANT-code).l
line_2025:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_2026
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
line_2026:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_112a6
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_112a6
	clr.w	d1
c_112a6:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2027:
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
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2028:
	tst.l	-$7d8e(a6)
	bne.w	line_2029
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
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_1134c
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_1134c:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2029:
	rts
line_2030:
	cmpi.l	#$e5,-$7de6(a6)
	bne.w	line_2049
line_2032:
	movea.l	-$7bee(a6),a2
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
	beq.w	line_2046
line_2033:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2034:
	move.l	#$19,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2035:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7dce(a6)
line_2036:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_2041
line_2037:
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
	bra.w	c_1142e
line_2038:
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_2039:
	move.l	-$7fda(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7fda(a6)
c_1142e:
	cmp.l	a3,d0
	ble.w	line_2038
	movea.l	(sp)+,a3
line_2040:
	bra.w	line_2042
line_2041:
	move.l	-$7dce(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	-$7e12(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e12(a6)
line_2042:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2044:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2045:
	bra.w	line_2047
line_2046:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2047:
	rts
line_2049:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7d8e(a6),d0
	beq.w	line_2060
line_2051:
	moveq	#3,d1
	moveq	#16,d2
	movea.l	-$7be6(a6),a2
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
line_2052:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2053:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2054:
	move.l	-$7d8e(a6),-(sp)
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	jsr	(c_1fd6e-code).l
	addq.l	#8,sp
line_2055:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2056:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2057
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2057:
	tst.l	-$7d8e(a6)
	bne.w	line_2058
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2058:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2059:
	rts
line_2060:
	cmpi.l	#$f4,-$7de6(a6)
	seq	d1
	cmpi.l	#$f5,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2076
line_2062:
	move.l	-$7d86(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2063:
	moveq	#0,d0
	move.l	d0,-$7d1e(a6)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2064:
	moveq	#0,d0
	move.l	d0,-$7de6(a6)
c_1169e:
	movea.l	-$7bce(a6),a2
	move.l	-$7de6(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	line_2065
	addq.l	#1,-$7de6(a6)
	bra.w	c_1169e
line_2065:
	movea.l	-$7be2(a6),a2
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
	bra.w	c_117e0
line_2066:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_116ec:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fda(a6),d0
	cmp.l	d1,d0
	bge.w	line_2067
	subq.l	#1,-$7d7e(a6)
	bra.w	c_116ec
line_2067:
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
line_2068:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2069:
	movea.l	-$7bca(a6),a2
	move.l	-$7de6(a6),d0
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
line_2070:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1e720-code).l
	lea	$10(sp),sp
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1fc9c-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_117cc
	move.l	d1,d0
c_117cc:
	add.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
line_2071:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_117e0:
	cmp.l	a3,d0
	bge.w	line_2066
	movea.l	(sp)+,a3
line_2072:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2073:
	move.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a722-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7eda(a6),-(sp)
	jsr	(c_1bf26-code).l
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2074:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7d0e(a6)
line_2075:
	rts
line_2076:
	cmpi.l	#$ef,-$7de6(a6)
	blt.w	line_2117
line_2078:
	cmpi.l	#$f4,-$7de6(a6)
	bge.w	line_2097
line_2079:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2080:
	cmpi.l	#$f3,-$7de6(a6)
	bne.w	line_2081
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2081:
	cmpi.l	#$f2,-$7de6(a6)
	bne.w	line_2082
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2082:
	cmpi.l	#$f1,-$7de6(a6)
	bne.w	line_2083
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2083:
	cmpi.l	#$f0,-$7de6(a6)
	bne.w	line_2090
line_2084:
	move.l	-$7f9a(a6),-$7d1e(a6)
c_119b8:
	move.l	-$7d86(a6),d0
	move.l	-$7d1e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2085
	addq.l	#1,-$7d1e(a6)
	bra.w	c_119b8
line_2085:
	move.l	-$7f8e(a6),d0
	cmp.l	-$7d1e(a6),d0
	ble.w	line_2089
line_2086:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7d1e(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f5a(a6),d0
	move.l	d0,-$7d1e(a6)
line_2087:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2088:
	bra.w	line_2090
line_2089:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2090:
	cmpi.l	#$ef,-$7de6(a6)
	bne.w	line_2095
line_2093:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
	move.l	-$7f96(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_2094:
	move.l	#$39,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2095:
	bra.w	line_2115
line_2097:
	cmpi.l	#$f9,-$7de6(a6)
	bne.w	line_2103
line_2098:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2099:
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2100:
	move.l	-$7f96(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_2101:
	move.l	#$39,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2102:
	rts
line_2103:
	move.l	-$7f9a(a6),-$7d1e(a6)
c_11bf0:
	move.l	-$7d86(a6),d0
	move.l	-$7d1e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2105
	addq.l	#1,-$7d1e(a6)
	bra.w	c_11bf0
line_2105:
	move.l	-$7f92(a6),d0
	cmp.l	-$7d1e(a6),d0
	bge.w	c_11c42
	move.l	-$7f9a(a6),-$7d1e(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
c_11c42:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_2106:
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d92(a6),-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2107:
	cmpi.l	#$ff,-$7de6(a6)
	bne.w	line_2108
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1c390-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cfbe-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2108:
	cmpi.l	#$fe,-$7de6(a6)
	bne.w	line_2109
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2109:
	cmpi.l	#$fd,-$7de6(a6)
	bne.w	line_2110
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2110:
	cmpi.l	#$fc,-$7de6(a6)
	bne.w	line_2111
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2111:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2112
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7d1e(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f5a(a6),d0
	move.l	d0,-$7d1e(a6)
line_2112:
	cmpi.l	#$fb,-$7de6(a6)
	bne.w	line_2113
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2113:
	cmpi.l	#$fa,-$7de6(a6)
	bne.w	line_2114
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2114:
	move.l	-$7d1a(a6),d0
	cmp.l	-$7d86(a6),d0
	beq.w	line_2115
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2115:
	rts
line_2117:
	cmpi.l	#$cb,-$7de6(a6)
	sge	d1
	cmpi.l	#$d0,-$7de6(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2258
line_2119:
	jsr	(line_2556-code).l
line_2120:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7be6(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_11f0a
	move.l	d1,d0
c_11f0a:
	move.l	d0,-$7d8e(a6)
line_2121:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2241
line_2122:
	moveq	#0,d0
	move.l	d0,-$7d1a(a6)
line_2123:
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dce(a6)
line_2124:
	cmpi.l	#$f2,-$7fda(a6)
	bne.w	line_2151
line_2125:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2129
line_2126:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2127:
	jsr	(line_2556-code).l
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2128:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2129:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2134
line_2131:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2132:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d7e(a6)
	movea.l	-$7bda(a6),a2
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
line_2133:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2134:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2146
line_2136:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2137:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2138
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7de6(a6)
line_2138:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2139
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7de6(a6)
line_2139:
	tst.l	-$7fda(a6)
	bne.w	line_2140
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2140:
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
	beq.w	line_2143
line_2141:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2142:
	bra.w	line_2144
line_2143:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2144:
	jmp	(CMPOK-code).l
line_2146:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2148:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2149:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2150:
	jmp	(CMPOK-code).l
line_2151:
	cmpi.l	#$f3,-$7fda(a6)
	bne.w	line_2176
line_2153:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2157
line_2154:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2155:
	jsr	(line_2556-code).l
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2156:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2157:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2163
line_2159:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2160:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2161:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d7e(a6)
	movea.l	-$7bda(a6),a2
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
line_2162:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2163:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2176
line_2165:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	movea.l	-$7bda(a6),a2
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
line_2166:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2167
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7de6(a6)
line_2167:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2168
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7de6(a6)
line_2168:
	tst.l	-$7fda(a6)
	bne.w	line_2169
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2169:
	cmpi.l	#$ffff8000,-$7fda(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fda(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2170
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_1259e
	bpl.s	c_1259c
	moveq	#-1,d0
	bra.s	c_1259e
c_1259c:
	moveq	#1,d0
c_1259e:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2170:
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
	beq.w	line_2173
line_2171:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2172:
	bra.w	line_2174
line_2173:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2174:
	jmp	(CMPOK-code).l
line_2176:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2216
line_2179:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2180:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2181
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7de6(a6)
line_2181:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2182
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7de6(a6)
line_2182:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2191
line_2183:
	jsr	(line_2556-code).l
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2184:
	tst.l	-$7fda(a6)
	bne.w	line_2185
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2185:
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
	beq.w	line_2188
line_2186:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2187:
	bra.w	line_2189
line_2188:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2189:
	jmp	(CMPOK-code).l
line_2191:
	cmpi.l	#$f3,-$7dce(a6)
	bne.w	line_2202
line_2193:
	cmpi.l	#$ffff8000,-$7fda(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fda(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2194
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_12842
	bpl.s	c_12840
	moveq	#-1,d0
	bra.s	c_12842
c_12840:
	moveq	#1,d0
c_12842:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2194:
	jsr	(line_2556-code).l
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2195:
	tst.l	-$7fda(a6)
	bne.w	line_2196
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2196:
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
	beq.w	line_2199
line_2197:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2198:
	bra.w	line_2200
line_2199:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2200:
	jmp	(CMPOK-code).l
line_2202:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2206
line_2204:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	sub.l	-$7fda(a6),d0
	tst.l	d0
	beq.s	c_129b8
	bpl.s	c_129b6
	moveq	#-1,d0
	bra.s	c_129b8
c_129b6:
	moveq	#1,d0
c_129b8:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2205:
	jmp	(CMPOK-code).l
line_2206:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2208:
	move.l	-$7fba(a6),-$7d1e(a6)
c_12a00:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d1e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2209
	addq.l	#1,-$7d1e(a6)
	bra.w	c_12a00
line_2209:
	tst.l	-$7fda(a6)
	bne.w	line_2210
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2210:
	move.l	-$7fa2(a6),d1
	cmp.l	-$7d1e(a6),d1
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
	beq.w	line_2213
line_2211:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2212:
	bra.w	line_2214
line_2213:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
line_2214:
	jmp	(CMPOK-code).l
line_2216:
	cmpi.l	#$f2,-$7dce(a6)
	bne.w	line_2221
line_2218:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2219:
	jsr	(line_2556-code).l
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2220:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2221:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2234
line_2223:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2224:
	moveq	#1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2225
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$d0,-$7de6(a6)
line_2225:
	moveq	#-1,d1
	cmp.l	-$7fda(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7de6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2226
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	#$cf,-$7de6(a6)
line_2226:
	tst.l	-$7fda(a6)
	bne.w	line_2227
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	jmp	(CMPOK-code).l
line_2227:
	move.l	-$7fba(a6),-$7d1e(a6)
c_12ca4:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d1e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2228
	addq.l	#1,-$7d1e(a6)
	bra.w	c_12ca4
line_2228:
	move.l	-$7fa2(a6),d1
	cmp.l	-$7d1e(a6),d1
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
	beq.w	line_2231
line_2229:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2230:
	bra.w	line_2232
line_2231:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2232:
	jmp	(CMPOK-code).l
line_2234:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2236:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
c_12daa:
	move.l	-$7dce(a6),d0
	move.l	-$7fda(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12dc8
	addq.l	#1,-$7fda(a6)
	bra.w	c_12daa
c_12dc8:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2237
	move.l	-$7d8a(a6),-$7fda(a6)
line_2237:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2238:
	move.l	-$7d8a(a6),d0
	cmp.l	-$7fda(a6),d0
	bne.w	c_12e32
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7eca(a6),-$7fda(a6)
	move.l	-$7d86(a6),-$7dce(a6)
	bra.w	line_2239
c_12e32:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2239:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
line_2240:
	bra.w	CMPOK
line_2241:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_12ea4
	moveq	#15,d0
	move.l	d0,-$7d1a(a6)
	bra.w	line_2242
c_12ea4:
	moveq	#63,d0
	move.l	d0,-$7d1a(a6)
line_2242:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2243:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2244:
	move.l	-$7d86(a6),d0
	move.l	-$7d1a(a6),d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7d1a(a6),d2
	moveq	#44,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2245:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	tst.l	-$7d8e(a6)
	bge.w	c_12f38
	move.l	#$4e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	CMPOK
c_12f38:
	moveq	#52,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp

CMPOK:
	cmpi.l	#$cb,-$7de6(a6)
	sne	d1
	cmpi.l	#$ce,-$7de6(a6)
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2249
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2249
	cmpi.l	#$cc,-$7de6(a6)
	seq	d1
	cmpi.l	#$cf,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12f9a
	addq.l	#1,-$7de6(a6)
	bra.w	line_2249
c_12f9a:
	subq.l	#1,-$7de6(a6)
line_2249:
	cmpi.l	#$cb,-$7de6(a6)
	bne.w	line_2250
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1d026-code).l
	addq.l	#8,sp
line_2250:
	cmpi.l	#$cc,-$7de6(a6)
	bne.w	line_2251
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1d1c6-code).l
	addq.l	#8,sp
line_2251:
	cmpi.l	#$cd,-$7de6(a6)
	bne.w	line_2252
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1d15e-code).l
	addq.l	#8,sp
line_2252:
	cmpi.l	#$ce,-$7de6(a6)
	bne.w	line_2253
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cfbe-code).l
	addq.l	#8,sp
line_2253:
	cmpi.l	#$cf,-$7de6(a6)
	bne.w	line_2254
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1d22e-code).l
	addq.l	#8,sp
line_2254:
	cmpi.l	#$d0,-$7de6(a6)
	bne.w	line_2255
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1d0f6-code).l
	addq.l	#8,sp
line_2255:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2256:
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2257:
	rts
line_2258:
	cmpi.l	#$c0,-$7de6(a6)
	bne.w	line_2260
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aa5a-code).l
	lea	$c(sp),sp
	rts
line_2260:
	cmpi.l	#$c1,-$7de6(a6)
	bne.w	line_2265
line_2261:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2262:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2263
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
	rts
line_2263:
	move.l	-$7d5e(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	line_2264
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
line_2264:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	moveq	#15,d1
	move.l	-$7d5e(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1c46e-code).l
	lea	$10(sp),sp
	rts
line_2265:
	cmpi.l	#$c2,-$7de6(a6)
	bne.w	line_2295
line_2267:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2289
line_2268:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2269:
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
	beq.w	line_2289
line_2270:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2271
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	c_13268
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	c_1328e
c_13268:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
c_1328e:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$80000000,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	tst.l	-$7d8e(a6)
	bne.w	c_132e2
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsl.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
c_132e2:
	rts
line_2271:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2272
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2272:
	tst.l	-$7d8e(a6)
	bne.w	c_13340
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	moveq	#19,d0
	move.l	d0,-$7dce(a6)
	moveq	#44,d0
	move.l	d0,-$7d1e(a6)
	bra.w	line_2273
c_13340:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d0
	move.l	d0,-$7dce(a6)
	moveq	#12,d0
	move.l	d0,-$7d1e(a6)
line_2273:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2274:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2275:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18f06-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_2276:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#4,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_2279
line_2277:
	move.l	-$7d8a(a6),-$7d1e(a6)
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2558-code).l
	move.l	-$7d1e(a6),-$7d8a(a6)
line_2278:
	bra.w	line_2285
line_2279:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_2280:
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
	bra.w	c_13472
line_2281:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_2282:
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2283:
	move.l	-$7dce(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dce(a6)
c_13472:
	cmp.l	a3,d0
	ble.w	line_2281
	movea.l	(sp)+,a3
line_2284:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_2285:
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
line_2287:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2288:
	rts
line_2289:
	tst.l	-$7d8e(a6)
	bne.w	c_134e4
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	moveq	#19,d0
	move.l	d0,-$7dce(a6)
	moveq	#44,d0
	move.l	d0,-$7d1e(a6)
	bra.w	line_2292
c_134e4:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d0
	move.l	d0,-$7dce(a6)
	moveq	#12,d0
	move.l	d0,-$7d1e(a6)
line_2292:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2293:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2294:
	moveq	#80,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2295:
	cmpi.l	#$c3,-$7de6(a6)
	bne.w	line_2297
	jsr	(line_2474-code).l
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1afc8-code).l
	lea	$14(sp),sp
	jsr	(line_2488-code).l
	rts
line_2297:
	cmpi.l	#$c4,-$7de6(a6)
	bne.w	line_2298
	jsr	(line_2474-code).l
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1ae42-code).l
	lea	$14(sp),sp
	jsr	(line_2488-code).l
	rts
line_2298:
	cmpi.l	#$c5,-$7de6(a6)
	bne.w	line_2400
line_2299:
	tst.l	-$7d8e(a6)
	bge.w	line_2305
line_2300:
	move.l	-$7d86(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2301:
	jsr	(line_2556-code).l
line_2302:
	move.l	-$7d86(a6),d1
	moveq	#0,d0
	subq.w	#8,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2303:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2304:
	move.l	#$31,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#7,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2488-code).l
	rts
line_2305:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2390
line_2307:
	jsr	(line_2556-code).l
line_2308:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2316
line_2309:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2313
line_2310:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	tst.l	d1
	smi	-(sp)
	bpl.s	c_13716
	neg.l	d1
c_13716:
	tst.l	d0
	bpl.s	c_1371e
	not.w	(sp)
	neg.l	d0
c_1371e:
	cmp.l	d1,d0
	bcc.s	c_13724
	exg	d0,d1
c_13724:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_13738
	neg.l	d0
c_13738:
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2311:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2312:
	bra.w	line_2316
line_2313:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fda(a6)
	bne.w	line_2314
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2314:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2315:
	jmp	(INMULI-code).l
line_2316:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2380
line_2319:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fda(a6)
	bne.w	line_2320
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2320:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp

INMULI:
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_13858
	neg.l	d0
c_13858:
	move.l	d0,-$7d7e(a6)
line_2322:
	cmpi.l	#$10000,-$7d7e(a6)
	bne.w	line_2323
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
	jmp	(ENDMULI-code).l
line_2323:
	cmpi.l	#$10000,-$7d7e(a6)
	bge.w	line_2375
line_2324:
	moveq	#1,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2325
	jmp	(ENDMULI-code).l
line_2325:
	moveq	#2,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2326
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2326:
	moveq	#3,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2327
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'1+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2327:
	moveq	#4,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2328
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2328:
	moveq	#5,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2329
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'2+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2329:
	moveq	#6,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2330
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2330:
	moveq	#7,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2331
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2331:
	moveq	#8,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2332
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2332:
	moveq	#9,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2333
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2333:
	moveq	#10,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2334
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2334:
	moveq	#12,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2335
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2335:
	moveq	#15,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2336
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'4-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2336:
	moveq	#16,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2337
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2337:
	moveq	#20,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2338
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2338:
	moveq	#24,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2339
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2339:
	moveq	#25,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2340
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'1+3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2340:
	moveq	#30,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2341
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'4-1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2341:
	moveq	#31,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2342
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'5-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2342:
	moveq	#32,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2343
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'5'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2343:
	moveq	#40,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2344
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2344:
	moveq	#50,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2345
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2345:
	moveq	#64,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2346
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'6'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2346:
	moveq	#80,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2347
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2347:
	moveq	#100,d0
	cmp.l	-$7d7e(a6),d0
	bne.w	line_2348
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e22-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2348:
	cmpi.l	#$80,-$7d7e(a6)
	bne.w	line_2349
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'7'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2349:
	cmpi.l	#$100,-$7d7e(a6)
	bne.w	line_2350
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'8'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2350:
	cmpi.l	#$200,-$7d7e(a6)
	bne.w	line_2351
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'81',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2351:
	cmpi.l	#$400,-$7d7e(a6)
	bne.w	line_2352
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'82',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2352:
	cmpi.l	#$800,-$7d7e(a6)
	bne.w	line_2353
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'83',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2353:
	cmpi.l	#$1000,-$7d7e(a6)
	bne.w	line_2354
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'84',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2354:
	cmpi.l	#$2000,-$7d7e(a6)
	bne.w	line_2355
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'85',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2355:
	cmpi.l	#$3574,-$7d7e(a6)
	bne.w	line_2356
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'86',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2356:
	cmpi.l	#$8000,-$7d7e(a6)
	bne.w	line_2357
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'87',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_13e92-code).l
	addq.l	#6,sp
	jmp	(ENDMULI-code).l
line_2357:
	jsr	(line_2392-code).l
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2359:
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_13d78
	neg.l	d0
c_13d78:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_2360:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7fda(a6),d0
	tst.l	d0
	bpl.s	c_13dba
	neg.l	d0
c_13dba:
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	jsr	(line_2397-code).l

ENDMULI:
	tst.l	-$7fda(a6)
	bge.w	line_2363
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2363:
	rts
line_2364:
	lea	-$7c22(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_13e22:
	lea	$4(sp),a1
	lea	-$7c28(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	line_2364(pc)
	move.l	$6c(a5),$68(a5)
	jsr	(line_2392-code).l
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	jsr	(line_2366-code).l
	jsr	(line_2397-code).l
	rts
line_2365:
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2366
c_13e84:
	lea	-$7c22(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_13e92:
	lea	$4(sp),a1
	lea	-$7c28(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_13e84(pc)
	move.l	$6c(a5),$68(a5)
	bra.w	line_2366
line_2366:
	moveq	#1,d0
	move.l	d0,-$7d7e(a6)
	moveq	#0,d0
	move.w	-$7c24(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d7e(a6),d0
	bra.w	c_14036
line_2367:
	move.l	$6c(a5),$68(a5)
	lea	-$7c28(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7d7e(a6),d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_13ef2
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_13ef2
	clr.w	d1
c_13ef2:
	moveq	#1,d2
	cmp.w	d1,d2
	bcc.s	c_13efa
	move.w	d2,d1
c_13efa:
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_2368:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'+'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2369
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2369:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2370
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2370:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	line_2371
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2371:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$154c(a5)			; VAL
	move.l	d4,d5
	move.w	d1,d3
	move.l	d0,d2
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bge.w	line_2372
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$154c(a5)			; VAL
	jsr	$1394(a5)			; double to long
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1afc8-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
line_2372:
	move.l	$6c(a5),$68(a5)
	move.l	-$7d7e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_14036:
	cmp.l	a3,d0
	ble.w	line_2367
	movea.l	(sp)+,a3
line_2373:
	rts
line_2374:
	bra.w	line_2380
line_2375:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d08e-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2376:
	jsr	(line_2392-code).l
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d7e(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_2377:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
line_2378:
	jsr	(line_2397-code).l
	tst.l	-$7fda(a6)
	ble.w	c_1416c
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	bra.w	c_1417a
c_1416c:
	move.l	#$2,-(sp)
	jsr	(c_1ce66-code).l
	addq.l	#4,sp
c_1417a:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2379:
	rts
line_2380:
	jsr	(line_2392-code).l
	move.l	-$7d1e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_141a4:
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
	beq.w	c_141d2
	addq.l	#1,-$7fda(a6)
	bra.w	c_141a4
c_141d2:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2383
	move.l	-$7eca(a6),-$7fda(a6)
line_2383:
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d1a(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2384:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d08e-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2385:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1aa5a-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2386:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	jsr	(c_1b142-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2387:
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2388:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2389:
	jsr	(line_2397-code).l
	rts
line_2390:
	jsr	(line_2474-code).l
	moveq	#42,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2488-code).l
	rts
line_2392:
	move.l	-$7fba(a6),-$7d1e(a6)
c_1441e:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d1e(a6),d0
	cmp.l	-$7d8a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2394
	addq.l	#1,-$7d1e(a6)
	bra.w	c_1441e
line_2394:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2395
	move.l	-$7d8a(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7d1e(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2395:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_2396:
	rts
line_2397:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2399
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2399:
	rts
line_2400:
	cmpi.l	#$c6,-$7de6(a6)
	bne.w	line_2402
	jsr	(line_2474-code).l
	moveq	#36,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2488-code).l
	rts
line_2402:
	cmpi.l	#$c7,-$7de6(a6)
	bne.w	line_2412
line_2403:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2404
	jsr	(line_2474-code).l
	moveq	#36,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2488-code).l
	moveq	#44,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	rts
line_2404:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2405:
	jsr	(line_2556-code).l
line_2406:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2407:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2408:
	move.l	-$7d86(a6),d1
	moveq	#4,d0
	and.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7fda(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
line_2409:
	moveq	#1,d1
	move.l	-$7fda(a6),d0
	lsr.l	d1,d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	d0,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1b34c-code).l
	lea	$c(sp),sp
	moveq	#1,d1
	move.l	-$7fda(a6),d0
	lsr.l	d1,d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	jsr	(c_1ce0e-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2410
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2410:
	move.l	#$8,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	-$7fda(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
	move.l	#$2d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2411:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2412:
	cmpi.l	#$c8,-$7de6(a6)
	bne.w	line_2421
line_2414:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2415
	jsr	(line_2474-code).l
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2415
	moveq	#47,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2488-code).l
	rts
line_2415:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2416:
	jsr	(line_2556-code).l
line_2417:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2418:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2419:
	move.l	#$30,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2420:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2421:
	cmpi.l	#$c9,-$7de6(a6)
	bne.w	line_2452
line_2423:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2443
line_2424:
	jsr	(line_2556-code).l
line_2425:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2434
line_2426:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2430
line_2427:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	add.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2428:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2429:
	bra.w	line_2432
line_2430:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2431:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2432:
	bra.w	line_2443
line_2434:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2438
line_2435:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2436:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2437:
	bra.w	line_2443
line_2438:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_19216-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2441
line_2439:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_19262-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2440:
	bra.w	line_2443
line_2441:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19216-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2443
line_2442:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19262-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2443:
	jsr	(line_2474-code).l
line_2449:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2450
	moveq	#20,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2450:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2451
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2451:
	jsr	(line_2488-code).l
	rts
line_2452:
	cmpi.l	#$ca,-$7de6(a6)
	bne.w	line_2492
line_2454:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2467
line_2455:
	jsr	(line_2556-code).l
line_2456:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2465
line_2457:
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2461
line_2458:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7d7e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2459:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2460:
	bra.w	line_2463
line_2461:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2462:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_2463:
	bra.w	line_2467
line_2465:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19216-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2467
line_2466:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_19262-code).l
	addq.l	#4,sp
	move.l	d0,-$7dce(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_2467:
	jsr	(line_2474-code).l
line_2471:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2472
	moveq	#34,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2472:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2473
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2473:
	jsr	(line_2488-code).l
	rts
line_2474:
	jsr	(line_2556-code).l
line_2476:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2482
line_2477:
	tst.l	-$7d8e(a6)
	bne.w	c_14cea
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2478
c_14cea:
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
line_2478:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2479:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2480:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2481:
	bra.w	line_2486
line_2482:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
line_2483:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
c_14d7a:
	move.l	-$7dce(a6),d0
	move.l	-$7fda(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14d98
	addq.l	#1,-$7fda(a6)
	bra.w	c_14d7a
c_14d98:
	moveq	#7,d0
	cmp.l	-$7fda(a6),d0
	bge.w	line_2484
	move.l	-$7d8a(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7fda(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2484:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7dce(a6),-$7d7e(a6)
line_2485:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),-$7dce(a6)
	move.l	-$7fda(a6),d1
	moveq	#1,d0
	lsl.l	d1,d0
	move.l	d0,-$7fda(a6)
line_2486:
	rts
line_2488:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2490
	jsr	(line_2558-code).l
line_2490:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2491:
	rts
line_2492:
	cmpi.l	#$d1,-$7de6(a6)
	sge	d1
	cmpi.l	#$d7,-$7de6(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2509
line_2494:
	jsr	(line_2556-code).l
line_2495:
	movea.l	-$7bee(a6),a2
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
	beq.w	c_14f28
line_2496:
	movea.l	-$7bee(a6),a2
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
	beq.w	c_14f18
	moveq	#4,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ec2(a6),-$7dce(a6)
	bra.w	line_2497
c_14f18:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ebe(a6),-$7dce(a6)
line_2497:
	bra.w	line_2498
c_14f28:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7ebe(a6),-$7dce(a6)
line_2498:
	moveq	#0,d0
	move.l	d0,-$7d1e(a6)
c_14f3a:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d1e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_14f68
	addq.l	#1,-$7d1e(a6)
	bra.w	c_14f3a
c_14f68:
	moveq	#7,d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2499
	move.l	-$7d8a(a6),-$7d1e(a6)
line_2499:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),d0
	sub.l	d0,-$7e12(a6)
line_2500:
	move.l	-$7d8a(a6),d0
	cmp.l	-$7d1e(a6),d0
	bne.w	c_14fda
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7eca(a6),-$7d1e(a6)
	move.l	-$7d86(a6),-$7d1a(a6)
	bra.w	line_2501
c_14fda:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_2501:
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7fda(a6),d0
	sub.l	d0,-$7e12(a6)
line_2502:
	cmpi.l	#$d1,-$7de6(a6)
	seq	d1
	cmpi.l	#$d6,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2503
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1b3f6-code).l
	lea	$14(sp),sp
line_2503:
	cmpi.l	#$d2,-$7de6(a6)
	seq	d1
	cmpi.l	#$d7,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2504
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1b552-code).l
	lea	$14(sp),sp
line_2504:
	cmpi.l	#$d3,-$7de6(a6)
	bne.w	line_2505
	move.l	-$7eca(a6),d0
	cmp.l	-$7d1e(a6),d0
	bne.w	c_150cc
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1aa5a-code).l
	lea	$c(sp),sp
	bra.w	c_150e4
c_150cc:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1aa5a-code).l
	lea	$c(sp),sp
c_150e4:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1b552-code).l
	lea	$14(sp),sp
line_2505:
	cmpi.l	#$d4,-$7de6(a6)
	seq	d1
	cmpi.l	#$d5,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2506
	move.l	-$7eca(a6),d0
	cmp.l	-$7d1e(a6),d0
	bne.w	c_1517a
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1b686-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_2506
c_1517a:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1b686-code).l
	lea	$14(sp),sp
line_2506:
	cmpi.l	#$d5,-$7de6(a6)
	blt.w	line_2507
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1aa5a-code).l
	lea	$c(sp),sp
line_2507:
	move.l	-$7fda(a6),d0
	tst.l	d0
	beq.w	line_2508
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2508:
	rts
line_2509:
	cmpi.l	#$d8,-$7de6(a6)
	bne.w	line_2511
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2511:
	cmpi.l	#$db,-$7de6(a6)
	seq	d1
	cmpi.l	#$dc,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2527
line_2512:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2515
line_2513:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2514:
	cmpi.l	#$db,-$7de6(a6)
	bne.w	c_15294
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	bra.w	line_2515
c_15294:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2515:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_2520
line_2517:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2518:
	move.l	-$7d86(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2519:
	move.l	-$7de6(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2488-code).l
line_2520:
	tst.l	-$7d8e(a6)
	bne.w	line_2525
line_2522:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2523:
	move.l	-$7d86(a6),d1
	move.l	#$1ffec,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2524:
	move.l	-$7de6(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$000f		; add.l	#$f,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2488-code).l
line_2525:
	rts
line_2527:
	cmpi.l	#$dd,-$7de6(a6)
	seq	d1
	cmpi.l	#$de,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2550
line_2529:
	tst.l	-$7d8e(a6)
	bge.w	line_2533
line_2530:
	move.l	-$7d86(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2531:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2532:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$31,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	moveq	#7,d0
	move.l	d0,-$7fda(a6)
	jsr	(line_2488-code).l
	rts
line_2533:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2537
line_2535:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2536:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2537:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2539:
	cmpi.l	#$dd,-$7de6(a6)
	bne.w	line_2544
line_2540:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2541:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2542
	move.l	#$2,-(sp)
	jsr	(c_1cd44-code).l
	addq.l	#4,sp
line_2542:
	move.l	#$6,-(sp)
	jsr	(c_1cde2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2543:
	bra.w	line_2549
line_2544:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d5e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2545:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2546
	move.l	#$2,-(sp)
	jsr	(c_1cd44-code).l
	addq.l	#4,sp
line_2546:
	move.l	-$7d8e(a6),d1
	add.l	d1,d1
	moveq	#8,d0
	sub.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1cde2-code).l
	addq.l	#4,sp
line_2547:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$8000,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2548:
	tst.l	-$7d8e(a6)
	bne.w	line_2549
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2549:
	rts
line_2550:
	moveq	#20,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2568
line_2553:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2554:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2555:
	move.l	#$52,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2556:
	move.l	-$7d92(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7d7e(a6)
c_1569e:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_156cc
	subq.l	#1,-$7d7e(a6)
	bra.w	c_1569e
c_156cc:
	rts
line_2557:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_156d8:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	cmp.l	d1,d0
	bge.w	c_15708
	subq.l	#1,-$7d7e(a6)
	bra.w	c_156d8
c_15708:
	rts
line_2558:
	move.l	-$7fba(a6),d0
	cmp.l	-$7d8a(a6),d0
	bne.w	line_2559
	rts
line_2559:
	tst.l	-$7d8e(a6)
	bne.w	line_2560
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2560:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2561
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2561:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2562:
	rts
line_2563:
	move.l	-$7fba(a6),d0
	cmp.l	-$7d8a(a6),d0
	bne.w	line_2564
	rts
line_2564:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2565:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2566
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2566:
	tst.l	-$7d8e(a6)
	bne.w	line_2567
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2567:
	rts
line_2568:
	moveq	#78,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2576
line_2570:
	move.l	-$7d86(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
	subq.l	#1,-$7d92(a6)
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
	jsr	(line_2556-code).l
line_2571:
	move.l	-$7d1a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d1a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2572:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2573:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2574:
	move.l	#$53,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2576:
	moveq	#83,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	moveq	#84,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$8b,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2583
line_2578:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2579:
	moveq	#83,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2580
	move.l	#$54,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2580:
	moveq	#84,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2581
	move.l	#$55,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2581:
	cmpi.l	#$8b,-$7de6(a6)
	bne.w	line_2582
	move.l	#$56,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2582:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2583:
	moveq	#89,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#90,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#91,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#105,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#106,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#107,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#119,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#120,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2595
line_2585:
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2586:
	moveq	#89,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2587
	move.l	#$59,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2587:
	moveq	#90,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2588
	move.l	#$5b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2588:
	moveq	#91,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2589
	move.l	#$5c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2589:
	moveq	#105,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2590
	move.l	#$60,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2590:
	moveq	#106,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2591
	move.l	#$61,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2591:
	moveq	#107,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2592
	move.l	#$62,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2592:
	moveq	#119,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2593
	move.l	#$6c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2593:
	moveq	#120,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2594
	move.l	#$5a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2594:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2595:
	moveq	#92,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#108,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#109,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#127,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2603
line_2597:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2598:
	moveq	#92,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2599
	move.l	#$5d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2599:
	moveq	#108,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2600
	move.l	#$63,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2600:
	moveq	#109,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2601
	move.l	#$64,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2601:
	moveq	#127,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2602
	move.l	#$6f,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2602:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2603:
	moveq	#93,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2610
line_2605:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2606:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_15c98
	moveq	#-1,d0
	move.l	d0,-$7d1e(a6)
	bra.w	line_2607
c_15c98:
	moveq	#2,d0
	move.l	d0,-$7d1e(a6)
line_2607:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2608:
	tst.l	-$7d1e(a6)
	bge.w	c_15ce0
	move.l	#$5f,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	bra.w	line_2609
c_15ce0:
	move.l	#$5e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2609:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2610:
	moveq	#94,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#95,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2615
line_2612:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2613:
	moveq	#94,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2614
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
line_2614:
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	rts
line_2615:
	moveq	#97,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2623
line_2617:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2620
line_2618:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4000,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2619:
	bra.w	line_2621
line_2620:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2621:
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7d8a(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$2168c236,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2623:
	moveq	#98,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2625
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d0a(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_2625:
	moveq	#104,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2626
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$4ba,-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2626:
	moveq	#112,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#113,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#114,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#121,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2634
line_2627:
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2628:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2629:
	moveq	#112,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2630
	move.l	#$65,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2630:
	moveq	#113,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2631
	move.l	#$66,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2631:
	moveq	#114,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2632
	move.l	#$67,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2632:
	moveq	#121,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2633
	move.l	#$6d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2633:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2634:
	cmpi.l	#$af,-$7de6(a6)
	bne.w	line_2640
line_2636:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2637:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2638:
	move.l	#$88,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2639:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2640:
	cmpi.l	#$b0,-$7de6(a6)
	bne.w	line_2646
line_2642:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2643:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2644:
	move.l	#$8a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2645:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2646:
	moveq	#115,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	moveq	#116,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#117,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#122,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$af,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b0,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$b1,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b2,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bc,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$be,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$80,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$a9,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2663
line_2648:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2649:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2650:
	moveq	#115,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2651
	move.l	#$68,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2651:
	moveq	#116,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2652
	move.l	#$69,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2652:
	moveq	#117,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2653
	move.l	#$6a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2653:
	moveq	#122,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2654
	move.l	#$6e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2654:
	cmpi.l	#$80,-$7de6(a6)
	bne.w	line_2655
	move.l	#$70,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2655:
	cmpi.l	#$a9,-$7de6(a6)
	bne.w	line_2656
	move.l	#$90,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2656:
	cmpi.l	#$af,-$7de6(a6)
	bne.w	line_2657
	move.l	#$88,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2657:
	cmpi.l	#$b0,-$7de6(a6)
	bne.w	line_2658
	move.l	#$8a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2658:
	cmpi.l	#$b1,-$7de6(a6)
	bne.w	line_2659
	move.l	#$8c,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2659:
	cmpi.l	#$b2,-$7de6(a6)
	bne.w	line_2660
	move.l	#$8e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2660:
	cmpi.l	#$bc,-$7de6(a6)
	bne.w	line_2661
	move.l	#$75,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2661:
	cmpi.l	#$be,-$7de6(a6)
	bne.w	line_2662
	move.l	#$75,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2662:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2663:
	moveq	#118,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2673
line_2665:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2666:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	line_2669
line_2667:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2668:
	bra.w	line_2670
line_2669:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2670:
	move.l	#$6b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2672:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2673:
	moveq	#123,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2681
line_2675:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2676:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$36,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2677:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$6e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2678:
	jsr	(line_2558-code).l
line_2679:
	tst.l	-$7d8a(a6)
	bne.w	c_16436
	move.l	#$1,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
c_16436:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$36,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	tst.l	-$7d8a(a6)
	bne.w	line_2680
	move.l	#$1,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2680:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2681:
	moveq	#124,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	moveq	#125,d1
	cmp.l	-$7de6(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#126,d0
	cmp.l	-$7de6(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2698
line_2683:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_2689
line_2684:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7fda(a6)
	move.l	$6c(a5),$68(a5)
line_2685:
	moveq	#124,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2686
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2686:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7eda(a6),-(sp)
	move.l	-$7de6(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7ec2(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_16544
	neg.l	d1
c_16544:
	tst.l	d0
	bpl.s	c_1654c
	not.w	(sp)
	neg.l	d0
c_1654c:
	cmp.l	d1,d0
	bcc.s	c_16552
	exg	d0,d1
c_16552:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_16566
	neg.l	d0
c_16566:
	move.l	d0,-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2687:
	moveq	#125,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2688
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2688:
	bra.w	line_2696
line_2689:
	move.l	-$7f9a(a6),-$7dce(a6)
c_16596:
	move.l	-$7d86(a6),d0
	move.l	-$7dce(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_165b4
	addq.l	#1,-$7dce(a6)
	bra.w	c_16596
c_165b4:
	move.l	-$7f92(a6),d0
	cmp.l	-$7dce(a6),d0
	bge.w	line_2690
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7f9a(a6),-$7dce(a6)
line_2690:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2691:
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2692:
	moveq	#124,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2693
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2693:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	move.l	-$7de6(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7ec2(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_1668a
	neg.l	d1
c_1668a:
	tst.l	d0
	bpl.s	c_16692
	not.w	(sp)
	neg.l	d0
c_16692:
	cmp.l	d1,d0
	bcc.s	c_16698
	exg	d0,d1
c_16698:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_166ac
	neg.l	d0
c_166ac:
	move.l	d0,-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2694:
	moveq	#125,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2695
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2695:
	move.l	-$7d86(a6),d1
	move.l	#$700,d0
	and.l	d1,d0
	dc.w	$90bc,$0000,$0700		; sub.l	#$700,d0
	bne.w	line_2696
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2696:
	rts
line_2698:
	cmpi.l	#$81,-$7de6(a6)
	sge	d1
	cmpi.l	#$84,-$7de6(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2726
line_2700:
	cmpi.l	#$82,-$7de6(a6)
	bne.w	c_16742
	jsr	(line_2557-code).l
	bra.w	line_2701
c_16742:
	jsr	(line_2556-code).l
line_2701:
	movea.l	-$7bee(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_2702:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2726
line_2703:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2704:
	cmpi.l	#$81,-$7de6(a6)
	bne.w	line_2707
line_2705:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2706:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2707:
	cmpi.l	#$82,-$7de6(a6)
	bne.w	line_2711
line_2709:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2710:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2711:
	cmpi.l	#$83,-$7de6(a6)
	bne.w	line_2715
line_2713:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2714:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2715:
	cmpi.l	#$84,-$7de6(a6)
	bne.w	line_2718
line_2717:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2718:
	cmpi.l	#$82,-$7de6(a6)
	bne.w	c_1690e
	jsr	(line_2557-code).l
	bra.w	line_2721
c_1690e:
	jsr	(line_2556-code).l
line_2721:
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
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2722:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
line_2723:
	cmpi.l	#$84,-$7de6(a6)
	bne.w	line_2724
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f12(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2724:
	move.l	#$11a,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
line_2725:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2726:
	cmpi.l	#$81,-$7de6(a6)
	seq	d0
	cmpi.l	#$83,-$7de6(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$84,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2746
line_2729:
	move.l	-$7fba(a6),-$7d1e(a6)
c_16a60:
	move.l	-$7d86(a6),d0
	move.l	-$7d1e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d1e(a6),d1
	cmp.l	-$7d8a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d1e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2730
	addq.l	#1,-$7d1e(a6)
	bra.w	c_16a60
line_2730:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2731
	move.l	-$7d8a(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d1e(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2731:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_2732:
	jsr	(line_2556-code).l
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d1a(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2733:
	cmpi.l	#$81,-$7de6(a6)
	bne.w	line_2736
line_2734:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1ce66-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2735:
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_2736:
	cmpi.l	#$83,-$7de6(a6)
	bne.w	line_2739
line_2738:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2739:
	cmpi.l	#$84,-$7de6(a6)
	bne.w	line_2743
line_2741:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2742:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2743:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2745
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2745:
	rts
line_2746:
	cmpi.l	#$82,-$7de6(a6)
	bne.w	line_2758
line_2748:
	move.l	-$7fba(a6),-$7d1e(a6)
c_16d64:
	move.l	-$7d86(a6),d0
	move.l	-$7d1e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d1e(a6),d1
	cmp.l	-$7d8a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d1e(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2749
	addq.l	#1,-$7d1e(a6)
	bra.w	c_16d64
line_2749:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2750
	move.l	-$7d8a(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d1e(a6)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2750:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_2751:
	jsr	(line_2556-code).l
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	jsr	(line_2557-code).l
	move.l	-$7d1a(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2752:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1ce66-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
line_2753:
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b22e-code).l
	lea	$c(sp),sp
line_2754:
	move.l	-$7d86(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2755:
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cd18-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2756:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	line_2757
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2757:
	rts
line_2758:
	cmpi.l	#$85,-$7de6(a6)
	bne.w	line_2766
line_2760:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d1e(a6)
	tst.l	-$7d1e(a6)
	bne.w	c_16fe0
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
	bra.w	c_16fe6
c_16fe0:
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
c_16fe6:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2761:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2762:
	tst.l	-$7d1e(a6)
	bne.w	line_2763
	move.l	#$28,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2763:
	moveq	#1,d0
	cmp.l	-$7d1e(a6),d0
	bne.w	line_2764
	move.l	#$27,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2764:
	moveq	#1,d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2765
	move.l	#$26,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2765:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2766:
	cmpi.l	#$86,-$7de6(a6)
	bne.w	line_2773
line_2768:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2770:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2771:
	move.l	#$71,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2772:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2773:
	cmpi.l	#$87,-$7de6(a6)
	bne.w	line_2780
line_2775:
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_2776:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2777:
	tst.l	-$7fda(a6)
	bge.w	line_2778
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f72(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2778:
	jsr	(line_2556-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2779:
	move.l	#$72,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2780:
	cmpi.l	#$88,-$7de6(a6)
	bne.w	line_2786
line_2782:
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2783:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2784:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2785:
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$73,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2786:
	cmpi.l	#$89,-$7de6(a6)
	bne.w	line_2793
line_2788:
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2789:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2790:
	jsr	(line_2557-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2791:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2792:
	move.l	#$73,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2793:
	cmpi.l	#$8a,-$7de6(a6)
	bne.w	line_2811
line_2795:
	movea.l	-$7bee(a6),a2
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
line_2796:
	cmpi.l	#$ef,-$7fda(a6)
	bne.w	line_2799
line_2797:
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7bee(a6),a2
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
	movea.l	-$7bee(a6),a2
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
line_2798:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2799:
	cmpi.l	#$f9,-$7fda(a6)
	bne.w	line_2804
line_2801:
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
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2802:
	move.l	-$7dce(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7efe(a6),d0
	bne.w	c_17500
	addq.l	#4,-$7fda(a6)
	bra.w	line_2803
c_17500:
	move.l	-$7dce(a6),d0
	moveq	#7,d1
	and.l	d0,d1
	move.l	-$7f1a(a6),d0
	or.l	d1,d0
	move.l	d0,-$7dce(a6)
	moveq	#4,d0
	move.l	d0,-$7fda(a6)
line_2803:
	cmpi.l	#$8a,-$7de6(a6)
	bne.w	line_2804
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_2804:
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
line_2806:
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
	move.l	d0,-$7d1e(a6)
line_2807:
	move.l	-$7d86(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	and.l	d1,d0
	move.l	d0,-$7d1a(a6)
	move.l	-$7d1a(a6),-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2808:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2809:
	cmpi.l	#$8a,-$7de6(a6)
	bne.w	line_2810
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2810:
	move.l	-$7d1a(a6),-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2811:
	cmpi.l	#$8c,-$7de6(a6)
	bne.w	line_2836
line_2813:
	movea.l	-$7bee(a6),a2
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
line_2814:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2819
line_2815:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2816:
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
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2817:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
line_2818:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2819:
	cmpi.l	#$81,-$7fda(a6)
	seq	d1
	cmpi.l	#$82,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2828
line_2821:
	jsr	(line_2556-code).l
	movea.l	-$7bee(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7fda(a6)
line_2822:
	cmpi.l	#$ef,-$7fda(a6)
	seq	d1
	cmpi.l	#$f9,-$7fda(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2828
line_2823:
	subq.l	#1,-$7d92(a6)
line_2824:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2825:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_192f0-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7fda(a6)
	addq.l	#4,sp
line_2826:
	move.l	-$7f92(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	jsr	(line_2557-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	#$b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
line_2827:
	move.l	-$7d86(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2828:
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2831:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2832:
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2833:
	moveq	#1,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_17932
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	bra.w	line_2834
c_17932:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
line_2834:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2835:
	move.l	-$7d86(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2836:
	cmpi.l	#$8d,-$7de6(a6)
	seq	d1
	cmpi.l	#$8e,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2861
line_2838:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2842
line_2839:
	jsr	(line_2392-code).l
	jsr	(line_2556-code).l
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d1a(a6),d1
	move.l	-$7d1e(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2840:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b9b0-code).l
	lea	$14(sp),sp
	cmpi.l	#$8d,-$7de6(a6)
	bne.w	c_17a72
	move.l	#$2,-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	bra.w	c_17a80
c_17a72:
	move.l	#$2,-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
c_17a80:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2841:
	jsr	(line_2397-code).l
line_2842:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2859
line_2844:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_17ac6
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2845
c_17ac6:
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
line_2845:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2846:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2847:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2848:
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2849:
	tst.l	-$7d8e(a6)
	bge.w	line_2850
	move.l	#$4e,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7dce(a6)
line_2850:
	tst.l	-$7d8e(a6)
	bne.w	line_2851
	move.l	#$34,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#6,d0
	move.l	d0,-$7dce(a6)
line_2851:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bne.w	line_2852
	move.l	#$33,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7dce(a6)
line_2852:
	move.l	-$7fda(a6),-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2853:
	cmpi.l	#$8d,-$7de6(a6)
	bne.w	line_2856
line_2854:
	moveq	#2,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_17bda
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	bra.w	line_2855
c_17bda:
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2563-code).l
line_2855:
	bra.w	line_2857
line_2856:
	moveq	#2,d0
	cmp.l	-$7d8a(a6),d0
	bne.w	c_17c16
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1cebe-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	bra.w	line_2857
c_17c16:
	move.l	-$7dce(a6),-(sp)
	jsr	(c_1ce92-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7d8a(a6)
	jsr	(line_2563-code).l
line_2857:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2859:
	rts
line_2861:
	cmpi.l	#$8f,-$7de6(a6)
	bne.w	line_2880
line_2863:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fda(a6)
line_2864:
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$006a		; sub.l	#$6a,d0
	tst.l	d0
	bpl.s	c_17c7c
	neg.l	d0
c_17c7c:
	subq.l	#2,d0
	bge.w	line_2871
line_2865:
	move.l	-$7d86(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
	move.l	#$7,-(sp)
	jsr	(c_17d9e-code).l
	addq.l	#4,sp
line_2866:
	move.l	#$a000,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$28,-(sp)
	move.l	-$7f12(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cd70-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_2867:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2868:
	move.l	#$3,-(sp)
	jsr	(c_17d9e-code).l
	addq.l	#4,sp
	move.l	-$7d86(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2869:
	rts
line_2870:
	move.l	(sp)+,-$7d46(a6)
	rts
c_17d9e:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_2870(pc)
	move.l	#$46fc,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#8,d1
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0020		; add.l	#$20,d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_2871:
	movea.l	-$7bda(a6),a2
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
line_2873:
	move.l	-$7f9a(a6),-$7d1e(a6)
c_17e0c:
	move.l	-$7d86(a6),d0
	move.l	-$7d1e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_2874
	addq.l	#1,-$7d1e(a6)
	bra.w	c_17e0c
line_2874:
	move.l	-$7f92(a6),d0
	cmp.l	-$7d1e(a6),d0
	bge.w	line_2877
line_2875:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1be3e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2876:
	bra.w	line_2878
line_2877:
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2878:
	rts
line_2880:
	cmpi.l	#$90,-$7de6(a6)
	bne.w	line_2908
line_2882:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7de6(a6)
	moveq	#20,d0
	cmp.l	-$7de6(a6),d0
	bge.w	line_2883
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,'* Bad extended token',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_2883:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_17f16
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2884
c_17f16:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
line_2884:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2885:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2886:
	tst.l	-$7de6(a6)
	bne.w	line_2887
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0096		; add.l	#$96,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2887:
	moveq	#1,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2888
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0098		; add.l	#$98,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2888:
	moveq	#2,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2889
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009a		; add.l	#$9a,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2889:
	moveq	#3,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2890
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009c		; add.l	#$9c,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2890:
	moveq	#4,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2891
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2891:
	moveq	#6,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2893
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$009e		; add.l	#$9e,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2893:
	moveq	#7,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2894
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a0		; add.l	#$a0,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2894:
	moveq	#8,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2895
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2895:
	moveq	#9,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2896
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a4		; add.l	#$a4,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2896:
	moveq	#10,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2897
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a6		; add.l	#$a6,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2897:
	moveq	#11,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2898
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00a8		; add.l	#$a8,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2898:
	moveq	#12,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2899
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00aa		; add.l	#$aa,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2899:
	moveq	#13,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2900
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ac		; add.l	#$ac,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2900:
	moveq	#14,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2901
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ae		; add.l	#$ae,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2901:
	moveq	#15,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2902
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b0		; add.l	#$b0,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2902:
	moveq	#16,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2903
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b2		; add.l	#$b2,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2903:
	moveq	#17,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2904
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b4		; add.l	#$b4,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2904:
	moveq	#18,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2905
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b6		; add.l	#$b6,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2905:
	moveq	#19,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2906
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00b8		; add.l	#$b8,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2906:
	moveq	#20,d0
	cmp.l	-$7de6(a6),d0
	bne.w	line_2907
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$00ba		; add.l	#$ba,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2907:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2908:
	cmpi.l	#$a0,-$7de6(a6)
	bne.w	line_2914
line_2910:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2911:
	jsr	(line_2556-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2912:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2913:
	move.l	#$74,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2914:
	cmpi.l	#$b8,-$7de6(a6)
	bne.w	line_2916
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2916
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2916:
	cmpi.l	#$a5,-$7de6(a6)
	seq	d0
	cmpi.l	#$a6,-$7de6(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$a8,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$aa,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b8,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bb,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$bf,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_2928
line_2917:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_18328
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2918
c_18328:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
line_2918:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2919:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2920:
	cmpi.l	#$a5,-$7de6(a6)
	bne.w	line_2921
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0078		; add.l	#$78,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2921:
	cmpi.l	#$a6,-$7de6(a6)
	bne.w	line_2922
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007a		; add.l	#$7a,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2922:
	cmpi.l	#$a8,-$7de6(a6)
	bne.w	line_2923
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007e		; add.l	#$7e,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2923:
	cmpi.l	#$aa,-$7de6(a6)
	bne.w	line_2924
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0082		; add.l	#$82,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2924:
	cmpi.l	#$b8,-$7de6(a6)
	bne.w	line_2925
	moveq	#44,d0
	sub.l	-$7d8e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2925:
	cmpi.l	#$bb,-$7de6(a6)
	bne.w	line_2926
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0084		; add.l	#$84,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2926:
	cmpi.l	#$bf,-$7de6(a6)
	bne.w	line_2927
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$0086		; add.l	#$86,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2927:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2928:
	cmpi.l	#$a7,-$7de6(a6)
	bne.w	line_2936
line_2930:
	move.l	-$7d8e(a6),d0
	tst.l	d0
	beq.w	c_18484
	moveq	#15,d0
	move.l	d0,-$7fda(a6)
	bra.w	line_2931
c_18484:
	moveq	#63,d0
	move.l	d0,-$7fda(a6)
line_2931:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2932:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2933:
	jsr	(line_2556-code).l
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2934:
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$007c		; add.l	#$7c,d0
	move.l	d0,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_2935:
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2936:
	cmpi.l	#$ab,-$7de6(a6)
	bne.w	line_2939
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2939:
	cmpi.l	#$ac,-$7de6(a6)
	bne.w	line_2940
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2940:
	cmpi.l	#$ad,-$7de6(a6)
	bne.w	line_2941
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	rts
line_2941:
	cmpi.l	#$ae,-$7de6(a6)
	bne.w	line_2942
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	rts
line_2942:
	cmpi.l	#$b3,-$7de6(a6)
	bne.w	line_2946
line_2943:
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2944:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2945:
	move.l	#$89,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2946:
	cmpi.l	#$b4,-$7de6(a6)
	bne.w	line_2951
line_2948:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2949:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2950:
	move.l	#$8b,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2951:
	cmpi.l	#$b5,-$7de6(a6)
	bne.w	line_2956
line_2953:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2954:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2955:
	move.l	#$8d,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2956:
	cmpi.l	#$b6,-$7de6(a6)
	bne.w	line_2961
line_2958:
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2959:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2960:
	move.l	#$8f,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
	rts
line_2961:
	cmpi.l	#$b7,-$7de6(a6)
	bne.w	line_2967
line_2963:
	jsr	(line_2392-code).l
	move.l	-$7d1a(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2964:
	jsr	(line_2556-code).l
	move.l	-$7d1a(a6),d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d7e(a6),-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2965:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d1e(a6),-(sp)
	jsr	(c_1c390-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	jsr	(c_1cfbe-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_2966:
	jsr	(line_2397-code).l
	rts
line_2967:
	cmpi.l	#$b9,-$7de6(a6)
	bne.w	line_2977
line_2969:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2970:
	moveq	#1,d0
	cmp.l	-$7d8e(a6),d0
	bge.w	line_2971
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1aac4-code).l
	lea	$c(sp),sp
line_2971:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2974
line_2972:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2973
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$7fff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b3f6-code).l
	lea	$14(sp),sp
line_2973:
	bra.w	line_2975
line_2974:
	moveq	#2,d0
	cmp.l	-$7d8e(a6),d0
	ble.w	line_2975
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b3f6-code).l
	lea	$14(sp),sp
line_2975:
	rts
line_2977:
	cmpi.l	#$ba,-$7de6(a6)
	bne.w	line_2994
line_2979:
	movea.l	-$7be6(a6),a2
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
line_2980:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	line_2984
line_2981:
	move.l	-$7d86(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2982:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ccec-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2983:
	bra.w	line_2993
line_2984:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_18a38
	moveq	#3,d0
	move.l	d0,-$7fda(a6)
	bra.w	c_18a3e
c_18a38:
	moveq	#19,d0
	move.l	d0,-$7fda(a6)
c_18a3e:
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_2985:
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
line_2986:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_2987:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_2990
line_2988:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bfbe-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ce3a-code).l
	addq.l	#4,sp
line_2989:
	bra.w	line_2991
line_2990:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b3f6-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1cdb6-code).l
	addq.l	#4,sp
line_2991:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	jsr	(line_2558-code).l
	move.l	-$7d86(a6),d1
	move.l	-$7fda(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_2993:
	rts
line_2994:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,'* Uncompiled formula: $'
	jsr	$13e0(a5)
	move.l	-$7de6(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_18baa
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_18baa:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_2996:
	rts
line_2997:
	bra.w	c_18bea
c_18bc6:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_18bd0:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18bc6(pc)
c_18bea:
	movea.l	-$7bee(a6),a2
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
line_2998:
	bra.w	c_18c58
c_18c34:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_18c3e:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18c34(pc)
c_18c58:
	bra.w	c_18c6a
c_18c5c:
	move.l	(sp)+,-$7de6(a6)
	move.l	(sp)+,-$7e02(a6)
	move.l	(sp)+,-$7d82(a6)
	rts
c_18c6a:
	move.l	-$7d82(a6),-(sp)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7de6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18c5c(pc)
line_2999:
	cmpi.l	#$e0,-$7de6(a6)
	seq	d1
	cmpi.l	#$e6,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3000
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d82(a6)
line_3000:
	cmpi.l	#$e1,-$7de6(a6)
	seq	d1
	cmpi.l	#$e7,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3001
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	move.l	d0,-$7d82(a6)
line_3001:
	cmpi.l	#$e2,-$7de6(a6)
	seq	d1
	cmpi.l	#$e8,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3002
	move.l	-$7e02(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_18db0
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7d82(a6)
	bra.w	line_3002
c_18db0:
	move.l	-$7e02(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3002:
	cmpi.l	#$e3,-$7de6(a6)
	bne.w	line_3003
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e02(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_18e3c
c_18e06:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_18e3c:
	cmp.l	a3,d0
	ble.w	c_18e06
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3003:
	cmpi.l	#$e4,-$7de6(a6)
	bne.w	line_3004
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e02(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_18ed0
c_18e9a:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_18ed0:
	cmp.l	a3,d0
	ble.w	c_18e9a
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3004:
	move.l	-$7d82(a6),d0
	rts
line_3005:
	bra.w	c_18f20
c_18efc:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_18f06:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_18efc(pc)
c_18f20:
	bra.w	c_18f38
c_18f24:
	move.l	(sp)+,-$7de6(a6)
	move.l	(sp)+,-$7e02(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	rts
c_18f38:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e02(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7de6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_18f24(pc)
line_3006:
	cmpi.l	#$e0,-$7de6(a6)
	seq	d1
	cmpi.l	#$e6,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3007
	move.l	-$7e02(a6),d0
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
line_3007:
	cmpi.l	#$e1,-$7de6(a6)
	seq	d1
	cmpi.l	#$e7,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3008
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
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
line_3008:
	cmpi.l	#$e2,-$7de6(a6)
	seq	d1
	cmpi.l	#$e8,-$7de6(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7de6(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7de6(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	line_3009
	move.l	-$7e02(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_190a8
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	bra.w	line_3009
c_190a8:
	move.l	-$7e02(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e02(a6),d0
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
line_3009:
	cmpi.l	#$e3,-$7de6(a6)
	bne.w	line_3010
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e02(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_19140
c_1910a:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_19140:
	cmp.l	a3,d0
	ble.w	c_1910a
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_3010:
	cmpi.l	#$e4,-$7de6(a6)
	bne.w	line_3011
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e02(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
	move.l	-$7e02(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7d92(a6),d0
	bra.w	c_191d8
c_191a2:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d92(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7d92(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7d92(a6)
c_191d8:
	cmp.l	a3,d0
	ble.w	c_191a2
	movea.l	(sp)+,a3
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
line_3011:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	rts
line_3012:
	bra.w	c_19230
c_1920c:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_19216:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1920c(pc)
c_19230:
	movea.l	-$7bee(a6),a2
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
line_3013:
	bra.w	c_1927c
c_19258:
	move.l	(sp)+,-$7d92(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_19262:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19258(pc)
c_1927c:
	bra.w	c_19286
c_19280:
	move.l	(sp)+,-$7e02(a6)
	rts
c_19286:
	movea.l	-$7bee(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	-$7e02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_19280(pc)
	movea.l	-$7bda(a6),a2
	moveq	#2,d0
	move.l	-$7e02(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e02(a6),d0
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
line_3014:
	move.l	(sp)+,-$7d86(a6)
	lea	$1c(sp),a1
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7d92(a6)
	rts
c_192f0:
	lea	$4(sp),a1
	lea	-$7d92(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7db6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7eb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3014(pc)
	bra.w	c_19336
c_1931c:
	move.l	(sp)+,-$7d1a(a6)
	move.l	(sp)+,-$7d8a(a6)
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,-$7d76(a6)
	move.l	(sp)+,-$7dda(a6)
	move.l	(sp)+,-$7dce(a6)
	rts
c_19336:
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dda(a6),-(sp)
	move.l	-$7d76(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d1a(a6),-(sp)
	pea	c_1931c(pc)
line_3015:
	movea.l	-$7bee(a6),a2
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
line_3016:
	move.l	-$7dce(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dda(a6)
	move.l	-$7dce(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d76(a6)
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7dce(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dce(a6)
	cmpi.l	#$ff,-$7dda(a6)
	bne.w	line_3017
	moveq	#-1,d0
	move.l	d0,-$7dda(a6)
line_3017:
	tst.l	-$7d76(a6)
	bne.w	line_3020
line_3018:
	move.l	-$7f02(a6),-$7db6(a6)
	move.l	-$7dce(a6),-$7eb2(a6)
line_3019:
	bra.w	line_3070
line_3020:
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bne.w	line_3036
line_3021:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18bd0-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_3036
line_3022:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_18c3e-code).l
	addq.l	#4,sp
	move.l	d0,-$7d82(a6)
	move.l	$6c(a5),$68(a5)
line_3023:
	tst.l	-$7dda(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3024
	move.l	-$7d82(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3024:
	tst.l	-$7dda(a6)
	bne.w	line_3025
	move.l	-$7d82(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3025:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_3026
	moveq	#2,d1
	move.l	-$7d82(a6),d0
	lsl.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3026:
	moveq	#3,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_3027
	move.l	-$7d82(a6),d0
	add.l	d0,d0
	move.l	d0,-$7d82(a6)
line_3027:
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_3028
	move.l	-$7d82(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-$7fda(a6)
	moveq	#3,d1
	move.l	-$7d82(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7d82(a6)
line_3028:
	moveq	#8,d0
	move.l	d0,-$7d8a(a6)
c_194c8:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_194e6
	addq.l	#1,-$7d8a(a6)
	bra.w	c_194c8
c_194e6:
	moveq	#15,d0
	cmp.l	-$7d8a(a6),d0
	bge.w	line_3029
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*1 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3029:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3030:
	moveq	#118,d1
	cmp.l	-$7d82(a6),d1
	sle	d1
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1958c
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7d82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f7a(a6),d0
	move.l	d0,-$7db6(a6)
	bra.w	line_3031
c_1958c:
	move.l	-$7d8a(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f1a(a6),d0
	move.l	d0,-$7db6(a6)
	move.l	-$7d82(a6),-$7eb2(a6)
line_3031:
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_3034
line_3032:
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
c_195b2:
	move.l	-$7d86(a6),d0
	move.l	-$7eb2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_195d0
	addq.l	#1,-$7eb2(a6)
	bra.w	c_195b2
c_195d0:
	moveq	#7,d0
	cmp.l	-$7eb2(a6),d0
	bge.w	line_3033
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*2 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3033:
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7fda(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3034:
	rts
line_3036:
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_1962e:
	move.l	-$7d86(a6),d0
	move.l	-$7d8a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1964c
	addq.l	#1,-$7d8a(a6)
	bra.w	c_1962e
c_1964c:
	moveq	#7,d0
	cmp.l	-$7d8a(a6),d0
	bge.w	c_19666
	moveq	#1,d0
	move.l	d0,-$7d1a(a6)
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
	bra.w	line_3039
c_19666:
	moveq	#0,d0
	move.l	d0,-$7d1a(a6)
line_3039:
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bne.w	c_1968a
	move.l	#$400,d1
	move.l	-$7d1a(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d1a(a6)
	bra.w	line_3040
c_1968a:
	move.l	#$600,d1
	move.l	-$7d1a(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d1a(a6)
line_3040:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a81e-code).l
	addq.l	#4,sp
line_3041:
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7f02(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7d76(a6),d0
	bge.w	line_3042
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3042:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d76(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_197b8
line_3043:
	move.l	-$7d92(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7d7e(a6)
c_1971c:
	movea.l	-$7bf2(a6),a2
	move.l	-$7d7e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf2(a6),a2
	move.l	-$7d92(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fda(a6),d0
	cmp.l	d1,d0
	bge.w	line_3044
	subq.l	#1,-$7d7e(a6)
	bra.w	c_1971c
line_3044:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d2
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
	jsr	(c_10daa-code).l
	lea	$10(sp),sp
	move.l	-$7d76(a6),d0
	subq.l	#1,d0
	cmp.l	-$7fda(a6),d0
	ble.w	line_3045
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3045:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_197b8:
	cmp.l	a3,d0
	ble.w	line_3043
	movea.l	(sp)+,a3
line_3046:
	moveq	#0,d0
	move.l	d0,-$7fda(a6)
	move.l	-$7d76(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_1981c
line_3047:
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f36(a6),-(sp)
	jsr	(c_1b2aa-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3048:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_1981c:
	cmp.l	a3,d0
	ble.w	line_3047
	movea.l	(sp)+,a3
line_3049:
	moveq	#4,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_3050
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3050:
	moveq	#2,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_3051
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3051:
	moveq	#3,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_3052
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3052:
	tst.l	-$7dda(a6)
	bne.w	line_3053
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3053:
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	ble.w	line_3054
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3054:
	moveq	#5,d0
	cmp.l	-$7dda(a6),d0
	bne.w	line_3060
line_3055:
	moveq	#0,d0
	move.l	d0,-$7eb2(a6)
c_1990e:
	move.l	-$7d86(a6),d0
	move.l	-$7d1a(a6),d1
	or.l	d0,d1
	move.l	-$7d8a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	-$7eb2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3056
	addq.l	#1,-$7eb2(a6)
	bra.w	c_1990e
line_3056:
	moveq	#7,d0
	cmp.l	-$7eb2(a6),d0
	bge.w	line_3059
line_3057:
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1ab36-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1acbc-code).l
	lea	$14(sp),sp
	move.l	-$7d8a(a6),-$7eb2(a6)
line_3058:
	bra.w	line_3060
line_3059:
	move.l	#$0,-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1ab36-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d8a(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
line_3060:
	move.l	-$7d86(a6),d0
	move.l	-$7f92(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3067
line_3063:
	move.l	-$7f9a(a6),-$7db6(a6)
c_19a38:
	move.l	-$7d86(a6),d0
	move.l	-$7db6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_19a56
	addq.l	#1,-$7db6(a6)
	bra.w	c_19a38
c_19a56:
	moveq	#10,d0
	cmp.l	-$7db6(a6),d0
	bge.w	line_3064
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*3 Formula too complex',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3064:
	move.l	#$0,-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f92(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3065:
	move.l	-$7db6(a6),d0
	sub.l	-$7f9a(a6),d0
	add.l	-$7f7a(a6),d0
	move.l	d0,-$7db6(a6)
line_3066:
	bra.w	line_3068
line_3067:
	move.l	-$7f72(a6),-$7db6(a6)
line_3068:
	move.l	-$7d86(a6),d1
	move.l	-$7d1a(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1a938-code).l
	addq.l	#4,sp
line_3070:
	rts
line_3072:
	bra.w	c_19b06
c_19ae2:
	move.l	(sp)+,-$7fda(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_19aec:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7fda(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_19ae2(pc)
c_19b06:
	bra.w	c_19b24
c_19b0a:
	move.l	(sp)+,-$7e7e(a6)
	move.l	(sp)+,-$7fda(a6)
	lea	-$7c2e(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,-$7e96(a6)
	rts
c_19b24:
	move.l	-$7fda(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e82(a6),d0
	lea	-$7e96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d1
	lea	-$7c34(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	-$7e96(a6),d0
	subq.l	#2,d0
	lea	-$7fda(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#24,d1
	move.l	-$7e96(a6),d0
	lsr.l	d1,d0
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_19b0a(pc)
	move.l	$6c(a5),$68(a5)
line_3073:
	moveq	#8,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3076
line_3074:
	move.l	-$7e96(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e96(a6),d0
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
	bmi.s	c_19bb4
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_19bb4
	clr.w	d1
c_19bb4:
	rts
	move.l	$6c(a5),$68(a5)
line_3075:
	bra.w	line_3092
line_3076:
	move.l	-$7fda(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_3077
	subq.l	#1,-$7fda(a6)
	bra.w	line_3076
line_3077:
	move.l	-$7fda(a6),d0
	move.l	d0,-$7fda(a6)
	move.l	-$7e96(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fda(a6),d0
	bra.w	c_19c2a
line_3078:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fda(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3079:
	move.l	-$7fda(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fda(a6)
c_19c2a:
	cmp.l	a3,d0
	ble.w	line_3078
	movea.l	(sp)+,a3
line_3080:
	cmpi.l	#$ff,-$7e7e(a6)
	bne.w	line_3081
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'$'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3081:
	tst.l	-$7e7e(a6)
	bne.w	line_3082
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3082:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3083
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'!'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3083:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3084
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%L',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3084:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3085
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%W',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3085:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3086
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%B',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3086:
	moveq	#5,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3087
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%F',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3087:
	move.l	-$7e96(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	line_3088
	lea	-$7c34(a6),a1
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
	move.l	-$7e96(a6),d2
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
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3088:
	moveq	#6,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3089
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'PROC '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3089:
	moveq	#7,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3090
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3090:
	moveq	#2,d1
	moveq	#1,d0
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_19e96
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'FN '
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	line_3091
c_19e96:
	moveq	#6,d1
	cmp.l	-$7e7e(a6),d1
	sgt	d1
	cmpi.l	#$ff,-$7e7e(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3091
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'DIM ',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3091:
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
line_3092:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,-$7e2e(a6)
	rts
c_19efc:
	lea	$4(sp),a1
	lea	-$7e2e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3092(pc)
	bra.w	c_19f1e
c_19f18:
	move.l	(sp)+,-$7fda(a6)
	rts
c_19f1e:
	move.l	-$7fda(a6),-(sp)
	pea	c_19f18(pc)
line_3115:
	move.l	-$7e2a(a6),d0
	cmp.l	-$7e2e(a6),d0
	ble.w	line_3177
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3116:
	movea.l	-$7c06(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_3165
line_3117:
	moveq	#18,d0
	cmp.l	-$7d72(a6),d0
	bge.w	line_3137
line_3118:
	cmpi.l	#$94,-$7d72(a6)
	bne.w	line_3119
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3119:
	moveq	#38,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3135
line_3120:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3122:
	movea.l	-$7bfa(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e2e(a6)
line_3123:
	move.l	-$7d72(a6),d1
	moveq	#17,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3129
line_3124:
	move.l	-$7d72(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3127
line_3125:
	move.l	-$7e2e(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e2e(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3126:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cca(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3127:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3129
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e2e(a6),d0
	move.l	d0,-$7e2e(a6)
line_3129:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3131:
	movea.l	-$7c02(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3122
line_3132:
	moveq	#2,d0
	move.l	-$7e2e(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7e2e(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fda(a6)
line_3133:
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	ext.l	d0
	movea.l	-$7bda(a6),a2
	move.l	-$7fda(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3134:
	moveq	#21,d0
	cmp.l	-$7d72(a6),d0
	beq.w	line_3120
	subq.l	#1,-$7e2e(a6)
line_3135:
	bra.w	line_3163
line_3137:
	moveq	#14,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3144
line_3138:
	moveq	#8,d0
	move.l	-$7e2e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e2e(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3139:
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	bne.w	line_3141
line_3140:
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	movea.l	-$7bd6(a6),a2
	move.l	-$7e4a(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	addq.l	#1,-$7e4a(a6)
	addq.l	#1,-$7d6e(a6)
line_3141:
	move.l	-$7fe2(a6),d0
	add.l	-$7e86(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	line_3144
line_3143:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cca(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3144:
	moveq	#15,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3160
line_3147:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	line_3154
line_3148:
	moveq	#8,d0
	move.l	-$7e2e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e2e(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7e2e(a6)
line_3149:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	cmp.l	-$7e0e(a6),d1
	sge	d1
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d0
	lsr.l	d2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	move.l	-$7e0e(a6),d0
	dc.w	$d0bc,$0000,$0032		; add.l	#$32,d0
	cmp.l	d2,d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3152
line_3150:
	bra.w	line_3154
line_3152:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7cca(a6),d1
	and.l	d0,d1
	move.l	-$7e2e(a6),d0
	or.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bd6(a6),a2
	move.l	-$7e4a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e2e(a6),(a2)
	addq.l	#1,-$7e4a(a6)
line_3153:
	jsr	(PARMLIST-code).l
line_3154:
	move.l	-$7e2e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f4		; sub.l	#$f4,d1
	seq	d1
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3160
line_3157:
	moveq	#8,d0
	move.l	-$7e2e(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsl.l	d0,d1
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	or.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#3,-$7e2e(a6)
line_3158:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7cca(a6),d1
	and.l	d0,d1
	move.l	-$7e2e(a6),d0
	or.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bd6(a6),a2
	move.l	-$7e4a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e2e(a6),(a2)
	addq.l	#1,-$7e4a(a6)
line_3159:
	jsr	(PARMLIST-code).l
line_3160:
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
	beq.w	c_1a342
	jsr	(c_1a63e-code).l
	add.l	-$7e2e(a6),d0
	move.l	d0,-$7e2e(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	line_3163
c_1a342:
	movea.l	-$7bfa(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e2e(a6)
	moveq	#15,d0
	cmp.l	-$7d72(a6),d0
	bne.w	line_3163
	move.l	-$7e2e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f4		; sub.l	#$f4,d1
	seq	d1
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3163
	addq.l	#3,-$7e2e(a6)
line_3163:
	bra.w	line_3175
line_3165:
	movea.l	-$7bfa(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e2e(a6)
line_3166:
	move.l	-$7d72(a6),d1
	moveq	#17,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3172
line_3167:
	move.l	-$7d72(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	line_3170
line_3168:
	move.l	-$7e2e(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	-$7e2e(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
line_3169:
	movea.l	-$7bda(a6),a2
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	-$7cca(a6),d0
	not.l	d0
	and.l	d1,d0
	movea.l	-$7bda(a6),a2
	moveq	#2,d2
	move.l	-$7fe2(a6),d1
	lsr.l	d2,d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
line_3170:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3172
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	-$7e2e(a6),d0
	move.l	d0,-$7e2e(a6)
line_3172:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3174:
	movea.l	-$7c02(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3165
	subq.l	#1,-$7e2e(a6)
line_3175:
	bra.w	line_3115
line_3177:
	move.l	-$7e2a(a6),d0
	cmp.l	-$7e2e(a6),d0
	bge.w	line_3178
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'* Unexpected end of line',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3178:
	rts

PARMLIST:
	moveq	#0,d1
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7bce(a6),a2
	move.l	-$7d66(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e2e(a6),(a2)
line_3181:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	line_3194
line_3182:
	addq.l	#1,-$7e2e(a6)
line_3184:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_1a510
	addq.l	#1,-$7e2e(a6)
	move.l	#$80,-$7fe2(a6)
	bra.w	line_3185
c_1a510:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
line_3185:
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3186:
	movea.l	-$7bfa(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d0,-$7e2e(a6)
line_3187:
	cmpi.l	#$e5,-$7d72(a6)
	bne.w	line_3188
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,-$7e2e(a6)
line_3188:
	move.l	-$7d72(a6),-$7d62(a6)
	move.l	-$7e2e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d72(a6)
	addq.l	#1,-$7e2e(a6)
line_3189:
	movea.l	-$7c02(a6),a2
	move.l	-$7d72(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_3186
	subq.l	#1,-$7e2e(a6)
line_3190:
	cmpi.l	#$f8,-$7d62(a6)
	bge.w	c_1a5ac
	move.l	-$7d62(a6),d0
	add.l	-$7fe2(a6),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	move.l	d0,-$7fe2(a6)
	bra.w	line_3191
c_1a5ac:
	move.l	-$7d62(a6),d0
	add.l	-$7fe2(a6),d0
	dc.w	$90bc,$0000,$00f9		; sub.l	#$f9,d0
	move.l	d0,-$7fe2(a6)
line_3191:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3192:
	moveq	#63,d1
	cmp.l	-$7d72(a6),d1
	seq	d1
	cmpi.l	#$d9,-$7d72(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3182
line_3193:
	addq.l	#1,-$7e2e(a6)
line_3194:
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	movea.l	-$7bca(a6),a2
	move.l	-$7d66(a6),d2
	add.l	d2,d2
	adda.l	d2,a2
	add.l	d2,d2
	adda.l	d2,a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7d66(a6)
line_3196:
	rts
line_3197:
	bra.w	c_1a64c
c_1a638:
	move.l	(sp)+,$6c(a5)
	rts
c_1a63e:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_1a638(pc)
c_1a64c:
	addq.l	#1,-$7e2e(a6)
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	rts
line_3198:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3208
line_3202:
	tst.l	-$7e06(a6)
	bne.w	line_3205
line_3203:
	move.l	-$7e12(a6),d0
	sub.l	-$7e1a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	lea	-$7c2e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7e12(a6),-$7e06(a6)
line_3204:
	bra.w	line_3208
line_3205:
	moveq	#1,d1
	move.l	-$7e12(a6),d0
	sub.l	-$7e06(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	-$7e12(a6),-$7e06(a6)
line_3206:
	cmpi.l	#$ff,-$7d5a(a6)
	ble.w	line_3207
	lea	-$7c2e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c2e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	subi.l	#$ff,-$7d5a(a6)
	bra.w	line_3206
line_3207:
	lea	-$7c2e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d5a(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c2e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_3208:
	rts
line_3211:
	bra.w	c_1a73c
c_1a718:
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a722:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dce(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a718(pc)
c_1a73c:
	bra.w	c_1a74e
c_1a740:
	move.l	(sp)+,-$7e96(a6)
	move.l	(sp)+,-$7e22(a6)
	move.l	(sp)+,-$7dae(a6)
	rts
c_1a74e:
	moveq	#0,d0
	lea	-$7dae(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e52(a6),d0
	subq.l	#1,d0
	lea	-$7e22(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e96(a6),-(sp)
	pea	c_1a740(pc)
line_3212:
	move.l	-$7e22(a6),d0
	cmp.l	-$7dae(a6),d0
	blt.w	line_3216
line_3213:
	move.l	-$7e22(a6),d0
	add.l	-$7dae(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_1a79a
	divs.w	d1,d0
	bvs.s	c_1a79a
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_1a7a2
c_1a79a:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_1a7a2:
	move.l	d0,-$7e96(a6)
line_3214:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e96(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1a7cc
	move.l	-$7e96(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e22(a6)
	bra.w	line_3215
c_1a7cc:
	movea.l	-$7bd6(a6),a2
	move.l	-$7e96(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1a7f2
	move.l	-$7e96(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dae(a6)
	bra.w	line_3215
c_1a7f2:
	move.l	-$7e96(a6),-$7dae(a6)
	move.l	-$7dae(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7e22(a6)
line_3215:
	bra.w	line_3212
line_3216:
	movea.l	-$7bd2(a6),a2
	move.l	-$7dae(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	rts
line_3217:
	move.l	(sp)+,-$7d56(a6)
	rts
c_1a81e:
	lea	$4(sp),a1
	lea	-$7d56(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3217(pc)
	bra.w	c_1a83c
c_1a832:
	move.l	(sp)+,-$7fca(a6)
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1a83c:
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
	pea	c_1a832(pc)
line_3218:
	tst.l	-$7d56(a6)
	bne.w	line_3219
	rts
line_3219:
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3220
	moveq	#8,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#8,d0
	move.l	d0,-$7fca(a6)
line_3220:
	move.l	-$7fe2(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3221
	moveq	#4,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7fca(a6)
line_3221:
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3222
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#2,-$7fca(a6)
line_3222:
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3223
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#1,-$7fca(a6)
line_3223:
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	line_3224
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_3224:
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7d56(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_3225:
	rts
line_3226:
	move.l	(sp)+,-$7d56(a6)
	rts
c_1a938:
	lea	$4(sp),a1
	lea	-$7d56(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3226(pc)
	bra.w	c_1a956
c_1a94c:
	move.l	(sp)+,-$7fca(a6)
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1a956:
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
	pea	c_1a94c(pc)
line_3227:
	tst.l	-$7d56(a6)
	bne.w	line_3228
	rts
line_3228:
	move.l	-$7fe2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3229
	moveq	#8,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#8,d0
	move.l	d0,-$7fca(a6)
line_3229:
	move.l	-$7fe2(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3230
	moveq	#4,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,-$7fca(a6)
line_3230:
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3231
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#2,-$7fca(a6)
line_3231:
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	line_3232
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#1,-$7fca(a6)
line_3232:
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	line_3233
	move.l	#$0,-(sp)
	move.l	-$7fca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	rts
line_3233:
	move.l	-$7d56(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7eca(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c07e-code).l
	lea	$14(sp),sp
line_3234:
	rts
line_3235:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1aa5a:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3235(pc)
	bra.w	c_1aa84
c_1aa7e:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1aa84:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1aa7e(pc)
line_3236:
	jsr	(line_3462-code).l
line_3237:
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$4600		; add.l	#$4600,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3238:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1aac4:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3238(pc)
	bra.w	c_1aaee
c_1aae8:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1aaee:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1aae8(pc)
line_3239:
	jsr	(line_3462-code).l
line_3240:
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$4400		; add.l	#$4400,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3241:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1ab36:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3241(pc)
line_3242:
	jsr	(line_3462-code).l
line_3243:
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
	beq.w	line_3244
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e038		; add.l	#$e038,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3244:
	move.l	-$7ece(a6),d1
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
	beq.w	line_3245
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e018		; add.l	#$e018,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3245:
	move.l	-$7ece(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f7e(a6),d0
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
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3246
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e6c0		; add.l	#$e6c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3246:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*1 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3247:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1acbc:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3247(pc)
line_3248:
	jsr	(line_3462-code).l
line_3249:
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
	beq.w	line_3250
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e138		; add.l	#$e138,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3250:
	move.l	-$7ece(a6),d1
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
	beq.w	line_3251
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e118		; add.l	#$e118,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3251:
	move.l	-$7ece(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f7e(a6),d0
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
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3252
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e7c0		; add.l	#$e7c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3252:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*2 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3253:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1ae42:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3253(pc)
line_3254:
	jsr	(line_3462-code).l
line_3255:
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
	beq.w	line_3256
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e028		; add.l	#$e028,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3256:
	move.l	-$7ece(a6),d1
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
	beq.w	line_3257
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e008		; add.l	#$e008,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3257:
	move.l	-$7ece(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f7e(a6),d0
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
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3258
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e2c0		; add.l	#$e2c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3258:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*3 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3259:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1afc8:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3259(pc)
line_3260:
	jsr	(line_3462-code).l
line_3261:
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
	beq.w	line_3262
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e128		; add.l	#$e128,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3262:
	move.l	-$7ece(a6),d1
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
	beq.w	line_3263
	moveq	#9,d0
	move.l	-$7fb6(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$e108		; add.l	#$e108,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3263:
	move.l	-$7ece(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f7e(a6),d0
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
	move.l	-$7ec2(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	line_3264
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$e3c0		; add.l	#$e3c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3264:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*4 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3265:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1b142:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3265(pc)
line_3266:
	move.l	-$7f7e(a6),d1
	cmp.l	-$7d4e(a6),d1
	sge	d1
	move.l	-$7f7e(a6),d0
	cmp.l	-$7d52(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3269
line_3267:
	move.l	-$7d52(a6),d0
	cmp.l	-$7d4e(a6),d0
	bge.w	line_3268
	lea	-$7d4e(a6),a1
	lea	-$7d52(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
line_3268:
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3269:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*5 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3271:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1b1fa:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3271(pc)
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3272:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b22e:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3272(pc)
	bra.w	c_1b258
c_1b252:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1b258:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1b252(pc)
line_3273:
	jsr	(line_3462-code).l
line_3274:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3275
	move.l	-$7f1e(a6),-$7d52(a6)
line_3275:
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$4200		; add.l	#$4200,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3276:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1b2aa:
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
	pea	line_3276(pc)
line_3277:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3278
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3278:
	jsr	(line_3462-code).l
line_3279:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3280
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$c0c0		; add.l	#$c0c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3280:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*6 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3281:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1b34c:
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
	pea	line_3281(pc)
line_3282:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3283
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3283:
	jsr	(line_3462-code).l
line_3284:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3285
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$81c0		; add.l	#$81c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3285:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*7 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3286:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b3f6:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3286(pc)
line_3287:
	jsr	(line_3462-code).l
line_3288:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3289
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3289:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3290
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$c000		; add.l	#$c000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3290:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3291
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*8 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3291:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3292
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$c100		; add.l	#$c100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3292:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3293
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$0200		; add.l	#$200,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3293:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'*9 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3294:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b552:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3294(pc)
line_3296:
	jsr	(line_3462-code).l
line_3297:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3298
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3298:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3299
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$8000		; add.l	#$8000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3299:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3300
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3300:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3301
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$8100		; add.l	#$8100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3301:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3302
	move.l	-$7d52(a6),d0
	add.l	-$7e9a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3302:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*10 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3303:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b686:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3303(pc)
line_3305:
	jsr	(line_3462-code).l
line_3306:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3307
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3307:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3308
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3308:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3309
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$b100		; add.l	#$b100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3309:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3310
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$0a00		; add.l	#$a00,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3310:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*11 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3311:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b788:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3311(pc)
line_3313:
	jsr	(line_3462-code).l
line_3314:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3315
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3315:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3321
line_3316:
	tst.l	-$7fb6(a6)
	bge.w	line_3317
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-$7fb6(a6)
	jmp	(IMMSUB-code).l
line_3317:
	tst.l	-$7fb6(a6)
	bne.w	IMMADD
	rts

IMMADD:
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	ble.w	line_3320
	moveq	#9,d1
	move.l	-$7fb6(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5000		; add.l	#$5000,d0
	add.l	-$7e9a(a6),d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3320:
	move.l	-$7ebe(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	move.l	-$7d52(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f7e(a6),d1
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
	beq.w	line_3321
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f1a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	rts
line_3321:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3323
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$d000		; add.l	#$d000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3323:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3324
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$d0c0		; add.l	#$d0c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3324:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3325
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$d100		; add.l	#$d100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3325:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3326
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$0600		; add.l	#$600,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3326:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*12 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3327:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1b9b0:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3327(pc)
line_3329:
	jsr	(line_3462-code).l
line_3330:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3331
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3331:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3332
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$b000		; add.l	#$b000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3332:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3333
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$b0c0		; add.l	#$b0c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3333:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3334
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$0c00		; add.l	#$c00,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3334:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*13 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3335:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1bae0:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3335(pc)
line_3337:
	jsr	(line_3462-code).l
line_3338:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3339
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3339:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3345
line_3340:
	tst.l	-$7fb6(a6)
	bge.w	line_3341
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-$7fb6(a6)
	jmp	(IMMADD-code).l
line_3341:
	tst.l	-$7fb6(a6)
	bne.w	IMMSUB
	rts

IMMSUB:
	moveq	#9,d0
	cmp.l	-$7fb6(a6),d0
	ble.w	line_3344
	moveq	#9,d1
	move.l	-$7fb6(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5100		; add.l	#$5100,d0
	add.l	-$7e9a(a6),d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	jmp	(EXTENDED-code).l
line_3344:
	move.l	-$7ebe(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	move.l	-$7d52(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f7e(a6),d1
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
	beq.w	line_3345
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	neg.l	d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f1a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	rts
line_3345:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3347
	move.l	-$7f3e(a6),-$7d52(a6)
line_3347:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3348
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$9000		; add.l	#$9000,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3348:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3349
	moveq	#9,d0
	move.l	-$7d52(a6),d1
	sub.l	-$7f9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$90c0		; add.l	#$90c0,d0
	add.l	d1,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3349:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3350
	moveq	#9,d0
	move.l	-$7d4e(a6),d1
	lsl.l	d0,d1
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$9100		; add.l	#$9100,d0
	add.l	d1,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3350:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3351
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3351:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f3e(a6),d1
	seq	d1
	move.l	-$7d52(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f3e(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3352
	move.l	-$7d4e(a6),d1
	sub.l	-$7f5a(a6),d1
	moveq	#9,d0
	move.l	-$7d52(a6),d2
	sub.l	-$7f5a(a6),d2
	lsl.l	d0,d2
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$b108		; add.l	#$b108,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3352:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*14 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3353:
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1bd6c:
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
	pea	line_3353(pc)
line_3355:
	jsr	(line_3462-code).l
line_3356:
	move.l	-$7d4e(a6),d1
	sub.l	-$7f7a(a6),d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	cmp.l	d1,d0
	bne.w	line_3357
	rts
line_3357:
	move.l	-$7d4e(a6),d1
	sub.l	-$7f1a(a6),d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	cmp.l	d1,d0
	bne.w	line_3359
line_3358:
	move.l	-$7fb6(a6),d0
	tst.l	d0
	bpl.s	c_1bdca
	neg.l	d0
c_1bdca:
	moveq	#9,d1
	sub.l	d1,d0
	bgt.w	line_3359
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_3359:
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	sub.l	-$7f9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$41c0		; add.l	#$41c0,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3361:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3362
	move.l	-$7e1a(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3198-code).l
line_3362:
	jmp	(EXTENDED-code).l
line_3363:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1be3e:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3363(pc)
	bra.w	c_1be60
c_1be5a:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1be60:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1be5a(pc)
line_3364:
	jsr	(line_3462-code).l
line_3365:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3366:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3367
	move.l	-$7e1a(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3198-code).l
line_3367:
	jmp	(EXTENDED-code).l
line_3368:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1beb2:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3368(pc)
	bra.w	c_1bed4
c_1bece:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1bed4:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1bece(pc)
line_3369:
	jsr	(line_3462-code).l
line_3370:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4ec0		; add.l	#$4ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3371:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3372
	move.l	-$7e1a(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3198-code).l
line_3372:
	jmp	(EXTENDED-code).l
line_3373:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1bf26:
	lea	$4(sp),a1
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3373(pc)
	bra.w	c_1bf48
c_1bf42:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1bf48:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1bf42(pc)
line_3374:
	jsr	(line_3462-code).l
line_3375:
	move.l	-$7d4e(a6),d0
	dc.w	$d0bc,$0000,$4e80		; add.l	#$4e80,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3376:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3377
	move.l	-$7e1a(a6),d0
	sub.l	d0,-$7fb6(a6)
	jsr	(line_3198-code).l
line_3377:
	jmp	(EXTENDED-code).l
line_3378:
	move.l	#$4afc,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3379:
	move.l	#$4e75,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3380:
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1bfbe:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3380(pc)
	bra.w	c_1bfe8
c_1bfe2:
	move.l	(sp)+,-$7d52(a6)
	rts
c_1bfe8:
	moveq	#0,d0
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1bfe2(pc)
line_3381:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3382
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3382:
	jsr	(line_3462-code).l
line_3383:
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$4a00		; add.l	#$4a00,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3384:
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c036:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3384(pc)
	move.l	-$7e9a(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3385:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c07e:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3385(pc)
line_3386:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3387
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3387:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3388
	move.l	-$7f1e(a6),-$7d52(a6)
line_3388:
	jsr	(line_3462-code).l
line_3389:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f1e(a6),d0
	bne.w	line_3390
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'%'
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fb6(a6),d0
	dc.w	$d0bc,$0001,$0000		; add.l	#$10000,d0
	jsr	$1530(a5)			; BIN$
	moveq	#16,d4
	cmp.w	d1,d4
	bcc.s	c_1c10e
	sub.w	d1,d4
	ext.l	d4
	sub.l	d4,d0
	add.w	d4,d1
c_1c10e:
	jsr	$14e0(a5)			; MIRROR$
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$154c(a5)			; VAL
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7fb6(a6)
	move.l	$6c(a5),$68(a5)
line_3390:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3393
line_3391:
	move.l	-$7e9a(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1c146
	move.w	#$8000,d1
	moveq	#0,d0
c_1c146:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4880		; add.l	#$4880,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d4e(a6)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3392:
	bra.w	line_3394
line_3393:
	move.l	-$7e9a(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1c18c
	move.w	#$8000,d1
	moveq	#0,d0
c_1c18c:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4c80		; add.l	#$4c80,d0
	add.l	-$7d4e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d52(a6)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3394:
	jmp	(EXTENDED-code).l
line_3396:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c1d4:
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
	pea	line_3396(pc)
	bra.w	c_1c206
c_1c200:
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c206:
	move.l	-$7ec2(a6),d0
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c200(pc)
line_3397:
	jsr	(line_3462-code).l
line_3398:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3399
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0880		; add.l	#$880,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3399:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3400
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0180		; add.l	#$180,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3400:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*15 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3401:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c2b2:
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
	pea	line_3401(pc)
	bra.w	c_1c2e4
c_1c2de:
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c2e4:
	move.l	-$7ec2(a6),d0
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c2de(pc)
line_3402:
	jsr	(line_3462-code).l
line_3403:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3404
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$08c0		; add.l	#$8c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3404:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3405
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$01c0		; add.l	#$1c0,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3405:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*16 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3406:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c390:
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
	pea	line_3406(pc)
	bra.w	c_1c3c2
c_1c3bc:
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c3c2:
	move.l	-$7ec2(a6),d0
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c3bc(pc)
line_3407:
	jsr	(line_3462-code).l
line_3408:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3409
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3409:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3410
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3410:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*17 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3411:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1c46e:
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
	pea	line_3411(pc)
	bra.w	c_1c4a0
c_1c49a:
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c4a0:
	move.l	-$7ec2(a6),d0
	lea	-$7e9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c49a(pc)
line_3412:
	jsr	(line_3462-code).l
line_3413:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3414
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$0840		; add.l	#$840,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3414:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f9e(a6),d0
	bne.w	line_3415
	moveq	#9,d1
	move.l	-$7d4e(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	add.l	-$7d52(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
line_3415:
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'*18 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3416:
	rts
line_3418:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e9a(a6)
	rts
c_1c552:
	lea	$4(sp),a1
	lea	-$7e9a(a6),a0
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
	pea	line_3418(pc)
line_3419:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3420
	move.l	-$7f3e(a6),-$7d4e(a6)
line_3420:
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3421
	move.l	-$7f1e(a6),-$7d52(a6)
line_3421:
	jsr	(line_3462-code).l
line_3422:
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
	beq.w	line_3423
	rts
line_3423:
	move.l	-$7ece(a6),d1
	cmp.l	-$7d4e(a6),d1
	seq	d1
	move.l	-$7f7e(a6),d0
	cmp.l	-$7d52(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3445
line_3424:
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
	beq.w	line_3425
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3425:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f7e(a6),d0
	bne.w	line_3429
line_3427:
	move.l	-$7fb6(a6),d1
	ext.l	d1
	cmp.l	-$7fb6(a6),d1
	seq	d1
	move.l	-$7ebe(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3428
	move.l	-$7ec2(a6),-$7e9a(a6)
line_3428:
	tst.l	-$7fb6(a6)
	bne.w	line_3429
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_3429:
	move.l	-$7d52(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f9e(a6),d1
	seq	d1
	move.l	-$7ebe(a6),d0
	cmp.l	-$7e9a(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3445
line_3431:
	cmpi.l	#$ffffff00,-$7fb6(a6)
	sge	d1
	cmpi.l	#$ffffff08,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3432
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$d0bc,$0000,$0101		; add.l	#$101,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_3432:
	cmpi.l	#$ffffff78,-$7fb6(a6)
	sge	d1
	moveq	#-128,d0
	cmp.l	-$7fb6(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3433
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	moveq	#-128,d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_3433:
	moveq	#127,d1
	cmp.l	-$7fb6(a6),d1
	slt	d1
	cmpi.l	#$87,-$7fb6(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3434
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$007f		; add.l	#$7f,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$007f		; sub.l	#$7f,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_3434:
	cmpi.l	#$f8,-$7fb6(a6)
	sge	d1
	cmpi.l	#$100,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3435
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$100,d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_3435:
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
	beq.w	line_3437
line_3436:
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_3437:
	cmpi.l	#$ffff0000,-$7fb6(a6)
	sge	d1
	cmpi.l	#$ffff0008,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3439
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$d0bc,$0001,$0001		; add.l	#$10001,d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1b788-code).l
	lea	$14(sp),sp
	rts
line_3439:
	cmpi.l	#$fff8,-$7fb6(a6)
	sge	d1
	cmpi.l	#$10000,-$7fb6(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3440
	moveq	#9,d1
	move.l	-$7d52(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d52(a6),-(sp)
	moveq	#1,d0
	swap	d0
	sub.l	-$7fb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1bae0-code).l
	lea	$14(sp),sp
	rts
line_3440:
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
	beq.w	line_3442
line_3441:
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7d52(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	rts
line_3442:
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
	beq.w	line_3445
line_3444:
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7d52(a6),-(sp)
	jsr	(c_1b1fa-code).l
	addq.l	#4,sp
	rts
line_3445:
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
	move.l	-$7e9a(a6),d4
	dc.w	$d8bc,$0000,$0040		; add.l	#$40,d4
	moveq	#6,d5
	move.l	-$7e9a(a6),d0
	tst.l	d0
	beq.s	c_1caac
	bpl.s	c_1caaa
	moveq	#-1,d0
	bra.s	c_1caac
c_1caaa:
	moveq	#1,d0
c_1caac:
	lsl.l	d5,d0
	eor.l	d4,d0
	lsl.l	d3,d0
	add.l	-$7d4e(a6),d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp

EXTENDED:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7efe(a6),d0
	bne.w	line_3451
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3451:
	move.l	-$7d4e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d4a(a6),d0
	bne.w	line_3452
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3452:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3453
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d4a8-code).l
	addq.l	#4,sp
line_3453:
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3454
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3454:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3455
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3455:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3456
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3456:
	move.l	-$7ece(a6),d0
	cmp.l	-$7d4e(a6),d0
	bne.w	line_3457
	move.l	-$7ebe(a6),d0
	cmp.l	-$7e9a(a6),d0
	bne.w	c_1cbce
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d4a8-code).l
	addq.l	#4,sp
	bra.w	line_3457
c_1cbce:
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3457:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7efe(a6),d0
	bne.w	line_3458
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3458:
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d4a(a6),d0
	bne.w	line_3459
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
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3459:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3460
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1d4a8-code).l
	addq.l	#4,sp
line_3460:
	move.l	-$7eda(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3461
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3461:
	rts
line_3462:
	move.l	-$7d4e(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7efe(a6),d1
	seq	d1
	tst.l	-$7fb6(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3464
	move.l	-$7d4e(a6),d0
	sub.l	-$7f1a(a6),d0
	add.l	-$7f7a(a6),d0
	move.l	d0,-$7d4e(a6)
line_3464:
	move.l	-$7d52(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7efe(a6),d1
	seq	d1
	tst.l	-$7fb2(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_3465
	move.l	-$7d52(a6),d0
	sub.l	-$7f1a(a6),d0
	add.l	-$7f7a(a6),d0
	move.l	d0,-$7d52(a6)
line_3465:
	rts
line_3466:
	move.l	#$6000,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dea(a6)
	addq.l	#2,-$7e12(a6)
	rts
c_1cce6:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ccec:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cce6(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6000		; add.l	#$6000,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3467:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cd18:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3467(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6400		; add.l	#$6400,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3472:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cd44:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3472(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6500		; add.l	#$6500,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3474:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cd70:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3474(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6600		; add.l	#$6600,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3476:
	move.l	#$6700,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7e12(a6),-$7dea(a6)
	addq.l	#2,-$7e12(a6)
	rts
c_1cdb0:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cdb6:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cdb0(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6700		; add.l	#$6700,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3477:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cde2:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3477(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6800		; add.l	#$6800,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3479:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ce0e:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3479(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6900		; add.l	#$6900,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3481:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ce3a:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3481(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6a00		; add.l	#$6a00,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3483:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ce66:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3483(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6b00		; add.l	#$6b00,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3485:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1ce92:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3485(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6c00		; add.l	#$6c00,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3487:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1cebe:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3487(pc)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$6f00		; add.l	#$6f00,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	rts
line_3491:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1ceee:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3491(pc)
	bra.w	c_1cf10
c_1cf0a:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cf10:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cf0a(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1cf30
	move.l	-$7f1e(a6),-$7d52(a6)
c_1cf30:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$50c0		; add.l	#$50c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3492:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1cf56:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3492(pc)
	bra.w	c_1cf78
c_1cf72:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cf78:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cf72(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1cf98
	move.l	-$7f1e(a6),-$7d52(a6)
c_1cf98:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$51c0		; add.l	#$51c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3493:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1cfbe:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3493(pc)
	bra.w	c_1cfe0
c_1cfda:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1cfe0:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cfda(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d000
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d000:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$56c0		; add.l	#$56c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3498:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d026:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3498(pc)
	bra.w	c_1d048
c_1d042:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d048:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d042(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d068
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d068:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$57c0		; add.l	#$57c0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3499:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d08e:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3499(pc)
	bra.w	c_1d0b0
c_1d0aa:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d0b0:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d0aa(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d0d0
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d0d0:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5bc0		; add.l	#$5bc0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3503:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d0f6:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3503(pc)
	bra.w	c_1d118
c_1d112:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d118:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d112(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d138
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d138:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5cc0		; add.l	#$5cc0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3504:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d15e:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3504(pc)
	bra.w	c_1d180
c_1d17a:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d180:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d17a(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d1a0
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d1a0:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5dc0		; add.l	#$5dc0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3505:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d1c6:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3505(pc)
	bra.w	c_1d1e8
c_1d1e2:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d1e8:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d1e2(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d208
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d208:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5ec0		; add.l	#$5ec0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3506:
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	rts
c_1d22e:
	lea	$4(sp),a1
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3506(pc)
	bra.w	c_1d250
c_1d24a:
	move.l	(sp)+,-$7d4e(a6)
	rts
c_1d250:
	moveq	#0,d0
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d24a(pc)
	move.l	-$7eca(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	c_1d270
	move.l	-$7f1e(a6),-$7d52(a6)
c_1d270:
	move.l	-$7d52(a6),d0
	dc.w	$d0bc,$0000,$5fc0		; add.l	#$5fc0,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
line_3507:
	bra.w	line_3508
c_1d290:
	move.l	(sp)+,-$7c7e(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1d29a:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7c7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d290(pc)
line_3508:
	bra.w	c_1d2c2
c_1d2b8:
	move.l	(sp)+,-$7eae(a6)
	move.l	(sp)+,-$7c66(a6)
	rts
c_1d2c2:
	moveq	#0,d0
	lea	-$7c66(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7eae(a6),-(sp)
	pea	c_1d2b8(pc)
line_3509:
	moveq	#31,d0
	move.l	d0,-$7eae(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7eae(a6),d0
	bra.w	c_1d338
line_3510:
	move.l	-$7c66(a6),d0
	tst.l	d0
	beq.w	line_3511
	move.l	-$7eae(a6),d2
	lea	-$7c7e(a6),a2
	move.l	-$7c7e(a6),d0
	move.l	-$7eae(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	(a2)+,d1
	tst.l	d0
	bne.s	c_1d316
	bclr	d2,d1
	bra.s	c_1d318
c_1d316:
	bset	d2,d1
c_1d318:
	move.l	d1,-(a2)
line_3511:
	move.l	-$7c7e(a6),d0
	move.l	-$7eae(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7c66(a6)
line_3512:
	move.l	-$7eae(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7eae(a6)
c_1d338:
	cmp.l	a3,d0
	bge.w	line_3510
	movea.l	(sp)+,a3
line_3513:
	move.l	-$7c7e(a6),-$7c56(a6)
line_3514:
	move.l	-$7c56(a6),d0
	rts
line_3515:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e12(a6)
	rts
c_1d356:
	lea	$4(sp),a1
	lea	-$7e12(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3515(pc)
line_3523:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	-$7fe2(a6),d0
	beq.w	line_3524
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Structure too long',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3524:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3525
	move.l	-$7e12(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3525:
	rts
line_3526:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1d3ca:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3526(pc)
line_3527:
	move.l	-$7fe2(a6),d0
	ext.l	d0
	cmp.l	-$7fe2(a6),d0
	beq.w	line_3528
	moveq	#0,d1
	jsr	$13e4(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Structure too long',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	moveq	#1,d0
	move.l	d0,-$7d3a(a6)
line_3528:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3529
	move.l	-$7e12(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3529:
	addq.l	#2,-$7e12(a6)
line_3530:
	rts
line_3531:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1d43a:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3531(pc)
line_3532:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3533
	move.l	-$7e12(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	ext.l	d0
	move.w	d0,(a0)
line_3533:
	addq.l	#2,-$7e12(a6)
line_3534:
	rts
line_3535:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e12(a6)
	rts
c_1d472:
	lea	$4(sp),a1
	lea	-$7e12(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3535(pc)
line_3536:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3537
	move.l	-$7e12(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	move.l	d0,(a0)
line_3537:
	rts
line_3538:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_1d4a8:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3538(pc)
line_3539:
	move.l	-$7e16(a6),d0
	tst.l	d0
	beq.w	line_3540
	move.l	-$7e12(a6),d0
	movea.l	d0,a0
	move.l	-$7fe2(a6),d0
	move.l	d0,(a0)
line_3540:
	addq.l	#4,-$7e12(a6)
line_3541:
	rts
line_3542:
	move.l	(sp)+,-$7d46(a6)
	rts
c_1d4da:
	lea	$4(sp),a1
	lea	-$7d46(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3542(pc)
line_3543:
	move.l	-$7d5e(a6),d0
	tst.l	d0
	beq.w	line_3544
	movea.l	-$7c0a(a6),a2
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
	beq.w	line_3544
	move.l	-$7d42(a6),d0
	tst.l	d0
	beq.w	line_3544
	moveq	#1,d0
	move.l	d0,-$7d3e(a6)
line_3544:
	move.l	-$7d46(a6),d0
	moveq	#31,d2
	and.l	d0,d2
	movea.l	-$7bc2(a6),a2
	moveq	#5,d1
	move.l	-$7d46(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
	move.l	#$4ead,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
	move.l	-$7d46(a6),d0
	lsl.l	#2,d0
	dc.w	$d0bc,$0000,$1388		; add.l	#$1388,d0
	move.l	d0,-(sp)
	jsr	(c_1d43a-code).l
	addq.l	#4,sp
line_3545:
	rts
line_3546:
	move.l	(sp)+,-$7d02(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1d592:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3546(pc)
line_3547:
	tst.l	-$7d06(a6)
	blt.w	line_3564
line_3548:
	tst.l	-$7d02(a6)
	blt.w	line_3556
line_3549:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3550
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3550:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3551
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3551:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3552
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3552:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3553
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3553:
	tst.l	-$7e7e(a6)
	bne.w	line_3554
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3554:
	tst.l	-$7e7e(a6)
	bge.w	line_3555
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3555:
	bra.w	line_3562
line_3556:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3557
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3557:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3558
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3558:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3559
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3559:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3560
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3560:
	tst.l	-$7e7e(a6)
	bne.w	line_3561
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3561:
	tst.l	-$7e7e(a6)
	bge.w	line_3562
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3562:
	bra.w	line_3578
line_3564:
	tst.l	-$7d02(a6)
	blt.w	line_3572
line_3565:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3566
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3566:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3567
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3567:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3568
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3568:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3569
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3569:
	tst.l	-$7e7e(a6)
	bne.w	line_3570
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3570:
	tst.l	-$7e7e(a6)
	bge.w	line_3571
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3571:
	bra.w	line_3578
line_3572:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3573
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3573:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3574
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3574:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3575
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3575:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3576
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3576:
	tst.l	-$7e7e(a6)
	bne.w	line_3577
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3577:
	tst.l	-$7e7e(a6)
	bge.w	line_3578
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3578:
	rts
line_3581:
	move.l	(sp)+,-$7d02(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7fb6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1dc96:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fb2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3581(pc)
line_3582:
	tst.l	-$7d06(a6)
	blt.w	line_3599
line_3583:
	tst.l	-$7d02(a6)
	blt.w	line_3591
line_3584:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3585
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3585:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3586
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3586:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3587
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3587:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3588
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3588:
	tst.l	-$7e7e(a6)
	bne.w	line_3589
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3589:
	tst.l	-$7e7e(a6)
	bge.w	line_3590
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3590:
	bra.w	line_3597
line_3591:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3592
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3592:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3593
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3593:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3594
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3594:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3595
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3595:
	tst.l	-$7e7e(a6)
	bne.w	line_3596
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3596:
	tst.l	-$7e7e(a6)
	bge.w	line_3597
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3597:
	bra.w	line_3613
line_3599:
	tst.l	-$7d02(a6)
	blt.w	line_3607
line_3600:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3601
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3601:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3602
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3602:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3603
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3603:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3604
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3604:
	tst.l	-$7e7e(a6)
	bne.w	line_3605
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3605:
	tst.l	-$7e7e(a6)
	bge.w	line_3606
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3606:
	bra.w	line_3613
line_3607:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3608
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3608:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3609
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3609:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3610
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3610:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3611
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3611:
	tst.l	-$7e7e(a6)
	bne.w	line_3612
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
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
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3612:
	tst.l	-$7e7e(a6)
	bge.w	line_3613
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7fb6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3613:
	rts
line_3616:
	move.l	(sp)+,-$7d02(a6)
	move.l	(sp)+,-$7fb2(a6)
	move.l	(sp)+,-$7d52(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1e398:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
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
	lea	-$7d02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3616(pc)
line_3617:
	bra.w	c_1e3e2
c_1e3d4:
	move.l	(sp)+,-$7cd2(a6)
	move.l	(sp)+,-$7ce2(a6)
	move.l	(sp)+,-$7ce6(a6)
	rts
c_1e3e2:
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ce2(a6),-(sp)
	move.l	-$7cd2(a6),-(sp)
	pea	c_1e3d4(pc)
line_3618:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bge.w	c_1e412
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7ce6(a6)
	bra.w	line_3619
c_1e412:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_1fe7a-code).l
	lea	$a(sp),sp
	lea	-$7c34(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c34(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15c4(a5)			; CVI
	move.l	d0,-$7ce6(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c34(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7ce2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#4,d1
	lea	-$7c34(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_1e47a
	moveq	#0,d0
c_1e47a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7cd2(a6)
	move.l	$6c(a5),$68(a5)
line_3619:
	tst.l	-$7d02(a6)
	blt.w	line_3626
line_3620:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3621
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3621:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3622
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3622:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3623
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3623:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3624
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3624:
	tst.l	-$7e7e(a6)
	bne.w	line_3625
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7cd2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3625:
	bra.w	line_3631
line_3626:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3627
	move.l	-$7fb2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3627:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3628
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3628:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3629
	move.l	-$7fb2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3629:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3630
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3630:
	tst.l	-$7e7e(a6)
	bne.w	line_3631
	move.l	-$7fb2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	-$7ce6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fb2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3631:
	rts
line_3633:
	move.l	(sp)+,-$7d02(a6)
	move.l	(sp)+,-$7cf2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1e720:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3633(pc)
line_3634:
	tst.l	-$7d02(a6)
	blt.w	line_3642
line_3635:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3636
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3636:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3637
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3637:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3638
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3638:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3639
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3639:
	tst.l	-$7e7e(a6)
	bne.w	line_3640
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3640:
	tst.l	-$7e7e(a6)
	bge.w	line_3641
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3641:
	bra.w	line_3648
line_3642:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3643
	move.l	-$7cf2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3643:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3644
	move.l	-$7cf2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3644:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3645
	move.l	-$7cf2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3645:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3646
	move.l	-$7cf2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3646:
	tst.l	-$7e7e(a6)
	bne.w	line_3647
	move.l	-$7cf2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3647:
	tst.l	-$7e7e(a6)
	bge.w	line_3648
	move.l	-$7cf2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3648:
	rts
line_3650:
	move.l	(sp)+,-$7d02(a6)
	move.l	(sp)+,-$7cf2(a6)
	move.l	(sp)+,-$7d52(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1ea94:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d52(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cf2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d02(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3650(pc)
line_3651:
	tst.l	-$7d02(a6)
	blt.w	line_3659
line_3652:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3653
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3653:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3654
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3654:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3655
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3655:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3656
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3656:
	tst.l	-$7e7e(a6)
	bne.w	line_3657
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3657:
	tst.l	-$7e7e(a6)
	bge.w	line_3658
	move.l	-$7cf2(a6),-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3658:
	bra.w	line_3665
line_3659:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3660
	move.l	-$7cf2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3660:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3661
	move.l	-$7cf2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3661:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3662
	move.l	-$7cf2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3662:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3663
	move.l	-$7cf2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3663:
	tst.l	-$7e7e(a6)
	bne.w	line_3664
	move.l	-$7cf2(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3664:
	tst.l	-$7e7e(a6)
	bge.w	line_3665
	move.l	-$7cf2(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7cf2(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d52(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3665:
	rts
line_3667:
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7cd6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1ee08:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cd6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3667(pc)
line_3668:
	tst.l	-$7d06(a6)
	blt.w	line_3676
line_3669:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3670
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3670:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3671
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_3671:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3672
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3672:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3673
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3673:
	tst.l	-$7e7e(a6)
	bne.w	line_3674
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3674:
	tst.l	-$7e7e(a6)
	bge.w	line_3675
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3675:
	bra.w	line_3682
line_3676:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3677
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3677:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3678
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_3678:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3679
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3679:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3680
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3680:
	tst.l	-$7e7e(a6)
	bne.w	line_3681
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3681:
	tst.l	-$7e7e(a6)
	bge.w	line_3682
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3682:
	rts
line_3684:
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7cd6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1f1e0:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cd6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3684(pc)
line_3685:
	tst.l	-$7d06(a6)
	blt.w	line_3693
line_3686:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3687
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3687:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3688
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3688:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3689
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3689:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3690
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3690:
	tst.l	-$7e7e(a6)
	bne.w	line_3691
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3691:
	tst.l	-$7e7e(a6)
	bge.w	line_3692
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3692:
	bra.w	line_3699
line_3693:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3694
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3694:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3695
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3695:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3696
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3696:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3697
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3697:
	tst.l	-$7e7e(a6)
	bne.w	line_3698
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3698:
	tst.l	-$7e7e(a6)
	bge.w	line_3699
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3699:
	rts
line_3701:
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7cd6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1f554:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cd6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3701(pc)
line_3702:
	tst.l	-$7d06(a6)
	blt.w	line_3710
line_3703:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3704
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3704:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3705
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_3705:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3706
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3706:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3707
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3707:
	tst.l	-$7e7e(a6)
	bne.w	line_3708
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3708:
	tst.l	-$7e7e(a6)
	bge.w	line_3709
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3709:
	bra.w	line_3716
line_3710:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3711
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3711:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3712
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c036-code).l
	addq.l	#8,sp
line_3712:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3713
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3713:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3714
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3714:
	tst.l	-$7e7e(a6)
	bne.w	line_3715
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3715:
	tst.l	-$7e7e(a6)
	bge.w	line_3716
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3716:
	rts
line_3718:
	move.l	(sp)+,-$7d06(a6)
	move.l	(sp)+,-$7cd6(a6)
	move.l	(sp)+,-$7d4e(a6)
	move.l	(sp)+,-$7e7e(a6)
	rts
c_1f92c:
	lea	$4(sp),a1
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d4e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7cd6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3718(pc)
line_3719:
	tst.l	-$7d06(a6)
	blt.w	line_3727
line_3720:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3721
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3721:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3722
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3722:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3723
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3723:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3724
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3724:
	tst.l	-$7e7e(a6)
	bne.w	line_3725
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3725:
	tst.l	-$7e7e(a6)
	bge.w	line_3726
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3726:
	bra.w	line_3733
line_3727:
	moveq	#4,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3728
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3728:
	moveq	#3,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3729
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3729:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3730
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3730:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	line_3731
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3731:
	tst.l	-$7e7e(a6)
	bne.w	line_3732
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3732:
	tst.l	-$7e7e(a6)
	bge.w	line_3733
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ec2(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7cd6(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3733:
	rts
line_3735:
	bra.w	line_3736
c_1fc92:
	move.l	(sp)+,-$7e7e(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1fc9c:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1fc92(pc)
line_3736:
	moveq	#1,d0
	cmp.l	-$7e7e(a6),d0
	bge.w	line_3737
	move.l	-$7e7e(a6),d1
	moveq	#16,d0
	lsr.l	d1,d0
	rts
line_3737:
	tst.l	-$7e7e(a6)
	bne.w	line_3738
	moveq	#10,d0
	rts
line_3738:
	moveq	#6,d0
	rts
line_3739:
	move.l	-$7db6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f9a(a6),d0
	move.l	d0,-$7d52(a6)
	move.l	-$7f92(a6),d0
	cmp.l	-$7d52(a6),d0
	bge.w	line_3741
	move.l	-$7f9a(a6),-$7d52(a6)
line_3741:
	move.l	-$7f96(a6),d0
	cmp.l	-$7d52(a6),d0
	bne.w	line_3742
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'* Wrong array pointer'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
line_3742:
	move.l	-$7d52(a6),-(sp)
	move.l	-$7eb2(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	jsr	(c_1bd6c-code).l
	lea	$c(sp),sp
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f5a(a6),d0
	move.l	d0,-$7cfe(a6)
	move.l	-$7d52(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f3a(a6),d0
	move.l	d0,-$7cf6(a6)
line_3743:
	rts
line_3744:
	move.l	(sp)+,-$7d26(a6)
	move.l	(sp)+,-$7d2a(a6)
	rts
c_1fd6e:
	lea	$4(sp),a1
	lea	-$7d2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d26(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	line_3744(pc)
line_3747:
	tst.l	-$7d2a(a6)
	bne.w	line_3750
line_3748:
	moveq	#1,d0
	cmp.l	-$7d26(a6),d0
	bne.w	line_3749
	move.l	#$5,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_3749:
	moveq	#1,d0
	cmp.l	-$7d26(a6),d0
	bge.w	line_3750
	move.l	#$3,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_3750:
	moveq	#1,d0
	cmp.l	-$7d2a(a6),d0
	bne.w	line_3754
line_3752:
	tst.l	-$7d26(a6)
	bne.w	line_3753
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3753:
	moveq	#1,d0
	cmp.l	-$7d26(a6),d0
	bge.w	line_3754
	move.l	#$4,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_3754:
	moveq	#1,d0
	cmp.l	-$7d2a(a6),d0
	bge.w	line_3758
line_3756:
	tst.l	-$7d26(a6)
	bne.w	line_3757
	move.l	#$6,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ece(a6),-(sp)
	move.l	-$7ebe(a6),-(sp)
	jsr	(c_1c552-code).l
	lea	$14(sp),sp
line_3757:
	moveq	#1,d0
	cmp.l	-$7d26(a6),d0
	bne.w	line_3758
	move.l	#$6,-(sp)
	jsr	(c_1d4da-code).l
	addq.l	#4,sp
line_3758:
	rts
line_3760:
	bra.w	line_3761
c_1fe6a:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_1fe7a:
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
	pea	c_1fe6a(pc)
line_3761:
	tst.l	-$7d5e(a6)
	bne.w	line_3762
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3762:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_3765
line_3763:
	moveq	#0,d0
	moveq	#10,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3764:
	bra.w	line_3766
line_3765:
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
	bmi.s	c_1ff52
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_1ff52
	clr.w	d1
c_1ff52:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_3766:
	bra.w	line_3768
c_1ff62:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_1ff72:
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
	pea	c_1ff62(pc)
line_3768:
	tst.l	-$7d5e(a6)
	bne.w	line_3769
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3769:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	line_3772
line_3770:
	moveq	#0,d0
	moveq	#6,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
line_3771:
	bra.w	line_3773
line_3772:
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
	bmi.s	c_2005a
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_2005a
	clr.w	d1
c_2005a:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
line_3773:
	jsr	$1390(a5)			; END
	dc.w	$00ff
	dc.w	$ffff
c_2006e:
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
	dc.l	line_12-code
	dc.w	$000f
	dc.l	line_12-code
	dc.w	$0010
	dc.l	line_12-code
	dc.w	$0011
	dc.l	line_12-code
	dc.w	$0012
	dc.l	line_12-code
	dc.w	$0013
	dc.l	line_12-code
	dc.w	$0014
	dc.l	line_12-code
	dc.w	$0015
	dc.l	line_12-code
	dc.w	$0016
	dc.l	line_12-code
	dc.w	$0017
	dc.l	line_12-code
	dc.w	$0018
	dc.l	line_12-code
	dc.w	$0019
	dc.l	line_12-code
	dc.w	$001a
	dc.l	line_12-code
	dc.w	$001b
	dc.l	line_12-code
	dc.w	$001c
	dc.l	line_12-code
	dc.w	$001d
	dc.l	line_12-code
	dc.w	$001e
	dc.l	line_12-code
	dc.w	$001f
	dc.l	line_12-code
	dc.w	$0020
	dc.l	line_12-code
	dc.w	$0021
	dc.l	line_12-code
	dc.w	$0022
	dc.l	line_12-code
	dc.w	$0023
	dc.l	line_12-code
	dc.w	$0024
	dc.l	line_12-code
	dc.w	$0025
	dc.l	line_12-code
	dc.w	$0026
	dc.l	line_12-code
	dc.w	$0027
	dc.l	line_12-code
	dc.w	$0028
	dc.l	line_12-code
	dc.w	$0029
	dc.l	line_12-code
	dc.w	$002a
	dc.l	line_12-code
	dc.w	$002b
	dc.l	line_12-code
	dc.w	$002c
	dc.l	line_12-code
	dc.w	$002d
	dc.l	line_12-code
	dc.w	$002e
	dc.l	line_12-code
	dc.w	$002f
	dc.l	line_12-code
	dc.w	$0030
	dc.l	line_12-code
	dc.w	$0031
	dc.l	line_12-code
	dc.w	$0032
	dc.l	line_12-code
	dc.w	$0033
	dc.l	line_12-code
	dc.w	$0034
	dc.l	line_12-code
	dc.w	$0035
	dc.l	line_12-code
	dc.w	$0036
	dc.l	line_12-code
	dc.w	$0037
	dc.l	line_12-code
	dc.w	$0038
	dc.l	line_12-code
	dc.w	$0039
	dc.l	line_12-code
	dc.w	$003a
	dc.l	line_12-code
	dc.w	$003b
	dc.l	line_12-code
	dc.w	$003c
	dc.l	line_12-code
	dc.w	$003d
	dc.l	line_12-code
	dc.w	$003e
	dc.l	line_12-code
	dc.w	$003f
	dc.l	line_12-code
	dc.w	$0040
	dc.l	line_12-code
	dc.w	$0041
	dc.l	line_12-code
	dc.w	$0042
	dc.l	line_12-code
	dc.w	$0043
	dc.l	line_12-code
	dc.w	$0044
	dc.l	line_12-code
	dc.w	$0045
	dc.l	line_12-code
	dc.w	$0046
	dc.l	line_12-code
	dc.w	$0047
	dc.l	line_12-code
	dc.w	$0048
	dc.l	line_12-code
	dc.w	$0049
	dc.l	line_12-code
	dc.w	$004a
	dc.l	line_12-code
	dc.w	$004b
	dc.l	line_12-code
	dc.w	$004c
	dc.l	line_12-code
	dc.w	$004d
	dc.l	line_12-code
	dc.w	$004e
	dc.l	line_12-code
	dc.w	$004f
	dc.l	line_12-code
	dc.w	$0050
	dc.l	line_12-code
	dc.w	$0051
	dc.l	line_12-code
	dc.w	$0052
	dc.l	line_12-code
	dc.w	$0053
	dc.l	line_12-code
	dc.w	$0054
	dc.l	line_12-code
	dc.w	$0055
	dc.l	line_12-code
	dc.w	$0056
	dc.l	line_12-code
	dc.w	$0057
	dc.l	line_12-code
	dc.w	$0058
	dc.l	line_12-code
	dc.w	$0059
	dc.l	line_12-code
	dc.w	$005a
	dc.l	line_12-code
	dc.w	$005b
	dc.l	line_12-code
	dc.w	$005c
	dc.l	line_12-code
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
	dc.l	line_112-code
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
	dc.l	line_123-code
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
	dc.l	line_140-code
	dc.w	$008e
	dc.l	line_142-code
	dc.w	$008f
	dc.l	line_142-code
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
	dc.l	line_149-code
	dc.w	$0097
	dc.l	line_151-code
	dc.w	$0098
	dc.l	line_152-code
	dc.w	$0099
	dc.l	line_153-code
	dc.w	$009a
	dc.l	line_154-code
	dc.w	$009b
	dc.l	line_154-code
	dc.w	$009c
	dc.l	line_154-code
	dc.w	$009d
	dc.l	line_154-code
	dc.w	$009e
	dc.l	line_154-code
	dc.w	$009f
	dc.l	line_154-code
	dc.w	$00a0
	dc.l	line_154-code
	dc.w	$00a1
	dc.l	line_161-code
	dc.w	$00a2
	dc.l	line_162-code
	dc.w	$00a3
	dc.l	line_162-code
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
	dc.l	line_169-code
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
	dc.l	line_180-code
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
	dc.l	line_203-code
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
	dc.l	line_209-code
	dc.w	$00d4
	dc.l	line_212-code
	dc.w	$00d5
	dc.l	line_213-code
	dc.w	$00d6
	dc.l	line_214-code
	dc.w	$00d7
	dc.l	line_215-code
	dc.w	$00d8
	dc.l	line_215-code
	dc.w	$00d9
	dc.l	line_215-code
	dc.w	$00da
	dc.l	line_215-code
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
	dc.l	line_234-code
	dc.w	$00eb
	dc.l	line_234-code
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
	dc.l	line_260-code
	dc.w	$0106
	dc.l	line_260-code
	dc.w	$0107
	dc.l	line_260-code
	dc.w	$0108
	dc.l	line_260-code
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
	dc.w	$0117
	dc.l	line_279-code
	dc.w	$0118
	dc.l	line_280-code
	dc.w	$0119
	dc.l	line_280-code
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
	dc.l	line_297-code
	dc.w	$012a
	dc.l	line_298-code
	dc.w	$012b
	dc.l	line_299-code
	dc.w	$012c
	dc.l	line_300-code
	dc.w	$012d
	dc.l	line_301-code
	dc.w	$012e
	dc.l	line_301-code
	dc.w	$012f
	dc.l	line_301-code
	dc.w	$0130
	dc.l	line_301-code
	dc.w	$0131
	dc.l	line_301-code
	dc.w	$0132
	dc.l	line_301-code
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
	dc.l	CHECK01_-code
	dc.w	$0139
	dc.l	CHECK01_-code
	dc.w	$013a
	dc.l	line_314-code
	dc.w	$013b
	dc.l	line_315-code
	dc.w	$013c
	dc.l	line_316-code
	dc.w	$013d
	dc.l	line_316-code
	dc.w	$013e
	dc.l	line_316-code
	dc.w	$013f
	dc.l	line_319-code
	dc.w	$0140
	dc.l	line_320-code
	dc.w	$0141
	dc.l	line_321-code
	dc.w	$0142
	dc.l	line_321-code
	dc.w	$0143
	dc.l	line_321-code
	dc.w	$0144
	dc.l	line_324-code
	dc.w	$0145
	dc.l	line_325-code
	dc.w	$0146
	dc.l	line_326-code
	dc.w	$0147
	dc.l	line_327-code
	dc.w	$0148
	dc.l	line_328-code
	dc.w	$0149
	dc.l	line_329-code
	dc.w	$014a
	dc.l	line_329-code
	dc.w	$014b
	dc.l	line_329-code
	dc.w	$014c
	dc.l	line_329-code
	dc.w	$014d
	dc.l	line_333-code
	dc.w	$014e
	dc.l	line_334-code
	dc.w	$014f
	dc.l	line_335-code
	dc.w	$0150
	dc.l	line_336-code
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
	dc.l	line_343-code
	dc.w	$0158
	dc.l	ZEILE0-code
	dc.w	$0159
	dc.l	ZEILE0-code
	dc.w	$015a
	dc.l	ZEILE0-code
	dc.w	$015b
	dc.l	ZEILE0-code
	dc.w	$015c
	dc.l	line_348-code
	dc.w	$015d
	dc.l	line_349-code
	dc.w	$015e
	dc.l	line_350-code
	dc.w	$015f
	dc.l	line_351-code
	dc.w	$0160
	dc.l	line_352-code
	dc.w	$0161
	dc.l	line_353-code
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
	dc.l	line_360-code
	dc.w	$0169
	dc.l	line_361-code
	dc.w	$016a
	dc.l	line_362-code
	dc.w	$016b
	dc.l	line_362-code
	dc.w	$016c
	dc.l	line_362-code
	dc.w	$016d
	dc.l	line_362-code
	dc.w	$016e
	dc.l	line_362-code
	dc.w	$016f
	dc.l	line_367-code
	dc.w	$0170
	dc.l	line_368-code
	dc.w	$0171
	dc.l	line_369-code
	dc.w	$0172
	dc.l	line_370-code
	dc.w	$0173
	dc.l	line_370-code
	dc.w	$0174
	dc.l	line_370-code
	dc.w	$0175
	dc.l	line_373-code
	dc.w	$0176
	dc.l	line_374-code
	dc.w	$0177
	dc.l	line_375-code
	dc.w	$0178
	dc.l	line_376-code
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
	dc.l	line_386-code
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
	dc.l	line_396-code
	dc.w	$018d
	dc.l	line_397-code
	dc.w	$018e
	dc.l	line_398-code
	dc.w	$018f
	dc.l	line_399-code
	dc.w	$0190
	dc.l	line_400-code
	dc.w	$0191
	dc.l	line_401-code
	dc.w	$0192
	dc.l	ENDE-code
	dc.w	$0193
	dc.l	line_403-code
	dc.w	$0194
	dc.l	line_404-code
	dc.w	$0195
	dc.l	line_405-code
	dc.w	$0196
	dc.l	line_406-code
	dc.w	$0197
	dc.l	line_407-code
	dc.w	$0198
	dc.l	HILFE-code
	dc.w	$0199
	dc.l	line_409-code
	dc.w	$019a
	dc.l	line_409-code
	dc.w	$019b
	dc.l	line_409-code
	dc.w	$019c
	dc.l	line_412-code
	dc.w	$019d
	dc.l	line_413-code
	dc.w	$019e
	dc.l	line_414-code
	dc.w	$019f
	dc.l	line_415-code
	dc.w	$01a0
	dc.l	line_416-code
	dc.w	$01a1
	dc.l	line_417-code
	dc.w	$01a2
	dc.l	line_417-code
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
	dc.l	line_428-code
	dc.w	$01ae
	dc.l	line_430-code
	dc.w	$01af
	dc.l	line_431-code
	dc.w	$01b0
	dc.l	line_432-code
	dc.w	$01b1
	dc.l	line_432-code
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
	dc.l	line_439-code
	dc.w	$01b8
	dc.l	line_440-code
	dc.w	$01b9
	dc.l	line_441-code
	dc.w	$01ba
	dc.l	line_442-code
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
	dc.l	line_451-code
	dc.w	$01c5
	dc.l	line_451-code
	dc.w	$01c6
	dc.l	line_451-code
	dc.w	$01c7
	dc.l	line_455-code
	dc.w	$01c8
	dc.l	line_456-code
	dc.w	$01c9
	dc.l	line_456-code
	dc.w	$01ca
	dc.l	line_458-code
	dc.w	$01cb
	dc.l	line_459-code
	dc.w	$01cc
	dc.l	line_459-code
	dc.w	$01cd
	dc.l	line_461-code
	dc.w	$01ce
	dc.l	line_462-code
	dc.w	$01cf
	dc.l	line_462-code
	dc.w	$01d0
	dc.l	line_462-code
	dc.w	$01d1
	dc.l	line_465-code
	dc.w	$01d2
	dc.l	line_466-code
	dc.w	$01d3
	dc.l	line_467-code
	dc.w	$01d4
	dc.l	line_468-code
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
	dc.l	line_474-code
	dc.w	$01db
	dc.l	line_475-code
	dc.w	$01dc
	dc.l	line_476-code
	dc.w	$01dd
	dc.l	line_477-code
	dc.w	$01de
	dc.l	line_478-code
	dc.w	$01df
	dc.l	line_479-code
	dc.w	$01e0
	dc.l	line_480-code
	dc.w	$01e1
	dc.l	line_480-code
	dc.w	$01e2
	dc.l	line_482-code
	dc.w	$01e3
	dc.l	line_483-code
	dc.w	$01e4
	dc.l	line_484-code
	dc.w	$01e5
	dc.l	line_485-code
	dc.w	$01e6
	dc.l	line_486-code
	dc.w	$01e7
	dc.l	line_487-code
	dc.w	$01e8
	dc.l	line_488-code
	dc.w	$01e9
	dc.l	line_488-code
	dc.w	$01ea
	dc.l	line_490-code
	dc.w	$01eb
	dc.l	line_491-code
	dc.w	$01ec
	dc.l	line_492-code
	dc.w	$01ed
	dc.l	line_492-code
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
	dc.l	line_498-code
	dc.w	$01f4
	dc.l	line_500-code
	dc.w	$01f5
	dc.l	line_501-code
	dc.w	$01f6
	dc.l	line_502-code
	dc.w	$01f7
	dc.l	line_502-code
	dc.w	$01f8
	dc.l	line_504-code
	dc.w	$01f9
	dc.l	line_504-code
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
	dc.l	line_511-code
	dc.w	$0200
	dc.l	line_512-code
	dc.w	$0201
	dc.l	line_512-code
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
	dc.l	line_524-code
	dc.w	$020d
	dc.l	line_525-code
	dc.w	$020e
	dc.l	line_525-code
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
	dc.l	line_533-code
	dc.w	$0216
	dc.l	line_534-code
	dc.w	$0217
	dc.l	line_534-code
	dc.w	$0218
	dc.l	line_534-code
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
	dc.l	line_542-code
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
	dc.l	line_548-code
	dc.w	$0226
	dc.l	line_550-code
	dc.w	$0227
	dc.l	line_551-code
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
	dc.l	line_557-code
	dc.w	$022f
	dc.l	line_559-code
	dc.w	$0230
	dc.l	line_560-code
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
	dc.l	line_566-code
	dc.w	$0238
	dc.l	line_568-code
	dc.w	$0239
	dc.l	line_569-code
	dc.w	$023a
	dc.l	line_570-code
	dc.w	$023b
	dc.l	line_571-code
	dc.w	$023c
	dc.l	line_572-code
	dc.w	$023d
	dc.l	line_573-code
	dc.w	$023e
	dc.l	line_574-code
	dc.w	$023f
	dc.l	line_575-code
	dc.w	$0240
	dc.l	line_575-code
	dc.w	$0241
	dc.l	line_577-code
	dc.w	$0242
	dc.l	line_578-code
	dc.w	$0243
	dc.l	line_579-code
	dc.w	$0244
	dc.l	line_580-code
	dc.w	$0245
	dc.l	line_581-code
	dc.w	$0246
	dc.l	line_582-code
	dc.w	$0247
	dc.l	line_583-code
	dc.w	$0248
	dc.l	line_584-code
	dc.w	$0249
	dc.l	line_584-code
	dc.w	$024a
	dc.l	line_586-code
	dc.w	$024b
	dc.l	line_587-code
	dc.w	$024c
	dc.l	line_588-code
	dc.w	$024d
	dc.l	line_589-code
	dc.w	$024e
	dc.l	line_590-code
	dc.w	$024f
	dc.l	line_591-code
	dc.w	$0250
	dc.l	line_592-code
	dc.w	$0251
	dc.l	line_592-code
	dc.w	$0252
	dc.l	line_594-code
	dc.w	$0253
	dc.l	line_595-code
	dc.w	$0254
	dc.l	line_596-code
	dc.w	$0255
	dc.l	line_596-code
	dc.w	$0256
	dc.l	line_596-code
	dc.w	$0257
	dc.l	line_596-code
	dc.w	$0258
	dc.l	line_596-code
	dc.w	$0259
	dc.l	line_596-code
	dc.w	$025a
	dc.l	line_602-code
	dc.w	$025b
	dc.l	line_602-code
	dc.w	$025c
	dc.l	line_604-code
	dc.w	$025d
	dc.l	line_605-code
	dc.w	$025e
	dc.l	EXNEXT-code
	dc.w	$025f
	dc.l	EXNEXT-code
	dc.w	$0260
	dc.l	EXNEXT-code
	dc.w	$0261
	dc.l	EXNEXT-code
	dc.w	$0262
	dc.l	EXNEXT-code
	dc.w	$0263
	dc.l	EXNEXT-code
	dc.w	$0264
	dc.l	EXNEXT-code
	dc.w	$0265
	dc.l	EXNEXT-code
	dc.w	$0266
	dc.l	EXNEXT-code
	dc.w	$0267
	dc.l	line_615-code
	dc.w	$0268
	dc.l	line_616-code
	dc.w	$0269
	dc.l	line_616-code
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
	dc.l	line_623-code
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
	dc.l	line_632-code
	dc.w	$0279
	dc.l	line_633-code
	dc.w	$027a
	dc.l	line_634-code
	dc.w	$027b
	dc.l	line_635-code
	dc.w	$027c
	dc.l	line_636-code
	dc.w	$027d
	dc.l	line_636-code
	dc.w	$027e
	dc.l	line_638-code
	dc.w	$027f
	dc.l	line_639-code
	dc.w	$0280
	dc.l	line_640-code
	dc.w	$0281
	dc.l	line_640-code
	dc.w	$0282
	dc.l	line_642-code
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
	dc.l	line_648-code
	dc.w	$0289
	dc.l	line_649-code
	dc.w	$028a
	dc.l	line_650-code
	dc.w	$028b
	dc.l	line_651-code
	dc.w	$028c
	dc.l	line_652-code
	dc.w	$028d
	dc.l	line_653-code
	dc.w	$028e
	dc.l	line_654-code
	dc.w	$028f
	dc.l	line_655-code
	dc.w	$0290
	dc.l	line_656-code
	dc.w	$0291
	dc.l	line_656-code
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
	dc.l	line_665-code
	dc.w	$029b
	dc.l	line_665-code
	dc.w	$029c
	dc.l	line_668-code
	dc.w	$029d
	dc.l	line_669-code
	dc.w	$029e
	dc.l	line_670-code
	dc.w	$029f
	dc.l	line_671-code
	dc.w	$02a0
	dc.l	line_672-code
	dc.w	$02a1
	dc.l	line_672-code
	dc.w	$02a2
	dc.l	PROCIN-code
	dc.w	$02a3
	dc.l	PROCIN-code
	dc.w	$02a4
	dc.l	line_676-code
	dc.w	$02a5
	dc.l	line_677-code
	dc.w	$02a6
	dc.l	line_678-code
	dc.w	$02a7
	dc.l	line_679-code
	dc.w	$02a8
	dc.l	line_679-code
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
	dc.l	line_689-code
	dc.w	$02b2
	dc.l	line_690-code
	dc.w	$02b3
	dc.l	line_691-code
	dc.w	$02b4
	dc.l	line_691-code
	dc.w	$02b5
	dc.l	line_693-code
	dc.w	$02b6
	dc.l	line_694-code
	dc.w	$02b7
	dc.l	line_695-code
	dc.w	$02b8
	dc.l	line_695-code
	dc.w	$02b9
	dc.l	line_697-code
	dc.w	$02ba
	dc.l	line_697-code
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
	dc.l	line_709-code
	dc.w	$02c7
	dc.l	line_709-code
	dc.w	$02c8
	dc.l	line_712-code
	dc.w	$02c9
	dc.l	line_713-code
	dc.w	$02ca
	dc.l	line_714-code
	dc.w	$02cb
	dc.l	line_715-code
	dc.w	$02cc
	dc.l	line_716-code
	dc.w	$02cd
	dc.l	line_717-code
	dc.w	$02ce
	dc.l	line_718-code
	dc.w	$02cf
	dc.l	line_719-code
	dc.w	$02d0
	dc.l	line_720-code
	dc.w	$02d1
	dc.l	line_721-code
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
	dc.l	line_727-code
	dc.w	$02d8
	dc.l	line_728-code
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
	dc.l	line_733-code
	dc.w	$02df
	dc.l	line_735-code
	dc.w	$02e0
	dc.l	line_735-code
	dc.w	$02e1
	dc.l	line_737-code
	dc.w	$02e2
	dc.l	line_738-code
	dc.w	$02e3
	dc.l	line_739-code
	dc.w	$02e4
	dc.l	line_739-code
	dc.w	$02e5
	dc.l	line_741-code
	dc.w	$02e6
	dc.l	line_742-code
	dc.w	$02e7
	dc.l	line_742-code
	dc.w	$02e8
	dc.l	line_744-code
	dc.w	$02e9
	dc.l	line_745-code
	dc.w	$02ea
	dc.l	line_746-code
	dc.w	$02eb
	dc.l	line_747-code
	dc.w	$02ec
	dc.l	line_748-code
	dc.w	$02ed
	dc.l	line_748-code
	dc.w	$02ee
	dc.l	line_748-code
	dc.w	$02ef
	dc.l	line_751-code
	dc.w	$02f0
	dc.l	line_752-code
	dc.w	$02f1
	dc.l	line_753-code
	dc.w	$02f2
	dc.l	line_754-code
	dc.w	$02f3
	dc.l	line_755-code
	dc.w	$02f4
	dc.l	line_756-code
	dc.w	$02f5
	dc.l	line_757-code
	dc.w	$02f6
	dc.l	line_758-code
	dc.w	$02f7
	dc.l	line_759-code
	dc.w	$02f8
	dc.l	line_760-code
	dc.w	$02f9
	dc.l	line_761-code
	dc.w	$02fa
	dc.l	line_762-code
	dc.w	$02fb
	dc.l	line_763-code
	dc.w	$02fc
	dc.l	line_764-code
	dc.w	$02fd
	dc.l	line_765-code
	dc.w	$02fe
	dc.l	line_766-code
	dc.w	$02ff
	dc.l	line_766-code
	dc.w	$0300
	dc.l	line_768-code
	dc.w	$0301
	dc.l	line_769-code
	dc.w	$0302
	dc.l	line_770-code
	dc.w	$0303
	dc.l	line_771-code
	dc.w	$0304
	dc.l	line_772-code
	dc.w	$0305
	dc.l	line_773-code
	dc.w	$0306
	dc.l	line_774-code
	dc.w	$0307
	dc.l	line_775-code
	dc.w	$0308
	dc.l	line_775-code
	dc.w	$0309
	dc.l	line_777-code
	dc.w	$030a
	dc.l	line_778-code
	dc.w	$030b
	dc.l	line_779-code
	dc.w	$030c
	dc.l	line_779-code
	dc.w	$030d
	dc.l	line_779-code
	dc.w	$030e
	dc.l	line_782-code
	dc.w	$030f
	dc.l	line_783-code
	dc.w	$0310
	dc.l	line_783-code
	dc.w	$0311
	dc.l	line_785-code
	dc.w	$0312
	dc.l	line_786-code
	dc.w	$0313
	dc.l	line_786-code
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
	dc.l	line_793-code
	dc.w	$031b
	dc.l	line_795-code
	dc.w	$031c
	dc.l	line_795-code
	dc.w	$031d
	dc.l	line_797-code
	dc.w	$031e
	dc.l	line_798-code
	dc.w	$031f
	dc.l	line_799-code
	dc.w	$0320
	dc.l	line_800-code
	dc.w	$0321
	dc.l	line_801-code
	dc.w	$0322
	dc.l	line_802-code
	dc.w	$0323
	dc.l	line_803-code
	dc.w	$0324
	dc.l	line_804-code
	dc.w	$0325
	dc.l	line_804-code
	dc.w	$0326
	dc.l	line_804-code
	dc.w	$0327
	dc.l	line_807-code
	dc.w	$0328
	dc.l	line_807-code
	dc.w	$0329
	dc.l	line_807-code
	dc.w	$032a
	dc.l	line_810-code
	dc.w	$032b
	dc.l	line_811-code
	dc.w	$032c
	dc.l	line_812-code
	dc.w	$032d
	dc.l	line_813-code
	dc.w	$032e
	dc.l	line_814-code
	dc.w	$032f
	dc.l	line_815-code
	dc.w	$0330
	dc.l	line_816-code
	dc.w	$0331
	dc.l	line_816-code
	dc.w	$0332
	dc.l	line_818-code
	dc.w	$0333
	dc.l	line_819-code
	dc.w	$0334
	dc.l	line_820-code
	dc.w	$0335
	dc.l	line_820-code
	dc.w	$0336
	dc.l	line_822-code
	dc.w	$0337
	dc.l	line_822-code
	dc.w	$0338
	dc.l	line_822-code
	dc.w	$0339
	dc.l	line_822-code
	dc.w	$033a
	dc.l	line_822-code
	dc.w	$033b
	dc.l	line_822-code
	dc.w	$033c
	dc.l	line_822-code
	dc.w	$033d
	dc.l	line_822-code
	dc.w	$033e
	dc.l	line_822-code
	dc.w	$033f
	dc.l	line_822-code
	dc.w	$0340
	dc.l	line_832-code
	dc.w	$0341
	dc.l	line_833-code
	dc.w	$0342
	dc.l	line_834-code
	dc.w	$0343
	dc.l	line_834-code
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
	dc.l	line_842-code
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
	dc.l	line_860-code
	dc.w	$035d
	dc.l	line_861-code
	dc.w	$035e
	dc.l	line_862-code
	dc.w	$035f
	dc.l	line_863-code
	dc.w	$0360
	dc.l	line_863-code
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
	dc.l	line_870-code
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
	dc.l	line_877-code
	dc.w	$036e
	dc.l	line_878-code
	dc.w	$036f
	dc.l	line_879-code
	dc.w	$0370
	dc.l	line_880-code
	dc.w	$0371
	dc.l	line_881-code
	dc.w	$0372
	dc.l	line_881-code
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
	dc.l	line_888-code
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
	dc.l	line_895-code
	dc.w	$0380
	dc.l	line_896-code
	dc.w	$0381
	dc.l	line_897-code
	dc.w	$0382
	dc.l	line_898-code
	dc.w	$0383
	dc.l	line_898-code
	dc.w	$0384
	dc.l	line_900-code
	dc.w	$0385
	dc.l	line_900-code
	dc.w	$0386
	dc.l	line_902-code
	dc.w	$0387
	dc.l	line_903-code
	dc.w	$0388
	dc.l	line_904-code
	dc.w	$0389
	dc.l	line_905-code
	dc.w	$038a
	dc.l	line_906-code
	dc.w	$038b
	dc.l	line_907-code
	dc.w	$038c
	dc.l	line_908-code
	dc.w	$038d
	dc.l	line_909-code
	dc.w	$038e
	dc.l	line_909-code
	dc.w	$038f
	dc.l	line_911-code
	dc.w	$0390
	dc.l	line_912-code
	dc.w	$0391
	dc.l	line_913-code
	dc.w	$0392
	dc.l	line_913-code
	dc.w	$0393
	dc.l	line_915-code
	dc.w	$0394
	dc.l	line_916-code
	dc.w	$0395
	dc.l	line_916-code
	dc.w	$0396
	dc.l	line_916-code
	dc.w	$0397
	dc.l	line_916-code
	dc.w	$0398
	dc.l	line_916-code
	dc.w	$0399
	dc.l	line_916-code
	dc.w	$039a
	dc.l	line_916-code
	dc.w	$039b
	dc.l	line_916-code
	dc.w	$039c
	dc.l	line_916-code
	dc.w	$039d
	dc.l	line_916-code
	dc.w	$039e
	dc.l	line_916-code
	dc.w	$039f
	dc.l	line_916-code
	dc.w	$03a0
	dc.l	line_916-code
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
	dc.l	line_933-code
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
	dc.l	line_949-code
	dc.w	$03b6
	dc.l	line_950-code
	dc.w	$03b7
	dc.l	line_951-code
	dc.w	$03b8
	dc.l	line_952-code
	dc.w	$03b9
	dc.l	line_953-code
	dc.w	$03ba
	dc.l	line_954-code
	dc.w	$03bb
	dc.l	line_955-code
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
	dc.l	line_970-code
	dc.w	$03cc
	dc.l	line_972-code
	dc.w	$03cd
	dc.l	line_973-code
	dc.w	$03ce
	dc.l	line_974-code
	dc.w	$03cf
	dc.l	line_975-code
	dc.w	$03d0
	dc.l	line_975-code
	dc.w	$03d1
	dc.l	line_975-code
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
	dc.l	line_986-code
	dc.w	$03db
	dc.l	line_987-code
	dc.w	$03dc
	dc.l	line_988-code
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
	dc.l	line_995-code
	dc.w	$03e5
	dc.l	line_997-code
	dc.w	$03e6
	dc.l	line_998-code
	dc.w	$03e7
	dc.l	line_999-code
	dc.w	$03e8
	dc.l	line_1000-code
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
	dc.l	line_1007-code
	dc.w	$03f1
	dc.l	line_1009-code
	dc.w	$03f2
	dc.l	line_1009-code
	dc.w	$03f3
	dc.l	line_1011-code
	dc.w	$03f4
	dc.l	line_1012-code
	dc.w	$03f5
	dc.l	line_1013-code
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
	dc.l	line_1019-code
	dc.w	$03fd
	dc.l	line_1021-code
	dc.w	$03fe
	dc.l	line_1021-code
	dc.w	$03ff
	dc.l	line_1023-code
	dc.w	$0400
	dc.l	line_1024-code
	dc.w	$0401
	dc.l	line_1025-code
	dc.w	$0402
	dc.l	line_1026-code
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
	dc.l	line_1031-code
	dc.w	$0409
	dc.l	line_1033-code
	dc.w	$040a
	dc.l	line_1033-code
	dc.w	$040b
	dc.l	line_1033-code
	dc.w	$040c
	dc.l	line_1036-code
	dc.w	$040d
	dc.l	line_1037-code
	dc.w	$040e
	dc.l	line_1038-code
	dc.w	$040f
	dc.l	line_1039-code
	dc.w	$0410
	dc.l	line_1040-code
	dc.w	$0411
	dc.l	line_1041-code
	dc.w	$0412
	dc.l	line_1042-code
	dc.w	$0413
	dc.l	line_1043-code
	dc.w	$0414
	dc.l	line_1044-code
	dc.w	$0415
	dc.l	line_1045-code
	dc.w	$0416
	dc.l	line_1046-code
	dc.w	$0417
	dc.l	line_1046-code
	dc.w	$0418
	dc.l	line_1046-code
	dc.w	$0419
	dc.l	line_1049-code
	dc.w	$041a
	dc.l	line_1050-code
	dc.w	$041b
	dc.l	line_1051-code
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
	dc.l	line_1057-code
	dc.w	$0423
	dc.l	line_1057-code
	dc.w	$0424
	dc.l	line_1060-code
	dc.w	$0425
	dc.l	line_1061-code
	dc.w	$0426
	dc.l	line_1061-code
	dc.w	$0427
	dc.l	line_1063-code
	dc.w	$0428
	dc.l	line_1064-code
	dc.w	$0429
	dc.l	line_1065-code
	dc.w	$042a
	dc.l	INC2-code
	dc.w	$042b
	dc.l	INC2-code
	dc.w	$042c
	dc.l	line_1068-code
	dc.w	$042d
	dc.l	line_1068-code
	dc.w	$042e
	dc.l	line_1070-code
	dc.w	$042f
	dc.l	line_1070-code
	dc.w	$0430
	dc.l	PRINTIN-code
	dc.w	$0431
	dc.l	PRINTIN-code
	dc.w	$0432
	dc.l	line_1074-code
	dc.w	$0433
	dc.l	line_1075-code
	dc.w	$0434
	dc.l	line_1076-code
	dc.w	$0435
	dc.l	line_1077-code
	dc.w	$0436
	dc.l	line_1078-code
	dc.w	$0437
	dc.l	line_1079-code
	dc.w	$0438
	dc.l	line_1080-code
	dc.w	$0439
	dc.l	line_1081-code
	dc.w	$043a
	dc.l	line_1082-code
	dc.w	$043b
	dc.l	line_1083-code
	dc.w	$043c
	dc.l	line_1084-code
	dc.w	$043d
	dc.l	line_1085-code
	dc.w	$043e
	dc.l	line_1086-code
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
	dc.l	line_1092-code
	dc.w	$0445
	dc.l	line_1093-code
	dc.w	$0446
	dc.l	line_1094-code
	dc.w	$0447
	dc.l	line_1094-code
	dc.w	$0448
	dc.l	line_1094-code
	dc.w	$0449
	dc.l	line_1097-code
	dc.w	$044a
	dc.l	line_1098-code
	dc.w	$044b
	dc.l	line_1099-code
	dc.w	$044c
	dc.l	ENDPRINT-code
	dc.w	$044d
	dc.l	ENDPRINT-code
	dc.w	$044e
	dc.l	ENDPRINT-code
	dc.w	$044f
	dc.l	ENDPRINT-code
	dc.w	$0450
	dc.l	line_1104-code
	dc.w	$0451
	dc.l	line_1105-code
	dc.w	$0452
	dc.l	line_1106-code
	dc.w	$0453
	dc.l	line_1107-code
	dc.w	$0454
	dc.l	line_1107-code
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
	dc.l	line_1113-code
	dc.w	$045b
	dc.l	line_1115-code
	dc.w	$045c
	dc.l	line_1115-code
	dc.w	$045d
	dc.l	line_1117-code
	dc.w	$045e
	dc.l	line_1118-code
	dc.w	$045f
	dc.l	INPUTIN-code
	dc.w	$0460
	dc.l	INPUTIN-code
	dc.w	$0461
	dc.l	line_1121-code
	dc.w	$0462
	dc.l	line_1122-code
	dc.w	$0463
	dc.l	line_1123-code
	dc.w	$0464
	dc.l	line_1124-code
	dc.w	$0465
	dc.l	line_1125-code
	dc.w	$0466
	dc.l	line_1126-code
	dc.w	$0467
	dc.l	line_1127-code
	dc.w	$0468
	dc.l	line_1128-code
	dc.w	$0469
	dc.l	line_1129-code
	dc.w	$046a
	dc.l	line_1130-code
	dc.w	$046b
	dc.l	line_1131-code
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
	dc.l	line_1140-code
	dc.w	$0475
	dc.l	line_1141-code
	dc.w	$0476
	dc.l	line_1142-code
	dc.w	$0477
	dc.l	line_1143-code
	dc.w	$0478
	dc.l	line_1144-code
	dc.w	$0479
	dc.l	line_1145-code
	dc.w	$047a
	dc.l	line_1145-code
	dc.w	$047b
	dc.l	line_1147-code
	dc.w	$047c
	dc.l	line_1148-code
	dc.w	$047d
	dc.l	line_1149-code
	dc.w	$047e
	dc.l	line_1149-code
	dc.w	$047f
	dc.l	line_1151-code
	dc.w	$0480
	dc.l	line_1152-code
	dc.w	$0481
	dc.l	line_1152-code
	dc.w	$0482
	dc.l	line_1154-code
	dc.w	$0483
	dc.l	line_1155-code
	dc.w	$0484
	dc.l	line_1156-code
	dc.w	$0485
	dc.l	line_1157-code
	dc.w	$0486
	dc.l	line_1158-code
	dc.w	$0487
	dc.l	line_1159-code
	dc.w	$0488
	dc.l	line_1160-code
	dc.w	$0489
	dc.l	line_1161-code
	dc.w	$048a
	dc.l	line_1161-code
	dc.w	$048b
	dc.l	line_1163-code
	dc.w	$048c
	dc.l	line_1163-code
	dc.w	$048d
	dc.l	line_1165-code
	dc.w	$048e
	dc.l	line_1166-code
	dc.w	$048f
	dc.l	line_1167-code
	dc.w	$0490
	dc.l	line_1168-code
	dc.w	$0491
	dc.l	line_1169-code
	dc.w	$0492
	dc.l	line_1170-code
	dc.w	$0493
	dc.l	line_1171-code
	dc.w	$0494
	dc.l	line_1172-code
	dc.w	$0495
	dc.l	line_1172-code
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
	dc.l	line_1178-code
	dc.w	$049c
	dc.l	line_1180-code
	dc.w	$049d
	dc.l	line_1180-code
	dc.w	$049e
	dc.l	line_1182-code
	dc.w	$049f
	dc.l	line_1182-code
	dc.w	$04a0
	dc.l	line_1184-code
	dc.w	$04a1
	dc.l	line_1185-code
	dc.w	$04a2
	dc.l	line_1186-code
	dc.w	$04a3
	dc.l	line_1187-code
	dc.w	$04a4
	dc.l	line_1188-code
	dc.w	$04a5
	dc.l	line_1188-code
	dc.w	$04a6
	dc.l	line_1190-code
	dc.w	$04a7
	dc.l	line_1191-code
	dc.w	$04a8
	dc.l	line_1191-code
	dc.w	$04a9
	dc.l	line_1193-code
	dc.w	$04aa
	dc.l	line_1193-code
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
	dc.l	line_1202-code
	dc.w	$04b3
	dc.l	line_1203-code
	dc.w	$04b4
	dc.l	line_1204-code
	dc.w	$04b5
	dc.l	line_1205-code
	dc.w	$04b6
	dc.l	line_1205-code
	dc.w	$04b7
	dc.l	line_1205-code
	dc.w	$04b8
	dc.l	line_1208-code
	dc.w	$04b9
	dc.l	line_1208-code
	dc.w	$04ba
	dc.l	line_1210-code
	dc.w	$04bb
	dc.l	line_1211-code
	dc.w	$04bc
	dc.l	line_1211-code
	dc.w	$04bd
	dc.l	line_1213-code
	dc.w	$04be
	dc.l	line_1214-code
	dc.w	$04bf
	dc.l	line_1215-code
	dc.w	$04c0
	dc.l	line_1216-code
	dc.w	$04c1
	dc.l	line_1217-code
	dc.w	$04c2
	dc.l	line_1218-code
	dc.w	$04c3
	dc.l	line_1219-code
	dc.w	$04c4
	dc.l	line_1220-code
	dc.w	$04c5
	dc.l	line_1221-code
	dc.w	$04c6
	dc.l	line_1222-code
	dc.w	$04c7
	dc.l	line_1223-code
	dc.w	$04c8
	dc.l	line_1223-code
	dc.w	$04c9
	dc.l	line_1225-code
	dc.w	$04ca
	dc.l	line_1226-code
	dc.w	$04cb
	dc.l	line_1227-code
	dc.w	$04cc
	dc.l	line_1228-code
	dc.w	$04cd
	dc.l	line_1228-code
	dc.w	$04ce
	dc.l	line_1230-code
	dc.w	$04cf
	dc.l	line_1231-code
	dc.w	$04d0
	dc.l	line_1231-code
	dc.w	$04d1
	dc.l	LISTIN-code
	dc.w	$04d2
	dc.l	LISTIN-code
	dc.w	$04d3
	dc.l	line_1235-code
	dc.w	$04d4
	dc.l	line_1236-code
	dc.w	$04d5
	dc.l	line_1237-code
	dc.w	$04d6
	dc.l	line_1238-code
	dc.w	$04d7
	dc.l	line_1238-code
	dc.w	$04d8
	dc.l	line_1240-code
	dc.w	$04d9
	dc.l	line_1241-code
	dc.w	$04da
	dc.l	line_1242-code
	dc.w	$04db
	dc.l	line_1243-code
	dc.w	$04dc
	dc.l	line_1243-code
	dc.w	$04dd
	dc.l	line_1245-code
	dc.w	$04de
	dc.l	line_1246-code
	dc.w	$04df
	dc.l	line_1247-code
	dc.w	$04e0
	dc.l	line_1248-code
	dc.w	$04e1
	dc.l	line_1248-code
	dc.w	$04e2
	dc.l	line_1250-code
	dc.w	$04e3
	dc.l	line_1251-code
	dc.w	$04e4
	dc.l	line_1252-code
	dc.w	$04e5
	dc.l	line_1253-code
	dc.w	$04e6
	dc.l	line_1254-code
	dc.w	$04e7
	dc.l	line_1255-code
	dc.w	$04e8
	dc.l	line_1256-code
	dc.w	$04e9
	dc.l	line_1257-code
	dc.w	$04ea
	dc.l	line_1258-code
	dc.w	$04eb
	dc.l	line_1259-code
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
	dc.l	line_1265-code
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
	dc.l	line_1274-code
	dc.w	$04fb
	dc.l	line_1275-code
	dc.w	$04fc
	dc.l	line_1275-code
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
	dc.l	line_1282-code
	dc.w	$0503
	dc.l	line_1282-code
	dc.w	$0504
	dc.l	line_1284-code
	dc.w	$0505
	dc.l	line_1285-code
	dc.w	$0506
	dc.l	line_1286-code
	dc.w	$0507
	dc.l	line_1286-code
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
	dc.l	line_1302-code
	dc.w	$0518
	dc.l	line_1304-code
	dc.w	$0519
	dc.l	line_1305-code
	dc.w	$051a
	dc.l	line_1306-code
	dc.w	$051b
	dc.l	line_1307-code
	dc.w	$051c
	dc.l	line_1308-code
	dc.w	$051d
	dc.l	line_1309-code
	dc.w	$051e
	dc.l	line_1310-code
	dc.w	$051f
	dc.l	line_1311-code
	dc.w	$0520
	dc.l	line_1311-code
	dc.w	$0521
	dc.l	line_1313-code
	dc.w	$0522
	dc.l	line_1314-code
	dc.w	$0523
	dc.l	line_1315-code
	dc.w	$0524
	dc.l	line_1316-code
	dc.w	$0525
	dc.l	line_1317-code
	dc.w	$0526
	dc.l	line_1318-code
	dc.w	$0527
	dc.l	line_1318-code
	dc.w	$0528
	dc.l	line_1320-code
	dc.w	$0529
	dc.l	line_1321-code
	dc.w	$052a
	dc.l	line_1322-code
	dc.w	$052b
	dc.l	line_1323-code
	dc.w	$052c
	dc.l	line_1324-code
	dc.w	$052d
	dc.l	line_1325-code
	dc.w	$052e
	dc.l	line_1325-code
	dc.w	$052f
	dc.l	line_1327-code
	dc.w	$0530
	dc.l	line_1328-code
	dc.w	$0531
	dc.l	line_1329-code
	dc.w	$0532
	dc.l	line_1330-code
	dc.w	$0533
	dc.l	line_1330-code
	dc.w	$0534
	dc.l	line_1332-code
	dc.w	$0535
	dc.l	line_1333-code
	dc.w	$0536
	dc.l	line_1334-code
	dc.w	$0537
	dc.l	line_1335-code
	dc.w	$0538
	dc.l	line_1336-code
	dc.w	$0539
	dc.l	line_1336-code
	dc.w	$053a
	dc.l	line_1338-code
	dc.w	$053b
	dc.l	line_1338-code
	dc.w	$053c
	dc.l	line_1340-code
	dc.w	$053d
	dc.l	line_1341-code
	dc.w	$053e
	dc.l	line_1342-code
	dc.w	$053f
	dc.l	line_1343-code
	dc.w	$0540
	dc.l	line_1343-code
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
	dc.l	line_1352-code
	dc.w	$0549
	dc.l	line_1353-code
	dc.w	$054a
	dc.l	line_1354-code
	dc.w	$054b
	dc.l	line_1355-code
	dc.w	$054c
	dc.l	line_1355-code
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
	dc.l	line_1363-code
	dc.w	$0554
	dc.l	line_1364-code
	dc.w	$0555
	dc.l	line_1365-code
	dc.w	$0556
	dc.l	line_1366-code
	dc.w	$0557
	dc.l	line_1366-code
	dc.w	$0558
	dc.l	line_1366-code
	dc.w	$0559
	dc.l	line_1366-code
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
	dc.l	line_1385-code
	dc.w	$056a
	dc.l	line_1386-code
	dc.w	$056b
	dc.l	line_1387-code
	dc.w	$056c
	dc.l	line_1388-code
	dc.w	$056d
	dc.l	line_1388-code
	dc.w	$056e
	dc.l	line_1390-code
	dc.w	$056f
	dc.l	line_1391-code
	dc.w	$0570
	dc.l	line_1392-code
	dc.w	$0571
	dc.l	line_1393-code
	dc.w	$0572
	dc.l	line_1394-code
	dc.w	$0573
	dc.l	line_1395-code
	dc.w	$0574
	dc.l	line_1396-code
	dc.w	$0575
	dc.l	line_1397-code
	dc.w	$0576
	dc.l	line_1397-code
	dc.w	$0577
	dc.l	line_1399-code
	dc.w	$0578
	dc.l	line_1400-code
	dc.w	$0579
	dc.l	line_1400-code
	dc.w	$057a
	dc.l	line_1402-code
	dc.w	$057b
	dc.l	line_1403-code
	dc.w	$057c
	dc.l	line_1403-code
	dc.w	$057d
	dc.l	line_1405-code
	dc.w	$057e
	dc.l	line_1406-code
	dc.w	$057f
	dc.l	line_1407-code
	dc.w	$0580
	dc.l	line_1408-code
	dc.w	$0581
	dc.l	line_1409-code
	dc.w	$0582
	dc.l	line_1410-code
	dc.w	$0583
	dc.l	line_1410-code
	dc.w	$0584
	dc.l	line_1412-code
	dc.w	$0585
	dc.l	line_1413-code
	dc.w	$0586
	dc.l	line_1413-code
	dc.w	$0587
	dc.l	line_1415-code
	dc.w	$0588
	dc.l	line_1416-code
	dc.w	$0589
	dc.l	line_1417-code
	dc.w	$058a
	dc.l	line_1418-code
	dc.w	$058b
	dc.l	line_1419-code
	dc.w	$058c
	dc.l	line_1419-code
	dc.w	$058d
	dc.l	line_1421-code
	dc.w	$058e
	dc.l	line_1421-code
	dc.w	$058f
	dc.l	line_1423-code
	dc.w	$0590
	dc.l	line_1424-code
	dc.w	$0591
	dc.l	line_1425-code
	dc.w	$0592
	dc.l	line_1426-code
	dc.w	$0593
	dc.l	line_1426-code
	dc.w	$0594
	dc.l	line_1428-code
	dc.w	$0595
	dc.l	line_1429-code
	dc.w	$0596
	dc.l	line_1430-code
	dc.w	$0597
	dc.l	line_1431-code
	dc.w	$0598
	dc.l	line_1431-code
	dc.w	$0599
	dc.l	line_1433-code
	dc.w	$059a
	dc.l	line_1434-code
	dc.w	$059b
	dc.l	line_1435-code
	dc.w	$059c
	dc.l	line_1436-code
	dc.w	$059d
	dc.l	line_1437-code
	dc.w	$059e
	dc.l	line_1438-code
	dc.w	$059f
	dc.l	line_1439-code
	dc.w	$05a0
	dc.l	line_1440-code
	dc.w	$05a1
	dc.l	line_1440-code
	dc.w	$05a2
	dc.l	line_1442-code
	dc.w	$05a3
	dc.l	line_1442-code
	dc.w	$05a4
	dc.l	line_1444-code
	dc.w	$05a5
	dc.l	line_1445-code
	dc.w	$05a6
	dc.l	line_1446-code
	dc.w	$05a7
	dc.l	line_1447-code
	dc.w	$05a8
	dc.l	line_1448-code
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
	dc.l	line_1455-code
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
	dc.l	line_1464-code
	dc.w	$05b9
	dc.l	line_1465-code
	dc.w	$05ba
	dc.l	line_1466-code
	dc.w	$05bb
	dc.l	line_1467-code
	dc.w	$05bc
	dc.l	line_1468-code
	dc.w	$05bd
	dc.l	line_1469-code
	dc.w	$05be
	dc.l	line_1470-code
	dc.w	$05bf
	dc.l	line_1470-code
	dc.w	$05c0
	dc.l	line_1470-code
	dc.w	$05c1
	dc.l	line_1473-code
	dc.w	$05c2
	dc.l	line_1473-code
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
	dc.l	line_1484-code
	dc.w	$05ce
	dc.l	line_1484-code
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
	dc.l	line_1491-code
	dc.w	$05d5
	dc.l	line_1493-code
	dc.w	$05d6
	dc.l	line_1494-code
	dc.w	$05d7
	dc.l	line_1495-code
	dc.w	$05d8
	dc.l	line_1496-code
	dc.w	$05d9
	dc.l	line_1497-code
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
	dc.l	line_1502-code
	dc.w	$05e0
	dc.l	line_1504-code
	dc.w	$05e1
	dc.l	line_1505-code
	dc.w	$05e2
	dc.l	line_1506-code
	dc.w	$05e3
	dc.l	line_1507-code
	dc.w	$05e4
	dc.l	line_1508-code
	dc.w	$05e5
	dc.l	line_1509-code
	dc.w	$05e6
	dc.l	line_1510-code
	dc.w	$05e7
	dc.l	line_1511-code
	dc.w	$05e8
	dc.l	line_1512-code
	dc.w	$05e9
	dc.l	line_1513-code
	dc.w	$05ea
	dc.l	line_1513-code
	dc.w	$05eb
	dc.l	line_1515-code
	dc.w	$05ec
	dc.l	line_1515-code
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
	dc.l	line_1526-code
	dc.w	$05f7
	dc.l	line_1526-code
	dc.w	$05f8
	dc.l	line_1528-code
	dc.w	$05f9
	dc.l	line_1529-code
	dc.w	$05fa
	dc.l	line_1530-code
	dc.w	$05fb
	dc.l	line_1530-code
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
	dc.l	line_1537-code
	dc.w	$0602
	dc.l	line_1537-code
	dc.w	$0603
	dc.l	line_1537-code
	dc.w	$0604
	dc.l	line_1540-code
	dc.w	$0605
	dc.l	line_1541-code
	dc.w	$0606
	dc.l	line_1542-code
	dc.w	$0607
	dc.l	line_1543-code
	dc.w	$0608
	dc.l	line_1543-code
	dc.w	$0609
	dc.l	line_1543-code
	dc.w	$060a
	dc.l	NOEXIT-code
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
	dc.l	line_1554-code
	dc.w	$0613
	dc.l	line_1555-code
	dc.w	$0614
	dc.l	line_1555-code
	dc.w	$0615
	dc.l	line_1557-code
	dc.w	$0616
	dc.l	line_1557-code
	dc.w	$0617
	dc.l	line_1559-code
	dc.w	$0618
	dc.l	line_1560-code
	dc.w	$0619
	dc.l	line_1561-code
	dc.w	$061a
	dc.l	line_1562-code
	dc.w	$061b
	dc.l	line_1563-code
	dc.w	$061c
	dc.l	line_1563-code
	dc.w	$061d
	dc.l	line_1565-code
	dc.w	$061e
	dc.l	line_1565-code
	dc.w	$061f
	dc.l	line_1567-code
	dc.w	$0620
	dc.l	line_1568-code
	dc.w	$0621
	dc.l	line_1569-code
	dc.w	$0622
	dc.l	line_1569-code
	dc.w	$0623
	dc.l	line_1571-code
	dc.w	$0624
	dc.l	line_1572-code
	dc.w	$0625
	dc.l	line_1573-code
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
	dc.l	line_1579-code
	dc.w	$062c
	dc.l	line_1580-code
	dc.w	$062d
	dc.l	line_1581-code
	dc.w	$062e
	dc.l	line_1581-code
	dc.w	$062f
	dc.l	line_1583-code
	dc.w	$0630
	dc.l	line_1584-code
	dc.w	$0631
	dc.l	line_1585-code
	dc.w	$0632
	dc.l	line_1586-code
	dc.w	$0633
	dc.l	line_1587-code
	dc.w	$0634
	dc.l	line_1588-code
	dc.w	$0635
	dc.l	line_1589-code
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
	dc.l	line_1595-code
	dc.w	$063d
	dc.l	line_1595-code
	dc.w	$063e
	dc.l	line_1598-code
	dc.w	$063f
	dc.l	line_1599-code
	dc.w	$0640
	dc.l	line_1600-code
	dc.w	$0641
	dc.l	line_1601-code
	dc.w	$0642
	dc.l	line_1602-code
	dc.w	$0643
	dc.l	line_1603-code
	dc.w	$0644
	dc.l	line_1603-code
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
	dc.l	line_1615-code
	dc.w	$0650
	dc.l	line_1616-code
	dc.w	$0651
	dc.l	line_1616-code
	dc.w	$0652
	dc.l	line_1618-code
	dc.w	$0653
	dc.l	line_1619-code
	dc.w	$0654
	dc.l	line_1620-code
	dc.w	$0655
	dc.l	line_1621-code
	dc.w	$0656
	dc.l	line_1621-code
	dc.w	$0657
	dc.l	line_1623-code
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
	dc.l	line_1629-code
	dc.w	$065f
	dc.l	line_1631-code
	dc.w	$0660
	dc.l	line_1632-code
	dc.w	$0661
	dc.l	line_1632-code
	dc.w	$0662
	dc.l	line_1634-code
	dc.w	$0663
	dc.l	line_1635-code
	dc.w	$0664
	dc.l	line_1636-code
	dc.w	$0665
	dc.l	line_1637-code
	dc.w	$0666
	dc.l	line_1638-code
	dc.w	$0667
	dc.l	line_1638-code
	dc.w	$0668
	dc.l	line_1640-code
	dc.w	$0669
	dc.l	line_1641-code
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
	dc.l	line_1650-code
	dc.w	$0673
	dc.l	line_1651-code
	dc.w	$0674
	dc.l	line_1652-code
	dc.w	$0675
	dc.l	line_1653-code
	dc.w	$0676
	dc.l	line_1654-code
	dc.w	$0677
	dc.l	line_1654-code
	dc.w	$0678
	dc.l	line_1656-code
	dc.w	$0679
	dc.l	line_1656-code
	dc.w	$067a
	dc.l	line_1658-code
	dc.w	$067b
	dc.l	line_1659-code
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
	dc.l	line_1670-code
	dc.w	$0688
	dc.l	line_1672-code
	dc.w	$0689
	dc.l	line_1672-code
	dc.w	$068a
	dc.l	line_1672-code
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
	dc.l	line_1681-code
	dc.w	$0693
	dc.l	line_1683-code
	dc.w	$0694
	dc.l	line_1684-code
	dc.w	$0695
	dc.l	line_1685-code
	dc.w	$0696
	dc.l	line_1686-code
	dc.w	$0697
	dc.l	line_1687-code
	dc.w	$0698
	dc.l	line_1688-code
	dc.w	$0699
	dc.l	line_1689-code
	dc.w	$069a
	dc.l	line_1689-code
	dc.w	$069b
	dc.l	line_1691-code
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
	dc.l	line_1700-code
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
	dc.l	line_1705-code
	dc.w	$06ab
	dc.l	line_1707-code
	dc.w	$06ac
	dc.l	line_1708-code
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
	dc.l	line_1723-code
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
	dc.l	line_1735-code
	dc.w	$06c8
	dc.l	line_1736-code
	dc.w	$06c9
	dc.l	line_1736-code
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
	dc.l	line_1745-code
	dc.w	$06d3
	dc.l	line_1747-code
	dc.w	$06d4
	dc.l	line_1748-code
	dc.w	$06d5
	dc.l	line_1749-code
	dc.w	$06d6
	dc.l	line_1749-code
	dc.w	$06d7
	dc.l	line_1751-code
	dc.w	$06d8
	dc.l	line_1752-code
	dc.w	$06d9
	dc.l	line_1753-code
	dc.w	$06da
	dc.l	line_1754-code
	dc.w	$06db
	dc.l	line_1755-code
	dc.w	$06dc
	dc.l	line_1756-code
	dc.w	$06dd
	dc.l	line_1757-code
	dc.w	$06de
	dc.l	line_1758-code
	dc.w	$06df
	dc.l	line_1759-code
	dc.w	$06e0
	dc.l	line_1759-code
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
	dc.l	line_1766-code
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
	dc.l	line_1772-code
	dc.w	$06ee
	dc.l	line_1774-code
	dc.w	$06ef
	dc.l	line_1775-code
	dc.w	$06f0
	dc.l	line_1776-code
	dc.w	$06f1
	dc.l	line_1777-code
	dc.w	$06f2
	dc.l	line_1778-code
	dc.w	$06f3
	dc.l	line_1779-code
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
	dc.l	line_1786-code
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
	dc.l	line_1802-code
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
	dc.l	line_1818-code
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
	dc.l	line_1824-code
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
	dc.l	line_1838-code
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
	dc.l	line_1851-code
	dc.w	$073d
	dc.l	line_1851-code
	dc.w	$073e
	dc.l	line_1854-code
	dc.w	$073f
	dc.l	line_1854-code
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
	dc.l	line_1861-code
	dc.w	$0747
	dc.l	line_1863-code
	dc.w	$0748
	dc.l	line_1864-code
	dc.w	$0749
	dc.l	line_1864-code
	dc.w	$074a
	dc.l	line_1866-code
	dc.w	$074b
	dc.l	line_1866-code
	dc.w	$074c
	dc.l	line_1868-code
	dc.w	$074d
	dc.l	line_1869-code
	dc.w	$074e
	dc.l	line_1869-code
	dc.w	$074f
	dc.l	line_1871-code
	dc.w	$0750
	dc.l	line_1872-code
	dc.w	$0751
	dc.l	line_1872-code
	dc.w	$0752
	dc.l	line_1874-code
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
	dc.l	line_1882-code
	dc.w	$075b
	dc.l	line_1883-code
	dc.w	$075c
	dc.l	line_1884-code
	dc.w	$075d
	dc.l	line_1885-code
	dc.w	$075e
	dc.l	line_1886-code
	dc.w	$075f
	dc.l	line_1887-code
	dc.w	$0760
	dc.l	line_1888-code
	dc.w	$0761
	dc.l	line_1888-code
	dc.w	$0762
	dc.l	line_1890-code
	dc.w	$0763
	dc.l	line_1891-code
	dc.w	$0764
	dc.l	line_1892-code
	dc.w	$0765
	dc.l	line_1893-code
	dc.w	$0766
	dc.l	line_1894-code
	dc.w	$0767
	dc.l	line_1894-code
	dc.w	$0768
	dc.l	line_1896-code
	dc.w	$0769
	dc.l	line_1897-code
	dc.w	$076a
	dc.l	line_1898-code
	dc.w	$076b
	dc.l	line_1899-code
	dc.w	$076c
	dc.l	line_1900-code
	dc.w	$076d
	dc.l	line_1900-code
	dc.w	$076e
	dc.l	line_1902-code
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
	dc.l	line_1910-code
	dc.w	$0777
	dc.l	line_1911-code
	dc.w	$0778
	dc.l	line_1911-code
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
	dc.l	line_1924-code
	dc.w	$0785
	dc.l	line_1925-code
	dc.w	$0786
	dc.l	line_1926-code
	dc.w	$0787
	dc.l	line_1926-code
	dc.w	$0788
	dc.l	line_1928-code
	dc.w	$0789
	dc.l	line_1929-code
	dc.w	$078a
	dc.l	line_1930-code
	dc.w	$078b
	dc.l	line_1931-code
	dc.w	$078c
	dc.l	line_1931-code
	dc.w	$078d
	dc.l	line_1933-code
	dc.w	$078e
	dc.l	line_1934-code
	dc.w	$078f
	dc.l	line_1935-code
	dc.w	$0790
	dc.l	line_1936-code
	dc.w	$0791
	dc.l	line_1936-code
	dc.w	$0792
	dc.l	line_1938-code
	dc.w	$0793
	dc.l	line_1939-code
	dc.w	$0794
	dc.l	line_1940-code
	dc.w	$0795
	dc.l	line_1940-code
	dc.w	$0796
	dc.l	line_1940-code
	dc.w	$0797
	dc.l	line_1940-code
	dc.w	$0798
	dc.l	line_1944-code
	dc.w	$0799
	dc.l	line_1945-code
	dc.w	$079a
	dc.l	ENDCOMPI-code
	dc.w	$079b
	dc.l	ENDCOMPI-code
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
	dc.l	line_1961-code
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
	dc.l	line_1970-code
	dc.w	$07b3
	dc.l	line_1971-code
	dc.w	$07b4
	dc.l	line_1972-code
	dc.w	$07b5
	dc.l	line_1973-code
	dc.w	$07b6
	dc.l	line_1974-code
	dc.w	$07b7
	dc.l	line_1974-code
	dc.w	$07b8
	dc.l	line_1976-code
	dc.w	$07b9
	dc.l	line_1977-code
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
	dc.l	line_1985-code
	dc.w	$07c2
	dc.l	line_1986-code
	dc.w	$07c3
	dc.l	line_1986-code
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
	dc.l	line_1994-code
	dc.w	$07cc
	dc.l	line_1996-code
	dc.w	$07cd
	dc.l	line_1996-code
	dc.w	$07ce
	dc.l	line_1996-code
	dc.w	$07cf
	dc.l	line_1996-code
	dc.w	$07d0
	dc.l	line_1996-code
	dc.w	$07d1
	dc.l	line_2001-code
	dc.w	$07d2
	dc.l	line_2001-code
	dc.w	$07d3
	dc.l	line_2003-code
	dc.w	$07d4
	dc.l	line_2004-code
	dc.w	$07d5
	dc.l	line_2005-code
	dc.w	$07d6
	dc.l	line_2006-code
	dc.w	$07d7
	dc.l	line_2006-code
	dc.w	$07d8
	dc.l	line_2008-code
	dc.w	$07d9
	dc.l	line_2009-code
	dc.w	$07da
	dc.l	line_2009-code
	dc.w	$07db
	dc.l	line_2011-code
	dc.w	$07dc
	dc.l	line_2012-code
	dc.w	$07dd
	dc.l	line_2012-code
	dc.w	$07de
	dc.l	line_2014-code
	dc.w	$07df
	dc.l	CONSTANT-code
	dc.w	$07e0
	dc.l	line_2016-code
	dc.w	$07e1
	dc.l	line_2017-code
	dc.w	$07e2
	dc.l	line_2017-code
	dc.w	$07e3
	dc.l	line_2019-code
	dc.w	$07e4
	dc.l	line_2020-code
	dc.w	$07e5
	dc.l	line_2021-code
	dc.w	$07e6
	dc.l	line_2021-code
	dc.w	$07e7
	dc.l	line_2023-code
	dc.w	$07e8
	dc.l	CONSTANT_2-code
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
	dc.l	line_2030-code
	dc.w	$07f0
	dc.l	line_2032-code
	dc.w	$07f1
	dc.l	line_2033-code
	dc.w	$07f2
	dc.l	line_2034-code
	dc.w	$07f3
	dc.l	line_2035-code
	dc.w	$07f4
	dc.l	line_2036-code
	dc.w	$07f5
	dc.l	line_2037-code
	dc.w	$07f6
	dc.l	line_2038-code
	dc.w	$07f7
	dc.l	line_2039-code
	dc.w	$07f8
	dc.l	line_2040-code
	dc.w	$07f9
	dc.l	line_2041-code
	dc.w	$07fa
	dc.l	line_2042-code
	dc.w	$07fb
	dc.l	line_2042-code
	dc.w	$07fc
	dc.l	line_2044-code
	dc.w	$07fd
	dc.l	line_2045-code
	dc.w	$07fe
	dc.l	line_2046-code
	dc.w	$07ff
	dc.l	line_2047-code
	dc.w	$0800
	dc.l	line_2047-code
	dc.w	$0801
	dc.l	line_2049-code
	dc.w	$0802
	dc.l	line_2049-code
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
	dc.l	line_2057-code
	dc.w	$080a
	dc.l	line_2058-code
	dc.w	$080b
	dc.l	line_2059-code
	dc.w	$080c
	dc.l	line_2060-code
	dc.w	$080d
	dc.l	line_2060-code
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
	dc.l	line_2068-code
	dc.w	$0815
	dc.l	line_2069-code
	dc.w	$0816
	dc.l	line_2070-code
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
	dc.l	line_2076-code
	dc.w	$081e
	dc.l	line_2078-code
	dc.w	$081f
	dc.l	line_2079-code
	dc.w	$0820
	dc.l	line_2080-code
	dc.w	$0821
	dc.l	line_2081-code
	dc.w	$0822
	dc.l	line_2082-code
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
	dc.l	line_2088-code
	dc.w	$0829
	dc.l	line_2089-code
	dc.w	$082a
	dc.l	line_2090-code
	dc.w	$082b
	dc.l	line_2090-code
	dc.w	$082c
	dc.l	line_2090-code
	dc.w	$082d
	dc.l	line_2093-code
	dc.w	$082e
	dc.l	line_2094-code
	dc.w	$082f
	dc.l	line_2095-code
	dc.w	$0830
	dc.l	line_2095-code
	dc.w	$0831
	dc.l	line_2097-code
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
	dc.l	line_2103-code
	dc.w	$0838
	dc.l	line_2103-code
	dc.w	$0839
	dc.l	line_2105-code
	dc.w	$083a
	dc.l	line_2106-code
	dc.w	$083b
	dc.l	line_2107-code
	dc.w	$083c
	dc.l	line_2108-code
	dc.w	$083d
	dc.l	line_2109-code
	dc.w	$083e
	dc.l	line_2110-code
	dc.w	$083f
	dc.l	line_2111-code
	dc.w	$0840
	dc.l	line_2112-code
	dc.w	$0841
	dc.l	line_2113-code
	dc.w	$0842
	dc.l	line_2114-code
	dc.w	$0843
	dc.l	line_2115-code
	dc.w	$0844
	dc.l	line_2115-code
	dc.w	$0845
	dc.l	line_2117-code
	dc.w	$0846
	dc.l	line_2117-code
	dc.w	$0847
	dc.l	line_2119-code
	dc.w	$0848
	dc.l	line_2120-code
	dc.w	$0849
	dc.l	line_2121-code
	dc.w	$084a
	dc.l	line_2122-code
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
	dc.l	line_2129-code
	dc.w	$0853
	dc.l	line_2131-code
	dc.w	$0854
	dc.l	line_2132-code
	dc.w	$0855
	dc.l	line_2133-code
	dc.w	$0856
	dc.l	line_2134-code
	dc.w	$0857
	dc.l	line_2134-code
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
	dc.l	line_2142-code
	dc.w	$085f
	dc.l	line_2143-code
	dc.w	$0860
	dc.l	line_2144-code
	dc.w	$0861
	dc.l	line_2144-code
	dc.w	$0862
	dc.l	line_2146-code
	dc.w	$0863
	dc.l	line_2146-code
	dc.w	$0864
	dc.l	line_2148-code
	dc.w	$0865
	dc.l	line_2149-code
	dc.w	$0866
	dc.l	line_2150-code
	dc.w	$0867
	dc.l	line_2151-code
	dc.w	$0868
	dc.l	line_2151-code
	dc.w	$0869
	dc.l	line_2153-code
	dc.w	$086a
	dc.l	line_2154-code
	dc.w	$086b
	dc.l	line_2155-code
	dc.w	$086c
	dc.l	line_2156-code
	dc.w	$086d
	dc.l	line_2157-code
	dc.w	$086e
	dc.l	line_2157-code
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
	dc.l	line_2163-code
	dc.w	$0875
	dc.l	line_2165-code
	dc.w	$0876
	dc.l	line_2166-code
	dc.w	$0877
	dc.l	line_2167-code
	dc.w	$0878
	dc.l	line_2168-code
	dc.w	$0879
	dc.l	line_2169-code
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
	dc.l	line_2176-code
	dc.w	$0883
	dc.l	line_2179-code
	dc.w	$0884
	dc.l	line_2180-code
	dc.w	$0885
	dc.l	line_2181-code
	dc.w	$0886
	dc.l	line_2182-code
	dc.w	$0887
	dc.l	line_2183-code
	dc.w	$0888
	dc.l	line_2184-code
	dc.w	$0889
	dc.l	line_2185-code
	dc.w	$088a
	dc.l	line_2186-code
	dc.w	$088b
	dc.l	line_2187-code
	dc.w	$088c
	dc.l	line_2188-code
	dc.w	$088d
	dc.l	line_2189-code
	dc.w	$088e
	dc.l	line_2189-code
	dc.w	$088f
	dc.l	line_2191-code
	dc.w	$0890
	dc.l	line_2191-code
	dc.w	$0891
	dc.l	line_2193-code
	dc.w	$0892
	dc.l	line_2194-code
	dc.w	$0893
	dc.l	line_2195-code
	dc.w	$0894
	dc.l	line_2196-code
	dc.w	$0895
	dc.l	line_2197-code
	dc.w	$0896
	dc.l	line_2198-code
	dc.w	$0897
	dc.l	line_2199-code
	dc.w	$0898
	dc.l	line_2200-code
	dc.w	$0899
	dc.l	line_2200-code
	dc.w	$089a
	dc.l	line_2202-code
	dc.w	$089b
	dc.l	line_2202-code
	dc.w	$089c
	dc.l	line_2204-code
	dc.w	$089d
	dc.l	line_2205-code
	dc.w	$089e
	dc.l	line_2206-code
	dc.w	$089f
	dc.l	line_2206-code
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
	dc.l	line_2213-code
	dc.w	$08a6
	dc.l	line_2214-code
	dc.w	$08a7
	dc.l	line_2214-code
	dc.w	$08a8
	dc.l	line_2216-code
	dc.w	$08a9
	dc.l	line_2216-code
	dc.w	$08aa
	dc.l	line_2218-code
	dc.w	$08ab
	dc.l	line_2219-code
	dc.w	$08ac
	dc.l	line_2220-code
	dc.w	$08ad
	dc.l	line_2221-code
	dc.w	$08ae
	dc.l	line_2221-code
	dc.w	$08af
	dc.l	line_2223-code
	dc.w	$08b0
	dc.l	line_2224-code
	dc.w	$08b1
	dc.l	line_2225-code
	dc.w	$08b2
	dc.l	line_2226-code
	dc.w	$08b3
	dc.l	line_2227-code
	dc.w	$08b4
	dc.l	line_2228-code
	dc.w	$08b5
	dc.l	line_2229-code
	dc.w	$08b6
	dc.l	line_2230-code
	dc.w	$08b7
	dc.l	line_2231-code
	dc.w	$08b8
	dc.l	line_2232-code
	dc.w	$08b9
	dc.l	line_2232-code
	dc.w	$08ba
	dc.l	line_2234-code
	dc.w	$08bb
	dc.l	line_2234-code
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
	dc.l	line_2243-code
	dc.w	$08c4
	dc.l	line_2244-code
	dc.w	$08c5
	dc.l	line_2245-code
	dc.w	$08c6
	dc.l	CMPOK-code
	dc.w	$08c7
	dc.l	CMPOK-code
	dc.w	$08c8
	dc.l	CMPOK-code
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
	dc.l	line_2265-code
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
	dc.l	line_2273-code
	dc.w	$08e2
	dc.l	line_2274-code
	dc.w	$08e3
	dc.l	line_2275-code
	dc.w	$08e4
	dc.l	line_2276-code
	dc.w	$08e5
	dc.l	line_2277-code
	dc.w	$08e6
	dc.l	line_2278-code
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
	dc.l	line_2289-code
	dc.w	$08f3
	dc.l	line_2289-code
	dc.w	$08f4
	dc.l	line_2292-code
	dc.w	$08f5
	dc.l	line_2293-code
	dc.w	$08f6
	dc.l	line_2294-code
	dc.w	$08f7
	dc.l	line_2295-code
	dc.w	$08f8
	dc.l	line_2295-code
	dc.w	$08f9
	dc.l	line_2297-code
	dc.w	$08fa
	dc.l	line_2298-code
	dc.w	$08fb
	dc.l	line_2299-code
	dc.w	$08fc
	dc.l	line_2300-code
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
	dc.l	line_2305-code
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
	dc.l	line_2312-code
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
	dc.l	line_2316-code
	dc.w	$090f
	dc.l	line_2319-code
	dc.w	$0910
	dc.l	line_2320-code
	dc.w	$0911
	dc.l	INMULI-code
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
	dc.l	line_2327-code
	dc.w	$0918
	dc.l	line_2328-code
	dc.w	$0919
	dc.l	line_2329-code
	dc.w	$091a
	dc.l	line_2330-code
	dc.w	$091b
	dc.l	line_2331-code
	dc.w	$091c
	dc.l	line_2332-code
	dc.w	$091d
	dc.l	line_2333-code
	dc.w	$091e
	dc.l	line_2334-code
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
	dc.l	line_2340-code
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
	dc.l	line_2346-code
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
	dc.l	line_2357-code
	dc.w	$0936
	dc.l	line_2357-code
	dc.w	$0937
	dc.l	line_2359-code
	dc.w	$0938
	dc.l	line_2360-code
	dc.w	$0939
	dc.l	ENDMULI-code
	dc.w	$093a
	dc.l	ENDMULI-code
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
	dc.l	line_2372-code
	dc.w	$0945
	dc.l	line_2373-code
	dc.w	$0946
	dc.l	line_2374-code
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
	dc.l	line_2380-code
	dc.w	$094e
	dc.l	line_2380-code
	dc.w	$094f
	dc.l	line_2383-code
	dc.w	$0950
	dc.l	line_2384-code
	dc.w	$0951
	dc.l	line_2385-code
	dc.w	$0952
	dc.l	line_2386-code
	dc.w	$0953
	dc.l	line_2387-code
	dc.w	$0954
	dc.l	line_2388-code
	dc.w	$0955
	dc.l	line_2389-code
	dc.w	$0956
	dc.l	line_2390-code
	dc.w	$0957
	dc.l	line_2390-code
	dc.w	$0958
	dc.l	line_2392-code
	dc.w	$0959
	dc.l	line_2392-code
	dc.w	$095a
	dc.l	line_2394-code
	dc.w	$095b
	dc.l	line_2395-code
	dc.w	$095c
	dc.l	line_2396-code
	dc.w	$095d
	dc.l	line_2397-code
	dc.w	$095e
	dc.l	line_2397-code
	dc.w	$095f
	dc.l	line_2399-code
	dc.w	$0960
	dc.l	line_2400-code
	dc.w	$0961
	dc.l	line_2400-code
	dc.w	$0962
	dc.l	line_2402-code
	dc.w	$0963
	dc.l	line_2403-code
	dc.w	$0964
	dc.l	line_2404-code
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
	dc.l	line_2412-code
	dc.w	$096e
	dc.l	line_2414-code
	dc.w	$096f
	dc.l	line_2415-code
	dc.w	$0970
	dc.l	line_2416-code
	dc.w	$0971
	dc.l	line_2417-code
	dc.w	$0972
	dc.l	line_2418-code
	dc.w	$0973
	dc.l	line_2419-code
	dc.w	$0974
	dc.l	line_2420-code
	dc.w	$0975
	dc.l	line_2421-code
	dc.w	$0976
	dc.l	line_2421-code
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
	dc.l	line_2428-code
	dc.w	$097d
	dc.l	line_2429-code
	dc.w	$097e
	dc.l	line_2430-code
	dc.w	$097f
	dc.l	line_2431-code
	dc.w	$0980
	dc.l	line_2432-code
	dc.w	$0981
	dc.l	line_2432-code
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
	dc.l	line_2441-code
	dc.w	$098a
	dc.l	line_2442-code
	dc.w	$098b
	dc.l	line_2443-code
	dc.w	$098c
	dc.l	line_2443-code
	dc.w	$098d
	dc.l	line_2443-code
	dc.w	$098e
	dc.l	line_2443-code
	dc.w	$098f
	dc.l	line_2443-code
	dc.w	$0990
	dc.l	line_2443-code
	dc.w	$0991
	dc.l	line_2449-code
	dc.w	$0992
	dc.l	line_2450-code
	dc.w	$0993
	dc.l	line_2451-code
	dc.w	$0994
	dc.l	line_2452-code
	dc.w	$0995
	dc.l	line_2452-code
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
	dc.l	line_2463-code
	dc.w	$09a1
	dc.l	line_2465-code
	dc.w	$09a2
	dc.l	line_2466-code
	dc.w	$09a3
	dc.l	line_2467-code
	dc.w	$09a4
	dc.l	line_2467-code
	dc.w	$09a5
	dc.l	line_2467-code
	dc.w	$09a6
	dc.l	line_2467-code
	dc.w	$09a7
	dc.l	line_2471-code
	dc.w	$09a8
	dc.l	line_2472-code
	dc.w	$09a9
	dc.l	line_2473-code
	dc.w	$09aa
	dc.l	line_2474-code
	dc.w	$09ab
	dc.l	line_2474-code
	dc.w	$09ac
	dc.l	line_2476-code
	dc.w	$09ad
	dc.l	line_2477-code
	dc.w	$09ae
	dc.l	line_2478-code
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
	dc.l	line_2486-code
	dc.w	$09b8
	dc.l	line_2488-code
	dc.w	$09b9
	dc.l	line_2488-code
	dc.w	$09ba
	dc.l	line_2490-code
	dc.w	$09bb
	dc.l	line_2491-code
	dc.w	$09bc
	dc.l	line_2492-code
	dc.w	$09bd
	dc.l	line_2492-code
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
	dc.l	line_2499-code
	dc.w	$09c4
	dc.l	line_2500-code
	dc.w	$09c5
	dc.l	line_2501-code
	dc.w	$09c6
	dc.l	line_2502-code
	dc.w	$09c7
	dc.l	line_2503-code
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
	dc.l	line_2509-code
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
	dc.l	line_2515-code
	dc.w	$09d5
	dc.l	line_2517-code
	dc.w	$09d6
	dc.l	line_2518-code
	dc.w	$09d7
	dc.l	line_2519-code
	dc.w	$09d8
	dc.l	line_2520-code
	dc.w	$09d9
	dc.l	line_2520-code
	dc.w	$09da
	dc.l	line_2522-code
	dc.w	$09db
	dc.l	line_2523-code
	dc.w	$09dc
	dc.l	line_2524-code
	dc.w	$09dd
	dc.l	line_2525-code
	dc.w	$09de
	dc.l	line_2525-code
	dc.w	$09df
	dc.l	line_2527-code
	dc.w	$09e0
	dc.l	line_2527-code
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
	dc.l	line_2533-code
	dc.w	$09e7
	dc.l	line_2535-code
	dc.w	$09e8
	dc.l	line_2536-code
	dc.w	$09e9
	dc.l	line_2537-code
	dc.w	$09ea
	dc.l	line_2537-code
	dc.w	$09eb
	dc.l	line_2539-code
	dc.w	$09ec
	dc.l	line_2540-code
	dc.w	$09ed
	dc.l	line_2541-code
	dc.w	$09ee
	dc.l	line_2542-code
	dc.w	$09ef
	dc.l	line_2543-code
	dc.w	$09f0
	dc.l	line_2544-code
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
	dc.l	line_2550-code
	dc.w	$09f8
	dc.l	line_2550-code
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
	dc.l	line_2563-code
	dc.w	$0a04
	dc.l	line_2564-code
	dc.w	$0a05
	dc.l	line_2565-code
	dc.w	$0a06
	dc.l	line_2566-code
	dc.w	$0a07
	dc.l	line_2567-code
	dc.w	$0a08
	dc.l	line_2568-code
	dc.w	$0a09
	dc.l	line_2568-code
	dc.w	$0a0a
	dc.l	line_2570-code
	dc.w	$0a0b
	dc.l	line_2571-code
	dc.w	$0a0c
	dc.l	line_2572-code
	dc.w	$0a0d
	dc.l	line_2573-code
	dc.w	$0a0e
	dc.l	line_2574-code
	dc.w	$0a0f
	dc.l	line_2574-code
	dc.w	$0a10
	dc.l	line_2576-code
	dc.w	$0a11
	dc.l	line_2576-code
	dc.w	$0a12
	dc.l	line_2578-code
	dc.w	$0a13
	dc.l	line_2579-code
	dc.w	$0a14
	dc.l	line_2580-code
	dc.w	$0a15
	dc.l	line_2581-code
	dc.w	$0a16
	dc.l	line_2582-code
	dc.w	$0a17
	dc.l	line_2583-code
	dc.w	$0a18
	dc.l	line_2583-code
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
	dc.l	line_2595-code
	dc.w	$0a24
	dc.l	line_2595-code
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
	dc.l	line_2610-code
	dc.w	$0a34
	dc.l	line_2612-code
	dc.w	$0a35
	dc.l	line_2613-code
	dc.w	$0a36
	dc.l	line_2614-code
	dc.w	$0a37
	dc.l	line_2615-code
	dc.w	$0a38
	dc.l	line_2615-code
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
	dc.l	line_2621-code
	dc.w	$0a3f
	dc.l	line_2623-code
	dc.w	$0a40
	dc.l	line_2623-code
	dc.w	$0a41
	dc.l	line_2625-code
	dc.w	$0a42
	dc.l	line_2626-code
	dc.w	$0a43
	dc.l	line_2627-code
	dc.w	$0a44
	dc.l	line_2628-code
	dc.w	$0a45
	dc.l	line_2629-code
	dc.w	$0a46
	dc.l	line_2630-code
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
	dc.l	line_2640-code
	dc.w	$0a52
	dc.l	line_2642-code
	dc.w	$0a53
	dc.l	line_2643-code
	dc.w	$0a54
	dc.l	line_2644-code
	dc.w	$0a55
	dc.l	line_2645-code
	dc.w	$0a56
	dc.l	line_2646-code
	dc.w	$0a57
	dc.l	line_2646-code
	dc.w	$0a58
	dc.l	line_2648-code
	dc.w	$0a59
	dc.l	line_2649-code
	dc.w	$0a5a
	dc.l	line_2650-code
	dc.w	$0a5b
	dc.l	line_2651-code
	dc.w	$0a5c
	dc.l	line_2652-code
	dc.w	$0a5d
	dc.l	line_2653-code
	dc.w	$0a5e
	dc.l	line_2654-code
	dc.w	$0a5f
	dc.l	line_2655-code
	dc.w	$0a60
	dc.l	line_2656-code
	dc.w	$0a61
	dc.l	line_2657-code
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
	dc.l	line_2663-code
	dc.w	$0a69
	dc.l	line_2665-code
	dc.w	$0a6a
	dc.l	line_2666-code
	dc.w	$0a6b
	dc.l	line_2667-code
	dc.w	$0a6c
	dc.l	line_2668-code
	dc.w	$0a6d
	dc.l	line_2669-code
	dc.w	$0a6e
	dc.l	line_2670-code
	dc.w	$0a6f
	dc.l	line_2670-code
	dc.w	$0a70
	dc.l	line_2672-code
	dc.w	$0a71
	dc.l	line_2673-code
	dc.w	$0a72
	dc.l	line_2673-code
	dc.w	$0a73
	dc.l	line_2675-code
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
	dc.l	line_2681-code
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
	dc.l	line_2692-code
	dc.w	$0a85
	dc.l	line_2693-code
	dc.w	$0a86
	dc.l	line_2694-code
	dc.w	$0a87
	dc.l	line_2695-code
	dc.w	$0a88
	dc.l	line_2696-code
	dc.w	$0a89
	dc.l	line_2696-code
	dc.w	$0a8a
	dc.l	line_2698-code
	dc.w	$0a8b
	dc.l	line_2698-code
	dc.w	$0a8c
	dc.l	line_2700-code
	dc.w	$0a8d
	dc.l	line_2701-code
	dc.w	$0a8e
	dc.l	line_2702-code
	dc.w	$0a8f
	dc.l	line_2703-code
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
	dc.l	line_2710-code
	dc.w	$0a97
	dc.l	line_2711-code
	dc.w	$0a98
	dc.l	line_2711-code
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
	dc.l	line_2718-code
	dc.w	$0aa0
	dc.l	line_2718-code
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
	dc.l	line_2726-code
	dc.w	$0aa8
	dc.l	line_2726-code
	dc.w	$0aa9
	dc.l	line_2729-code
	dc.w	$0aaa
	dc.l	line_2730-code
	dc.w	$0aab
	dc.l	line_2731-code
	dc.w	$0aac
	dc.l	line_2732-code
	dc.w	$0aad
	dc.l	line_2733-code
	dc.w	$0aae
	dc.l	line_2734-code
	dc.w	$0aaf
	dc.l	line_2735-code
	dc.w	$0ab0
	dc.l	line_2736-code
	dc.w	$0ab1
	dc.l	line_2736-code
	dc.w	$0ab2
	dc.l	line_2738-code
	dc.w	$0ab3
	dc.l	line_2739-code
	dc.w	$0ab4
	dc.l	line_2739-code
	dc.w	$0ab5
	dc.l	line_2741-code
	dc.w	$0ab6
	dc.l	line_2742-code
	dc.w	$0ab7
	dc.l	line_2743-code
	dc.w	$0ab8
	dc.l	line_2743-code
	dc.w	$0ab9
	dc.l	line_2745-code
	dc.w	$0aba
	dc.l	line_2746-code
	dc.w	$0abb
	dc.l	line_2746-code
	dc.w	$0abc
	dc.l	line_2748-code
	dc.w	$0abd
	dc.l	line_2749-code
	dc.w	$0abe
	dc.l	line_2750-code
	dc.w	$0abf
	dc.l	line_2751-code
	dc.w	$0ac0
	dc.l	line_2752-code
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
	dc.l	line_2758-code
	dc.w	$0ac8
	dc.l	line_2760-code
	dc.w	$0ac9
	dc.l	line_2761-code
	dc.w	$0aca
	dc.l	line_2762-code
	dc.w	$0acb
	dc.l	line_2763-code
	dc.w	$0acc
	dc.l	line_2764-code
	dc.w	$0acd
	dc.l	line_2765-code
	dc.w	$0ace
	dc.l	line_2766-code
	dc.w	$0acf
	dc.l	line_2766-code
	dc.w	$0ad0
	dc.l	line_2768-code
	dc.w	$0ad1
	dc.l	line_2768-code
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
	dc.l	line_2776-code
	dc.w	$0ad9
	dc.l	line_2777-code
	dc.w	$0ada
	dc.l	line_2778-code
	dc.w	$0adb
	dc.l	line_2779-code
	dc.w	$0adc
	dc.l	line_2780-code
	dc.w	$0add
	dc.l	line_2780-code
	dc.w	$0ade
	dc.l	line_2782-code
	dc.w	$0adf
	dc.l	line_2783-code
	dc.w	$0ae0
	dc.l	line_2784-code
	dc.w	$0ae1
	dc.l	line_2785-code
	dc.w	$0ae2
	dc.l	line_2786-code
	dc.w	$0ae3
	dc.l	line_2786-code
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
	dc.l	line_2793-code
	dc.w	$0aeb
	dc.l	line_2795-code
	dc.w	$0aec
	dc.l	line_2796-code
	dc.w	$0aed
	dc.l	line_2797-code
	dc.w	$0aee
	dc.l	line_2798-code
	dc.w	$0aef
	dc.l	line_2799-code
	dc.w	$0af0
	dc.l	line_2799-code
	dc.w	$0af1
	dc.l	line_2801-code
	dc.w	$0af2
	dc.l	line_2802-code
	dc.w	$0af3
	dc.l	line_2803-code
	dc.w	$0af4
	dc.l	line_2804-code
	dc.w	$0af5
	dc.l	line_2804-code
	dc.w	$0af6
	dc.l	line_2806-code
	dc.w	$0af7
	dc.l	line_2807-code
	dc.w	$0af8
	dc.l	line_2808-code
	dc.w	$0af9
	dc.l	line_2809-code
	dc.w	$0afa
	dc.l	line_2810-code
	dc.w	$0afb
	dc.l	line_2811-code
	dc.w	$0afc
	dc.l	line_2811-code
	dc.w	$0afd
	dc.l	line_2813-code
	dc.w	$0afe
	dc.l	line_2814-code
	dc.w	$0aff
	dc.l	line_2815-code
	dc.w	$0b00
	dc.l	line_2816-code
	dc.w	$0b01
	dc.l	line_2817-code
	dc.w	$0b02
	dc.l	line_2818-code
	dc.w	$0b03
	dc.l	line_2819-code
	dc.w	$0b04
	dc.l	line_2819-code
	dc.w	$0b05
	dc.l	line_2821-code
	dc.w	$0b06
	dc.l	line_2822-code
	dc.w	$0b07
	dc.l	line_2823-code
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
	dc.l	line_2828-code
	dc.w	$0b0e
	dc.l	line_2828-code
	dc.w	$0b0f
	dc.l	line_2831-code
	dc.w	$0b10
	dc.l	line_2832-code
	dc.w	$0b11
	dc.l	line_2833-code
	dc.w	$0b12
	dc.l	line_2834-code
	dc.w	$0b13
	dc.l	line_2835-code
	dc.w	$0b14
	dc.l	line_2836-code
	dc.w	$0b15
	dc.l	line_2836-code
	dc.w	$0b16
	dc.l	line_2838-code
	dc.w	$0b17
	dc.l	line_2839-code
	dc.w	$0b18
	dc.l	line_2840-code
	dc.w	$0b19
	dc.l	line_2841-code
	dc.w	$0b1a
	dc.l	line_2842-code
	dc.w	$0b1b
	dc.l	line_2842-code
	dc.w	$0b1c
	dc.l	line_2844-code
	dc.w	$0b1d
	dc.l	line_2845-code
	dc.w	$0b1e
	dc.l	line_2846-code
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
	dc.l	line_2857-code
	dc.w	$0b2b
	dc.l	line_2859-code
	dc.w	$0b2c
	dc.l	line_2859-code
	dc.w	$0b2d
	dc.l	line_2861-code
	dc.w	$0b2e
	dc.l	line_2861-code
	dc.w	$0b2f
	dc.l	line_2863-code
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
	dc.l	line_2870-code
	dc.w	$0b37
	dc.l	line_2871-code
	dc.w	$0b38
	dc.l	line_2871-code
	dc.w	$0b39
	dc.l	line_2873-code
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
	dc.l	line_2878-code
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
	dc.l	line_2891-code
	dc.w	$0b4d
	dc.l	line_2893-code
	dc.w	$0b4e
	dc.l	line_2894-code
	dc.w	$0b4f
	dc.l	line_2895-code
	dc.w	$0b50
	dc.l	line_2896-code
	dc.w	$0b51
	dc.l	line_2897-code
	dc.w	$0b52
	dc.l	line_2898-code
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
	dc.l	line_2907-code
	dc.w	$0b5c
	dc.l	line_2908-code
	dc.w	$0b5d
	dc.l	line_2908-code
	dc.w	$0b5e
	dc.l	line_2910-code
	dc.w	$0b5f
	dc.l	line_2911-code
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
	dc.l	line_2918-code
	dc.w	$0b67
	dc.l	line_2919-code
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
	dc.l	line_2926-code
	dc.w	$0b6f
	dc.l	line_2927-code
	dc.w	$0b70
	dc.l	line_2928-code
	dc.w	$0b71
	dc.l	line_2928-code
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
	dc.l	line_2936-code
	dc.w	$0b79
	dc.l	line_2936-code
	dc.w	$0b7a
	dc.l	line_2936-code
	dc.w	$0b7b
	dc.l	line_2939-code
	dc.w	$0b7c
	dc.l	line_2940-code
	dc.w	$0b7d
	dc.l	line_2941-code
	dc.w	$0b7e
	dc.l	line_2942-code
	dc.w	$0b7f
	dc.l	line_2943-code
	dc.w	$0b80
	dc.l	line_2944-code
	dc.w	$0b81
	dc.l	line_2945-code
	dc.w	$0b82
	dc.l	line_2946-code
	dc.w	$0b83
	dc.l	line_2946-code
	dc.w	$0b84
	dc.l	line_2948-code
	dc.w	$0b85
	dc.l	line_2949-code
	dc.w	$0b86
	dc.l	line_2950-code
	dc.w	$0b87
	dc.l	line_2951-code
	dc.w	$0b88
	dc.l	line_2951-code
	dc.w	$0b89
	dc.l	line_2953-code
	dc.w	$0b8a
	dc.l	line_2954-code
	dc.w	$0b8b
	dc.l	line_2955-code
	dc.w	$0b8c
	dc.l	line_2956-code
	dc.w	$0b8d
	dc.l	line_2956-code
	dc.w	$0b8e
	dc.l	line_2958-code
	dc.w	$0b8f
	dc.l	line_2959-code
	dc.w	$0b90
	dc.l	line_2960-code
	dc.w	$0b91
	dc.l	line_2961-code
	dc.w	$0b92
	dc.l	line_2961-code
	dc.w	$0b93
	dc.l	line_2963-code
	dc.w	$0b94
	dc.l	line_2964-code
	dc.w	$0b95
	dc.l	line_2965-code
	dc.w	$0b96
	dc.l	line_2966-code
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
	dc.l	line_2973-code
	dc.w	$0b9e
	dc.l	line_2974-code
	dc.w	$0b9f
	dc.l	line_2975-code
	dc.w	$0ba0
	dc.l	line_2975-code
	dc.w	$0ba1
	dc.l	line_2977-code
	dc.w	$0ba2
	dc.l	line_2977-code
	dc.w	$0ba3
	dc.l	line_2979-code
	dc.w	$0ba4
	dc.l	line_2980-code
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
	dc.l	line_2986-code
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
	dc.l	line_2991-code
	dc.w	$0bb1
	dc.l	line_2993-code
	dc.w	$0bb2
	dc.l	line_2994-code
	dc.w	$0bb3
	dc.l	line_2994-code
	dc.w	$0bb4
	dc.l	line_2996-code
	dc.w	$0bb5
	dc.l	line_2997-code
	dc.w	$0bb6
	dc.l	line_2998-code
	dc.w	$0bb7
	dc.l	line_2999-code
	dc.w	$0bb8
	dc.l	line_3000-code
	dc.w	$0bb9
	dc.l	line_3001-code
	dc.w	$0bba
	dc.l	line_3002-code
	dc.w	$0bbb
	dc.l	line_3003-code
	dc.w	$0bbc
	dc.l	line_3004-code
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
	dc.l	line_3011-code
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
	dc.l	line_3019-code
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
	dc.l	line_3028-code
	dc.w	$0bd5
	dc.l	line_3029-code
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
	dc.l	line_3034-code
	dc.w	$0bdc
	dc.l	line_3036-code
	dc.w	$0bdd
	dc.l	line_3036-code
	dc.w	$0bde
	dc.l	line_3036-code
	dc.w	$0bdf
	dc.l	line_3039-code
	dc.w	$0be0
	dc.l	line_3040-code
	dc.w	$0be1
	dc.l	line_3041-code
	dc.w	$0be2
	dc.l	line_3042-code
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
	dc.l	line_3057-code
	dc.w	$0bf2
	dc.l	line_3058-code
	dc.w	$0bf3
	dc.l	line_3059-code
	dc.w	$0bf4
	dc.l	line_3060-code
	dc.w	$0bf5
	dc.l	line_3060-code
	dc.w	$0bf6
	dc.l	line_3060-code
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
	dc.l	line_3068-code
	dc.w	$0bfe
	dc.l	line_3070-code
	dc.w	$0bff
	dc.l	line_3070-code
	dc.w	$0c00
	dc.l	line_3072-code
	dc.w	$0c01
	dc.l	line_3073-code
	dc.w	$0c02
	dc.l	line_3074-code
	dc.w	$0c03
	dc.l	line_3075-code
	dc.w	$0c04
	dc.l	line_3076-code
	dc.w	$0c05
	dc.l	line_3077-code
	dc.w	$0c06
	dc.l	line_3078-code
	dc.w	$0c07
	dc.l	line_3079-code
	dc.w	$0c08
	dc.l	line_3080-code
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
	dc.l	line_3087-code
	dc.w	$0c10
	dc.l	line_3088-code
	dc.w	$0c11
	dc.l	line_3089-code
	dc.w	$0c12
	dc.l	line_3090-code
	dc.w	$0c13
	dc.l	line_3091-code
	dc.w	$0c14
	dc.l	line_3092-code
	dc.w	$0c15
	dc.l	line_3092-code
	dc.w	$0c16
	dc.l	line_3092-code
	dc.w	$0c17
	dc.l	line_3092-code
	dc.w	$0c18
	dc.l	line_3092-code
	dc.w	$0c19
	dc.l	line_3092-code
	dc.w	$0c1a
	dc.l	line_3092-code
	dc.w	$0c1b
	dc.l	line_3092-code
	dc.w	$0c1c
	dc.l	line_3092-code
	dc.w	$0c1d
	dc.l	line_3092-code
	dc.w	$0c1e
	dc.l	line_3092-code
	dc.w	$0c1f
	dc.l	line_3092-code
	dc.w	$0c20
	dc.l	line_3092-code
	dc.w	$0c21
	dc.l	line_3092-code
	dc.w	$0c22
	dc.l	line_3092-code
	dc.w	$0c23
	dc.l	line_3092-code
	dc.w	$0c24
	dc.l	line_3092-code
	dc.w	$0c25
	dc.l	line_3092-code
	dc.w	$0c26
	dc.l	line_3092-code
	dc.w	$0c27
	dc.l	line_3092-code
	dc.w	$0c28
	dc.l	line_3092-code
	dc.w	$0c29
	dc.l	line_3092-code
	dc.w	$0c2a
	dc.l	line_3092-code
	dc.w	$0c2b
	dc.l	line_3115-code
	dc.w	$0c2c
	dc.l	line_3116-code
	dc.w	$0c2d
	dc.l	line_3117-code
	dc.w	$0c2e
	dc.l	line_3118-code
	dc.w	$0c2f
	dc.l	line_3119-code
	dc.w	$0c30
	dc.l	line_3120-code
	dc.w	$0c31
	dc.l	line_3120-code
	dc.w	$0c32
	dc.l	line_3122-code
	dc.w	$0c33
	dc.l	line_3123-code
	dc.w	$0c34
	dc.l	line_3124-code
	dc.w	$0c35
	dc.l	line_3125-code
	dc.w	$0c36
	dc.l	line_3126-code
	dc.w	$0c37
	dc.l	line_3127-code
	dc.w	$0c38
	dc.l	line_3127-code
	dc.w	$0c39
	dc.l	line_3129-code
	dc.w	$0c3a
	dc.l	line_3129-code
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
	dc.l	line_3135-code
	dc.w	$0c41
	dc.l	line_3137-code
	dc.w	$0c42
	dc.l	line_3138-code
	dc.w	$0c43
	dc.l	line_3139-code
	dc.w	$0c44
	dc.l	line_3140-code
	dc.w	$0c45
	dc.l	line_3141-code
	dc.w	$0c46
	dc.l	line_3141-code
	dc.w	$0c47
	dc.l	line_3143-code
	dc.w	$0c48
	dc.l	line_3144-code
	dc.w	$0c49
	dc.l	line_3144-code
	dc.w	$0c4a
	dc.l	line_3144-code
	dc.w	$0c4b
	dc.l	line_3147-code
	dc.w	$0c4c
	dc.l	line_3148-code
	dc.w	$0c4d
	dc.l	line_3149-code
	dc.w	$0c4e
	dc.l	line_3150-code
	dc.w	$0c4f
	dc.l	line_3150-code
	dc.w	$0c50
	dc.l	line_3152-code
	dc.w	$0c51
	dc.l	line_3153-code
	dc.w	$0c52
	dc.l	line_3154-code
	dc.w	$0c53
	dc.l	line_3154-code
	dc.w	$0c54
	dc.l	line_3154-code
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
	dc.l	line_3160-code
	dc.w	$0c5b
	dc.l	line_3163-code
	dc.w	$0c5c
	dc.l	line_3163-code
	dc.w	$0c5d
	dc.l	line_3165-code
	dc.w	$0c5e
	dc.l	line_3166-code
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
	dc.l	line_3172-code
	dc.w	$0c66
	dc.l	line_3174-code
	dc.w	$0c67
	dc.l	line_3175-code
	dc.w	$0c68
	dc.l	line_3175-code
	dc.w	$0c69
	dc.l	line_3177-code
	dc.w	$0c6a
	dc.l	line_3178-code
	dc.w	$0c6b
	dc.l	PARMLIST-code
	dc.w	$0c6c
	dc.l	PARMLIST-code
	dc.w	$0c6d
	dc.l	line_3181-code
	dc.w	$0c6e
	dc.l	line_3182-code
	dc.w	$0c6f
	dc.l	line_3182-code
	dc.w	$0c70
	dc.l	line_3184-code
	dc.w	$0c71
	dc.l	line_3185-code
	dc.w	$0c72
	dc.l	line_3186-code
	dc.w	$0c73
	dc.l	line_3187-code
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
	dc.l	line_3194-code
	dc.w	$0c7c
	dc.l	line_3196-code
	dc.w	$0c7d
	dc.l	line_3197-code
	dc.w	$0c7e
	dc.l	line_3198-code
	dc.w	$0c7f
	dc.l	line_3198-code
	dc.w	$0c80
	dc.l	line_3198-code
	dc.w	$0c81
	dc.l	line_3198-code
	dc.w	$0c82
	dc.l	line_3202-code
	dc.w	$0c83
	dc.l	line_3203-code
	dc.w	$0c84
	dc.l	line_3204-code
	dc.w	$0c85
	dc.l	line_3205-code
	dc.w	$0c86
	dc.l	line_3206-code
	dc.w	$0c87
	dc.l	line_3207-code
	dc.w	$0c88
	dc.l	line_3208-code
	dc.w	$0c89
	dc.l	line_3208-code
	dc.w	$0c8a
	dc.l	line_3208-code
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
	dc.l	line_3244-code
	dc.w	$0cad
	dc.l	line_3245-code
	dc.w	$0cae
	dc.l	line_3246-code
	dc.w	$0caf
	dc.l	line_3247-code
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
	dc.l	line_3271-code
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
	dc.l	line_3278-code
	dc.w	$0ccf
	dc.l	line_3279-code
	dc.w	$0cd0
	dc.l	line_3280-code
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
	dc.l	line_3294-code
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
	dc.l	line_3302-code
	dc.w	$0ce7
	dc.l	line_3303-code
	dc.w	$0ce8
	dc.l	line_3303-code
	dc.w	$0ce9
	dc.l	line_3305-code
	dc.w	$0cea
	dc.l	line_3306-code
	dc.w	$0ceb
	dc.l	line_3307-code
	dc.w	$0cec
	dc.l	line_3308-code
	dc.w	$0ced
	dc.l	line_3309-code
	dc.w	$0cee
	dc.l	line_3310-code
	dc.w	$0cef
	dc.l	line_3311-code
	dc.w	$0cf0
	dc.l	line_3311-code
	dc.w	$0cf1
	dc.l	line_3313-code
	dc.w	$0cf2
	dc.l	line_3314-code
	dc.w	$0cf3
	dc.l	line_3315-code
	dc.w	$0cf4
	dc.l	line_3316-code
	dc.w	$0cf5
	dc.l	line_3317-code
	dc.w	$0cf6
	dc.l	IMMADD-code
	dc.w	$0cf7
	dc.l	IMMADD-code
	dc.w	$0cf8
	dc.l	line_3320-code
	dc.w	$0cf9
	dc.l	line_3321-code
	dc.w	$0cfa
	dc.l	line_3321-code
	dc.w	$0cfb
	dc.l	line_3323-code
	dc.w	$0cfc
	dc.l	line_3324-code
	dc.w	$0cfd
	dc.l	line_3325-code
	dc.w	$0cfe
	dc.l	line_3326-code
	dc.w	$0cff
	dc.l	line_3327-code
	dc.w	$0d00
	dc.l	line_3327-code
	dc.w	$0d01
	dc.l	line_3329-code
	dc.w	$0d02
	dc.l	line_3330-code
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
	dc.l	line_3335-code
	dc.w	$0d09
	dc.l	line_3337-code
	dc.w	$0d0a
	dc.l	line_3338-code
	dc.w	$0d0b
	dc.l	line_3339-code
	dc.w	$0d0c
	dc.l	line_3340-code
	dc.w	$0d0d
	dc.l	line_3341-code
	dc.w	$0d0e
	dc.l	IMMSUB-code
	dc.w	$0d0f
	dc.l	IMMSUB-code
	dc.w	$0d10
	dc.l	line_3344-code
	dc.w	$0d11
	dc.l	line_3345-code
	dc.w	$0d12
	dc.l	line_3345-code
	dc.w	$0d13
	dc.l	line_3347-code
	dc.w	$0d14
	dc.l	line_3348-code
	dc.w	$0d15
	dc.l	line_3349-code
	dc.w	$0d16
	dc.l	line_3350-code
	dc.w	$0d17
	dc.l	line_3351-code
	dc.w	$0d18
	dc.l	line_3352-code
	dc.w	$0d19
	dc.l	line_3353-code
	dc.w	$0d1a
	dc.l	line_3353-code
	dc.w	$0d1b
	dc.l	line_3355-code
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
	dc.l	line_3364-code
	dc.w	$0d25
	dc.l	line_3365-code
	dc.w	$0d26
	dc.l	line_3366-code
	dc.w	$0d27
	dc.l	line_3367-code
	dc.w	$0d28
	dc.l	line_3368-code
	dc.w	$0d29
	dc.l	line_3369-code
	dc.w	$0d2a
	dc.l	line_3370-code
	dc.w	$0d2b
	dc.l	line_3371-code
	dc.w	$0d2c
	dc.l	line_3372-code
	dc.w	$0d2d
	dc.l	line_3373-code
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
	dc.l	line_3380-code
	dc.w	$0d35
	dc.l	line_3381-code
	dc.w	$0d36
	dc.l	line_3382-code
	dc.w	$0d37
	dc.l	line_3383-code
	dc.w	$0d38
	dc.l	line_3384-code
	dc.w	$0d39
	dc.l	line_3385-code
	dc.w	$0d3a
	dc.l	line_3386-code
	dc.w	$0d3b
	dc.l	line_3387-code
	dc.w	$0d3c
	dc.l	line_3388-code
	dc.w	$0d3d
	dc.l	line_3389-code
	dc.w	$0d3e
	dc.l	line_3390-code
	dc.w	$0d3f
	dc.l	line_3391-code
	dc.w	$0d40
	dc.l	line_3392-code
	dc.w	$0d41
	dc.l	line_3393-code
	dc.w	$0d42
	dc.l	line_3394-code
	dc.w	$0d43
	dc.l	line_3394-code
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
	dc.l	line_3404-code
	dc.w	$0d4d
	dc.l	line_3405-code
	dc.w	$0d4e
	dc.l	line_3406-code
	dc.w	$0d4f
	dc.l	line_3407-code
	dc.w	$0d50
	dc.l	line_3408-code
	dc.w	$0d51
	dc.l	line_3409-code
	dc.w	$0d52
	dc.l	line_3410-code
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
	dc.l	line_3416-code
	dc.w	$0d5a
	dc.l	line_3418-code
	dc.w	$0d5b
	dc.l	line_3419-code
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
	dc.l	line_3425-code
	dc.w	$0d63
	dc.l	line_3427-code
	dc.w	$0d64
	dc.l	line_3428-code
	dc.w	$0d65
	dc.l	line_3429-code
	dc.w	$0d66
	dc.l	line_3429-code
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
	dc.l	line_3437-code
	dc.w	$0d6f
	dc.l	line_3439-code
	dc.w	$0d70
	dc.l	line_3440-code
	dc.w	$0d71
	dc.l	line_3441-code
	dc.w	$0d72
	dc.l	line_3442-code
	dc.w	$0d73
	dc.l	line_3442-code
	dc.w	$0d74
	dc.l	line_3444-code
	dc.w	$0d75
	dc.l	line_3445-code
	dc.w	$0d76
	dc.l	line_3445-code
	dc.w	$0d77
	dc.l	line_3445-code
	dc.w	$0d78
	dc.l	line_3445-code
	dc.w	$0d79
	dc.l	EXTENDED-code
	dc.w	$0d7a
	dc.l	EXTENDED-code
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
	dc.l	line_3462-code
	dc.w	$0d88
	dc.l	line_3464-code
	dc.w	$0d89
	dc.l	line_3465-code
	dc.w	$0d8a
	dc.l	line_3466-code
	dc.w	$0d8b
	dc.l	line_3467-code
	dc.w	$0d8c
	dc.l	line_3467-code
	dc.w	$0d8d
	dc.l	line_3467-code
	dc.w	$0d8e
	dc.l	line_3467-code
	dc.w	$0d8f
	dc.l	line_3467-code
	dc.w	$0d90
	dc.l	line_3472-code
	dc.w	$0d91
	dc.l	line_3472-code
	dc.w	$0d92
	dc.l	line_3474-code
	dc.w	$0d93
	dc.l	line_3474-code
	dc.w	$0d94
	dc.l	line_3476-code
	dc.w	$0d95
	dc.l	line_3477-code
	dc.w	$0d96
	dc.l	line_3477-code
	dc.w	$0d97
	dc.l	line_3479-code
	dc.w	$0d98
	dc.l	line_3479-code
	dc.w	$0d99
	dc.l	line_3481-code
	dc.w	$0d9a
	dc.l	line_3481-code
	dc.w	$0d9b
	dc.l	line_3483-code
	dc.w	$0d9c
	dc.l	line_3483-code
	dc.w	$0d9d
	dc.l	line_3485-code
	dc.w	$0d9e
	dc.l	line_3485-code
	dc.w	$0d9f
	dc.l	line_3487-code
	dc.w	$0da0
	dc.l	line_3487-code
	dc.w	$0da1
	dc.l	line_3487-code
	dc.w	$0da2
	dc.l	line_3487-code
	dc.w	$0da3
	dc.l	line_3491-code
	dc.w	$0da4
	dc.l	line_3492-code
	dc.w	$0da5
	dc.l	line_3493-code
	dc.w	$0da6
	dc.l	line_3493-code
	dc.w	$0da7
	dc.l	line_3493-code
	dc.w	$0da8
	dc.l	line_3493-code
	dc.w	$0da9
	dc.l	line_3493-code
	dc.w	$0daa
	dc.l	line_3498-code
	dc.w	$0dab
	dc.l	line_3499-code
	dc.w	$0dac
	dc.l	line_3499-code
	dc.w	$0dad
	dc.l	line_3499-code
	dc.w	$0dae
	dc.l	line_3499-code
	dc.w	$0daf
	dc.l	line_3503-code
	dc.w	$0db0
	dc.l	line_3504-code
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
	dc.l	line_3513-code
	dc.w	$0dba
	dc.l	line_3514-code
	dc.w	$0dbb
	dc.l	line_3515-code
	dc.w	$0dbc
	dc.l	line_3515-code
	dc.w	$0dbd
	dc.l	line_3515-code
	dc.w	$0dbe
	dc.l	line_3515-code
	dc.w	$0dbf
	dc.l	line_3515-code
	dc.w	$0dc0
	dc.l	line_3515-code
	dc.w	$0dc1
	dc.l	line_3515-code
	dc.w	$0dc2
	dc.l	line_3515-code
	dc.w	$0dc3
	dc.l	line_3523-code
	dc.w	$0dc4
	dc.l	line_3524-code
	dc.w	$0dc5
	dc.l	line_3525-code
	dc.w	$0dc6
	dc.l	line_3526-code
	dc.w	$0dc7
	dc.l	line_3527-code
	dc.w	$0dc8
	dc.l	line_3528-code
	dc.w	$0dc9
	dc.l	line_3529-code
	dc.w	$0dca
	dc.l	line_3530-code
	dc.w	$0dcb
	dc.l	line_3531-code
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
	dc.l	line_3537-code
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
	dc.l	line_3545-code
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
	dc.l	line_3551-code
	dc.w	$0de0
	dc.l	line_3552-code
	dc.w	$0de1
	dc.l	line_3553-code
	dc.w	$0de2
	dc.l	line_3554-code
	dc.w	$0de3
	dc.l	line_3555-code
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
	dc.l	line_3569-code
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
	dc.l	line_3578-code
	dc.w	$0dfc
	dc.l	line_3578-code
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
	dc.l	line_3597-code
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
	dc.l	line_3605-code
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
	dc.l	line_3613-code
	dc.w	$0e1f
	dc.l	line_3613-code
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
	dc.l	line_3627-code
	dc.w	$0e2c
	dc.l	line_3628-code
	dc.w	$0e2d
	dc.l	line_3629-code
	dc.w	$0e2e
	dc.l	line_3630-code
	dc.w	$0e2f
	dc.l	line_3631-code
	dc.w	$0e30
	dc.l	line_3631-code
	dc.w	$0e31
	dc.l	line_3633-code
	dc.w	$0e32
	dc.l	line_3634-code
	dc.w	$0e33
	dc.l	line_3635-code
	dc.w	$0e34
	dc.l	line_3636-code
	dc.w	$0e35
	dc.l	line_3637-code
	dc.w	$0e36
	dc.l	line_3638-code
	dc.w	$0e37
	dc.l	line_3639-code
	dc.w	$0e38
	dc.l	line_3640-code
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
	dc.l	line_3648-code
	dc.w	$0e41
	dc.l	line_3648-code
	dc.w	$0e42
	dc.l	line_3650-code
	dc.w	$0e43
	dc.l	line_3651-code
	dc.w	$0e44
	dc.l	line_3652-code
	dc.w	$0e45
	dc.l	line_3653-code
	dc.w	$0e46
	dc.l	line_3654-code
	dc.w	$0e47
	dc.l	line_3655-code
	dc.w	$0e48
	dc.l	line_3656-code
	dc.w	$0e49
	dc.l	line_3657-code
	dc.w	$0e4a
	dc.l	line_3658-code
	dc.w	$0e4b
	dc.l	line_3659-code
	dc.w	$0e4c
	dc.l	line_3660-code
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
	dc.l	line_3665-code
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
	dc.l	line_3673-code
	dc.w	$0e5a
	dc.l	line_3674-code
	dc.w	$0e5b
	dc.l	line_3675-code
	dc.w	$0e5c
	dc.l	line_3676-code
	dc.w	$0e5d
	dc.l	line_3677-code
	dc.w	$0e5e
	dc.l	line_3678-code
	dc.w	$0e5f
	dc.l	line_3679-code
	dc.w	$0e60
	dc.l	line_3680-code
	dc.w	$0e61
	dc.l	line_3681-code
	dc.w	$0e62
	dc.l	line_3682-code
	dc.w	$0e63
	dc.l	line_3682-code
	dc.w	$0e64
	dc.l	line_3684-code
	dc.w	$0e65
	dc.l	line_3685-code
	dc.w	$0e66
	dc.l	line_3686-code
	dc.w	$0e67
	dc.l	line_3687-code
	dc.w	$0e68
	dc.l	line_3688-code
	dc.w	$0e69
	dc.l	line_3689-code
	dc.w	$0e6a
	dc.l	line_3690-code
	dc.w	$0e6b
	dc.l	line_3691-code
	dc.w	$0e6c
	dc.l	line_3692-code
	dc.w	$0e6d
	dc.l	line_3693-code
	dc.w	$0e6e
	dc.l	line_3694-code
	dc.w	$0e6f
	dc.l	line_3695-code
	dc.w	$0e70
	dc.l	line_3696-code
	dc.w	$0e71
	dc.l	line_3697-code
	dc.w	$0e72
	dc.l	line_3698-code
	dc.w	$0e73
	dc.l	line_3699-code
	dc.w	$0e74
	dc.l	line_3699-code
	dc.w	$0e75
	dc.l	line_3701-code
	dc.w	$0e76
	dc.l	line_3702-code
	dc.w	$0e77
	dc.l	line_3703-code
	dc.w	$0e78
	dc.l	line_3704-code
	dc.w	$0e79
	dc.l	line_3705-code
	dc.w	$0e7a
	dc.l	line_3706-code
	dc.w	$0e7b
	dc.l	line_3707-code
	dc.w	$0e7c
	dc.l	line_3708-code
	dc.w	$0e7d
	dc.l	line_3709-code
	dc.w	$0e7e
	dc.l	line_3710-code
	dc.w	$0e7f
	dc.l	line_3711-code
	dc.w	$0e80
	dc.l	line_3712-code
	dc.w	$0e81
	dc.l	line_3713-code
	dc.w	$0e82
	dc.l	line_3714-code
	dc.w	$0e83
	dc.l	line_3715-code
	dc.w	$0e84
	dc.l	line_3716-code
	dc.w	$0e85
	dc.l	line_3716-code
	dc.w	$0e86
	dc.l	line_3718-code
	dc.w	$0e87
	dc.l	line_3719-code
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
	dc.l	line_3728-code
	dc.w	$0e91
	dc.l	line_3729-code
	dc.w	$0e92
	dc.l	line_3730-code
	dc.w	$0e93
	dc.l	line_3731-code
	dc.w	$0e94
	dc.l	line_3732-code
	dc.w	$0e95
	dc.l	line_3733-code
	dc.w	$0e96
	dc.l	line_3733-code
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
	dc.l	line_3739-code
	dc.w	$0e9d
	dc.l	line_3741-code
	dc.w	$0e9e
	dc.l	line_3742-code
	dc.w	$0e9f
	dc.l	line_3743-code
	dc.w	$0ea0
	dc.l	line_3744-code
	dc.w	$0ea1
	dc.l	line_3744-code
	dc.w	$0ea2
	dc.l	line_3744-code
	dc.w	$0ea3
	dc.l	line_3747-code
	dc.w	$0ea4
	dc.l	line_3748-code
	dc.w	$0ea5
	dc.l	line_3749-code
	dc.w	$0ea6
	dc.l	line_3750-code
	dc.w	$0ea7
	dc.l	line_3750-code
	dc.w	$0ea8
	dc.l	line_3752-code
	dc.w	$0ea9
	dc.l	line_3753-code
	dc.w	$0eaa
	dc.l	line_3754-code
	dc.w	$0eab
	dc.l	line_3754-code
	dc.w	$0eac
	dc.l	line_3756-code
	dc.w	$0ead
	dc.l	line_3757-code
	dc.w	$0eae
	dc.l	line_3758-code
	dc.w	$0eaf
	dc.l	line_3758-code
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
	dc.l	line_3766-code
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
	dc.w	$ffff
	dc.l	line_3773-code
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
	dc.b	136,12,12,11,12,12,11,12,12,12,12,12,11,11,12,11,11,11,11,11,103,103,103,103
	dc.b	103,103,103,103,103,70,10,37,79,58,88,97,103,70,103,103,103,103,103,103,103,103,10,38
	dc.b	79,61,98,110,106,10,137,122,116,0,0,0,0,0,0,0,254,32,0,251,0,0,185,21
	dc.b	96,36,119,18,10,13,41,29,32,47,0,64,122,49,8,9,32,0,126,65,0,120,68,3
	dc.b	25,12,7,16,8,0,195,10,11,9,17,29,5,11,59,32,15,5,6,21,31,24,5,9
	dc.b	12,19,5,26,5,5,38,34,15,28,7,8,15,27,19,17,15,26,7,22,14,13,12,15
	dc.b	22,19,12,9,10,4,20,19,5,19,5,14,16,16,12,21,19,12,9,10,4,20,19,5
	dc.b	15,15,10,23,17,17,8,18,8,18,8,16,17,10,15,16,12,15,22,19,12,7,10,4
	dc.b	20,19,17,5,19,5,14,17,16,12,21,19,12,7,10,4,20,19,17,5,19,18,12,5
	dc.b	10,17,17,11,17,17,8,16,17,12,16,17,8,11,7,10,4,15,5,13,17,17,17,12
	dc.b	5,10,17,17,17,11,17,17,17,8,16,17,17,12,16,17,17,8,11,7,10,4,15,5
	dc.b	10,14,12,15,22,19,8,10,4,20,19,5,19,5,14,17,16,12,21,19,8,10,4,20
	dc.b	19,5,8,10,10,8,7,10,4,15,5,7,10,10,8,7,10,4,15,17,15,18,3,12
	dc.b	13,50,24,22,8,11,13,6,29,37,13,8,9,16,4,32,15,59,18,5,3,16,22,16
	dc.b	13,9,9,16,11,4,10,15,12,13,16,4,13,11,4,5,15,8,73,71,17,48,14,14
	dc.b	93,116,70,62,100,8,18,16,7,35,17,9,14,10,22,12,5,53,9,22,15,10,26,77
	dc.b	93,34,27,17,17,17,25,17,9,14,18,12,20,19,17,17,17,25,24,17,9,9,13,16
	dc.b	12,20,18,36,20,4,13,8,15,18,21,24,12,13,16,9,14,80,18,52,53,18,80,97
	dc.b	16,13,31,15,22,23,21,17,17,17,25,10,15,87,28,18,31,19,9,24,17,17,17,40
	dc.b	24,10,22,61,37,88,19,10,19,17,17,17,25,27,15,8,24,23,22,7,88,19,10,19
	dc.b	17,17,17,25,23,21,15,8,24,22,31,52,8,16,21,16,8,29,16,8,29,16,8,4
	dc.b	13,4,78,40,53,63,95,17,9,24,17,17,17,40,24,40,5,61,31,15,26,88,19,10
	dc.b	19,17,17,17,25,23,21,15,8,24,22,30,26,5,69,15,12,15,15,5,15,4,8,5
	dc.b	7,65,9,18,30,18,16,15,25,12,22,19,18,24,12,22,20,22,19,43,11,8,17,13
	dc.b	22,21,15,20,17,19,9,22,9,18,33,18,16,15,26,12,21,19,18,25,12,21,20,21
	dc.b	19,43,8,18,12,5,73,69,38,23,31,5,41,69,38,23,31,5,137,11,30,31,5,151
	dc.b	13,5,9,13,5,20,5,20,5,20,5,136,13,5,9,13,5,20,5,20,5,15,8,3
	dc.b	7,17,36,18,31,38,8,44,8,18,8,6,14,14,16,8,23,18,8,6,15,72,17,8
	dc.b	16,8,16,8,10,17,16,17,33,8,23,8,15,10,28,7,16,8,4,20,8,7,25,18
	dc.b	28,8,9,33,8,16,8,17,15,14,16,19,28,28,16,19,25,16,19,28,16,22,8,26
	dc.b	12,8,4,23,26,12,8,4,15,14,13,12,11,11,4,17,4,19,15,16,19,24,16,19
	dc.b	8,4,28,8,13,12,19,8,6,20,15,6,10,11,9,4,8,7,11,4,7,35,12,82
	dc.b	8,112,96,22,8,30,28,3,19,3,5,16,18,8,4,20,8,4,20,8,4,12,65,17
	dc.b	58,17,62,16,111,8,17,13,11,4,8,3,16,14,29,68,16,17,18,14,20,19,17,19
	dc.b	10,18,17,19,19,14,8,8,20,8,4,22,28,3,24,9,17,24,17,8,7,14,35,28
	dc.b	23,20,20,5,8,7,11,4,16,49,5,3,10,8,21,14,41,57,21,17,17,17,25,18
	dc.b	18,9,20,17,17,17,17,9,26,24,14,10,25,23,15,47,24,17,17,17,17,8,9,37
	dc.b	17,17,17,28,16,17,54,21,24,28,20,21,4,8,43,20,17,17,12,8,16,17,7,16
	dc.b	16,16,19,16,16,19,8,4,11,6,16,16,14,15,8,9,12,17,5,16,18,13,9,4
	dc.b	8,16,16,16,19,8,4,8,16,16,16,7,16,19,17,8,4,11,5,16,16,15,13,4
	dc.b	11,4,8,8,114,15,16,9,26,23,15,23,17,17,17,17,17,21,17,17,41,17,17,17
	dc.b	17,17,17,17,17,17,5,25,7,13,4,12,4,18,16,7,21,4,3,16,8,16,33,16
	dc.b	36,20,35,8,29,16,8,32,16,36,20,35,8,4,25,7,7,9,17,26,7,28,17,21
	dc.b	9,6,22,7,11,17,16,7,11,4,32,3,22,7,13,19,8,4,16,16,14,8,4,16
	dc.b	3,22,3,6,4,10,3,6,4,10,3,6,4,10,3,6,4,10,16,7,3,6,4,10
	dc.b	3,17,16,49,8,9,10,17,13,15,32,30,18,19,14,15,47,40,8,4,10,49,15,16
	dc.b	8,4,21,8,4,26,6,4,10,14,17,16,8,16,5,26,8,12,24,40,31,8,4,26
	dc.b	8,4,3,7,13,17,8,4,30,51,31,51,16,16,11,4,11,4,22,4,24,16,7,4
	dc.b	8,25,17,17,17,7,26,17,7,16,8,12,16,16,16,19,8,12,16,7,24,17,17,17
	dc.b	17,8,12,16,16,16,19,8,4,32,17,7,6,15,17,7,15,19,9,6,15,19,28,16
	dc.b	33,20,26,8,4,11,4,54,45,16,17,22,12,12,18,23,8,4,12,16,10,9,9,9
	dc.b	9,11,19,13,9,4,20,33,27,13,21,7,21,13,16,8,4,10,16,8,4,20,4,11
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
	dc.b	8,12,9,18,5,16,16,4,5,16,8,4,9,18,5,16,8,4,80,21,22,8,0,0
	dc.b	65,21,21,18,15,17,17,17,15,8,33,21,8,14,8,14,21,21,21,10,15,17,9,15
	dc.b	17,17,15,8,236,65,94,14,92,104,34,20,23,12,29,19,35,7,55,42,17,10,20,46
	dc.b	24,15,16,24,25,11,28,139,37,10,58,7,18,5,10,70,9,21,24,18,41,27,17,21
	dc.b	20,18,22,18,10,8,4,10,19,18,15,8,4,10,44,23,25,10,8,8,22,16,22,9
	dc.b	21,16,33,17,25,17,21,23,22,83,5,56,8,18,50,8,6,13,97,8,27,21,16,8
	dc.b	12,50,8,26,5,56,8,62,50,8,6,13,97,8,37,8,27,21,16,8,7,14,59,55
	dc.b	8,27,21,16,8,43,8,3,55,8,27,21,16,8,6,18,17,11,12,42,8,48,17,21
	dc.b	8,20,5,56,8,6,13,20,60,8,76,17,21,8,47,23,33,17,29,18,26,15,10,58
	dc.b	15,15,15,15,15,10,8,8,22,12,22,17,19,8,18,16,14,90,21,17,25,20,11,36
	dc.b	4,17,9,32,19,39,9,24,9,4,9,35,4,17,23,9,4,9,11,15,5,10,15,5
	dc.b	19,4,17,23,8,7,9,7,13,14,9,42,12,25,15,5,6,13,25,17,20,11,5,14
	dc.b	13,4,14,4,13,4,14,4,14,4,14,4,13,4,14,4,14,4,14,4,14,4,13,4
	dc.b	14,4,14,4,15,4,14,4,14,4,13,4,14,4,15,4,13,4,14,4,15,4,14,4
	dc.b	14,4,15,4,15,4,15,4,15,4,15,4,15,4,15,4,3,15,7,14,7,11,15,17
	dc.b	5,14,31,15,5,3,99,33,33,44,30,10,7,11,5,15,14,7,11,11,17,12,5,10
	dc.b	9,11,6,48,22,12,10,7,11,12,8,11,12,17,8,8,16,12,7,11,7,11,17,12
	dc.b	8,11,5,4,7,4,54,36,12,7,4,15,7,4,7,10,4,18,24,25,17,9,16,13
	dc.b	11,11,8,16,22,8,18,8,16,10,16,12,4,9,4,18,24,8,16,10,16,7,13,13
	dc.b	10,22,12,18,16,11,13,20,16,11,13,20,16,12,14,18,16,6,12,21,5,15,7,13
	dc.b	14,9,22,12,18,16,12,14,18,16,6,12,21,5,4,26,18,26,57,26,23,20,9,21
	dc.b	127,27,33,37,33,24,14,17,39,17,19,18,14,8,21,38,23,19,15,21,14,7,12,21
	dc.b	14,7,29,20,17,8,4,6,20,17,16,26,13,7,16,8,21,13,10,18,17,25,16,4
	dc.b	13,20,8,4,8,91,24,17,25,24,25,18,15,13,20,55,16,8,4,10,32,20,13,12
	dc.b	13,4,8,66,12,12,12,12,12,12,12,12,4,8,38,12,12,12,12,4,8,15,39,12
	dc.b	9,4,8,30,12,8,29,23,21,23,21,22,17,23,39,20,13,12,12,12,4,8,16,20
	dc.b	8,4,8,16,20,8,4,8,102,20,13,12,12,12,13,13,13,13,13,13,13,13,4,8
	dc.b	15,32,19,8,4,8,15,20,8,4,17,8,4,10,16,8,11,9,30,14,26,43,14,42
	dc.b	19,17,22,49,14,27,28,5,39,28,17,11,19,25,29,17,29,11,5,19,15,23,17,8
	dc.b	16,17,8,4,10,88,15,12,22,23,9,7,16,19,8,13,25,8,18,25,8,18,9,16
	dc.b	19,25,71,15,12,5,18,17,9,7,16,19,8,13,22,19,8,18,25,40,20,12,12,12
	dc.b	4,9,16,20,8,4,8,18,39,21,17,8,16,5,21,8,4,10,16,4,17,23,17,8
	dc.b	4,8,16,4,17,5,19,23,8,4,8,87,18,28,51,16,71,20,25,9,6,48,20,15
	dc.b	17,8,4,10,21,41,18,15,5,21,8,4,10,12,22,17,14,7,16,19,12,8,16,12
	dc.b	26,3,12,22,17,14,9,16,5,27,4,17,26,7,11,14,15,9,17,4,7,7,12,4
	dc.b	7,7,9,43,7,7,16,12,8,16,17,17,9,7,11,19,12,57,16,13,17,71,20,15
	dc.b	15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,4,9,16,4,17
	dc.b	23,8,4,8,27,81,20,17,16,16,16,14,16,16,4,9,30,20,5,22,11,4,9,22
	dc.b	23,23,23,9,16,20,8,4,8,16,20,8,4,8,16,20,8,4,8,16,20,8,4,8
	dc.b	11,14,5,18,15,10,8,8,4,20,17,8,11,29,26,38,12,8,7,16,8,16,26,21
	dc.b	12,8,16,17,8,18,8,16,5,9,0,0,0,0,88,14,136,30,87,69,15,22,66,24
	dc.b	33,17,31,22,22,21,22,53,17,17,22,17,17,73,24,0,0,0,202,83,17,0,0,239
	dc.b	17,124,17,41,11,4,38,11,4,38,36,51,42,7,59,36,51,42,7,59,36,51,42,7
	dc.b	59,36,51,42,7,92,43,40,20,4,35,21,4,56,21,4,59,33,4,53,4,17,4,59
	dc.b	33,4,35,4,14,4,60,44,4,17,4,60,27,27,7,41,27,4,30,4,24,4,17,4
	dc.b	60,33,4,30,4,17,4,60,27,27,7,43,36,4,30,4,24,4,17,4,41,50,46,18
	dc.b	14,3,32,9,14,3,32,9,14,3,32,9,14,3,6,8,49,11,4,28,58,69,9,26
	dc.b	9,4,45,15,4,21,4,67,15,4,21,4,67,15,4,21,4,67,15,4,21,4,79,73
	dc.b	49,51,19,32,17,32,19,30,19,44,16,33,19,30,18,50,6,48,6,40,14,32,12,13
	dc.b	12,30,18,8,14,32,12,13,57,27,22,22,22,8,27,22,22,22,22,22,22,49,4,48
	dc.b	4,48,4,48,4,48,4,48,4,48,4,48,4,48,4,0,105,11,75,20,20,20,19,19
	dc.b	19,19,19,19,24,22,22,22,19,21,19,21,21,19,28,22,22,22,19,21,19,21,21,19
	dc.b	26,24,24,24,19,23,19,23,23,19,76,20,20,20,19,19,19,19,19,19,24,22,22,22
	dc.b	19,21,19,21,21,19,28,22,22,22,19,21,19,21,21,19,26,24,24,24,19,23,19,23
	dc.b	23,19,89,73,20,20,20,17,19,17,17,24,22,22,22,17,21,17,20,55,21,21,21,18
	dc.b	20,18,18,20,18,25,23,23,23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20
	dc.b	18,25,23,23,23,18,22,18,20,22,18,56,16,21,9,20,21,18,20,18,18,20,18,24
	dc.b	18,23,9,22,23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18,25,23,23
	dc.b	23,18,22,18,20,22,18,56,16,21,9,20,21,18,20,18,18,20,18,24,18,23,9,22
	dc.b	23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18,25,23,23,23,18,22,18
	dc.b	20,22,18,91,51,12,25,13,16,16,13,0
relocations_end:

block9:
	dc.b	'~',$19,$ec,'GL67',$03,$00,'AT@`',$cd,'o',$00
	dc.b	$00,$ff,$00,$00,$00,$00,$00,$c0,$e7,$d5,$08,'@',$00,$02,$91,$00
	dc.b	'`',$00,$13,$04,$00,$00,$00,$00
block9_end:
data_end:

; Bytes after the program in the file (no relocation table follows, the program being marked absolute).
	dc.b	$1a

	end
