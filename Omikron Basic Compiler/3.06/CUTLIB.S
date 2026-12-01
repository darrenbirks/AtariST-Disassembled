; CUTLIB.PRG  -  the CUTLIB of OMIKRON.BASIC Compiler V3.06
;
; Devpac source of the linker, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives CUTLIB.PRG
; byte for byte, its relocation list included:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o CUTLIB.PRG CUTLIB.S
;
; (-Fbin: the program's header is written in the source.  The program is marked as needing no relocation by
; GEMDOS, the word $ffff ending its header, which -Ftos does not write: its code is relocated by the runtime.)
;
; Its programs load BASLIB_3 (OMIKRON.BASLIB 3.05).
;
; CUTLIB links the runtime library into a program the compiler wrote, keeping only the routines the program
; calls, so that it runs without loading the library.  It is a compiled Omikron BASIC program
; too, laid out as COMPILER.PRG is (its start-up loads BASLIB_3).
;
; Names, descriptions and variable names carried from the routines whose code matches in: 4.08E (1).

; Some of the compiled program's variables, as offsets from a6 (the variables are reached as d16(a6)).
ptr	equ	-$8000				; byte pointer (copying the path); VAL of the -nnn option
drive	equ	-$7ffc				; drive number (0 = A)
i	equ	-$7ff8				; loop counter; LOCAL j of mark_piece_needed
piece	equ	-$7ff4				; parameter: piece number (mark_piece_needed, ask_option_piece) / error code (check_tos_error)
is_compiled	equ	-$7ff0			; true when running compiled (LPEEK(SEGPTR+$14)=0): read the command line
basepage	equ	-$7fec			; address of the basepage
cut_start	equ	-$7fe8			; first word of the $9C0-word block cut out of the library
mode	equ	-$7fe4				; parameter: Fopen / Fseek mode
piece_count	equ	-$7fe0			; number of $FFFF-terminated lists in BASLIB.REQ
pos	equ	-$7fdc				; INSTR position / separator offset; parameter: Fseek offset, Fread/Fwrite buffer
noinf_flag	equ	-$7fd8			; 1 when -NOINF was given (piece $13F left out)
new_count	equ	-$7fd4			; word counter of the linked library
w	equ	-$7fd0				; word index in lib%() while relinking
count	equ	-$7fcc				; parameter: file name address (Fopen/Fcreate) or byte count (Fread/Fwrite; returned)
handle	equ	-$7fc8				; parameter: file handle (returned by fopen/fcreate, cleared by fclose)
result	equ	-$7fc4				; GEMDOS result; branch displacement while relinking
prg_handle	equ	-$7fc0			; handle of the program file (name.prg)
length	equ	-$7fbc				; old name$ length; linked length in bytes; bytes read in a block
written	equ	-$7fb8				; bytes written in a block
fsel_result	equ	-$7fb4			; FILESELECT result; also a loop counter
prg_name_mem	equ	-$7fb0			; C string name$+".prg" (MEMORY)
buffer	equ	-$7fac				; 60000-byte work buffer (MEMORY): paths, headers, screen save
new_disp	equ	-$7fa8			; recomputed branch displacement
tmp_name_mem	equ	-$7fa4			; C string name$+".tmp" (MEMORY)
tmp_handle	equ	-$7fa0			; handle of name.tmp
lib_text_len	equ	-$7f9c			; text length of BASLIB_3 (header words 1-2)
input_key	equ	-$7f98			; INPUT USING result (scan code in bits 16-23)
force_pieces	equ	-$7f94			; option -nnn: pieces 0..nnn are always linked (-1 = none)
a_str	equ	-$7f90				; directory part of the name; answer of the J/N questions
path_str	equ	-$7f8a			; current drive and path ("X:\...\")
mask_str	equ	-$7f84			; path$+"*.PRG" for FILESELECT
extra_str	equ	-$7f7e			; comma-separated list of further programs
extra_name_str	equ	-$7f78			; the next name taken from extra$
extra_name_len	equ	-$7f74			; LEN(extra_name$)
lib_dir_str	equ	-$7f72			; directory of BASLIB_3/.REQ/.REL ("", "c:\" or "a:\")
name_str	equ	-$7f6c			; program name (command line / file selector)
name_len	equ	-$7f68			; LEN(name$) (length word of name$)
s_str	equ	-$7f66				; string parameter (fn_trim$, read_program_requirements, ask_option_piece)
s_len	equ	-$7f62				; LEN(s$)
options_str	equ	-$7f60			; the 3 J/N letters of a " -XYZ" option
options_len	equ	-$7f5c			; LEN(options$)
req_arr	equ	-$7f5a				; BASLIB.REQ: per piece the pieces it needs, $FFFF-terminated (word array)
lib_arr	equ	-$7f56				; BASLIB_3 loaded as words; compacted in place into the linked library
neededL_arr	equ	-$7f52			; flag per piece: linked in
piece_startL_arr	equ	-$7f4e		; index in req%() where each piece's list starts
rel_arr	equ	-$7f4a				; BASLIB.REL: per library word its piece (bits 0-11); bit 15 = pc-relative
newpos_arr	equ	-$7f46			; per library word its word index in the linked library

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
	dc.l	$70
	dc.l	$36
	dc.l	$18
	dc.l	block9_end-block9		; block 9
	dc.l	$28ee				; the offset in the code after END
	dc.w	$0001,$3846			; flags; the serial number of the compiler copy

code:

;------------------------------------------------------------------------------
; Main program start: cursor off (ESC f), buffer = MEMORY(60000) (-$7fac),
; force_pieces = -1 (no pieces forced by a -nnn option).
;------------------------------------------------------------------------------
line_0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	tst.l	d0
	beq.w	line_2
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$ea60,d0			; 60000-byte work buffer
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	move.l	d0,buffer(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-1,d0
	move.l	d0,force_pieces(a6)

;------------------------------------------------------------------------------
; Current drive (Dgetdrv) and its path (Dgetpath into the buffer) -> path$ = "X:" + path + "\".
;------------------------------------------------------------------------------
line_4:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, GEMDOS 25 Dgetdrv
	addq.l	#2,sp
	move.l	d0,drive(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),ptr(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	ptr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	ptr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0				; GEMDOS 71 Dgetpath
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,result(a6)

line_5:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	drive(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l000b2:
	move.l	ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l00102
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,ptr(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l000b2
.l00102:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; is_compiled = (LPEEK(SEGPTR+$14) = 0). When running compiled, the command line
; (basepage+$80: length byte, then the text) is read in upper case into name$ and trimmed.
;------------------------------------------------------------------------------
line_6:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,is_compiled(a6)

line_7:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	is_compiled(a6),d0
	tst.l	d0
	beq.w	select_program

line_8:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0, SEGPTR+$40: the basepage
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,basepage(a6)

line_9:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	move.l	basepage(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0, basepage+$80: command line
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l001dc
.l00190:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	basepage(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	add.l	i(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l001dc:
	cmp.l	(sp),d0
	ble.w	.l00190
	addq.l	#4,sp

line_10:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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

;------------------------------------------------------------------------------
; Loop over the trailing options of the command line until name$ no longer gets shorter.
;------------------------------------------------------------------------------
line_11:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

parse_options_loop:
	move.l	$6c(a5),$68(a5)

line_12:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	move.l	d0,length(a6)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; Option " -NOINF" at the end: removed from name$, noinf_flag = 1 (piece $13F is then not linked in).
;------------------------------------------------------------------------------
line_13:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#7,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l0023e
	moveq	#0,d0
.l0023e:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	7,' -NOINF'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_14
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#7,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,noinf_flag(a6)

;------------------------------------------------------------------------------
; GOSUB the " -XYZ" J/N option parser (line_144) and the " -nnn" number option parser (line_138).
;------------------------------------------------------------------------------
line_14:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_144-code).l

line_15:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_138-code).l

line_16:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	cmp.l	length(a6),d0
	bne.w	parse_options_loop
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; A comma in name$: everything after it (plus a trailing ",") goes to extra$, the list of
; further compiled programs whose library needs are also taken into account.
;------------------------------------------------------------------------------
line_17:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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
	move.l	pos(a6),d0
	tst.l	d0
	beq.w	line_18
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	extra_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_18:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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

;------------------------------------------------------------------------------
; Splits name$ at the last "\" or ":": dir$ (-$7f90) = the directory part, name$ = the file name.
;------------------------------------------------------------------------------
line_19:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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
	lea	name_str(a6),a1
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
	ble.s	.l003fa
	move.l	d1,d0
.l003fa:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_20:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	name_len(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l00442
	moveq	#0,d0
.l00442:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; dir$ starts with "X:": drive = that letter, path$ = that drive's current path (Dgetpath).
;------------------------------------------------------------------------------
line_21:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l00476
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l00476
	clr.w	d3
.l00476:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l0047e
	move.w	d0,d3
.l0047e:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_26

line_22:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,drive(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d0
	moveq	#-1,d1
	lea	a_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_23:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),ptr(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	drive(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	ptr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	ptr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,result(a6)

line_24:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	drive(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l00530:
	move.l	ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l00580
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,ptr(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l00530
.l00580:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_25:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; dir$ starts with "\": path$ = the drive's root only. Then path$ = path$ + dir$.
;------------------------------------------------------------------------------
line_26:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	moveq	#1,d0
	lea	a_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_27
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	moveq	#1,d0
	lea	path_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#2,d0
	moveq	#-1,d1
	lea	a_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_27:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_28:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Mouse on/off; the program to link is chosen from here on (also the entry when not compiled).
;------------------------------------------------------------------------------
select_program:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)

line_29:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	5,'*.PRG'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	mask_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; No name given: FILESELECT with mask$ = path$+"*.PRG" (fsel_result in -$7fb4); else fsel_result = 1.
;------------------------------------------------------------------------------
line_30:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	tst.l	d0
	bne.w	.l006be
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	mask_str(a6),a0
	lea	name_str(a6),a1
	jsr	$169c(a5)			; rt_fileselect: FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 = exit button (0 = Cancel)
	move.l	d0,fsel_result(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	bra.w	line_31
.l006be:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,fsel_result(a6)

;------------------------------------------------------------------------------
; END when the selector was cancelled or no name was chosen.
;------------------------------------------------------------------------------
line_31:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	cmp.l	fsel_result(a6),d1
	sne	d1
	moveq	#0,d0
	move.w	name_len(a6),d0
	tst.l	d0
	seq	d0
	or.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_32
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

;------------------------------------------------------------------------------
; With an extension: ".PRG" is removed; any other extension prints
; "Only .PRG files can be processed!", waits for a key and ENDs.
;------------------------------------------------------------------------------
line_32:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'.'
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_39

line_33:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#4,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l0073a
	moveq	#0,d0
.l0073a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_36

line_34:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_35:
	bra.w	line_38

line_36:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	47,$07,$1b,'l? Nur .PRG-Dateien k',$94,'nnen bearbeitet werden!'
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_37:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_38:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; name$ = the directory part of mask$ + name$ (full name without extension).
;------------------------------------------------------------------------------
line_39:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	mask_str(a6),a1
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
	lea	mask_str(a6),a1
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
	ble.s	.l0084c
	move.l	d1,d0
.l0084c:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_40:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	-$7f80(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	mask_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; prg_name_mem / tmp_name_mem = MEMORY copies (C strings) of name$+".prg" and name$+".tmp".
;------------------------------------------------------------------------------
line_41:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,prg_name_mem(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,tmp_name_mem(a6)
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; DIM req%(1600) (BASLIB.REQ), needed%L(1000) (flag per library piece), piece_start%L(1000).
;------------------------------------------------------------------------------
line_42:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$80a6,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80ae,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80b2,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Looks for BASLIB.REQ in the current directory (OPEN "I"); when missing (EOF),
; lib_dir$ = "c:\" if drive C exists (_drvbits bit 2), else "a:\".
;------------------------------------------------------------------------------
line_43:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.req',$00
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; rt_open: OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left out); unknown mode -> ERROR 54

line_44:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$151c(a5)			; rt_eof: EOF(channel d0): d0 = -1 at the end of file, else 0; not open -> ERROR 56
	tst.l	d0
	beq.w	line_47

line_45:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	$4c2.l,d1			; _drvbits: bit 2 = drive C
	moveq	#4,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	.l009a6
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'c:\'
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	line_46
.l009a6:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'a:\'
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_46:
	bra.w	close_req_probe

line_47:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_48:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; CLOSE 1 after the BASLIB.REQ probe.
;------------------------------------------------------------------------------
close_req_probe:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$14a8(a5)			; rt_close: CLOSE channel d0 (0: all channels 1-16)

;------------------------------------------------------------------------------
; BLOAD lib_dir$+"baslib.req" into req%().
;------------------------------------------------------------------------------
line_49:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.req',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	req_arr(a6),a0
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
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; Scans req%(): every $FFFF ends a piece's list; piece_start%(++piece_count) = index after it.
;------------------------------------------------------------------------------
line_50:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,i(a6)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	piece_scan_loop_test

line_51:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	req_arr(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_52				; $FFFF ends a piece's list
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,piece_count(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	movea.l	piece_startL_arr(a6),a2
	move.l	piece_count(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)

line_52:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)

;------------------------------------------------------------------------------
; FOR test of the req%() scan.
;------------------------------------------------------------------------------
piece_scan_loop_test:
	cmp.l	(sp),d0
	ble.w	line_51
	addq.l	#4,sp

;------------------------------------------------------------------------------
; DIM lib%(25000) (the library code), rel%(25000) (BASLIB.REL), newpos%(25000).
;------------------------------------------------------------------------------
line_53:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80aa,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80b6,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80ba,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

;------------------------------------------------------------------------------
; BLOAD lib_dir$+"baslib_3" into lib%().
;------------------------------------------------------------------------------
line_54:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,'baslib_3',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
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
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; BLOAD lib_dir$+"baslib.rel" into rel%() from word 14 on (after the 28-byte program header).
;------------------------------------------------------------------------------
line_55:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.rel',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	rel_arr(a6),a0
	move.l	a0,d3
	movea.l	d3,a0
	move.l	(a0),d3
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d3,d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2, rel%() from word 14 on
	jsr	$16b8(a5)			; rt_bload: BLOAD name d0/d1, address d2: reads the whole file to the address
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; rel%(0..13) = $140: the program header words belong to the core piece $140.
;------------------------------------------------------------------------------
line_56:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,i(a6)
	moveq	#13,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00bb8
.l00b96:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	rel_arr(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00bb8:
	cmp.l	(sp),d0
	ble.w	.l00b96
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Marks the pieces needed by the main program (its library table).
;------------------------------------------------------------------------------
line_57:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(read_program_requirements-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_58:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Loop over extra$: takes the next name (up to the comma), trims it and, when not empty,
; marks the pieces that program needs too.
;------------------------------------------------------------------------------
next_extra_program:
	moveq	#0,d0
	move.w	-$7f7a(a6),d0
	tst.l	d0
	beq.w	line_62

line_59:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	extra_str(a6),a1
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
	lea	extra_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	extra_name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	extra_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	extra_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_60:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	extra_name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	lib_dir_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	extra_name_len(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_61
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	extra_name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(read_program_requirements-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_61:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	next_extra_program

;------------------------------------------------------------------------------
; The core piece $140 is always needed.
;------------------------------------------------------------------------------
line_62:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$140,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Pieces 0..force_pieces (option -nnn) are always linked in.
;------------------------------------------------------------------------------
line_63:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,fsel_result(a6)
	move.l	force_pieces(a6),d0
	move.l	d0,-(sp)
	move.l	fsel_result(a6),d0
	bra.w	.l00d0a
.l00cec:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),d0
	addq.l	#1,d0
	move.l	d0,fsel_result(a6)
.l00d0a:
	cmp.l	(sp),d0
	ble.w	.l00cec
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Options given as " -XYZ": for each of the 3 letters that is "J", piece $141/$142/$143 is needed.
;------------------------------------------------------------------------------
line_64:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	options_len(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_67

line_65:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#3,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00daa
.l00d3e:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	options_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	move.w	d1,d3
	move.l	d0,d2
	move.l	i(a6),d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l00d64
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l00d64
	clr.w	d3
.l00d64:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l00d6c
	move.w	d0,d3
.l00d6c:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l00d96
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l00d96:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00daa:
	cmp.l	(sp),d0
	ble.w	.l00d3e
	addq.l	#4,sp

line_66:
	bra.w	line_73

;------------------------------------------------------------------------------
; Otherwise the questions are asked: Ctrl-C break allowed (piece $141), character input
; through OMIKRON.BASIC ($142), character output through OMIKRON.BASIC ($143). HELP explains them.
;------------------------------------------------------------------------------
line_67:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#24,d0
	moveq	#10,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	20,'Hilfe: [HELP]-Taste!',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	$6c(a5),$68(a5)

line_68:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#21,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	$6c(a5),$68(a5)

line_69:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Unterbrechen mit Ctrl-C erlaubt   (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$141,-(sp)			; piece $141: Ctrl-C break
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_70:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Zeicheneingabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$142,-(sp)			; piece $142: character input
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_71:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	39,'Zeichenausgabe ',$81,'ber OMIKRON.BASIC (J/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$143,-(sp)			; piece $143: character output
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_72:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Without -NOINF, piece $13F is linked in as well.
;------------------------------------------------------------------------------
line_73:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	noinf_flag(a6)
	bne.w	line_74
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$13f,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

;------------------------------------------------------------------------------
; lib_text_len = the library's text length (header words 1-2). Computes newpos%(i) for every
; word: its word index in the linked library (counting only words whose piece rel%(i) and $FFF is needed).
;------------------------------------------------------------------------------
line_74:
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
	move.l	d0,lib_text_len(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,new_count(a6)

line_75:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,w(a6)
	move.l	lib_text_len(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00f58
	divs.w	d1,d0
	bvs.s	.l00f58
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00f60
.l00f58:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00f60:
	move.l	d0,-(sp)
	move.l	w(a6),d0
	bra.w	newpos_loop_test

line_76:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	new_count(a6),d0
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	rel_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	#$fff,d0			; piece number = rel and $FFF
	and.l	d1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	beq.w	line_77
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	addq.l	#1,new_count(a6)

line_77:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	w(a6),d0
	addq.l	#1,d0
	move.l	d0,w(a6)

;------------------------------------------------------------------------------
; FOR test of the newpos%() loop.
;------------------------------------------------------------------------------
newpos_loop_test:
	cmp.l	(sp),d0
	ble.w	line_76
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Compacts lib%() in place: each kept word is moved to newpos%(i); words flagged pc-relative
; in rel%() (bit 15) get their displacement recalculated from newpos%().
;------------------------------------------------------------------------------
line_78:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,w(a6)
	move.l	lib_text_len(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l01000
	divs.w	d1,d0
	bvs.s	.l01000
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l01008
.l01000:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l01008:
	move.l	d0,-(sp)
	move.l	w(a6),d0
	bra.w	relink_loop_test

line_79:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	line_100

line_80:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	rel_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	line_97

;------------------------------------------------------------------------------
; pc-relative Bcc/BRA/BSR ($6xxx): an 8-bit displacement is recomputed; 0 means a 16-bit one (B16).
;------------------------------------------------------------------------------
line_81:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0
	subq.l	#6,d0				; $6xxx = Bcc/BRA/BSR
	bne.w	line_92

line_82:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,result(a6)

line_83:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	result(a6)
	bne.w	line_84
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(B16-code).l

line_84:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#127,d0
	cmp.l	result(a6),d0
	bge.w	line_85
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	subi.l	#$100,result(a6)

;------------------------------------------------------------------------------
; New displacement = (newpos(target) - newpos(i+1)) * 2.
;------------------------------------------------------------------------------
line_85:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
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
	bne.s	.l0110e
	divs.w	d1,d0
	bvs.s	.l0110e
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l01116
.l0110e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l01116:
	move.l	d0,d1
	move.l	w(a6),d0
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
	move.l	d0,new_disp(a6)

line_86:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	new_disp(a6)
	bne.w	line_89

;------------------------------------------------------------------------------
; New displacement 0 (branch to the next instruction): replaced by NOP ($4E71).
;------------------------------------------------------------------------------
line_87:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)			; $4E71 = NOP

line_88:
	bra.w	line_91

;------------------------------------------------------------------------------
; Writes the instruction word with the new 8-bit displacement.
;------------------------------------------------------------------------------
line_89:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	moveq	#-1,d1
	addq.b	#1,d1
	and.l	d0,d1
	move.l	new_disp(a6),d2
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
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
	bra.w	line_96

line_92:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Other pc-relative instruction / 16-bit Bcc: the opcode is copied and the displacement word
; that follows is recomputed: (newpos(i + disp\2) - newpos(i)) * 2.
;------------------------------------------------------------------------------
B16:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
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
	addq.l	#1,w(a6)

line_94:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,result(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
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
	bne.s	.l01258
	divs.w	d1,d0
	bvs.s	.l01258
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l01260
.l01258:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l01260:
	add.l	w(a6),d0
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
	move.l	w(a6),d0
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
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_96:
	bra.w	line_99

;------------------------------------------------------------------------------
; Ordinary word: copied to its new position.
;------------------------------------------------------------------------------
line_97:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a2
	move.l	w(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_arr(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	newpos_arr(a6),a2
	move.l	w(a6),d0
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
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_99:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_100:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	w(a6),d0
	addq.l	#1,d0
	move.l	d0,w(a6)

;------------------------------------------------------------------------------
; FOR test of the relink loop.
;------------------------------------------------------------------------------
relink_loop_test:
	cmp.l	(sp),d0
	ble.w	line_79
	addq.l	#4,sp

;------------------------------------------------------------------------------
; length = new word count * 2 (header included).
;------------------------------------------------------------------------------
line_101:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	new_count(a6),d0
	add.l	d0,d0
	move.l	d0,length(a6)

;------------------------------------------------------------------------------
; When a word among 14..16 was dropped (newpos%(17) = 16), $9C0 words ($1380 bytes) starting
; at word lib%(17)\2+17 are cut out of the linked library (seems to remove a table the dropped piece needed).
;------------------------------------------------------------------------------
line_102:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	newpos_arr(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	line_106

line_103:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	lib_arr(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l01344
	divs.w	d1,d0
	bvs.s	.l01344
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l0134c
.l01344:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l0134c:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,cut_start(a6)

line_104:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	cut_start(a6),d0
	move.l	d0,i(a6)
	move.l	new_count(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l013ae
.l01378:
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
.l013ae:
	cmp.l	(sp),d0
	ble.w	.l01378
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	subi.l	#$1380,length(a6)

line_105:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Writes the new text length (length - 28) into the header (words 1-2).
;------------------------------------------------------------------------------
line_106:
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
; Opens the program (name.prg) and creates name.tmp.
;------------------------------------------------------------------------------
line_107:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	prg_name_mem(a6),-(sp)
	jsr	(fopen_file-code).l
	addq.l	#8,sp
	move.l	(sp)+,prg_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	tmp_handle(a6),-(sp)
	move.l	tmp_name_mem(a6),-(sp)
	jsr	(fcreate_file-code).l
	addq.l	#4,sp
	move.l	(sp)+,tmp_handle(a6)

;------------------------------------------------------------------------------
; Reads the program's 28-byte header and skips its text segment (Fseek relative).
;------------------------------------------------------------------------------
line_108:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	lea	$c(sp),sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$1,-(sp)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fseek_file-code).l
	lea	$c(sp),sp

;------------------------------------------------------------------------------
; Copies the program's data length (header bytes 6..9) into the library header.
;------------------------------------------------------------------------------
line_109:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$6(a0)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_arr(a6),a0
	move.w	d0,$8(a0)

;------------------------------------------------------------------------------
; Writes header + linked library (length bytes from lib%(0)) to name.tmp.
;------------------------------------------------------------------------------
line_110:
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
	move.l	tmp_handle(a6),-(sp)
	jsr	(fwrite_file-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp

line_111:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Copies the rest of the program (data, relocation...) in 60000-byte blocks;
; a short write closes the files and raises ERROR 61.
;------------------------------------------------------------------------------
line_112:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$ea60,length(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	length(a6),-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp

line_113:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),written(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	written(a6),-(sp)
	move.l	tmp_handle(a6),-(sp)
	jsr	(fwrite_file-code).l
	addq.l	#4,sp
	move.l	(sp)+,written(a6)
	addq.l	#4,sp

line_114:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	length(a6),d0
	cmp.l	written(a6),d0
	beq.w	line_115
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(close_all_files-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#61,d0				; bytes written <> bytes read
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends

line_115:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	length(a6)
	bne.w	line_112

;------------------------------------------------------------------------------
; Closes both files.
;------------------------------------------------------------------------------
line_116:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	jsr	(fclose_file-code).l
	move.l	(sp)+,prg_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	tmp_handle(a6),-(sp)
	jsr	(fclose_file-code).l
	move.l	(sp)+,tmp_handle(a6)

;------------------------------------------------------------------------------
; Fdelete name.prg; on -36 (access denied) closes handles 6..32 and tries again.
;------------------------------------------------------------------------------
line_117:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_name_mem(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name_mem(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0				; GEMDOS 65 Fdelete
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	d0,result(a6)

line_118:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-36,d0				; -36 = access denied
	cmp.l	result(a6),d0
	bne.w	check_delete_result

line_119:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#6,d0
	move.l	d0,i(a6)
	moveq	#32,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l015e8
.l015c6:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0				; GEMDOS 62 Fclose
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l015e8:
	cmp.l	(sp),d0
	ble.w	.l015c6
	addq.l	#4,sp

line_120:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_name_mem(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name_mem(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	d0,result(a6)

line_121:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Checks the Fdelete result (check_tos_error).
;------------------------------------------------------------------------------
check_delete_result:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	result(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp

;------------------------------------------------------------------------------
; NAME name.tmp AS name.prg, END.
;------------------------------------------------------------------------------
line_122:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	movem.l	(sp)+,d2-d3
	jsr	$17b4(a5)			; rt_name_as: NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names -> ERROR 5, failure -> TOS error
	move.l	$6c(a5),$68(a5)

line_123:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_124:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

read_program_requirements_restore:
	lea	options_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; PROCEDURE read_program_requirements(prog$): adds ".PRG" when there is no extension, opens the
; program, skips header+text, reads $30 bytes, skips the data parts they give and reads the
; 40-byte library table at its end: a bitmap of pieces 0..$13F; every set bit -> mark_piece_needed.
; Prints "<name>: Library-Tabelle fehlt." and ENDs when the table is not 40 bytes.
;------------------------------------------------------------------------------
read_program_requirements:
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
	pea	read_program_requirements_restore(pc)
	move.l	$6c(a5),$68(a5)

line_125:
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
	ble.s	.l01718
	move.l	d1,d0
.l01718:
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_126:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d4
	move.w	s_len(a6),d4
	sub.l	pos(a6),d4
	addq.l	#2,d4
	lea	s_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'.'
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_127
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

line_127:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#0,d0
	move.w	s_len(a6),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l017cc
.l0179a:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	s_str(a6),a2
	move.l	i(a6),d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l017cc:
	cmp.l	(sp),d0
	ble.w	.l0179a
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)

line_128:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	buffer(a6),-(sp)
	jsr	(fopen_file-code).l
	addq.l	#8,sp
	move.l	(sp)+,prg_handle(a6)

line_129:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	lea	$c(sp),sp

line_130:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$1,-(sp)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fseek_file-code).l
	lea	$c(sp),sp

line_131:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	lea	$c(sp),sp

line_132:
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
	add.l	d3,d0
	add.l	d2,d0
	add.l	d1,d0
	move.l	d0,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fseek_file-code).l
	lea	$c(sp),sp

line_133:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,length(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	length(a6),-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	addq.l	#4,sp
	move.l	(sp)+,length(a6)
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	jsr	(fclose_file-code).l
	move.l	(sp)+,prg_handle(a6)

line_134:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#40,d0				; the table must be 40 bytes (320 piece bits)
	cmp.l	length(a6),d0
	beq.w	line_135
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
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

line_135:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,fsel_result(a6)
	move.l	#$13f,d0
	move.l	d0,-(sp)
	move.l	fsel_result(a6),d0
	bra.w	.l019ce
.l01980:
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
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l019c0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l019c0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),d0
	addq.l	#1,d0
	move.l	d0,fsel_result(a6)
.l019ce:
	cmp.l	(sp),d0
	ble.w	.l01980
	addq.l	#4,sp

line_136:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_137:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; GOSUB: option " -nnn" at the end of name$: force_pieces = VAL(nnn) when not 0,
; the option is removed from name$ and name$ trimmed.
;------------------------------------------------------------------------------
line_138:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l019f4
	moveq	#0,d0
.l019f4:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01a06
	move.w	d0,d3
.l01a06:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_142

line_139:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a2a
	moveq	#0,d0
.l01a2a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$154c(a5)			; rt_val: VAL of the string d0/d1: out d0/d1/d4 = double
	jsr	$1394(a5)			; rt_double_to_long: double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
	move.l	d0,ptr(a6)
	move.l	$6c(a5),$68(a5)

line_140:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),d0
	tst.l	d0
	beq.w	line_141
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),force_pieces(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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

line_141:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_142:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_143:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; GOSUB: option " -XYZ" at the end of name$ with X, Y, Z each one of jJnN:
; options$ = "XYZ" (answers to the 3 questions), the option is removed and name$ trimmed.
;------------------------------------------------------------------------------
line_144:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01ace
	moveq	#0,d0
.l01ace:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01ae0
	move.w	d0,d3
.l01ae0:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_151

line_145:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b12
	moveq	#0,d0
.l01b12:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b20
	move.w	d4,d1
.l01b20:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_146
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l

line_146:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b5e
	moveq	#0,d0
.l01b5e:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b6c
	move.w	d4,d1
.l01b6c:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_147
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l

line_147:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01baa
	moveq	#0,d0
.l01baa:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01bb8
	move.w	d4,d1
.l01bb8:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_148
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l

line_148:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01be8
	moveq	#0,d0
.l01be8:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	options_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_149:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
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

line_150:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_151:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Return point of the option parser (RETURN) when the -XYZ option is not valid.
;------------------------------------------------------------------------------
NIX:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_153:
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
; FUNCTION fn_trim$(s$): s$ without trailing and leading spaces and tabs.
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

line_154:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01c9e:
	moveq	#1,d1
	lea	s_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01cae
	moveq	#0,d0
.l01cae:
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
	bcc.s	.l01cd6
	moveq	#0,d0
.l01cd6:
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
	beq.w	line_155
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	s_len(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l01c9e

line_155:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01d30:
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
	beq.w	line_156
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
	bra.w	.l01d30

line_156:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_157:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

ask_option_piece_restore:
	lea	options_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE ask_option_piece(piece, prompt$): when the piece is not yet needed, prints prompt$ at
; TAB(10) and reads J/N with INPUT USING. HELP (scan code $62) shows HELP1/2/3 for piece $141/$142/$143
; over a saved screen; "J" marks the piece needed.
;------------------------------------------------------------------------------
ask_option_piece:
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
	pea	ask_option_piece_restore(pc)
	move.l	$6c(a5),$68(a5)

line_158:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_166

line_159:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Retry point of ask_option_piece: prints the prompt and waits for J, N or HELP.
;------------------------------------------------------------------------------
SELECT:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	lea	a_str(a6),a2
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
	lea	a_str(a6),a2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	7,'U+J+Nsb'
	moveq	#1,d2
	moveq	#95,d3
	moveq	#0,d4
	jsr	$149c(a5)			; rt_input_using: INPUT USING: edits the string variable a2 with mask d0/d1, max length d2, cursor/start d3/d4; out d0 = exit code, d4 = cursor
	move.l	d0,input_key(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,$1b,'f',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator

line_161:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#16,d0
	move.l	input_key(a6),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	moveq	#98,d1				; scan code $62 = HELP
	sub.l	d1,d0
	bne.w	line_162
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(save_screen-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d5
	dc.w	$9abc,$0000,$0140		; sub.l	#$140,d5
	subq.l	#1,d5
	bne.s	.l01ec8
	jsr	(HELP1-code).l
	bra.s	.l01ed2
.l01ec8:
	subq.l	#1,d5
	bne.s	.l01ed4
	jsr	(HELP2-code).l
.l01ed2:
	bra.s	.l01ede
.l01ed4:
	subq.l	#1,d5
	bne.s	.l01ede
	jsr	(HELP3-code).l
.l01ede:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(wait_key_restore_screen-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l

line_162:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	sne	d1
	move.l	d1,-(sp)
	lea	a_str(a6),a1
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
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	line_163
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l

line_163:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_164
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_164:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_165:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_166:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_167:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Saves the screen (640x400, BITBLT from logbase $44E) into the buffer, then ESC j ESC E ESC e
; (save cursor, clear screen, cursor on).
;------------------------------------------------------------------------------
save_screen:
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
	movea.l	$44e.l,a0
	move.l	buffer(a6),d0
	movea.l	d0,a1
	moveq	#0,d4
	moveq	#8,d1
	move.b	$44c.l,d0
	lsr.w	d0,d1
	move.w	d1,(a1)+
	move.l	d3,d5
	move.l	d3,(a1)+
	moveq	#3,d0
	jsr	$13bc(a5)			; rt_bitblt_screen_to_mem: BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	6,$1b,'j',$1b,'E',$1b,'e',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_168:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Waits for a key (INPUT$(1)), ESC f ESC k (cursor off, restore cursor) and BITBLTs the saved
; screen back from the buffer.
;------------------------------------------------------------------------------
wait_key_restore_screen:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,$1b,'f',$1b,'k',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),d0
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
	jsr	$13c0(a5)			; rt_bitblt_mem_to_screen: BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when on
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_169:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP text for the Ctrl-C question (also explains the batch form "CUTLIB GEMDEMO -NJJ").
;------------------------------------------------------------------------------
HELP1:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	64,'Wollen Sie es in Ihrem Programm erlauben, da',$9e,' man mit [CTRL]-[C]',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_171:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	66,'das gesamte Programm unterbrechen kann? Wenn ja, so geben Sie hier',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_172:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,$27,'J',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_173:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	53,'P.S.: Im Batch-Betrieb kann man diese Fragen umgehen:'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_174:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	19,'CUTLIB GEMDEMO -NJJ'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_175:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_176:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP text for the character-output question (frames, SCREEN 0 line joining, CSRLIN/POS(0), HCOPY TEXT).
;------------------------------------------------------------------------------
HELP3:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeichenausgabe'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_178:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_179:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	66,'Die zus',$84,'tzlichen Features sind z.B. das Setzen von Rahmen; Zeichen',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_180:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'einf',$81,'gen/l',$94,'schen; das Verbinden von Zeilen im SCREEN 0; die Abfrage von'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_181:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	30,'CSRLIN und POS(0); HCOPY TEXT.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_182:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_183:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; HELP text for the character-input question (ON HELP GOSUB, OPEN "K", CTRL-C, KEY n=).
;------------------------------------------------------------------------------
HELP2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	71,'Wenn Sie auf die zus',$84,'tzlichen Features der OMIKRON.BASIC-Zeicheneingabe'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_185:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	46,'verzichten k',$94,'nnen, So geben Sie bitte ',$27,'N',$27,' ein.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_186:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	68,'Die zus',$84,'tzlichen Features sind z.B. ON HELP GOSUB; OPEN ',$27,'K',$27,'; CTRL-C;',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_187:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	54,'L',$94,'schen des Buffers mit [Alternate]-[Control]; KEY n=.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_188:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_189:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

check_tos_error_restore:
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE check_tos_error(code): code < 0: closes both files and raises ERROR 57 - code*256
; (the TOS error in the upper byte).
; Parameters (from the stack): piece
; The variables' values before the call are restored on return (check_tos_error_restore).
;------------------------------------------------------------------------------
check_tos_error:
	lea	$4(sp),a1
	lea	piece(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	check_tos_error_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	piece(a6)
	bge.w	.l02466
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(close_all_files-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0				; ERROR 57 with the TOS code in the upper byte
	sub.l	d1,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l02466:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_190:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fcreate_file_restore:
	lea	$14(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,count(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fcreate_file(name_addr, R handle): handle = Fcreate(name, 0) (GEMDOS 60), checked.
; Parameters (from the stack): count, handle
; The variables' values before the call are restored on return (fcreate_file_restore).
;------------------------------------------------------------------------------
fcreate_file:
	lea	$4(sp),a1
	lea	count(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fcreate_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#60,d0				; GEMDOS 60 Fcreate
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	handle(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_191:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fopen_file_restore:
	lea	$1c(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,mode(a6)
	move.l	(sp)+,count(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fopen_file(name_addr, mode, R handle): handle = Fopen(name, mode) (GEMDOS 61), checked.
; Parameters (from the stack): count, mode, handle
; The variables' values before the call are restored on return (fopen_file_restore).
;------------------------------------------------------------------------------
fopen_file:
	lea	$4(sp),a1
	lea	count(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fopen_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	mode(a6),d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#61,d0				; GEMDOS 61 Fopen
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	handle(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_192:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fseek_file_restore:
	move.l	(sp)+,mode(a6)
	lea	$14(sp),a1
	lea	pos(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fseek_file(handle, offset, mode): Fseek(offset, handle, mode) (GEMDOS 66), checked.
; Parameters (from the stack): handle, pos, mode
; The variables' values before the call are restored on return (fseek_file_restore).
;------------------------------------------------------------------------------
fseek_file:
	lea	$4(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	mode(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fseek_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	mode(a6),d0
	move.w	d0,-(sp)
	move.l	handle(a6),d0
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
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_193:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fread_file_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	count(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fread_file(handle, R count, buffer): count = Fread(handle, count, buffer) (GEMDOS 63), checked.
; Parameters (from the stack): handle, count, pos
; The variables' values before the call are restored on return (fread_file_restore).
;------------------------------------------------------------------------------
fread_file:
	lea	$4(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	count(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fread_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	handle(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0				; GEMDOS 63 Fread
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,count(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	count(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_194:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fwrite_file_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	count(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fwrite_file(handle, R count, buffer): count = Fwrite(handle, count, buffer) (GEMDOS 64), checked.
; Parameters (from the stack): handle, count, pos
; The variables' values before the call are restored on return (fwrite_file_restore).
;------------------------------------------------------------------------------
fwrite_file:
	lea	$4(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	count(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fwrite_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	count(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	handle(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0				; GEMDOS 64 Fwrite
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,count(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	count(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_195:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fclose_file_restore:
	lea	$c(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fclose_file(R handle): Fclose (GEMDOS 62), checked; handle = 0.
; Parameters (from the stack): handle
; The variables' values before the call are restored on return (fclose_file_restore).
;------------------------------------------------------------------------------
fclose_file:
	lea	$4(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fclose_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	fclose_file_body

fclose_file_body_restore:
	move.l	(sp)+,result(a6)
	rts

;------------------------------------------------------------------------------
; Body of fclose_file with LOCAL result (-$7fc4).
; LOCAL: result
; The variables' values before the call are restored on return (fclose_file_body_restore).
;------------------------------------------------------------------------------
fclose_file_body:
	move.l	result(a6),-(sp)
	pea	fclose_file_body_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	handle(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0				; GEMDOS 62 Fclose
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	move.l	d0,result(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	result(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_196:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fclose_if_open_restore:
	lea	$c(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fclose_if_open(R handle): Fclose when handle <> 0 (no error check); handle = 0.
; Parameters (from the stack): handle
; The variables' values before the call are restored on return (fclose_if_open_restore).
;------------------------------------------------------------------------------
fclose_if_open:
	lea	$4(sp),a1
	lea	handle(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fclose_if_open_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	handle(a6),d0
	tst.l	d0
	beq.w	.l027b2
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	handle(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l027b2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_197:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Closes the program and the .tmp file if open (used before raising an error).
;------------------------------------------------------------------------------
close_all_files:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	jsr	(fclose_if_open-code).l
	move.l	(sp)+,prg_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	tmp_handle(a6),-(sp)
	jsr	(fclose_if_open-code).l
	move.l	(sp)+,tmp_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_198:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

mark_piece_needed_restore:
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE mark_piece_needed(n): when piece n is not yet needed, flags it and recursively marks
; every piece in its BASLIB.REQ list (req%(piece_start%(n)) .. req%(piece_start%(n+1)-2)).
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
; Body of mark_piece_needed with LOCAL j (-$7ff8).
; LOCAL: i
; The variables' values before the call are restored on return (mark_piece_needed_body_restore).
;------------------------------------------------------------------------------
mark_piece_needed_body:
	move.l	i(a6),-(sp)
	pea	mark_piece_needed_body_restore(pc)

line_199:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_205

line_200:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)

line_201:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	piece_startL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,i(a6)
	movea.l	piece_startL_arr(a6),a2
	move.l	piece(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	mark_requirements_loop_test

line_202:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	a2,-(sp)
	movea.l	req_arr(a6),a2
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
	bne.w	line_203
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	req_arr(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_203:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)

;------------------------------------------------------------------------------
; FOR test of the requirement-list loop.
;------------------------------------------------------------------------------
mark_requirements_loop_test:
	cmp.l	(sp),d0
	ble.w	line_202
	addq.l	#4,sp

line_204:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_205:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

;------------------------------------------------------------------------------
; End of the program (END) and the line-number table trailer.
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
	dc.l	NIX-code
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
	dc.l	SELECT-code
	dc.w	$00a1
	dc.l	line_161-code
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
	dc.l	HELP1-code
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
	dc.l	HELP3-code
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
	dc.l	HELP2-code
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
	dc.l	line_204-code
	dc.w	$00cd
	dc.l	line_205-code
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
	dc.l	$1f6
	dc.b	80,22,5,90,0,0,0,0,45,79,31,16,20,75,88,34,34,18,229,0,174,12,15,18
	dc.b	49,23,20,17,18,9,86,237,15,18,14,37,24,11,102,109,81,38,38,52,0,61,12,6
	dc.b	6,5,5,42,22,0,0,113,64,61,65,71,71,51,62,9,116,0
relocations_end:

block9:
	dc.b	$0d,'h`',$07,'  ',$04,$03,' AT',$c0,' @K',$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,'g',$10,$00,$00,$00,$00,$00,$00
	dc.b	$00,$08,$00,$04,$00,$00,$00,$00
block9_end:
data_end:

	end
