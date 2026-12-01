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

; Some of the compiled program's variables, as offsets from a6 (the variables are reached as d16(a6)).
tmp_ptr	equ	-$8000				; scratch: pointer into the Dgetpath result / VAL of the ' -n' option
drive	equ	-$7ffc				; current (or given) drive number, 0 = A
i	equ	-$7ff8				; loop counter (also LOCAL of mark_piece_needed)
piece_par	equ	-$7ff4			; parameter of mark_piece_needed / check_gemdos_error
read_cmdline	equ	-$7ff0			; -1 when $54(a5) is 0: the name is taken from the basepage command line
basepage	equ	-$7fec			; address of the basepage (from $80(a5))
block_start	equ	-$7fe8			; word index where the removed $1380-byte block starts
need_141	equ	-$7fe4			; -1 when bit 6 of the program's data byte $2c is clear: link piece $141
mode_par	equ	-$7fe0			; mode parameter of gemdos_fopen / gemdos_fseek
piece_count	equ	-$7fdc			; number of piece lists found in the dependency table
pos	equ	-$7fd8				; INSTR position / offset or buffer parameter of the GEMDOS procedures
noinf	equ	-$7fd4				; 1 when option -NOINF was given (piece $13f not linked)
text_len	equ	-$7fd0			; text length from a PRG header (library, then program)
kept_words	equ	-$7fcc			; number of library words kept so far
word_index	equ	-$7fc8			; index of the library text word being processed
lib_data_len	equ	-$7fc4			; data segment length of the library (0: too old, < 2000: stripped)
lib_tab_hdr_len	equ	-$7fc0			; length of the header of the library's data tables
name_count_par	equ	-$7fbc			; name-address / count parameter of the GEMDOS procedures
word_table_len	equ	-$7fb8			; length in bytes of the word -> piece table
handle_par	equ	-$7fb4			; file handle parameter of the GEMDOS procedures
lib_tab_unknown	equ	-$7fb0			; second field of the library's table header (unused)
lib_image_addr	equ	-$7fac			; address of the library image (array -$7f2c)
dep_table_len	equ	-$7fa8			; length in bytes of the per-piece dependency lists
result	equ	-$7fa4				; GEMDOS result / scratch (old branch displacement)
bss_len	equ	-$7fa0				; BSS length for the output header
small_prog	equ	-$7f9c			; -1 when the first long of the program's data is < 100; links piece $146 and keeps the $1380-byte block
prog_handle	equ	-$7f98			; handle of the compiled program file
size	equ	-$7f94				; byte count: linked text length / bytes read
written	equ	-$7f90				; bytes written by gemdos_fwrite
n	equ	-$7f8c				; file selector result / piece loop counter / bit index
prg_name_addr	equ	-$7f88			; C string NAME.prg (MEMORY)
buffer	equ	-$7f84				; 60000-byte buffer (MEMORY)
new_disp	equ	-$7f80			; recomputed short branch displacement
tmp_name_addr	equ	-$7f7c			; C string NAME.tmp (MEMORY)
tmp_handle	equ	-$7f78			; handle of the output file NAME.TMP
lib_text_len	equ	-$7f74			; text length of the library (from its header)
force_pieces_max	equ	-$7f70		; pieces 0..this are always linked (option ' -n'; -1 = none)
path_str	equ	-$7f6c			; directory part of the given name; also the dummy for INPUT$ key waits
dir_str	equ	-$7f66				; directory of the program, 'X:\path\'
fsel_path_str	equ	-$7f60			; dir$ + '*.PRG' for the file selector
fsel_path_len	equ	-$7f5c			; length of fsel_path$
more_progs_str	equ	-$7f5a			; further programs to scan, each followed by ','
more_progs_len	equ	-$7f56			; length of more_progs$
next_prog_str	equ	-$7f54			; the next name taken from more_progs$
next_prog_len	equ	-$7f50			; length of next_prog$
lib_dir_str	equ	-$7f4e			; directory of the library: '' or 'c:\' or 'a:\'
lib_name_str	equ	-$7f48			; 'BASLIB35' or 'FPULIB35'
name_str	equ	-$7f42			; the program name (without .PRG, later with its full path)
name_len	equ	-$7f3e			; length of name$
s_str	equ	-$7f3c				; string parameter of scan_program_needs / trim_string
s_len	equ	-$7f38				; length of s$
jn_option_str	equ	-$7f36			; the three J/N letters of option ' -xxx' (stored, not used)
dep_list	equ	-$7f30			; word array: per piece the list of pieces it needs (from the library's data)
lib_image	equ	-$7f2c			; word array: the library file (header + text), compacted in place
piece_used	equ	-$7f28			; long array: 1 when piece n is linked
dep_start	equ	-$7f24			; long array: index in dep_list where piece n's list starts
word_piece	equ	-$7f20			; word array: per library word its piece (bits 0-11), bit 15 = pc-relative
new_pos	equ	-$7f1c				; word array: new word index of each library word after linking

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

;------------------------------------------------------------------------------
; Start of the compiled program: bra.s over the version text '_OMIKRON.Compiler'.
;------------------------------------------------------------------------------
line_0:
	bra.s	line_ffff
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$01,'_OMIKRO' ; the version text
	dc.b	'N.Compiler'

;------------------------------------------------------------------------------
; Main program of CUTLIB (the linker). Gets the program name from the command line (options ' -NOINF', ' -n', ' -JNJ', extra programs after ',') or the file selector,
; loads BASLIB35 (FPULIB35 when the program uses the FPU) from the current directory, else c:\ or a:\, reads its piece tables, marks the pieces the program(s) need,
; compacts the library text to those pieces fixing pc-relative displacements, and writes NAME.TMP = library header + linked text + the program's data/rest,
; then deletes NAME.PRG and renames NAME.TMP to NAME.PRG.
;------------------------------------------------------------------------------
line_ffff:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,$1b,'f',$1b,'v',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	move.l	#$ea60,d0			; 60000-byte buffer for headers and copying
	jsr	$1500(a5)			; rt_memory: MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free block; no memory -> ERROR 7
	move.l	d0,buffer(a6)
	moveq	#-1,d0
	move.l	d0,force_pieces_max(a6)
	moveq	#25,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, Dgetdrv
	addq.l	#2,sp
	move.l	d0,drive(a6)
	move.l	buffer(a6),tmp_ptr(a6)
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	tmp_ptr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	tmp_ptr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, Dgetpath into the buffer
	addq.l	#8,sp
	move.l	d0,result(a6)
	move.l	drive(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l000a0:
	move.l	tmp_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l000e4
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	tmp_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	addq.l	#1,tmp_ptr(a6)
	bra.w	.l000a0
.l000e4:
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	moveq	#64,d0				; $54(a5) = 0: read the command line from the basepage
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	tst.l	d0
	seq	d0
	ext.w	d0
	ext.l	d0
	move.l	d0,read_cmdline(a6)
	move.l	read_cmdline(a6),d0
	tst.l	d0
	beq.w	.l00588
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0040		; add.l	#$40,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,basepage(a6)
	moveq	#1,d0
	move.l	d0,i(a6)
	move.l	basepage(a6),d0			; the basepage's command tail at +$80 (length byte first)
	dc.w	$d0bc,$0000,$0080		; add.l	#$80,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l001a4
.l00160:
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
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l001a4:
	cmp.l	a3,d0
	ble.w	.l00160
	movea.l	(sp)+,a3
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
.l001d0:
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	name_len(a6),d0
	move.l	d0,size(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#7,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l001f6
	moveq	#0,d0
.l001f6:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$14d8(a5)			; rt_upper: UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it, option ' -NOINF': no info/error texts piece
	dc.b	7,' -NOINF'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l00262
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#7,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,noinf(a6)
.l00262:
	move.l	$6c(a5),$68(a5)
	jsr	(parse_jn_option-code).l	; options ' -JNJ' and ' -n', repeated until the name stops changing
	jsr	(parse_piece_count_option-code).l
	moveq	#0,d0
	move.w	name_len(a6),d0
	cmp.l	size(a6),d0
	seq	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l001d0
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0, a ',' separates further programs to scan
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	move.l	pos(a6),d0
	tst.l	d0
	beq.w	.l00306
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
	lea	more_progs_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	move.l	pos(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l00306:
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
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
	ble.s	.l0038a
	move.l	d1,d0
.l0038a:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	name_len(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	move.l	pos(a6),d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l003ca
	moveq	#0,d0
.l003ca:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	subq.w	#1,d0
	ext.l	d0
	bmi.s	.l003fa
	add.l	d0,d2
	sub.w	d0,d3
	bcc.s	.l003fa
	clr.w	d3
.l003fa:
	moveq	#1,d0
	cmp.w	d3,d0
	bcc.s	.l00402
	move.w	d0,d3
.l00402:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left, the path starts with a drive 'X:': use that drive's current path
	bne.w	.l00504
	lea	path_str(a6),a2
	moveq	#1,d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	dc.w	$90bc,$0000,$0041		; sub.l	#$41,d0
	move.l	d0,drive(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#3,d0
	moveq	#-1,d1
	lea	path_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	move.l	buffer(a6),tmp_ptr(a6)
	move.l	drive(a6),d0
	addq.l	#1,d0
	move.w	d0,-(sp)
	move.l	tmp_ptr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	tmp_ptr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#71,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,result(a6)
	move.l	drive(a6),d0
	dc.w	$d0bc,$0000,$0041		; add.l	#$41,d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,':'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l0049c:
	move.l	tmp_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	tst.l	d0
	beq.w	.l004e0
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	move.l	tmp_ptr(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	jsr	$1548(a5)			; rt_chr: CHR$(d0): out d0/d1 = one-character temporary string
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	addq.l	#1,tmp_ptr(a6)
	bra.w	.l0049c
.l004e0:
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l00504:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	moveq	#1,d0
	lea	path_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,'\'
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l0055c
	moveq	#3,d1
	moveq	#1,d0
	lea	dir_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	path_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l0055c:
	move.l	$6c(a5),$68(a5)
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	path_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l00588:
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	lea	dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	5,'*.PRG'
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	fsel_path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	name_len(a6),d0
	tst.l	d0
	bne.w	.l005e6
	jsr	$1688(a5)			; rt_mouseon: MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
	lea	fsel_path_str(a6),a0
	lea	name_str(a6),a1
	jsr	$169c(a5)			; rt_fileselect: FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 = exit button (0 = Cancel), no name given: file selector
	move.l	d0,n(a6)
	move.l	$6c(a5),$68(a5)
	jsr	$168c(a5)			; rt_mouseoff: MOUSEOFF: hides the mouse (or increments the hide count)
	bra.w	.l005ec
.l005e6:
	moveq	#1,d0
	move.l	d0,n(a6)
.l005ec:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d1
	cmp.l	n(a6),d1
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
	beq.w	.l0061a
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l0061a:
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
	beq.w	.l006e4
	moveq	#4,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l0064e
	moveq	#0,d0
.l0064e:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l0068e
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	.l006de
.l0068e:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	47,$07,$1b,'l? Nur .PRG-Dateien k',$94,'nnen bearbeitet werden!'
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l006de:
	move.l	$6c(a5),$68(a5)
.l006e4:
	lea	fsel_path_str(a6),a1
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
	lea	fsel_path_str(a6),a1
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
	ble.s	.l00744
	move.l	d1,d0
.l00744:
	subq.l	#1,d0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	fsel_path_len(a6),d1
	sub.l	pos(a6),d1
	moveq	#1,d0
	lea	fsel_path_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.prg',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,prg_name_addr(a6)
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.tmp',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$1504(a5)			; rt_memory_string: MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
	move.l	d0,tmp_name_addr(a6)
	move.l	$6c(a5),$68(a5)
	move.l	#$640,d0
	move.l	d0,-(sp)
	move.w	#$80d0,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80d8,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	move.l	#$3e8,d0
	move.l	d0,-(sp)
	move.w	#$80dc,d0
	moveq	#1,d1
	move.l	#$20020,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,'BASLIB35',$00
	lea	lib_name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.PRG',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; rt_open: OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left out); unknown mode -> ERROR 54
	move.l	$6c(a5),$68(a5)
	move.l	buffer(a6),d2
	moveq	#28,d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62, the program's PRG header (28 bytes)
	move.l	buffer(a6),d1
	addq.l	#2,d1
	movea.l	d1,a0
	move.l	(a0),d1
	dc.w	$d2bc,$0000,$001c		; add.l	#$1c,d1
	moveq	#1,d0
	moveq	#0,d2
	jsr	$180c(a5)			; rt_seek: SEEK channel d0, position d1, mode d2 (0 when left out): Fseek; not open -> ERROR 56, not random -> ERROR 54
	move.l	buffer(a6),d2
	moveq	#48,d1				; the first 48 bytes of its data segment
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62
	moveq	#1,d0
	jsr	$14a8(a5)			; rt_close: CLOSE channel d0 (0: all channels 1-16)
	move.l	buffer(a6),d0
	movea.l	d0,a0
	move.l	(a0),d0
	moveq	#100,d1				; first long < 100: sets -$7f9c (pieces $146 linked, $1380-byte block kept)
	sub.l	d1,d0
	bge.w	.l008c0
	moveq	#-1,d0
	move.l	d0,small_prog(a6)
.l008c0:
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#7,d1
	btst	d1,d0				; bit 7 of data byte $2c: the program uses the FPU -> FPULIB35
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l008fc
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,'FPULIB35',$00
	lea	lib_name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l008fc:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	8,'Linking ',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	lea	lib_name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,' ...',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	move.l	$6c(a5),$68(a5)
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$002c		; add.l	#$2c,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#6,d1				; bit 6 of data byte $2c clear -> piece $141 is linked
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	not.l	d0
	move.l	d0,need_141(a6)
	moveq	#70,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	lib_name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#0,d4
	jsr	$16a0(a5)			; rt_open: OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left out); unknown mode -> ERROR 54
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	jsr	$151c(a5)			; rt_eof: EOF(channel d0): d0 = -1 at the end of file, else 0; not open -> ERROR 56, library not in the current directory: try c:\ (if drive C exists in _drvbits $4c2), else a:\
	tst.l	d0
	beq.w	.l009c2
	move.l	$4c2.l,d1
	moveq	#4,d0
	and.l	d1,d0
	tst.l	d0
	beq.w	.l009a8
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'c:\'
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	.l009be
.l009a8:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	3,'a:\'
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l009be:
	bra.w	.l009d2
.l009c2:
	moveq	#0,d1
	lea	lib_dir_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
.l009d2:
	moveq	#1,d0
	jsr	$14a8(a5)			; rt_close: CLOSE channel d0 (0: all channels 1-16)
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80d4,d0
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
	move.l	#$61a8,d0
	move.l	d0,-(sp)
	move.w	#$80e4,d0
	moveq	#1,d1
	move.l	#$30010,d2
	jsr	$13f0(a5)			; rt_dim: DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type), bounds on the stack; moves other arrays and clears the elements
	addq.l	#4,sp
	moveq	#85,d1
	moveq	#1,d0
	movem.l	d0-d1,-(sp)
	lea	lib_dir_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	lea	lib_name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	move.w	d1,d3
	move.l	d0,d2
	movem.l	(sp)+,d0-d1
	moveq	#127,d4
	addq.b	#1,d4
	jsr	$16a0(a5)			; rt_open: OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left out); unknown mode -> ERROR 54
	move.l	$6c(a5),$68(a5)
	move.l	buffer(a6),d2
	moveq	#28,d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,text_len(a6)
	move.l	buffer(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,lib_data_len(a6)
	tst.l	lib_data_len(a6)
	bne.w	.l00af2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	68,$07,$1b,'l? Bitte verwenden Sie eine BAS/FPULIB der Version 3.5 oder h',$94,'her!',$16
	jsr	$13e0(a5)			; rt_print_string: PRINT of the string d0 (address)/d1 (length) on the current output, no separator
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l00af2:
	cmpi.l	#$7d0,lib_data_len(a6)		; a data segment < 2000 bytes: stripped (gekuerzte) library
	bge.w	.l00bbe
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	72,$07,$1b,'l? Eine gek',$81,'rzte BAS/FPULIB kann nicht an das Programm gebunden werden',$00
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	77,'Bitte kopieren Sie eine ungek',$81,'rzte Version (> 70 kByte) in dieses Verzeichnis'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l00bbe:
	lea	lib_image(a6),a0
	move.l	a0,d1
	movea.l	d1,a0
	move.l	(a0),d1
	moveq	#64,d0
	add.l	a5,d0
	dc.w	$d0bc,$0000,$0014		; add.l	#$14,d0
	movea.l	d0,a0
	move.l	(a0),d0
	add.l	d1,d0
	move.l	d0,lib_image_addr(a6)
	move.l	lib_image_addr(a6),d2
	dc.w	$d4bc,$0000,$001c		; add.l	#$1c,d2
	move.l	text_len(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62, the whole library text goes into the image array behind the 28-byte header
	move.l	buffer(a6),d1
	move.l	lib_image_addr(a6),d2
	movea.l	d1,a1
	movea.l	d2,a2
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	move.l	buffer(a6),d2
	moveq	#14,d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62, the data segment's own header: size, ?, length of the dependency lists, length of the word table
	move.l	buffer(a6),d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	move.l	d0,lib_tab_hdr_len(a6)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,lib_tab_unknown(a6)
	move.l	buffer(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,dep_table_len(a6)
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,word_table_len(a6)
	move.l	lib_tab_hdr_len(a6),d0
	dc.w	$90bc,$0000,$000e		; sub.l	#$e,d0
	tst.l	d0
	ble.w	.l00c74
	move.l	lib_tab_hdr_len(a6),d1
	dc.w	$92bc,$0000,$000e		; sub.l	#$e,d1
	moveq	#1,d0
	moveq	#0,d2
	jsr	$180c(a5)			; rt_seek: SEEK channel d0, position d1, mode d2 (0 when left out): Fseek; not open -> ERROR 56, not random -> ERROR 54
.l00c74:
	lea	dep_list(a6),a0
	move.l	a0,d0
	movea.l	d0,a0
	move.l	(a0),d0
	moveq	#64,d2
	add.l	a5,d2
	dc.w	$d4bc,$0000,$0014		; add.l	#$14,d2
	movea.l	d2,a0
	move.l	(a0),d2
	add.l	d0,d2
	move.l	dep_table_len(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62, per piece: the list of pieces it needs (negative word ends/starts a list)
	moveq	#0,d0
	move.l	d0,i(a6)
	move.l	#$640,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l00cea
.l00cb0:
	movea.l	dep_list(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	.l00ce0				; negative word: start of the next piece's list; dep_start(piece) = index + 1
	addq.l	#1,piece_count(a6)
	move.l	i(a6),d0
	addq.l	#1,d0
	movea.l	dep_start(a6),a2
	move.l	piece_count(a6),d1
	add.l	d1,d1
	add.l	d1,d1
	adda.l	d1,a2
	move.l	d0,(a2)
.l00ce0:
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00cea:
	cmp.l	a3,d0
	ble.w	.l00cb0
	movea.l	(sp)+,a3
	lea	word_piece(a6),a0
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
	move.l	word_table_len(a6),d1
	moveq	#1,d0
	jsr	$1810(a5)			; rt_get_block: GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62, per text word: the piece number (bits 0-11), bit 15 = pc-relative
	moveq	#1,d0
	jsr	$14a8(a5)			; rt_close: CLOSE channel d0 (0: all channels 1-16)
	moveq	#0,d0
	move.l	d0,i(a6)
	moveq	#13,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l00d50
.l00d36:
	movea.l	word_piece(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$140,(a2)			; the 14 header words belong to piece $140
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l00d50:
	cmp.l	a3,d0
	ble.w	.l00d36
	movea.l	(sp)+,a3
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(scan_program_needs-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
.l00d72:
	moveq	#0,d0
	move.w	more_progs_len(a6),d0
	tst.l	d0
	beq.w	.l00e36
	move.l	$6c(a5),$68(a5)
	lea	more_progs_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	1,','
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
	move.l	pos(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	more_progs_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	next_prog_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	move.l	pos(a6),d0
	addq.l	#1,d0
	moveq	#-1,d1
	lea	more_progs_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	more_progs_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	next_prog_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	lib_dir_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d0
	move.w	next_prog_len(a6),d0
	move.l	$6c(a5),$68(a5)
	tst.l	d0
	beq.w	.l00e32
	lea	next_prog_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(scan_program_needs-code).l
	addq.l	#6,sp
	move.l	$6c(a5),$68(a5)
.l00e32:
	bra.w	.l00d72
.l00e36:
	move.l	#$140,-(sp)			; piece $140 (start-up code) is always linked
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,n(a6)
	move.l	force_pieces_max(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	n(a6),d0
	bra.w	.l00e70
.l00e5a:
	move.l	n(a6),-(sp)			; pieces 0..force_pieces_max (option ' -n') are always linked
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
	move.l	n(a6),d0
	addq.l	#1,d0
	move.l	d0,n(a6)
.l00e70:
	cmp.l	a3,d0
	ble.w	.l00e5a
	movea.l	(sp)+,a3
	move.l	small_prog(a6),d0
	tst.l	d0
	beq.w	.l00e90
	move.l	#$146,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
.l00e90:
	move.l	need_141(a6),d0
	tst.l	d0
	beq.w	.l00ea8
	move.l	#$141,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
.l00ea8:
	tst.l	noinf(a6)
	bne.w	.l00ebe
	move.l	#$13f,-(sp)			; piece $13f unless -NOINF
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
.l00ebe:
	moveq	#16,d0
	move.l	d0,-(sp)
	movea.l	lib_image(a6),a0
	move.w	$2(a0),d0
	ext.l	d0
	move.l	d0,d1
	move.l	(sp)+,d0
	lsl.l	d0,d1
	move.l	d1,-(sp)
	movea.l	lib_image(a6),a0
	move.w	$4(a0),d0
	ext.l	d0
	move.l	d0,d2
	move.l	(sp)+,d1
	moveq	#0,d0
	subq.w	#1,d0
	and.l	d2,d0
	or.l	d1,d0
	move.l	d0,lib_text_len(a6)
	moveq	#0,d0
	move.l	d0,kept_words(a6)
	moveq	#0,d0
	move.l	d0,word_index(a6)
	move.l	lib_text_len(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00f1c
	divs.w	d1,d0
	bvs.s	.l00f1c
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00f24
.l00f1c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00f24:
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	word_index(a6),d0
	bra.w	.l00f82
.l00f30:
	move.l	kept_words(a6),d0		; new_pos(i) = number of kept words before word i
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	movea.l	piece_used(a6),a2
	move.l	a2,-(sp)
	movea.l	word_piece(a6),a2
	move.l	word_index(a6),d0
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
	beq.w	.l00f78
	addq.l	#1,kept_words(a6)
.l00f78:
	move.l	word_index(a6),d0
	addq.l	#1,d0
	move.l	d0,word_index(a6)
.l00f82:
	cmp.l	a3,d0
	ble.w	.l00f30
	movea.l	(sp)+,a3
	moveq	#0,d0
	move.l	d0,word_index(a6)
	move.l	lib_text_len(a6),d0
	dc.w	$d0bc,$0000,$001c		; add.l	#$1c,d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l00fb2
	divs.w	d1,d0
	bvs.s	.l00fb2
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l00fba
.l00fb2:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l00fba:
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	word_index(a6),d0
	bra.w	relink_loop_test

;------------------------------------------------------------------------------
; Body of the FOR loop over library text words i (-$7fc8) inside the main program: copies word i to its new place new_pos(i) in the same array (compaction in place).
; Words dropped (new_pos(i) = new_pos(i+1)) are skipped; words without bit 15 in the piece table are copied as they are.
; Pc-relative words: a Bcc/BSR.s ($6xxx with a byte displacement) gets its displacement recomputed from new_pos; a new displacement of 0 becomes nop ($4e71).
;------------------------------------------------------------------------------
relink_library_word:
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	cmp.l	d1,d0
	beq.w	relink_next_word
	movea.l	word_piece(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	tst.l	d0
	bge.w	relink_copy_plain_word
	moveq	#12,d1
	move.l	d1,-(sp)
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsr.l	d1,d0				; opcode >> 12 = 6: Bcc/BRA/BSR
	subq.l	#6,d0
	bne.w	B16
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#0,d0
	subq.b	#1,d0
	and.l	d1,d0
	move.l	d0,result(a6)			; byte displacement; 0 means a 16-bit displacement follows
	tst.l	result(a6)
	bne.w	.l01052
	jmp	(B16-code).l
.l01052:
	moveq	#127,d0
	cmp.l	result(a6),d0
	bge.w	.l01064
	subi.l	#$100,result(a6)
.l01064:
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	new_pos(a6),a2
	move.l	result(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l0109e
	divs.w	d1,d0
	bvs.s	.l0109e
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l010a6
.l0109e:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l010a6:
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
	move.l	d0,new_disp(a6)
	tst.l	new_disp(a6)
	bne.w	.l010f2
	movea.l	lib_image(a6),a2
	move.l	a2,-(sp)
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	movea.l	a2,a0
	movea.l	(sp)+,a2
	move.w	(a0),d0
	ext.l	d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	#$4e71,(a2)			; $4e71 = nop (a short branch to the next instruction)
	bra.w	.l0113a
.l010f2:
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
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
	movea.l	lib_image(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	new_pos(a6),a2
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
.l0113a:
	bra.w	relink_branch_done

;------------------------------------------------------------------------------
; Pc-relative instruction with a 16-bit displacement (Bcc.w, or any other instruction flagged pc-relative): copies the opcode word, steps to the extension word,
; and stores (new_pos(i + d/2) - new_pos(i)) * 2 as the new displacement.
;------------------------------------------------------------------------------
B16:
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_image(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	new_pos(a6),a2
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
	addq.l	#1,word_index(a6)
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,result(a6)
	moveq	#1,d1
	move.l	d1,-(sp)
	movea.l	new_pos(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,d1
	move.l	d1,-(sp)
	movea.l	new_pos(a6),a2
	move.l	result(a6),d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l011c4
	divs.w	d1,d0
	bvs.s	.l011c4
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l011cc
.l011c4:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l011cc:
	add.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	(sp)+,d1
	sub.l	d1,d0
	move.l	(sp)+,d1
	lsl.l	d1,d0
	movea.l	lib_image(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	new_pos(a6),a2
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

;------------------------------------------------------------------------------
; Part of the relink loop: after a fixed pc-relative instruction, continue with the next word.
;------------------------------------------------------------------------------
relink_branch_done:
	bra.w	relink_next_word

;------------------------------------------------------------------------------
; Part of the relink loop: copies an ordinary (not pc-relative) word to its new place new_pos(i).
;------------------------------------------------------------------------------
relink_copy_plain_word:
	movea.l	lib_image(a6),a2
	move.l	word_index(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_image(a6),a2
	move.l	d0,-(sp)
	move.l	a2,-(sp)
	movea.l	new_pos(a6),a2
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

;------------------------------------------------------------------------------
; Part of the relink loop: i = i + 1 (NEXT).
;------------------------------------------------------------------------------
relink_next_word:
	move.l	word_index(a6),d0
	addq.l	#1,d0
	move.l	d0,word_index(a6)

;------------------------------------------------------------------------------
; Part of the relink loop: loop test (i <= last word); after the loop: length of the linked text, the optional removal of a $1380-byte block,
; the new program header and writing NAME.TMP (see the main program header).
;------------------------------------------------------------------------------
relink_loop_test:
	cmp.l	a3,d0
	ble.w	relink_library_word
	movea.l	(sp)+,a3
	move.l	kept_words(a6),d0
	add.l	d0,d0
	move.l	d0,size(a6)
	move.l	small_prog(a6),d0
	not.l	d0
	tst.l	d0
	beq.w	.l0130c
	movea.l	new_pos(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#16,d1
	sub.l	d1,d0
	bne.w	.l0130c				; seems to remove a $9c0-word ($1380-byte) block from the start-up code when -$7f9c is clear
	movea.l	lib_image(a6),a0
	move.w	$22(a0),d0
	ext.l	d0
	moveq	#2,d1
	movem.l	d0-d1,-(sp)
	move.w	d1,d2
	ext.l	d2
	cmp.l	d1,d2
	bne.s	.l0129c
	divs.w	d1,d0
	bvs.s	.l0129c
	ext.l	d0
	addq.l	#8,sp
	bra.s	.l012a4
.l0129c:
	movem.l	(sp)+,d0-d1
	jsr	$143c(a5)			; rt_long_intdiv: integer division of longs (\): d0 = d0 \ d1, truncated, signed
.l012a4:
	dc.w	$d0bc,$0000,$0011		; add.l	#$11,d0
	move.l	d0,block_start(a6)
	move.l	block_start(a6),d0
	move.l	d0,i(a6)
	move.l	kept_words(a6),d0
	dc.w	$90bc,$0000,$09c0		; sub.l	#$9c0,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l012fc
.l012ce:
	movea.l	lib_image(a6),a2
	move.l	i(a6),d0
	dc.w	$d0bc,$0000,$09c0		; add.l	#$9c0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	movea.l	lib_image(a6),a2
	move.l	i(a6),d1
	add.l	d1,d1
	adda.l	d1,a2
	move.w	d0,(a2)
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l012fc:
	cmp.l	a3,d0
	ble.w	.l012ce
	movea.l	(sp)+,a3
	subi.l	#$1380,size(a6)
.l0130c:
	move.l	size(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	swap	d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$2(a0)			; new text length in the library's header
	move.l	size(a6),d0
	dc.w	$90bc,$0000,$001c		; sub.l	#$1c,d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$4(a0)
	move.l	prog_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	prg_name_addr(a6),-(sp)
	jsr	(gemdos_fopen-code).l		; open the program (mode 0)
	addq.l	#8,sp
	move.l	(sp)+,prog_handle(a6)
	move.l	tmp_handle(a6),-(sp)
	move.l	tmp_name_addr(a6),-(sp)
	jsr	(gemdos_fcreate-code).l		; create NAME.TMP
	addq.l	#4,sp
	move.l	(sp)+,tmp_handle(a6)
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,text_len(a6)
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$000a		; add.l	#$a,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,bss_len(a6)
	move.l	#$1,-(sp)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp
	move.l	buffer(a6),d0
	addq.l	#6,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$6(a0)
	move.l	buffer(a6),d0
	addq.l	#8,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$8(a0)
	cmpi.l	#$100,text_len(a6)		; program text is only the $100-byte loader: add the library's BSS
	bne.w	.l01418
	movea.l	lib_image(a6),a0
	move.w	$c(a0),d0
	ext.l	d0
	move.l	d0,d1
	moveq	#16,d2
	move.l	d1,-(sp)
	movea.l	lib_image(a6),a0
	move.w	$a(a0),d0
	ext.l	d0
	move.l	(sp)+,d1
	lsl.l	d2,d0
	add.l	bss_len(a6),d0
	add.l	d1,d0
	move.l	d0,bss_len(a6)
.l01418:
	move.l	bss_len(a6),d0
	swap	d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$a(a0)
	move.l	bss_len(a6),d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$c(a0)
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$000e		; add.l	#$e,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$e(a0)
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$0010		; add.l	#$10,d0
	movea.l	d0,a0
	move.w	(a0),d0
	ext.l	d0
	movea.l	lib_image(a6),a0
	move.w	d0,$10(a0)
	movea.l	lib_image(a6),a0
	move.w	#$0,$16(a0)
	movea.l	lib_image(a6),a0
	move.w	#$1,$18(a0)			; prgflags = 1 (fastload), absflag = 0
	movea.l	lib_image(a6),a0
	move.w	#$0,$1a(a0)
	lea	lib_image(a6),a0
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
	move.l	size(a6),-(sp)
	move.l	tmp_handle(a6),-(sp)
	jsr	(gemdos_fwrite-code).l		; write header + linked library text
	addq.l	#4,sp
	move.l	(sp)+,size(a6)
	addq.l	#4,sp
	moveq	#52,d0
	move.l	d0,size(a6)
	move.l	buffer(a6),-(sp)
	move.l	size(a6),-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	addq.l	#4,sp
	move.l	(sp)+,size(a6)
	addq.l	#4,sp
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$0030		; add.l	#$30,d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	moveq	#96,d1				; data byte $30 must be $60: compiled with COMPILER 3.5 or later
	sub.l	d1,d0
	beq.w	.l015a6
	move.l	tmp_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,tmp_handle(a6)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.w	d1,d3
	move.l	d0,d2
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'.TMP',$c9
	jsr	$13dc(a5)			; rt_string_concat: string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR 15
	jsr	$16d4(a5)			; rt_kill: KILL name d0/d1: Fdelete; errors -> TOS error
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	43,'Es k',$94,'nnen nur Programme ge',$27,'cutlib',$27,'t werden,'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	49,'die mit COMPILER 3.5 oder h',$94,'her ',$81,'bersetzt wurden.'
	jsr	$13e8(a5)			; rt_print_string_newline: PRINT of the string d0/d1 followed by a new line (CR LF)
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l015a6:
	move.l	#$1,-(sp)
	move.l	#$ffffffcc,-(sp)		; seek back 52 bytes and copy the rest of the program in 60000-byte blocks
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp
.l015c0:
	move.l	#$ea60,size(a6)
	move.l	buffer(a6),-(sp)
	move.l	size(a6),-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	addq.l	#4,sp
	move.l	(sp)+,size(a6)
	addq.l	#4,sp
	move.l	size(a6),written(a6)
	move.l	buffer(a6),-(sp)
	move.l	written(a6),-(sp)
	move.l	tmp_handle(a6),-(sp)
	jsr	(gemdos_fwrite-code).l
	addq.l	#4,sp
	move.l	(sp)+,written(a6)
	addq.l	#4,sp
	move.l	size(a6),d0
	cmp.l	written(a6),d0
	beq.w	.l0161a
	jsr	(close_all_files-code).l
	moveq	#61,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends, ERROR 61 when fewer bytes were written than read (disk full)
.l0161a:
	tst.l	size(a6)
	seq	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l015c0
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,prog_handle(a6)
	move.l	tmp_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,tmp_handle(a6)
	move.l	prg_name_addr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name_addr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set, Fdelete NAME.PRG
	addq.l	#6,sp
	move.l	d0,result(a6)
	moveq	#-36,d0
	cmp.l	result(a6),d0
	bne.w	.l016c6				; -36 (access denied): close handles 6..32 and try again
	moveq	#6,d0
	move.l	d0,i(a6)
	moveq	#32,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l0169e
.l01684:
	move.l	i(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l0169e:
	cmp.l	a3,d0
	ble.w	.l01684
	movea.l	(sp)+,a3
	move.l	prg_name_addr(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	prg_name_addr(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#65,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#6,sp
	move.l	d0,result(a6)
.l016c6:
	move.l	result(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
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
	jsr	$17b4(a5)			; rt_name_as: NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names -> ERROR 5, failure -> TOS error, rename NAME.TMP to NAME.PRG
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program

scan_program_needs_restore:
	lea	jn_option_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a2
	move.l	a2,-(a0)
	move.l	a0,-(a2)
	rts

;------------------------------------------------------------------------------
; PROCEDURE scan_program_needs(name$) (parameter -$7f3c): adds '.PRG' when the name has no extension, opens the compiled program,
; skips its header and text, reads 48 bytes, skips the parts given there and reads the program's runtime-use bit table (long at +$24 = its length in bytes).
; Reports 'Library-Tabelle fehlt.' and ENDs when the table is empty; otherwise calls mark_piece_needed(n) for every bit n set.
;------------------------------------------------------------------------------
scan_program_needs:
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
	pea	scan_program_needs_restore(pc)
	move.l	$6c(a5),$68(a5)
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
	ble.s	.l017b2
	move.l	d1,d0
.l017b2:
	move.l	d0,pos(a6)
	move.l	$6c(a5),$68(a5)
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
	bne.w	.l0180c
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
.l0180c:
	move.l	$6c(a5),$68(a5)
	moveq	#1,d0
	move.l	d0,i(a6)
	moveq	#0,d0
	move.w	s_len(a6),d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l01854
.l0182a:
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	lea	s_str(a6),a2
	move.l	i(a6),d0
	jsr	$13b4(a5)			; rt_asc: ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end; handles FIELD strings
	move.b	d0,(a0)
	move.l	$6c(a5),$68(a5)
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l01854:
	cmp.l	a3,d0
	ble.w	.l0182a
	movea.l	(sp)+,a3
	move.l	i(a6),d0
	add.l	buffer(a6),d0
	subq.l	#1,d0
	movea.l	d0,a0
	moveq	#0,d0				; the name as a C string in the buffer
	move.b	d0,(a0)
	move.l	prog_handle(a6),-(sp)
	move.l	#$0,-(sp)
	move.l	buffer(a6),-(sp)
	jsr	(gemdos_fopen-code).l
	addq.l	#8,sp
	move.l	(sp)+,prog_handle(a6)
	move.l	buffer(a6),-(sp)
	move.l	#$1c,-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp
	move.l	#$1,-(sp)
	move.l	buffer(a6),d0
	addq.l	#2,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l
	lea	$c(sp),sp
	move.l	buffer(a6),-(sp)
	move.l	#$30,-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	lea	$c(sp),sp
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
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fseek-code).l		; skip text + data + BSS + symbols given in the 48 bytes
	lea	$c(sp),sp
	move.l	buffer(a6),d0
	dc.w	$d0bc,$0000,$0024		; add.l	#$24,d0
	movea.l	d0,a0
	move.l	(a0),d0
	move.l	d0,size(a6)
	move.l	buffer(a6),-(sp)
	move.l	size(a6),-(sp)
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fread-code).l
	addq.l	#4,sp
	move.l	(sp)+,size(a6)
	addq.l	#4,sp
	move.l	prog_handle(a6),-(sp)
	jsr	(gemdos_fclose-code).l
	move.l	(sp)+,prog_handle(a6)
	tst.l	size(a6)
	bne.w	.l019b8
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
	moveq	#1,d0
	jsr	$1540(a5)			; rt_input_chars: INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out d0/d1 = temporary string
	lea	path_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	jsr	$1390(a5)			; rt_end: END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
.l019b8:
	moveq	#0,d0
	move.l	d0,n(a6)
	move.l	size(a6),d0
	lsl.l	#3,d0
	subq.l	#1,d0
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	n(a6),d0
	bra.w	.l01a10
.l019d2:
	moveq	#3,d1				; bit n of the runtime-use table set: link piece n
	move.l	n(a6),d0
	lsr.l	d1,d0
	add.l	buffer(a6),d0
	movea.l	d0,a0
	moveq	#0,d0
	move.b	(a0),d0
	move.l	n(a6),d2
	moveq	#7,d1
	and.l	d2,d1
	btst	d1,d0
	sne	d0
	ext.w	d0
	ext.l	d0
	tst.l	d0
	beq.w	.l01a06
	move.l	n(a6),-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
.l01a06:
	move.l	n(a6),d0
	addq.l	#1,d0
	move.l	d0,n(a6)
.l01a10:
	cmp.l	a3,d0
	ble.w	.l019d2
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Option ' -n' at the end of the name (-$7f42): when the last 5 characters start with ' -' and VAL of the last 3 is not 0,
; sets force_pieces_max (-$7f70) to it, cuts the option off and trims the name.
;------------------------------------------------------------------------------
parse_piece_count_option:
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a2a
	moveq	#0,d0
.l01a2a:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01a3c
	move.w	d0,d3
.l01a3c:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l01ac8
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01a5c
	moveq	#0,d0
.l01a5c:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	jsr	$154c(a5)			; rt_val: VAL of the string d0/d1: out d0/d1/d4 = double
	jsr	$1394(a5)			; rt_double_to_long: double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
	move.l	d0,tmp_ptr(a6)
	move.l	$6c(a5),$68(a5)
	move.l	tmp_ptr(a6),d0
	tst.l	d0
	beq.w	.l01ac8
	move.l	tmp_ptr(a6),force_pieces_max(a6)
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
.l01ac8:
	move.l	$6c(a5),$68(a5)
	rts

;------------------------------------------------------------------------------
; Option ' -xxx' at the end of the name (-$7f42) where all three x are one of 'jJnN': stores the three letters in -$7f36,
; cuts the option off and trims the name. Returns at once (NIX) when a letter is not J/N.
;------------------------------------------------------------------------------
parse_jn_option:
	moveq	#5,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01ae0
	moveq	#0,d0
.l01ae0:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d0
	cmp.w	d3,d0
	bcc.s	.l01af2
	move.w	d0,d3
.l01af2:
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	2,' -',$cb
	jsr	$14c0(a5)			; rt_string_compare: compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
	bne.w	.l01c36
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b20
	moveq	#0,d0
.l01b20:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b2e
	move.w	d4,d1
.l01b2e:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	.l01b40
	jmp	(NIX-code).l
.l01b40:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#2,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01b64
	moveq	#0,d0
.l01b64:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01b72
	move.w	d4,d1
.l01b72:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	.l01b84
	jmp	(NIX-code).l
.l01b84:
	move.l	$6c(a5),$68(a5)
	jsr	$13ec(a5)			; rt_string_constant: string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length; returns past it
	dc.b	4,'jJnN',$ef
	move.w	d1,d3
	move.l	d0,d2
	moveq	#1,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01ba8
	moveq	#0,d0
.l01ba8:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	moveq	#1,d4
	cmp.w	d1,d4
	bcc.s	.l01bb6
	move.w	d4,d1
.l01bb6:
	moveq	#1,d4
	jsr	$1554(a5)			; rt_instr: INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
	tst.l	d0
	bne.w	.l01bc8
	jmp	(NIX-code).l
.l01bc8:
	move.l	$6c(a5),$68(a5)
	moveq	#3,d1
	lea	name_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01bde
	moveq	#0,d0
.l01bde:
	addq.w	#1,d0
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	jn_option_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	name_len(a6),d1
	subq.l	#4,d1
	moveq	#1,d0
	lea	name_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	name_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	lea	name_str(a6),a1
	jsr	$146c(a5)			; rt_string_var_value: value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address, d1 = length
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	jsr	(trim_string-code).l
	lea	s_str(a6),a0
	move.w	(sp)+,-(a0)
	movea.l	(sp)+,a1
	move.l	a1,-(a0)
	move.l	a0,-(a1)
	move.l	$6c(a5),$68(a5)
.l01c36:
	move.l	$6c(a5),$68(a5)

;------------------------------------------------------------------------------
; Just rts (NIX = nothing): the early exit of parse_jn_option.
;------------------------------------------------------------------------------
NIX:
	rts

trim_string_restore:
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
; PROCEDURE trim_string(R s$) (parameter -$7f3c, by reference: the result goes back into the caller's variable):
; removes spaces and tabs from the end, then from the start of the string.
;------------------------------------------------------------------------------
trim_string:
	lea	$4(sp),a1
	lea	s_str(a6),a2
	movea.l	(a2),a0
	move.l	a0,-(sp)
	move.l	sp,-(a0)
	move.w	$4(a2),-(sp)
	move.w	(a1)+,d1
	move.l	(a1)+,d0
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	pea	trim_string_restore(pc)
	move.l	$6c(a5),$68(a5)
.l01c78:
	moveq	#1,d1
	lea	s_str(a6),a2
	move.w	$4(a2),d0
	sub.w	d1,d0
	bcc.s	.l01c88
	moveq	#0,d0
.l01c88:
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
	bcc.s	.l01cb0
	moveq	#0,d0
.l01cb0:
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
	beq.w	.l01cfe
	move.l	$6c(a5),$68(a5)
	moveq	#0,d1
	move.w	s_len(a6),d1
	subq.l	#1,d1
	moveq	#1,d0
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	.l01c78
.l01cfe:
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
	beq.w	.l01d6a
	move.l	$6c(a5),$68(a5)
	moveq	#2,d0
	moveq	#-1,d1
	lea	s_str(a6),a2
	jsr	$17f0(a5)			; rt_mid: MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
	lea	s_str(a6),a2
	jsr	$1450(a5)			; rt_string_assign: assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer; GC, ERROR 7 when full)
	move.l	$6c(a5),$68(a5)
	bra.w	.l01cfe
.l01d6a:
	rts

check_gemdos_error_restore:
	move.l	(sp)+,piece_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE check_gemdos_error(r) (parameter -$7ff4): when the GEMDOS result r is negative, closes the open files
; and raises ERROR 57 - r*256 (error 57 with the TOS error code in the high byte).
; Parameters (from the stack): piece_par
; The variables' values before the call are restored on return (check_gemdos_error_restore).
;------------------------------------------------------------------------------
check_gemdos_error:
	lea	$4(sp),a1
	lea	piece_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	check_gemdos_error_restore(pc)
	tst.l	piece_par(a6)
	bge.w	.l01d9e
	jsr	(close_all_files-code).l
	move.l	piece_par(a6),d1
	lsl.l	#8,d1
	moveq	#57,d0				; error 57 + GEMDOS code * 256
	sub.l	d1,d0
	jsr	$1468(a5)			; rt_error: ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints the message and ends
.l01d9e:
	rts

gemdos_fcreate_restore:
	lea	$14(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,name_count_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fcreate(name_addr, R handle) (parameters -$7fbc, -$7fb4): Fcreate (GEMDOS 60) with attribute 0;
; the handle is returned through the second parameter; errors via check_gemdos_error.
; Parameters (from the stack): name_count_par, handle_par
; The variables' values before the call are restored on return (gemdos_fcreate_restore).
;------------------------------------------------------------------------------
gemdos_fcreate:
	lea	$4(sp),a1
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fcreate_restore(pc)
	moveq	#0,d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#60,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,handle_par(a6)
	move.l	handle_par(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	rts

gemdos_fopen_restore:
	lea	$1c(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,mode_par(a6)
	move.l	(sp)+,name_count_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fopen(name_addr, mode, R handle) (parameters -$7fbc, -$7fe0, -$7fb4): Fopen (GEMDOS 61);
; the handle is returned through the third parameter; errors via check_gemdos_error.
; Parameters (from the stack): name_count_par, mode_par, handle_par
; The variables' values before the call are restored on return (gemdos_fopen_restore).
;------------------------------------------------------------------------------
gemdos_fopen:
	lea	$4(sp),a1
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	mode_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fopen_restore(pc)
	move.l	mode_par(a6),d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#61,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#8,sp
	move.l	d0,handle_par(a6)
	move.l	handle_par(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	rts

gemdos_fseek_restore:
	move.l	(sp)+,mode_par(a6)
	lea	$14(sp),a1
	lea	pos(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fseek(handle, R offset, mode) (parameters -$7fb4, -$7fd8, -$7fe0): Fseek (GEMDOS 66);
; the new position is returned in the offset parameter; errors via check_gemdos_error.
; Parameters (from the stack): handle_par, pos, mode_par
; The variables' values before the call are restored on return (gemdos_fseek_restore).
;------------------------------------------------------------------------------
gemdos_fseek:
	lea	$4(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	mode_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fseek_restore(pc)
	move.l	mode_par(a6),d0
	move.w	d0,-(sp)
	move.l	handle_par(a6),d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	moveq	#66,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$a(sp),sp
	move.l	d0,pos(a6)
	move.l	pos(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	rts

gemdos_fread_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fread(handle, R count, buffer) (parameters -$7fb4, -$7fbc, -$7fd8): Fread (GEMDOS 63);
; the number of bytes read is returned in count; errors via check_gemdos_error.
; Parameters (from the stack): handle_par, name_count_par, pos
; The variables' values before the call are restored on return (gemdos_fread_restore).
;------------------------------------------------------------------------------
gemdos_fread:
	lea	$4(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fread_restore(pc)
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	handle_par(a6),d0
	move.w	d0,-(sp)
	moveq	#63,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,name_count_par(a6)
	move.l	name_count_par(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	rts

gemdos_fwrite_restore:
	move.l	(sp)+,pos(a6)
	lea	$14(sp),a1
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	move.l	(sp)+,handle_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fwrite(handle, R count, buffer) (parameters -$7fb4, -$7fbc, -$7fd8): Fwrite (GEMDOS 64);
; the number of bytes written is returned in count; errors via check_gemdos_error.
; Parameters (from the stack): handle_par, name_count_par, pos
; The variables' values before the call are restored on return (gemdos_fwrite_restore).
;------------------------------------------------------------------------------
gemdos_fwrite:
	lea	$4(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	name_count_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	lea	pos(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fwrite_restore(pc)
	move.l	pos(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	pos(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	name_count_par(a6),d0
	swap	d0
	ext.l	d0
	move.w	d0,-(sp)
	move.l	handle_par(a6),d0
	move.w	d0,-(sp)
	moveq	#64,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	lea	$c(sp),sp
	move.l	d0,name_count_par(a6)
	move.l	name_count_par(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	rts

gemdos_fclose_restore:
	lea	$c(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE gemdos_fclose(R handle) (parameter -$7fb4): Fclose (GEMDOS 62), checks the result and sets the handle to 0.
; Parameters (from the stack): handle_par
; The variables' values before the call are restored on return (gemdos_fclose_restore).
;------------------------------------------------------------------------------
gemdos_fclose:
	lea	$4(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	gemdos_fclose_restore(pc)
	bra.w	gemdos_fclose_body

gemdos_fclose_body_restore:
	move.l	(sp)+,result(a6)
	rts

;------------------------------------------------------------------------------
; Body of gemdos_fclose with LOCAL -$7fa4 (the GEMDOS result).
; LOCAL: result
; The variables' values before the call are restored on return (gemdos_fclose_body_restore).
;------------------------------------------------------------------------------
gemdos_fclose_body:
	move.l	result(a6),-(sp)
	pea	gemdos_fclose_body_restore(pc)
	move.l	handle_par(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	move.l	d0,result(a6)
	move.l	result(a6),-(sp)
	jsr	(check_gemdos_error-code).l
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,handle_par(a6)
	rts

close_file_quietly_restore:
	lea	$c(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(a1)
	move.l	(sp)+,-(a0)
	rts

;------------------------------------------------------------------------------
; PROCEDURE close_file_quietly(R handle) (parameter -$7fb4): when the handle is not 0, Fclose (GEMDOS 62) without error check, handle = 0.
; Parameters (from the stack): handle_par
; The variables' values before the call are restored on return (close_file_quietly_restore).
;------------------------------------------------------------------------------
close_file_quietly:
	lea	$4(sp),a1
	lea	handle_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	close_file_quietly_restore(pc)
	move.l	handle_par(a6),d0
	tst.l	d0
	beq.w	.l0206a
	move.l	handle_par(a6),d0
	move.w	d0,-(sp)
	moveq	#62,d0
	move.w	d0,-(sp)
	jsr	$1690(a5)			; rt_gemdos: GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with flags set
	addq.l	#4,sp
	moveq	#0,d0
	move.l	d0,handle_par(a6)
.l0206a:
	rts

;------------------------------------------------------------------------------
; Closes the program file (-$7f98) and the output file NAME.TMP (-$7f78) quietly (used before an error).
;------------------------------------------------------------------------------
close_all_files:
	move.l	prog_handle(a6),-(sp)
	jsr	(close_file_quietly-code).l
	move.l	(sp)+,prog_handle(a6)
	move.l	tmp_handle(a6),-(sp)
	jsr	(close_file_quietly-code).l
	move.l	(sp)+,tmp_handle(a6)
	rts

mark_piece_needed_restore:
	move.l	(sp)+,piece_par(a6)
	rts

;------------------------------------------------------------------------------
; PROCEDURE mark_piece_needed(n) (parameter -$7ff4): marks library piece n as linked (piece_used(n) = 1) and, recursively,
; every piece in n's list of needed pieces (dep_list from dep_start(n) up to the word before the next list).
; Piece $146 is only taken when -$7f9c is set.
; Parameters (from the stack): piece_par
; The variables' values before the call are restored on return (mark_piece_needed_restore).
;------------------------------------------------------------------------------
mark_piece_needed:
	lea	$4(sp),a1
	lea	piece_par(a6),a0
	move.l	(a0)+,-(sp)
	move.l	(a1)+,-(a0)
	pea	mark_piece_needed_restore(pc)
	bra.w	mark_piece_body

mark_piece_body_restore:
	move.l	(sp)+,i(a6)
	rts

;------------------------------------------------------------------------------
; Body of mark_piece_needed with LOCAL -$7ff8 (the index into the dependency list).
; LOCAL: i
; The variables' values before the call are restored on return (mark_piece_body_restore).
;------------------------------------------------------------------------------
mark_piece_body:
	move.l	i(a6),-(sp)
	pea	mark_piece_body_restore(pc)
	cmpi.l	#$146,piece_par(a6)		; piece $146 only when -$7f9c is set
	bne.w	.l020c8
	tst.l	small_prog(a6)
	bne.w	.l020c8
	rts
.l020c8:
	movea.l	piece_used(a6),a2
	move.l	piece_par(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	tst.l	d0
	bne.w	.l02178
	movea.l	piece_used(a6),a2
	move.l	piece_par(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	moveq	#1,d0
	move.l	d0,(a2)
	movea.l	dep_start(a6),a2
	move.l	piece_par(a6),d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	d0,i(a6)
	movea.l	dep_start(a6),a2
	move.l	piece_par(a6),d0
	addq.l	#1,d0
	add.l	d0,d0
	add.l	d0,d0
	adda.l	d0,a2
	move.l	(a2),d0
	subq.l	#2,d0				; up to the word before the next list's marker
	move.l	a3,-(sp)
	movea.l	d0,a3
	move.l	i(a6),d0
	bra.w	.l02170
.l02124:
	movea.l	piece_used(a6),a2
	move.l	a2,-(sp)
	movea.l	dep_list(a6),a2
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
	bne.w	.l02166
	movea.l	dep_list(a6),a2
	move.l	i(a6),d0
	add.l	d0,d0
	adda.l	d0,a2
	move.w	(a2),d0
	ext.l	d0
	move.l	d0,-(sp)
	jsr	(mark_piece_needed-code).l
	addq.l	#4,sp
.l02166:
	move.l	i(a6),d0
	addq.l	#1,d0
	move.l	d0,i(a6)
.l02170:
	cmp.l	a3,d0
	ble.w	.l02124
	movea.l	(sp)+,a3
.l02178:
	rts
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
