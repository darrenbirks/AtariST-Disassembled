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
;
; Names, descriptions and variable names carried from the routines whose code matches in: 4.08E (1).

; Some of the compiled program's variables, as offsets from a6 (the variables are reached as d16(a6)).
ptr	equ	-$8000				; byte pointer (copying the path); VAL of the -nnn option; LOCAL of get_current_drive and of file_select (rez); parameter of set_drive
drive	equ	-$7ffc				; drive number (0 = A)
i	equ	-$7ff8				; loop counter; LOCAL j of mark_piece_needed
piece	equ	-$7ff4				; parameter: piece number (mark_piece_needed, ask_option_piece) / error code (check_tos_error)
is_compiled	equ	-$7ff0			; true when running compiled (LPEEK(SEGPTR+$14)=0): read the command line
basepage	equ	-$7fec			; address of the basepage
cut_start	equ	-$7fe8			; first word of the $9C0-word block cut out of the library
piece_count	equ	-$7fe0			; number of $FFFF-terminated lists in BASLIB.REQ
pos	equ	-$7fdc				; INSTR position / separator offset; parameter: Fseek offset, Fread/Fwrite buffer
noinf_flag	equ	-$7fd8			; 1 when -NOINF was given (piece $13F left out)
new_count	equ	-$7fd4			; word counter of the linked library
w	equ	-$7fd0				; word index in lib%() while relinking
fsel_result	equ	-$7fcc			; file selector result (the ok parameter of file_select)
result	equ	-$7fc0				; GEMDOS result; branch displacement while relinking; LOCAL of fclose_file
prg_handle	equ	-$7fbc			; handle of the program file (name.prg)
length	equ	-$7fb8				; old name$ length; linked length in bytes; bytes read in a block
hide_count	equ	-$7fb4			; LOCAL of file_select: the saved mouse hide counter
was_visible	equ	-$7fb0			; LOCAL of file_select: the mouse was shown on entry
written	equ	-$7fac				; bytes written in a block
width	equ	-$7fa8				; LOCAL of file_select: screen width for BITBLT (320/640)
height	equ	-$7fa4				; LOCAL of file_select: screen height for BITBLT (200/400)
k	equ	-$7fa0				; loop counter over pieces (0..force_pieces, the 3 options, the table bits)
prg_name_mem	equ	-$7f9c			; C string name$+".prg" (MEMORY)
buffer	equ	-$7f98				; 60000-byte work buffer (MEMORY): paths, headers, screen save
new_disp	equ	-$7f94			; recomputed branch displacement
tmp_name_mem	equ	-$7f90			; C string name$+".tmp" (MEMORY)
tmp_handle	equ	-$7f8c			; handle of name.tmp
lib_text_len	equ	-$7f88			; text length of BASLIB_3 (header words 1-2)
input_key	equ	-$7f84			; INPUT USING result (scan code in bits 16-23)
force_pieces	equ	-$7f80			; option -nnn: pieces 0..nnn are always linked (-1 = none)
a_str	equ	-$7f7c				; directory part of the name; a key / answer; LOCAL buf$ of get_current_path; parameter of set_path
path_str	equ	-$7f76			; current drive and path ("X:\...\"); R parameter of file_select
mask_str	equ	-$7f70			; its directory part is put before name$ (seems never to be set in this build)
mask_len	equ	-$7f6c			; LEN(mask$)
extra_str	equ	-$7f6a			; comma-separated list of further programs
extra_len	equ	-$7f66			; LEN(extra$)
extra_name_str	equ	-$7f64			; the next name taken from extra$
extra_name_len	equ	-$7f60			; LEN(extra_name$)
lib_dir_str	equ	-$7f5e			; directory of BASLIB_3/.REQ/.REL ("", "c:\" or "a:\"); LOCAL mask$ of file_select
lib_dir_len	equ	-$7f5a			; LEN(lib_dir$) / LEN of file_select's mask$
sel_name_str	equ	-$7f58			; R parameter name$ of file_select (the chosen file name)
sel_name_len	equ	-$7f54			; LEN(sel_name$)
ext_str	equ	-$7f52				; parameter of file_select: the extension ("PRG")
screen_str	equ	-$7f4c			; LOCAL of file_select: screen save string when there is no MEMORY buffer
name_str	equ	-$7f46			; program name (command line / file selector)
name_len	equ	-$7f42			; LEN(name$)
s_len	equ	-$7f3c				; LEN(s$)
options_str	equ	-$7f3a			; the 3 O/N letters of a " -XYZ" option
options_len	equ	-$7f36			; LEN(options$)
req_arr	equ	-$7f34				; BASLIB.REQ: per piece the pieces it needs, $FFFF-terminated (word array)
lib_arr	equ	-$7f30				; BASLIB_3 loaded as words; compacted in place into the linked library
neededL_arr	equ	-$7f2c			; flag per piece: linked in
piece_startL_arr	equ	-$7f28		; index in req%() where each piece's list starts
rel_arr	equ	-$7f24				; BASLIB.REL: per library word its piece (bits 0-11); bit 15 = pc-relative
newpos_arr	equ	-$7f20			; per library word its word index in the linked library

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
	move.l	#$ea60,d0
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	move.l	d0,buffer(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-1,d0
	move.l	d0,force_pieces(a6)		; force_pieces = -1: no -nnn option

line_4:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(get_current_path-code).l
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_5:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0, SEGPTR+$14: 0 when compiled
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
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,basepage(a6)

line_9:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	move.l	basepage(a6),d0
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00106
.l000ba:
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
.l00106:
	cmp.l	(sp),d0
	ble.w	.l000ba
	addq.l	#4,sp

line_10:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_11:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Loop start over the trailing options of the command line (" -NOINF", " -XYZ", " -nnn"):
; repeated until name$ no longer gets shorter.
;------------------------------------------------------------------------------
parse_options_loop:
	move.l	$6c(a5),$68(a5)

line_12:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	move.l	d0,length(a6)
	move.l	$6c(a5),$68(a5)

line_13:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#7,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l00168
	moveq	#0,d0
.l00168:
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
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,noinf_flag(a6)

line_14:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_145-code).l

line_15:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(line_139-code).l

line_16:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	cmp.l	length(a6),d0
	bne.w	parse_options_loop
	move.l	$6c(a5),$68(a5)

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
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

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
	ble.s	.l00324
	move.l	d1,d0
.l00324:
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
	bcc.s	.l0036c
	moveq	#0,d0
.l0036c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_21:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l003a0
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l003a0
	clr.w	d3
.l003a0:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l003a8
	move.w	d0,d3
.l003a8:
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
	move.l	d0,-(sp)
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
.l0044e:
	move.l	ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l0049e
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
	bra.w	.l0044e
.l0049e:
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
; No name given: file_select("PRG", path$, name$, fsel_result); path$, name$ and the result are printed
; at the top left and a key is waited for; END when cancelled or no name.
;------------------------------------------------------------------------------
select_program:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)

line_29:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	name_len(a6),d0
	tst.l	d0
	bne.w	.l005ec
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),-(sp)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'PRG'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(file_select-code).l
	addq.l	#6,sp
	lea	mask_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	(sp)+,fsel_result(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	bra.w	line_30
.l005ec:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,fsel_result(a6)

line_30:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e4(a5)			; rt_print_string_comma: PRINT of the string d0/d1 followed by ',' (TAB)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e4(a5)			; rt_print_string_comma: PRINT of the string d0/d1 followed by ',' (TAB)
	move.l	fsel_result(a6),d0
	jsr	$13b0(a5)			; rt_print_long_newline: PRINT of a long d0 followed by a new line
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	a_str(a6),a2			; waits for a key after printing the selection (seems a leftover)
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_31:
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
	bcc.s	.l006b6
	moveq	#0,d0
.l006b6:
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
	dc.b	52,$07,$1b,'l? Seuls les .PRG peuvent etre trait',$82,'s par CUTLIB!',$16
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
	ble.s	.l007ce
	move.l	d1,d0
.l007ce:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_40:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	mask_len(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	mask_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	sel_name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_41:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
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

line_42:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$80cc,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d4,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

line_43:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	10,'baslib.req',$15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#63,d4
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
	beq.w	.l00936
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'c:\'
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	line_46
.l00936:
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
; CLOSE 1 after the BASLIB.REQ probe (lib_dir$ = "", "c:\" or "a:\").
;------------------------------------------------------------------------------
close_req_probe:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$14a8(a5)			; rt_close: CLOSE channel d0 (0: all channels 1-16)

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
	bge.w	line_52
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
; FOR test of the req%() scan ($FFFF ends each piece's list; piece_start%() is filled).
;------------------------------------------------------------------------------
piece_scan_loop_test:
	cmp.l	(sp),d0
	ble.w	line_51
	addq.l	#4,sp

line_53:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80d0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80dc,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80e0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp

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
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	jsr	$16b8(a5)			; rt_bload: BLOAD name d0/d1, address d2: reads the whole file to the address
	move.l	$6c(a5),$68(a5)

line_56:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,i(a6)
	moveq	#13,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l00b48
.l00b26:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	rel_arr(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)			; rel%(0..13) = $140: the core piece
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00b48:
	cmp.l	(sp),d0
	ble.w	.l00b26
	addq.l	#4,sp

line_57:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(read_program_requirements-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_58:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Loop over extra$ (WHILE LEN(extra$)): takes the next name up to the comma, trims it and,
; when not empty, marks the pieces that program needs too (read_program_requirements).
;------------------------------------------------------------------------------
next_extra_program:
	moveq	#0,d0
	move.w	extra_len(a6),d0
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

line_62:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$140,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_63:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,k(a6)
	move.l	force_pieces(a6),d0
	move.l	d0,-(sp)
	move.l	k(a6),d0
	bra.w	.l00caa
.l00c8c:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	k(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	k(a6),d0
	addq.l	#1,d0
	move.l	d0,k(a6)
.l00caa:
	cmp.l	(sp),d0
	ble.w	.l00c8c
	addq.l	#4,sp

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
	bra.w	.l00d4a
.l00cde:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	options_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	move.w	d1,d3
	move.l	d0,d2
	move.l	i(a6),d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l00d04
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l00d04
	clr.w	d3
.l00d04:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l00d0c
	move.w	d0,d3
.l00d0c:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'J'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l00d36
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	dc.w	$d0bc,$0000,$0140		; add.l	#$140,d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l00d36:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00d4a:
	cmp.l	(sp),d0
	ble.w	.l00cde
	addq.l	#4,sp

line_66:
	bra.w	line_73

line_67:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#24,d0
	moveq	#10,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	20,'Aide: touche [HELP]!',$16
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
	dc.b	47,'Interruption du programme par [CTRL]-[C]  (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$141,-(sp)
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_70:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	47,'Fonctions ',$82,'tendues d',$27,'affichage en OMIKRON (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$142,-(sp)
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_71:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	47,'Fonctions ',$82,'tendues de saisie en OMIKRON   (O/N)'
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	move.l	#$143,-(sp)
	jsr	(ask_option_piece-code).l
	lea	$a(sp),sp

line_72:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_73:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	noinf_flag(a6)
	bne.w	line_74
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$13f,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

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
	bne.s	.l00f10
	divs.w	d1,d0
	bvs.s	.l00f10
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00f18
.l00f10:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00f18:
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
	move.l	#$fff,d0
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
; FOR test of the newpos%() loop (word index of each kept library word in the linked library).
;------------------------------------------------------------------------------
newpos_loop_test:
	cmp.l	(sp),d0
	ble.w	line_76
	addq.l	#4,sp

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
	bne.s	.l00fb8
	divs.w	d1,d0
	bvs.s	.l00fb8
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00fc0
.l00fb8:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00fc0:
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
	subq.l	#6,d0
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
	bne.s	.l010c6
	divs.w	d1,d0
	bvs.s	.l010c6
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l010ce
.l010c6:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l010ce:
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
	move.w	#$4e71,(a2)

line_88:
	bra.w	line_91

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
; Pc-relative instruction with a 16-bit displacement (Bcc.w, or any other instruction flagged pc-relative): copies the opcode word, steps to the extension word,
; and stores (new_pos(i + d/2) - new_pos(i)) * 2 as the new displacement.
; (described from 4.08E)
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
	bne.s	.l01210
	divs.w	d1,d0
	bvs.s	.l01210
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l01218
.l01210:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l01218:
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
; FOR test of the relink loop (compacting lib%() and recomputing pc-relative displacements).
;------------------------------------------------------------------------------
relink_loop_test:
	cmp.l	(sp),d0
	ble.w	line_79
	addq.l	#4,sp

line_101:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	new_count(a6),d0
	add.l	d0,d0
	move.l	d0,length(a6)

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
	bne.s	.l012fc
	divs.w	d1,d0
	bvs.s	.l012fc
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l01304
.l012fc:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l01304:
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
	bra.w	.l01366
.l01330:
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
.l01366:
	cmp.l	(sp),d0
	ble.w	.l01330
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	subi.l	#$1380,length(a6)

line_105:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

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
	moveq	#61,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends

line_115:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	length(a6)
	bne.w	line_112

line_116:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	jsr	(fclose_file-code).l
	move.l	(sp)+,prg_handle(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	tmp_handle(a6),-(sp)
	jsr	(fclose_file-code).l
	move.l	(sp)+,tmp_handle(a6)

line_117:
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

line_118:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-36,d0
	cmp.l	result(a6),d0
	bne.w	check_delete_result

line_119:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#6,d0
	move.l	d0,i(a6)
	moveq	#32,d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l015a0
.l0157e:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l015a0:
	cmp.l	(sp),d0
	ble.w	.l0157e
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
; Checks the Fdelete result (check_tos_error), before NAME name.tmp AS name.prg and END.
;------------------------------------------------------------------------------
check_delete_result:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	result(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp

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
; PROCEDURE read_program_requirements(prog$): prints prog$ at row 1 and waits for a key, adds ".PRG" when
; there is no extension, opens the program, skips header+text and the data parts given by its $30 bytes, and
; reads the 40-byte library table (bitmap of pieces 0..$13F): every set bit -> mark_piece_needed.
; Prints "<name>: Library-Tabelle fehlt." and ENDs when the table is missing.
;------------------------------------------------------------------------------
read_program_requirements:
	lea	$4(sp),a1
	lea	-$7f40(a6),a2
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
	moveq	#1,d0
	moveq	#0,d1
	jsr	$14d0(a5)			; rt_print_at: @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string, waits for a key
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_126:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f40(a6),a1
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
	lea	-$7f40(a6),a1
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
	ble.s	.l0170a
	move.l	d1,d0
.l0170a:
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)

line_127:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d4
	move.w	s_len(a6),d4
	sub.l	pos(a6),d4
	addq.l	#2,d4
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'.'
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_128
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	-$7f40(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_128:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#0,d0
	move.w	s_len(a6),d0
	move.l	d0,-(sp)
	move.l	i(a6),d0
	bra.w	.l017be
.l0178c:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	-$7f40(a6),a2
	move.l	i(a6),d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l017be:
	cmp.l	(sp),d0
	ble.w	.l0178c
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	d0,(a0)

line_129:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	prg_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	buffer(a6),-(sp)
	jsr	(fopen_file-code).l
	addq.l	#8,sp
	move.l	(sp)+,prg_handle(a6)

line_130:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	lea	$c(sp),sp

line_131:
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

line_132:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	buffer(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	prg_handle(a6),-(sp)
	jsr	(fread_file-code).l
	lea	$c(sp),sp

line_133:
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

line_134:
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

line_135:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#40,d0
	cmp.l	length(a6),d0
	beq.w	line_136
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	5,$07,$1b,'l? '
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	lea	-$7f40(a6),a1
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

line_136:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,k(a6)
	move.l	#$13f,d0
	move.l	d0,-(sp)
	move.l	k(a6),d0
	bra.w	.l019c0
.l01972:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	move.l	k(a6),d0
	lsr.l	d1,d0
	add.l	buffer(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	k(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l019b2
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	k(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l019b2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	k(a6),d0
	addq.l	#1,d0
	move.l	d0,k(a6)
.l019c0:
	cmp.l	(sp),d0
	ble.w	.l01972
	addq.l	#4,sp

line_137:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_138:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_139:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l019e6
	moveq	#0,d0
.l019e6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l019f8
	move.w	d0,d3
.l019f8:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_143

line_140:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a1c
	moveq	#0,d0
.l01a1c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$154c(a5)			; rt_val: VAL of the string d0/d1: out d0/d1/d4 = double
	jsr	$1394(a5)			; rt_double_to_long: double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
	move.l	d0,ptr(a6)
	move.l	$6c(a5),$68(a5)

line_141:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),d0
	tst.l	d0
	beq.w	line_142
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
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_142:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_143:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_144:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_145:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01ac0
	moveq	#0,d0
.l01ac0:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01ad2
	move.w	d0,d3
.l01ad2:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_152

line_146:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b04
	moveq	#0,d0
.l01b04:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b12
	move.w	d4,d1
.l01b12:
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
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b50
	moveq	#0,d0
.l01b50:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b5e
	move.w	d4,d1
.l01b5e:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_148
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l

line_148:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'oOnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b9c
	moveq	#0,d0
.l01b9c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01baa
	move.w	d4,d1
.l01baa:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	line_149
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(NIX-code).l

line_149:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01bda
	moveq	#0,d0
.l01bda:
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

line_150:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(fn_trim-code).l
	lea	-$7f40(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)

line_151:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_152:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

NIX:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_154:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fn_trim_restore:
	lea	$10(sp),a1
	lea	-$7f40(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; FUNCTION fn_trim$(s$): s$ without leading and trailing spaces and tabs (d0/d1).
;------------------------------------------------------------------------------
fn_trim:
	lea	$4(sp),a1
	lea	-$7f40(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	fn_trim_restore(pc)
	move.l	$6c(a5),$68(a5)

line_155:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01c90:
	moveq	#1,d1
	lea	-$7f40(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01ca0
	moveq	#0,d0
.l01ca0:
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
	lea	-$7f40(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01cc8
	moveq	#0,d0
.l01cc8:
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
	beq.w	line_156
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	s_len(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l01c90

line_156:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l01d22:
	moveq	#1,d1
	moveq	#1,d0
	lea	-$7f40(a6),a2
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
	lea	-$7f40(a6),a2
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
	beq.w	line_157
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#2,d0
	moveq	#-1,d1
	lea	-$7f40(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	-$7f40(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	.l01d22

line_157:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_158:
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
; PROCEDURE ask_option_piece(piece, prompt$): when the piece is not yet needed, prints prompt$ at TAB(10)
; and reads O/N with INPUT USING; HELP (scan code $62) shows HELP1/2/3 over a saved screen; "O" (oui)
; marks the piece needed.
;------------------------------------------------------------------------------
ask_option_piece:
	lea	$4(sp),a1
	lea	piece(a6),a0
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
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	ask_option_piece_restore(pc)
	move.l	$6c(a5),$68(a5)

line_159:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_167

line_160:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

SELECT:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#10,d0
	jsr	$1560(a5)			; rt_tab: TAB(n) in a PRINT: moves to / outputs spaces up to column d0 of the current output
	lea	-$7f40(a6),a1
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
	dc.b	7,'U+O+Nsb'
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

line_162:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#16,d0
	move.l	input_key(a6),d1
	lsr.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	moveq	#98,d1
	sub.l	d1,d0
	bne.w	line_163
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(save_screen-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d5
	dc.w	$9abc,$0000,$0140		; sub.l	#$140,d5
	subq.l	#1,d5
	bne.s	.l01eba
	jsr	(HELP1-code).l
	bra.s	.l01ec4
.l01eba:
	subq.l	#1,d5
	bne.s	.l01ec6
	jsr	(HELP2-code).l
.l01ec4:
	bra.s	.l01ed0
.l01ec6:
	subq.l	#1,d5
	bne.s	.l01ed0
	jsr	(HELP3-code).l
.l01ed0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(wait_key_restore_screen-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l

line_163:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'O'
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
	beq.w	line_164
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jmp	(SELECT-code).l

line_164:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'O'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	line_165
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp

line_165:
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_166:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_167:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_168:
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

line_169:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Waits for a key (INPUT$(1) into a$), ESC f ESC k (cursor off, restore cursor) and BITBLTs the saved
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

line_170:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

HELP1:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	59,'Voulez-vous que le programme compil',$82,' puisse etre interrompu'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_172:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	53,'par [CTRL]-[C]? Dans ce cas, r',$82,'pondez O pour oui ',$85,' la'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_173:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	18,'premi',$8a,'re question.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_174:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	66,'P.S.: L',$27,'utilisation d',$27,'un fichier batch avec le programme SHELL.PRG',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_175:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	42,'permet d',$27,$82,'viter de r',$82,'pondre aux questions:',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_176:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	19,'CUTLIB GEMDEMO -NJJ'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_177:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_178:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

HELP2:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	63,'Si vous n',$27,'avez pas besoin des possibilit',$82,'s ',$82,'tendues d',$27,'affichage'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_180:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	57,'de l',$27,'OMIKRON, r',$82,'pondez N pour non ',$85,' la deuxi',$8a,'me question.'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_181:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	64,'Dans les fonctions ',$82,'tendues d',$27,'affichage, on trouve par exemple: ',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_182:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	59,'les fenetres texte (VT-52), les lignes li',$82,'es avec SCREEN 0,'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_183:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	29,'CSRLIN, POS(0), HCOPY TEXT...'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_184:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_185:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

HELP3:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	61,'Si vous n',$27,'avez pas besoin des possibilit',$82,'s ',$82,'tendues de saisie'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_187:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	58,'de l',$27,'OMIKRON, r',$82,'pondez N pour non ',$85,' la troisi',$8a,'me question.',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_188:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	61,'Dans les fonctions ',$82,'tendues de saisie, on trouve par exemple:'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_189:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	54,'Annulation du buffer clavier par [ALT]-[CTRL], KEY n=,',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_190:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	36,'ON HELP GOSUB, OPEN ',$27,'K',$27,', [CTRL]-[C].',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)

line_191:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_192:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

check_tos_error_restore:
	move.l	(sp)+,piece(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE check_tos_error(code): code < 0: closes both files (close_all_files) and raises
; ERROR 57 - code*256 (the TOS error in the upper byte).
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
	bge.w	.l024a8
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(close_all_files-code).l
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	piece(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0				; ERROR 57 with the TOS code in the upper byte
	sub.l	d1,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l024a8:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_193:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fcreate_file_restore:
	lea	$14(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc8(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fcreate_file(name_addr, R handle): handle = Fcreate(name, 0) (GEMDOS 60), checked.
; Parameters (from the stack): -$7fc8(a6), -$7fc4(a6)
; The variables' values before the call are restored on return (fcreate_file_restore).
;------------------------------------------------------------------------------
fcreate_file:
	lea	$4(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fcreate_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	moveq	#60,d0				; GEMDOS 60 Fcreate
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc4(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_194:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fopen_file_restore:
	lea	$1c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fe4(a6)
	move.l	(sp)+,-$7fc8(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fopen_file(name_addr, mode, R handle): handle = Fopen(name, mode) (GEMDOS 61), checked.
; Parameters (from the stack): -$7fc8(a6), -$7fe4(a6), -$7fc4(a6)
; The variables' values before the call are restored on return (fopen_file_restore).
;------------------------------------------------------------------------------
fopen_file:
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
	pea	fopen_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	moveq	#61,d0				; GEMDOS 61 Fopen
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc4(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_195:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fseek_file_restore:
	move.l	(sp)+,-$7fe4(a6)
	lea	$14(sp),a1
	lea	pos(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fseek_file(handle, offset, mode): Fseek(offset, handle, mode) (GEMDOS 66), checked.
; Parameters (from the stack): -$7fc4(a6), pos, -$7fe4(a6)
; The variables' values before the call are restored on return (fseek_file_restore).
;------------------------------------------------------------------------------
fseek_file:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fseek_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	move.w	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	move.l	d0,-(sp)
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

line_196:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fread_file_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fread_file(handle, R count, buffer): count = Fread(handle, count, buffer) (GEMDOS 63), checked.
; Parameters (from the stack): -$7fc4(a6), -$7fc8(a6), pos
; The variables' values before the call are restored on return (fread_file_restore).
;------------------------------------------------------------------------------
fread_file:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fread_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0				; GEMDOS 63 Fread
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc8(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_197:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fwrite_file_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,-$7fc4(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fwrite_file(handle, R count, buffer): count = Fwrite(handle, count, buffer) (GEMDOS 64), checked.
; Parameters (from the stack): -$7fc4(a6), -$7fc8(a6), pos
; The variables' values before the call are restored on return (fwrite_file_restore).
;------------------------------------------------------------------------------
fwrite_file:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	-$7fc8(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fwrite_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	pos(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc8(a6),d0
	move.l	d0,-(sp)
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0				; GEMDOS 64 Fwrite
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,-$7fc8(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc8(a6),-(sp)
	jsr	(check_tos_error-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_198:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fclose_file_restore:
	lea	$c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fclose_file(R handle): Fclose (GEMDOS 62), checked; handle = 0.
; Parameters (from the stack): -$7fc4(a6)
; The variables' values before the call are restored on return (fclose_file_restore).
;------------------------------------------------------------------------------
fclose_file:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fclose_file_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	fclose_file_body

fclose_file_body_restore:
	move.l	(sp)+,result(a6)
	rts

;------------------------------------------------------------------------------
; Body of fclose_file with LOCAL result (-$7fc0).
; LOCAL: result
; The variables' values before the call are restored on return (fclose_file_body_restore).
;------------------------------------------------------------------------------
fclose_file_body:
	move.l	result(a6),-(sp)
	pea	fclose_file_body_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc4(a6),d0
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
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_199:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

fclose_if_open_restore:
	lea	$c(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE fclose_if_open(R handle): Fclose when handle <> 0 (no error check); handle = 0.
; Parameters (from the stack): -$7fc4(a6)
; The variables' values before the call are restored on return (fclose_if_open_restore).
;------------------------------------------------------------------------------
fclose_if_open:
	lea	$4(sp),a1
	lea	-$7fc4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	fclose_if_open_restore(pc)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc4(a6),d0
	tst.l	d0
	beq.w	.l027a0
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fc4(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,-$7fc4(a6)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
.l027a0:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_200:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

;------------------------------------------------------------------------------
; Closes the program (prg_handle) and the .tmp file (tmp_handle) if open (used before raising an error).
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

line_201:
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

line_202:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	line_208

line_203:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	movea.l	neededL_arr(a6),a2
	move.l	piece(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)

line_204:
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

line_205:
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
	bne.w	line_206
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

line_206:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)

;------------------------------------------------------------------------------
; FOR test of the requirement-list loop of mark_piece_needed.
;------------------------------------------------------------------------------
mark_requirements_loop_test:
	cmp.l	(sp),d0
	ble.w	line_205
	addq.l	#4,sp

line_207:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_208:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_209:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	line_211

get_current_drive_restore:
	move.l	(sp)+,$6c(a5)
	rts

;------------------------------------------------------------------------------
; FUNCTION: the current drive number (GEMDOS 25 Dgetdrv; 0 = A).
; (keeps the string temporaries: a function)
; The variables' values before the call are restored on return (get_current_drive_restore).
;------------------------------------------------------------------------------
get_current_drive:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	get_current_drive_restore(pc)

line_211:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	get_current_drive_body

get_current_drive_body_restore:
	move.l	(sp)+,ptr(a6)
	rts

;------------------------------------------------------------------------------
; Body of get_current_drive with LOCAL -$8000 (the result).
; LOCAL: ptr
; The variables' values before the call are restored on return (get_current_drive_body_restore).
;------------------------------------------------------------------------------
get_current_drive_body:
	move.l	ptr(a6),-(sp)
	pea	get_current_drive_body_restore(pc)

line_212:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#25,d0				; GEMDOS 25 Dgetdrv
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#2,sp
	move.l	d0,ptr(a6)

line_213:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),d0
	rts

line_214:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

set_drive_restore:
	move.l	(sp)+,ptr(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE set_drive(d): Dsetdrv(d) (GEMDOS 14).
; Parameters (from the stack): ptr
; The variables' values before the call are restored on return (set_drive_restore).
;------------------------------------------------------------------------------
set_drive:
	lea	$4(sp),a1
	lea	ptr(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	set_drive_restore(pc)

line_216:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),d0
	move.w	d0,-(sp)
	moveq	#14,d0				; GEMDOS 14 Dsetdrv
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp

line_217:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_218:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	line_220

get_current_path_restore:
	move.l	(sp)+,$6c(a5)
	rts

;------------------------------------------------------------------------------
; FUNCTION: returns the current drive and directory as "X:" + path + "\", using
; get_current_drive and Dgetpath (GEMDOS 71) into a 64-byte LOCAL string.
; (keeps the string temporaries: a function)
; The variables' values before the call are restored on return (get_current_path_restore).
;------------------------------------------------------------------------------
get_current_path:
	move.l	$6c(a5),-(sp)
	move.l	$68(a5),$6c(a5)
	pea	get_current_path_restore(pc)

line_220:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	get_current_path_body

get_current_path_body_restore:
	lea	path_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts

;------------------------------------------------------------------------------
; Body of get_current_path with LOCAL buf$ = SPACE$(64) (-$7f7c): Dgetpath into it, then
; CHR$(drive+65) + ":" + buf$ up to its NUL + "\".
;------------------------------------------------------------------------------
get_current_path_body:
	moveq	#64,d0
	jsr	$155c(a5)			; rt_space: SPACE$(d0) (also SPC): out d0/d1 = d0 spaces
	lea	a_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	get_current_path_body_restore(pc)
	move.l	$6c(a5),$68(a5)

line_221:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,-(sp)
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	a_str(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	moveq	#71,d0				; GEMDOS 71 Dgetpath
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	$6c(a5),$68(a5)

line_222:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(get_current_drive-code).l
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	d2-d3,-(sp)
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,d1
	movem.l	(sp)+,d2-d3
	subq.l	#1,d1
	moveq	#1,d0
	lea	a_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	rts
	move.l	$6c(a5),$68(a5)

line_223:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

set_path_restore:
	lea	path_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; PROCEDURE set_path(p$): Dsetpath(p$ + CHR$(0)) (GEMDOS 59).
;------------------------------------------------------------------------------
set_path:
	lea	$4(sp),a1
	lea	a_str(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	set_path_restore(pc)
	move.l	$6c(a5),$68(a5)

line_225:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	a_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#0,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	a_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_226:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	a_str(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,-(sp)
	moveq	#59,d0				; GEMDOS 59 Dsetpath
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_227:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

line_228:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	line_230

;------------------------------------------------------------------------------
; FUNCTION (inline machine code): Line-A init ($A000); decodes the first instruction of the Line-A
; hide-mouse routine (pointer at $28(a2), function $A: lea abs.w / abs.l / d16(An)) to find the mouse
; hide counter and returns its word (seems to be the Line-A/VDI mouse hide count).
;------------------------------------------------------------------------------
fn_mouse_hide_count:
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1, $41F8/$41F9 = lea abs.w/abs.l,An
	beq.s	.l02b1a
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	.l02b1c
	tst.w	(a0)
	bne.s	.l02b16
	addq.l	#4,a0
.l02b16:
	move.w	$4(a0),d0
.l02b1a:
	ext.l	d0
.l02b1c:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	rts

line_230:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	after_mouse_functions

;------------------------------------------------------------------------------
; FUNCTION: true (-1) when fn_mouse_hide_count = 0, i.e. the mouse is shown.
;------------------------------------------------------------------------------
fn_mouse_visible:
	jsr	(fn_mouse_hide_count-code).l
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	rts

;------------------------------------------------------------------------------
; Statement after the DEF FN definitions (jumped to over them): frees the string temporaries.
;------------------------------------------------------------------------------
after_mouse_functions:
	move.l	$6c(a5),$68(a5)

line_231:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

file_select_restore:
	lea	$30(sp),a1
	lea	fsel_result(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	lea	sel_name_str(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	lea	path_str(a6),a0
	move.l	(a0)+,-(a1)
	move.w	(a0)+,-(a1)
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	lea	screen_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; PROCEDURE file_select(ext$, R path$, R name$, R ok) ("PROC Filename"): FILESELECT on path$+"*."+ext$
; with the screen saved and restored around it; on OK path$ = the chosen directory (also set with set_path);
; a name "X:" switches to that drive (set_drive, path$ = get_current_path) and asks again; ok = 0 when cancelled
; or no name. Not enough memory for the screen: prints "PROC Filename: No memory!" and raises ERROR 33.
;------------------------------------------------------------------------------
file_select:
	lea	$4(sp),a1
	lea	ext_str(a6),a2
	movea.l	(a2)+,a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	(a2)+,-(sp)
	subq.l	#6,a2
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	lea	path_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	lea	sel_name_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	lea	fsel_result(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	file_select_restore(pc)
	move.l	$6c(a5),$68(a5)

line_233:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	file_select_body

file_select_body_restore:
	move.l	(sp)+,height(a6)
	move.l	(sp)+,width(a6)
	move.l	(sp)+,ptr(a6)
	move.l	(sp)+,was_visible(a6)
	move.l	(sp)+,hide_count(a6)
	move.l	(sp)+,-$7fe4(a6)
	lea	name_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	lea	sel_name_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	rts

;------------------------------------------------------------------------------
; Body of file_select with LOCALs mask$ (-$7f5e), screen$ (-$7f4c), screen_mem (-$7fe4), hide_count (-$7fb4),
; was_visible = fn_mouse_visible (-$7fb0), rez (-$8000), width (-$7fa8), height (-$7fa4). Hides the mouse (or sets
; the hide counter to 1); Getrez (XBIOS 4): width 640 for rez 2 else 320, height 200 for rez 0 else 400;
; screen_mem = MEMORY($7D06) when MEMORY(-1) > $9D06, else screen$ = SPACE$($7D06) when FRE(0) > $84D0.
;------------------------------------------------------------------------------
file_select_body:
	lea	lib_dir_str(a6),a0
	movea.l	(a0)+,a2
	move.l	a2,-(sp)
	move.l	sp,-(a2)
	move.w	(a0)+,-(sp)
	clr.w	-(a0)
	move.l	a5,-(a0)
	moveq	#0,d1
	lea	screen_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	moveq	#0,d0
	lea	-$7fe4(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	hide_count(a6),-(sp)
	jsr	(fn_mouse_visible-code).l
	lea	was_visible(a6),a0
	move.l	(a0)+,-(sp)
	move.l	d0,-(a0)
	move.l	ptr(a6),-(sp)
	move.l	width(a6),-(sp)
	move.l	height(a6),-(sp)
	pea	file_select_body_restore(pc)
	move.l	$6c(a5),$68(a5)

line_234:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	was_visible(a6),d0
	tst.l	d0
	beq.w	.l02c86
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	bra.w	line_235
.l02c86:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(fn_mouse_hide_count-code).l
	move.l	d0,hide_count(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1
	beq.s	.l02cc2
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	.l02cc4
	tst.w	(a0)
	bne.s	.l02cbe
	addq.l	#4,a0
.l02cbe:
	move.w	$4(a0),d0
.l02cc2:
	ext.l	d0
.l02cc4:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	moveq	#1,d0
	move.w	d0,(a0)

line_235:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#4,d0				; XBIOS 4 Getrez
	move.w	d0,-(sp)
	jsr	$1698(a5)			; rt_xbios: XBIOS call (trap #14) with the parameters on the caller's stack; out d0 with flags set
	addq.l	#2,sp
	move.l	d0,ptr(a6)

line_236:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#2,d1
	cmp.l	ptr(a6),d1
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
	move.l	d0,width(a6)

line_237:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	ptr(a6)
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
	move.l	d0,height(a6)

line_238:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#-1,d0
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	dc.w	$90bc,$0000,$9d06		; sub.l	#$9d06,d0, enough memory for a 32006-byte screen buffer?
	ble.w	line_241

line_239:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$7d06,d0
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	move.l	d0,-$7fe4(a6)

line_240:
	bra.w	line_247

line_241:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	jsr	$1534(a5)			; rt_fre: FRE: argument empty or a number: garbage collect, d0 = free string space; FRE("x:"): d0 = free bytes on drive x (Dfree)
	dc.w	$90bc,$0000,$84d0		; sub.l	#$84d0,d0
	ble.w	line_244

line_242:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	#$7d06,d0
	jsr	$155c(a5)			; rt_space: SPACE$(d0) (also SPC): out d0/d1 = d0 spaces
	lea	screen_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_243:
	bra.w	line_246

line_244:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	25,'PROC Filename: No memory!'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#33,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends

line_245:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_246:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_247:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_248:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,'*.',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	lea	ext_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_249:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	save_screen_to_string

line_250:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,d2
	swap	d2
	moveq	#0,d0
	move.w	d0,d2
	move.l	width(a6),d0
	move.w	d0,d3
	swap	d3
	move.l	height(a6),d0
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
	jsr	$13bc(a5)			; rt_bitblt_screen_to_mem: BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping

line_251:
	bra.w	line_253

;------------------------------------------------------------------------------
; ELSE branch of file_select: BITBLTs the screen (width x height from logbase $44E) into the
; screen$ string (when there is no MEMORY buffer).
;------------------------------------------------------------------------------
save_screen_to_string:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	d0,d2
	swap	d2
	moveq	#0,d0
	move.w	d0,d2
	move.l	width(a6),d0
	move.w	d0,d3
	swap	d3
	move.l	height(a6),d0
	move.w	d0,d3
	movea.l	$44e.l,a0
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a1
	move.l	(a1),d1
	lea	screen_str(a6),a1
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
	jsr	$13bc(a5)			; rt_bitblt_screen_to_mem: BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
	move.l	$6c(a5),$68(a5)

line_252:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_253:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0

line_254:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_dir_str(a6),a0
	lea	sel_name_str(a6),a1
	jsr	$169c(a5)			; rt_fileselect: FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 = exit button (0 = Cancel), FILESELECT(mask$, name$)
	move.l	d0,fsel_result(a6)
	move.l	$6c(a5),$68(a5)

line_255:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)

line_256:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	restore_screen_from_string

line_257:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.w	d0,d4
	swap	d4
	moveq	#0,d0
	move.w	d0,d4
	move.l	width(a6),d0
	move.w	d0,d5
	swap	d5
	move.l	height(a6),d0
	move.w	d0,d5
	movea.l	$44e.l,a1
	moveq	#0,d2
	addq.l	#2,a0
	move.l	(a0)+,d3
	moveq	#3,d0
	jsr	$13c0(a5)			; rt_bitblt_mem_to_screen: BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when on

line_258:
	bra.w	line_260

;------------------------------------------------------------------------------
; ELSE branch of file_select: BITBLTs the screen back from the screen$ string after FILESELECT.
;------------------------------------------------------------------------------
restore_screen_from_string:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#64,d1
	add.l	a5,d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	movea.l	d1,a0
	move.l	(a0),d1
	lea	screen_str(a6),a0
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
	move.l	width(a6),d0
	move.w	d0,d5
	swap	d5
	move.l	height(a6),d0
	move.w	d0,d5
	movea.l	$44e.l,a1
	moveq	#0,d2
	addq.l	#2,a0
	move.l	(a0)+,d3
	moveq	#3,d0
	jsr	$13c0(a5)			; rt_bitblt_mem_to_screen: BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when on
	move.l	$6c(a5),$68(a5)

line_259:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_260:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	fsel_result(a6),d0
	tst.l	d0
	beq.w	line_275

line_261:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	lib_dir_str(a6),a1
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
	moveq	#0,d1
	move.w	lib_dir_len(a6),d1
	sub.l	d0,d1
	addq.l	#1,d1
	moveq	#1,d0
	lea	lib_dir_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_262:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(set_path-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)

line_263:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.w	sel_name_len(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	file_select_no_name

line_264:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	move.w	sel_name_len(a6),d1
	subq.l	#2,d1
	seq	d1
	move.l	d1,-(sp)
	moveq	#1,d1
	lea	sel_name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l03034
	moveq	#0,d0
.l03034:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	seq	d0
	move.l	(sp)+,d1
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	file_select_done

line_265:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	lea	sel_name_str(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,ptr(a6)
	move.l	$6c(a5),$68(a5)

line_266:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	ptr(a6)
	sge	d1
	moveq	#31,d0
	cmp.l	ptr(a6),d0
	sge	d0
	and.w	d1,d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_269

line_267:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	$4c2.l,d0			; _drvbits: is the drive there?
	move.l	ptr(a6),d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	line_268
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	ptr(a6),-(sp)
	jsr	(set_drive-code).l
	addq.l	#4,sp
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	(get_current_path-code).l
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_268:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_269:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d1
	lea	sel_name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)

line_270:
	bra.w	line_272

;------------------------------------------------------------------------------
; A file was chosen (not a drive "X:"): leaves the selector loop (to line_276: frees the buffer,
; restores the mouse).
;------------------------------------------------------------------------------
file_select_done:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	bra.w	line_276

line_271:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_272:
	bra.w	line_274

;------------------------------------------------------------------------------
; OK with an empty name: ok = 0 (the selector loop ends).
;------------------------------------------------------------------------------
file_select_no_name:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	moveq	#0,d0
	move.l	d0,fsel_result(a6)

line_273:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_274:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events

line_275:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	tst.l	fsel_result(a6)
	bne.w	line_248

line_276:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	tst.l	d0
	beq.w	line_277
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	-$7fe4(a6),d0
	jsr	$17a8(a5)			; rt_fre_block: FRE(address d0) as a statement: unlinks a MEMORY block from the block list and Mfrees it, frees the MEMORY screen buffer

line_277:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	move.l	was_visible(a6),d0
	tst.l	d0
	beq.w	.l0315c
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	bra.w	line_278
.l0315c:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	dc.w	$a000				; Line-A $0
	movea.l	$28(a2),a0
	move.w	(a0)+,d1
	dc.w	$c27c,$f1ff			; and.w	#$f1ff,d1
	move.w	(a0),d0
	dc.w	$927c,$41f8			; sub.w	#$41f8,d1
	beq.s	.l03184
	move.l	(a0),d0
	subq.w	#1,d1
	beq.s	.l03186
	tst.w	(a0)
	bne.s	.l03180
	addq.l	#4,a0
.l03180:
	move.w	$4(a0),d0
.l03184:
	ext.l	d0
.l03186:
	subq.l	#4,d0
	addq.l	#4,d0
	movea.l	d0,a0
	move.l	hide_count(a6),d0
	move.w	d0,(a0)

line_278:
	jsr	$1388(a5)			; rt_between_statements: called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME; patched to run pending events
	rts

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
