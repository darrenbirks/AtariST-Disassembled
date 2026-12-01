; COMPILER.PRG  -  OMIKRON.BASIC Compiler V3.05 (French)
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

; Some of the compiled program's variables, as offsets from a6 (the variables are reached as d16(a6)).
string_free_after_if	equ	-$7fde
target_value	equ	-$7eba			; its value (code address; 0: the null target)
var_table	equ	-$7e8e
name_area	equ	-$7e8a
code_ptr	equ	-$7e52			; where the next code word goes
token_ptr	equ	-$7e46			; the source token being compiled
target_mode	equ	-$7df6			; the addressing mode of a GOTO/GOSUB target
pending_string_free	equ	-$7d4a
trace_on	equ	-$7d02			; COMPILER "TRACE_ON" in force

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
	dc.l	$358
	dc.l	$4e
	dc.l	$58
	dc.l	block9_end-block9		; block 9
	dc.l	$160				; the offset in the code after END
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
	move.l	d0,-$7cde(a6)
	moveq	#-1,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7cda(a6)
line_3:
	move.l	#$17192,-$7cb6(a6)
	move.l	#$2911ccdb,-$7cb2(a6)
line_4:
	lea	(HILFE-code).l,a0
	jsr	$1700(a5)
line_5:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'Serial # '
	lea	-$7c4c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,'OMIKRON.BASIC Compiler V3.05',$00
	lea	-$7c46(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
line_6:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c42(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_000ea
c_000ca:
	lea	-$7c46(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	add.l	d0,-$7cb2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_000ea:
	cmp.l	a3,d0
	ble.w	c_000ca
	movea.l	(sp)+,a3
line_7:
	move.l	-$7cb6(a6),d0
	jsr	$1528(a5)			; HEX$
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_00108
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_00108:
	lea	-$7c52(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#69,d0
	sub.l	d0,-$7cb2(a6)
line_8:
	moveq	#0,d0
	move.l	d0,-$7da6(a6)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.PRG',$00
	lea	-$7c58(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#64,d0
	move.l	d0,-$7d46(a6)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	move.l	d0,-$7dba(a6)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,-$7d4e(a6)
	bra.w	c_00174
	dc.w	$0000,$0178			; ori.b	#$78,d0
	move.l	#$10008,d0
	jsr	$13b8(a5)
	jmp	(c_0017c-code).l
c_00174:
	bra.w	c_0018c
	dc.w	$0000,$0190			; ori.b	#$90,d0
c_0017c:
	move.l	#$1f818,d0
	jsr	$13b8(a5)
	jmp	(c_00194-code).l
c_0018c:
	bra.w	c_001a4
	dc.w	$0000,$01a8			; ori.b	#$a8,d0
c_00194:
	move.l	#$1c79f,d0
	jsr	$13b8(a5)
	jmp	(c_001ac-code).l
c_001a4:
	bra.w	c_001ba
	dc.w	$0000,$01be			; ori.b	#$be,d0
c_001ac:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_001c2-code).l
c_001ba:
	bra.w	c_001d2
	dc.w	$0000,$01d6			; ori.b	#$d6,d0
c_001c2:
	move.l	#$18086,d0
	jsr	$13b8(a5)
	jmp	(c_001da-code).l
c_001d2:
	bra.w	c_001ea
	dc.w	$0000,$01ee			; ori.b	#$ee,d0
c_001da:
	move.l	#$10009,d0
	jsr	$13b8(a5)
	jmp	(c_001f2-code).l
c_001ea:
	bra.w	c_00200
	dc.w	$0000,$0204			; ori.b	#$4,d0
c_001f2:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00208-code).l
c_00200:
	bra.w	c_00218
	dc.w	$0000,$021c			; ori.b	#$1c,d0
c_00208:
	move.l	#$1ff02,d0
	jsr	$13b8(a5)
	jmp	(c_00220-code).l
c_00218:
	bra.w	c_00230
	dc.w	$0000,$0234			; ori.b	#$34,d0
c_00220:
	move.l	#$1000c,d0
	jsr	$13b8(a5)
	jmp	(c_00238-code).l
c_00230:
	bra.w	c_00248
	dc.w	$0000,$024c			; ori.b	#$4c,d0
c_00238:
	move.l	#$1fc0f,d0
	jsr	$13b8(a5)
	jmp	(c_00250-code).l
c_00248:
	bra.w	c_00260
	dc.w	$0000,$0264			; ori.b	#$64,d0
c_00250:
	move.l	#$1ffff,d0
	jsr	$13b8(a5)
	jmp	(c_00268-code).l
c_00260:
	bra.w	c_00278
	dc.w	$0000,$027c			; ori.b	#$7c,d0
c_00268:
	move.l	#$18fff,d0
	jsr	$13b8(a5)
	jmp	(c_00280-code).l
c_00278:
	bra.w	c_0028e
	dc.w	$0000,$0292			; ori.b	#$92,d0
c_00280:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00296-code).l
c_0028e:
	bra.w	c_002a4
	dc.w	$0000,$02a8			; ori.b	#$a8,d0
c_00296:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002ac-code).l
c_002a4:
	bra.w	c_002bc
	dc.w	$0000,$02c0			; ori.b	#$c0,d0
c_002ac:
	move.l	#$10058,d0
	jsr	$13b8(a5)
	jmp	(c_002c4-code).l
c_002bc:
	bra.w	c_002d2
	dc.w	$0000,$02d6			; ori.b	#$d6,d0
c_002c4:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002da-code).l
c_002d2:
	bra.w	c_002e8
	dc.w	$0000,$02ec			; ori.b	#$ec,d0
c_002da:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_002f0-code).l
c_002e8:
	bra.w	c_002fe
	dc.w	$0000,$0302			; ori.b	#$2,d0
c_002f0:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00306-code).l
c_002fe:
	bra.w	c_00314
	dc.w	$0000,$0318			; ori.b	#$18,d0
c_00306:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_0031c-code).l
c_00314:
	bra.w	c_0032a
	dc.w	$0000,$032e			; ori.b	#$2e,d0
c_0031c:
	moveq	#1,d0
	swap	d0
	jsr	$13b8(a5)
	jmp	(c_00332-code).l
c_0032a:
	bra.w	c_003f8
	dc.w	$0000,$03fc			; ori.b	#$fc,d0
c_00332:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_00400-code).l
c_003f8:
	bra.w	c_004c6
	dc.w	$0000,$04ca			; ori.b	#$ca,d0
c_00400:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_004ce-code).l
c_004c6:
	bra.w	c_00594
	dc.w	$0000,$0598			; ori.b	#$98,d0
c_004ce:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_0059c-code).l
c_00594:
	bra.w	c_00662
	dc.w	$0000,$0666			; ori.b	#$66,d0
c_0059c:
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
	jmp	(c_0066a-code).l
c_00662:
	bra.w	c_00730
	dc.w	$0000,$0734			; ori.b	#$34,d0
c_0066a:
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
	jmp	(c_00738-code).l
c_00730:
	bra.w	c_007fe
	dc.w	$0000,$0802			; ori.b	#$2,d0
c_00738:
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
	jmp	(c_00806-code).l
c_007fe:
	bra.w	c_008cc
	dc.w	$0000,$08d0			; ori.b	#$d0,d0
c_00806:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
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
	jmp	(c_008d4-code).l
c_008cc:
	bra.w	c_0099a
	dc.w	$0000,$099e			; ori.b	#$9e,d0
c_008d4:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_009a2-code).l
c_0099a:
	bra.w	c_00a68
	dc.w	$0000,$0a6c			; ori.b	#$6c,d0
c_009a2:
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
	jsr	$13b8(a5)
	moveq	#2,d0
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
	jmp	(c_00a70-code).l
c_00a68:
	bra.w	c_00b36
	dc.w	$0000,$0b3a			; ori.b	#$3a,d0
c_00a70:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00b3e-code).l
c_00b36:
	bra.w	c_00ba4
	dc.w	$0000,$0ba8			; ori.b	#$a8,d0
c_00b3e:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_00bac-code).l
c_00ba4:
	bra.w	c_00bb8
	dc.w	$0000,$0bbc			; ori.b	#$bc,d0
c_00bac:
	moveq	#2,d0
	jsr	$13b8(a5)
	jmp	(c_00bc0-code).l
c_00bb8:
	bra.w	c_00bd2
	dc.w	$0000,$0bd6			; ori.b	#$d6,d0
c_00bc0:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#0,d0
	jsr	$13b8(a5)
	jmp	(c_00bda-code).l
c_00bd2:
	bra.w	c_00c1c
	dc.w	$0000,$0c20			; ori.b	#$20,d0
c_00bda:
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
	jmp	(c_00c24-code).l
c_00c1c:
	bra.w	c_00cba
	dc.w	$0000,$0cbe			; ori.b	#$be,d0
c_00c24:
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
	jmp	(c_00cc2-code).l
c_00cba:
	bra.w	c_00d2e
	dc.w	$0000,$0d32			; ori.b	#$32,d0
c_00cc2:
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
	jmp	(c_00d36-code).l
c_00d2e:
	bra.w	c_00dde
	dc.w	$0000,$0de2			; ori.b	#$e2,d0
c_00d36:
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
	jmp	(c_00de6-code).l
c_00dde:
	bra.w	c_00ea0
	dc.w	$0000,$0ea4			; ori.b	#$a4,d0
c_00de6:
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
	jmp	(c_00ea8-code).l
c_00ea0:
	bra.w	c_00f6e
	dc.w	$0000,$0f72			; ori.b	#$72,d0
c_00ea8:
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
	jmp	(c_00f76-code).l
c_00f6e:
	bra.w	c_00ffa
	dc.w	$0000,$0ffe			; ori.b	#$fe,d0
c_00f76:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_01002-code).l
c_00ffa:
	bra.w	c_0107a
	dc.w	$0000,$107e			; ori.b	#$7e,d0
c_01002:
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
	jmp	(c_01082-code).l
c_0107a:
	bra.w	c_01148
	dc.w	$0000,$114c			; ori.b	#$4c,d0
c_01082:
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
	jmp	(c_01150-code).l
c_01148:
	bra.w	c_0115c
	dc.w	$0000,$1160			; ori.b	#$60,d0
c_01150:
	moveq	#1,d0
	jsr	$13b8(a5)
	jmp	(c_01164-code).l
c_0115c:
	bra.w	c_01176
	dc.w	$0000,$117a			; ori.b	#$7a,d0
c_01164:
	moveq	#4,d0
	jsr	$13b8(a5)
	moveq	#4,d0
	jsr	$13b8(a5)
	jmp	(c_0117e-code).l
c_01176:
	bra.w	c_011c2
	dc.w	$0000,$11c6			; ori.b	#$c6,d0
c_0117e:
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
	jmp	(c_011ca-code).l
c_011c2:
	bra.w	c_01260
	dc.w	$0000,$1264			; ori.b	#$64,d0
c_011ca:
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
	jmp	(c_01268-code).l
c_01260:
	bra.w	c_012d2
	dc.w	$0000,$12d6			; ori.b	#$d6,d0
c_01268:
	moveq	#1,d0
	jsr	$13b8(a5)
	moveq	#1,d0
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
	jmp	(c_012da-code).l
c_012d2:
	bra.w	c_0139e
	dc.w	$0000,$13a2			; ori.b	#$a2,d0
c_012da:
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
	jmp	(c_013a6-code).l
c_0139e:
	bra.w	c_0147a
	dc.w	$0000,$147e			; ori.b	#$7e,d0
c_013a6:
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
	jmp	(c_01482-code).l
c_0147a:
	bra.w	c_0154e
	dc.w	$0000,$1552			; ori.b	#$52,d0
c_01482:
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
	jmp	(c_01556-code).l
c_0154e:
	bra.w	c_015bc
	dc.w	$0000,$15c0			; ori.b	#$c0,d0
c_01556:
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
	jmp	(c_015c4-code).l
c_015bc:
	bra.w	c_0160c
	dc.w	$0002,$2c00			; ori.b	#$0,d2
c_015c4:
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
	jmp	(c_22c04-code).l
c_0160c:
	lea	c_0161a(pc),a0
	move.l	a0,d0
	move.l	d0,-$7d72(a6)
	bra.w	c_01746
c_0161a:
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
c_01746:
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83c8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83cc,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	#$14f,d0
	move.l	d0,-(sp)
	move.w	#$83d0,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$8408,d0
	moveq	#1,d1
	move.l	#$40008,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83d8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#10,d0
	move.l	d0,-(sp)
	move.w	#$8404,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$840c,d0
	moveq	#1,d1
	move.l	#$40008,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$83c0,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$83d4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#15,d0
	move.l	d0,-(sp)
	move.w	#$8410,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83dc,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83e0,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#127,d0
	move.l	d0,-(sp)
	move.w	#$83e4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83e8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#0,d0
	subq.b	#1,d0
	move.l	d0,-(sp)
	move.w	#$83ec,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#32,d0
	move.l	d0,-(sp)
	move.w	#$83f0,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$8414,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	moveq	#9,d0
	move.l	d0,-(sp)
	move.w	#$83c4,d0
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
	bra.w	c_0193e
c_01900:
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
	movea.l	-$7c3c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0193e:
	cmp.l	a3,d0
	ble.w	c_01900
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_019a0
c_0195e:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	movea.l	-$7c38(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	movea.l	-$7c34(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_019a0:
	cmp.l	a3,d0
	ble.w	c_0195e
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$14f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a0a
c_019c0:
	movea.l	-$7c34(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_019ee
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c30(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_01a00
c_019ee:
	movea.l	-$7c30(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#0,d0
	move.l	d0,(a2)
c_01a00:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a0a:
	cmp.l	a3,d0
	ble.w	c_019c0
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	subq.b	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a40
c_01a28:
	movea.l	-$7bf8(a6),a2
	move.l	-$7fe2(a6),d0
	adda.l	d0,a2
	move.b	#$1,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a40:
	cmp.l	a3,d0
	ble.w	c_01a28
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#18,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01a76
c_01a5c:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bf8(a6),a2
	move.l	-$7fe2(a6),d1
	adda.l	d1,a2
	move.b	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01a76:
	cmp.l	a3,d0
	ble.w	c_01a5c
	movea.l	(sp)+,a3
	movea.l	-$7bf8(a6),a0
	lea	$90(a0),a0
	move.b	#$2,(a0)
	movea.l	-$7bf8(a6),a0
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
	bra.w	c_01ac8
c_01aae:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bf8(a6),a2
	move.l	-$7fe2(a6),d1
	adda.l	d1,a2
	move.b	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01ac8:
	cmp.l	a3,d0
	ble.w	c_01aae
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
	bra.w	c_01b26
c_01af2:
	movea.l	-$7c34(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_01b1c
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7c28(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_01b1c:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01b26:
	cmp.l	a3,d0
	ble.w	c_01af2
	movea.l	(sp)+,a3
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#16,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01b62
c_01b42:
	jsr	$1684(a5)			; READ: the value, stored after
	move.l	d0,-$7fe6(a6)
	movea.l	-$7bf4(a6),a2
	move.l	-$7fe6(a6),d0
	adda.l	d0,a2
	move.b	#$ff,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01b62:
	cmp.l	a3,d0
	ble.w	c_01b42
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#10,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01b9c
c_01b7e:
	jsr	$1684(a5)			; READ: the value, stored after
	movea.l	-$7bf0(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01b9c:
	cmp.l	a3,d0
	ble.w	c_01b7e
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
	bge.w	c_01d78
	move.l	#$c8,-$7ebe(a6)
	moveq	#3,d0
	jsr	$179c(a5)			; FILL COLOR =
	moveq	#2,d1
	moveq	#8,d0
	jsr	$17a0(a5)			; FILL STYLE =
c_01d78:
	moveq	#0,d0
	move.b	$44c.l,d0
	tst.l	d0
	bne.w	c_01d8e
	move.l	#$140,-$7ec2(a6)
c_01d8e:
	moveq	#66,d0
	jsr	$1500(a5)			; MEMORY
	move.l	d0,-$7e9e(a6)
	move.l	-$7e9e(a6),-$7d6a(a6)
	jsr	(c_21202-code).l
	lea	-$7c8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#-1,d0
	tst.l	d0
	beq.w	c_020ca
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7cea(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7cea(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_01e32
c_01dee:
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7cea(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$14d8(a5)			; UPPER$
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_01e32:
	cmp.l	a3,d0
	ble.w	c_01dee
	movea.l	(sp)+,a3
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_2129a-code).l
	lea	-$7c7c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01e86
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01e86:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -FPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01ebe
	moveq	#1,d0
	move.l	d0,-$7d76(a6)
	moveq	#0,d1
	move.w	-$7c7e(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c82(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01ebe:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#5,d0
	cmp.w	d3,d0
	bcc.s	c_01eec
	sub.w	d3,d0
	ext.l	d0
	sub.l	d0,d2
	add.w	d0,d3
c_01eec:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,' -CPU'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01f24
	moveq	#0,d0
	move.l	d0,-$7da6(a6)
	moveq	#0,d1
	move.w	-$7c7e(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	-$7c82(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01f24:
	move.l	$6c(a5),$68(a5)
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_2129a-code).l
	lea	-$7c7c(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_213d4-code).l
	addq.l	#6,sp
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7c6c(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_01fca
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_21202-code).l
	lea	-$7c8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21420-code).l
	addq.l	#6,sp
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_01fca:
	move.l	-$7cea(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7d8e(a6)
c_01fdc:
	move.l	$6c(a5),$68(a5)
	jsr	(c_214d6-code).l
	lea	-$7c5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#7,d1
	moveq	#1,d0
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'SEGPTR='
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_020a8
	jsr	(c_214d6-code).l
	lea	-$7c5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_2129a-code).l
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c5a(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_020a0
c_0206a:
	lea	-$7c5e(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	move.l	d0,d1
	move.l	-$7d6e(a6),d0
	move.l	d0,d2
	lsl.l	#2,d0
	add.l	d2,d0
	add.l	d0,d0
	add.l	d1,d0
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d6e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_020a0:
	cmp.l	a3,d0
	ble.w	c_0206a
	movea.l	(sp)+,a3
c_020a8:
	move.l	$6c(a5),$68(a5)
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d1
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_01fdc
	move.l	$6c(a5),$68(a5)
c_020ca:
	jsr	$1688(a5)			; MOUSEON
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#0,d0
	move.w	-$7c7e(a6),d0
	tst.l	d0
	bne.w	c_02118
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
c_02118:
	move.l	$6c(a5),$68(a5)
	moveq	#24,d0
	moveq	#3,d1
	jsr	$14d0(a5)			; @(row, column) in a PRINT
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	86,$1b,'b1',$1b,'c2        Ce compilateur a ',$82,'t',$82,' compil',$82,' avec le compilateur OMIKRON.         ',$1b,'bo',$1b,'c0',$16
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)

FSEL:
	lea	-$7c8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'*.BAS'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c88(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	-$7c7e(a6),d0
	tst.l	d0
	bne.w	c_021e6
	jsr	$1688(a5)			; MOUSEON
	lea	-$7c88(a6),a0
	lea	-$7c82(a6),a1
	jsr	$169c(a5)			; FILESELECT (path a0, name a1, result)
	move.l	d0,-$7eb6(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; MOUSEOFF
	bra.w	c_021ec
c_021e6:
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
c_021ec:
	move.l	$6c(a5),$68(a5)
	move.l	$4ba.l,d0
	move.l	d0,-$7db2(a6)
	moveq	#1,d1
	cmp.l	-$7eb6(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	-$7c7e(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_02224
	jsr	$1390(a5)			; END
c_02224:
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c82(a6),a2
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
	lea	-$7c82(a6),a1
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
	lea	-$7c82(a6),a1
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
	beq.w	c_02322
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$17bc(a5)			; CHDIR
	move.l	$6c(a5),$68(a5)
	jsr	(c_21202-code).l
	lea	-$7c8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c88(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21420-code).l
	addq.l	#6,sp
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c88(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	jmp	(FSEL-code).l
c_02322:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_023a2
	tst.l	-$7d76(a6)
	bne.w	c_023a2
	jsr	$1688(a5)			; MOUSEON
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	71,'[2][Wer soll die Flie',$9e,'komma-|berechnungen machen?][CPU 68000|FPU 68881]'
	moveq	#2,d2
	jsr	$17c8(a5)			; FORM_ALERT (button d2, text, result)
	move.l	d0,-$7fd2(a6)
	jsr	$168c(a5)			; MOUSEOFF
	moveq	#2,d0
	cmp.l	-$7fd2(a6),d0
	ble.w	c_023a2
	moveq	#0,d0
	move.l	d0,-$7da6(a6)
c_023a2:
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	tst.l	d0
	bne.w	c_023e8
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'.BAS',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c82(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_023e8:
	move.l	$6c(a5),$68(a5)
	lea	-$7c88(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_213d4-code).l
	addq.l	#6,sp
	lea	-$7c8e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c82(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c7c(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c8e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	-$7c82(a6),a1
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
	lea	-$7c82(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c58(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c76(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	tst.l	-$7d6e(a6)
	bne.w	c_0265a
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c7c(a6),a1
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
	beq.w	c_024ec
	moveq	#53,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_024ec:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c7c(a6),a1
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
	beq.w	c_025b6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$1b,'E? Cannot compile ASCII files',$00
	jsr	$13e8(a5)
	jmp	(c_03be4-code).l
c_025b6:
	move.l	-$7eae(a6),d0
	add.l	-$7eb2(a6),d0
	add.l	-$7eaa(a6),d0
	add.l	-$7ea6(a6),d0
	cmp.l	-$7ea2(a6),d0
	beq.w	c_025ea
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	12,$1b,'E? Bad file',$00
	jsr	$13e8(a5)
	jmp	(c_03be4-code).l
c_025ea:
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
	beq.w	c_02656
	move.l	-$7eb2(a6),d0
	add.l	-$7e9e(a6),d0
	add.l	-$7eae(a6),d0
	dc.w	$90bc,$0000,$001e		; sub.l	#$1e,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,-$7e72(a6)
c_02656:
	bra.w	c_026d2
c_0265a:
	move.l	-$7d6e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7e9e(a6)
	move.l	-$7d6e(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	-$7e9e(a6),d0
	move.l	d0,-$7eb2(a6)
	move.l	-$7d6e(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d6e(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7eae(a6)
	move.l	-$7d6e(a6),d1
	addq.l	#8,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d6e(a6),d0
	dc.w	$d0bc,$0000,$000c		; add.l	#$c,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7eaa(a6)
	move.l	-$7d6e(a6),d1
	dc.w	$d2bc,$0000,$000c		; add.l	#$c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	-$7d6e(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	movea.l	d0,a0
	move.l	(a0),d0
	sub.l	d1,d0
	move.l	d0,-$7ea6(a6)
c_026d2:
	jsr	$17d8(a5)			; CLS
	moveq	#27,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'e'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$140,-$7ec2(a6)
	bne.w	c_0272e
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
c_0272e:
	moveq	#0,d1
	jsr	$13e8(a5)
	lea	-$7c4c(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#13,d0
	jsr	$155c(a5)			; SPACE$
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c46(a6),a1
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
	lea	c_0280c(pc),a0
	moveq	#111,d2
	tst.l	d0
	bpl.s	c_027bc
	moveq	#108,d2
c_027bc:
	move.b	d2,(a0)
	move.l	-$7fe6(a6),d0
	bra.w	c_0280a
c_027c6:
	move.l	-$7fe6(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe6(a6),d0
	dc.w	$d0bc,$0000,$009f		; add.l	#$9f,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_027f8
c_027e4:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#-1,d0
	move.l	d0,(a0)
	move.l	-$7fe2(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7fe2(a6)
c_027f8:
	cmp.l	a3,d0
	ble.w	c_027e4
	movea.l	(sp)+,a3
	move.l	-$7fe6(a6),d0
	add.l	(sp),d0
	move.l	d0,-$7fe6(a6)
c_0280a:
	cmp.l	a3,d0
c_0280c:
	bge.w	c_027c6
	addq.l	#4,sp
	movea.l	(sp)+,a3
	move.l	-$7e9e(a6),-$7e96(a6)
	move.l	-$7eb2(a6),d0
	add.l	-$7e96(a6),d0
	move.l	d0,-$7e92(a6)
	move.l	-$7eae(a6),d0
	add.l	-$7e92(a6),d0
	move.l	d0,var_table(a6)
	move.l	-$7eaa(a6),d0
	add.l	var_table(a6),d0
	move.l	d0,name_area(a6)
	move.l	-$7d6e(a6),d0
	tst.l	d0
	beq.w	c_0295a
	move.l	-$7d6e(a6),d0
	dc.w	$90bc,$0000,$0014		; sub.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	dc.w	$d0bc,$0000,$0308		; add.l	#$308,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	tst.l	d0
	beq.w	c_028de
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
	bra.w	c_028d2
c_02898:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	addq.l	#2,d0
	bne.w	c_028b4
	moveq	#-2,d0
	move.l	d0,-$7e66(a6)
	moveq	#0,d0
	move.l	d0,-$7dee(a6)
c_028b4:
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	move.l	-$7e66(a6),d0
	move.w	d0,(a0)
	move.l	-$7dee(a6),d0
	add.l	d0,-$7e66(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fe2(a6)
c_028d2:
	cmp.l	a3,d0
	ble.w	c_02898
	movea.l	(sp)+,a3
	bra.w	c_0295a
c_028de:
	moveq	#-1,d0
	move.l	d0,-$7e66(a6)
	move.l	-$7e96(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e92(a6),d0
	subq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02952
c_028fe:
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
	blt.w	c_02942
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,$09,'Bad line number',$00
	jsr	$13e8(a5)
	jmp	(c_03be4-code).l
	bra.w	c_02948
c_02942:
	move.l	-$7fe6(a6),-$7e66(a6)
c_02948:
	move.l	-$7fe2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7fe2(a6)
c_02952:
	cmp.l	a3,d0
	ble.w	c_028fe
	movea.l	(sp)+,a3
c_0295a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	55,'Compiling data / unlinking unused library statements...'
	jsr	$13e8(a5)
	moveq	#2,d1
	move.l	-$7eaa(a6),d0
	lsr.l	d1,d0
	subq.l	#1,d0
	move.l	d0,-$7c92(a6)
	move.l	-$7eb2(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_029c4
	divs.w	d1,d0
	bvs.s	c_029c4
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_029cc
c_029c4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_029cc:
	subq.l	#1,d0
	move.l	d0,-$7e6e(a6)
	move.l	-$7c92(a6),d0
	move.l	d0,-(sp)
	move.w	#$83f4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e92(a6),token_ptr(a6)
	move.l	-$7e96(a6),-$7cae(a6)
	moveq	#0,d0
	move.l	d0,-$7e66(a6)
	move.l	token_ptr(a6),-$7c9a(a6)
	move.l	var_table(a6),-$7ca2(a6)
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$0014		; add.l	#$14,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	-$7c0c(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-$7c96(a6)
	moveq	#0,d0
	move.l	d0,-$7e86(a6)
c_02a2c:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_02a2c
	moveq	#0,d1
	jsr	$13e8(a5)
	tst.l	-$7e62(a6)
	beq.w	c_02a52
	jmp	(c_03be4-code).l
c_02a52:
	move.l	-$7c96(a6),-$7fe2(a6)
	move.l	var_table(a6),d0
	move.l	d0,-$7e9e(a6)
	move.l	name_area(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e9e(a6),d0
	bra.w	c_02b54
c_02a72:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	dc.w	$90bc,$0000,$0600		; sub.l	#$600,d0
	bge.w	c_02b12
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e76(a6)
c_02a98:
	move.l	-$7e76(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02ab0
	subq.l	#1,-$7e76(a6)
	bra.w	c_02a98
c_02ab0:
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
	beq.s	c_02ace
	moveq	#0,d1
	move.b	(a0),d1
c_02ace:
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
	beq.s	c_02af2
	move.b	(a0),d0
c_02af2:
	move.l	(sp)+,d1
	cmp.l	d2,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_02b0e
	moveq	#6,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02b0e:
	bra.w	c_02b46
c_02b12:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bne.w	c_02b2c
	moveq	#6,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02b2c:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	bne.w	c_02b46
	moveq	#5,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a2
	bset	d2,(a2)
c_02b46:
	addq.l	#4,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7e9e(a6)
c_02b54:
	cmp.l	a3,d0
	ble.w	c_02a72
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02baa
c_02b72:
	move.l	#$46000000,d1
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	and.l	d1,d0
	dc.w	$90bc,$4200,$0000		; sub.l	#$42000000,d0
	bne.w	c_02ba0
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_21572-code).l
	addq.l	#4,sp
c_02ba0:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02baa:
	cmp.l	a3,d0
	ble.w	c_02b72
	movea.l	(sp)+,a3
	tst.l	-$7e62(a6)
	beq.w	c_02bc0
	jmp	(c_03be4-code).l
c_02bc0:
	move.l	var_table(a6),-$7e9e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02d4c
c_02bdc:
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	add.l	-$7c96(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e86(a6)
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	dc.w	$90bc,$0000,$0600		; sub.l	#$600,d0
	bge.w	c_02c4e
	move.l	-$7e86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	subq.l	#2,d0
	bne.w	c_02c4a
	move.l	-$7e86(a6),d1
	moveq	#64,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_02c2a
	jmp	(c_02cd6-code).l
	bra.w	c_02c4a
c_02c2a:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02c4a
	jmp	(c_02cd6-code).l
c_02c4a:
	bra.w	c_02d3e
c_02c4e:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#8,d0
	bge.w	c_02c76
	move.l	-$7e86(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	subq.l	#2,d0
	bne.w	c_02c72
	jmp	(c_02cd6-code).l
c_02c72:
	bra.w	c_02d3e
c_02c76:
	move.l	-$7e86(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_02d3e
	moveq	#8,d0
	move.l	-$7e9e(a6),d1
	movea.l	d1,a0
	move.l	(a0),d1
	add.l	name_area(a6),d1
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
	beq.w	c_02d3e
	move.l	-$7e66(a6),d0
	move.l	d0,-(sp)
	jsr	(find_line-code).l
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
	beq.w	c_02d38
c_02cd6:
	tst.l	-$7e62(a6)
	bne.w	c_02d0a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	29,'Undefined statements or DIMs:'
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_02d0a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b406-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_02d38:
	move.l	$6c(a5),$68(a5)
c_02d3e:
	addq.l	#4,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02d4c:
	cmp.l	a3,d0
	ble.w	c_02bdc
	movea.l	(sp)+,a3
	tst.l	-$7e62(a6)
	beq.w	c_02d62
	jmp	(c_03be4-code).l
c_02d62:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02dfc
c_02d78:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$7000000,d0
	and.l	d1,d0
	dc.w	$90bc,$0500,$0000		; sub.l	#$5000000,d0
	bne.w	c_02df2
	tst.l	-$7fda(a6)
	bne.w	c_02dc4
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'Unused statements:',$16
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
c_02dc4:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b406-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,';'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_02df2:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02dfc:
	cmp.l	a3,d0
	ble.w	c_02d78
	movea.l	(sp)+,a3
	tst.l	-$7fda(a6)
	beq.w	c_02e12
	moveq	#0,d1
	jsr	$13e8(a5)
c_02e12:
	move.l	-$7c96(a6),-$7fe2(a6)
	move.l	var_table(a6),d0
	move.l	d0,-$7e9e(a6)
	move.l	name_area(a6),d0
	subq.l	#4,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e9e(a6),d0
	bra.w	c_02f20
c_02e32:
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
	beq.w	c_02f12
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
	ble.w	c_02ef0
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
	beq.w	c_02e9a
	movea.l	-$7c40(a6),a0
	move.l	$2c(a0),d0
	addq.l	#1,d0
	movea.l	-$7c40(a6),a0
	move.l	d0,$2c(a0)
	bra.w	c_02eec
c_02e9a:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_02eca
	movea.l	-$7c40(a6),a0
	move.l	$28(a0),d0
	addq.l	#1,d0
	movea.l	-$7c40(a6),a0
	move.l	d0,$28(a0)
	bra.w	c_02eec
c_02eca:
	movea.l	-$7c40(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	-$7c40(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_02eec:
	bra.w	c_02f12
c_02ef0:
	movea.l	-$7c40(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	movea.l	-$7c40(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_02f12:
	addq.l	#4,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	addq.l	#4,d0
	move.l	d0,-$7e9e(a6)
c_02f20:
	cmp.l	a3,d0
	ble.w	c_02e32
	movea.l	(sp)+,a3
	move.l	#$ffff8000,-$7dee(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_02fae
c_02f44:
	movea.l	-$7c2c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dee(a6),(a2)
	movea.l	-$7c40(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7bf0(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_02f7e
	neg.l	d1
c_02f7e:
	tst.l	d0
	bpl.s	c_02f86
	not.w	(sp)
	neg.l	d0
c_02f86:
	cmp.l	d1,d0
	bcc.s	c_02f8c
	exg	d0,d1
c_02f8c:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_02fa0
	neg.l	d0
c_02fa0:
	add.l	d0,-$7dee(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_02fae:
	cmp.l	a3,d0
	ble.w	c_02f44
	movea.l	(sp)+,a3
	movea.l	-$7c2c(a6),a0
	move.l	-$7dee(a6),(a0)
	movea.l	-$7c40(a6),a0
	move.l	(a0),d1
	movea.l	-$7bf0(a6),a0
	move.l	(a0),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_02fd2
	neg.l	d1
c_02fd2:
	tst.l	d0
	bpl.s	c_02fda
	not.w	(sp)
	neg.l	d0
c_02fda:
	cmp.l	d1,d0
	bcc.s	c_02fe0
	exg	d0,d1
c_02fe0:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_02ff4
	neg.l	d0
c_02ff4:
	add.l	d0,-$7dee(a6)
	movea.l	-$7c2c(a6),a0
	move.l	-$7dee(a6),$28(a0)
	movea.l	-$7c40(a6),a0
	move.l	$28(a0),d1
	movea.l	-$7bf0(a6),a0
	move.l	$28(a0),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_0301a
	neg.l	d1
c_0301a:
	tst.l	d0
	bpl.s	c_03022
	not.w	(sp)
	neg.l	d0
c_03022:
	cmp.l	d1,d0
	bcc.s	c_03028
	exg	d0,d1
c_03028:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_0303c
	neg.l	d0
c_0303c:
	add.l	d0,-$7dee(a6)
	cmpi.l	#$7ffe,-$7dee(a6)
	ble.w	c_03070
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,$09,'* Too many variables'
	jsr	$13e8(a5)
	jmp	(c_03be4-code).l
c_03070:
	movea.l	-$7c40(a6),a0
	move.l	$2c(a0),d1
	movea.l	-$7c40(a6),a0
	move.l	$1c(a0),d0
	add.l	d1,d0
	move.l	d0,-$7e6a(a6)
	move.l	-$7e6e(a6),d0
	move.l	d0,-(sp)
	move.w	#$83f8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e6a(a6),d0
	move.l	d0,-(sp)
	move.w	#$83fc,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	-$7e6a(a6),d0
	move.l	d0,-(sp)
	move.w	#$8400,d0
	moveq	#1,d1
	move.l	#$ffff0030,d2
	jsr	$13f0(a5)
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	var_table(a6),-$7e9e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03486
c_030f0:
	movea.l	-$7c0c(a6),a2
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
	beq.w	c_03478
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
	ble.w	c_031ee
	movea.l	-$7c0c(a6),a2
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
	beq.w	c_03158
	jsr	(c_22960-code).l
	bra.w	c_031ea
c_03158:
	move.l	-$7e9e(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_03178
	moveq	#10,d0
	move.l	d0,-$7e86(a6)
c_03178:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$ff000000,d1
	and.l	d0,d1
	movea.l	-$7c2c(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d2
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	movea.l	-$7bf0(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c2c(a6),a2
	move.l	-$7e86(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	d1,d0
	movea.l	-$7c2c(a6),a2
	move.l	-$7e86(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_031ea:
	bra.w	c_03478
c_031ee:
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_03478
	jsr	(c_22960-code).l
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b406-code).l
	addq.l	#4,sp
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MULTITASKING_ALWAYS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03264
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000001,(a2)
c_03264:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	36,'PROC MULTITASKING_BETWEEN_STATEMENTS',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_032bc
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000002,(a2)
c_032bc:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'PROC TRACE_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_032fc
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000003,(a2)
c_032fc:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'PROC TRACE_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0333e
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000004,(a2)
c_0333e:
	move.l	$6c(a5),$68(a5)
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_03394
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,'PROC FPU_ERRORS_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0338e
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000005,(a2)
c_0338e:
	move.l	$6c(a5),$68(a5)
c_03394:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_033e4
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'PROC FPU_ERRORS_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_033de
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000006,(a2)
c_033de:
	move.l	$6c(a5),$68(a5)
c_033e4:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'PROC MEMORY_MOVE_BACK'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03426
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000007,(a2)
c_03426:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,'PROC MEMORY_MOVE_FORWARD',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_03472
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	#$10000008,(a2)
c_03472:
	move.l	$6c(a5),$68(a5)
c_03478:
	addq.l	#4,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03486:
	cmp.l	a3,d0
	ble.w	c_030f0
	movea.l	(sp)+,a3
	move.l	-$7cb6(a6),d0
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
	move.l	-$7cb2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e338-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7caa(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c52(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21132-code).l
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
	sub.l	-$7ca6(a6),d0
	cmp.l	-$7caa(a6),d0
	beq.w	c_03538
	move.l	$4.l,d0
	move.l	d0,-$7fe6(a6)
	movem.l	d6-d7/a3-a6,-(sp)
	movea.l	-$7fe6(a6),a1
	lea	$40(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d6-d7/a3-a6
	movea.l	$24(a5),a0
	move.l	d0,$6(a0)
c_03538:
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
	jsr	(c_03cca-code).l
	move.l	code_ptr(a6),-$7d5e(a6)
	move.l	-$7e5e(a6),d0
	add.l	-$7e5a(a6),d0
	cmp.l	code_ptr(a6),d0
	bge.w	c_035e0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'Out of system memory by',$16
	jsr	$13e0(a5)
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	sub.l	-$7e5e(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' bytes',$00
	jsr	$13e8(a5)
	jmp	(c_03be4-code).l
c_035e0:
	move.l	-$7e62(a6),d0
	tst.l	d0
	beq.w	c_035f0
	jmp	(c_03be4-code).l
c_035f0:
	moveq	#0,d1
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e56(a6)
	jsr	(c_03cca-code).l
	move.l	code_ptr(a6),d0
	cmp.l	-$7d5e(a6),d0
	beq.w	c_0362c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	15,$09,'*1 Phase error'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_0362c:
	move.l	-$7e62(a6),d0
	tst.l	d0
	beq.w	c_0363c
	jmp	(c_03be4-code).l
c_0363c:
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c76(a6),a1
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
	beq.w	c_036c8
	moveq	#6,d0
	move.l	d0,-$7fe2(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_036ae
c_03690:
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
c_036ae:
	cmp.l	a3,d0
	ble.w	c_03690
	movea.l	(sp)+,a3
	lea	-$7c76(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$16d4(a5)			; KILL
	move.l	$6c(a5),$68(a5)
c_036c8:
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	-$7c76(a6),a1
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
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03730
c_03704:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$20000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_03726
	addq.l	#1,-$7e7a(a6)
c_03726:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03730:
	cmp.l	a3,d0
	ble.w	c_03704
	movea.l	(sp)+,a3
	move.l	-$7d72(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.w	-$7c66(a6),d0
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
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	dc.w	$d0bc,$0000,$0028		; add.l	#$28,d0
	move.l	d0,(a0)
	move.l	$6c(a5),$68(a5)
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_0379a
	move.l	#$20465055,-$7fe6(a6)
	bra.w	c_037a2
c_0379a:
	move.l	#$20424153,-$7fe6(a6)
c_037a2:
	move.l	-$7d72(a6),d0
	dc.w	$d0bc,$0000,$0055		; add.l	#$55,d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d1
	swap	d1
	ext.l	d1
	moveq	#127,d0
	and.l	d1,d0
	move.b	d0,(a0)
	move.l	-$7d72(a6),d0
	dc.w	$d0bc,$0000,$0112		; add.l	#$112,d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
	move.l	-$7d72(a6),d2
	move.l	#$11c,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	-$7e92(a6),d0
	sub.l	-$7e96(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	-$7e7a(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	moveq	#0,d1
	move.w	-$7c66(a6),d1
	addq.l	#1,d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c40(a6),a0
	move.l	$4(a0),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	movea.l	-$7c40(a6),a0
	move.l	$8(a0),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	movea.l	-$7c40(a6),a0
	move.l	$10(a0),d1
	add.l	d1,d1
	movea.l	-$7c40(a6),a0
	move.l	$c(a0),d0
	lsl.l	#2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	movea.l	-$7c40(a6),a0
	move.l	(a0),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	movea.l	-$7c40(a6),a0
	move.l	$28(a0),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	#$28,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	-$7e3a(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	-$7cb6(a6),-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	-$7e5a(a6),d2
	move.l	code_ptr(a6),d1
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
	bra.w	c_03956
c_03910:
	move.l	-$7d6a(a6),d0
	movea.l	d0,a0
	move.l	-$7e9e(a6),d0
	movea.l	d0,a1
	move.w	(a1),d0
	ext.l	d0
	move.w	d0,(a0)
	move.l	-$7d6a(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	movea.l	-$7c08(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,(a0)
	move.l	-$7d6a(a6),d2
	moveq	#6,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	addq.l	#6,-$7e9e(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03956:
	cmp.l	a3,d0
	ble.w	c_03910
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7c92(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03a08
c_03974:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$20000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_039fe
	moveq	#2,d1
	move.l	-$7fe2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b406-code).l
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
	bmi.s	c_039c4
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_039c4
	clr.w	d1
c_039c4:
	moveq	#8,d2
	cmp.w	d1,d2
	bcc.s	c_039cc
	move.w	d2,d1
c_039cc:
	move.l	d0,d2
	ext.l	d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
c_039fe:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03a08:
	cmp.l	a3,d0
	ble.w	c_03974
	movea.l	(sp)+,a3
	lea	-$7c6a(a6),a0
	move.l	(a0)+,d2
	moveq	#0,d1
	move.w	(a0)+,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c66(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_03a52
	move.l	-$7d6a(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)
	move.l	-$7d6a(a6),d2
	moveq	#1,d1
	moveq	#1,d0
	jsr	$1814(a5)			; PUT channel (d0), string (d2, its length in d1); or PUT channel, address (d2), length (d1)
c_03a52:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	moveq	#9,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_03a9c
c_03a66:
	movea.l	-$7bec(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	jsr	$15b8(a5)			; MKIL$
	jsr	$14e0(a5)			; MIRROR$
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	jsr	(c_03c82-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_03a9c:
	cmp.l	a3,d0
	ble.w	c_03a66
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
	sub.l	code_ptr(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,' System'
	jsr	$13e8(a5)
	moveq	#0,d1
	jsr	$13e8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	11,'Bytes used:'
	jsr	$13e0(a5)
	move.l	-$7cde(a6),d0
	sub.l	-$7fe6(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	6,' BASIC',$00
	jsr	$13e8(a5)
	moveq	#11,d0
	jsr	$1560(a5)			; TAB (n); in a PRINT
	move.l	-$7cda(a6),d0
	sub.l	-$7e5e(a6),d0
	add.l	code_ptr(a6),d0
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
	sub.l	-$7db2(a6),d0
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
	move.l	d0,-$7cd6(a6)
c_03be4:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,$1b,'H',$1b,'H',$16
	jsr	$13e0(a5)
c_03bf2:
	jsr	$1544(a5)			; INKEY$
	move.w	d1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_03c0a
	move.l	$6c(a5),$68(a5)
	bra.w	c_03bf2
c_03c0a:
	move.l	-$7fda(a6),d1
	move.l	-$7cd6(a6),d0
	not.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_03c30
	moveq	#1,d0
	jsr	$1540(a5)			; INPUT$(n,channel): the channel chosen before it (jsr $1460(a5))
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_03c30:
	cmpi.l	#$140,-$7ec2(a6)
	bne.w	c_03c50
	moveq	#0,d1
	moveq	#0,d0
	moveq	#16,d2
	jsr	$16c0(a5)			; SCREEN a,b,c: d1, d0, d2 (0 for those left out)
	move.l	-$7e9a(a6),d0
	move.w	d0,$ff8246.l
c_03c50:
	moveq	#-1,d0
	tst.l	d0
	beq.w	c_03c72
	move.l	-$7cea(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_03c72
	jsr	$1390(a5)			; END
c_03c72:
	jsr	$138c(a5)			; CLEAR
	jmp	(line_0-code).l
c_03c7c:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_03c82:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_03c7c(pc)
	move.l	-$7d6a(a6),d0
	movea.l	d0,a0
	move.l	-$7d8e(a6),d0
	move.l	d0,(a0)
	move.l	-$7d6a(a6),d2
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
	bne.w	c_03cc8
	jsr	$17cc(a5)
c_03cc8:
	rts
c_03cca:
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	7,'#     0'
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d82(a6)
	moveq	#0,d0
	move.l	d0,-$7d7a(a6)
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
	move.l	d0,trace_on(a6)
	moveq	#1,d0
	move.l	d0,-$7d8a(a6)
	moveq	#0,d0
	move.l	d0,-$7cc2(a6)
	moveq	#0,d0
	move.l	d0,-$7cbe(a6)
	move.l	-$7e92(a6),token_ptr(a6)
	move.l	var_table(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7e42(a6)
	move.l	-$7e5a(a6),code_ptr(a6)
	move.l	-$7e96(a6),-$7e3e(a6)
	jsr	(c_03de0-code).l
c_03d4e:
	jsr	(c_0410a-code).l
	move.l	-$7e42(a6),d0
	cmp.l	token_ptr(a6),d0
	bge.w	c_03d4e
	tst.l	-$7e3a(a6)
	bne.w	c_03d72
	move.l	code_ptr(a6),-$7e3a(a6)
	bra.w	c_03da0
c_03d72:
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e16(a6),-(sp)
	jsr	(c_1e504-code).l
	addq.l	#8,sp
	move.l	code_ptr(a6),d0
	addq.l	#4,d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e36(a6),-(sp)
	jsr	(c_1e504-code).l
	addq.l	#8,sp
c_03da0:
	move.l	#$ffffff,-(sp)
	jsr	(c_1e53a-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	rts
c_03de0:
	move.l	-$7e42(a6),d0
	cmp.l	token_ptr(a6),d0
	blt.w	c_04108
	subq.l	#1,token_ptr(a6)
c_03df0:
	addq.l	#1,token_ptr(a6)
c_03df4:
	move.l	-$7e3e(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	move.l	token_ptr(a6),d0
	sub.l	-$7e92(a6),d0
	cmp.l	d1,d0
	bne.w	c_040dc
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
	bne.w	c_03e48
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	movea.l	-$7c08(a6),a2
	move.l	-$7e4e(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_03e84
c_03e48:
	movea.l	-$7c08(a6),a2
	move.l	-$7e4e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	cmp.l	d1,d0
	beq.w	c_03e84
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	15,$09,'*2 Phase error'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_03e84:
	addq.l	#1,-$7e4e(a6)
	move.l	-$7e66(a6),d0
	addq.l	#1,d0
	ext.l	d0
	tst.l	d0
	beq.w	c_040d0
	move.l	-$7e72(a6),d0
	tst.l	d0
	beq.w	c_03eda
	cmpi.l	#$fffe,-$7e66(a6)
	bne.w	c_03eda
	move.l	-$7e3e(a6),d0
	subq.l	#6,d0
	sub.l	-$7e96(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03ece
	divs.w	d1,d0
	bvs.s	c_03ece
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03ed6
c_03ece:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03ed6:
	move.l	d0,-$7e66(a6)
c_03eda:
	tst.l	-$7d82(a6)
	ble.w	c_03f32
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
	bcc.s	c_03f1e
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_03f1e:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d82(a6)
	bra.w	c_040c6
c_03f32:
	move.l	-$7d7a(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03f4e
	divs.w	d1,d0
	bvs.s	c_03f4e
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03f56
c_03f4e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03f56:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e66(a6),d0
	moveq	#10,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03f76
	divs.w	d1,d0
	bvs.s	c_03f76
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03f7e
c_03f76:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03f7e:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	c_03fb2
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
	bra.w	c_040c6
c_03fb2:
	move.l	-$7d7a(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03fce
	divs.w	d1,d0
	bvs.s	c_03fce
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03fd6
c_03fce:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03fd6:
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7e66(a6),d0
	moveq	#100,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_03ff6
	divs.w	d1,d0
	bvs.s	c_03ff6
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_03ffe
c_03ff6:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_03ffe:
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bne.w	c_04074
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
	bne.s	c_0403c
	divs.w	d1,d0
	bvs.s	c_0403c
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_04044
c_0403c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_04044:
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
	bra.w	c_040c6
c_04074:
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
	bcc.s	c_040b0
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_040b0:
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d82(a6)
	move.l	-$7e66(a6),-$7d7a(a6)
c_040c6:
	move.l	-$7e66(a6),-$7d7a(a6)
	bra.w	c_040d8
c_040d0:
	move.l	#$438,-$7e3e(a6)
c_040d8:
	bra.w	c_03df4
c_040dc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_03df0
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	c_04108
	addq.l	#1,token_ptr(a6)
	jmp	(c_03df0-code).l
c_04108:
	rts
c_0410a:
	bra.w	c_0411c
c_0410e:
	move.l	(sp)+,string_free_after_if(a6)
	move.l	(sp)+,-$7e2e(a6)
	move.l	(sp)+,-$7e32(a6)
	rts
c_0411c:
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e2e(a6),-(sp)
	move.l	string_free_after_if(a6),-(sp)
	pea	c_0410e(pc)
	move.l	token_ptr(a6),d0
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
	beq.w	c_04172
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	token_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,token_ptr(a6)
	jmp	(end_statement-code).l
c_04172:
	moveq	#16,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_04186
	addq.l	#2,token_ptr(a6)
	jmp	(end_statement-code).l
c_04186:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_041e4
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_041ba
	move.l	-$7e7e(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-$7e7e(a6)
	addq.l	#2,token_ptr(a6)
	jmp	(end_statement-code).l
c_041ba:
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_041e4
	move.l	-$7e7e(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	addq.l	#2,token_ptr(a6)
	jmp	(end_statement-code).l
c_041e4:
	moveq	#2,d0
	cmp.l	-$7e7e(a6),d0
	bne.w	c_0421e
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0421e
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_04212
	jsr	(compile_expression-code).l
c_04212:
	moveq	#0,d0
	move.l	d0,-$7e7e(a6)
	jmp	(end_statement-code).l
c_0421e:
	tst.l	-$7e7e(a6)
	beq.w	dispatch_statement
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_0425c
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_04264
c_0425c:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_04264:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	bne.w	c_0427a
	jsr	(c_03de0-code).l
c_0427a:
	rts

;------------------------------------------------------------------------------
; Before a statement: when TRACE_ON is in force (trace_on) emits jsr $1388(a5), runtime routine 0, then
; dispatches on the token (ENDIF goes to end_statement with no code of its own, so its trace call is all
; there is).
;------------------------------------------------------------------------------
dispatch_statement:
	addq.l	#1,token_ptr(a6)
	move.l	trace_on(a6),d0
	tst.l	d0
	beq.w	c_04298
	move.l	#$0,-(sp)			; TRACE_ON: jsr $1388(a5)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_04298:
	moveq	#3,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	if_statement
	jmp	(end_statement-code).l

;------------------------------------------------------------------------------
; IF: compiles the condition, then the test.  After a comparison (the last token $cb-$d0) the Scc just written
; is turned into a Bcc and the string free waits until after the IF (string_free_after_if).
;------------------------------------------------------------------------------
if_statement:
	moveq	#6,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04530
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_03de0-code).l
c_0430e:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	beq.w	c_0434e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,$09,'IF without THEN',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	jsr	(c_0410a-code).l
	bra.w	c_0430e
c_0434e:
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	token_ptr(a6),d0
	move.l	d0,-$7e32(a6)
	addq.l	#2,token_ptr(a6)
	cmpi.l	#$cb,-$7e2e(a6)
	sge	d1
	cmpi.l	#$d1,-$7e2e(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	if_test_value
	subq.l	#6,code_ptr(a6)
	move.l	#$6100,d1
	move.l	code_ptr(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e2e(a6)
	addq.l	#2,code_ptr(a6)
	move.l	pending_string_free(a6),string_free_after_if(a6)
	moveq	#0,d0
	move.l	d0,pending_string_free(a6)
	bra.w	c_0442e

;------------------------------------------------------------------------------
; IF with a condition that is not a comparison: if the condition left string temporaries (pending_string_free)
; the string free move.l $6c(a5),$68(a5) is emitted here, BEFORE tst.l d0 and beq.w.  4.08E never does
; this (its IF_END keeps the free until after the IF).
;------------------------------------------------------------------------------
if_test_value:
	move.l	pending_string_free(a6),d0
	tst.l	d0
	beq.w	c_0440a
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l		; the string free before tst.l d0
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,pending_string_free(a6)
c_0440a:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l		; tst.l d0
	lea	$c(sp),sp
	jsr	(emit_beq_w-code).l
	moveq	#0,d0
	move.l	d0,string_free_after_if(a6)
c_0442e:
	jsr	(c_03de0-code).l
c_04434:
	move.l	-$7e32(a6),d1
	cmp.l	token_ptr(a6),d1
	sgt	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_04462
	jsr	(c_0410a-code).l
	bra.w	c_04434
c_04462:
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#2,d1
	seq	d1
	move.l	-$7e32(a6),d0
	cmp.l	token_ptr(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_044ec
	move.l	code_ptr(a6),d0
	addq.l	#4,d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	add.l	token_ptr(a6),d0
	move.l	d0,-$7e32(a6)
	jsr	(emit_bra_w-code).l
	addq.l	#2,token_ptr(a6)
	jsr	(c_03de0-code).l
c_044d6:
	move.l	-$7e32(a6),d0
	cmp.l	token_ptr(a6),d0
	ble.w	c_044ec
	jsr	(c_0410a-code).l
	bra.w	c_044d6
c_044ec:
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	string_free_after_if(a6),d0
	tst.l	d0
	beq.w	c_0452a
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0452a:
	jmp	(end_statement-code).l
c_04530:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_05916
	bra.w	c_04544
c_0453e:
	move.l	(sp)+,-$7d7e(a6)
	rts
c_04544:
	move.l	trace_on(a6),d0
	lea	-$7d7e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_0453e(pc)
	move.l	token_ptr(a6),-$7e32(a6)
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,token_ptr(a6)
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	bra.w	c_045a2
c_04598:
	move.l	(sp)+,-$7cbe(a6)
	move.l	(sp)+,-$7cc2(a6)
	rts
c_045a2:
	moveq	#8,d0
	lea	-$7cc2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_04598(pc)
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d1
	subq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00f3		; sub.l	#$f3,d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_045fe
	moveq	#3,d0
	move.l	d0,-$7e1e(a6)
c_045fe:
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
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
	beq.w	c_04660
	move.l	-$7e26(a6),d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_04660:
	move.l	-$7e22(a6),-$7fca(a6)
	jsr	(c_11e7a-code).l
	move.l	-$7fe6(a6),-$7e22(a6)
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#2,d1
	cmp.l	-$7e26(a6),d1
	sgt	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d7e(a6),d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_046d8
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
	bra.w	c_04722
c_046d8:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#9,d0
	move.l	d0,-$7cc2(a6)
c_04722:
	moveq	#16,d1
	moveq	#4,d2
	movem.l	d1-d2,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	cmp.l	d2,d0
	bge.s	c_04742
	move.l	d2,d0
c_04742:
	lsl.l	d1,d0
	add.l	d0,-$7cc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#45,d1
	sub.l	d1,d0
	bne.w	c_0549c
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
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
	beq.w	c_04a92
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_04900
	jsr	(c_058ba-code).l
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04844
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_04866
c_04844:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_04866:
	tst.l	-$7dc2(a6)
	bge.w	c_04880
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	bra.w	c_0488e
c_04880:
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
c_0488e:
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_048d8
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_048fa
c_048d8:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_048fa:
	jmp	(EXNEXT-code).l
c_04900:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_04a92
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_058ba-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_049d6
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_049f8
c_049d6:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_049f8:
	tst.l	-$7dc2(a6)
	bge.w	c_04a12
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	bra.w	c_04a20
c_04a12:
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
c_04a20:
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04a6a
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_04a8c
c_04a6a:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_04a8c:
	jmp	(EXNEXT-code).l
c_04a92:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
	moveq	#16,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	lsl.l	d1,d0
	add.l	d0,-$7cc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	code_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7dc2(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$6f,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_04b6a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	bra.w	c_04bce
c_04b6a:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_04b9e
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	bra.w	c_04bce
c_04b9e:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
c_04bce:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$6c,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_04da4
	jsr	(c_058ba-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04cca
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_04cec
c_04cca:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_04cec:
	move.l	code_ptr(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04d5a
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_04d9e
c_04d5a:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_04d9e:
	jmp	(EXNEXT-code).l
c_04da4:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_04f56
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_058ba-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04e7c
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_04e9e
c_04e7c:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_04e9e:
	move.l	code_ptr(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_04f0c
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_04f50
c_04f0c:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_04f50:
	jmp	(EXNEXT-code).l
c_04f56:
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_05198
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f9e(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	jsr	(c_058ba-code).l
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$33,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$c,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(EXNEXT-code).l
c_05198:
	tst.l	-$7e26(a6)
	bne.w	c_05498
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f9e(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	jsr	(c_058ba-code).l
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$13,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$34,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),d0
	sub.l	-$7dc2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7dc2(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$14,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(EXNEXT-code).l
c_05498:
	bra.w	EXNEXT
c_0549c:
	moveq	#3,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_055d4
	jsr	(c_058ba-code).l
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_05532
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_05554
c_05532:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_05554:
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_055ac
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_055ce
c_055ac:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_055ce:
	jmp	(EXNEXT-code).l
c_055d4:
	moveq	#2,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_0574e
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_058ba-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_056ac
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	bra.w	c_056ce
c_056ac:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
c_056ce:
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	-$7d7e(a6),d0
	tst.l	d0
	beq.w	c_05726
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_05748
c_05726:
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_05748:
	jmp	(EXNEXT-code).l
c_0574e:
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_057e8
	jsr	(c_058ba-code).l
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$93,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(EXNEXT-code).l
c_057e8:
	tst.l	-$7e26(a6)
	bne.w	EXNEXT
	jsr	(c_058ba-code).l
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$92,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	move.l	-$7e2e(a6),d0
	addq.l	#2,d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	jsr	(c_05898-code).l
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$a,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp

EXNEXT:
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_05892
	addq.l	#3,token_ptr(a6)
c_05892:
	jmp	(end_statement-code).l
c_05898:
	move.l	-$7cbe(a6),d0
	tst.l	d0
	beq.w	c_058b8
	move.l	code_ptr(a6),d0
	sub.l	-$7cbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cbe(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
c_058b8:
	rts
c_058ba:
	bra.w	c_058c8
c_058be:
	move.l	(sp)+,-$7dc2(a6)
	move.l	(sp)+,-$7e22(a6)
	rts
c_058c8:
	move.l	-$7e22(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	pea	c_058be(pc)
	jsr	(emit_bra_w-code).l
	jsr	(c_03de0-code).l
c_058e0:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#9,d1
	sub.l	d1,d0
	beq.w	c_058fc
	jsr	(c_0410a-code).l
	bra.w	c_058e0
c_058fc:
	move.l	trace_on(a6),d0
	tst.l	d0
	beq.w	c_05914
	move.l	#$0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_05914:
	rts
c_05916:
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_05b06
	bra.w	c_0592e
c_05924:
	move.l	(sp)+,-$7cbe(a6)
	move.l	(sp)+,-$7cc2(a6)
	rts
c_0592e:
	moveq	#10,d0
	lea	-$7cc2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05924(pc)
	move.l	token_ptr(a6),-$7e32(a6)
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	token_ptr(a6),d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),d0
	addq.l	#2,d0
	move.l	d0,token_ptr(a6)
	move.l	code_ptr(a6),-$7e2e(a6)
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_059ae
	move.l	-$7d86(a6),d0
	tst.l	d0
	beq.w	c_059ae
	move.l	#$7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
c_059ae:
	move.l	pending_string_free(a6),d0
	tst.l	d0
	beq.w	c_059dc
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,pending_string_free(a6)
c_059dc:
	jsr	(c_03de0-code).l
c_059e2:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	beq.w	c_059fc
	jsr	(c_0410a-code).l
	bra.w	c_059e2
c_059fc:
	move.l	trace_on(a6),d0
	tst.l	d0
	beq.w	c_05a14
	move.l	#$0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_05a14:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	cmpi.l	#$cb,-$7e32(a6)
	sge	d1
	cmpi.l	#$d1,-$7e32(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_05aa8
	subq.l	#6,code_ptr(a6)
	move.l	#$6100,d1
	move.l	code_ptr(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	bra.w	c_05ace
c_05aa8:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
c_05ace:
	move.l	-$7e2e(a6),d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	move.l	-$7cbe(a6),d0
	tst.l	d0
	beq.w	c_05b00
	move.l	code_ptr(a6),d0
	sub.l	-$7cbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cbe(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
c_05b00:
	jmp	(end_statement-code).l
c_05b06:
	moveq	#11,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_05cf6
	bra.w	c_05b1e
c_05b14:
	move.l	(sp)+,-$7cbe(a6)
	move.l	(sp)+,-$7cc2(a6)
	rts
c_05b1e:
	moveq	#11,d0
	lea	-$7cc2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d0
	lea	-$7cbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_05b14(pc)
	addq.l	#2,token_ptr(a6)
	move.l	code_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	beq.w	c_05bea
	subq.l	#6,code_ptr(a6)
	move.l	#$6100,d1
	move.l	code_ptr(a6),d2
	movea.l	d2,a0
	move.w	(a0),d2
	ext.l	d2
	move.l	#$f00,d0
	and.l	d2,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e2e(a6)
	addq.l	#2,code_ptr(a6)
	bra.w	c_05c08
c_05bea:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	jsr	(emit_beq_w-code).l
c_05c08:
	jsr	(c_03de0-code).l
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_05c36
	move.l	-$7d86(a6),d0
	tst.l	d0
	beq.w	c_05c36
	move.l	#$7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
c_05c36:
	move.l	pending_string_free(a6),d0
	tst.l	d0
	beq.w	c_05c64
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,pending_string_free(a6)
c_05c64:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	beq.w	c_05c7e
	jsr	(c_0410a-code).l
	bra.w	c_05c64
c_05c7e:
	move.l	trace_on(a6),d0
	tst.l	d0
	beq.w	c_05c96
	move.l	#$0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_05c96:
	addq.l	#1,token_ptr(a6)
	move.l	#$0,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	-$7e32(a6),d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	move.l	-$7cbe(a6),d0
	tst.l	d0
	beq.w	c_05cda
	move.l	code_ptr(a6),d0
	sub.l	-$7cbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cbe(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
c_05cda:
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_05cf6:
	moveq	#13,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_05e0a
	addq.l	#3,token_ptr(a6)
	jsr	(emit_bra_w-code).l
	tst.l	-$7e3a(a6)
	bne.w	c_05d48
	move.l	code_ptr(a6),-$7e3a(a6)
	move.l	code_ptr(a6),-$7e16(a6)
	addq.l	#4,code_ptr(a6)
	jsr	(c_05dbc-code).l
	move.l	code_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e36(a6)
	move.l	#$0,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
	bra.w	c_05da0
c_05d48:
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e16(a6),-(sp)
	jsr	(c_1e504-code).l
	addq.l	#8,sp
	move.l	code_ptr(a6),-$7e16(a6)
	addq.l	#4,code_ptr(a6)
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e36(a6),-(sp)
	jsr	(c_1e504-code).l
	addq.l	#8,sp
	jsr	(c_05dbc-code).l
	move.l	code_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e36(a6)
	move.l	#$0,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
c_05da0:
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_05dbc:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_05dbc
	rts
c_05e0a:
	moveq	#14,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_06c78

PROCIN:
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	moveq	#7,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_05e6c
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_22aec-code).l
	addq.l	#4,sp
	addq.l	#2,token_ptr(a6)
	jmp	(end_statement-code).l
c_05e6c:
	moveq	#6,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_06c78
	movea.l	-$7c0c(a6),a2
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
	beq.w	c_05f90
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_05ed4
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1dfb0-code).l
	addq.l	#8,sp
c_05ed4:
	moveq	#2,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05ef6
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1df48-code).l
	addq.l	#8,sp
c_05ef6:
	moveq	#3,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f06
	moveq	#1,d0
	move.l	d0,trace_on(a6)
c_05f06:
	moveq	#4,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f16
	moveq	#0,d0
	move.l	d0,trace_on(a6)
c_05f16:
	moveq	#5,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f26
	moveq	#1,d0
	move.l	d0,-$7d8a(a6)
c_05f26:
	moveq	#6,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f36
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
c_05f36:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f46
	moveq	#-1,d0
	move.l	d0,-$7e1a(a6)
c_05f46:
	moveq	#8,d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_05f56
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
c_05f56:
	addq.l	#2,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_05f8a
c_05f6a:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#62,d1
	sub.l	d1,d0
	ble.w	c_05f6a
	addq.l	#1,token_ptr(a6)
c_05f8a:
	jmp	(end_statement-code).l
c_05f90:
	movea.l	-$7c0c(a6),a2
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
	addq.l	#2,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_06b16
	moveq	#0,d0
	move.l	d0,-$7e2a(a6)
c_05fca:
	movea.l	-$7c04(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_05fea
	addq.l	#1,-$7e2a(a6)
	bra.w	c_05fca
c_05fea:
	moveq	#0,d0
	move.l	d0,-$7e0a(a6)
	moveq	#0,d0
	move.l	d0,-$7e06(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_0600e
	addq.l	#1,token_ptr(a6)
c_0600e:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c00(a6),a2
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
	bra.w	c_0616a
c_06038:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	move.l	$6c(a5),$68(a5)
	jsr	(compile_expression-code).l
	movea.l	-$7c00(a6),a2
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
	move.l	token_ptr(a6),d0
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
	beq.w	c_06114
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_06114
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	beq.w	c_06114
	addq.l	#4,-$7e06(a6)
c_06114:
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
	beq.w	c_06160
	addq.l	#1,token_ptr(a6)
c_06160:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0616a:
	cmp.l	a3,d0
	ble.w	c_06038
	movea.l	(sp)+,a3
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7e06(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dfa(a6)
	movea.l	-$7c00(a6),a2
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
	bra.w	c_065b8
c_061d4:
	movea.l	-$7c00(a6),a2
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
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_064c4
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	cmpi.l	#$ff,-$7df2(a6)
	bne.w	c_062ec
	moveq	#-1,d0
	move.l	d0,-$7df2(a6)
c_062ec:
	tst.l	-$7df2(a6)
	slt	d1
	tst.l	-$7e26(a6)
	slt	d0
	eor.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_06328
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,$09,'Type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_06328:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_064ba
	move.l	-$7e02(a6),d1
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_064b0
	tst.l	-$7df2(a6)
	bge.w	c_063c2
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7dfa(a6),d0
	add.l	-$7e0a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
	bra.w	c_064a8
c_063c2:
	jsr	(c_20d90-code).l
	move.l	-$7e26(a6),d1
	cmp.l	-$7df2(a6),d1
	seq	d1
	tst.l	-$7df2(a6)
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_06416
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_06462
c_06416:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1febe-code).l
	lea	$10(sp),sp
	move.l	-$7e26(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
c_06462:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0647c
	move.l	d1,d0
c_0647c:
	add.l	-$7e0a(a6),d0
	add.l	-$7dfa(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_064a8:
	addq.l	#4,-$7dfa(a6)
	bra.w	c_064b6
c_064b0:
	jsr	(c_06b2c-code).l
c_064b6:
	bra.w	c_064c0
c_064ba:
	jsr	(c_06b2c-code).l
c_064c0:
	bra.w	c_0658a
c_064c4:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e0		; sub.l	#$e0,d0
	sge	d0
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ef		; sub.l	#$ef,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_0654a
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
	addq.l	#4,sp
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1f44e-code).l
	lea	$1a(sp),sp
	move.l	$6c(a5),$68(a5)
	bra.w	c_0658a
c_0654a:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
c_0658a:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_065a4
	move.l	d1,d0
c_065a4:
	add.l	d0,-$7e0a(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_065b8:
	cmp.l	a3,d0
	bge.w	c_061d4
	movea.l	(sp)+,a3
	move.l	-$7e12(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c00(a6),a2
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
	bra.w	c_06ad2
c_06600:
	movea.l	-$7c00(a6),a2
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
	beq.w	c_06a80
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	sge	d0
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00ff		; sub.l	#$ff,d1
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_06a58
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7df2(a6)
	cmpi.l	#$ff,-$7df2(a6)
	bne.w	c_06700
	moveq	#-1,d0
	move.l	d0,-$7df2(a6)
c_06700:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7dfe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_06886
	subq.l	#4,-$7dfa(a6)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7dfa(a6),d0
	add.l	-$7e0a(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7df2(a6),d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_06836
	tst.l	-$7df2(a6)
	bge.w	c_06804
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_06832
c_06804:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_06832:
	bra.w	c_06882
c_06836:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_2060a-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
c_06882:
	bra.w	c_06a54
c_06886:
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7df2(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	add.l	d0,target_value(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7df2(a6),d0
	cmp.l	-$7e26(a6),d0
	bne.w	c_069d8
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_069a8
	jsr	(c_20d90-code).l
	tst.l	-$7df2(a6)
	bge.w	c_06976
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_069a4
c_06976:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_069a4:
	bra.w	c_069d4
c_069a8:
	move.l	#$ffffffff,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_069d4:
	bra.w	c_06a54
c_069d8:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_2060a-code).l
	lea	$10(sp),sp
	move.l	-$7df2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_06a38
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
	bra.w	c_06a54
c_06a38:
	move.l	#$ffffffff,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
c_06a54:
	bra.w	c_06a7c
c_06a58:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06a72
	move.l	d1,d0
c_06a72:
	add.l	d0,-$7dfe(a6)
	move.l	$6c(a5),$68(a5)
c_06a7c:
	bra.w	c_06aa4
c_06a80:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06a9a
	move.l	d1,d0
c_06a9a:
	add.l	d0,-$7dfe(a6)
	move.l	$6c(a5),$68(a5)
c_06aa4:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e26(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06abe
	move.l	d1,d0
c_06abe:
	sub.l	d0,-$7e0a(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_06ad2:
	cmp.l	a3,d0
	ble.w	c_06600
	movea.l	(sp)+,a3
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7e06(a6),d0
	add.l	-$7dfe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	bra.w	c_06b26
c_06b16:
	move.l	-$7e12(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
c_06b26:
	jmp	(end_statement-code).l
c_06b2c:
	tst.l	-$7df2(a6)
	bge.w	c_06b7c
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
	bra.w	c_06c76
c_06b7c:
	move.l	-$7e26(a6),d0
	cmp.l	-$7df2(a6),d0
	bne.w	c_06bfa
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_06bca
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_06bf6
c_06bca:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_06bf6:
	bra.w	c_06c76
c_06bfa:
	moveq	#2,d0
	cmp.l	-$7df2(a6),d0
	ble.w	c_06c2c
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_20296-code).l
	lea	$10(sp),sp
	bra.w	c_06c48
c_06c2c:
	move.l	#$1,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_1febe-code).l
	lea	$10(sp),sp
c_06c48:
	move.l	-$7e26(a6),-(sp)
	move.l	-$7df2(a6),-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
c_06c76:
	rts
c_06c78:
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_08548
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,token_ptr(a6)
	moveq	#54,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_07a64
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e82(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_06cfc
	move.l	-$7e7e(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	jmp	(end_statement-code).l
c_06cfc:
	move.l	-$7e0e(a6),d1
	move.l	#$10000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_06d4a
	addq.l	#3,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_06d44
c_06d22:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_06d22
	addq.l	#1,token_ptr(a6)
c_06d44:
	jmp	(end_statement-code).l
c_06d4a:
	addq.l	#3,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	move.l	code_ptr(a6),-$7e2e(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_07a52
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
	moveq	#4,d0
	move.l	d0,-$7d1e(a6)
	moveq	#0,d0
	move.l	d0,-$7d1a(a6)
c_06d7c:
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_06dac
	addq.l	#1,token_ptr(a6)
c_06dac:
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_06e0c
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_06e0c:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e26
	move.l	d1,d0
c_06e26:
	add.l	d0,-$7d1a(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06e4a
	move.l	d1,d0
c_06e4a:
	add.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_06e64
	addq.l	#4,-$7d1e(a6)
c_06e64:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_06d7c
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	moveq	#0,d0
	move.l	d0,-$7d2e(a6)
	moveq	#0,d0
	move.l	d0,-$7d2a(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07456
c_06eb2:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_07184
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_06f78
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_06f78:
	tst.l	-$7d2e(a6)
	bne.w	c_06fd0
	move.l	-$7d2a(a6),d0
	tst.l	d0
	beq.w	c_06fae
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7d2a(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	bra.w	c_06fca
c_06fae:
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7d1a(a6),d0
	add.l	-$7d1e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_06fca:
	moveq	#1,d0
	move.l	d0,-$7d2e(a6)
c_06fd0:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_06fea
	move.l	d1,d0
c_06fea:
	sub.l	d0,-$7d1a(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_0702a
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7d1e(a6)
	bra.w	c_07040
c_0702a:
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_07040:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0706c
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_0706c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	tst.l	-$7e1e(a6)
	bge.w	c_0712e
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0715c
c_0712e:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_0715c:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07176
	move.l	d1,d0
c_07176:
	sub.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0744c
c_07184:
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_07222
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07222:
	move.l	-$7d2e(a6),d0
	tst.l	d0
	beq.w	c_0725a
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07246
	move.l	d1,d0
c_07246:
	move.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.l	d0,-$7d2e(a6)
	bra.w	c_07288
c_0725a:
	move.l	-$7d2a(a6),d0
	tst.l	d0
	beq.w	c_07288
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_0727e
	move.l	d1,d0
c_0727e:
	add.l	d0,-$7d2a(a6)
	move.l	$6c(a5),$68(a5)
c_07288:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_072a2
	move.l	d1,d0
c_072a2:
	sub.l	d0,-$7d1a(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_072e2
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	subq.l	#4,-$7d1e(a6)
	bra.w	c_07318
c_072e2:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_07318
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	add.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_07318:
	tst.l	-$7e1e(a6)
	bge.w	c_073ac
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_07428
c_073ac:
	moveq	#2,d1
	cmp.l	-$7e1e(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe6(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_073fc
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
	bra.w	c_07428
c_073fc:
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_07428:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07442
	move.l	d1,d0
c_07442:
	sub.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
c_0744c:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07456:
	cmp.l	a3,d0
	bge.w	c_06eb2
	movea.l	(sp)+,a3
	jsr	(c_1cfe8-code).l
	move.l	-$7e82(a6),-(sp)
	jsr	(c_22aec-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	tst.l	d0
	beq.w	c_07492
	move.l	-$7f9e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_07492:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_07a1c
c_074aa:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_0777a
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_07570
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07570:
	move.l	#$1fac0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_075c0
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7f9a(a6),-$7d9a(a6)
	bra.w	c_075c6
c_075c0:
	jsr	(c_20d90-code).l
c_075c6:
	tst.l	-$7e1e(a6)
	bge.w	c_0765a
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_07688
c_0765a:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_07688:
	tst.l	-$7e1e(a6)
	bge.w	c_076ee
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_076be
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_076be:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_209e2-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0774a
c_076ee:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_0774a
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0774a:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_07776
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_07776:
	bra.w	c_07a12
c_0777a:
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_07818
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07818:
	move.l	#$1fac0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_07868
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7f9a(a6),-$7d9a(a6)
	bra.w	c_0786e
c_07868:
	jsr	(c_20d90-code).l
c_0786e:
	tst.l	-$7e1e(a6)
	bge.w	c_07902
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_07930
c_07902:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_07930:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_0795e
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0795e:
	tst.l	-$7e1e(a6)
	bge.w	c_079b8
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_209e2-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_079e6
c_079b8:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_079e6:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_07a12
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_07a12:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_07a1c:
	cmp.l	a3,d0
	ble.w	c_074aa
	movea.l	(sp)+,a3
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	-$7e2e(a6),d0
	sub.l	code_ptr(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	bra.w	c_07a5e
c_07a52:
	move.l	-$7e82(a6),-(sp)
	jsr	(c_22aec-code).l
	addq.l	#4,sp
c_07a5e:
	jmp	(end_statement-code).l
c_07a64:
	moveq	#69,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_07bca
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_07af0
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$3a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_07af0:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_07b06
	addq.l	#1,token_ptr(a6)
c_07b06:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_07b5a
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$3b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_07b5a:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_07b70
	addq.l	#1,token_ptr(a6)
c_07b70:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_07bc4
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$3c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_07bc4:
	jmp	(end_statement-code).l
c_07bca:
	moveq	#121,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_07bec
	addq.l	#1,token_ptr(a6)
	move.l	#$3d,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_07bec:
	move.l	-$7e2a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	c_08548
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e82(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_07cb0
	addq.l	#2,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_07c7c
c_07c5a:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_07c5a
	addq.l	#1,token_ptr(a6)
c_07c7c:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_07c9e
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	jmp	(end_statement-code).l
c_07c9e:
	move.l	-$7e7e(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e7e(a6)
	jmp	(end_statement-code).l
c_07cb0:
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_07cec
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07cec:
	move.l	-$7e1e(a6),d1
	moveq	#2,d0
	cmp.l	d1,d0
	ble.s	c_07cf8
	move.l	d1,d0
c_07cf8:
	move.l	d0,-$7cee(a6)
	addq.l	#2,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(emit_bra_w-code).l
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_08434
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
c_07d3c:
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_07db6
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07db6:
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_07dd0
	move.l	d1,d0
c_07dd0:
	add.l	d0,-$7d1e(a6)
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_07dea
	addq.l	#4,-$7d1e(a6)
c_07dea:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_07d3c
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	-$7c10(a6),a2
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
	bra.w	c_0805e
c_07e2c:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_07edc
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_07edc:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_07f0e
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_07f44
c_07f0e:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_07f44
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	add.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
c_07f44:
	tst.l	-$7e1e(a6)
	bge.w	c_07fd8
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_08054
c_07fd8:
	moveq	#2,d1
	cmp.l	-$7e1e(a6),d1
	sgt	d1
	cmpi.l	#$f8,-$7fe6(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08028
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
	bra.w	c_08054
c_08028:
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_08054:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0805e:
	cmp.l	a3,d0
	bge.w	c_07e2c
	movea.l	(sp)+,a3
	movea.l	-$7c10(a6),a2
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
	beq.w	c_080a4
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_080a4:
	jsr	(c_1cfe8-code).l
	move.l	-$7e82(a6),-(sp)
	jsr	(c_22aec-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	tst.l	d0
	beq.w	c_080d8
	move.l	-$7f9e(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f06(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_080d8:
	movea.l	-$7c10(a6),a2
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
	beq.w	c_08134
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_08134:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_08400
c_0814c:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_081fc
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_081fc:
	move.l	#$1fac0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_0824c
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7f9a(a6),-$7d9a(a6)
	bra.w	c_08252
c_0824c:
	jsr	(c_20d90-code).l
c_08252:
	tst.l	-$7e1e(a6)
	bge.w	c_082e6
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_08314
c_082e6:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_08314:
	cmpi.l	#$f8,-$7fe6(a6)
	ble.w	c_08342
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_08342:
	tst.l	-$7e1e(a6)
	bge.w	c_0839c
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_209e2-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_083ca
c_0839c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_083ca:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_083f6
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_083f6:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_08400:
	cmp.l	a3,d0
	ble.w	c_0814c
	movea.l	(sp)+,a3
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	-$7e2e(a6),d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	bra.w	c_084de
c_08434:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_0846c
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_1cfe8-code).l
c_0846c:
	move.l	-$7e82(a6),-(sp)
	jsr	(c_22aec-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	beq.w	c_084de
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e2e(a6),d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
c_084de:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_08526
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cee(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_1cfe8-code).l
	bra.w	c_0852c
c_08526:
	move.l	-$7cee(a6),-$7d0e(a6)
c_0852c:
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_08548:
	moveq	#17,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_09792
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_08d84
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c0c(a6),a2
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
	cmpi.l	#$f3,-$7e2a(a6)
	bne.w	c_08612
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08612:
	cmpi.l	#$f2,-$7e2a(a6)
	bne.w	c_086b0
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc2(a6),d1
	dc.w	$d2bc,$0000,$0080		; add.l	#$80,d1
	moveq	#-1,d0
	addq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08670
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_086b0
c_08670:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_086b0:
	cmpi.l	#$f1,-$7e2a(a6)
	bne.w	c_08770
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	jsr	(c_21028-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_21028-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08752
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08752:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08770:
	cmpi.l	#$f0,-$7e2a(a6)
	bne.w	c_08882
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_08812
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_08812
	clr.w	d1
c_08812:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08864
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08864:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08882:
	cmpi.l	#$ef,-$7e2a(a6)
	bne.w	c_08934
	movea.l	-$7c20(a6),a2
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
	beq.w	c_088fa
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_08934
c_088fa:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
c_08934:
	cmpi.l	#$f8,-$7e2a(a6)
	ble.w	c_0898a
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	cmpi.l	#$fc,-$7e2a(a6)
	bge.w	c_0898a
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_0898a:
	cmpi.l	#$ff,-$7e2a(a6)
	bne.w	c_089f2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_089d4
	move.l	#$0,-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
	bra.w	c_089f2
c_089d4:
	move.l	#$0,-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
c_089f2:
	cmpi.l	#$fe,-$7e2a(a6)
	bne.w	c_08a30
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08a30:
	cmpi.l	#$fd,-$7e2a(a6)
	bne.w	c_08a6e
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08a6e:
	cmpi.l	#$fc,-$7e2a(a6)
	bne.w	c_08b12
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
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
	beq.w	c_08ad2
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_08b12
c_08ad2:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_08b12:
	cmpi.l	#$fb,-$7e2a(a6)
	bne.w	c_08bd2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	jsr	(c_21028-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.w	-$7fec(a6),d1
	move.l	-$7fea(a6),d0
	moveq	#0,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_21028-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08bb4
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08bb4:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08bd2:
	cmpi.l	#$fa,-$7e2a(a6)
	bne.w	c_08ce2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_08c74
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_08c74
	clr.w	d1
c_08c74:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_08cc4
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_08cc4:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_08ce2:
	cmpi.l	#$f9,-$7e2a(a6)
	bne.w	c_08d7e
	movea.l	-$7c20(a6),a2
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
	beq.w	c_08d44
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_08d7e
c_08d44:
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
c_08d7e:
	jmp	(end_statement-code).l
c_08d84:
	tst.l	-$7e1e(a6)
	blt.w	c_092bc
	movea.l	-$7c20(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cce(a6)
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cca(a6)
	cmpi.l	#$f0,-$7cce(a6)
	sge	d0
	cmpi.l	#$f4,-$7cce(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7cce(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_08f66
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	cmpi.l	#$f0,-$7cce(a6)
	seq	d1
	cmpi.l	#$f1,-$7cce(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_08f26
	jsr	(c_20d90-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_08eba
	move.l	-$7f9a(a6),-$7cf6(a6)
	bra.w	c_08ec0
c_08eba:
	move.l	-$7fa2(a6),-$7cf6(a6)
c_08ec0:
	move.l	-$7cf6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7cc6(a6)
	move.l	-$7cce(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_08f60
c_08f26:
	cmpi.l	#$f2,-$7cce(a6)
	bne.w	c_08f3c
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_08f42
c_08f3c:
	move.l	-$7eca(a6),-$7e1e(a6)
c_08f42:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_08f60:
	jmp	(end_statement-code).l
c_08f66:
	cmpi.l	#$f0,-$7cca(a6)
	sge	d0
	cmpi.l	#$f4,-$7cca(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cce(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	cmp.l	-$7cca(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_09108
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	cmpi.l	#$f0,-$7cca(a6)
	seq	d1
	cmpi.l	#$f1,-$7cca(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_090c8
	jsr	(c_20d90-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_0905c
	move.l	-$7f9a(a6),-$7cf6(a6)
	bra.w	c_09062
c_0905c:
	move.l	-$7fa2(a6),-$7cf6(a6)
c_09062:
	move.l	-$7cf6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7cc6(a6)
	move.l	-$7cca(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cc6(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_09102
c_090c8:
	cmpi.l	#$f2,-$7cca(a6)
	bne.w	c_090de
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_090e4
c_090de:
	move.l	-$7eca(a6),-$7e1e(a6)
c_090e4:
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_09102:
	jmp	(end_statement-code).l
c_09108:
	cmpi.l	#$f0,-$7cce(a6)
	sge	d0
	cmpi.l	#$f4,-$7cce(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7cce(a6),d0
	cmp.l	-$7cca(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_092bc
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	cmpi.l	#$f0,-$7cce(a6)
	seq	d1
	cmpi.l	#$f1,-$7cce(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0927c
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7cce(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_092b6
c_0927c:
	cmpi.l	#$f2,-$7cce(a6)
	bne.w	c_09292
	move.l	-$7ec6(a6),-$7e1e(a6)
	bra.w	c_09298
c_09292:
	move.l	-$7eca(a6),-$7e1e(a6)
c_09298:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_092b6:
	jmp	(end_statement-code).l
c_092bc:
	movea.l	-$7c20(a6),a2
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d52(a6)
	movea.l	-$7c20(a6),a0
	move.l	$4(a0),-$7e32(a6)
	move.l	-$7d52(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	bne.w	c_094de
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f3		; sub.l	#$f3,d0
	seq	d0
	move.l	-$7d52(a6),d2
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
	move.l	-$7d52(a6),d2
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
	beq.w	c_094de
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_09354:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_09382
	subq.l	#1,-$7dbe(a6)
	bra.w	c_09354
c_09382:
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	-$7d52(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d52(a6),d0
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
	bne.w	c_094de
	movea.l	-$7c20(a6),a2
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
	bne.w	c_09412
	jsr	(c_096e4-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_09412:
	cmpi.l	#$ca,-$7e2a(a6)
	bne.w	c_09448
	jsr	(c_096e4-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_09448:
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_0947a
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_0947a:
	cmpi.l	#$dc,-$7e2a(a6)
	bne.w	c_094ac
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_094ac:
	cmpi.l	#$dd,-$7e2a(a6)
	bne.w	c_094de
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c066-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_094de:
	move.l	-$7d52(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	bne.w	c_096b0
	move.l	-$7e32(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f2		; sub.l	#$f2,d0
	seq	d0
	move.l	-$7d52(a6),d2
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
	move.l	-$7d52(a6),d2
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
	beq.w	c_096b0
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_09558:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_09586
	subq.l	#1,-$7dbe(a6)
	bra.w	c_09558
c_09586:
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	-$7d52(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	-$7d52(a6),d0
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
	bne.w	c_096b0
	movea.l	-$7c20(a6),a2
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
	bne.w	c_09616
	jsr	(c_096e4-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_09616:
	cmpi.l	#$ca,-$7e2a(a6)
	bne.w	c_0964c
	jsr	(c_096e4-code).l
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_0964c:
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_0967e
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_0967e:
	cmpi.l	#$dc,-$7e2a(a6)
	bne.w	c_096b0
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_096b0:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),-$7fca(a6)
	jsr	(c_11e7a-code).l
	jmp	(end_statement-code).l
c_096e4:
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_09760
	move.l	-$7ed6(a6),target_mode(a6)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,target_value(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#8,d0
	cmp.l	target_value(a6),d0
	slt	d0
	cmpi.l	#$80,target_value(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#-128,d2
	cmp.l	target_value(a6),d2
	sle	d2
	moveq	#-8,d0
	cmp.l	target_value(a6),d0
	sgt	d0
	and.w	d2,d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0975c
	jmp	(c_09760-code).l
c_0975c:
	bra.w	c_09790
c_09760:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),target_mode(a6)
	moveq	#0,d0
	move.l	d0,target_value(a6)
c_09790:
	rts
c_09792:
	moveq	#19,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_09c12

PRINTIN:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	c_097dc
	addq.l	#1,token_ptr(a6)
	move.l	#$35,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7dea(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_097dc
	addq.l	#1,token_ptr(a6)
c_097dc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0981c
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0981c:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_09ba8
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_098c2
	move.l	-$7ce6(a6),d0
	tst.l	d0
	beq.w	c_09888
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,','
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	c_09862
	move.b	(a0),d0
c_09862:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_098b8
c_09888:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$17,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_098b8:
	addq.l	#1,token_ptr(a6)
	jmp	(c_09ba4-code).l
c_098c2:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	c_098de
	addq.l	#1,token_ptr(a6)
	jmp	(c_09ba4-code).l
c_098de:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	c_0993a
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$3f,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7de6(a6)
	addq.l	#1,token_ptr(a6)
	bra.w	c_09ba4
c_0993a:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00bd		; sub.l	#$bd,d0
	bne.w	c_09992
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$76,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_09ba4
c_09992:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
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
	beq.w	c_099f4
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
	bra.w	c_09a00
c_099f4:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_09a00:
	move.l	-$7ce6(a6),d0
	tst.l	d0
	beq.w	c_09a16
	moveq	#2,d0
	move.l	d0,-$7fe6(a6)
	moveq	#0,d0
	move.l	d0,-$7eb6(a6)
c_09a16:
	tst.l	-$7e1e(a6)
	bge.w	c_09af6
	move.l	-$7ce6(a6),d0
	tst.l	d0
	beq.w	c_09ade
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$16,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$22,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_09af6
c_09ade:
	moveq	#24,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,token_ptr(a6)
c_09af6:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bge.w	c_09b18
	moveq	#10,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,token_ptr(a6)
c_09b18:
	tst.l	-$7e1e(a6)
	bne.w	c_09b38
	moveq	#29,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,token_ptr(a6)
c_09b38:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_09b5a
	moveq	#32,d0
	sub.l	-$7fe6(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7eb6(a6),d0
	add.l	d0,token_ptr(a6)
c_09b5a:
	move.l	-$7ce6(a6),d0
	tst.l	d0
	beq.w	c_09ba4
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_09ba4
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$18,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_09ba4:
	bra.w	c_0981c
c_09ba8:
	move.l	-$7dea(a6),d0
	tst.l	d0
	beq.w	c_09be8
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7dea(a6)
c_09be8:
	move.l	-$7de6(a6),d0
	tst.l	d0
	beq.w	c_09c06
	move.l	#$40,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7de6(a6)
c_09c06:
	moveq	#0,d0
	move.l	d0,-$7ce6(a6)
	jmp	(end_statement-code).l
c_09c12:
	moveq	#25,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_09c90
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_09c52
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_09c7c
c_09c52:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_09c7c:
	move.l	#$3e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_09c90:
	moveq	#26,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_09cd6
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$35,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7dea(a6)
	jmp	(PRINTIN-code).l
c_09cd6:
	moveq	#28,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a22c
	moveq	#0,d0
	move.l	d0,-$7fce(a6)

INPUTIN:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#23,d1
	sub.l	d1,d0
	bne.w	c_09d20
	addq.l	#1,token_ptr(a6)
	move.l	#$36,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09d20
	addq.l	#1,token_ptr(a6)
c_09d20:
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fce(a6),-$7e22(a6)
c_09d32:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#22,d1
	sub.l	d1,d0
	bne.w	c_09d90
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$16,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	bra.w	c_09d32
c_09d90:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#25,d1
	sub.l	d1,d0
	bne.w	c_0a16c
	tst.l	-$7e22(a6)
	bne.w	c_09e0a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$3f,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$20,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$25,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_09e0a:
	addq.l	#1,token_ptr(a6)
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09e8c
	jsr	(compile_expression-code).l
	move.l	#$1fcc0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_09eae
c_09e8c:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_09eae:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09ec4
	addq.l	#1,token_ptr(a6)
c_09ec4:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09ee6
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	bra.w	c_09eec
c_09ee6:
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
c_09eec:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09f02
	addq.l	#1,token_ptr(a6)
c_09f02:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09f42
	jsr	(compile_expression-code).l
	move.l	#$1fcc3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_09f64
c_09f42:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$ff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_09f64:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09f7a
	addq.l	#1,token_ptr(a6)
c_09f7a:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_09fba
	jsr	(compile_expression-code).l
	move.l	#$1fcc7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_09fdc
c_09fba:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$5f,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_09fdc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_09ff2
	addq.l	#1,token_ptr(a6)
c_09ff2:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	ble.w	c_0a038
	move.l	token_ptr(a6),-$7e2e(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fccf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0a060
c_0a038:
	moveq	#0,d0
	move.l	d0,-$7e2e(a6)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a060:
	move.l	#$45,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0a102
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0a0a4
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a0a4:
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0a102
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a102:
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0a168
	tst.l	-$7e32(a6)
	bne.w	c_0a136
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a136:
	lea	token_ptr(a6),a1
	lea	-$7e2e(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
	move.l	-$7e2e(a6),token_ptr(a6)
c_0a168:
	bra.w	c_0a226
c_0a16c:
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	move.l	d0,token_ptr(a6)
c_0a176:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bge.w	c_0a1b8
	move.l	#$41,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a1b8:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0a1d0
	move.l	#$47,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a1d0:
	tst.l	-$7e1e(a6)
	bne.w	c_0a1e6
	move.l	#$42,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a1e6:
	tst.l	-$7e1e(a6)
	bge.w	c_0a1fc
	move.l	#$43,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a1fc:
	jsr	(c_11e7a-code).l
	moveq	#1,d0
	move.l	d0,-$7e22(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a176
	move.l	#$44,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a226:
	jmp	(end_statement-code).l
c_0a22c:
	moveq	#29,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a344
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a258
	move.l	#$1,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0a33e
c_0a258:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_0a298
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0a2ba
c_0a298:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a2ba:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0a2d0
	addq.l	#1,token_ptr(a6)
c_0a2d0:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0a30e
	jsr	(compile_expression-code).l
	move.l	#$1f8c1,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0a330
c_0a30e:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0a330:
	move.l	#$be,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0a33e:
	jmp	(end_statement-code).l
c_0a344:
	moveq	#30,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a3be
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a392
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$48,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0a3b8
c_0a392:
	subq.l	#1,token_ptr(a6)
c_0a396:
	addq.l	#1,token_ptr(a6)
	move.l	#$48,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a396
c_0a3b8:
	jmp	(end_statement-code).l
c_0a3be:
	moveq	#31,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	goto_statement
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a3fc
	move.l	#$1,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7ee2(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
	bra.w	c_0a498
c_0a3fc:
	jsr	(compile_expression-code).l
	tst.l	-$7e1e(a6)
	bge.w	c_0a45a
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0a448
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
c_0a448:
	move.l	#$77,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0a498
c_0a45a:
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	move.l	#$138c,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
c_0a498:
	jmp	(end_statement-code).l

;------------------------------------------------------------------------------
; GOTO: resolve_target, then jmp <target>.  No null case: GOTO 0 is jmp $0.l with a relocation (the start of
; the program's code).
;------------------------------------------------------------------------------
goto_statement:
	moveq	#32,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a7e4
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l

;------------------------------------------------------------------------------
; ON ERROR / ON TIMER / ON ... target into a0: when the target is abs.l 0 (line 0, the null target) it emits
; suba.l a0,a0 through emit_op_ea_an; otherwise lea target,a0 (emit_lea).
;------------------------------------------------------------------------------
load_target_a0:
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	-$7ee2(a6),d1
	cmp.l	target_mode(a6),d1
	seq	d1
	tst.l	target_value(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0a536
	move.l	#$0,-(sp)			; target 0: suba.l a0,a0
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_0a536:
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	rts
c_0a554:
	lea	$14(sp),a1
	lea	target_value(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	target_mode(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

resolve_target:
	lea	$4(sp),a1
	lea	target_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	target_value(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0a554(pc)
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target_in-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	rts
c_0a5a2:
	move.l	(sp)+,-$7dc6(a6)
	lea	$14(sp),a1
	lea	target_value(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	target_mode(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; Resolves a GOTO, GOSUB or ON target, as 4.08E's resolve_target_in: $F6 nn nn is a line number through the
; variable table (an entry of type $08 whose name is 0, the number's high and low byte), line 0 giving target 0;
; another line is looked up with find_line, its code address taken as at least 1 (the first pass sees 0
; for a line not compiled yet).  $F7 nn nn is a label (its variable table offset).
;------------------------------------------------------------------------------
resolve_target_in:
	lea	$4(sp),a1
	lea	target_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	target_value(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0a5a2(pc)
	bra.w	c_0a5e6
c_0a5e0:
	move.l	(sp)+,-$7e66(a6)
	rts
c_0a5e6:
	move.l	-$7e66(a6),-(sp)
	pea	c_0a5e0(pc)
	tst.l	-$7e1e(a6)
	bge.w	c_0a634
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$4b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7f82(a6),target_mode(a6)
	moveq	#0,d0
	move.l	d0,target_value(a6)
	rts
c_0a634:
	move.l	-$7ee2(a6),target_mode(a6)
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f6		; sub.l	#$f6,d0, $F6: a line number
	bne.w	c_0a718
	moveq	#8,d1
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	add.l	d2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsr.l	d1,d0
	move.l	d0,-$7e66(a6)
	tst.l	-$7e66(a6)
	bne.w	c_0a6c2
	moveq	#0,d0				; line 0: the null target
	move.l	d0,target_value(a6)
	bra.w	c_0a716
c_0a6c2:
	moveq	#1,d1
	movea.l	-$7c08(a6),a2
	move.l	d1,-(sp)
	move.l	a2,-(sp)
	move.l	-$7e66(a6),d0
	move.l	d0,-(sp)
	jsr	(find_line-code).l
	addq.l	#4,sp
	movea.l	(sp)+,a2
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_0a6f4
	divs.w	d1,d0
	bvs.s	c_0a6f4
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_0a6fc
c_0a6f4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_0a6fc:
	move.l	(sp)+,d1
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.s	c_0a70c
	move.l	d1,d0
c_0a70c:
	move.l	d0,target_value(a6)
	move.l	$6c(a5),$68(a5)
c_0a716:
	rts
c_0a718:
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f7		; sub.l	#$f7,d0, $F7: a label
	bne.w	c_0a7a6
	moveq	#1,d1
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	bge.s	c_0a7a0
	move.l	d1,d0
c_0a7a0:
	move.l	d0,target_value(a6)
	rts
c_0a7a6:
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$4a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7f82(a6),target_mode(a6)
	moveq	#0,d0
	move.l	d0,target_value(a6)
	rts
c_0a7e4:
	moveq	#33,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a84e
c_0a7ee:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0a810
	jsr	(compile_expression-code).l
c_0a810:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0a826
	addq.l	#1,token_ptr(a6)
c_0a826:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0a848
	jsr	(compile_expression-code).l
c_0a848:
	jmp	(end_statement-code).l
c_0a84e:
	moveq	#35,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a8e0
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#33,d1
	sub.l	d1,d0
	bne.w	c_0a874
	addq.l	#1,token_ptr(a6)
	jmp	(end_statement-code).l
c_0a874:
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$4c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0a8e0:
	moveq	#36,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a920
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0a920:
	moveq	#37,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0a960
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$4d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0a960:
	moveq	#38,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ac7c
	subq.l	#1,token_ptr(a6)
c_0a96e:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	moveq	#0,d0
	move.l	d0,target_value(a6)
	movea.l	-$7c24(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c24(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0aa2e
c_0a9b4:
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_0a9be:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_0a9de
	subq.l	#1,-$7dbe(a6)
	bra.w	c_0a9be
c_0a9de:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,target_value(a6)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0aa2e:
	cmp.l	a3,d0
	bge.w	c_0a9b4
	movea.l	(sp)+,a3
	movea.l	-$7c24(a6),a2
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_0aa54:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_0aa74
	subq.l	#1,-$7dbe(a6)
	bra.w	c_0aa54
c_0aa74:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,target_value(a6)
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	movea.l	-$7c20(a6),a2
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
	ble.w	c_0ab90
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00fa		; sub.l	#$fa,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_0ab9e
c_0ab90:
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00f0		; sub.l	#$f0,d0
	move.l	d0,-$7e1e(a6)
c_0ab9e:
	tst.l	-$7e1e(a6)
	bge.w	c_0abac
	moveq	#48,d0
	move.l	d0,-$7eb6(a6)
c_0abac:
	tst.l	-$7e1e(a6)
	bne.w	c_0abba
	moveq	#80,d0
	move.l	d0,-$7eb6(a6)
c_0abba:
	moveq	#1,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0abca
	moveq	#48,d0
	move.l	d0,-$7eb6(a6)
c_0abca:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0abda
	moveq	#32,d0
	move.l	d0,-$7eb6(a6)
c_0abda:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0abea
	moveq	#16,d0
	move.l	d0,-$7eb6(a6)
c_0abea:
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0abfa
	moveq	#8,d0
	move.l	d0,-$7eb6(a6)
c_0abfa:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_0ac0a
	moveq	#1,d0
	move.l	d0,-$7eb6(a6)
c_0ac0a:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	moveq	#16,d1
	move.l	-$7e1e(a6),d0
	lsl.l	d1,d0
	add.l	-$7eb6(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$1a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	target_value(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0a96e
	jmp	(end_statement-code).l
c_0ac7c:
	moveq	#39,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ac9a
	move.l	#$38,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ac9a:
	moveq	#42,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0af40
	movea.l	-$7c10(a6),a0
	move.l	token_ptr(a6),(a0)
	jsr	(compile_expression-code).l
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
	moveq	#1,d0
	move.l	d0,-$7ebe(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	blt.w	c_0ad24
c_0acce:
	addq.l	#1,token_ptr(a6)
	addq.l	#2,-$7e32(a6)
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0ad06
	addq.l	#1,token_ptr(a6)
	addq.l	#2,-$7e32(a6)
c_0ad06:
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_0acce
	addq.l	#1,token_ptr(a6)
c_0ad24:
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	move.l	#$78c0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0ae2a
c_0ad5c:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0add4
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0ae20
c_0add4:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0ae20:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0ae2a:
	cmp.l	a3,d0
	bge.w	c_0ad5c
	movea.l	(sp)+,a3
	movea.l	-$7c10(a6),a0
	move.l	(a0),token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$78c0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7d46(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$6,-(sp)
	move.l	-$7f22(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jmp	(end_statement-code).l
c_0af40:
	moveq	#43,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0af50
	jmp	(end_statement-code).l
c_0af50:
	moveq	#46,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0af90
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$21,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0af90:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b488
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	beq.w	c_0affa
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'Bad COMPILER statement'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	jmp	(end_statement-code).l
c_0affa:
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
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ea2(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0b076
c_0b046:
	lea	-$7c70(a6),a2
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
c_0b076:
	cmp.l	a3,d0
	ble.w	c_0b046
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_2129a-code).l
	lea	-$7c6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
c_0b0a2:
	moveq	#0,d0
	move.w	-$7c6c(a6),d0
	tst.l	d0
	beq.w	c_0b482
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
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
	lea	-$7c70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$14d8(a5)			; UPPER$
	lea	-$7c64(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7ea2(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	-$7c70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_0b116:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c64(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b158
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c64(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c64(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_0b116
c_0b158:
	moveq	#1,d1
	lea	-$7c64(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_0b168
	moveq	#0,d0
c_0b168:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b1aa
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c60(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c64(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c64(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_0b158
c_0b1aa:
	moveq	#0,d0
	move.w	-$7c60(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0b47e
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
c_0b1de:
	move.l	-$7ea2(a6),d0
	tst.l	d0
	beq.w	c_0b22a
	lea	-$7c64(a6),a2
	move.l	-$7ea2(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'_'
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7ea2(a6),d4
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7ea2(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0b1de
c_0b22a:
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MULTITASKING_ALWAYS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b274
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1dfb0-code).l
	addq.l	#8,sp
	jmp	(c_0b47e-code).l
c_0b274:
	move.l	$6c(a5),$68(a5)
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	31,'MULTITASKING_BETWEEN_STATEMENTS'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b2d0
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$0044		; add.l	#$44,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	jsr	(c_1df48-code).l
	addq.l	#8,sp
	jmp	(c_0b47e-code).l
c_0b2d0:
	move.l	$6c(a5),$68(a5)
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	8,'TRACE_ON',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b304
	moveq	#1,d0
	move.l	d0,trace_on(a6)
	jmp	(c_0b47e-code).l
c_0b304:
	move.l	$6c(a5),$68(a5)
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,'TRACE_OFF'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b338
	moveq	#0,d0
	move.l	d0,trace_on(a6)
	jmp	(c_0b47e-code).l
c_0b338:
	move.l	$6c(a5),$68(a5)
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_0b380
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	13,'FPU_ERRORS_ON'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b37a
	moveq	#1,d0
	move.l	d0,-$7d8a(a6)
	jmp	(c_0b47e-code).l
c_0b37a:
	move.l	$6c(a5),$68(a5)
c_0b380:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_0b3c4
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	14,'FPU_ERRORS_OFF',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b3be
	moveq	#0,d0
	move.l	d0,-$7d8a(a6)
	jmp	(c_0b47e-code).l
c_0b3be:
	move.l	$6c(a5),$68(a5)
c_0b3c4:
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	16,'MEMORY_MOVE_BACK',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b3fa
	moveq	#-1,d0
	move.l	d0,-$7e1a(a6)
	jmp	(c_0b47e-code).l
c_0b3fa:
	move.l	$6c(a5),$68(a5)
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,'MEMORY_MOVE_FORWARD'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_0b438
	moveq	#0,d0
	move.l	d0,-$7e1a(a6)
	jmp	(c_0b47e-code).l
c_0b438:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'Bad COMPILER statement: '
	jsr	$13e0(a5)
	lea	-$7c64(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_0b47e:
	bra.w	c_0b0a2
c_0b482:
	jmp	(end_statement-code).l
c_0b488:
	moveq	#48,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	moveq	#49,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#50,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0b67e
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0b4fc
	move.l	-$7ee2(a6),-$7d9a(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7d32(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_0b548
c_0b4fc:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f82(a6),-$7d9a(a6)
c_0b548:
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0b5d6
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7d16(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#-128,d1
	cmp.l	-$7d16(a6),d1
	sle	d1
	cmpi.l	#$80,-$7d16(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0b5cc
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fc2(a6),-$7d96(a6)
	bra.w	c_0b5d2
c_0b5cc:
	move.l	-$7ed6(a6),-$7d96(a6)
c_0b5d2:
	bra.w	c_0b600
c_0b5d6:
	move.l	#$1f9c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),-$7d96(a6)
c_0b600:
	moveq	#48,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b628
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0b628:
	moveq	#49,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b650
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0b650:
	moveq	#50,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b678
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0b678:
	jmp	(end_statement-code).l
c_0b67e:
	moveq	#51,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b6c0
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0b6c0:
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b74e
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0b742
	jsr	(compile_expression-code).l
	move.l	-$7d0e(a6),d0
	cmp.l	-$7e1e(a6),d0
	beq.w	c_0b720
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	30,$09,'Warning: RETURN type mismatch',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_0b720:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_0b742:
	jsr	(c_1cfe8-code).l
	jmp	(end_statement-code).l
c_0b74e:
	moveq	#54,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0b762
	addq.l	#1,token_ptr(a6)
	jmp	(PROCIN-code).l
c_0b762:
	moveq	#55,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0bf26
	jsr	(emit_bra_w-code).l
	subq.l	#1,token_ptr(a6)
	moveq	#0,d0
	move.l	d0,-$7ebe(a6)
c_0b77c:
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0b7b8
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
c_0b7b8:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0b77c
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0bacc
c_0b7f2:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0b848
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0b848:
	move.l	token_ptr(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0b946
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7e1e(a6)
	bge.w	c_0b914
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0b942
c_0b914:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_0b942:
	bra.w	c_0bac2
c_0b946:
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_0ba2e
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	add.l	target_value(a6),d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0bac2
c_0ba2e:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_0ba96
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7e1e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	add.l	target_value(a6),d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
	bra.w	c_0bac2
c_0ba96:
	move.l	#$1,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_0bac2:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0bacc:
	cmp.l	a3,d0
	bge.w	c_0b7f2
	movea.l	(sp)+,a3
	jsr	(c_1cfe8-code).l
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0bf02
c_0bb08:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),-$7e22(a6)
	move.l	-$7e1e(a6),-$7e26(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0bba0
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_0bb84
	moveq	#1,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_0bb9c
c_0bb84:
	tst.l	-$7e26(a6)
	bne.w	c_0bb96
	moveq	#19,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_0bb9c
c_0bb96:
	moveq	#3,d0
	move.l	d0,-$7fe6(a6)
c_0bb9c:
	bra.w	c_0bba6
c_0bba0:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
c_0bba6:
	move.l	#$1f8c0,d1
	move.l	-$7fe6(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	tst.l	-$7e1e(a6)
	bge.w	c_0bdd6
	move.l	-$7fe6(a6),d0
	tst.l	d0
	beq.w	c_0bc9e
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f42(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7f9a(a6),-$7d9a(a6)
	bra.w	c_0bd58
c_0bc9e:
	jsr	(c_20d90-code).l
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_0bcba
	move.l	-$7f9a(a6),-$7cf6(a6)
	bra.w	c_0bcc0
c_0bcba:
	move.l	-$7fa2(a6),-$7cf6(a6)
c_0bcc0:
	move.l	-$7cf6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7cf2(a6)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0bd58:
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0bd90
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0bd90:
	tst.l	-$7fe6(a6)
	bne.w	c_0bdd2
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0bdd2:
	bra.w	c_0bef8
c_0bdd6:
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
	add.l	var_table(a6),d0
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
	beq.w	c_0be6c
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	bra.w	c_0be98
c_0be6c:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
c_0be98:
	move.l	-$7e32(a6),d0
	subq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00f8		; sub.l	#$f8,d0
	ble.w	c_0bed0
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0bed0:
	move.l	-$7fe6(a6),d0
	tst.l	d0
	beq.w	c_0bef8
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
c_0bef8:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0bf02:
	cmp.l	a3,d0
	ble.w	c_0bb08
	movea.l	(sp)+,a3
	move.l	-$7e2e(a6),d0
	sub.l	code_ptr(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0bf26:
	moveq	#56,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c174
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	bne.w	c_0bf94
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	movea.l	-$7c20(a6),a2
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
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0c066
c_0bf94:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0c066:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c0d8
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0c0fa
c_0c0d8:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0c0fa:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c13e
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0c160
c_0c13e:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$80,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0c160:
	move.l	#$c6,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0c174:
	moveq	#57,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c24a
	move.l	#$c7,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
c_0c18c:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#24,d1
	sub.l	d1,d0
	bne.w	c_0c226
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$c8,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0c234
c_0c226:
	move.l	#$c9,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0c234:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0c18c
	jmp	(end_statement-code).l
c_0c24a:
	moveq	#58,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#59,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0c6fe
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	tst.l	-$7e1e(a6)
	slt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_0c66c
	tst.l	-$7e1e(a6)
	bge.w	c_0c5ae
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c432
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0c5aa
c_0c432:
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	beq.w	c_0c516
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0c56c
c_0c516:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_0c56c:
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e32(a6),token_ptr(a6)
c_0c5aa:
	bra.w	c_0c63e
c_0c5ae:
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e32(a6),token_ptr(a6)
c_0c63e:
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c65a
	move.l	#$122,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0c668
c_0c65a:
	move.l	#$123,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0c668:
	bra.w	c_0c6f8
c_0c66c:
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e32(a6),token_ptr(a6)
	moveq	#58,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c6ea
	move.l	#$ca,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0c6f8
c_0c6ea:
	move.l	#$cb,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0c6f8:
	jmp	(end_statement-code).l
c_0c6fe:
	moveq	#60,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c7ac
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c776
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0c798
c_0c776:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0c798:
	move.l	#$cc,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0c7ac:
	moveq	#61,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c8aa
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0c852
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c7,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0c896
c_0c852:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$7d00,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0c896:
	move.l	#$cd,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0c8aa:
	move.l	-$7e2a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#65,d1
	sub.l	d1,d0
	bne.w	c_0c968
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$1f8c3,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	moveq	#64,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c94a
	move.l	#$d5,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0c94a:
	moveq	#65,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0c968
	move.l	#$d6,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0c968:
	moveq	#66,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ce0a
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),-$7e32(a6)
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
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
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	cmpi.l	#$ff,-$7e26(a6)
	bne.w	c_0c9c6
	moveq	#-1,d0
	move.l	d0,-$7e26(a6)
c_0c9c6:
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7cfe(a6)
	cmpi.l	#$ff,-$7cfe(a6)
	bne.w	c_0ca04
	moveq	#-1,d0
	move.l	d0,-$7cfe(a6)
c_0ca04:
	move.l	-$7cfe(a6),d1
	cmp.l	-$7e26(a6),d1
	sne	d1
	moveq	#5,d0
	cmp.l	-$7e26(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0ca4a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'SWAP type mismatch'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_0ca4a:
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$1fac0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	jsr	(c_20d90-code).l
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7cfa(a6)
	moveq	#1,d0
	cmp.l	-$7e26(a6),d0
	bge.w	c_0cb3e
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_20296-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
	bra.w	c_0ce04
c_0cb3e:
	tst.l	-$7e26(a6)
	blt.w	c_0cc84
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7e26(a6)
	bne.w	c_0cc80
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0cc80:
	bra.w	c_0ce04
c_0cc84:
	move.l	-$7fa2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_0cc9a
	move.l	-$7f9a(a6),-$7cf6(a6)
	bra.w	c_0cca0
c_0cc9a:
	move.l	-$7fa2(a6),-$7cf6(a6)
c_0cca0:
	move.l	-$7cf6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7cf2(a6)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f7e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cfa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d36(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7cf6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7cf2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0ce04:
	jmp	(end_statement-code).l
c_0ce0a:
	moveq	#67,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cee2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,token_ptr(a6)
	moveq	#28,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ce4a
	move.l	#$46,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7fce(a6)
	jmp	(INPUTIN-code).l
c_0ce4a:
	addq.l	#1,token_ptr(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ce6c
	move.l	#$d7,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ce6c:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0ce8c
	move.l	#$d8,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ce8c:
	moveq	#0,d0
	tst.l	d0
	beq.w	c_0cee2
c_0ce94:
	move.l	(sp)+,-$7ce2(a6)
	rts
c_0ce9a:
	lea	$4(sp),a1
	lea	-$7ce2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0ce94(pc)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7ce2(a6),-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	rts
c_0cee2:
	moveq	#68,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0cf36
c_0ceec:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0cf30
	move.l	#$bf,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(compile_expression-code).l
	jsr	(c_11e7a-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cf2c
	addq.l	#1,token_ptr(a6)
c_0cf2c:
	bra.w	c_0ceec
c_0cf30:
	jmp	(end_statement-code).l
c_0cf36:
	moveq	#69,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d226
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cf80
	addq.l	#1,token_ptr(a6)
c_0cf80:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0cfd8
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0cfd8:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0cfee
	addq.l	#1,token_ptr(a6)
c_0cfee:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d048
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0d048:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	c_0d090
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0d082
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0d082:
	move.l	#$d9,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0d090:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0d0a6
	addq.l	#1,token_ptr(a6)
c_0d0a6:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d0fa
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$da,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0d0fa:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0d110
	addq.l	#1,token_ptr(a6)
c_0d110:
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d168
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0d168:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0d17e
	addq.l	#1,token_ptr(a6)
c_0d17e:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d1d8
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),d1
	moveq	#2,d0
	or.l	d1,d0
	move.l	d0,-$7e22(a6)
c_0d1d8:
	move.l	-$7e22(a6),d0
	tst.l	d0
	beq.w	c_0d220
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0d212
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0d212:
	move.l	#$db,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0d220:
	jmp	(end_statement-code).l
c_0d226:
	moveq	#70,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d49e
	moveq	#1,d0
	move.l	d0,-$7fe6(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d2ae
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	tst.l	d0
	bne.w	c_0d278
	jmp	(c_0d45e-code).l
	bra.w	c_0d2a8
c_0d278:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe6(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe6(a6),d0
	tst.l	d0
	bpl.s	c_0d29c
	neg.l	d0
c_0d29c:
	subq.l	#1,d0
	beq.w	c_0d2a8
	jmp	(c_0d45e-code).l
c_0d2a8:
	move.l	$6c(a5),$68(a5)
c_0d2ae:
	tst.l	-$7fe6(a6)
	ble.w	c_0d3e8
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0d398
	move.l	-$7cc2(a6),d0
	tst.l	d0
	beq.w	c_0d38e
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	-$7cc2(a6),d0
	ext.l	d0
	moveq	#9,d1
	sub.l	d1,d0
	bne.w	c_0d34e
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7cc2(a6),d0
	swap	d0
	ext.l	d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f96(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0d374
c_0d34e:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7cc2(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_0d374:
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
	bra.w	c_0d394
c_0d38e:
	jmp	(c_0d45e-code).l
c_0d394:
	bra.w	c_0d3e4
c_0d398:
	move.l	-$7cc2(a6),d0
	tst.l	d0
	beq.w	c_0d3de
	move.l	-$7cbe(a6),d0
	tst.l	d0
	beq.w	c_0d3c2
	move.l	code_ptr(a6),d0
	sub.l	-$7cbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7cbe(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
c_0d3c2:
	move.l	#$0,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7cbe(a6)
	addq.l	#2,code_ptr(a6)
	bra.w	c_0d3e4
c_0d3de:
	jsr	(c_1cfe8-code).l
c_0d3e4:
	bra.w	c_0d458
c_0d3e8:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7d46(a6),d0
	dc.w	$d0bc,$0000,$003c		; add.l	#$3c,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0d458
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
c_0d458:
	jmp	(end_statement-code).l
c_0d45e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,$09,'Bad EXIT'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0d498
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
c_0d498:
	jmp	(end_statement-code).l
c_0d49e:
	moveq	#71,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d536
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d500
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	bra.w	c_0d522
c_0d500:
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_0d522:
	move.l	#$dc,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d536:
	moveq	#72,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d5aa
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0d57e
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0d596
c_0d57e:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
c_0d596:
	move.l	#$dd,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d5aa:
	moveq	#74,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d8d6
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7d0a(a6)
	moveq	#39,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d5f0
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	jsr	(load_target_a0-code).l
	move.l	#$51,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d5f0:
	moveq	#87,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d61e
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	jsr	(load_target_a0-code).l
	move.l	#$de,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d61e:
	moveq	#35,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d64c
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	jsr	(load_target_a0-code).l
	move.l	#$df,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d64c:
	moveq	#107,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d67a
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	jsr	(load_target_a0-code).l
	move.l	#$e0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d67a:
	moveq	#104,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d6d6
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	jsr	(load_target_a0-code).l
	move.l	#$e1,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0d6d6:
	moveq	#43,d0
	cmp.l	-$7d0a(a6),d0
	bne.w	c_0d6f0
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	jmp	(end_statement-code).l
c_0d6f0:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0d8d6
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#0,d0
	move.l	d0,-$7e2e(a6)
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
c_0d750:
	move.l	-$7e2e(a6),d0
	tst.l	d0
	beq.w	c_0d776
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0d776
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.b	d0,(a0)
c_0d776:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e2e(a6)
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8e0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target_in-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	moveq	#32,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d7f4
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
c_0d7f4:
	moveq	#51,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d814
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
c_0d814:
	moveq	#71,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d83a
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
c_0d83a:
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0d860
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0d860
	move.l	-$7e32(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	code_ptr(a6),d0
	sub.l	-$7e32(a6),d0
	move.b	d0,(a0)
c_0d860:
	moveq	#32,d0
	cmp.l	-$7e2a(a6),d0
	beq.w	c_0d87e
	move.l	#$0,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e32(a6)
c_0d87e:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0d750
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_0d89c
	subq.l	#2,code_ptr(a6)
c_0d89c:
	moveq	#71,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0d8b4
	move.l	#$dc,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0d8b4:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_0d8d0
	move.l	-$7e2e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.b	d0,(a0)
c_0d8d0:
	jmp	(end_statement-code).l
c_0d8d6:
	moveq	#75,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0dce8
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#29,d1
	sub.l	d1,d0
	bne.w	c_0da00
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	cmpi.l	#$ff,-$7e1e(a6)
	bne.w	c_0d978
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_0d978:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$e5,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0da00:
	move.l	#$1f8c0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7fa2(a6),-(sp)
	jsr	(c_0dc10-code).l
	lea	$c(sp),sp
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	addq.l	#1,token_ptr(a6)
	cmpi.l	#$ff,-$7e26(a6)
	bne.w	c_0da5a
	moveq	#-1,d0
	move.l	d0,-$7e26(a6)
c_0da5a:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	token_ptr(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#76,d1
	sub.l	d1,d0
	bne.w	c_0dacc
	jsr	(compile_expression-code).l
	move.l	#$1f9c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$e3,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0dacc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#77,d1
	sub.l	d1,d0
	bne.w	c_0db0e
	addq.l	#1,token_ptr(a6)
	move.l	#$1f9c3,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_0dc10-code).l
	lea	$c(sp),sp
	move.l	#$e6,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0db0e:
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	dc.w	$92bc,$0000,$00e0		; sub.l	#$e0,d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_0db56
	jsr	(compile_expression-code).l
	move.l	#$e2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0db56:
	move.l	#$1f9c3,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7f9e(a6),-(sp)
	jsr	(c_0dc10-code).l
	lea	$c(sp),sp
	addq.l	#1,token_ptr(a6)
	move.l	#$1fbcf,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7f9a(a6),-(sp)
	jsr	(c_0dc10-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$e4,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7faa(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jmp	(end_statement-code).l
c_0dc02:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7d5a(a6)
	rts
c_0dc10:
	lea	$4(sp),a1
	lea	-$7d5a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0dc02(pc)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	jsr	(c_16c8a-code).l
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fe6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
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
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_0dce8:
	moveq	#79,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ddf2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0dd38
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0dd38:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0dd84
	addq.l	#1,token_ptr(a6)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0dd84:
	jsr	(compile_expression-code).l
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(resolve_target-code).l
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),d1
	moveq	#-2,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$e7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ddf2:
	moveq	#80,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0dfc2
	move.l	token_ptr(a6),d1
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
	beq.w	c_0de28
	addq.l	#1,token_ptr(a6)
c_0de28:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	movea.l	-$7c0c(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_0df88
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	movea.l	-$7c0c(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0df88:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e22(a6),d0
	dc.w	$d0bc,$0000,$00cf		; add.l	#$cf,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0dfc2:
	moveq	#81,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0dfe0
	move.l	#$37,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0dfe0:
	moveq	#82,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e07a
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_0e014
	addq.l	#1,token_ptr(a6)
	move.l	#$e9,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0e014:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#26,d1
	sub.l	d1,d0
	bne.w	c_0e036
	addq.l	#1,token_ptr(a6)
	move.l	#$bc,-$7e26(a6)
	bra.w	c_0e03e
c_0e036:
	move.l	#$e8,-$7e26(a6)
c_0e03e:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e26(a6),-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0e07a:
	moveq	#85,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e61e
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0e232
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#88,d1
	sub.l	d1,d0
	bne.w	c_0e18c
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fbcc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$57,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
	bra.w	c_0e22e
c_0e18c:
	move.l	#$1f9f0,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e4b2-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#14,d0
	move.l	d0,-$7e32(a6)
c_0e22e:
	bra.w	c_0e416
c_0e232:
	move.l	#$1f9cc,-(sp)
	move.l	#$2,-(sp)
	jsr	(c_0e4b2-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	slt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_0e3da
	move.l	#$1f9cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$44c,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#13,d0
	move.l	d0,-$7e32(a6)
	bra.w	c_0e416
c_0e3da:
	move.l	#$1f9fc,-(sp)
	move.l	#$4,-(sp)
	jsr	(c_0e4b2-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$44e,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#88,d0
	move.l	d0,-$7e32(a6)
c_0e416:
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#21,d0
	sub.l	d0,d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_0e474
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fbfc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0e496
c_0e474:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0e496:
	move.l	-$7e32(a6),-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0e4a8:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts
c_0e4b2:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0e4a8(pc)
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_0e61e:
	moveq	#86,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e726
	moveq	#0,d0
	move.l	d0,-$7e22(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e67a
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#2,d0
	move.l	d0,-$7e22(a6)
c_0e67a:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0e690
	addq.l	#1,token_ptr(a6)
c_0e690:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0e6e2
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,d1
	move.l	-$7e22(a6),d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,-$7e22(a6)
c_0e6e2:
	moveq	#3,d0
	cmp.l	-$7e22(a6),d0
	ble.w	c_0e712
	move.l	#$0,-(sp)
	moveq	#2,d0
	sub.l	-$7e22(a6),d0
	move.l	d0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0e712:
	move.l	#$ea,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0e726:
	moveq	#96,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e744
	move.l	#$eb,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0e744:
	moveq	#99,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	moveq	#102,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#103,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0e9d6
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00da		; sub.l	#$da,d0
	bne.w	c_0e786
	addq.l	#1,token_ptr(a6)
c_0e786:
	moveq	#0,d0
	move.l	d0,-$7e32(a6)
	movea.l	-$7c10(a6),a0
	move.l	token_ptr(a6),(a0)
	moveq	#1,d0
	move.l	d0,-$7ebe(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_0e7b2
	jsr	(compile_expression-code).l
c_0e7b2:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0e806
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	addq.l	#1,-$7ebe(a6)
	addq.l	#2,-$7e32(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0e7fc
	addq.l	#1,token_ptr(a6)
	addq.l	#2,-$7e32(a6)
c_0e7fc:
	jsr	(compile_expression-code).l
	bra.w	c_0e7b2
c_0e806:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00d9		; sub.l	#$d9,d0
	bne.w	c_0e81e
	addq.l	#1,token_ptr(a6)
c_0e81e:
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	move.l	-$7ebe(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_0e916
c_0e848:
	movea.l	-$7c10(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#44,d1
	sub.l	d1,d0
	bne.w	c_0e8c0
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0e90c
c_0e8c0:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0e90c:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_0e916:
	cmp.l	a3,d0
	bge.w	c_0e848
	movea.l	(sp)+,a3
	moveq	#99,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e936
	move.l	#$c2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0e936:
	moveq	#102,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e94e
	move.l	#$c3,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0e94e:
	moveq	#103,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0e966
	move.l	#$c4,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0e966:
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	movea.l	-$7c10(a6),a0
	move.l	(a0),token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	beq.w	c_0e9be
	jsr	(compile_expression-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
c_0e9be:
	movea.l	-$7c10(a6),a2
	move.l	-$7ebe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	jmp	(end_statement-code).l
c_0e9d6:
	move.l	-$7e2a(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	moveq	#101,d1
	sub.l	d1,d0
	bne.w	c_0ebe8
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	#$fcc0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_0eacc-code).l
	addq.l	#8,sp
	move.l	#$fcc2,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_0eacc-code).l
	addq.l	#8,sp
	move.l	#$fcc6,-(sp)
	move.l	-$7fb6(a6),-(sp)
	jsr	(c_0eacc-code).l
	addq.l	#8,sp
	move.l	#$fcce,-(sp)
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_0eacc-code).l
	addq.l	#8,sp
	move.l	#$fcde,-(sp)
	move.l	-$7fae(a6),-(sp)
	jsr	(c_0eacc-code).l
	addq.l	#8,sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	#$1f8fe,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#100,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0eaae
	move.l	#$ec,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0eabc
c_0eaae:
	move.l	#$ed,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0eabc:
	jmp	(end_statement-code).l
c_0eac2:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	rts
c_0eacc:
	lea	$4(sp),a1
	lea	-$7dca(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0eac2(pc)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	subq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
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
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0eb8e
	move.l	#$0,-(sp)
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
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	movem.l	(sp)+,d1-d2
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	bra.w	c_0ebe6
c_0eb8e:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d1
	ext.l	d1
	move.l	#$ff00000,d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0ebe6:
	rts
c_0ebe8:
	moveq	#108,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ec34
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$ee,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ec34:
	moveq	#109,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ec80
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$ef,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ec80:
	cmpi.l	#$141,-$7e2a(a6)
	seq	d0
	moveq	#110,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#111,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_0ecc0
	move.l	#$2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ecc0:
	moveq	#118,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0ecde
	move.l	#$108,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ecde:
	cmpi.l	#$81,-$7e2a(a6)
	seq	d1
	cmpi.l	#$82,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0ee18
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fcc0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0edb4
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fcc4,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0edd6
c_0edb4:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0edd6:
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1fccc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$f0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0ee18:
	cmpi.l	#$91,-$7e2a(a6)
	bne.w	c_0ef1c
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$ffff8240,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
c_0ee4c:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0ef16
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0eef8
	move.l	-$7dfe(a6),d0
	tst.l	d0
	beq.w	c_0eea8
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7dfe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7dfe(a6)
c_0eea8:
	jsr	(compile_expression-code).l
	move.l	#$1fac0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_0eefc
c_0eef8:
	addq.l	#2,-$7dfe(a6)
c_0eefc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ef12
	addq.l	#1,token_ptr(a6)
c_0ef12:
	bra.w	c_0ee4c
c_0ef16:
	jmp	(end_statement-code).l
c_0ef1c:
	cmpi.l	#$92,-$7e2a(a6)
	bne.w	c_0ef2e
	jmp	(c_0a7ee-code).l
c_0ef2e:
	cmpi.l	#$93,-$7e2a(a6)
	bne.w	c_0ef46
	moveq	#1,d0
	move.l	d0,-$7ce6(a6)
	jmp	(PRINTIN-code).l
c_0ef46:
	cmpi.l	#$94,-$7e2a(a6)
	bne.w	c_0ef6a
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,token_ptr(a6)
c_0ef6a:
	cmpi.l	#$95,-$7e2a(a6)
	bne.w	c_0ef82
	jsr	(compile_expression-code).l
	jmp	(end_statement-code).l
c_0ef82:
	cmpi.l	#$96,-$7e2a(a6)
	bne.w	c_0f332
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0efbe
	jsr	(c_0eff2-code).l
	move.l	#$f1,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0efbe:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_0efec
	addq.l	#1,token_ptr(a6)
	jsr	(c_0eff2-code).l
	move.l	#$f2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0efbe
c_0efec:
	jmp	(end_statement-code).l
c_0eff2:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_0f04c:
	move.l	(sp)+,-$7ce2(a6)
	rts
c_0f052:
	lea	$4(sp),a1
	lea	-$7ce2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0f04c(pc)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8dc,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#21,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0f1b6
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_0f1b6:
	move.l	-$7ce2(a6),-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	rts
c_0f1c4:
	move.l	(sp)+,-$7ce2(a6)
	move.l	(sp)+,-$7d06(a6)
	rts
c_0f1ce:
	lea	$4(sp),a1
	lea	-$7d06(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7ce2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_0f1c4(pc)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c6,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7d06(a6),d0
	tst.l	d0
	beq.w	c_0f2a4
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8ce,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_0f2a4:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_0f324
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7ce2(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0f330
c_0f324:
	move.l	-$7ce2(a6),-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_0f330:
	rts
c_0f332:
	cmpi.l	#$97,-$7e2a(a6)
	bne.w	c_0f352
	move.l	#$f3,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f352:
	cmpi.l	#$98,-$7e2a(a6)
	bne.w	c_0f372
	move.l	#$f4,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f372:
	cmpi.l	#$99,-$7e2a(a6)
	bne.w	c_0f392
	move.l	#$f5,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f392:
	cmpi.l	#$9a,-$7e2a(a6)
	bne.w	c_0f3b2
	move.l	#$f6,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f3b2:
	cmpi.l	#$9b,-$7e2a(a6)
	bne.w	c_0f3d8
	move.l	#$f8,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0f1ce-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0f3d8:
	cmpi.l	#$9c,-$7e2a(a6)
	bne.w	c_0f3fe
	move.l	#$fa,-(sp)
	move.l	#$0,-(sp)
	jsr	(c_0f1ce-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0f3fe:
	cmpi.l	#$9d,-$7e2a(a6)
	bne.w	c_0f424
	move.l	#$fc,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0f1ce-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0f424:
	cmpi.l	#$9e,-$7e2a(a6)
	bne.w	c_0f44a
	move.l	#$fe,-(sp)
	move.l	#$1,-(sp)
	jsr	(c_0f1ce-code).l
	addq.l	#8,sp
	jmp	(end_statement-code).l
c_0f44a:
	cmpi.l	#$9f,-$7e2a(a6)
	bne.w	c_0f48c
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0f478
	move.l	#$10c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_0f486
c_0f478:
	move.l	#$f7,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
c_0f486:
	jmp	(end_statement-code).l
c_0f48c:
	cmpi.l	#$a1,-$7e2a(a6)
	bne.w	c_0f73a
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0f4c8
	addq.l	#2,token_ptr(a6)
	move.l	#$100,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f4c8:
	cmpi.l	#$a3,-$7e2a(a6)
	bne.w	c_0f4ec
	addq.l	#2,token_ptr(a6)
	move.l	#$101,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f4ec:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0f510
	addq.l	#2,token_ptr(a6)
	move.l	#$102,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f510:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0f5ba
	move.l	#$103,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f5ba:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0f5da
	addq.l	#1,token_ptr(a6)
c_0f5da:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0f62a
	jsr	(c_11aba-code).l
	move.l	#$1f8cf,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),-$7fca(a6)
	bra.w	c_0f64c
c_0f62a:
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0f64c:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0f662
	addq.l	#1,token_ptr(a6)
c_0f662:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0f6b2
	jsr	(c_11aba-code).l
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e22(a6),-$7fca(a6)
	bra.w	c_0f6d4
c_0f6b2:
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0f6d4:
	move.l	-$7fb2(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$1f8df,-(sp)
	move.l	#$5,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$104,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f73a:
	cmpi.l	#$a2,-$7e2a(a6)
	bne.w	c_0f88c
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	moveq	#88,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_0f776
	addq.l	#2,token_ptr(a6)
	move.l	#$105,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f776:
	cmpi.l	#$a4,-$7e2a(a6)
	bne.w	c_0f7f2
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$106,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f7f2:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c4,-(sp)
	move.l	#$3,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$107,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0f88c:
	cmpi.l	#$b7,-$7e2a(a6)
	bne.w	c_0fcf2
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	movea.l	-$7c20(a6),a2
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
	beq.w	c_0fb3c
	move.l	#$1f8c4,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e26(a6)
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fa48
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_20296-code).l
	lea	$10(sp),sp
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fa08
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
	bra.w	c_0fa26
c_0fa08:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
c_0fa26:
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1fb4a-code).l
	lea	$10(sp),sp
	bra.w	c_0fb38
c_0fa48:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1e648-code).l
	lea	$1c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7e26(a6),-(sp)
	jsr	(c_1ed4c-code).l
	lea	$1c(sp),sp
c_0fb38:
	bra.w	c_0fcec
c_0fb3c:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fb82
	move.l	-$7ee2(a6),target_mode(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,target_value(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#6,d0
	move.l	d0,-$7e86(a6)
	bra.w	c_0fbda
c_0fb82:
	move.l	#$1f8c4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7f7a(a6),target_mode(a6)
	moveq	#0,d0
	move.l	d0,target_value(a6)
	moveq	#2,d0
	move.l	d0,-$7e86(a6)
c_0fbda:
	addq.l	#2,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fc5c
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_0fc3c
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
	bra.w	c_0fc58
c_0fc3c:
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
c_0fc58:
	bra.w	c_0fcec
c_0fc5c:
	move.l	#$1fcc4,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	-$7e86(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
	move.l	-$7e86(a6),-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
c_0fcec:
	jmp	(end_statement-code).l
c_0fcf2:
	cmpi.l	#$115,-$7e2a(a6)
	bne.w	c_0fd0a
	jsr	(c_1cfd8-code).l
	jmp	(end_statement-code).l
c_0fd0a:
	cmpi.l	#$116,-$7e2a(a6)
	bne.w	c_0fdf6
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$0095		; sub.l	#$95,d0
	bne.w	c_0fd52
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fd4c
	jsr	(compile_expression-code).l
c_0fd4c:
	jmp	(end_statement-code).l
c_0fd52:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fdc0
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_0fde2
c_0fdc0:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_0fde2:
	move.l	#$49,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_0fdf6:
	cmpi.l	#$117,-$7e2a(a6)
	bne.w	c_0fe92
	subq.l	#1,token_ptr(a6)
c_0fe06:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8d3,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$109,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_0fe06
	jmp	(end_statement-code).l
c_0fe92:
	cmpi.l	#$118,-$7e2a(a6)
	bne.w	c_0ff36
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0fec0
	jsr	(compile_expression-code).l
c_0fec0:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0fed6
	addq.l	#1,token_ptr(a6)
c_0fed6:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0fef8
	jsr	(compile_expression-code).l
c_0fef8:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ff0e
	addq.l	#1,token_ptr(a6)
c_0ff0e:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_0ff30
	jsr	(compile_expression-code).l
c_0ff30:
	jmp	(end_statement-code).l
c_0ff36:
	cmpi.l	#$119,-$7e2a(a6)
	seq	d1
	cmpi.l	#$11a,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_0ff5c
	jmp	(end_statement-code).l
c_0ff5c:
	cmpi.l	#$11b,-$7e2a(a6)
	bne.w	c_1009c
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_0ffa8
	addq.l	#1,token_ptr(a6)
c_0ffa8:
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#5,d1
	sgt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_10000
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_10022
c_10000:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_10022:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_10066
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_10088
c_10066:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_10088:
	move.l	#$ce,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1009c:
	cmpi.l	#$11c,-$7e2a(a6)
	sge	d1
	cmpi.l	#$121,-$7e2a(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_100c8
	jsr	(compile_expression-code).l
	jmp	(end_statement-code).l
c_100c8:
	cmpi.l	#$121,-$7e2a(a6)
	bne.w	c_10140
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$d4,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10140:
	cmpi.l	#$122,-$7e2a(a6)
	bne.w	c_1018a
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$10a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1018a:
	cmpi.l	#$123,-$7e2a(a6)
	bne.w	c_10202
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$10b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10202:
	cmpi.l	#$124,-$7e2a(a6)
	bne.w	c_1024c
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$d3,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1024c:
	cmpi.l	#$125,-$7e2a(a6)
	bne.w	c_10296
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$10d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10296:
	cmpi.l	#$126,-$7e2a(a6)
	bne.w	c_102e0
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$10e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_102e0:
	cmpi.l	#$127,-$7e2a(a6)
	bne.w	c_1032a
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$10f,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1032a:
	cmpi.l	#$128,-$7e2a(a6)
	bne.w	c_1034a
	move.l	#$2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1034a:
	cmpi.l	#$129,-$7e2a(a6)
	bne.w	c_10408
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(c_11aba-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7e22(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$110,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	addq.l	#1,token_ptr(a6)
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_10402
	jsr	(compile_expression-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
	addq.l	#1,token_ptr(a6)
c_10402:
	jmp	(end_statement-code).l
c_10408:
	cmpi.l	#$12a,-$7e2a(a6)
	seq	d1
	cmpi.l	#$12b,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_104f2
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7fa2(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f9c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$c5,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
	addq.l	#1,token_ptr(a6)
	jmp	(end_statement-code).l
c_104f2:
	cmpi.l	#$12c,-$7e2a(a6)
	bne.w	c_10512
	move.l	#$c0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10512:
	cmpi.l	#$12d,-$7e2a(a6)
	bne.w	c_10532
	move.l	#$c1,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10532:
	cmpi.l	#$12e,-$7e2a(a6)
	bne.w	c_1057c
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00a1		; sub.l	#$a1,d0
	bne.w	c_10568
	addq.l	#1,token_ptr(a6)
	move.l	#$111,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_10576
c_10568:
	move.l	#$112,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_10576:
	jmp	(end_statement-code).l
c_1057c:
	cmpi.l	#$12f,-$7e2a(a6)
	bne.w	c_1059c
	move.l	#$113,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1059c:
	cmpi.l	#$130,-$7e2a(a6)
	bne.w	c_105bc
	move.l	#$114,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_105bc:
	cmpi.l	#$131,-$7e2a(a6)
	bne.w	c_10606
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$115,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10606:
	cmpi.l	#$132,-$7e2a(a6)
	bne.w	c_10696
	subq.l	#1,token_ptr(a6)
c_10616:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$116,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_10616
	jmp	(end_statement-code).l
c_10696:
	cmpi.l	#$133,-$7e2a(a6)
	bne.w	c_10760
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_1071e
	move.l	#$117,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1071e:
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c3,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$118,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10760:
	cmpi.l	#$134,-$7e2a(a6)
	bne.w	c_107d8
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$119,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_107d8:
	cmpi.l	#$136,-$7e2a(a6)
	bne.w	c_10874
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
	addq.l	#2,token_ptr(a6)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	34,$09,'Tokenizer error line - error code',$16
	jsr	$13e0(a5)
	move.l	token_ptr(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	jmp	(end_statement-code).l
c_10874:
	cmpi.l	#$137,-$7e2a(a6)
	bne.w	c_10894
	move.l	#$11b,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10894:
	cmpi.l	#$138,-$7e2a(a6)
	bne.w	c_109b2
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_108fc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_1097e
	addq.l	#1,-$7e32(a6)
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c1,d1
	moveq	#32,d2
	moveq	#-1,d0
	lsr.l	d2,d0
	sub.l	-$7e32(a6),d0
	eor.l	d1,d0
	move.l	d0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	-$7e32(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_108fc
c_1097e:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$11c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_109b2:
	cmpi.l	#$139,-$7e2a(a6)
	bne.w	c_109d2
	move.l	#$11d,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_109d2:
	cmpi.l	#$13a,-$7e2a(a6)
	bne.w	c_109f2
	move.l	#$11e,-(sp)
	jsr	(c_0ce9a-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_109f2:
	cmpi.l	#$13b,-$7e2a(a6)
	seq	d1
	cmpi.l	#$13c,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_10a80
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_10a34
	jsr	(compile_expression-code).l
c_10a34:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_10a4a
	addq.l	#1,token_ptr(a6)
c_10a4a:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_10a6c
	jsr	(compile_expression-code).l
c_10a6c:
	move.l	#$2,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10a80:
	cmpi.l	#$13e,-$7e2a(a6)
	bne.w	c_10a92
	jmp	(end_statement-code).l
c_10a92:
	cmpi.l	#$13e,-$7e2a(a6)
	seq	d0
	cmpi.l	#$13f,-$7e2a(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$140,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_10b22
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_10ae4
	jsr	(compile_expression-code).l
c_10ae4:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#27,d1
	sub.l	d1,d0
	bne.w	c_10afa
	addq.l	#1,token_ptr(a6)
c_10afa:
	movea.l	-$7c34(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	c_10b1c
	jsr	(compile_expression-code).l
c_10b1c:
	jmp	(end_statement-code).l
c_10b22:
	cmpi.l	#$142,-$7e2a(a6)
	bne.w	c_10b64
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_10b50
	move.l	#$129,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_10b5e
c_10b50:
	move.l	#$11f,-(sp)
	jsr	(c_0f052-code).l
	addq.l	#4,sp
c_10b5e:
	jmp	(end_statement-code).l
c_10b64:
	cmpi.l	#$143,-$7e2a(a6)
	bne.w	c_10cc2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	dc.w	$90bc,$0000,$00e5		; sub.l	#$e5,d0
	bne.w	c_10c84
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_10c84
	addq.l	#2,token_ptr(a6)
	move.l	token_ptr(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e32(a6)
c_10bb8:
	moveq	#4,d0
	cmp.l	-$7e32(a6),d0
	bgt.w	c_10c44
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	move.w	d1,d3
	move.l	d0,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	move.l	token_ptr(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	jsr	$14d8(a5)			; UPPER$
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_21132-code).l
	addq.l	#6,sp
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	addq.l	#4,token_ptr(a6)
	subq.l	#4,-$7e32(a6)
	bra.w	c_10bb8
c_10c44:
	move.l	-$7e32(a6),d0
	tst.l	d0
	beq.w	c_10c7e
	move.l	-$7e32(a6),d0
	add.l	d0,token_ptr(a6)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	18,$09,'Odd INLINE length',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_10c7e:
	jmp	(end_statement-code).l
c_10c84:
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$128,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_10cc2:
	cmpi.l	#$144,-$7e2a(a6)
	bne.w	c_10cde
	addq.l	#4,token_ptr(a6)
	jsr	(compile_expression-code).l
	jmp	(end_statement-code).l
c_10cde:
	cmpi.l	#$145,-$7e2a(a6)
	bne.w	c_10cf4
	addq.l	#3,token_ptr(a6)
	jmp	(end_statement-code).l
c_10cf4:
	cmpi.l	#$146,-$7e2a(a6)
	bne.w	memory_move
	jmp	(end_statement-code).l

;------------------------------------------------------------------------------
; MEMORY_MOVE x,n TO y and MEMORY_MOVEB: compiles x, n and the target.  The target is loaded with register
; mask $fc62 ($10d6a): d1, d5, d6, a2, a3-a7 in use.  a2 being marked, the code for an array element
; target, which needs a2, saves it (move.l a2,-(a7)) around the element's address.  3.06 passes $1f8c2
; (d1, d6, d7, a3-a7) and leaves a2 free.  $fc62 is $1f8c4 shifted right one bit.
;------------------------------------------------------------------------------
memory_move:
	cmpi.l	#$147,-$7e2a(a6)
	seq	d1
	cmpi.l	#$148,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_113f0
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$fc62,-(sp)			; a2 marked as in use
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_10fd0
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe6(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe6(a6)
	bgt.w	c_10dec
	jmp	(end_statement-code).l
c_10dec:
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
	beq.w	c_10e20
	jmp	(c_10fd0-code).l
c_10e20:
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	c_10ee2
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7f3e(a6),-$7d96(a6)
	move.l	-$7f3a(a6),-$7d9a(a6)
	bra.w	c_10eee
c_10ee2:
	move.l	-$7f5e(a6),-$7d96(a6)
	move.l	-$7f5a(a6),-$7d9a(a6)
c_10eee:
	cmpi.l	#$148,-$7e2a(a6)
	bne.w	c_10f48
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe6(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10f3c
c_10f10:
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_10f3c:
	cmp.l	a3,d0
	ble.w	c_10f10
	movea.l	(sp)+,a3
	bra.w	c_10fc6
c_10f48:
	move.l	-$7fe6(a6),d1
	moveq	#2,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_10f78
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_10f78:
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_10fbe
c_10f92:
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_10fbe:
	cmp.l	a3,d0
	ble.w	c_10f92
	movea.l	(sp)+,a3
c_10fc6:
	jmp	(end_statement-code).l
	bra.w	c_113ea
c_10fd0:
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e1a(a6),d0
	tst.l	d0
	beq.w	c_11096
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7f3e(a6),-$7d96(a6)
	move.l	-$7f3a(a6),-$7d9a(a6)
	bra.w	c_110a2
c_11096:
	move.l	-$7f5e(a6),-$7d96(a6)
	move.l	-$7f5a(a6),-$7d9a(a6)
c_110a2:
	cmpi.l	#$147,-$7e2a(a6)
	bne.w	c_11262
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$a,-(sp)
	jsr	(c_1dd9e-code).l
	addq.l	#4,sp
	move.l	#$10,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e32(a6),d0
	bra.w	c_11244
c_11218:
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e32(a6)
c_11244:
	cmp.l	a3,d0
	ble.w	c_11218
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1e2f0-code).l
	addq.l	#8,sp
	bra.w	c_113ea
c_11262:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$c,-(sp)
	jsr	(c_1dd9e-code).l
	addq.l	#4,sp
	move.l	#$12,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,-$7e32(a6)
	moveq	#8,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7e32(a6),d0
	bra.w	c_113b2
c_11386:
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e32(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e32(a6)
c_113b2:
	cmp.l	a3,d0
	ble.w	c_11386
	movea.l	(sp)+,a3
	move.l	#$ffffffee,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1e2f0-code).l
	addq.l	#8,sp
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$ffffffe8,-(sp)
	move.l	-$7fc2(a6),-(sp)
	jsr	(c_1e2f0-code).l
	addq.l	#8,sp
c_113ea:
	jmp	(end_statement-code).l
c_113f0:
	cmpi.l	#$149,-$7e2a(a6)
	bne.w	c_11506
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_1148a
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	#$1f8cc,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_114f2
c_1148a:
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_114f2:
	move.l	#$120,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_11506:
	cmpi.l	#$14a,-$7e2a(a6)
	bne.w	c_11642
	move.l	token_ptr(a6),-$7e32(a6)
	jsr	(compile_expression-code).l
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#21,d1
	sub.l	d1,d0
	bne.w	c_115ce
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	#$1f8c2,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	#$1f8c6,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_1162e
c_115ce:
	lea	token_ptr(a6),a1
	lea	-$7e32(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
	jsr	(compile_expression-code).l
	move.l	-$7e32(a6),token_ptr(a6)
	move.l	#$1f8c2,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1162e:
	move.l	#$121,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_11642:
	cmpi.l	#$14b,-$7e2a(a6)
	seq	d1
	cmpi.l	#$14c,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11702
	jsr	(compile_expression-code).l
	move.l	#$1f8c0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7fca(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fa2(a6),-(sp)
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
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
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	cmpi.l	#$14b,-$7e2a(a6)
	bne.w	c_116ee
	move.l	#$124,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_116fc
c_116ee:
	move.l	#$125,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_116fc:
	jmp	(end_statement-code).l
c_11702:
	cmpi.l	#$14d,-$7e2a(a6)
	bne.w	c_1175a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	token_ptr(a6),d0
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
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	addq.l	#1,token_ptr(a6)
	move.l	#$126,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jmp	(end_statement-code).l
c_1175a:
	cmpi.l	#$14e,-$7e2a(a6)
	bne.w	c_11988
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7e32(a6)
	addq.l	#4,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7e22(a6)
	move.l	$6c(a5),$68(a5)
	addq.l	#1,token_ptr(a6)
	jsr	(compile_expression-code).l
	move.l	code_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7e2e(a6)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7e1e(a6),-(sp)
	move.l	#$2,-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	jsr	(c_11e7a-code).l
	cmpi.l	#$7ffe,-$7e22(a6)
	bge.w	c_11840
	move.l	#$0,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	-$7e22(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	bra.w	c_118ac
c_11840:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7e22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fa2(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ede(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	jsr	(emit_jmp-code).l
	addq.l	#8,sp
c_118ac:
	move.l	code_ptr(a6),d0
	sub.l	-$7e2e(a6),d0
	move.l	d0,-(sp)
	move.l	-$7e2e(a6),-(sp)
	jsr	(c_1e3f4-code).l
	addq.l	#8,sp
	move.l	-$7e32(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	(a0),d0
	cmp.l	-$7e22(a6),d0
	beq.w	c_11930
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	50,$09,'MEMORY_BLOCK size error (may be multiple defined)',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_11930:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1197a
	move.l	-$7e0e(a6),d1
	addq.l	#8,d1
	move.l	code_ptr(a6),d2
	move.l	-$7e22(a6),d0
	movea.l	d1,a1
	movea.l	d2,a2
	lsr.l	#2,d0
	bcc.s	c_11952
	move.w	(a1)+,(a2)+
c_11952:
	lsr.l	#1,d0
	bcc.s	c_11958
	move.l	(a1)+,(a2)+
c_11958:
	lsr.l	#1,d0
	bcc.s	c_11960
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_11960:
	lsr.l	#1,d0
	bcs.s	c_1196e
	bcc.s	c_11976
c_11966:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_1196e:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
c_11976:
	dbra	d0,c_11966
c_1197a:
	move.l	-$7e22(a6),d0
	add.l	d0,code_ptr(a6)
	jmp	(end_statement-code).l
c_11988:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'* Uncompiled statement $'
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_119c6
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_119c6:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	cmpi.l	#$438,-$7e3e(a6)
	bne.w	c_119f6
	move.l	-$7e42(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7de2(a6)
	bra.w	c_11a08
c_119f6:
	move.l	-$7e3e(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7de2(a6)
c_11a08:
	subq.l	#1,token_ptr(a6)
c_11a0c:
	move.l	-$7de2(a6),d0
	cmp.l	token_ptr(a6),d0
	ble.w	c_11a26
	addq.l	#1,token_ptr(a6)
	jsr	(c_03de0-code).l
	bra.w	c_11a0c
c_11a26:
	move.l	-$7de2(a6),token_ptr(a6)

end_statement:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_11a54
	move.l	-$7d86(a6),d0
	tst.l	d0
	beq.w	c_11a54
	move.l	#$7,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d86(a6)
c_11a54:
	move.l	pending_string_free(a6),d0
	tst.l	d0
	beq.w	c_11a82
	move.l	-$7d4e(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7dba(a6),-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,pending_string_free(a6)
c_11a82:
	jsr	(c_03de0-code).l
	rts

compile_expression:
	bra.w	c_11a9c
c_11a8e:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_11a9c:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	pea	c_11a8e(pc)
	moveq	#0,d0
	move.l	d0,-$7fca(a6)
	moveq	#0,d0
	tst.l	d0
	beq.w	c_11ae8
c_11aba:
	bra.w	c_11acc
c_11abe:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_11acc:
	move.l	-$7e2a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	pea	c_11abe(pc)
	move.l	-$7fca(a6),-$7e22(a6)
	move.l	-$7e1e(a6),-$7e26(a6)
c_11ae8:
	moveq	#0,d0
	move.l	d0,-$7dda(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c34(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_11b3c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,$09,'* Command-token in formula'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_11b3c:
	cmpi.l	#$f4,-$7e2a(a6)
	seq	d1
	cmpi.l	#$f5,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_11b62
	moveq	#1,d0
	move.l	d0,pending_string_free(a6)
c_11b62:
	movea.l	-$7c28(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#1,d0
	bne.w	c_11b8a
	cmpi.l	#$e5,-$7e2a(a6)
	beq.w	c_11b8a
	moveq	#1,d0
	move.l	d0,pending_string_free(a6)
c_11b8a:
	movea.l	-$7c28(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#2,d0
	bne.w	c_11bd4
	movea.l	-$7c1c(a6),a2
	move.l	a2,-(sp)
	movea.l	-$7c30(a6),a2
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
	bne.w	c_11bd4
	moveq	#1,d0
	move.l	d0,pending_string_free(a6)
c_11bd4:
	movea.l	-$7c30(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_11c4c
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	var_table(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe6(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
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
	bne.w	c_11c48
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_11c48:
	bra.w	c_11d74
c_11c4c:
	movea.l	-$7c30(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dd6(a6)
	movea.l	-$7c28(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	ble.w	c_11c8e
	movea.l	-$7c28(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_11d74
c_11c8e:
	movea.l	-$7c28(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	bne.w	c_11d26
	cmpi.l	#$90,-$7e2a(a6)
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_11cd4
	moveq	#2,d0
	move.l	d0,-$7e1e(a6)
	bra.w	c_11d22
c_11cd4:
	moveq	#1,d0
	move.l	d0,-$7e1e(a6)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7dd6(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_11d1a
c_11cf0:
	movea.l	-$7c1c(a6),a2
	move.l	-$7dda(a6),d0
	sub.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_11d10
	moveq	#0,d0
	move.l	d0,-$7e1e(a6)
c_11d10:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_11d1a:
	cmp.l	a3,d0
	ble.w	c_11cf0
	movea.l	(sp)+,a3
c_11d22:
	bra.w	c_11d74
c_11d26:
	movea.l	-$7c1c(a6),a2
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
	beq.w	c_11d74
	move.l	-$7e1e(a6),d1
	movea.l	-$7c1c(a6),a2
	move.l	-$7dda(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_11d70
	move.l	d1,d0
c_11d70:
	move.l	d0,-$7e1e(a6)
c_11d74:
	move.l	-$7dda(a6),d0
	sub.l	-$7dd6(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dda(a6)
	movea.l	-$7c20(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	token_ptr(a6),(a2)
	movea.l	-$7c24(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dda(a6),(a2)
	movea.l	-$7c1c(a6),a2
	move.l	-$7dda(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e1e(a6),(a2)
	movea.l	-$7c18(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7e1e(a6),(a2)
	movea.l	-$7c14(a6),a2
	move.l	-$7fca(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	-$7dd6(a6),(a2)
	addq.l	#1,-$7fca(a6)
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_11e18
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_11e20
c_11e18:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_11e20:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7c34(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_11b3c
	moveq	#1,d0
	cmp.l	-$7dda(a6),d0
	beq.w	c_11e78
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,$09,'* Formula stack incorrect',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_11e78:
	rts
c_11e7a:
	move.l	-$7fca(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e86(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_11efc
	moveq	#-1,d0
	move.l	d0,-$7e86(a6)
c_11efc:
	movea.l	-$7c14(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	c_12068
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_11f3c
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_11f3c:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_11f66
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_11f66:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_11fb4
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fe6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_11fb4:
	tst.l	-$7e86(a6)
	bne.w	c_12038
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12038:
	tst.l	-$7e86(a6)
	bge.w	c_12064
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe6(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_12064:
	bra.w	c_1229c
c_12068:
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
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,target_mode(a6)
	move.l	(sp)+,target_value(a6)
	addq.l	#4,sp
	moveq	#5,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1212a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	jsr	(c_1d246-code).l
	lea	$10(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	jsr	(c_1d31e-code).l
	lea	$10(sp),sp
c_1212a:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_12154
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12154:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1217e
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1217e:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_121a8
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_121a8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_121fc
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_121fc:
	tst.l	-$7e86(a6)
	bne.w	c_12270
	jsr	(c_20d90-code).l
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d3a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12270:
	tst.l	-$7e86(a6)
	bge.w	c_1229c
	move.l	-$7f9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$32,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1229c:
	rts
c_1229e:
	move.l	(sp)+,-$7dc6(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7dce(a6)
	move.l	(sp)+,-$7dd2(a6)
	rts

;------------------------------------------------------------------------------
; Loads an expression item into a register: (item, ..., register mask of those in use, d0 = bit 0 to a7 = bit 15).
;------------------------------------------------------------------------------
load_operand:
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
	pea	c_1229e(pc)
	bra.w	c_122f2
c_122dc:
	move.l	(sp)+,-$7d56(a6)
	move.l	(sp)+,-$7d5a(a6)
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7e2a(a6)
	rts
c_122f2:
	movea.l	-$7c20(a6),a2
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
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7d56(a6),-(sp)
	pea	c_122dc(pc)
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12366
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,$09,'*1 Target register occupied',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_12366:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_12404
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	addq.l	#1,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_123b4
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,$09,'*2 Target register occupied',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_123b4:
	tst.l	-$7dce(a6)
	bne.w	c_12404
	move.l	-$7dc6(a6),d0
	moveq	#1,d2
	move.l	-$7dca(a6),d1
	lsr.l	d2,d1
	addq.l	#4,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12404
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,$09,'*3 Target register occupied',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_12404:
	cmpi.l	#$e0,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e6,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_12466
	movea.l	-$7c20(a6),a2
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
	jmp	(c_12580-code).l
c_12466:
	cmpi.l	#$e1,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e7,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_124e8
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	jmp	(c_12580-code).l
c_124e8:
	cmpi.l	#$e2,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e8,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_125c6
	movea.l	-$7c20(a6),a2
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
c_12580:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_125a4
	move.l	-$7dc2(a6),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	jmp	(c_12726-code).l
c_125a4:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_125c6:
	cmpi.l	#$e3,-$7e2a(a6)
	bne.w	c_12678
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1264c
c_12616:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1264c:
	cmp.l	a3,d0
	ble.w	c_12616
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
	jmp	(c_12726-code).l
c_12678:
	cmpi.l	#$e4,-$7e2a(a6)
	bne.w	c_12866
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_12702
c_126cc:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_12702:
	cmp.l	a3,d0
	ble.w	c_126cc
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
c_12726:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_12748
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7dc2(a6)
	jmp	(c_12580-code).l
c_12748:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_1276c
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
c_1276c:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#3,d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_127a0
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_127a0
	clr.w	d1
c_127a0:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	jsr	$15c4(a5)			; CVI
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	tst.l	-$7dce(a6)
	bne.w	c_12864
	move.l	#$0,-(sp)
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
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	moveq	#4,d2
	cmp.w	d1,d2
	bcc.s	c_12846
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_12846:
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_12864:
	rts
c_12866:
	cmpi.l	#$e5,-$7e2a(a6)
	bne.w	c_129d4
	movea.l	-$7c20(a6),a2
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
	beq.w	c_129ac
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	#$19,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	move.l	d0,-$7e0e(a6)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_12934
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
	bra.w	c_12928
c_128f8:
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
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),d0
	addq.l	#2,d0
	move.l	d0,-$7fe2(a6)
c_12928:
	cmp.l	a3,d0
	ble.w	c_128f8
	movea.l	(sp)+,a3
	bra.w	c_1294e
c_12934:
	move.l	-$7e0e(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	add.l	code_ptr(a6),d0
	addq.l	#2,d0
	move.l	d0,code_ptr(a6)
c_1294e:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	bra.w	c_129d2
c_129ac:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_129d2:
	rts
c_129d4:
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7dce(a6),d0
	beq.w	c_12b14
	moveq	#3,d1
	moveq	#16,d2
	movea.l	-$7c18(a6),a2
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
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dce(a6),-(sp)
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-(sp)
	jsr	(c_20e24-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_12acc
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12acc:
	tst.l	-$7dce(a6)
	bne.w	c_12afe
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12afe:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_12b14:
	cmpi.l	#$f4,-$7e2a(a6)
	seq	d1
	cmpi.l	#$f5,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12d6e
	move.l	-$7dc6(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d5a(a6)
	movea.l	-$7c20(a6),a2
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
c_12b8a:
	movea.l	-$7c04(a6),a2
	move.l	-$7e2a(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	-$7e0e(a6),d0
	beq.w	c_12baa
	addq.l	#1,-$7e2a(a6)
	bra.w	c_12b8a
c_12baa:
	movea.l	-$7c14(a6),a2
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
	bra.w	c_12ccc
c_12bce:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_12bd8:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fe2(a6),d0
	cmp.l	d1,d0
	bge.w	c_12c0a
	subq.l	#1,-$7dbe(a6)
	bra.w	c_12bd8
c_12c0a:
	movea.l	-$7c00(a6),a2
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
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	movea.l	-$7c00(a6),a2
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
	jsr	(c_1f7d6-code).l
	lea	$10(sp),sp
	moveq	#2,d1
	move.l	d1,-(sp)
	move.l	-$7e0e(a6),d0
	move.l	d0,-(sp)
	jsr	(c_20d52-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	cmp.l	d1,d0
	bge.s	c_12cb8
	move.l	d1,d0
c_12cb8:
	add.l	d0,-$7d5a(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_12ccc:
	cmp.l	a3,d0
	bge.w	c_12bce
	movea.l	(sp)+,a3
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c0c(a6),a2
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
	jsr	(c_1cf76-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$73f,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	moveq	#1,d0
	move.l	d0,pending_string_free(a6)
	rts
c_12d6e:
	cmpi.l	#$ef,-$7e2a(a6)
	blt.w	c_1339e
	cmpi.l	#$f4,-$7e2a(a6)
	bge.w	c_1303a
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c0c(a6),a2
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
	cmpi.l	#$f3,-$7e2a(a6)
	bne.w	c_12e08
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_12e08:
	cmpi.l	#$f2,-$7e2a(a6)
	bne.w	c_12e34
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12e34:
	cmpi.l	#$f1,-$7e2a(a6)
	bne.w	c_12e88
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12e88:
	cmpi.l	#$f0,-$7e2a(a6)
	bne.w	c_12fd4
	move.l	-$7fa2(a6),-$7d5a(a6)
c_12e9a:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_12eb8
	addq.l	#1,-$7d5a(a6)
	bra.w	c_12e9a
c_12eb8:
	move.l	-$7f96(a6),d0
	cmp.l	-$7d5a(a6),d0
	ble.w	c_12f60
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d5a(a6)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_12fd4
c_12f60:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_12fd4:
	cmpi.l	#$ef,-$7e2a(a6)
	bne.w	c_13036
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
c_13036:
	bra.w	c_1339c
c_1303a:
	cmpi.l	#$f9,-$7e2a(a6)
	bne.w	c_130cc
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9e(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$39,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$203,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_130cc:
	move.l	-$7fa2(a6),-$7d5a(a6)
c_130d2:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_130f0
	addq.l	#1,-$7d5a(a6)
	bra.w	c_130d2
c_130f0:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_13124
	move.l	-$7fa2(a6),-$7d5a(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_13124:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	move.l	-$7d56(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dd2(a6),-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	cmpi.l	#$ff,-$7e2a(a6)
	bne.w	c_131b6
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_1d3f6-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e018-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_131b6:
	cmpi.l	#$fe,-$7e2a(a6)
	bne.w	c_13204
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_13204:
	cmpi.l	#$fd,-$7e2a(a6)
	bne.w	c_13240
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_13240:
	cmpi.l	#$fc,-$7e2a(a6)
	bne.w	c_1326c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1326c:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1329c
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d5a(a6)
c_1329c:
	cmpi.l	#$fb,-$7e2a(a6)
	bne.w	c_132f0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_132f0:
	cmpi.l	#$fa,-$7e2a(a6)
	bne.w	c_1336e
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1336e:
	move.l	-$7d56(a6),d0
	cmp.l	-$7dc6(a6),d0
	beq.w	c_1339c
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1339c:
	rts
c_1339e:
	cmpi.l	#$cb,-$7e2a(a6)
	sge	d1
	cmpi.l	#$d0,-$7e2a(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14596
	jsr	(c_16c8a-code).l
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c18(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	ble.s	c_133ec
	move.l	d1,d0
c_133ec:
	move.l	d0,-$7dce(a6)
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1439e
	moveq	#0,d0
	move.l	d0,-$7d56(a6)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	bne.w	c_137b0
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_134f8
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16c8a-code).l
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_134f8:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_13594
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dbe(a6)
	movea.l	-$7c0c(a6),a2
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
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13594:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_13720
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c0c(a6),a2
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
	beq.w	c_1363a
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_1363a:
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13666
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_13666:
	tst.l	-$7fe2(a6)
	bne.w	c_13690
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13690:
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
	beq.w	c_136d4
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1371a
c_136d4:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_1371a:
	jmp	(c_14456-code).l
c_13720:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c0c(a6),a2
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
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_137b0:
	cmpi.l	#$f3,-$7fe2(a6)
	bne.w	c_13b50
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_13872
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16c8a-code).l
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13872:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_1396a
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7dbe(a6)
	movea.l	-$7c0c(a6),a2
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
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_1396a:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_13b50
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	movea.l	-$7c0c(a6),a2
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
	beq.w	c_13a10
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_13a10:
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13a3c
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_13a3c:
	tst.l	-$7fe2(a6)
	bne.w	c_13a66
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13a66:
	cmpi.l	#$ffff8000,-$7fe2(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13ac0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_13aa0
	bpl.s	c_13a9e
	moveq	#-1,d0
	bra.s	c_13aa0
c_13a9e:
	moveq	#1,d0
c_13aa0:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13ac0:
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
	beq.w	c_13b04
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_13b4a
c_13b04:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_13b4a:
	jmp	(c_14456-code).l
c_13b50:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14020
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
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
	beq.w	c_13bb2
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_13bb2:
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13bde
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_13bde:
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_13d02
	jsr	(c_16c8a-code).l
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	bne.w	c_13c72
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13c72:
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
	beq.w	c_13cb6
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_13cfc
c_13cb6:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_13cfc:
	jmp	(c_14456-code).l
c_13d02:
	cmpi.l	#$f3,-$7e0e(a6)
	bne.w	c_13e80
	cmpi.l	#$ffff8000,-$7fe2(a6)
	slt	d1
	cmpi.l	#$7fff,-$7fe2(a6)
	sgt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_13d68
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_13d48
	bpl.s	c_13d46
	moveq	#-1,d0
	bra.s	c_13d48
c_13d46:
	moveq	#1,d0
c_13d48:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13d68:
	jsr	(c_16c8a-code).l
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	bne.w	c_13df0
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13df0:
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
	beq.w	c_13e34
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_13e7a
c_13e34:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_13e7a:
	jmp	(c_14456-code).l
c_13e80:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_13ee8
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	sub.l	-$7fe2(a6),d0
	tst.l	d0
	beq.s	c_13ec2
	bpl.s	c_13ec0
	moveq	#-1,d0
	bra.s	c_13ec2
c_13ec0:
	moveq	#1,d0
c_13ec2:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13ee8:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fc2(a6),-$7d5a(a6)
c_13f0a:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_13f38
	addq.l	#1,-$7d5a(a6)
	bra.w	c_13f0a
c_13f38:
	tst.l	-$7fe2(a6)
	bne.w	c_13f64
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_13f64:
	move.l	-$7faa(a6),d1
	cmp.l	-$7d5a(a6),d1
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
	beq.w	c_13ff4
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1401a
c_13ff4:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
c_1401a:
	jmp	(c_14456-code).l
c_14020:
	cmpi.l	#$f2,-$7e0e(a6)
	bne.w	c_140d6
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16c8a-code).l
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_140d6:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_142a0
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14154
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$d0,-$7e2a(a6)
c_14154:
	moveq	#-1,d1
	cmp.l	-$7fe2(a6),d1
	seq	d1
	cmpi.l	#$cd,-$7e2a(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_14180
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$cf,-$7e2a(a6)
c_14180:
	tst.l	-$7fe2(a6)
	bne.w	c_141ac
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	jmp	(c_14456-code).l
c_141ac:
	move.l	-$7fc2(a6),-$7d5a(a6)
c_141b2:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_141e0
	addq.l	#1,-$7d5a(a6)
	bra.w	c_141b2
c_141e0:
	move.l	-$7faa(a6),d1
	cmp.l	-$7d5a(a6),d1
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
	beq.w	c_14274
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1429a
c_14274:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_1429a:
	jmp	(c_14456-code).l
c_142a0:
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_142b8:
	move.l	-$7e0e(a6),d0
	move.l	-$7fe2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_142d6
	addq.l	#1,-$7fe2(a6)
	bra.w	c_142b8
c_142d6:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_142e6
	move.l	-$7dca(a6),-$7fe2(a6)
c_142e6:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),d0
	cmp.l	-$7fe2(a6),d0
	bne.w	c_14340
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7ed2(a6),-$7fe2(a6)
	move.l	-$7dc6(a6),-$7e0e(a6)
	bra.w	c_14352
c_14340:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
c_14352:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_14456
c_1439e:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_143b2
	moveq	#15,d0
	move.l	d0,-$7d56(a6)
	bra.w	c_143b8
c_143b2:
	moveq	#63,d0
	move.l	d0,-$7d56(a6)
c_143b8:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7d56(a6),d1
	not.l	d1
	and.l	d0,d1
	move.l	-$7d56(a6),d2
	moveq	#44,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	tst.l	-$7dce(a6)
	bge.w	c_14446
	move.l	#$4e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_14456
c_14446:
	moveq	#52,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_14456:
	cmpi.l	#$cb,-$7e2a(a6)
	sne	d1
	cmpi.l	#$ce,-$7e2a(a6)
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_144ac
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_144ac
	cmpi.l	#$cc,-$7e2a(a6)
	seq	d1
	cmpi.l	#$cf,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_144a8
	addq.l	#1,-$7e2a(a6)
	bra.w	c_144ac
c_144a8:
	subq.l	#1,-$7e2a(a6)
c_144ac:
	cmpi.l	#$cb,-$7e2a(a6)
	bne.w	c_144ca
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e080-code).l
	addq.l	#8,sp
c_144ca:
	cmpi.l	#$cc,-$7e2a(a6)
	bne.w	c_144e8
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e220-code).l
	addq.l	#8,sp
c_144e8:
	cmpi.l	#$cd,-$7e2a(a6)
	bne.w	c_14506
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e1b8-code).l
	addq.l	#8,sp
c_14506:
	cmpi.l	#$ce,-$7e2a(a6)
	bne.w	c_14524
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e018-code).l
	addq.l	#8,sp
c_14524:
	cmpi.l	#$cf,-$7e2a(a6)
	bne.w	c_14542
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e288-code).l
	addq.l	#8,sp
c_14542:
	cmpi.l	#$d0,-$7e2a(a6)
	bne.w	c_14560
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e150-code).l
	addq.l	#8,sp
c_14560:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	rts
c_14596:
	cmpi.l	#$c0,-$7e2a(a6)
	bne.w	c_145dc
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb04-code).l
	lea	$c(sp),sp
	rts
c_145dc:
	cmpi.l	#$c1,-$7e2a(a6)
	bne.w	c_14684
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1462a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	rts
c_1462a:
	move.l	-$7da6(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	c_1465c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
c_1465c:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	moveq	#15,d1
	move.l	-$7da6(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1d4ce-code).l
	lea	$10(sp),sp
	rts
c_14684:
	cmpi.l	#$c2,-$7e2a(a6)
	bne.w	c_14b6e
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14aa4
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	move.l	-$7da6(a6),d1
	and.l	d0,d1
	moveq	#19,d4
	move.l	-$7da6(a6),d0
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
	beq.w	c_14aa4
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_147f2
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_14776
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_1479c
c_14776:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1479c:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$80000000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7dce(a6)
	bne.w	c_147f0
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsl.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_147f0:
	rts
c_147f2:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_14830
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_14830:
	tst.l	-$7dce(a6)
	bne.w	c_1484e
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	moveq	#19,d0
	move.l	d0,-$7e0e(a6)
	moveq	#44,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_14860
c_1484e:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d0
	move.l	d0,-$7e0e(a6)
	moveq	#12,d0
	move.l	d0,-$7d5a(a6)
c_14860:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a82c-code).l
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
	bne.w	c_148fc
	move.l	-$7dca(a6),-$7d5a(a6)
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_16d00-code).l
	move.l	-$7d5a(a6),-$7dca(a6)
	bra.w	c_149b0
c_148fc:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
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
	bra.w	c_14988
c_1494e:
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	-$7e0e(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7e0e(a6)
c_14988:
	cmp.l	a3,d0
	ble.w	c_1494e
	movea.l	(sp)+,a3
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
c_149b0:
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	ble.w	c_14a88
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_14a0a
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$3fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_14a2c
c_14a0a:
	move.l	#$0,-(sp)
	move.l	-$7fb6(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_14a2c:
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$80000000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7dce(a6)
	bne.w	c_14a78
	move.l	#$0,-(sp)
	move.l	-$7fae(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_14a78:
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_14a88:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_14aa4:
	tst.l	-$7dce(a6)
	bne.w	c_14ac2
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	moveq	#19,d0
	move.l	d0,-$7e0e(a6)
	moveq	#44,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_14ad4
c_14ac2:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d0
	move.l	d0,-$7e0e(a6)
	moveq	#12,d0
	move.l	d0,-$7d5a(a6)
c_14ad4:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	-$7fe2(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#19,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#80,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_14b6e:
	cmpi.l	#$c3,-$7e2a(a6)
	bne.w	c_14baa
	jsr	(c_1628e-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c066-code).l
	lea	$14(sp),sp
	jsr	(c_1640c-code).l
	rts
c_14baa:
	cmpi.l	#$c4,-$7e2a(a6)
	bne.w	c_14be6
	jsr	(c_1628e-code).l
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	jsr	(c_1640c-code).l
	rts
c_14be6:
	cmpi.l	#$c5,-$7e2a(a6)
	bne.w	c_15a96
	tst.l	-$7dce(a6)
	bge.w	c_14c82
	move.l	-$7dc6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	moveq	#0,d0
	subq.w	#8,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#0,d1
	subq.w	#8,d1
	and.l	d0,d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$31,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#7,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_1640c-code).l
	rts
c_14c82:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_159c0
	jsr	(c_16c8a-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14dae
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_14d46
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	tst.l	d1
	smi	-(sp)
	bpl.s	c_14cf4
	neg.l	d1
c_14cf4:
	tst.l	d0
	bpl.s	c_14cfc
	not.w	(sp)
	neg.l	d0
c_14cfc:
	cmp.l	d1,d0
	bcc.s	c_14d02
	exg	d0,d1
c_14d02:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_14d16
	neg.l	d0
c_14d16:
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_14dae
c_14d46:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe2(a6)
	bne.w	c_14d8c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_14d8c:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jmp	(c_14e2c-code).l
c_14dae:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1575a
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	tst.l	-$7fe2(a6)
	bne.w	c_14e0c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_14e0c:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_14e2c:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_14e36
	neg.l	d0
c_14e36:
	move.l	d0,-$7dbe(a6)
	cmpi.l	#$10000,-$7dbe(a6)
	bne.w	c_14e70
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	jmp	(c_153d0-code).l
c_14e70:
	cmpi.l	#$10000,-$7dbe(a6)
	bge.w	c_1560a
	moveq	#1,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14e8c
	jmp	(c_153d0-code).l
c_14e8c:
	moveq	#2,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14eae
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14eae:
	moveq	#3,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14ed2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'1+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14ed2:
	moveq	#4,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14ef4
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14ef4:
	moveq	#5,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14f18
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'2+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14f18:
	moveq	#6,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14f3c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14f3c:
	moveq	#7,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14f60
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14f60:
	moveq	#8,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14f82
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14f82:
	moveq	#9,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14fa6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14fa6:
	moveq	#10,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14fca
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14fca:
	moveq	#12,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_14fee
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_14fee:
	moveq	#15,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15012
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'4-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15012:
	moveq	#16,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15034
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15034:
	moveq	#20,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15058
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15058:
	moveq	#24,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_1507c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'1+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_1507c:
	moveq	#25,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_150a2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'1+3+',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_150a2:
	moveq	#30,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_150c6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'4-1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_150c6:
	moveq	#31,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_150ea
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'5-',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_150ea:
	moveq	#32,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_1510c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'5'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_1510c:
	moveq	#40,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15130
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+3'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15130:
	moveq	#50,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15156
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+1'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15156:
	moveq	#64,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_15178
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'6'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15178:
	moveq	#80,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_1519c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'2+4'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_1519c:
	moveq	#100,d0
	cmp.l	-$7dbe(a6),d0
	bne.w	c_151c2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'1+3+2'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15400-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_151c2:
	cmpi.l	#$80,-$7dbe(a6)
	bne.w	c_151e6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'7'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_151e6:
	cmpi.l	#$100,-$7dbe(a6)
	bne.w	c_1520a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'8'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_1520a:
	cmpi.l	#$200,-$7dbe(a6)
	bne.w	c_15230
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'81',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15230:
	cmpi.l	#$400,-$7dbe(a6)
	bne.w	c_15256
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'82',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15256:
	cmpi.l	#$800,-$7dbe(a6)
	bne.w	c_1527c
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'83',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_1527c:
	cmpi.l	#$1000,-$7dbe(a6)
	bne.w	c_152a2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'84',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_152a2:
	cmpi.l	#$2000,-$7dbe(a6)
	bne.w	c_152c8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'85',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_152c8:
	cmpi.l	#$3574,-$7dbe(a6)
	bne.w	c_152ee
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'86',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_152ee:
	cmpi.l	#$8000,-$7dbe(a6)
	bne.w	c_15314
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'87',$d9
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(c_15470-code).l
	addq.l	#6,sp
	jmp	(c_153d0-code).l
c_15314:
	jsr	(c_159de-code).l
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_15356
	neg.l	d0
c_15356:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7fe2(a6),d0
	tst.l	d0
	bpl.s	c_15398
	neg.l	d0
c_15398:
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	jsr	(c_15a62-code).l
c_153d0:
	tst.l	-$7fe2(a6)
	bge.w	c_153f0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
c_153f0:
	rts
c_153f2:
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_15400:
	lea	$4(sp),a1
	lea	-$7c5e(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_153f2(pc)
	move.l	$6c(a5),$68(a5)
	jsr	(c_159de-code).l
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_15498-code).l
	jsr	(c_15a62-code).l
	rts
	moveq	#0,d0
	tst.l	d0
	beq.w	c_15498
c_15462:
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_15470:
	lea	$4(sp),a1
	lea	-$7c5e(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_15462(pc)
	move.l	$6c(a5),$68(a5)
	bra.w	c_15498
c_15498:
	moveq	#1,d0
	move.l	d0,-$7dbe(a6)
	moveq	#0,d0
	move.w	-$7c5a(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dbe(a6),d0
	bra.w	c_155fc
c_154b0:
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.l	-$7dbe(a6),d2
	subq.w	#1,d2
	ext.l	d2
	bmi.s	c_154ca
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_154ca
	clr.w	d1
c_154ca:
	moveq	#1,d2
	cmp.w	d1,d2
	bcc.s	c_154d2
	move.w	d2,d1
c_154d2:
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'+'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1551c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1551c:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1555e
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_1555e:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'1'
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_155a0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_155a0:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	moveq	#49,d1
	sub.l	d1,d0
	ble.w	c_155ec
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	lea	-$7c70(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c066-code).l
	lea	$14(sp),sp
	move.l	$6c(a5),$68(a5)
c_155ec:
	move.l	$6c(a5),$68(a5)
	move.l	-$7dbe(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_155fc:
	cmp.l	a3,d0
	ble.w	c_154b0
	movea.l	(sp)+,a3
	rts
	bra.w	c_1575a
c_1560a:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1e0e8-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	jsr	(c_159de-code).l
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dbe(a6),d0
	swap	d0
	ext.l	d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	jsr	(c_15a62-code).l
	tst.l	-$7fe2(a6)
	ble.w	c_15732
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	bra.w	c_15740
c_15732:
	move.l	#$2,-(sp)
	jsr	(c_1dec0-code).l
	addq.l	#4,sp
c_15740:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	rts
c_1575a:
	jsr	(c_159de-code).l
	move.l	-$7d5a(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1576a:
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
	beq.w	c_15798
	addq.l	#1,-$7fe2(a6)
	bra.w	c_1576a
c_15798:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_157a8
	move.l	-$7ed2(a6),-$7fe2(a6)
c_157a8:
	move.l	-$7d56(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7d56(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	jsr	(c_1e0e8-code).l
	addq.l	#8,sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$4,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1bb04-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_1c1dc-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
	jsr	(c_15a62-code).l
	rts
c_159c0:
	jsr	(c_1628e-code).l
	moveq	#42,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_1640c-code).l
	rts
c_159de:
	move.l	-$7fc2(a6),-$7d5a(a6)
c_159e4:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7d5a(a6),d0
	cmp.l	-$7dca(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_15a12
	addq.l	#1,-$7d5a(a6)
	bra.w	c_159e4
c_15a12:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_15a4c
	move.l	-$7dca(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_15a4c:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	rts
c_15a62:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_15a94
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_15a94:
	rts
c_15a96:
	cmpi.l	#$c6,-$7e2a(a6)
	bne.w	c_15ac0
	jsr	(c_1628e-code).l
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_1640c-code).l
	rts
c_15ac0:
	cmpi.l	#$c7,-$7e2a(a6)
	bne.w	c_15d14
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_15b04
	jsr	(c_1628e-code).l
	moveq	#36,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_1640c-code).l
	moveq	#44,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	rts
c_15b04:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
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
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	d0,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_1c3de-code).l
	lea	$c(sp),sp
	moveq	#1,d1
	move.l	-$7fe2(a6),d0
	lsr.l	d1,d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	jsr	(c_1de68-code).l
	addq.l	#4,sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7f86(a6),-(sp)
	move.l	#$8,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_15c9c
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_15c9c:
	move.l	#$8,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	-$7fe2(a6),d1
	moveq	#3,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
	move.l	#$2d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_15d14:
	cmpi.l	#$c8,-$7e2a(a6)
	bne.w	c_15e06
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_15d52
	jsr	(c_1628e-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_15d52
	moveq	#47,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_1640c-code).l
	rts
c_15d52:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	#$1fffc,d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$30,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_15e06:
	cmpi.l	#$c9,-$7e2a(a6)
	bne.w	c_160c2
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1606e
	jsr	(c_16c8a-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_15f0a
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_15eae
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_15f06
c_15eae:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_15f06:
	bra.w	c_1606e
c_15f0a:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_15f82
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_1606e
c_15f82:
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ab3c-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_15ffa
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1ab88-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_1606e
c_15ffa:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ab3c-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1606e
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ab88-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1606e:
	jsr	(c_1628e-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1608e
	moveq	#20,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1608e:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_160ba
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_160ba:
	jsr	(c_1640c-code).l
	rts
c_160c2:
	cmpi.l	#$ca,-$7e2a(a6)
	bne.w	c_16432
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1623a
	jsr	(c_16c8a-code).l
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_161c6
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1616a
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,d1
	move.l	d1,-(sp)
	move.l	-$7dbe(a6),d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
	bra.w	c_161c2
c_1616a:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_161c2:
	bra.w	c_1623a
c_161c6:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ab3c-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1623a
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1ab88-code).l
	addq.l	#4,sp
	move.l	d0,-$7e0e(a6)
	move.l	$6c(a5),$68(a5)
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_1623a:
	jsr	(c_1628e-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1625a
	moveq	#34,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1625a:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_16286
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_16286:
	jsr	(c_1640c-code).l
	rts
c_1628e:
	jsr	(c_16c8a-code).l
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_16328
	tst.l	-$7dce(a6)
	bne.w	c_162b0
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_162b6
c_162b0:
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
c_162b6:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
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
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_1640a
c_16328:
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
c_16340:
	move.l	-$7e0e(a6),d0
	move.l	-$7fe2(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1635e
	addq.l	#1,-$7fe2(a6)
	bra.w	c_16340
c_1635e:
	moveq	#7,d0
	cmp.l	-$7fe2(a6),d0
	bge.w	c_16396
	move.l	-$7dca(a6),d1
	moveq	#1,d0
	eor.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16396:
	move.l	-$7dbe(a6),-$7e0e(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e0e(a6),-$7dbe(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fe2(a6),-$7e0e(a6)
	move.l	-$7fe2(a6),d1
	moveq	#1,d0
	lsl.l	d1,d0
	move.l	d0,-$7fe2(a6)
c_1640a:
	rts
c_1640c:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1641c
	jsr	(c_16d00-code).l
c_1641c:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_16432:
	cmpi.l	#$d1,-$7e2a(a6)
	sge	d1
	cmpi.l	#$d7,-$7e2a(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_167b2
	jsr	(c_16c8a-code).l
	movea.l	-$7c20(a6),a2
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
	beq.w	c_164ee
	movea.l	-$7c20(a6),a2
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
	beq.w	c_164de
	moveq	#4,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7eca(a6),-$7e0e(a6)
	bra.w	c_164ea
c_164de:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ec6(a6),-$7e0e(a6)
c_164ea:
	bra.w	c_164fa
c_164ee:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7ec6(a6),-$7e0e(a6)
c_164fa:
	moveq	#0,d0
	move.l	d0,-$7d5a(a6)
c_16500:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d0
	btst	d0,d1
	sne	d1
	ext.w	d1
	ext.l	d1
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1652e
	addq.l	#1,-$7d5a(a6)
	bra.w	c_16500
c_1652e:
	moveq	#7,d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_1653e
	move.l	-$7dca(a6),-$7d5a(a6)
c_1653e:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fe2(a6),d0
	sub.l	d0,code_ptr(a6)
	move.l	-$7dca(a6),d0
	cmp.l	-$7d5a(a6),d0
	bne.w	c_165a0
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7ed2(a6),-$7d5a(a6)
	move.l	-$7dc6(a6),-$7d56(a6)
	bra.w	c_165b2
c_165a0:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-$7d56(a6)
c_165b2:
	move.l	-$7d56(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fe2(a6),d0
	sub.l	d0,code_ptr(a6)
	cmpi.l	#$d1,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d6,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1661c
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
c_1661c:
	cmpi.l	#$d2,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d7,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1665e
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c5d8-code).l
	lea	$14(sp),sp
c_1665e:
	cmpi.l	#$d3,-$7e2a(a6)
	bne.w	c_166cc
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d5a(a6),d0
	bne.w	c_16692
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1bb04-code).l
	lea	$c(sp),sp
	bra.w	c_166aa
c_16692:
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1bb04-code).l
	lea	$c(sp),sp
c_166aa:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c5d8-code).l
	lea	$14(sp),sp
c_166cc:
	cmpi.l	#$d4,-$7e2a(a6)
	seq	d1
	cmpi.l	#$d5,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_16762
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d5a(a6),d0
	bne.w	c_16740
	move.l	#$0,-(sp)
	move.l	-$7f66(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c706-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_16762
c_16740:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1c706-code).l
	lea	$14(sp),sp
c_16762:
	cmpi.l	#$d5,-$7e2a(a6)
	blt.w	c_16786
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1bb04-code).l
	lea	$c(sp),sp
c_16786:
	move.l	-$7fe2(a6),d0
	tst.l	d0
	beq.w	c_167b0
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_167b0:
	rts
c_167b2:
	cmpi.l	#$d8,-$7e2a(a6)
	bne.w	c_167de
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_167de:
	cmpi.l	#$db,-$7e2a(a6)
	seq	d1
	cmpi.l	#$dc,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_16958
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1687c
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	cmpi.l	#$db,-$7e2a(a6)
	bne.w	c_1685a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	bra.w	c_1687c
c_1685a:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
c_1687c:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_168ea
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$1fffc,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_1640c-code).l
c_168ea:
	tst.l	-$7dce(a6)
	bne.w	c_16956
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$1ffec,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7e2a(a6),d0
	dc.w	$90bc,$0000,$00db		; sub.l	#$db,d0
	dc.w	$d0bc,$0000,$000f		; add.l	#$f,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_1640c-code).l
c_16956:
	rts
c_16958:
	cmpi.l	#$dd,-$7e2a(a6)
	seq	d1
	cmpi.l	#$de,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_16bca
	tst.l	-$7dce(a6)
	bge.w	c_16a00
	move.l	-$7dc6(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#7,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fba(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$31,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	moveq	#7,d0
	move.l	d0,-$7fe2(a6)
	jsr	(c_1640c-code).l
	rts
c_16a00:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_16a4e
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_16a4e:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	cmpi.l	#$dd,-$7e2a(a6)
	bne.w	c_16afa
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7da6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_16ab8
	move.l	#$2,-(sp)
	jsr	(c_1dd9e-code).l
	addq.l	#4,sp
c_16ab8:
	move.l	#$6,-(sp)
	jsr	(c_1de3c-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$38,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_16bc8
c_16afa:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7da6(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_16b3a
	move.l	#$2,-(sp)
	jsr	(c_1dd9e-code).l
	addq.l	#4,sp
c_16b3a:
	move.l	-$7dce(a6),d1
	add.l	d1,d1
	moveq	#8,d0
	sub.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1de3c-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$8000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7dce(a6)
	bne.w	c_16bc8
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16bc8:
	rts
c_16bca:
	cmpi.l	#$df,-$7e2a(a6)
	bne.w	c_16bfa
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3e7,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_16bfa:
	moveq	#20,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_16e28
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$52,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_16c8a:
	move.l	-$7dd2(a6),d0
	subq.l	#2,d0
	move.l	d0,-$7dbe(a6)
c_16c94:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	cmp.l	d1,d0
	bge.w	c_16cc2
	subq.l	#1,-$7dbe(a6)
	bra.w	c_16c94
c_16cc2:
	rts
c_16cc4:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_16cce:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	addq.l	#1,d0
	cmp.l	d1,d0
	bge.w	c_16cfe
	subq.l	#1,-$7dbe(a6)
	bra.w	c_16cce
c_16cfe:
	rts
c_16d00:
	move.l	-$7fc2(a6),d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_16d0e
	rts
c_16d0e:
	tst.l	-$7dce(a6)
	bne.w	c_16d40
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16d40:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_16d70
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16d70:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_16d94:
	move.l	-$7fc2(a6),d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_16da2
	rts
c_16da2:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_16df4
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16df4:
	tst.l	-$7dce(a6)
	bne.w	c_16e26
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16e26:
	rts
c_16e28:
	moveq	#41,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_16ff8
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_16efe
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	tst.l	-$7fe2(a6)
	slt	d1
	moveq	#1,d0
	cmp.l	-$7fe2(a6),d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_16ed2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'Bad JOYSTICK number',$00
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7fda(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	bra.w	c_16efa
c_16ed2:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d46(a6),d0
	subq.l	#2,d0
	add.l	-$7fe2(a6),d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16efa:
	bra.w	c_16fe8
c_16efe:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bee4-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1dd9e-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d46(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$6,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d46(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_16fe8:
	move.l	#$127,-(sp)
	jsr	(c_1e5f8-code).l
	addq.l	#4,sp
	rts
c_16ff8:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17026
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_17026:
	moveq	#78,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17166
	move.l	-$7dc6(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	subq.l	#1,-$7dd2(a6)
	move.l	-$7dc6(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	jsr	(c_16c8a-code).l
	move.l	-$7d56(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7d56(a6),d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$53,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$113,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17166:
	moveq	#83,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	moveq	#84,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$8b,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_17232
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#83,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_171e6
	move.l	#$54,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_171e6:
	moveq	#84,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_171fe
	move.l	#$55,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_171fe:
	cmpi.l	#$8b,-$7e2a(a6)
	bne.w	c_17218
	move.l	#$56,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17218:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17232:
	moveq	#89,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#90,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#91,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#105,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#106,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#107,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	moveq	#119,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#120,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1738e
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	moveq	#89,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_172cc
	move.l	#$59,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_172cc:
	moveq	#90,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_172e4
	move.l	#$5b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_172e4:
	moveq	#91,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_172fc
	move.l	#$5c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_172fc:
	moveq	#105,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17314
	move.l	#$60,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17314:
	moveq	#106,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1732c
	move.l	#$61,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1732c:
	moveq	#107,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17344
	move.l	#$62,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17344:
	moveq	#119,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1735c
	move.l	#$6c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1735c:
	moveq	#120,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17374
	move.l	#$5a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17374:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1738e:
	moveq	#92,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#108,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#109,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#127,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_17452
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	moveq	#92,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_173f0
	move.l	#$5d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_173f0:
	moveq	#108,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17408
	move.l	#$63,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17408:
	moveq	#109,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17420
	move.l	#$64,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17420:
	moveq	#127,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17438
	move.l	#$6f,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17438:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17452:
	moveq	#93,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17500
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_17490
	moveq	#-1,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_17496
c_17490:
	moveq	#2,d0
	move.l	d0,-$7d5a(a6)
c_17496:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	tst.l	-$7d5a(a6)
	bge.w	c_174d8
	move.l	#$5f,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	bra.w	c_174e6
c_174d8:
	move.l	#$5e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_174e6:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17500:
	moveq	#94,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#95,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17564
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#94,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17552
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
c_17552:
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	rts
c_17564:
	moveq	#97,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17650
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_175d0
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4000,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_17624
c_175d0:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	moveq	#16,d1
	move.l	#$c90f,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$daa2		; add.l	#$daa2,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17624:
	move.l	#$0,-(sp)
	moveq	#1,d1
	move.l	-$7dca(a6),d0
	lsr.l	d1,d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	#$2168c236,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_17650:
	moveq	#98,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1769e
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d46(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f8e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1769e:
	moveq	#104,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_176cc
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$4ba,-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_176cc:
	moveq	#112,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#113,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#114,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#121,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_177ba
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#112,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17758
	move.l	#$65,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17758:
	moveq	#113,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17770
	move.l	#$66,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17770:
	moveq	#114,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17788
	move.l	#$67,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17788:
	moveq	#121,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_177a0
	move.l	#$6d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_177a0:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_177ba:
	cmpi.l	#$af,-$7e2a(a6)
	bne.w	c_1782a
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$88,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1782a:
	cmpi.l	#$b0,-$7e2a(a6)
	bne.w	c_1789a
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$8a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1789a:
	moveq	#115,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	moveq	#116,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#117,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	moveq	#122,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$af,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b0,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$b1,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b2,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bc,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$be,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$80,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$a9,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_17ad8
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#115,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_179a6
	move.l	#$68,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_179a6:
	moveq	#116,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_179be
	move.l	#$69,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_179be:
	moveq	#117,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_179d6
	move.l	#$6a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_179d6:
	moveq	#122,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_179ee
	move.l	#$6e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_179ee:
	cmpi.l	#$80,-$7e2a(a6)
	bne.w	c_17a08
	move.l	#$70,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a08:
	cmpi.l	#$a9,-$7e2a(a6)
	bne.w	c_17a22
	move.l	#$90,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a22:
	cmpi.l	#$af,-$7e2a(a6)
	bne.w	c_17a3c
	move.l	#$88,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a3c:
	cmpi.l	#$b0,-$7e2a(a6)
	bne.w	c_17a56
	move.l	#$8a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a56:
	cmpi.l	#$b1,-$7e2a(a6)
	bne.w	c_17a70
	move.l	#$8c,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a70:
	cmpi.l	#$b2,-$7e2a(a6)
	bne.w	c_17a8a
	move.l	#$8e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17a8a:
	cmpi.l	#$bc,-$7e2a(a6)
	bne.w	c_17aa4
	move.l	#$75,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17aa4:
	cmpi.l	#$be,-$7e2a(a6)
	bne.w	c_17abe
	move.l	#$75,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_17abe:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17ad8:
	moveq	#118,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17b84
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bge.w	c_17b3a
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	bra.w	c_17b5c
c_17b3a:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17b5c:
	move.l	#$6b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17b84:
	moveq	#123,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17c88
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$36,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$6e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	tst.l	-$7dca(a6)
	bne.w	c_17c2e
	move.l	#$1,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
c_17c2e:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$36,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	tst.l	-$7dca(a6)
	bne.w	c_17c74
	move.l	#$1,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
c_17c74:
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_17c88:
	moveq	#124,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	moveq	#125,d1
	cmp.l	-$7e2a(a6),d1
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	moveq	#126,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_17f04
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_17d88
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
	addq.l	#4,sp
	move.l	d0,-$7fe2(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#124,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17d14
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17d14:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ee2(a6),-(sp)
	move.l	-$7e2a(a6),d1
	dc.w	$92bc,$0000,$007c		; sub.l	#$7c,d1
	move.l	-$7eca(a6),d0
	tst.l	d1
	smi	-(sp)
	bpl.s	c_17d3c
	neg.l	d1
c_17d3c:
	tst.l	d0
	bpl.s	c_17d44
	not.w	(sp)
	neg.l	d0
c_17d44:
	cmp.l	d1,d0
	bcc.s	c_17d4a
	exg	d0,d1
c_17d4a:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_17d5e
	neg.l	d0
c_17d5e:
	move.l	d0,-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#125,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17d84
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_17d84:
	bra.w	c_17f02
c_17d88:
	move.l	-$7fa2(a6),-$7e0e(a6)
c_17d8e:
	move.l	-$7dc6(a6),d0
	move.l	-$7e0e(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_17dac
	addq.l	#1,-$7e0e(a6)
	bra.w	c_17d8e
c_17dac:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7e0e(a6),d0
	bge.w	c_17de0
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fa2(a6),-$7e0e(a6)
c_17de0:
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#124,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17e4e
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17e4e:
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
	bpl.s	c_17e82
	neg.l	d1
c_17e82:
	tst.l	d0
	bpl.s	c_17e8a
	not.w	(sp)
	neg.l	d0
c_17e8a:
	cmp.l	d1,d0
	bcc.s	c_17e90
	exg	d0,d1
c_17e90:
	move.w	d1,d2
	mulu.w	d0,d1
	swap	d0
	mulu.w	d2,d0
	swap	d0
	clr.w	d0
	add.l	d1,d0
	tst.b	(sp)+
	bpl.s	c_17ea4
	neg.l	d0
c_17ea4:
	move.l	d0,-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#125,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_17eca
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_17eca:
	move.l	-$7dc6(a6),d1
	move.l	#$700,d0
	and.l	d1,d0
	dc.w	$90bc,$0000,$0700		; sub.l	#$700,d0
	bne.w	c_17f02
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17f02:
	rts
c_17f04:
	cmpi.l	#$81,-$7e2a(a6)
	sge	d1
	cmpi.l	#$84,-$7e2a(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_18222
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_17f3a
	jsr	(c_16cc4-code).l
	bra.w	c_17f40
c_17f3a:
	jsr	(c_16c8a-code).l
c_17f40:
	movea.l	-$7c20(a6),a2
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
	beq.w	c_18222
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	cmpi.l	#$81,-$7e2a(a6)
	bne.w	c_17fec
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_17fec:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_1805a
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	move.l	#$402,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_1805a:
	cmpi.l	#$83,-$7e2a(a6)
	bne.w	c_180b6
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_180b6:
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_180f0
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
c_180f0:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_18106
	jsr	(c_16cc4-code).l
	bra.w	c_1810c
c_18106:
	jsr	(c_16c8a-code).l
c_1810c:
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
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_181f6
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_181f6:
	move.l	#$11a,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18222:
	cmpi.l	#$81,-$7e2a(a6)
	seq	d0
	cmpi.l	#$83,-$7e2a(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$84,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1854a
	move.l	-$7fc2(a6),-$7d5a(a6)
c_18258:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d5a(a6),d1
	cmp.l	-$7dca(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d5a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_18298
	addq.l	#1,-$7d5a(a6)
	bra.w	c_18258
c_18298:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_182d2
	move.l	-$7dca(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_182d2:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	jsr	(c_16c8a-code).l
	move.l	-$7d56(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7d56(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	cmpi.l	#$81,-$7e2a(a6)
	bne.w	c_183f2
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1dec0-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
c_183f2:
	cmpi.l	#$83,-$7e2a(a6)
	bne.w	c_18458
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_18458:
	cmpi.l	#$84,-$7e2a(a6)
	bne.w	c_18516
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_18516:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_18548
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_18548:
	rts
c_1854a:
	cmpi.l	#$82,-$7e2a(a6)
	bne.w	c_187a6
	move.l	-$7fc2(a6),-$7d5a(a6)
c_1855c:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	-$7d5a(a6),d1
	cmp.l	-$7dca(a6),d1
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	cmp.l	-$7d5a(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1859c
	addq.l	#1,-$7d5a(a6)
	bra.w	c_1855c
c_1859c:
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_185d6
	move.l	-$7dca(a6),d1
	moveq	#2,d0
	eor.l	d1,d0
	move.l	d0,-$7d5a(a6)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_185d6:
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	jsr	(c_16c8a-code).l
	move.l	-$7d56(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16cc4-code).l
	move.l	-$7d56(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$8,-(sp)
	jsr	(c_1dec0-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c2c4-code).l
	lea	$c(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd72-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	eor.l	d1,d0
	tst.l	d0
	beq.w	c_187a4
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_187a4:
	rts
c_187a6:
	cmpi.l	#$85,-$7e2a(a6)
	bne.w	c_1887e
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7d5a(a6)
	tst.l	-$7d5a(a6)
	bne.w	c_187d8
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_187de
c_187d8:
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
c_187de:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	tst.l	-$7d5a(a6)
	bne.w	c_18832
	move.l	#$28,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_18832:
	moveq	#1,d0
	cmp.l	-$7d5a(a6),d0
	bne.w	c_1884a
	move.l	#$27,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_1884a:
	moveq	#1,d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_18862
	move.l	#$26,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_18862:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1887e:
	cmpi.l	#$86,-$7e2a(a6)
	bne.w	c_188ee
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$71,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_188ee:
	cmpi.l	#$87,-$7e2a(a6)
	bne.w	c_18a3c
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7fe2(a6)
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	tst.l	-$7fe2(a6)
	slt	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	tst.l	-$7fe2(a6)
	bge.w	c_189dc
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f7a(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_189dc:
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d0
	move.l	#$403,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$72,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$403,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18a3c:
	cmpi.l	#$88,-$7e2a(a6)
	bne.w	c_18afe
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#12,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$73,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18afe:
	cmpi.l	#$89,-$7e2a(a6)
	bne.w	c_18bce
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$4,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16cc4-code).l
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#16,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#31,d1
	not.l	d1
	and.l	d0,d1
	moveq	#28,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$73,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#31,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18bce:
	cmpi.l	#$8a,-$7e2a(a6)
	bne.w	c_18e7c
	movea.l	-$7c20(a6),a2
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
	bne.w	c_18ca6
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	a2,-(sp)
	movea.l	-$7c20(a6),a2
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
	movea.l	-$7c20(a6),a2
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
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_18ca6:
	cmpi.l	#$f9,-$7fe2(a6)
	bne.w	c_18d84
	move.l	-$7dc6(a6),d1
	move.l	#$500,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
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
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7e0e(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_18d12
	addq.l	#4,-$7fe2(a6)
	bra.w	c_18d2a
c_18d12:
	move.l	-$7e0e(a6),d0
	moveq	#7,d1
	and.l	d0,d1
	move.l	-$7f22(a6),d0
	or.l	d1,d0
	move.l	d0,-$7e0e(a6)
	moveq	#4,d0
	move.l	d0,-$7fe2(a6)
c_18d2a:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	#$500,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18d84:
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
	move.l	d0,-$7d5a(a6)
	move.l	-$7dc6(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#3,d0
	lsl.l	d2,d0
	and.l	d1,d0
	move.l	d0,-$7d56(a6)
	move.l	-$7d56(a6),-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	-$7d56(a6),-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18e7c:
	cmpi.l	#$8c,-$7e2a(a6)
	bne.w	c_191c4
	movea.l	-$7c20(a6),a2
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
	beq.w	c_18f70
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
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
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_18f70:
	cmpi.l	#$81,-$7fe2(a6)
	seq	d1
	cmpi.l	#$82,-$7fe2(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1908e
	jsr	(c_16c8a-code).l
	movea.l	-$7c20(a6),a2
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
	beq.w	c_1908e
	subq.l	#1,-$7dd2(a6)
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(c_1ac18-code).l
	addq.l	#4,sp
	move.l	(sp)+,-$7e0e(a6)
	move.l	(sp)+,-$7fe2(a6)
	addq.l	#4,sp
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	jsr	(c_16cc4-code).l
	move.l	-$7dc6(a6),d0
	moveq	#1,d1
	not.l	d1
	and.l	d0,d1
	move.l	#$400,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	#$401,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1908e:
	move.l	-$7dc6(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	#$103,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_19142
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$4,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_1918a
c_19142:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
c_1918a:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	#$103,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_191c4:
	cmpi.l	#$8d,-$7e2a(a6)
	seq	d1
	cmpi.l	#$8e,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_19456
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_192b8
	jsr	(c_159de-code).l
	jsr	(c_16c8a-code).l
	move.l	-$7d56(a6),-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7d56(a6),d1
	move.l	-$7d5a(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1ca24-code).l
	lea	$14(sp),sp
	cmpi.l	#$8d,-$7e2a(a6)
	bne.w	c_19282
	move.l	#$2,-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	bra.w	c_19290
c_19282:
	move.l	#$2,-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
c_19290:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_15a62-code).l
c_192b8:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_19454
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_192d6
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_192dc
c_192d6:
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
c_192dc:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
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
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	tst.l	-$7dce(a6)
	bge.w	c_19378
	move.l	#$4e,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7e0e(a6)
c_19378:
	tst.l	-$7dce(a6)
	bne.w	c_19394
	move.l	#$34,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#6,d0
	move.l	d0,-$7e0e(a6)
c_19394:
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bne.w	c_193b2
	move.l	#$33,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	moveq	#4,d0
	move.l	d0,-$7e0e(a6)
c_193b2:
	move.l	-$7fe2(a6),-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	cmpi.l	#$8d,-$7e2a(a6)
	bne.w	c_19406
	moveq	#2,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_193ea
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	bra.w	c_19402
c_193ea:
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_16d94-code).l
c_19402:
	bra.w	c_1943e
c_19406:
	moveq	#2,d0
	cmp.l	-$7dca(a6),d0
	bne.w	c_19426
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1df18-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	bra.w	c_1943e
c_19426:
	move.l	-$7e0e(a6),-(sp)
	jsr	(c_1deec-code).l
	addq.l	#4,sp
	moveq	#2,d0
	move.l	d0,-$7dca(a6)
	jsr	(c_16d94-code).l
c_1943e:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19454:
	rts
c_19456:
	cmpi.l	#$8f,-$7e2a(a6)
	bne.w	c_19760
	movea.l	-$7c20(a6),a2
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
	bpl.s	c_1948c
	neg.l	d0
c_1948c:
	subq.l	#2,d0
	bge.w	c_1968c
	move.l	-$7dc6(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	tst.l	-$7dca(a6)
	bne.w	c_194ba
	moveq	#1,d0
	move.l	d0,-$7d5a(a6)
	bra.w	c_194c0
c_194ba:
	moveq	#0,d0
	move.l	d0,-$7d5a(a6)
c_194c0:
	move.l	#$a000,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$28,-(sp)
	move.l	-$7f1a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f62(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$f1ff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$41f8,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$10,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	#$c,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f82(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1ddca-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fa2(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7f22(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$4,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	move.l	-$7dc6(a6),d1
	move.l	#$707,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1968c:
	movea.l	-$7c0c(a6),a2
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
	move.l	-$7fa2(a6),-$7d5a(a6)
c_196c6:
	move.l	-$7dc6(a6),d0
	move.l	-$7d5a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_196e4
	addq.l	#1,-$7d5a(a6)
	bra.w	c_196c6
c_196e4:
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d5a(a6),d0
	bge.w	c_19726
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_jsr-code).l
	addq.l	#8,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_1975e
c_19726:
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1975e:
	rts
c_19760:
	cmpi.l	#$90,-$7e2a(a6)
	bne.w	c_19af6
	movea.l	-$7c20(a6),a2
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
	moveq	#20,d0
	cmp.l	-$7e2a(a6),d0
	bge.w	c_197b6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,$09,'* Bad extended token'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_197b6:
	moveq	#5,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_1982c
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$6,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d46(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	move.l	d0,-(sp)
	move.l	-$7f0e(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1982c:
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_19840
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_19846
c_19840:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_19846:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	tst.l	-$7e2a(a6)
	bne.w	c_198a0
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0096		; add.l	#$96,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_198a0:
	moveq	#1,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_198be
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0098		; add.l	#$98,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_198be:
	moveq	#2,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_198dc
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009a		; add.l	#$9a,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_198dc:
	moveq	#3,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_198fa
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009c		; add.l	#$9c,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_198fa:
	moveq	#4,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19918
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19918:
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19936
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$009e		; add.l	#$9e,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19936:
	moveq	#7,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19954
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a0		; add.l	#$a0,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19954:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19972
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a2		; add.l	#$a2,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19972:
	moveq	#9,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19990
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a4		; add.l	#$a4,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19990:
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_199ae
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a6		; add.l	#$a6,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_199ae:
	moveq	#11,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_199cc
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00a8		; add.l	#$a8,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_199cc:
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_199ea
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00aa		; add.l	#$aa,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_199ea:
	moveq	#13,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a08
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ac		; add.l	#$ac,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a08:
	moveq	#14,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a26
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ae		; add.l	#$ae,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a26:
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a44
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b0		; add.l	#$b0,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a44:
	moveq	#16,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a62
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b2		; add.l	#$b2,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a62:
	moveq	#17,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a80
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b4		; add.l	#$b4,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a80:
	moveq	#18,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19a9e
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b6		; add.l	#$b6,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19a9e:
	moveq	#19,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19abc
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00b8		; add.l	#$b8,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19abc:
	moveq	#20,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_19ada
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$00ba		; add.l	#$ba,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19ada:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19af6:
	cmpi.l	#$a0,-$7e2a(a6)
	bne.w	c_19b96
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	jsr	(c_16c8a-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dc6(a6),d0
	moveq	#3,d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$1,-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$74,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19b96:
	cmpi.l	#$b8,-$7e2a(a6)
	bne.w	c_19bce
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_19bce
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_19bce:
	cmpi.l	#$a5,-$7e2a(a6)
	seq	d0
	cmpi.l	#$a6,-$7e2a(a6)
	seq	d1
	or.w	d0,d1
	ext.w	d1
	ext.l	d1
	cmpi.l	#$a8,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$aa,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$b8,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	cmpi.l	#$bb,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$bf,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_19d8e
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_19c52
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_19c58
c_19c52:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_19c58:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	cmpi.l	#$a5,-$7e2a(a6)
	bne.w	c_19cb6
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0078		; add.l	#$78,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19cb6:
	cmpi.l	#$a6,-$7e2a(a6)
	bne.w	c_19cd6
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007a		; add.l	#$7a,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19cd6:
	cmpi.l	#$a8,-$7e2a(a6)
	bne.w	c_19cf6
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007e		; add.l	#$7e,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19cf6:
	cmpi.l	#$aa,-$7e2a(a6)
	bne.w	c_19d16
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0082		; add.l	#$82,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19d16:
	cmpi.l	#$b8,-$7e2a(a6)
	bne.w	c_19d32
	moveq	#44,d0
	sub.l	-$7dce(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19d32:
	cmpi.l	#$bb,-$7e2a(a6)
	bne.w	c_19d52
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0084		; add.l	#$84,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19d52:
	cmpi.l	#$bf,-$7e2a(a6)
	bne.w	c_19d72
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$0086		; add.l	#$86,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_19d72:
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19d8e:
	cmpi.l	#$a7,-$7e2a(a6)
	bne.w	c_19e58
	move.l	-$7dce(a6),d0
	tst.l	d0
	beq.w	c_19dae
	moveq	#15,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_19db4
c_19dae:
	moveq	#63,d0
	move.l	d0,-$7fe2(a6)
c_19db4:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16c8a-code).l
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
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dce(a6),d0
	dc.w	$d0bc,$0000,$007c		; add.l	#$7c,d0
	move.l	d0,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19e58:
	cmpi.l	#$ab,-$7e2a(a6)
	bne.w	c_19e86
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_19e86:
	cmpi.l	#$ac,-$7e2a(a6)
	bne.w	c_19eb4
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_19eb4:
	cmpi.l	#$ad,-$7e2a(a6)
	bne.w	c_19ee2
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	rts
c_19ee2:
	cmpi.l	#$ae,-$7e2a(a6)
	bne.w	c_19f20
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	rts
c_19f20:
	cmpi.l	#$b3,-$7e2a(a6)
	bne.w	c_19f90
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$89,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#19,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_19f90:
	cmpi.l	#$b4,-$7e2a(a6)
	bne.w	c_1a000
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$8b,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1a000:
	cmpi.l	#$b5,-$7e2a(a6)
	bne.w	c_1a070
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$8d,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1a070:
	cmpi.l	#$b6,-$7e2a(a6)
	bne.w	c_1a0e0
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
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
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$8f,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
	rts
c_1a0e0:
	cmpi.l	#$b7,-$7e2a(a6)
	bne.w	c_1a198
	jsr	(c_159de-code).l
	move.l	-$7d56(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	jsr	(c_16c8a-code).l
	move.l	-$7d56(a6),d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d5a(a6),-(sp)
	jsr	(c_1d3f6-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	jsr	(c_1e018-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
	jsr	(c_15a62-code).l
	rts
c_1a198:
	cmpi.l	#$b9,-$7e2a(a6)
	bne.w	c_1a27a
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dce(a6),-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	moveq	#1,d0
	cmp.l	-$7dce(a6),d0
	bge.w	c_1a20a
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bb6e-code).l
	lea	$c(sp),sp
c_1a20a:
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_1a248
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1a244
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$7fff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
c_1a244:
	bra.w	c_1a278
c_1a248:
	moveq	#2,d0
	cmp.l	-$7dce(a6),d0
	ble.w	c_1a278
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),d0
	addq.l	#1,d0
	move.l	d0,-(sp)
	move.l	#$fffffffe,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
c_1a278:
	rts
c_1a27a:
	cmpi.l	#$ba,-$7e2a(a6)
	bne.w	c_1a492
	movea.l	-$7c18(a6),a2
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),-$7e0e(a6)
	moveq	#1,d0
	cmp.l	-$7e0e(a6),d0
	bge.w	c_1a34e
	move.l	-$7dc6(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$4,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1dd46-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	bra.w	c_1a490
c_1a34e:
	move.l	-$7e0e(a6),d0
	tst.l	d0
	beq.w	c_1a362
	moveq	#3,d0
	move.l	d0,-$7fe2(a6)
	bra.w	c_1a368
c_1a362:
	moveq	#19,d0
	move.l	d0,-$7fe2(a6)
c_1a368:
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	not.l	d0
	and.l	d1,d0
	move.l	d0,-(sp)
	move.l	#$0,-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$8,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$1,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_1a424
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_tst-code).l
	lea	$c(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de94-code).l
	addq.l	#4,sp
	bra.w	c_1a454
c_1a424:
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c484-code).l
	lea	$14(sp),sp
	move.l	#$2,-(sp)
	jsr	(c_1de10-code).l
	addq.l	#4,sp
c_1a454:
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$ffffffff,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	jsr	(c_16d00-code).l
	move.l	-$7dc6(a6),d1
	move.l	-$7fe2(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
c_1a490:
	rts
c_1a492:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'* Uncompiled formula: $',$16
	jsr	$13e0(a5)
	move.l	-$7e2a(a6),d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	jsr	$1528(a5)			; HEX$
	moveq	#2,d2
	cmp.w	d1,d2
	bcc.s	c_1a4d0
	sub.w	d1,d2
	ext.l	d2
	sub.l	d2,d0
	add.w	d2,d1
c_1a4d0:
	jsr	$13e8(a5)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
	rts
	bra.w	c_1a510
c_1a4ec:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a4f6:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a4ec(pc)
c_1a510:
	movea.l	-$7c20(a6),a2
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
	bra.w	c_1a57e
c_1a55a:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a564:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a55a(pc)
c_1a57e:
	bra.w	c_1a590
c_1a582:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,token_ptr(a6)
	move.l	(sp)+,-$7dc2(a6)
	rts
c_1a590:
	move.l	-$7dc2(a6),-(sp)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	token_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1a582(pc)
	cmpi.l	#$e0,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e6,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a612
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7dc2(a6)
c_1a612:
	cmpi.l	#$e1,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e7,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a676
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	ext.l	d0
	move.l	d0,-$7dc2(a6)
c_1a676:
	cmpi.l	#$e2,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e8,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a6f4
	move.l	token_ptr(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a6d6
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-$7dc2(a6)
	bra.w	c_1a6f4
c_1a6d6:
	move.l	token_ptr(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_1a6f4:
	cmpi.l	#$e3,-$7e2a(a6)
	bne.w	c_1a784
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	token_ptr(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_1a762
c_1a72c:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_1a762:
	cmp.l	a3,d0
	ble.w	c_1a72c
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	jsr	$1398(a5)			; single to long
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
c_1a784:
	cmpi.l	#$e4,-$7e2a(a6)
	bne.w	c_1a818
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	token_ptr(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_1a7f6
c_1a7c0:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_1a7f6:
	cmp.l	a3,d0
	ble.w	c_1a7c0
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7dc2(a6)
	move.l	$6c(a5),$68(a5)
c_1a818:
	move.l	-$7dc2(a6),d0
	rts
	bra.w	c_1a846
c_1a822:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1a82c:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1a822(pc)
c_1a846:
	bra.w	c_1a85e
c_1a84a:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,token_ptr(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	rts
c_1a85e:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	move.l	(a0)+,-(sp)
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	token_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1a84a(pc)
	cmpi.l	#$e0,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e6,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$e9,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ec,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a8f2
	move.l	token_ptr(a6),d0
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
c_1a8f2:
	cmpi.l	#$e1,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e7,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$ea,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ed,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a962
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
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
c_1a962:
	cmpi.l	#$e2,-$7e2a(a6)
	seq	d1
	cmpi.l	#$e8,-$7e2a(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	cmpi.l	#$eb,-$7e2a(a6)
	seq	d1
	ext.w	d1
	ext.l	d1
	or.l	d0,d1
	cmpi.l	#$ee,-$7e2a(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	or.l	d1,d0
	tst.l	d0
	beq.w	c_1a9f8
	move.l	token_ptr(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1a9ce
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	move.l	(a0),d0
	jsr	$13a0(a5)			; long to single
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	bra.w	c_1a9f8
c_1a9ce:
	move.l	token_ptr(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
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
c_1a9f8:
	cmpi.l	#$e3,-$7e2a(a6)
	bne.w	c_1aa8c
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	token_ptr(a6),d0
	addq.l	#6,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_1aa66
c_1aa30:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_1aa66:
	cmp.l	a3,d0
	ble.w	c_1aa30
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15b4(a5)
	moveq	#0,d4
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
c_1aa8c:
	cmpi.l	#$e4,-$7e2a(a6)
	bne.w	c_1ab22
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
	move.l	token_ptr(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7dd2(a6),d0
	bra.w	c_1aafe
c_1aac8:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7dd2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7dd2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7dd2(a6)
c_1aafe:
	cmp.l	a3,d0
	ble.w	c_1aac8
	movea.l	(sp)+,a3
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15ac(a5)
	lea	-$7ff6(a6),a2
	move.w	d1,(a2)+
	move.l	d0,(a2)+
	move.l	d4,(a2)+
	move.l	$6c(a5),$68(a5)
c_1ab22:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	rts
	bra.w	c_1ab56
c_1ab32:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ab3c:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ab32(pc)
c_1ab56:
	movea.l	-$7c20(a6),a2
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
	bra.w	c_1aba2
c_1ab7e:
	move.l	(sp)+,-$7dd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1ab88:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ab7e(pc)
c_1aba2:
	bra.w	c_1abac
c_1aba6:
	move.l	(sp)+,token_ptr(a6)
	rts
c_1abac:
	movea.l	-$7c20(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	lea	token_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1aba6(pc)
	movea.l	-$7c0c(a6),a2
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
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
c_1abfa:
	move.l	(sp)+,-$7dc6(a6)
	lea	$1c(sp),a1
	lea	target_value(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	target_mode(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7dd2(a6)
	rts
c_1ac18:
	lea	$4(sp),a1
	lea	-$7dd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	target_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	target_value(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7dc6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1abfa(pc)
	bra.w	c_1ac5e
c_1ac44:
	move.l	(sp)+,-$7d56(a6)
	move.l	(sp)+,-$7dca(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7db6(a6)
	move.l	(sp)+,-$7e1e(a6)
	move.l	(sp)+,-$7e0e(a6)
	rts
c_1ac5e:
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7e1e(a6),-(sp)
	move.l	-$7db6(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7d56(a6),-(sp)
	pea	c_1ac44(pc)
	movea.l	-$7c20(a6),a2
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
	add.l	var_table(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e1e(a6)
	move.l	-$7e0e(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7db6(a6)
	movea.l	-$7c0c(a6),a2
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
	bne.w	c_1ad08
	moveq	#-1,d0
	move.l	d0,-$7e1e(a6)
c_1ad08:
	tst.l	-$7db6(a6)
	bne.w	c_1ad20
	move.l	-$7f0a(a6),target_mode(a6)
	move.l	-$7e0e(a6),target_value(a6)
	bra.w	c_1b3f6
c_1ad20:
	moveq	#1,d0
	cmp.l	-$7db6(a6),d0
	bne.w	c_1af48
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a4f6-code).l
	addq.l	#4,sp
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	c_1af48
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	jsr	(c_1a564-code).l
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
	beq.w	c_1ad8a
	move.l	-$7dc2(a6),d0
	move.l	d0,d1
	add.l	d0,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_1ad8a:
	tst.l	-$7e1e(a6)
	bne.w	c_1ada2
	move.l	-$7dc2(a6),d0
	move.l	d0,d1
	lsl.l	#2,d0
	add.l	d1,d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_1ada2:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1adb8
	moveq	#2,d1
	move.l	-$7dc2(a6),d0
	lsl.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_1adb8:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1adcc
	move.l	-$7dc2(a6),d0
	add.l	d0,d0
	move.l	d0,-$7dc2(a6)
c_1adcc:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1adee
	move.l	-$7dc2(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#3,d1
	move.l	-$7dc2(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7dc2(a6)
c_1adee:
	moveq	#8,d0
	move.l	d0,-$7dca(a6)
c_1adf4:
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1ae12
	addq.l	#1,-$7dca(a6)
	bra.w	c_1adf4
c_1ae12:
	moveq	#15,d0
	cmp.l	-$7dca(a6),d0
	bge.w	c_1ae42
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*1 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1ae42:
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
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
	beq.w	c_1aeb2
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7dc2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,target_mode(a6)
	bra.w	c_1aec8
c_1aeb2:
	move.l	-$7dca(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f22(a6),d0
	move.l	d0,target_mode(a6)
	move.l	-$7dc2(a6),target_value(a6)
c_1aec8:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1af46
	moveq	#0,d0
	move.l	d0,target_value(a6)
c_1aed8:
	move.l	-$7dc6(a6),d0
	move.l	target_value(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1aef6
	addq.l	#1,target_value(a6)
	bra.w	c_1aed8
c_1aef6:
	moveq	#7,d0
	cmp.l	target_value(a6),d0
	bge.w	c_1af26
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*2 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1af26:
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1af46:
	rts
c_1af48:
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
c_1af4e:
	move.l	-$7dc6(a6),d0
	move.l	-$7dca(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1af6c
	addq.l	#1,-$7dca(a6)
	bra.w	c_1af4e
c_1af6c:
	moveq	#7,d0
	cmp.l	-$7dca(a6),d0
	bge.w	c_1af86
	moveq	#1,d0
	move.l	d0,-$7d56(a6)
	moveq	#0,d0
	move.l	d0,-$7dca(a6)
	bra.w	c_1af8c
c_1af86:
	moveq	#0,d0
	move.l	d0,-$7d56(a6)
c_1af8c:
	moveq	#1,d0
	cmp.l	-$7db6(a6),d0
	bne.w	c_1afaa
	move.l	#$400,d1
	move.l	-$7d56(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d56(a6)
	bra.w	c_1afba
c_1afaa:
	move.l	#$600,d1
	move.l	-$7d56(a6),d0
	or.l	d1,d0
	move.l	d0,-$7d56(a6)
c_1afba:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b8c8-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7e0e(a6),-(sp)
	move.l	-$7f0a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	moveq	#1,d0
	cmp.l	-$7db6(a6),d0
	bge.w	c_1b01a
	move.l	#$0,-(sp)
	move.l	-$7f9e(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1b01a:
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7db6(a6),d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1b0d8
c_1b032:
	move.l	-$7dd2(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7dbe(a6)
c_1b03c:
	movea.l	-$7c24(a6),a2
	move.l	-$7dbe(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	movea.l	-$7c24(a6),a2
	move.l	-$7dd2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	add.l	-$7fe2(a6),d0
	cmp.l	d1,d0
	bge.w	c_1b06e
	subq.l	#1,-$7dbe(a6)
	bra.w	c_1b03c
c_1b06e:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d2
	move.l	-$7dca(a6),d3
	moveq	#1,d0
	lsl.l	d3,d0
	not.l	d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$2,-(sp)
	move.l	-$7dbe(a6),-(sp)
	jsr	(load_operand-code).l
	lea	$10(sp),sp
	move.l	-$7db6(a6),d0
	subq.l	#1,d0
	cmp.l	-$7fe2(a6),d0
	ble.w	c_1b0ce
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1b0ce:
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1b0d8:
	cmp.l	a3,d0
	ble.w	c_1b032
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7db6(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1b13c
c_1b0f8:
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f3e(a6),-(sp)
	jsr	(c_1c340-code).l
	lea	$c(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1b13c:
	cmp.l	a3,d0
	ble.w	c_1b0f8
	movea.l	(sp)+,a3
	moveq	#4,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_1b170
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b170:
	moveq	#2,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_1b19c
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b19c:
	moveq	#3,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_1b1c8
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b1c8:
	tst.l	-$7e1e(a6)
	bne.w	c_1b1f2
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b1f2:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	ble.w	c_1b21e
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b21e:
	moveq	#5,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_1b33c
	moveq	#0,d0
	move.l	d0,target_value(a6)
c_1b22e:
	move.l	-$7dc6(a6),d0
	move.l	-$7d56(a6),d1
	or.l	d0,d1
	move.l	-$7dca(a6),d2
	moveq	#1,d0
	lsl.l	d2,d0
	or.l	d1,d0
	move.l	target_value(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b25c
	addq.l	#1,target_value(a6)
	bra.w	c_1b22e
c_1b25c:
	moveq	#7,d0
	cmp.l	target_value(a6),d0
	bge.w	c_1b2d6
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bbe0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bd62-code).l
	lea	$14(sp),sp
	move.l	-$7dca(a6),target_value(a6)
	bra.w	c_1b33c
c_1b2d6:
	move.l	#$0,-(sp)
	move.l	target_value(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	#$3,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1bbe0-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7dca(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
c_1b33c:
	move.l	-$7dc6(a6),d0
	move.l	-$7f9a(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b3dc
	move.l	-$7fa2(a6),target_mode(a6)
c_1b358:
	move.l	-$7dc6(a6),d0
	move.l	target_mode(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b376
	addq.l	#1,target_mode(a6)
	bra.w	c_1b358
c_1b376:
	moveq	#10,d0
	cmp.l	target_mode(a6),d0
	bge.w	c_1b3a6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*3 Formula too complex'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1b3a6:
	move.l	#$0,-(sp)
	move.l	target_mode(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7f9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	target_mode(a6),d0
	sub.l	-$7fa2(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,target_mode(a6)
	bra.w	c_1b3e2
c_1b3dc:
	move.l	-$7f7a(a6),target_mode(a6)
c_1b3e2:
	move.l	-$7dc6(a6),d1
	move.l	-$7d56(a6),d0
	and.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_1b9e2-code).l
	addq.l	#4,sp
c_1b3f6:
	rts
	bra.w	c_1b420
c_1b3fc:
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1b406:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b3fc(pc)
c_1b420:
	bra.w	c_1b43e
c_1b424:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7fe2(a6)
	lea	-$7c6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,-$7e9e(a6)
	rts
c_1b43e:
	move.l	-$7fe2(a6),d0
	add.l	var_table(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	name_area(a6),d0
	lea	-$7e9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	moveq	#0,d1
	lea	-$7c70(a6),a2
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
	pea	c_1b424(pc)
	move.l	$6c(a5),$68(a5)
	moveq	#8,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b4da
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
	bmi.s	c_1b4ce
	add.l	d2,d0
	sub.w	d2,d1
	bcc.s	c_1b4ce
	clr.w	d1
c_1b4ce:
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	add_relocation
c_1b4da:
	move.l	-$7fe2(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_1b4f4
	subq.l	#1,-$7fe2(a6)
	bra.w	c_1b4da
c_1b4f4:
	move.l	-$7fe2(a6),d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7e9e(a6),d0
	subq.l	#2,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_1b544
c_1b50e:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe2(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_1b544:
	cmp.l	a3,d0
	ble.w	c_1b50e
	movea.l	(sp)+,a3
	cmpi.l	#$ff,-$7e86(a6)
	bne.w	c_1b57c
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'$'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b57c:
	tst.l	-$7e86(a6)
	bne.w	c_1b5a8
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'#'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b5a8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b5d6
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'!'
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b5d6:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b606
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%L',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b606:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b636
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%W',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b636:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b666
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%B',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b666:
	moveq	#5,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b696
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'%F',$c9
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b696:
	move.l	-$7e9e(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_1b702
	lea	-$7c70(a6),a1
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
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b702:
	moveq	#6,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b734
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	5,'PROC '
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b734:
	moveq	#7,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1b762
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'-'
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b762:
	moveq	#2,d1
	moveq	#1,d0
	lea	-$7c70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$cb
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_1b7b0
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	3,'FN '
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_1b7f6
c_1b7b0:
	moveq	#6,d1
	cmp.l	-$7e86(a6),d1
	sgt	d1
	cmpi.l	#$ff,-$7e86(a6)
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1b7f6
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'DIM ',$ef
	move.w	d1,d3
	move.l	d0,d2
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b7f6:
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)

add_relocation:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1b8c0
	tst.l	-$7e4a(a6)
	bne.w	c_1b842
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	jsr	$15b8(a5)			; MKIL$
	lea	-$7c6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	code_ptr(a6),-$7e4a(a6)
	bra.w	c_1b8c0
c_1b842:
	moveq	#1,d1
	move.l	code_ptr(a6),d0
	sub.l	-$7e4a(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7da2(a6)
	move.l	code_ptr(a6),-$7e4a(a6)
c_1b858:
	cmpi.l	#$ff,-$7da2(a6)
	ble.w	c_1b894
	lea	-$7c6a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	subi.l	#$ff,-$7da2(a6)
	bra.w	c_1b858
c_1b894:
	lea	-$7c6a(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7da2(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c6a(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
c_1b8c0:
	rts
c_1b8c2:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1b8c8:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b8c2(pc)
	bra.w	c_1b8e6
c_1b8dc:
	move.l	(sp)+,-$7fd2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1b8e6:
	move.l	-$7d9e(a6),d1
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
	pea	c_1b8dc(pc)
	tst.l	-$7d9e(a6)
	bne.w	c_1b910
	rts
c_1b910:
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1b932
	moveq	#8,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	moveq	#8,d0
	move.l	d0,-$7fd2(a6)
c_1b932:
	move.l	-$7fe6(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1b950
	moveq	#4,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#4,-$7fd2(a6)
c_1b950:
	move.l	-$7fe6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1b96e
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#2,-$7fd2(a6)
c_1b96e:
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1b98c
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#1,-$7fd2(a6)
c_1b98c:
	moveq	#1,d0
	cmp.l	-$7fe6(a6),d0
	bne.w	c_1b9ba
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fd2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_1b9ba:
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
	rts
c_1b9dc:
	move.l	(sp)+,-$7d9e(a6)
	rts
c_1b9e2:
	lea	$4(sp),a1
	lea	-$7d9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1b9dc(pc)
	bra.w	c_1ba00
c_1b9f6:
	move.l	(sp)+,-$7fd2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1ba00:
	move.l	-$7d9e(a6),d1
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
	pea	c_1b9f6(pc)
	tst.l	-$7d9e(a6)
	bne.w	c_1ba2a
	rts
c_1ba2a:
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1ba4c
	moveq	#8,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	moveq	#8,d0
	move.l	d0,-$7fd2(a6)
c_1ba4c:
	move.l	-$7fe6(a6),d1
	moveq	#15,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1ba6a
	moveq	#4,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#4,-$7fd2(a6)
c_1ba6a:
	move.l	-$7fe6(a6),d1
	moveq	#3,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1ba88
	moveq	#2,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#2,-$7fd2(a6)
c_1ba88:
	move.l	-$7fe6(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	bne.w	c_1baa6
	moveq	#1,d1
	move.l	-$7fe6(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7fe6(a6)
	addq.l	#1,-$7fd2(a6)
c_1baa6:
	moveq	#1,d0
	cmp.l	-$7fe6(a6),d0
	bne.w	c_1bad4
	move.l	#$0,-(sp)
	move.l	-$7fd2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	rts
c_1bad4:
	move.l	-$7d9e(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d0c6-code).l
	lea	$14(sp),sp
	rts
c_1baf6:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1bb04:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1baf6(pc)
	bra.w	c_1bb2e
c_1bb28:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1bb2e:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1bb28(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4600		; add.l	#$4600,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1bb60:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1bb6e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1bb60(pc)
	bra.w	c_1bb98
c_1bb92:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1bb98:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1bb92(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4400		; add.l	#$4400,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1bbca:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1bbe0:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1bbca(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1bc62
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e038		; add.l	#$e038,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1bc62:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fbe(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1bcc8
	moveq	#9,d0
	move.l	-$7fbe(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e018		; add.l	#$e018,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1bcc8:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fbe(a6),d1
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
	beq.w	c_1bd26
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$e6c0		; add.l	#$e6c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1bd26:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*1 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1bd4c:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1bd62:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1bd4c(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1bde4
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e138		; add.l	#$e138,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1bde4:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fbe(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1be4a
	moveq	#9,d0
	move.l	-$7fbe(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e118		; add.l	#$e118,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1be4a:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fbe(a6),d1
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
	beq.w	c_1bea8
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$e7c0		; add.l	#$e7c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1bea8:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*2 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1bece:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1bee4:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1bece(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1bf66
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e028		; add.l	#$e028,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1bf66:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fbe(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1bfcc
	moveq	#9,d0
	move.l	-$7fbe(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e008		; add.l	#$e008,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1bfcc:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fbe(a6),d1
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
	beq.w	c_1c02a
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$e2c0		; add.l	#$e2c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1c02a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*3 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c050:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c066:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c050(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7fa6(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1c0e8
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e128		; add.l	#$e128,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1c0e8:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7fa6(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	-$7fbe(a6)
	sgt	d1
	ext.w	d1
	ext.l	d1
	and.l	d0,d1
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	sgt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1c14e
	moveq	#9,d0
	move.l	-$7fbe(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$e108		; add.l	#$e108,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1c14e:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	moveq	#1,d1
	cmp.l	-$7fbe(a6),d1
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
	beq.w	c_1c1ac
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$e3c0		; add.l	#$e3c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1c1ac:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*4 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c1d2:
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1c1dc:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c1d2(pc)
	move.l	-$7f86(a6),d1
	cmp.l	-$7d96(a6),d1
	sge	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1c264
	move.l	-$7d9a(a6),d0
	cmp.l	-$7d96(a6),d0
	bge.w	c_1c22e
	lea	-$7d96(a6),a1
	lea	-$7d9a(a6),a0
	move.l	(a1)+,d0
	move.l	(a0)+,-(a1)
	move.l	d0,-(a0)
c_1c22e:
	moveq	#3,d0
	move.l	-$7d96(a6),d1
	move.l	-$7d9a(a6),d2
	eor.l	d1,d2
	moveq	#8,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d2
	move.l	-$7d96(a6),d3
	moveq	#7,d0
	and.l	d3,d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$c140		; add.l	#$c140,d0
	add.l	-$7d9a(a6),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1c264:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*5 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c28a:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1c290:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c28a(pc)
	move.l	-$7d96(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1c2b6:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c2c4:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c2b6(pc)
	bra.w	c_1c2ee
c_1c2e8:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1c2ee:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1c2e8(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1c314
	move.l	-$7f26(a6),-$7d9a(a6)
c_1c314:
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4200		; add.l	#$4200,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c332:
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1c340:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c332(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c372
	move.l	-$7f46(a6),-$7d96(a6)
c_1c372:
	jsr	(c_1dcc4-code).l
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c3aa
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$c0c0		; add.l	#$c0c0,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c3aa:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*6 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c3d0:
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1c3de:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c3d0(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c410
	move.l	-$7f46(a6),-$7d96(a6)
c_1c410:
	jsr	(c_1dcc4-code).l
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c448
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$81c0		; add.l	#$81c0,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c448:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*7 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c46e:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c484:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c46e(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c4cc
	move.l	-$7f46(a6),-$7d96(a6)
c_1c4cc:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c504
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$c000		; add.l	#$c000,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c504:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1c53a
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*8 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c53a:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c572
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$c100		; add.l	#$c100,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c572:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c59c
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0200		; add.l	#$200,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c59c:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'*9 Bad adressing mode',$00
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c5c2:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c5d8:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c5c2(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c620
	move.l	-$7f46(a6),-$7d96(a6)
c_1c620:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c658
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$8000		; add.l	#$8000,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c658:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1c66e
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c66e:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c6a6
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$8100		; add.l	#$8100,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c6a6:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c6ca
	move.l	-$7d9a(a6),d0
	add.l	-$7ea2(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c6ca:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*10 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c6f0:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c706:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c6f0(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c74e
	move.l	-$7f46(a6),-$7d96(a6)
c_1c74e:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1c764
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c764:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c79c
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b100		; add.l	#$b100,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c79c:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c7c6
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0a00		; add.l	#$a00,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c7c6:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*11 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1c7ec:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1c802:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1c7ec(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c84a
	move.l	-$7f46(a6),-$7d96(a6)
c_1c84a:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c90a
	tst.l	-$7fbe(a6)
	bge.w	c_1c86e
	move.l	-$7fbe(a6),d0
	neg.l	d0
	move.l	d0,-$7fbe(a6)
	jmp	(c_1cbc4-code).l
c_1c86e:
	tst.l	-$7fbe(a6)
	bne.w	c_1c878
	rts
c_1c878:
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	ble.w	c_1c8b2
	moveq	#9,d1
	move.l	-$7fbe(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5000		; add.l	#$5000,d0
	add.l	-$7ea2(a6),d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1c8b2:
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	move.l	-$7d9a(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f86(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fbe(a6),d0
	ext.l	d0
	cmp.l	-$7fbe(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1c90a
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f22(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	rts
c_1c90a:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c942
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$d000		; add.l	#$d000,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c942:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1c986
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$d0c0		; add.l	#$d0c0,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c986:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1c9be
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$d100		; add.l	#$d100,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c9be:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1c9e8
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0600		; add.l	#$600,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1c9e8:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*12 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1ca0e:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1ca24:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ca0e(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1ca6c
	move.l	-$7f46(a6),-$7d96(a6)
c_1ca6c:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1caa4
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b000		; add.l	#$b000,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1caa4:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1cae8
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$b0c0		; add.l	#$b0c0,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cae8:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cb12
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0c00		; add.l	#$c00,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cb12:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*13 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1cb38:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts

emit_op_ea_an:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cb38(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cb96
	move.l	-$7f46(a6),-$7d96(a6)
c_1cb96:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cc5a
	tst.l	-$7fbe(a6)
	bge.w	c_1cbba
	move.l	-$7fbe(a6),d0
	neg.l	d0
	move.l	d0,-$7fbe(a6)
	jmp	(c_1c878-code).l
c_1cbba:
	tst.l	-$7fbe(a6)
	bne.w	c_1cbc4
	rts
c_1cbc4:
	moveq	#9,d0
	cmp.l	-$7fbe(a6),d0
	ble.w	c_1cbfe
	moveq	#9,d1
	move.l	-$7fbe(a6),d2
	moveq	#7,d0
	and.l	d2,d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$5100		; add.l	#$5100,d0
	add.l	-$7ea2(a6),d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	jmp	(EXTENDED-code).l
c_1cbfe:
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	move.l	-$7d9a(a6),d2
	moveq	#7,d1
	or.l	d2,d1
	cmp.l	-$7f86(a6),d1
	seq	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fbe(a6),d0
	ext.l	d0
	cmp.l	-$7fbe(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1cc5a
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	neg.l	d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f22(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	rts
c_1cc5a:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1cc6c
	move.l	-$7f46(a6),-$7d9a(a6)
c_1cc6c:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1cca4
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$9000		; add.l	#$9000,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cca4:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1cce8
	moveq	#9,d0
	move.l	-$7d9a(a6),d1
	sub.l	-$7fa2(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d2
	moveq	#127,d0
	addq.b	#1,d0
	and.l	d2,d0
	add.l	d0,d0
	dc.w	$d0bc,$0000,$90c0		; add.l	#$90c0,d0
	add.l	d1,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cce8:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1cd20
	moveq	#9,d0
	move.l	-$7d96(a6),d1
	lsl.l	d0,d1
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$9100		; add.l	#$9100,d0
	add.l	d1,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cd20:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cd4a
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1cd4a:
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f46(a6),d1
	seq	d1
	move.l	-$7d9a(a6),d2
	moveq	#7,d0
	or.l	d2,d0
	cmp.l	-$7f46(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1cda0
	move.l	-$7d96(a6),d1
	sub.l	-$7f62(a6),d1
	moveq	#9,d0
	move.l	-$7d9a(a6),d2
	sub.l	-$7f62(a6),d2
	lsl.l	d0,d2
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$b108		; add.l	#$b108,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1cda0:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*14 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1cdc6:
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts

emit_lea:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cdc6(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d1
	sub.l	-$7f82(a6),d1
	move.l	-$7d9a(a6),d0
	sub.l	-$7fa2(a6),d0
	cmp.l	d1,d0
	bne.w	c_1ce12
	rts
c_1ce12:
	move.l	-$7d96(a6),d1
	sub.l	-$7f22(a6),d1
	move.l	-$7d9a(a6),d0
	sub.l	-$7fa2(a6),d0
	cmp.l	d1,d0
	bne.w	c_1ce5c
	move.l	-$7fbe(a6),d0
	tst.l	d0
	bpl.s	c_1ce32
	neg.l	d0
c_1ce32:
	moveq	#9,d1
	sub.l	d1,d0
	bgt.w	c_1ce5c
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1ce5c:
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	sub.l	-$7fa2(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$41c0		; add.l	#$41c0,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1ce8e
	jsr	(add_relocation-code).l
c_1ce8e:
	jmp	(EXTENDED-code).l
c_1ce94:
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts

emit_jsr:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ce94(pc)
	bra.w	c_1cec0
c_1ceba:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1cec0:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1ceba(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cefa
	jsr	(add_relocation-code).l
c_1cefa:
	jmp	(EXTENDED-code).l
c_1cf00:
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts

emit_jmp:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cf00(pc)
	bra.w	c_1cf2c
c_1cf26:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1cf2c:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cf26(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	dc.w	$d0bc,$0000,$4ec0		; add.l	#$4ec0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cf66
	jsr	(add_relocation-code).l
c_1cf66:
	jmp	(EXTENDED-code).l
c_1cf6c:
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1cf76:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cf6c(pc)
	bra.w	c_1cf98
c_1cf92:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1cf98:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1cf92(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7d96(a6),d0
	dc.w	$d0bc,$0000,$4e80		; add.l	#$4e80,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1cfd2
	jsr	(add_relocation-code).l
c_1cfd2:
	jmp	(EXTENDED-code).l
c_1cfd8:
	move.l	#$4afc,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1cfe8:
	move.l	#$4e75,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1cff8:
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts

emit_tst:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1cff8(pc)
	bra.w	c_1d030
c_1d02a:
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1d030:
	moveq	#0,d0
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d02a(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d050
	move.l	-$7f46(a6),-$7d96(a6)
c_1d050:
	jsr	(c_1dcc4-code).l
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4a00		; add.l	#$4a00,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d074:
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d07e:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d074(pc)
	move.l	-$7ea2(a6),d0
	dc.w	$d0bc,$0000,$4840		; add.l	#$4840,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1d0b0:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d0c6:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d0b0(pc)
	bra.w	c_1d100
c_1d0fa:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1d100:
	move.l	-$7fe6(a6),-(sp)
	pea	c_1d0fa(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d11a
	move.l	-$7f46(a6),-$7d96(a6)
c_1d11a:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1d12c
	move.l	-$7f26(a6),-$7d9a(a6)
c_1d12c:
	jsr	(c_1dcc4-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d1ec
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f26(a6),d0
	bne.w	c_1d1a6
	moveq	#0,d0
	move.l	d0,-$7fba(a6)
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
	moveq	#15,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe6(a6),d0
	bra.w	c_1d198
c_1d168:
	move.l	-$7fbe(a6),d0
	move.l	-$7fe6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d18e
	moveq	#15,d2
	sub.l	-$7fe6(a6),d2
	lea	-$7fba(a6),a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
c_1d18e:
	move.l	-$7fe6(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe6(a6)
c_1d198:
	cmp.l	a3,d0
	ble.w	c_1d168
	movea.l	(sp)+,a3
	move.l	-$7fba(a6),-$7fbe(a6)
c_1d1a6:
	move.l	-$7ea2(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1d1b8
	move.w	#$8000,d1
	moveq	#0,d0
c_1d1b8:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4880		; add.l	#$4880,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d96(a6)
	move.l	-$7fbe(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	bra.w	c_1d22e
c_1d1ec:
	move.l	-$7ea2(a6),d0
	jsr	$13a0(a5)			; long to single
	subq.w	#2,d1
	bvc.s	c_1d1fe
	move.w	#$8000,d1
	moveq	#0,d0
c_1d1fe:
	jsr	$1398(a5)			; single to long
	move.l	d0,d1
	moveq	#64,d0
	and.l	d1,d0
	dc.w	$d0bc,$0000,$4c80		; add.l	#$4c80,d0
	add.l	-$7d96(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,-$7d9a(a6)
	move.l	-$7fba(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1d22e:
	jmp	(EXTENDED-code).l
c_1d234:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1d246:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d234(pc)
	bra.w	c_1d278
c_1d272:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d278:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d272(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d2b4
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$0880		; add.l	#$880,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d2b4:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1d2e6
	moveq	#9,d1
	move.l	-$7d96(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0180		; add.l	#$180,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d2e6:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*15 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1d30c:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1d31e:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d30c(pc)
	bra.w	c_1d350
c_1d34a:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d350:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d34a(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d38c
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$08c0		; add.l	#$8c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d38c:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1d3be
	moveq	#9,d1
	move.l	-$7d96(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$01c0		; add.l	#$1c0,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d3be:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*16 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1d3e4:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1d3f6:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d3e4(pc)
	bra.w	c_1d428
c_1d422:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d428:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d422(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d464
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$0400		; add.l	#$400,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d464:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1d496
	moveq	#9,d1
	move.l	-$7d96(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0100		; add.l	#$100,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d496:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*17 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_1d4bc:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	rts
c_1d4ce:
	lea	$4(sp),a1
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d4bc(pc)
	bra.w	c_1d500
c_1d4fa:
	move.l	(sp)+,-$7ea2(a6)
	rts
c_1d500:
	move.l	-$7eca(a6),d0
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1d4fa(pc)
	jsr	(c_1dcc4-code).l
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d53c
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$0840		; add.l	#$840,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d53c:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7fa6(a6),d0
	bne.w	c_1d56e
	moveq	#9,d1
	move.l	-$7d96(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	add.l	-$7d9a(a6),d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
c_1d56e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	23,$09,'*18 Bad adressing mode'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
	rts
c_1d596:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7ea2(a6)
	rts

emit_move:
	lea	$4(sp),a1
	lea	-$7ea2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1d596(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1d5ee
	move.l	-$7f46(a6),-$7d96(a6)
c_1d5ee:
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1d600
	move.l	-$7f26(a6),-$7d9a(a6)
c_1d600:
	jsr	(c_1dcc4-code).l
	move.l	-$7d9a(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d96(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d628
	rts
c_1d628:
	move.l	-$7ed6(a6),d1
	cmp.l	-$7d96(a6),d1
	seq	d1
	move.l	-$7f86(a6),d0
	cmp.l	-$7d9a(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dad0
	moveq	#-128,d0
	cmp.l	-$7fbe(a6),d0
	sle	d0
	cmpi.l	#$80,-$7fbe(a6)
	slt	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fa6(a6),d0
	cmp.l	-$7d9a(a6),d0
	sge	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1d69c
	move.l	-$7fbe(a6),d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9a(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1d69c:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f86(a6),d0
	bne.w	c_1d700
	move.l	-$7fbe(a6),d1
	ext.l	d1
	cmp.l	-$7fbe(a6),d1
	seq	d1
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d6d4
	move.l	-$7eca(a6),-$7ea2(a6)
c_1d6d4:
	tst.l	-$7fbe(a6)
	bne.w	c_1d700
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_1d700:
	move.l	-$7d9a(a6),d0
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
	beq.w	c_1dad0
	cmpi.l	#$ffffff00,-$7fbe(a6)
	sge	d1
	cmpi.l	#$ffffff08,-$7fbe(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d78c
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0000,$0101		; add.l	#$101,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1d78c:
	cmpi.l	#$ffffff78,-$7fbe(a6)
	sge	d1
	moveq	#-128,d0
	cmp.l	-$7fbe(a6),d0
	sgt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d7ee
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	moveq	#-128,d0
	sub.l	-$7fbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_1d7ee:
	moveq	#127,d1
	cmp.l	-$7fbe(a6),d1
	slt	d1
	cmpi.l	#$87,-$7fbe(a6)
	sle	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d854
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$007f		; add.l	#$7f,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$90bc,$0000,$007f		; sub.l	#$7f,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1d854:
	cmpi.l	#$f8,-$7fbe(a6)
	sge	d1
	cmpi.l	#$100,-$7fbe(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d8b6
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$100,d0
	sub.l	-$7fbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_1d8b6:
	cmpi.l	#$ffffff00,-$7fbe(a6)
	sge	d1
	cmpi.l	#$100,-$7fbe(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	-$7fbe(a6),d1
	not.l	d1
	and.l	d0,d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1d92e
	moveq	#1,d1
	move.l	-$7fbe(a6),d0
	lsr.l	d1,d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9a(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1d92e:
	cmpi.l	#$ffff0000,-$7fbe(a6)
	sge	d1
	cmpi.l	#$ffff0008,-$7fbe(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d996
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	dc.w	$d0bc,$0000,$00ff		; add.l	#$ff,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$d0bc,$0001,$0001		; add.l	#$10001,d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(c_1c802-code).l
	lea	$14(sp),sp
	rts
c_1d996:
	cmpi.l	#$fff8,-$7fbe(a6)
	sge	d1
	cmpi.l	#$10000,-$7fbe(a6)
	slt	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1d9f6
	moveq	#9,d1
	move.l	-$7d9a(a6),d0
	lsl.l	d1,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	moveq	#1,d0
	swap	d0
	sub.l	-$7fbe(a6),d0
	move.l	d0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_op_ea_an-code).l
	lea	$14(sp),sp
	rts
c_1d9f6:
	move.l	-$7fbe(a6),d0
	ext.l	d0
	tst.l	d0
	seq	d0
	move.l	-$7fbe(a6),d1
	swap	d1
	ext.l	d1
	tst.l	d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fbe(a6),d0
	swap	d0
	ext.l	d0
	dc.w	$90bc,$0000,$0080		; sub.l	#$80,d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1da64
	move.l	-$7fbe(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9a(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	rts
c_1da64:
	move.l	-$7fbe(a6),d0
	ext.l	d0
	addq.l	#1,d0
	seq	d0
	move.l	-$7fbe(a6),d1
	swap	d1
	ext.l	d1
	moveq	#-128,d2
	sub.l	d2,d1
	sge	d1
	and.w	d0,d1
	ext.w	d1
	ext.l	d1
	move.l	-$7fbe(a6),d0
	swap	d0
	ext.l	d0
	tst.l	d0
	slt	d0
	ext.w	d0
	ext.l	d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_1dad0
	move.l	-$7fbe(a6),d0
	swap	d0
	ext.l	d0
	moveq	#0,d1
	subq.b	#1,d1
	and.l	d0,d1
	moveq	#9,d2
	move.l	-$7d9a(a6),d0
	lsl.l	d2,d0
	dc.w	$d0bc,$0000,$7000		; add.l	#$7000,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7d9a(a6),-(sp)
	jsr	(c_1c290-code).l
	addq.l	#4,sp
	rts
c_1dad0:
	moveq	#3,d0
	move.l	-$7d9a(a6),d2
	moveq	#56,d1
	and.l	d2,d1
	lsl.l	d0,d1
	moveq	#9,d0
	move.l	-$7d9a(a6),d3
	moveq	#7,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#6,d3
	move.l	-$7ea2(a6),d4
	dc.w	$d8bc,$0000,$0040		; add.l	#$40,d4
	moveq	#6,d5
	move.l	-$7ea2(a6),d0
	tst.l	d0
	beq.s	c_1db06
	bpl.s	c_1db04
	moveq	#-1,d0
	bra.s	c_1db06
c_1db04:
	moveq	#1,d0
c_1db06:
	lsl.l	d5,d0
	eor.l	d4,d0
	lsl.l	d3,d0
	add.l	-$7d96(a6),d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp

EXTENDED:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_1db3a
	move.l	-$7fbe(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1db3a:
	move.l	-$7d96(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d92(a6),d0
	bne.w	c_1db7a
	moveq	#16,d0
	move.l	-$7fbe(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fbe(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fbe(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1db7a:
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1db92
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_1e53a-code).l
	addq.l	#4,sp
c_1db92:
	move.l	-$7ee2(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1dbac
	move.l	-$7fbe(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dbac:
	move.l	-$7ede(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1dbc4
	move.l	-$7fbe(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dbc4:
	move.l	-$7eda(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1dc00
	moveq	#16,d0
	move.l	-$7fbe(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fbe(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fbe(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dc00:
	move.l	-$7ed6(a6),d0
	cmp.l	-$7d96(a6),d0
	bne.w	c_1dc34
	move.l	-$7ec6(a6),d0
	cmp.l	-$7ea2(a6),d0
	bne.w	c_1dc28
	move.l	-$7fbe(a6),-(sp)
	jsr	(c_1e53a-code).l
	addq.l	#4,sp
	bra.w	c_1dc34
c_1dc28:
	move.l	-$7fbe(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dc34:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7f06(a6),d0
	bne.w	c_1dc50
	move.l	-$7fba(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dc50:
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	or.l	d1,d0
	cmp.l	-$7d92(a6),d0
	bne.w	c_1dc90
	moveq	#16,d0
	move.l	-$7fba(a6),d1
	lsr.l	d0,d1
	moveq	#4,d0
	move.l	-$7fba(a6),d3
	moveq	#127,d2
	addq.b	#1,d2
	and.l	d3,d2
	lsl.l	d0,d2
	moveq	#12,d3
	move.l	-$7fba(a6),d4
	moveq	#15,d0
	and.l	d4,d0
	lsl.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dc90:
	move.l	-$7ee2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1dca8
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1e53a-code).l
	addq.l	#4,sp
c_1dca8:
	move.l	-$7ee2(a6),d0
	subq.l	#1,d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1dcc2
	move.l	-$7fba(a6),-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
c_1dcc2:
	rts
c_1dcc4:
	move.l	-$7d96(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f06(a6),d1
	seq	d1
	tst.l	-$7fbe(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dcf4
	move.l	-$7d96(a6),d0
	sub.l	-$7f22(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7d96(a6)
c_1dcf4:
	move.l	-$7d9a(a6),d0
	moveq	#7,d1
	or.l	d0,d1
	cmp.l	-$7f06(a6),d1
	seq	d1
	tst.l	-$7fba(a6)
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1dd24
	move.l	-$7d9a(a6),d0
	sub.l	-$7f22(a6),d0
	add.l	-$7f82(a6),d0
	move.l	d0,-$7d9a(a6)
c_1dd24:
	rts

emit_bra_w:
	move.l	#$6000,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e2e(a6)
	addq.l	#2,code_ptr(a6)
	rts
c_1dd40:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1dd46:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1dd40(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6000		; add.l	#$6000,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1dd6c:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1dd72:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1dd6c(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6400		; add.l	#$6400,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1dd98:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1dd9e:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1dd98(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6500		; add.l	#$6500,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1ddc4:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1ddca:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ddc4(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6600		; add.l	#$6600,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts

emit_beq_w:
	move.l	#$6700,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	code_ptr(a6),-$7e2e(a6)
	addq.l	#2,code_ptr(a6)
	rts
c_1de0a:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1de10:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1de0a(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6700		; add.l	#$6700,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1de36:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1de3c:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1de36(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6800		; add.l	#$6800,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1de62:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1de68:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1de62(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6900		; add.l	#$6900,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1de8e:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1de94:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1de8e(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6a00		; add.l	#$6a00,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1deba:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1dec0:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1deba(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6b00		; add.l	#$6b00,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1dee6:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1deec:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1dee6(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6c00		; add.l	#$6c00,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1df12:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1df18:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1df12(pc)
	move.l	-$7d8e(a6),d0
	dc.w	$d0bc,$0000,$6f00		; add.l	#$6f00,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1df3e:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1df48:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1df3e(pc)
	bra.w	c_1df6a
c_1df64:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1df6a:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1df64(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1df8a
	move.l	-$7f26(a6),-$7d9a(a6)
c_1df8a:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$50c0		; add.l	#$50c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1dfa6:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1dfb0:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1dfa6(pc)
	bra.w	c_1dfd2
c_1dfcc:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1dfd2:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1dfcc(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1dff2
	move.l	-$7f26(a6),-$7d9a(a6)
c_1dff2:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$51c0		; add.l	#$51c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e00e:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e018:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e00e(pc)
	bra.w	c_1e03a
c_1e034:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e03a:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e034(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e05a
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e05a:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$56c0		; add.l	#$56c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e076:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e080:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e076(pc)
	bra.w	c_1e0a2
c_1e09c:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e0a2:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e09c(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e0c2
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e0c2:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$57c0		; add.l	#$57c0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e0de:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e0e8:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e0de(pc)
	bra.w	c_1e10a
c_1e104:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e10a:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e104(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e12a
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e12a:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$5bc0		; add.l	#$5bc0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e146:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e150:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e146(pc)
	bra.w	c_1e172
c_1e16c:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e172:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e16c(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e192
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e192:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$5cc0		; add.l	#$5cc0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e1ae:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e1b8:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e1ae(pc)
	bra.w	c_1e1da
c_1e1d4:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e1da:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e1d4(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e1fa
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e1fa:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$5dc0		; add.l	#$5dc0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e216:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e220:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e216(pc)
	bra.w	c_1e242
c_1e23c:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e242:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e23c(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e262
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e262:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$5ec0		; add.l	#$5ec0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e27e:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	rts
c_1e288:
	lea	$4(sp),a1
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e27e(pc)
	bra.w	c_1e2aa
c_1e2a4:
	move.l	(sp)+,-$7d96(a6)
	rts
c_1e2aa:
	moveq	#0,d0
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_1e2a4(pc)
	move.l	-$7ed2(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_1e2ca
	move.l	-$7f26(a6),-$7d9a(a6)
c_1e2ca:
	move.l	-$7d9a(a6),d0
	dc.w	$d0bc,$0000,$5fc0		; add.l	#$5fc0,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	jmp	(EXTENDED-code).l
	rts
c_1e2e6:
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,target_mode(a6)
	rts
c_1e2f0:
	lea	$4(sp),a1
	lea	target_mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e2e6(pc)
	move.l	target_mode(a6),d0
	dc.w	$d0bc,$0000,$51c8		; add.l	#$51c8,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7fba(a6),-(sp)
	jsr	(c_1e462-code).l
	addq.l	#4,sp
	rts
	bra.w	c_1e352
c_1e32e:
	move.l	(sp)+,-$7cd2(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_1e338:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7cd2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e32e(pc)
c_1e352:
	bra.w	c_1e360
c_1e356:
	move.l	(sp)+,-$7eb6(a6)
	move.l	(sp)+,-$7cba(a6)
	rts
c_1e360:
	moveq	#0,d0
	lea	-$7cba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7eb6(a6),-(sp)
	pea	c_1e356(pc)
	moveq	#31,d0
	move.l	d0,-$7eb6(a6)
	moveq	#0,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7eb6(a6),d0
	bra.w	c_1e3d6
c_1e386:
	move.l	-$7cba(a6),d0
	tst.l	d0
	beq.w	c_1e3b8
	move.l	-$7eb6(a6),d2
	lea	-$7cd2(a6),a2
	move.l	-$7cd2(a6),d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	(a2)+,d1
	tst.l	d0
	bne.s	c_1e3b4
	bclr	d2,d1
	bra.s	c_1e3b6
c_1e3b4:
	bset	d2,d1
c_1e3b6:
	move.l	d1,-(a2)
c_1e3b8:
	move.l	-$7cd2(a6),d0
	move.l	-$7eb6(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7cba(a6)
	move.l	-$7eb6(a6),d0
	subq.l	#1,d0
	move.l	d0,-$7eb6(a6)
c_1e3d6:
	cmp.l	a3,d0
	bge.w	c_1e386
	movea.l	(sp)+,a3
	move.l	-$7cd2(a6),-$7ca6(a6)
	move.l	-$7ca6(a6),d0
	rts
c_1e3ea:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,code_ptr(a6)
	rts
c_1e3f4:
	lea	$4(sp),a1
	lea	code_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e3ea(pc)
	move.l	-$7fe6(a6),d0
	ext.l	d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_1e442
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'Structure too long'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_1e442:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1e45a
	move.l	code_ptr(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1e45a:
	rts
c_1e45c:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1e462:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e45c(pc)
	move.l	-$7fe6(a6),d0
	ext.l	d0
	cmp.l	-$7fe6(a6),d0
	beq.w	c_1e4a8
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'Structure too long'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	moveq	#1,d0
	move.l	d0,-$7d82(a6)
c_1e4a8:
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1e4c0
	move.l	code_ptr(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1e4c0:
	addq.l	#2,code_ptr(a6)
	rts
c_1e4c6:
	move.l	(sp)+,-$7fe6(a6)
	rts

emit_word:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e4c6(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1e4f4
	move.l	code_ptr(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	ext.l	d0
	move.w	d0,(a0)
c_1e4f4:
	addq.l	#2,code_ptr(a6)
	rts
c_1e4fa:
	move.l	(sp)+,-$7fe6(a6)
	move.l	(sp)+,code_ptr(a6)
	rts
c_1e504:
	lea	$4(sp),a1
	lea	code_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e4fa(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1e532
	move.l	code_ptr(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
c_1e532:
	rts
c_1e534:
	move.l	(sp)+,-$7fe6(a6)
	rts
c_1e53a:
	lea	$4(sp),a1
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e534(pc)
	move.l	-$7e56(a6),d0
	tst.l	d0
	beq.w	c_1e560
	move.l	code_ptr(a6),d0
	movea.l	d0,a0
	move.l	-$7fe6(a6),d0
	move.l	d0,(a0)
c_1e560:
	addq.l	#4,code_ptr(a6)
	rts
c_1e566:
	move.l	(sp)+,-$7d8e(a6)
	rts

;------------------------------------------------------------------------------
; Emits a runtime call: jsr $1388+4*n(a5).
;------------------------------------------------------------------------------
emit_runtime_call:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e566(pc)
	move.l	-$7da6(a6),d0
	tst.l	d0
	beq.w	c_1e5c0
	movea.l	-$7c3c(a6),a2
	moveq	#5,d1
	move.l	-$7d8e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	-$7d8e(a6),d2
	moveq	#31,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_1e5c0
	move.l	-$7d8a(a6),d0
	tst.l	d0
	beq.w	c_1e5c0
	moveq	#1,d0
	move.l	d0,-$7d86(a6)
c_1e5c0:
	move.l	-$7d8e(a6),-(sp)
	jsr	(c_1e5f8-code).l
	addq.l	#4,sp
	move.l	#$4ead,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	move.l	-$7d8e(a6),d0
	lsl.l	#2,d0
	dc.w	$d0bc,$0000,$1388		; add.l	#$1388,d0
	move.l	d0,-(sp)
	jsr	(emit_word-code).l
	addq.l	#4,sp
	rts
c_1e5f2:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_1e5f8:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e5f2(pc)
	move.l	-$7d8e(a6),d0
	moveq	#31,d2
	and.l	d0,d2
	movea.l	-$7bec(a6),a2
	moveq	#5,d1
	move.l	-$7d8e(a6),d0
	lsr.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2)+,d0
	bset	d2,d0
	move.l	d0,-(a2)
	rts
c_1e62a:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1e648:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1e62a(pc)
	tst.l	-$7d42(a6)
	blt.w	c_1e9c4
	tst.l	-$7d3e(a6)
	blt.w	c_1e820
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e6c0
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e6c0:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e6e8
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e6e8:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e710
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e710:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e75e
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e75e:
	tst.l	-$7e86(a6)
	bne.w	c_1e7d0
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e7d0:
	tst.l	-$7e86(a6)
	bge.w	c_1e81c
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e81c:
	bra.w	c_1e9c0
c_1e820:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e84c
	move.l	-$7fba(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e84c:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e878
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e878:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e8a4
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e8a4:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e8f6
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e8f6:
	tst.l	-$7e86(a6)
	bne.w	c_1e970
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e970:
	tst.l	-$7e86(a6)
	bge.w	c_1e9c0
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e9c0:
	bra.w	c_1ed2c
c_1e9c4:
	tst.l	-$7d3e(a6)
	blt.w	c_1eb70
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1e9f8
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1e9f8:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ea24
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ea24:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ea50
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ea50:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1eaa2
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1eaa2:
	tst.l	-$7e86(a6)
	bne.w	c_1eb1c
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1eb1c:
	tst.l	-$7e86(a6)
	bge.w	c_1eb6c
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1eb6c:
	bra.w	c_1ed2c
c_1eb70:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1eba0
	move.l	-$7fba(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1eba0:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ebd0
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ebd0:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ec00
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ec00:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ec56
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ec56:
	tst.l	-$7e86(a6)
	bne.w	c_1ecd8
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ecd8:
	tst.l	-$7e86(a6)
	bge.w	c_1ed2c
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ed2c:
	rts
c_1ed2e:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7fbe(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1ed4c:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fbe(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1ed2e(pc)
	tst.l	-$7d42(a6)
	blt.w	c_1f0c8
	tst.l	-$7d3e(a6)
	blt.w	c_1ef24
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1edc4
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1edc4:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1edec
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1edec:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ee14
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ee14:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ee62
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ee62:
	tst.l	-$7e86(a6)
	bne.w	c_1eed4
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1eed4:
	tst.l	-$7e86(a6)
	bge.w	c_1ef20
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ef20:
	bra.w	c_1f0c4
c_1ef24:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ef50
	move.l	-$7fba(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ef50:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ef7c
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ef7c:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1efa8
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1efa8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1effa
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1effa:
	tst.l	-$7e86(a6)
	bne.w	c_1f074
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f074:
	tst.l	-$7e86(a6)
	bge.w	c_1f0c4
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f0c4:
	bra.w	c_1f430
c_1f0c8:
	tst.l	-$7d3e(a6)
	blt.w	c_1f274
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f0fc
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f0fc:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f128
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f128:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f154
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f154:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f1a6
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f1a6:
	tst.l	-$7e86(a6)
	bne.w	c_1f220
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f220:
	tst.l	-$7e86(a6)
	bge.w	c_1f270
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f270:
	bra.w	c_1f430
c_1f274:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f2a4
	move.l	-$7fba(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f2a4:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f2d4
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f2d4:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f304
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f304:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f35a
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f35a:
	tst.l	-$7e86(a6)
	bne.w	c_1f3dc
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f3dc:
	tst.l	-$7e86(a6)
	bge.w	c_1f430
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7fbe(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f430:
	rts
c_1f432:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7fba(a6)
	move.l	(sp)+,-$7d9a(a6)
	lea	-$7fec(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1f44e:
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
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fba(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1f432(pc)
	bra.w	c_1f498
c_1f48a:
	move.l	(sp)+,-$7d12(a6)
	move.l	(sp)+,-$7d22(a6)
	move.l	(sp)+,-$7d26(a6)
	rts
c_1f498:
	move.l	-$7d26(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	pea	c_1f48a(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_1f4c8
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$1394(a5)			; double to long
	move.l	d0,-$7d26(a6)
	bra.w	c_1f544
c_1f4c8:
	lea	-$7ff6(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	jsr	(c_20f30-code).l
	lea	$a(sp),sp
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	jsr	$15c4(a5)			; CVI
	move.l	d0,-$7d26(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	-$7c70(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7d22(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#4,d1
	lea	-$7c70(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_1f530
	moveq	#0,d0
c_1f530:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	jsr	$15bc(a5)			; CVIL
	move.l	d0,-$7d12(a6)
	move.l	$6c(a5),$68(a5)
c_1f544:
	tst.l	-$7d3e(a6)
	blt.w	c_1f67c
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f574
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f574:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f59c
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f59c:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f5c4
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f5c4:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f60e
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f60e:
	tst.l	-$7e86(a6)
	bne.w	c_1f678
	move.l	-$7fba(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d22(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d12(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f678:
	bra.w	c_1f7c2
c_1f67c:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f6a8
	move.l	-$7fba(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f6a8:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f6d4
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f6d4:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f700
	move.l	-$7fba(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f700:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f74e
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f74e:
	tst.l	-$7e86(a6)
	bne.w	c_1f7c2
	move.l	-$7fba(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	-$7d26(a6),-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fba(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f7c2:
	rts
c_1f7c4:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d32(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1f7d6:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d32(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1f7c4(pc)
	tst.l	-$7d3e(a6)
	blt.w	c_1f992
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f830
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f830:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f85a
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f85a:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f884
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f884:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f8d2
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f8d2:
	tst.l	-$7e86(a6)
	bne.w	c_1f942
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f942:
	tst.l	-$7e86(a6)
	bge.w	c_1f98e
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f98e:
	bra.w	c_1fb36
c_1f992:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f9c0
	move.l	-$7d32(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f9c0:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1f9ee
	move.l	-$7d32(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1f9ee:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fa1c
	move.l	-$7d32(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fa1c:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fa6e
	move.l	-$7d32(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fa6e:
	tst.l	-$7e86(a6)
	bne.w	c_1fae6
	move.l	-$7d32(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fae6:
	tst.l	-$7e86(a6)
	bge.w	c_1fb36
	move.l	-$7d32(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fb36:
	rts
c_1fb38:
	move.l	(sp)+,-$7d3e(a6)
	move.l	(sp)+,-$7d32(a6)
	move.l	(sp)+,-$7d9a(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1fb4a:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d9a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d32(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d3e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1fb38(pc)
	tst.l	-$7d3e(a6)
	blt.w	c_1fd06
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fba4
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fba4:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fbce
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fbce:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fbf8
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fbf8:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fc46
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fc46:
	tst.l	-$7e86(a6)
	bne.w	c_1fcb6
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fcb6:
	tst.l	-$7e86(a6)
	bge.w	c_1fd02
	move.l	-$7d32(a6),-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fd02:
	bra.w	c_1feaa
c_1fd06:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fd34
	move.l	-$7d32(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fd34:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fd62
	move.l	-$7d32(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fd62:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fd90
	move.l	-$7d32(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fd90:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1fde2
	move.l	-$7d32(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fde2:
	tst.l	-$7e86(a6)
	bne.w	c_1fe5a
	move.l	-$7d32(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1fe5a:
	tst.l	-$7e86(a6)
	bge.w	c_1feaa
	move.l	-$7d32(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7d32(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d9a(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1feaa:
	rts
c_1feac:
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7d16(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_1febe:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_1feac(pc)
	tst.l	-$7d42(a6)
	blt.w	c_200ac
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ff3a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ff3a:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ff74
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_1ff74:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ff9e
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ff9e:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_1ffec
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_1ffec:
	tst.l	-$7e86(a6)
	bne.w	c_2005c
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_2005c:
	tst.l	-$7e86(a6)
	bge.w	c_200a8
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_200a8:
	bra.w	c_20282
c_200ac:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_200fc
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_200fc:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_2013a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_2013a:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20168
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20168:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_201ba
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_201ba:
	tst.l	-$7e86(a6)
	bne.w	c_20232
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20232:
	tst.l	-$7e86(a6)
	bge.w	c_20282
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20282:
	rts
c_20284:
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7d16(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_20296:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_20284(pc)
	tst.l	-$7d42(a6)
	blt.w	c_20452
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_202f0
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_202f0:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_2031a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_2031a:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20344
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20344:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20392
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20392:
	tst.l	-$7e86(a6)
	bne.w	c_20402
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20402:
	tst.l	-$7e86(a6)
	bge.w	c_2044e
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_2044e:
	bra.w	c_205f6
c_20452:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20480
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20480:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_204ae
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_204ae:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_204dc
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_204dc:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_2052e
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_2052e:
	tst.l	-$7e86(a6)
	bne.w	c_205a6
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_205a6:
	tst.l	-$7e86(a6)
	bge.w	c_205f6
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_205f6:
	rts
c_205f8:
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7d16(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_2060a:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_205f8(pc)
	tst.l	-$7d42(a6)
	blt.w	c_207f8
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20686
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20686:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_206c0
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_206c0:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_206ea
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_206ea:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20738
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20738:
	tst.l	-$7e86(a6)
	bne.w	c_207a8
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_207a8:
	tst.l	-$7e86(a6)
	bge.w	c_207f4
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_207f4:
	bra.w	c_209ce
c_207f8:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20848
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20848:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20886
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(c_1d07e-code).l
	addq.l	#8,sp
c_20886:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_208b4
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_208b4:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20906
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20906:
	tst.l	-$7e86(a6)
	bne.w	c_2097e
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_2097e:
	tst.l	-$7e86(a6)
	bge.w	c_209ce
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_209ce:
	rts
c_209d0:
	move.l	(sp)+,-$7d42(a6)
	move.l	(sp)+,-$7d16(a6)
	move.l	(sp)+,-$7d96(a6)
	move.l	(sp)+,-$7e86(a6)
	rts
c_209e2:
	lea	$4(sp),a1
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d96(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d16(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d42(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_209d0(pc)
	tst.l	-$7d42(a6)
	blt.w	c_20b9e
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20a3c
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20a3c:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20a66
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20a66:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20a90
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20a90:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20ade
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20ade:
	tst.l	-$7e86(a6)
	bne.w	c_20b4e
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20b4e:
	tst.l	-$7e86(a6)
	bge.w	c_20b9a
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	addq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20b9a:
	bra.w	c_20d42
c_20b9e:
	moveq	#4,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20bcc
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ece(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20bcc:
	moveq	#3,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20bfa
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20bfa:
	moveq	#2,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20c28
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20c28:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bne.w	c_20c7a
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20c7a:
	tst.l	-$7e86(a6)
	bne.w	c_20cf2
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#4,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#8,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	dc.w	$90bc,$0000,$000a		; sub.l	#$a,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20cf2:
	tst.l	-$7e86(a6)
	bge.w	c_20d42
	move.l	#$0,-(sp)
	move.l	-$7fbe(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7eca(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
	move.l	#$0,-(sp)
	move.l	-$7fc2(a6),-(sp)
	move.l	-$7d16(a6),d0
	subq.l	#6,d0
	move.l	d0,-(sp)
	move.l	-$7d96(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20d42:
	rts
	bra.w	c_20d6c
c_20d48:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,$6c(a5)
	rts
c_20d52:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_20d48(pc)
c_20d6c:
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_20d80
	move.l	-$7e86(a6),d1
	moveq	#16,d0
	lsr.l	d1,d0
	rts
c_20d80:
	tst.l	-$7e86(a6)
	bne.w	c_20d8c
	moveq	#10,d0
	rts
c_20d8c:
	moveq	#6,d0
	rts
c_20d90:
	move.l	target_mode(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7fa2(a6),d0
	move.l	d0,-$7d9a(a6)
	move.l	-$7f9a(a6),d0
	cmp.l	-$7d9a(a6),d0
	bge.w	c_20db2
	move.l	-$7fa2(a6),-$7d9a(a6)
c_20db2:
	move.l	-$7f9e(a6),d0
	cmp.l	-$7d9a(a6),d0
	bne.w	c_20de2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	21,'* Wrong array pointer'
	jsr	$13e8(a5)
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
c_20de2:
	move.l	-$7d9a(a6),-(sp)
	move.l	target_value(a6),-(sp)
	move.l	target_mode(a6),-(sp)
	jsr	(emit_lea-code).l
	lea	$c(sp),sp
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f62(a6),d0
	move.l	d0,-$7d3a(a6)
	move.l	-$7d9a(a6),d1
	moveq	#7,d0
	and.l	d1,d0
	add.l	-$7f42(a6),d0
	move.l	d0,-$7d36(a6)
	rts
c_20e1a:
	move.l	(sp)+,-$7d62(a6)
	move.l	(sp)+,-$7d66(a6)
	rts
c_20e24:
	lea	$4(sp),a1
	lea	-$7d66(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7d62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_20e1a(pc)
	tst.l	-$7d66(a6)
	bne.w	c_20e74
	moveq	#1,d0
	cmp.l	-$7d62(a6),d0
	bne.w	c_20e5c
	move.l	#$5,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_20e5c:
	moveq	#1,d0
	cmp.l	-$7d62(a6),d0
	bge.w	c_20e74
	move.l	#$3,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_20e74:
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bne.w	c_20ec0
	tst.l	-$7d62(a6)
	bne.w	c_20ea8
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20ea8:
	moveq	#1,d0
	cmp.l	-$7d62(a6),d0
	bge.w	c_20ec0
	move.l	#$4,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_20ec0:
	moveq	#1,d0
	cmp.l	-$7d66(a6),d0
	bge.w	c_20f1a
	tst.l	-$7d62(a6)
	bne.w	c_20f02
	move.l	#$6,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
	move.l	#$0,-(sp)
	move.l	-$7fb2(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	-$7ed6(a6),-(sp)
	move.l	-$7ec6(a6),-(sp)
	jsr	(emit_move-code).l
	lea	$14(sp),sp
c_20f02:
	moveq	#1,d0
	cmp.l	-$7d62(a6),d0
	bne.w	c_20f1a
	move.l	#$6,-(sp)
	jsr	(emit_runtime_call-code).l
	addq.l	#4,sp
c_20f1a:
	rts
	bra.w	c_20f52
c_20f20:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_20f30:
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
	pea	c_20f20(pc)
c_20f52:
	tst.l	-$7da6(a6)
	bne.w	c_20f70
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$15a8(a5)
	rts
	move.l	$6c(a5),$68(a5)
c_20f70:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_20f9e
	moveq	#0,d0
	moveq	#10,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	c_21014
c_20f9e:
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
	bmi.s	c_21008
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_21008
	clr.w	d1
c_21008:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_21014:
	bra.w	c_2104a
c_21018:
	lea	-$7ff6(a6),a0
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-(a0)
	move.w	(sp)+,-(a0)
	move.l	(sp)+,$6c(a5)
	rts
c_21028:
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
	pea	c_21018(pc)
c_2104a:
	tst.l	-$7da6(a6)
	bne.w	c_2106c
	lea	-$8000(a6),a0
	move.w	(a0)+,d1
	move.l	(a0)+,d0
	move.l	(a0)+,d4
	jsr	$139c(a5)			; double to single
	jsr	$15b0(a5)
	rts
	move.l	$6c(a5),$68(a5)
c_2106c:
	lea	-$8000(a6),a0
	move.w	(a0)+,d3
	move.l	(a0)+,d2
	move.l	(a0)+,d5
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#0,d4
	jsr	$1458(a5)
	bne.w	c_2109a
	moveq	#0,d0
	moveq	#6,d1
	jsr	$1550(a5)
	rts
	move.l	$6c(a5),$68(a5)
	bra.w	c_2111c
c_2109a:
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
	bmi.s	c_21110
	add.l	d4,d0
	sub.w	d4,d1
	bcc.s	c_21110
	clr.w	d1
c_21110:
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_2111c:
	bra.w	c_2115a
c_21120:
	lea	-$7c6a(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,$6c(a5)
	rts
c_21132:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7c70(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21120(pc)
c_2115a:
	move.l	$6c(a5),$68(a5)
	bra.w	c_21172
c_21164:
	move.l	(sp)+,-$7d8e(a6)
	move.l	(sp)+,-$7fe2(a6)
	move.l	(sp)+,-$7fe6(a6)
	rts
c_21172:
	moveq	#0,d0
	lea	-$7fe6(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7fe2(a6),-(sp)
	move.l	-$7d8e(a6),-(sp)
	pea	c_21164(pc)
	moveq	#1,d0
	move.l	d0,-$7fe2(a6)
	moveq	#0,d0
	move.w	-$7c6c(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	-$7fe2(a6),d0
	bra.w	c_211ea
c_211a0:
	lea	-$7c70(a6),a2
	move.l	-$7fe2(a6),d0
	jsr	$13b4(a5)			; ASC(a2's string) (from d0, 1)
	dc.w	$90bc,$0000,$0030		; sub.l	#$30,d0
	move.l	d0,-$7d8e(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#9,d1
	cmp.l	-$7d8e(a6),d1
	slt	d1
	ext.w	d1
	ext.l	d1
	move.l	d1,d0
	lsl.l	#3,d1
	sub.l	d0,d1
	move.l	-$7fe6(a6),d0
	move.l	d0,d2
	lsl.l	#4,d0
	add.l	-$7d8e(a6),d0
	add.l	d1,d0
	move.l	d0,-$7fe6(a6)
	move.l	-$7fe2(a6),d0
	addq.l	#1,d0
	move.l	d0,-$7fe2(a6)
c_211ea:
	cmp.l	a3,d0
	ble.w	c_211a0
	movea.l	(sp)+,a3
	move.l	-$7fe6(a6),d0
	rts
	bra.w	c_21210
c_211fc:
	move.l	(sp)+,$6c(a5)
	rts
c_21202:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_211fc(pc)
c_21210:
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#2,sp
	move.l	d0,target_value(a6)
	move.l	target_value(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	-$7e9e(a6),d0
	move.l	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)
	addq.l	#8,sp
	move.l	-$7e9e(a6),-$7d8e(a6)
	move.l	target_value(a6),d0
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
	jsr	(c_214d6-code).l
	movem.l	(sp)+,d2-d3
	jsr	$13dc(a5)			; the string before (d2) + the string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,'\'
	jsr	$13dc(a5)			; the string before (d2) + the string
	rts
	move.l	$6c(a5),$68(a5)
c_21284:
	lea	$10(sp),a1
	lea	-$7c5e(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_2129a:
	lea	$4(sp),a1
	lea	-$7c5e(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21284(pc)
	move.l	$6c(a5),$68(a5)
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	moveq	#1,d4
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd6(a6)
	move.l	$6c(a5),$68(a5)
c_212e0:
	move.l	-$7fd6(a6),d0
	tst.l	d0
	beq.w	c_2132c
	lea	-$7c5e(a6),a2
	move.l	-$7fd6(a6),d2
	moveq	#1,d3
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$1748(a5)			; MID$(var$,start,length)=s$: the variable at a2, the start in d2, the length in d3 (-1 when left out)
	move.l	$6c(a5),$68(a5)
	move.l	-$7fd6(a6),d4
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,$09
	jsr	$1554(a5)			; INSTR: the start in d4 (1 when left out), the string in d2 and d3, what is looked for in d0 and d1
	move.l	d0,-$7fd6(a6)
	move.l	$6c(a5),$68(a5)
	bra.w	c_212e0
c_2132c:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_2136e
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_2132c
c_2136e:
	moveq	#1,d1
	lea	-$7c5e(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	c_2137e
	moveq	#0,d0
c_2137e:
	addq.w	#1,d0
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$14c0(a5)			; the string before (d2) against the string (d0): flags as for cmp of (right - left), as for numbers
	bne.w	c_213c0
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	-$7c5a(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	lea	-$7c5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	bra.w	c_2136e
c_213c0:
	rts
	bra.w	c_21408
c_213c6:
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_213d4:
	lea	$4(sp),a1
	lea	-$7c5e(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_213c6(pc)
	jsr	(c_2145c-code).l
	move.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_21408:
	move.l	$6c(a5),$68(a5)
	bra.w	c_21452
c_21412:
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts
c_21420:
	lea	$4(sp),a1
	lea	-$7c5e(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_21412(pc)
	jsr	(c_2145c-code).l
	addq.l	#2,d0
	moveq	#-1,d1
	lea	-$7c5e(a6),a2
	jsr	$17f0(a5)			; MID$(a2's string, d0, d1); LEFT$ when from 1
	rts
c_21452:
	move.l	$6c(a5),$68(a5)
	bra.w	c_214c6
c_2145c:
	lea	-$7c5e(a6),a1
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
	lea	-$7c5e(a6),a1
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
	ble.s	c_214bc
	move.l	d0,d1
c_214bc:
	moveq	#0,d0
	move.w	-$7c5a(a6),d0
	sub.l	d1,d0
	rts
c_214c6:
	move.l	$6c(a5),$68(a5)
	bra.w	c_214e4
c_214d0:
	move.l	(sp)+,$6c(a5)
	rts
c_214d6:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	c_214d0(pc)
c_214e4:
	bra.w	c_214f6
c_214e8:
	lea	-$7c58(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts
c_214f6:
	moveq	#0,d1
	lea	-$7c5e(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; a string variable (a2) = the string
	pea	c_214e8(pc)
	move.l	$6c(a5),$68(a5)
c_21514:
	move.l	-$7d8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	c_21558
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7d8e(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c5e(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7d8e(a6)
	bra.w	c_21514
c_21558:
	addq.l	#1,-$7d8e(a6)
	lea	-$7c5e(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	rts
	move.l	$6c(a5),$68(a5)
c_2156c:
	move.l	(sp)+,-$7fe2(a6)
	rts
c_21572:
	lea	$4(sp),a1
	lea	-$7fe2(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_2156c(pc)
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$1000000,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_21688
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	bra.w	c_215d6
c_215cc:
	move.l	(sp)+,-$7e2a(a6)
	move.l	(sp)+,token_ptr(a6)
	rts
c_215d6:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$ffffff,d0
	and.l	d1,d0
	lea	token_ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lea	-$7e2a(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_215cc(pc)
	move.l	token_ptr(a6),d0
	subq.l	#4,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	c_21634
c_21620:
	jsr	(c_21704-code).l
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21620
	bra.w	c_21684
c_21634:
	jsr	(c_21704-code).l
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
	beq.w	c_21634
	moveq	#34,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21674
c_21660:
	jsr	(c_21704-code).l
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21660
	bra.w	c_21684
c_21674:
	jsr	(c_21704-code).l
	moveq	#52,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21674
c_21684:
	bra.w	c_21702
c_21688:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7e62(a6)
	bne.w	c_216de
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,'Undefinded symbol(s): ',$16
	jsr	$13e0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_216de:
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	move.l	d0,-(sp)
	jsr	(c_1b406-code).l
	addq.l	#4,sp
	jsr	$13e0(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	1,' '
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_21702:
	rts
c_21704:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_217cc
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_217cc
c_21722:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21732
	bra.w	c_217ba
c_21732:
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_21768
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_21770
c_21768:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_21770:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	move.l	-$7c9a(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21732
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_217be
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_217be
c_217ba:
	bra.w	c_217ca
c_217be:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21722
c_217ca:
	rts
c_217cc:
	cmpi.l	#$ee,-$7e2a(a6)
	sgt	d1
	moveq	#14,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_2184e
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	-$7c96(a6),d0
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
	bne.w	c_21846
	moveq	#2,d1
	move.l	-$7e9e(a6),d0
	sub.l	-$7c96(a6),d0
	lsr.l	d1,d0
	move.l	d0,-(sp)
	jsr	(c_21572-code).l
	addq.l	#4,sp
c_21846:
	addq.l	#3,token_ptr(a6)
	bra.w	c_2188c
c_2184e:
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_21884
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_2188c
c_21884:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_2188c:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	rts
c_2189c:
	move.l	-$7c9a(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_2197a
	move.l	-$7cae(a6),d1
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
	move.l	d0,-$7ce2(a6)
	move.l	-$7e72(a6),d0
	tst.l	d0
	beq.w	c_21910
	cmpi.l	#$fffe,-$7e66(a6)
	bne.w	c_21910
	move.l	-$7cae(a6),d0
	sub.l	-$7e96(a6),d0
	moveq	#6,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	c_21904
	divs.w	d1,d0
	bvs.s	c_21904
	ext.l	d0
	addq.l	#8,sp
	bra.s	c_2190c
c_21904:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)
c_2190c:
	move.l	d0,-$7e66(a6)
c_21910:
	move.l	-$7cae(a6),d0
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
	beq.w	c_2194a
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_2194a:
	addq.l	#6,-$7cae(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cae(a6),d0
	bne.w	c_21964
	move.l	-$7ca2(a6),-$7c9a(a6)
	bra.w	c_21976
c_21964:
	move.l	-$7cae(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7c9a(a6)
c_21976:
	bra.w	c_2189c
c_2197a:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	movea.l	-$7bf4(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	tst.l	d0
	beq.w	c_227b2
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21d7a
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21ab2
	moveq	#4,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21a32
	moveq	#2,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_219fa
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'ELSE without IF in'
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	bra.w	c_21a2e
c_219fa:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'ENDIF without IF in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_21a2e:
	bra.w	c_21aae
c_21a32:
	moveq	#4,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21a78
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'UNTIL without REPEAT in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	bra.w	c_21aae
c_21a78:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'WEND without WHILE in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_21aae:
	bra.w	c_21d76
c_21ab2:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21c7a
	moveq	#6,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21c44
	bra.w	c_21ad8
c_21aca:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_21ad8:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_21aca(pc)
	addq.l	#1,token_ptr(a6)
c_21afe:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21afe
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21b68
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'IF without THEN in'
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_21b68:
	jsr	(c_2286e-code).l
	move.l	token_ptr(a6),-$7e32(a6)
c_21b74:
	jsr	(c_2189c-code).l
	move.l	-$7c9a(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_21b74
	move.l	-$7c9a(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21bb6
	jsr	(c_22838-code).l
	rts
c_21bb6:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	bne.w	c_21c32
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	move.l	token_ptr(a6),-$7e32(a6)
c_21bd8:
	jsr	(c_2189c-code).l
	move.l	-$7c9a(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_21bd8
	move.l	-$7c9a(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21c32
	jsr	(c_22838-code).l
	rts
c_21c32:
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	rts
	bra.w	c_21c76
c_21c44:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'THEN without IF in'
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_21c76:
	bra.w	c_21d76
c_21c7a:
	moveq	#8,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21d42
	bra.w	c_21c96
c_21c88:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_21c96:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_21c88(pc)
	addq.l	#3,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
c_21cc2:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_21cc2
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21d30
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'FOR without NEXT in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_21d30:
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	rts
	bra.w	c_21d76
c_21d42:
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'NEXT without FOR in',$16
	jsr	$13e0(a5)
	move.l	-$7e66(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_21d76:
	bra.w	c_227b2
c_21d7a:
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_2219a
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_21f1a
	moveq	#10,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_21e5c
	bra.w	c_21daa
c_21d9c:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_21daa:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_21d9c(pc)
	addq.l	#3,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
c_21dd6:
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	sne	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#4,d0
	sne	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21e04
	jsr	(c_2189c-code).l
	bra.w	c_21dd6
c_21e04:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21e4a
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	24,$09,'REPEAT without UNTIL in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_21e4a:
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	rts
	bra.w	c_21f16
c_21e5c:
	bra.w	c_21e6e
c_21e60:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_21e6e:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_21e60(pc)
	addq.l	#3,token_ptr(a6)
	move.l	token_ptr(a6),-$7e32(a6)
c_21e9a:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21e9a
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21f08
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	22,$09,'WHILE without WEND in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_21f08:
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	rts
c_21f16:
	bra.w	c_22196
c_21f1a:
	moveq	#12,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_220b4
	bra.w	c_21f36
c_21f28:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7e32(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_21f36:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e32(a6),-(sp)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_21f28(pc)
	addq.l	#1,token_ptr(a6)
c_21f5c:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#7,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_21f5c
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_21fc6
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	19,$09,'IF without THEN in'
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_21fc6:
	jsr	(c_2286e-code).l
	move.l	token_ptr(a6),-$7e32(a6)
c_21fd2:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d2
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
	beq.w	c_21fd2
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	sne	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#2,d0
	seq	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_22060
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	move.l	token_ptr(a6),-$7e32(a6)
c_22036:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#3,d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_22036
c_22060:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_220a2
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'IF without ENDIF in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_220a2:
	jsr	(c_2286e-code).l
	jsr	(c_22838-code).l
	rts
	bra.w	c_22196
c_220b4:
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d2
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	move.l	-$7fe2(a6),d0
	add.l	var_table(a6),d0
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
	bne.w	c_2215c
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	token_ptr(a6),d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7ce2(a6)
	bne.w	c_2215c
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_2215c:
	moveq	#6,d0
	cmp.l	-$7e1e(a6),d0
	bne.w	c_22196
	tst.l	-$7ce2(a6)
	bne.w	c_22196
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$2000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_22196:
	bra.w	c_227b2
c_2219a:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	ble.w	c_225c4
	moveq	#15,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_22552
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#54,d1
	sub.l	d1,d0
	bne.w	c_22346
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	addq.l	#4,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
	addq.l	#3,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#5,token_ptr(a6)
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	token_ptr(a6),d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7ce2(a6)
	beq.w	c_2231c
	bra.w	c_22230
c_22226:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_22230:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_22226(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_2229c
	moveq	#0,d1
	jsr	$13e4(a5)
	move.l	-$7e86(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	28,'DEF PROC inside structure in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_2229c:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_2229c
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_22310
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	27,$09,'DEF PROC without RETURN in'
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_22310:
	jsr	(c_2286e-code).l
	rts
	bra.w	c_22344
c_2231c:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_22344:
	rts
c_22346:
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#1,d0
	or.l	d1,d0
	dc.w	$90bc,$0000,$00f5		; sub.l	#$f5,d0
	bne.w	c_2254e
	moveq	#2,d0
	move.l	token_ptr(a6),d1
	addq.l	#3,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	lsr.l	d0,d1
	moveq	#6,d2
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d2,d0
	add.l	d1,d0
	move.l	d0,-$7fe2(a6)
	addq.l	#4,token_ptr(a6)
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$1000000,d1
	or.l	d0,d1
	move.l	token_ptr(a6),d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	tst.l	-$7ce2(a6)
	beq.w	c_22524
	bra.w	c_223ce
c_223c4:
	move.l	(sp)+,-$7e86(a6)
	move.l	(sp)+,-$7c9e(a6)
	rts
c_223ce:
	move.l	-$7e66(a6),d0
	lea	-$7c9e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e86(a6),d0
	addq.l	#1,d0
	lea	-$7e86(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_223c4(pc)
	moveq	#1,d0
	cmp.l	-$7e86(a6),d0
	bge.w	c_22438
	moveq	#0,d1
	jsr	$13e4(a5)
	move.l	-$7e86(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	26,'DEF FN inside structure in',$16
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_22438:
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	sgt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_22492
c_22462:
	jsr	(c_2189c-code).l
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	subq.l	#6,d1
	slt	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_22462
c_22492:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#34,d1
	sub.l	d1,d0
	bne.w	c_224a6
	rts
c_224a6:
	jsr	(c_2189c-code).l
	move.l	-$7ca2(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	move.l	token_ptr(a6),d0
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
	beq.w	c_224a6
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_22518
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	25,$09,'DEF FN without RETURN in'
	jsr	$13e0(a5)
	move.l	-$7c9e(a6),d0
	jsr	$13b0(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
	rts
c_22518:
	jsr	(c_2286e-code).l
	rts
	bra.w	c_2254c
c_22524:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d1
	move.l	#$4000000,d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
c_2254c:
	rts
c_2254e:
	bra.w	c_225c0
c_22552:
	addq.l	#1,token_ptr(a6)
c_22556:
	jsr	(c_2189c-code).l
	move.l	token_ptr(a6),d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#21,d0
	sub.l	d0,d1
	seq	d1
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	slt	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_22556
	moveq	#0,d2
	move.l	token_ptr(a6),d1
	subq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d3
	move.l	token_ptr(a6),d0
	subq.l	#2,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	-$7c96(a6),d0
	add.l	d1,d0
	movea.l	d0,a2
	bset	d2,(a2)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_22556
	rts
c_225c0:
	bra.w	c_227b2
c_225c4:
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_2273c
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#40,d1
	sub.l	d1,d0
	bne.w	c_22738
c_225e2:
	move.l	-$7c9a(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_2268e
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_225fe
	bra.w	c_2268e
c_225fe:
	move.l	-$7cae(a6),d1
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
	move.l	d0,-$7ce2(a6)
	move.l	-$7cae(a6),d0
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
	beq.w	c_2265e
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_2265e:
	addq.l	#6,-$7cae(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cae(a6),d0
	bne.w	c_22678
	move.l	-$7ca2(a6),-$7c9a(a6)
	bra.w	c_2268a
c_22678:
	move.l	-$7cae(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7c9a(a6)
c_2268a:
	bra.w	c_225e2
c_2268e:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_2269e
	bra.w	c_22726
c_2269e:
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_226d4
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_226dc
c_226d4:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_226dc:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
	move.l	-$7c9a(a6),d1
	cmp.l	token_ptr(a6),d1
	seq	d1
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	c_2269e
	moveq	#47,d0
	cmp.l	-$7e2a(a6),d0
	bne.w	c_2272a
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#74,d1
	sub.l	d1,d0
	bne.w	c_2272a
c_22726:
	bra.w	c_22736
c_2272a:
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_225e2
c_22736:
	rts
c_22738:
	bra.w	c_227b2
c_2273c:
	tst.l	-$7ce2(a6)
	beq.w	c_227b2
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	20,$09,'RETURN without DEF ',$16
	jsr	$13e0(a5)
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#6,d0
	bge.w	c_2278e
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	4,'PROC',$16
	jsr	$13e0(a5)
	bra.w	c_2279a
c_2278e:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	2,'FN',$16
	jsr	$13e0(a5)
c_2279a:
	jsr	$13ec(a5)			; a string constant, after the call
	dc.b	9,' in 65534'
	jsr	$13e8(a5)
	moveq	#1,d0
	move.l	d0,-$7e62(a6)
c_227b2:
	cmpi.l	#$ee,-$7e2a(a6)
	ble.w	c_227f8
	tst.l	-$7ce2(a6)
	bne.w	c_227ee
	moveq	#1,d2
	move.l	token_ptr(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	moveq	#8,d3
	move.l	token_ptr(a6),d0
	addq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	lsl.l	d3,d0
	add.l	-$7c96(a6),d0
	add.l	d1,d0
	movea.l	d0,a2
	bset	d2,(a2)
c_227ee:
	addq.l	#3,token_ptr(a6)
	rts
	bra.w	c_22836
c_227f8:
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_2282e
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_22836
c_2282e:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_22836:
	rts
c_22838:
	move.l	token_ptr(a6),d0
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
c_2286e:
	move.l	-$7c9a(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_2291a
	move.l	-$7ca2(a6),d0
	cmp.l	token_ptr(a6),d0
	bne.w	c_22890
	moveq	#33,d0
	jsr	$1468(a5)			; ERROR n (in d0); STOP is error $21
	bra.w	c_2291a
c_22890:
	move.l	-$7cae(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,-$7e66(a6)
	cmpi.l	#$fffe,-$7e66(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,-$7ce2(a6)
	move.l	-$7cae(a6),d0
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
	beq.w	c_228ea
	move.l	-$7e66(a6),d0
	jsr	$13a8(a5)
	moveq	#13,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13e0(a5)
	move.l	$6c(a5),$68(a5)
c_228ea:
	addq.l	#6,-$7cae(a6)
	move.l	-$7e92(a6),d0
	cmp.l	-$7cae(a6),d0
	bne.w	c_22904
	move.l	-$7ca2(a6),-$7c9a(a6)
	bra.w	c_22916
c_22904:
	move.l	-$7cae(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	-$7e92(a6),d0
	move.l	d0,-$7c9a(a6)
c_22916:
	bra.w	c_2286e
c_2291a:
	movea.l	-$7bf8(a6),a2
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_22956
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_2295e
c_22956:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_2295e:
	rts
c_22960:
	movea.l	-$7c0c(a6),a2
	move.l	-$7fe2(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),token_ptr(a6)
	moveq	#0,d1
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	move.l	-$7fe2(a6),d0
	lsl.l	#2,d0
	movea.l	-$7c04(a6),a2
	move.l	-$7dae(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	subq.l	#5,d0
	ble.w	c_22abe
c_229a8:
	addq.l	#1,token_ptr(a6)
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#53,d1
	sub.l	d1,d0
	bne.w	c_229ce
	addq.l	#1,token_ptr(a6)
	move.l	#$80,-$7fe6(a6)
	bra.w	c_229d4
c_229ce:
	moveq	#0,d0
	move.l	d0,-$7fe6(a6)
c_229d4:
	move.l	token_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-$7e2a(a6)
c_229e2:
	movea.l	-$7bf8(a6),a2
	move.l	-$7e2a(a6),d0
	adda.l	d0,a2
	moveq	#0,d0
	move.b	(a2),d0
	move.l	d0,-$7fd6(a6)
	tst.l	-$7fd6(a6)
	bne.w	c_22a18
	move.l	token_ptr(a6),d1
	addq.l	#1,d1
	movea.l	d1,a0
	moveq	#0,d1
	move.b	(a0),d1
	move.l	token_ptr(a6),d0
	addq.l	#2,d0
	add.l	d1,d0
	move.l	d0,token_ptr(a6)
	bra.w	c_22a20
c_22a18:
	move.l	-$7fd6(a6),d0
	add.l	d0,token_ptr(a6)
c_22a20:
	move.l	-$7e2a(a6),-$7daa(a6)
	move.l	token_ptr(a6),d0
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
	beq.w	c_229e2
	cmpi.l	#$f8,-$7daa(a6)
	bge.w	c_22a74
	move.l	-$7daa(a6),d0
	add.l	-$7fe6(a6),d0
	dc.w	$90bc,$0000,$00ef		; sub.l	#$ef,d0
	move.l	d0,-$7fe6(a6)
	bra.w	c_22a86
c_22a74:
	move.l	-$7daa(a6),d0
	add.l	-$7fe6(a6),d0
	dc.w	$90bc,$0000,$00f9		; sub.l	#$f9,d0
	move.l	d0,-$7fe6(a6)
c_22a86:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	move.w	d1,d3
	move.l	d0,d2
	move.l	-$7fe6(a6),d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	jsr	$1548(a5)			; CHR$(d0)
	jsr	$13dc(a5)			; the string before (d2) + the string
	lea	-$7c70(a6),a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	cmpi.l	#$d9,-$7e2a(a6)
	bne.w	c_229a8
c_22abe:
	lea	-$7c70(a6),a1
	jsr	$146c(a5)			; a string variable's value (a1)
	movea.l	-$7c00(a6),a2
	move.l	-$7dae(a6),d2
	add.l	d2,d2
	adda.l	d2,a2
	add.l	d2,d2
	adda.l	d2,a2
	jsr	$1450(a5)			; a string variable (a2) = the string
	move.l	$6c(a5),$68(a5)
	addq.l	#1,-$7dae(a6)
	rts
c_22ae6:
	move.l	(sp)+,-$7d8e(a6)
	rts
c_22aec:
	lea	$4(sp),a1
	lea	-$7d8e(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_22ae6(pc)
	movea.l	-$7c0c(a6),a2
	move.l	-$7d8e(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	#$ff000000,d1
	and.l	d0,d1
	move.l	code_ptr(a6),d0
	sub.l	-$7e5a(a6),d0
	or.l	d1,d0
	movea.l	-$7c0c(a6),a2
	move.l	-$7d8e(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
	rts
	bra.w	c_22b58
c_22b34:
	move.l	(sp)+,-$7e66(a6)
	move.l	(sp)+,$6c(a5)
	rts

find_line:
	lea	$4(sp),a1
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	lea	-$7e66(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	c_22b34(pc)
c_22b58:
	bra.w	c_22b66
c_22b5c:
	move.l	(sp)+,-$7e62(a6)
	move.l	(sp)+,-$7dee(a6)
	rts
c_22b66:
	move.l	-$7e96(a6),d0
	lea	-$7dee(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	-$7e92(a6),d0
	lea	-$7e62(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	pea	c_22b5c(pc)
	move.l	-$7e66(a6),d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	move.l	d0,-$7e66(a6)
c_22b90:
	move.l	-$7dee(a6),d0
	cmp.l	-$7e62(a6),d0
	bgt.w	c_22bf2
	moveq	#1,d1
	move.l	-$7e62(a6),d0
	add.l	-$7dee(a6),d0
	lsr.l	d1,d0
	move.l	d0,-$7dc2(a6)
	move.l	-$7dc2(a6),d1
	moveq	#1,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	c_22bbe
	subq.l	#3,-$7dc2(a6)
c_22bbe:
	move.l	-$7dc2(a6),d1
	movea.l	d1,a0
	move.w	(a0),d1
	ext.l	d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d1,d0
	cmp.l	-$7e66(a6),d0
	bge.w	c_22be4
	move.l	-$7dc2(a6),d0
	addq.l	#6,d0
	move.l	d0,-$7dee(a6)
	bra.w	c_22bee
c_22be4:
	move.l	-$7dc2(a6),d0
	subq.l	#6,d0
	move.l	d0,-$7e62(a6)
c_22bee:
	bra.w	c_22b90
c_22bf2:
	move.l	-$7dee(a6),d0
	sub.l	-$7e96(a6),d0
	rts
	jsr	$1390(a5)			; END
	dc.w	$00ff
	dc.w	$ffff
c_22c04:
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
	dc.b	137,12,12,11,12,12,11,12,12,12,12,12,11,11,12,11,11,11,11,11,103,103,103,103
	dc.b	103,103,103,103,103,103,55,10,13,37,79,58,88,97,103,70,64,103,10,13,38,79,57,102
	dc.b	110,106,55,40,0,0,0,207,84,120,18,29,16,23,28,16,0,67,24,23,111,219,26,0
	dc.b	171,122,16,166,17,51,18,20,36,52,32,61,0,75,114,85,8,0,87,24,76,47,8,9
	dc.b	29,217,9,11,12,16,13,16,12,10,7,9,6,97,45,71,249,105,3,25,12,7,16,8
	dc.b	0,151,53,10,26,21,23,6,46,14,9,17,29,5,30,59,32,15,5,6,21,31,24,5
	dc.b	9,12,19,5,26,5,5,38,34,15,28,7,8,15,27,19,17,15,26,7,22,14,13,12
	dc.b	15,22,19,12,9,10,4,20,19,5,19,5,14,16,16,12,21,19,12,9,10,4,20,19
	dc.b	5,15,15,10,23,17,17,8,18,8,18,8,16,17,10,15,16,12,15,22,19,12,7,10
	dc.b	4,20,19,17,5,19,5,14,17,16,12,21,19,12,7,10,4,20,19,17,5,19,18,12
	dc.b	5,10,17,17,11,17,17,8,16,17,12,16,17,8,11,7,10,4,15,5,13,17,17,17
	dc.b	12,5,10,17,17,17,11,17,17,17,8,16,17,17,12,16,17,17,8,11,7,10,4,15
	dc.b	5,10,14,12,15,22,19,8,10,4,20,19,5,19,5,14,17,16,12,21,19,8,10,4
	dc.b	20,19,5,8,10,10,8,7,10,4,15,5,7,10,10,8,7,10,4,15,17,15,18,3
	dc.b	12,13,50,24,22,8,11,13,6,29,37,13,8,9,16,4,32,15,59,18,5,3,16,22
	dc.b	16,13,9,9,16,11,4,10,15,13,13,16,4,13,11,4,5,15,8,54,6,51,17,64
	dc.b	14,99,165,67,62,98,8,18,16,7,35,17,9,14,10,22,12,5,53,9,22,15,10,26
	dc.b	74,93,34,27,17,17,17,25,17,9,14,18,12,20,19,17,17,17,25,24,17,9,9,13
	dc.b	16,12,20,18,36,20,4,13,8,15,18,21,24,12,13,16,9,14,69,24,15,52,53,18
	dc.b	80,99,16,13,31,15,22,23,21,17,17,17,25,10,15,89,28,18,31,19,9,24,17,17
	dc.b	17,40,24,10,22,5,16,37,90,19,10,19,17,17,17,25,27,15,8,24,23,22,7,90
	dc.b	19,10,19,17,17,17,25,23,21,15,8,24,22,31,8,4,8,16,21,16,8,29,16,8
	dc.b	29,16,8,4,13,4,60,26,3,9,46,40,53,63,97,17,9,24,17,17,17,40,24,40
	dc.b	5,5,16,31,15,26,90,19,10,19,17,17,17,25,23,21,15,8,24,22,30,26,5,5
	dc.b	24,15,12,15,15,5,15,4,8,5,7,67,9,18,30,18,16,15,25,12,22,19,18,24
	dc.b	12,22,20,22,19,43,11,8,17,13,22,21,15,20,17,19,9,22,9,18,33,18,16,15
	dc.b	26,12,21,19,18,25,12,21,20,21,19,43,8,18,12,5,73,71,38,23,31,5,41,71
	dc.b	38,23,31,5,141,11,30,31,5,153,13,5,9,13,5,20,5,20,5,20,5,138,13,5
	dc.b	9,13,5,20,5,20,5,15,8,3,7,17,36,18,31,38,8,44,8,18,8,6,14,14
	dc.b	16,8,23,18,8,6,15,72,17,8,16,8,16,8,10,17,16,17,33,8,23,8,15,10
	dc.b	28,7,16,8,4,20,8,7,25,18,28,8,9,33,8,16,8,17,15,14,16,19,28,28
	dc.b	16,19,25,16,19,28,16,22,8,26,12,8,4,23,26,12,8,4,15,14,13,12,11,11
	dc.b	4,17,4,19,15,16,19,24,16,19,8,4,28,8,13,12,19,9,6,20,15,6,10,14
	dc.b	9,4,8,7,14,4,7,33,15,36,63,8,90,118,8,30,28,3,19,3,5,16,18,8
	dc.b	4,20,8,4,20,8,4,12,65,17,58,17,64,16,111,8,17,13,11,4,12,45,27,36
	dc.b	16,17,7,16,17,18,14,20,11,10,15,8,19,17,14,8,20,8,4,8,45,75,238,4
	dc.b	42,4,26,26,33,34,30,31,40,24,9,17,24,17,8,7,14,35,28,23,20,20,5,8
	dc.b	7,14,4,16,47,5,3,10,8,21,14,41,57,21,17,17,17,25,18,18,9,20,17,17
	dc.b	17,17,9,26,24,14,10,25,23,15,47,24,17,17,17,17,8,9,37,17,17,17,28,16
	dc.b	17,54,21,24,28,20,21,4,8,43,20,17,17,12,8,16,17,7,16,16,16,19,16,16
	dc.b	19,8,4,11,6,16,16,14,15,8,9,12,20,5,40,13,6,16,17,17,17,8,11,16
	dc.b	20,17,17,56,9,15,17,17,20,17,9,11,16,23,7,16,12,16,16,9,19,12,16,16
	dc.b	9,4,8,16,16,16,19,8,4,8,16,16,16,7,16,19,17,8,4,11,5,16,16,15
	dc.b	13,4,11,4,8,8,111,15,16,9,26,23,15,23,17,17,17,17,17,21,17,17,41,17
	dc.b	17,17,17,17,17,17,17,17,5,25,7,13,4,12,4,18,16,7,21,4,3,16,8,16
	dc.b	33,16,36,20,35,8,29,16,8,32,16,36,20,35,8,4,25,7,7,9,17,26,7,29
	dc.b	17,21,12,6,22,7,11,20,16,7,14,4,29,3,22,7,16,19,8,4,16,16,14,8
	dc.b	4,22,3,6,4,10,3,6,4,10,3,6,4,10,3,6,4,10,16,7,3,6,4,10
	dc.b	3,17,16,49,8,9,10,20,16,18,32,30,18,19,14,15,47,42,8,4,10,49,15,16
	dc.b	8,4,21,8,4,26,6,4,10,14,17,16,8,16,5,26,8,12,24,42,31,8,4,26
	dc.b	8,4,3,7,16,17,8,4,30,16,55,31,53,16,16,11,4,11,4,22,4,24,16,7
	dc.b	4,8,25,17,7,26,17,7,16,8,4,11,16,17,17,17,16,16,7,37,17,17,17,17
	dc.b	17,17,17,17,16,16,32,16,19,7,4,32,17,7,6,15,17,7,15,19,9,6,15,19
	dc.b	28,16,33,20,26,8,4,11,4,55,40,58,16,17,7,16,17,22,12,12,15,18,8,4
	dc.b	12,16,10,9,9,9,9,11,19,13,9,4,20,35,27,13,21,7,21,13,16,8,4,10
	dc.b	16,8,4,28,4,11,4,21,14,15,7,15,16,15,19,7,16,8,4,21,46,8,16,17
	dc.b	22,9,12,27,3,23,6,15,6,6,3,16,7,16,17,16,7,16,14,16,7,16,22,17
	dc.b	17,17,7,22,16,7,16,7,16,12,16,15,16,7,16,9,8,14,4,12,4,12,4,12
	dc.b	4,15,4,15,4,15,4,15,4,20,9,4,26,4,14,4,14,4,3,16,7,16,7,16
	dc.b	16,4,5,28,16,22,30,16,22,7,16,18,8,4,26,4,11,16,7,16,8,4,3,16
	dc.b	7,16,7,16,8,4,11,16,7,52,15,29,7,20,9,20,17,15,20,23,12,8,14,8
	dc.b	14,23,11,17,27,17,16,7,14,19,16,20,12,9,13,7,13,5,9,3,21,12,3,3
	dc.b	16,16,16,19,8,4,13,14,15,16,8,12,23,28,28,3,19,9,16,37,16,19,16,16
	dc.b	19,8,4,19,3,9,16,7,16,8,4,9,16,8,4,9,16,7,16,8,4,9,16,8
	dc.b	4,9,16,8,4,9,16,8,4,9,16,8,4,12,4,11,5,16,18,8,20,8,4,5
	dc.b	21,14,15,7,14,15,8,6,8,4,5,12,4,12,4,24,9,4,12,4,12,4,9,16
	dc.b	8,4,13,18,5,16,8,12,9,18,5,16,16,4,5,16,8,4,9,18,5,16,8,4
	dc.b	30,8,40,12,4,12,14,9,15,18,21,9,15,18,8,4,12,4,12,4,33,28,6,4
	dc.b	9,41,28,3,20,9,4,97,5,42,3,16,8,4,11,3,11,9,19,16,10,5,16,12
	dc.b	10,14,13,26,15,17,21,17,17,48,35,30,14,18,17,17,22,17,37,8,16,17,8,16
	dc.b	17,8,16,17,17,8,7,26,19,18,8,16,17,8,16,17,17,8,7,6,26,19,6,9
	dc.b	4,12,14,16,12,19,20,17,17,8,4,12,5,16,16,16,12,19,14,19,17,8,4,19
	dc.b	16,34,14,9,4,30,10,4,28,7,11,15,17,10,4,12,8,17,12,17,10,11,100,77
	dc.b	21,22,8,0,0,90,21,21,18,15,17,17,17,15,8,33,21,8,14,8,14,21,21,21
	dc.b	10,15,17,9,15,17,17,15,8,230,65,94,14,92,104,34,20,23,12,29,19,35,7,55
	dc.b	42,17,10,20,46,24,15,16,24,25,11,28,132,37,10,61,15,5,10,72,9,21,24,18
	dc.b	41,27,17,21,20,18,22,18,10,8,4,10,19,18,15,8,4,10,44,23,25,10,8,8
	dc.b	22,16,22,9,21,16,33,17,25,17,21,23,22,83,5,58,8,18,52,8,6,13,99,8
	dc.b	27,21,16,8,12,52,8,26,5,58,8,64,52,8,6,13,99,8,37,8,27,21,16,8
	dc.b	7,14,59,57,8,27,21,16,8,43,8,3,57,8,27,21,16,8,6,18,17,11,12,42
	dc.b	8,48,17,21,8,20,5,58,8,6,13,20,60,8,76,17,21,8,47,23,33,17,29,18
	dc.b	26,15,10,58,15,15,15,15,15,10,8,8,22,12,22,17,19,8,18,16,14,90,21,17
	dc.b	25,20,11,36,4,17,9,34,19,41,9,24,9,34,19,17,21,9,4,9,35,4,17,23
	dc.b	9,4,9,11,15,5,10,15,5,19,4,17,23,8,7,9,7,13,14,9,42,12,25,15
	dc.b	5,6,13,25,17,20,11,5,14,13,4,14,4,13,4,14,4,14,4,14,4,13,4,14
	dc.b	4,14,4,14,4,14,4,13,4,14,4,14,4,15,4,14,4,14,4,13,4,14,4,15
	dc.b	4,13,4,14,4,15,4,14,4,14,4,15,4,15,4,15,4,15,4,15,4,15,4,15
	dc.b	4,3,15,7,14,7,11,15,17,5,14,31,15,5,3,96,33,33,35,30,10,7,11,5
	dc.b	15,14,7,11,11,17,12,5,10,9,11,6,48,22,12,10,7,11,12,8,11,12,17,8
	dc.b	8,16,12,7,11,7,11,17,12,8,11,5,4,7,4,54,36,12,7,4,15,7,4,7
	dc.b	10,4,18,24,25,17,9,16,13,11,11,8,16,22,8,18,8,16,10,16,12,4,9,4
	dc.b	18,24,8,16,10,16,7,13,13,10,22,12,18,16,11,13,20,16,11,13,20,16,12,14
	dc.b	18,16,6,12,21,5,15,7,13,14,9,22,12,18,16,12,14,18,16,6,12,21,5,4
	dc.b	26,18,26,57,26,23,20,9,21,127,27,33,37,33,24,14,17,39,17,19,18,14,8,21
	dc.b	38,23,19,15,21,14,7,12,21,14,7,29,20,17,8,4,6,20,17,16,26,13,7,16
	dc.b	8,21,13,10,18,17,25,24,16,4,13,20,8,4,8,91,24,17,25,24,25,15,14,21
	dc.b	56,18,17,8,16,18,8,16,18,8,22,18,15,13,20,57,16,8,4,10,32,20,13,12
	dc.b	13,4,8,66,12,12,12,12,12,12,12,12,4,8,38,12,12,12,12,4,8,15,39,12
	dc.b	9,4,8,30,12,8,29,23,21,23,21,22,17,23,39,20,13,12,12,12,4,8,16,20
	dc.b	8,4,8,16,20,8,4,8,102,20,13,12,12,12,13,13,13,13,13,13,13,13,4,8
	dc.b	15,32,19,8,4,8,15,20,8,4,17,8,4,10,16,8,11,9,30,14,26,43,14,42
	dc.b	19,17,22,49,14,27,28,5,39,28,17,11,19,25,29,17,29,11,5,19,15,23,17,8
	dc.b	16,17,8,4,10,88,15,12,22,23,9,7,16,19,8,13,25,8,18,25,8,18,9,16
	dc.b	19,25,71,15,12,5,18,17,9,7,16,19,8,13,22,19,8,18,25,40,20,12,12,12
	dc.b	4,9,16,20,8,4,8,18,39,21,17,8,16,5,21,8,4,10,16,4,17,23,17,8
	dc.b	4,8,16,4,17,5,19,23,8,4,8,89,18,19,20,45,16,12,70,20,19,9,6,48
	dc.b	20,15,17,8,4,10,21,41,18,15,5,21,8,4,10,12,22,17,14,7,16,19,12,8
	dc.b	16,12,26,3,12,22,17,14,9,16,5,27,4,17,26,7,11,14,15,9,17,4,7,7
	dc.b	12,4,7,7,9,43,19,16,17,17,17,17,8,16,17,8,11,8,16,17,9,16,12,59
	dc.b	16,13,17,65,17,20,25,20,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15,15
	dc.b	15,15,15,15,4,9,16,4,17,23,8,4,8,27,81,20,17,16,16,16,14,16,16,4
	dc.b	9,30,20,5,22,11,4,9,22,23,23,23,9,16,20,8,4,8,16,20,8,4,8,16
	dc.b	20,8,4,8,16,20,8,4,8,11,14,5,18,15,10,8,8,4,20,17,8,11,29,26
	dc.b	38,12,8,7,16,8,16,26,21,12,8,16,17,8,18,8,16,5,9,0,0,0,0,89
	dc.b	14,133,30,84,69,15,22,66,24,33,17,31,22,22,21,22,53,17,17,22,17,17,70,24
	dc.b	0,0,226,17,124,17,41,11,4,38,11,4,38,36,51,42,7,57,36,51,42,7,57,36
	dc.b	51,42,7,57,36,51,42,7,90,41,40,20,4,35,21,4,54,21,4,57,33,4,51,4
	dc.b	17,4,57,33,4,35,4,14,4,57,44,4,17,4,57,27,27,7,41,27,4,30,4,24
	dc.b	4,17,4,57,33,4,30,4,17,4,57,27,27,7,43,36,4,30,4,24,4,17,4,41
	dc.b	47,46,18,10,3,32,9,10,3,32,9,10,3,32,9,10,3,6,8,49,11,4,28,67
	dc.b	81,9,26,9,4,45,15,4,21,4,64,15,4,21,4,64,15,4,21,4,64,15,4,21
	dc.b	4,76,73,49,51,19,32,17,32,19,30,19,44,16,33,19,30,18,50,6,48,6,40,14
	dc.b	32,12,13,12,30,18,8,14,32,12,13,57,27,22,22,22,8,27,22,22,22,22,22,22
	dc.b	49,4,48,4,48,4,48,4,48,4,48,4,48,4,48,4,48,4,27,6,0,83,7,11
	dc.b	103,20,20,20,19,19,19,19,19,19,24,22,22,22,19,21,19,21,21,19,28,22,22,22
	dc.b	19,21,19,21,21,19,26,24,24,24,19,23,19,23,23,19,76,20,20,20,19,19,19,19
	dc.b	19,19,24,22,22,22,19,21,19,21,21,19,28,22,22,22,19,21,19,21,21,19,26,24
	dc.b	24,24,19,23,19,23,23,19,89,73,20,20,20,17,19,17,17,24,22,22,22,17,21,17
	dc.b	20,55,21,21,21,18,20,18,18,20,18,25,23,23,23,18,22,18,20,22,18,55,21,21
	dc.b	21,18,20,18,18,20,18,25,23,23,23,18,22,18,20,22,18,56,16,21,9,20,21,18
	dc.b	20,18,18,20,18,24,18,23,9,22,23,18,22,18,20,22,18,55,21,21,21,18,20,18
	dc.b	18,20,18,25,23,23,23,18,22,18,20,22,18,56,16,21,9,20,21,18,20,18,18,20
	dc.b	18,24,18,23,9,22,23,18,22,18,20,22,18,55,21,21,21,18,20,18,18,20,18,25
	dc.b	23,23,23,18,22,18,20,22,18,91,51,12,25,13,16,16,13,0,168,201,38,241,10,22
	dc.b	10,57,172,0,97,53,6,29,12,3,6,41,4,3,69,55,3,98,40,3,37,55,3,39
	dc.b	53,6,41,3,6,54,3,250,58,169,34,57,31,0
relocations_end:

block9:
	dc.b	'~',$1d,$e0,'GL2',$17,$03,$00,'AT@`',$c9,'m',$00
	dc.b	$00,$ff,$00,$00,$00,$00,$00,$c0,'g@',$08,'@',$00,$02,$91,$00
	dc.b	'` ',$13,$04,$0c,$00,$00,$00
block9_end:
data_end:

	end
