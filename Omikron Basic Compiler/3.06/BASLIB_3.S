; BASLIB_3  -  Omikron BASIC runtime library (OMIKRON.BASLIB 3.05 (C) 1988 ASY)
;
; Devpac source, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives BASLIB_3 byte for byte:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o BASLIB_3 BASLIB_3.S
;
; The runtime library that the programs of the compiler load at start-up (OMIKRON.BASLIB 3.05 (C) 1988 ASY).
;
; (-Fbin: the program header is written in the source, the library being marked as needing
; no relocation by GEMDOS (the word $ffff ending its header), which -Ftos does not write.)
;
; BASLIB.REL and BASLIB.REQ (BASLIB_REL.S, BASLIB_REQ.S) are the tables CUTLIB cuts it with.
;
; Names and descriptions of internal routines carried from the routines whose code matches in: 3.05 (584).
;
; The library starts with lea -2(pc),a6 and a bra.w over the code that moves everything from a5_base on up by
; $1380, clearing the room it leaves: that is the runtime's variable area, which a compiled program reaches
; through a5.  After it, at $1380(a5), is the jump table: a bra.w to each routine.  A program calls routine n
; as jsr $1388+4*n(a5).  The routines are named after the calls: what gfadec's decompiler knows of them, or
; the statements and functions whose code the 4.08E compiler makes call them; rt_xxxx (the offset from a5)
; otherwise.  mod_xxx is a piece of the library that CUTLIB keeps or leaves out as a whole (from the library's
; CUTLIB tables), not called through the table.

; The runtime's variables, as offsets from a5 (a5_base, once the start-up has moved the library up).
sort_state	equ	$4			; SORT: saved d0/d1/sp (scratch longs at 4(a5))
trap_saved_regs	equ	$8			; d1-d2/a0-a2 saved around GEMDOS/BIOS/XBIOS calls (return address at 4(a5))
saved_return_gemdos	equ	$1c		; return address saved by gemdos_write_checked
prog_data	equ	$40			; start of the program's data segment
prog_text	equ	$44			; start of the program code (header + $30)
var_base	equ	$4c			; base of the program's variables (event handlers run with a6 = this + $8000)
heap_bottom	equ	$58			; start of the strings/arrays area
str_heap_ptr	equ	$60			; next free byte of the string area (string blocks grow upwards to the temporaries at $68)
stmt_pc	equ	$64				; address of the current statement (for errors / RESUME)
strtemp_free	equ	$68			; string temporaries: current free pointer
strtemp_base	equ	$6c			; string temporaries: start of this statement's temporaries
heap_top	equ	$70			; end of the strings/arrays area - 2
stack_limit	equ	$74			; stack block + $400 (stack overflow limit)
stack_top4	equ	$78			; top of the stack block - 4
stack_top	equ	$7c			; top of the program stack
basepage	equ	$80			; basepage address
events_disabled	equ	$84			; event nesting counter: negative while ON KEY/ON TIMER handlers may not run (set to -1 at init)
heap_ptr4	equ	$8a			; strings/arrays area pointer (reset to the start by CLEAR)
stmt_sp	equ	$8e				; stack pointer at the start of the current statement
det_dim	equ	$92				; DET matrix dimension
mat_row	equ	$94				; MAT loop counters/dims ($94-$aa)
prompt_shown	equ	$9c			; set when the INPUT prompt '?' was printed
mat_inverse_ptr	equ	$a0			; MAT: the matrix that receives the inverse
mat_pivot	equ	$a8			; MAT: pivot row
mat_col	equ	$aa				; MAT: current column
draw_last_xy	equ	$ac			; DRAW: last point (x, y words)
num_digit_count	equ	$b0			; digits read by str_to_double
field_channel	equ	$b2			; FIELD: channel - 1 (word $b2) and offset in the record (word $b4)
rnd_last	equ	$b6			; last RND value (single, 6 bytes)
saved_usp	equ	$be			; user stack pointer at start
prog_header	equ	$c6			; address of the program's data segment (its header: section lengths)
stack_block	equ	$ca			; Malloc'ed block holding the program stack
stack_size	equ	$ce			; stack size in bytes (default $1000)
mem_reserve	equ	$d2			; bytes left free for the system when taking the largest block (default $10000)
heap_block	equ	$d6			; Malloc'ed block for strings and arrays
heap_size	equ	$da			; size of the strings/arrays block
init_return	equ	$de			; return address of the init (back to lib_init)
usr_address	equ	$e2			; DEF USR machine code address
old_etv_critic	equ	$e6			; saved critical error handler vector
old_timer_c	equ	$ea			; saved Timer C vector ($114)
old_acia	equ	$ee			; saved ACIA vector ($118)
old_vbl	equ	$f2				; saved VBL vector ($70)
wplatch_ptr	equ	$f6			; pointer to the floppy write-protect/media-change table (as the TOS wplatch)
mouse_buttons_ptr	equ	$10a		; address (-4) of the Line-A mouse button state; buttons at +6
mouse_buttons_last	equ	$10e		; last mouse button state (for ON MOUSEBUT)
sprite_table	equ	$110			; 8 software sprite records of $18 bytes ($110..$1d0), drawn in the VBL
channel_table	equ	$1d0			; file/device channel records, 16 bytes per channel number (n-1)
channel_buffers	equ	$1d8			; channel buffer pointers (channel_table + 8), used by FIELD strings
chan_column	equ	$2d0			; per-channel output column (cleared by OPEN)
load_handle	equ	$2e0			; GEMDOS handle of the file being loaded/saved/copied (closed on errors)
lpos	equ	$2e2				; printer column (LPOS)
input_channel	equ	$2e6			; current input channel number (0 = keyboard)
output_channel	equ	$2e8			; PRINT # output channel (0 = screen)
cmd_channel	equ	$2ea			; CMD output channel
err_number	equ	$2ec			; number of the last error (ERR)
erl	equ	$2ee				; line number of the last error (ERL)
err_msg_ptr	equ	$2f4			; address of the error message text
err_msg_len	equ	$2f8			; length of the error message
resume_pc	equ	$2fa			; statement address for RESUME
resume_sp	equ	$2fe			; stack pointer for RESUME
input_pos	equ	$302			; position of the next item in the INPUT line (0 = read a new line)
user_coords	equ	$306			; set when user coordinates are active for VDI calls
coord_transform	equ	$308			; x/y origin and x/y scale words ($308-$30e) for user coordinates
ndc_on	equ	$310				; NDC: normalised coordinates on
ndc_rect	equ	$312			; NDC target rectangle x, y, width ($316), height ($318)
clip_on	equ	$31b				; set when graphics clipping is on
key_event_pending	equ	$328		; set when key/mouse/HELP events must be dispatched
timer_event_pending	equ	$329		; set when the ON TIMER handler must be checked
defsng_flag	equ	$32a			; when set STR$/PRINT of an integer treat it as a single
using_saved_flag	equ	$32b		; saved $32a(a5) of the USING statement
joyvec_ptr	equ	$32c			; address of the joystick vector in the Kbdvbase table (+4: old value)
line_input_flag	equ	$334			; set for LINE INPUT
dead_key	equ	$335			; pending dead (accent) key in the line editor
dead_key_shown	equ	$336			; set when the dead key was echoed
chain_pending	equ	$337			; set when a CHAIN program must be Pexec'd at exit
det_type	equ	$338			; DET matrix element type
mat_inv_flag	equ	$339			; set for MAT INV
mat_det_negate	equ	$33a			; MAT: row swaps made the determinant negative
using_sign_char	equ	$33b			; PRINT USING: sign character of the number
ikbd_peek_flag	equ	$33c			; when set the ACIA hook stores raw IKBD bytes in the key buffer
help_pressed	equ	$33d			; HELP was pressed (for ON HELP)
output_paused	equ	$33f			; CTRL-S pause flag (CTRL-Q clears)
in_on_error	equ	$341			; set while the ON ERROR handler runs
keep_strtemp_size	equ	$342		; when set CLEAR keeps $350(a5)
rad_mode	equ	$343			; set for RAD (angles in radians), clear for DEG
break_off	equ	$344			; set when CTRL-C must not raise Break
in_event_handler	equ	$345		; set while an event handler runs
data_ptr	equ	$348			; current READ pointer into the DATA lines
common_list_size	equ	$34c		; size of the COMMON variable list kept by CHAIN
strtemp_size	equ	$350			; size reserved for string temporaries at the top of the string area
malloc_chain	equ	$354			; chain of blocks Malloc'ed by the program (Mfree'd by CLEAR)
on_mousebut_handler	equ	$358		; address of the ON MOUSEBUT handler (0 = none)
on_help_handler	equ	$35c			; address of the ON HELP handler (0 = none)
on_error_handler	equ	$360		; address of the ON ERROR GOTO handler (0 = none)
on_key_handler	equ	$364			; address of the ON KEY handler (0 = none)
on_timer_handler	equ	$368		; address of the ON TIMER handler (0 = none)
on_timer_due	equ	$36c			; _hz_200 time when the ON TIMER handler runs next
on_timer_interval	equ	$370		; ON TIMER interval in 200 Hz ticks
dta	equ	$374				; DTA used by OPEN "F" / directory searches (44 bytes)
dta_size	equ	$38e			; file size in the DTA at $374 (name at $392, attribute at $389)
keybuf_head	equ	$3a0			; write index into the key buffer
keybuf_tail	equ	$3a2			; read index into the key buffer
keybuf	equ	$3a4				; key ring buffer (longs: scancode<<16 | ascii)
ap_id	equ	$4a4				; AES application id
gem_pb	equ	$4a6				; AES/VDI parameter block (pointers to the arrays)
aes_control	equ	$4be			; AES control array (opcode at $4be, counts at $4c0..)
aes_control_counts	equ	$4c0		; control[1..4] of the AES call (intin/intout/addrin/addrout counts)
vdi_control	equ	$4c8			; VDI control array
input_line	equ	$4de			; INPUT line buffer / pointer (shares the VDI ptsin area)
chain_hdr	equ	$4e0			; program header read by CHAIN (in the $4de buffer)
aes_intin	equ	$4fc			; AES intin array
aes_addrin	equ	$510			; AES addrin array
aes_intout	equ	$51a			; AES intout array (intout[0] at $51a, intout[1] at $51c)
aes_addrout	equ	$52e			; AES/VDI out array (addrout / ptsout)
path_buffer	equ	$55e			; file name buffer: CHAIN/RUN program name, FILESELECT path
fsel_name	equ	$59e			; file name buffer for FILESELECT
using_saved_state	equ	$5e2		; USING state saved by the USING statement
using_state	equ	$5e6			; current USING format position/state
num_fixed_form	equ	$5e7			; number output: fixed form (USING without ^^^^)
fmt_len	equ	$5e8				; length of the reformatted number text
fmt_buf	equ	$5ea				; address of the reformatted number text / USING descriptor
saved_conterm	equ	$5ee			; conterm value at start
using_fmt_buf	equ	$617			; parsed USING format of the USING statement
vdi_intin	equ	$718			; VDI intin array
aes_used	equ	$83f			; set when the AES was initialised (appl_exit at END)
screen_base	equ	$840			; screen address (_v_bas_ad at start)
text_screen_buf	equ	$844			; the 80x25 text screen buffer
font_8x16	equ	$1014			; address of the 8x16 system font data (the init stack top before that)
cursor_ptr	equ	$1020			; console cursor pointer in the text buffer
cur_window	equ	$1024			; pointer to the current screen/window record (cursor column, row, blink counter, screen base ...)
window_records	equ	$102a			; three screen records of $1e bytes (SCREEN 0-2): cursor, colours, resolution, screen base (+$12), columns, rows
screen0_base	equ	$103c			; screen address of screen record 0 (the logical screen used by sprites/graphics)
linea_base	equ	$105a			; Line-A variable base - 6
date_mode	equ	$10e8			; DATE$ country code (0 US, 1 GB, 2 D, 3 F ...), first word of the OM-BASIC.INF data; the usp for AES/VDI traps is set just below
char_country	equ	$10ea			; country code set by MODE "x" (character set/keyboard)
fkey_strings	equ	$10ec			; function key strings, 32 bytes each (F1-F10, SHIFT F1-F10)
insert_mode	equ	$136c			; line editor insert mode flag

; The program header, written here: GEMDOS is not to relocate the library (the word $ffff at its end),
; which -Ftos does not write.
	dc.w	$601a
	dc.l	text_end-start,0,$1380,0,0,$0
	dc.w	$ffff


;------------------------------------------------------------------------------
; Library start: a6 = start (the basepage is at start - $100).
;------------------------------------------------------------------------------
start:
	lea	start(pc),a6

;------------------------------------------------------------------------------
; Library entry (start+4): normally branches straight to the init (loc_0066e). The code behind it moves
; the library image up by $1380 bytes and clears the $1380-byte a5 variable area, then also enters the init.
; Piece $146 of the library (needs mod_1d5)
;------------------------------------------------------------------------------
entry_relocate_bss:
	bra.w	lib_init
	lea	a5_base(pc),a0                  ; relocate the library image up by $1380 bytes
	move.l	#$1380,d1
	move.l	-$e8(a6),d0
	add.l	d1,-$f0(a6)
	sub.l	a0,d0
	adda.l	d0,a0
	movea.l	a0,a1
	adda.l	d1,a1
	lsr.l	#1,d0
	bcc.s	.l00028
	move.b	-(a0),-(a1)
.l00028:
	lsr.l	#1,d0
	bcc.s	.l0002e
	move.w	-(a0),-(a1)
.l0002e:
	lsr.l	#1,d0
	bcc.s	.l00034
	move.l	-(a0),-(a1)
.l00034:
	lsr.l	#1,d0
	bcc.s	.l00042
	bra.s	.l0003e
.l0003a:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0003e:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l00042:
	dbra	d0,.l0003a
	move.l	#$4df,d1                        ; clear the $1380-byte a5 variable area
	moveq	#0,d0
.l0004e:
	move.l	d0,-(a1)
	dbra	d1,.l0004e
	bra.w	lib_init

;------------------------------------------------------------------------------
; Program exit with CHAIN pending: Mshrink the TPA to $200 bytes, Pexec(0) the program named at $55e(a5)
; with the command line from the basepage, then Pterm0.
;------------------------------------------------------------------------------
chain_pexec_exit:
	lea	start(pc),a4
	suba.w	#$100,a4
	pea	$200.w
	pea	(a4)
	move.l	#$4a0000,-(sp)
	trap	#1                              ; Mshrink, Mshrink(basepage, $200)
	lea	$200(a4),sp
	move.l	$2c(a4),-(sp)
	pea	$28(a4)
	pea	path_buffer(a5)
	move.l	#$4b0000,-(sp)
	trap	#1                              ; Pexec, Pexec(0, path_buffer(a5) name, cmdline)
	clr.l	(sp)
	trap	#1                              ; GEMDOS, Pterm0
	illegal

;------------------------------------------------------------------------------
; Replacement VBL interrupt handler (installed at $70): bumps _frclock, honours vblsem, saves all registers
; and sets a5; falls into the sprite draw, cursor blink, floppy check, VBL queue and screen dump parts.
; Piece $145 of the library (needs mod_155)
;------------------------------------------------------------------------------
vbl_handler:
	addq.l	#1,$466.w                       ; _frclock
	subq.w	#1,$452.w                       ; vblsem
	bmi.w	vbl_exit
	movem.l	d0-d7/a0-a6,-(sp)
	lea	a5_base(pc),a5

;------------------------------------------------------------------------------
; VBL part: redraws the 8 software sprites (SPRITE) held in the table $110..$1d0(a5) ($18 bytes each):
; first restores the saved background of the sprites to move, then saves the background and draws each
; sprite (16x16 or 32x32, per resolution) with its mask and colour planes.
; Piece $144 of the library (needs mod_145, mod_143)
;------------------------------------------------------------------------------
vbl_draw_sprites:
	lea	channel_table(a5),a6
	moveq	#7,d5
.l000a6:
	movea.l	-(a6),a1
	movea.l	-(a6),a0
	move.w	-(a6),d7
	bne.s	.l000bc
	suba.w	#$e,a6
	dbra	d5,.l000a6
	moveq	#7,d5
	bra.w	.l001e2
.l000bc:
	clr.w	(a6)
	subq.w	#2,d7
	bgt.s	.l000fe
	beq.s	.l000c8
	moveq	#1,d4
	bra.s	.l000ca
.l000c8:
	moveq	#3,d4
.l000ca:
	moveq	#72,d6
	add.w	d6,d6
.l000ce:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	dbra	d4,.l000ce
	bra.w	.l001d2
.l000fe:
	subq.w	#2,d7
	bgt.s	.l00156
	beq.s	.l0012a
	moveq	#1,d4
	moveq	#76,d6
	add.w	d6,d6
.l0010a:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	dbra	d4,.l0010a
	bra.w	.l001d2
.l0012a:
	moveq	#3,d4
	moveq	#74,d6
	add.w	d6,d6
.l00130:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	adda.l	d6,a0
	dbra	d4,.l00130
	bra.s	.l001d2
.l00156:
	subq.w	#2,d7
	beq.s	.l0019a
	move.l	(a1)+,(a0)
	move.l	(a1)+,$50(a0)
	move.l	(a1)+,$a0(a0)
	move.l	(a1)+,$f0(a0)
	move.l	(a1)+,$140(a0)
	move.l	(a1)+,$190(a0)
	move.l	(a1)+,$1e0(a0)
	move.l	(a1)+,$230(a0)
	move.l	(a1)+,$280(a0)
	move.l	(a1)+,$2d0(a0)
	move.l	(a1)+,$320(a0)
	move.l	(a1)+,$370(a0)
	move.l	(a1)+,$3c0(a0)
	move.l	(a1)+,$410(a0)
	move.l	(a1)+,$460(a0)
	move.l	(a1)+,$4b0(a0)
	bra.s	.l001d2
.l0019a:
	moveq	#3,d4
	moveq	#74,d6
.l0019e:
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	move.l	(a1)+,(a0)+
	move.w	(a1)+,(a0)+
	adda.l	d6,a0
	dbra	d4,.l0019e
.l001d2:
	suba.w	#$e,a6
	dbra	d5,.l000a6
	moveq	#7,d5
	bra.s	.l001e2
.l001de:
	adda.w	#$16,a6
.l001e2:
	move.w	(a6)+,d7
	dbne	d5,.l001de
	beq.w	vbl_bump_vbclock
	move.b	(a6),d6
	movea.l	(a6)+,a0
	movea.l	(a6)+,a2
	move.w	(a6)+,d2
	move.w	(a6)+,d3
	eor.w	d2,d3
	not.w	d2
	move.w	d7,(a6)+
	move.l	a0,(a6)+
	movea.l	(a6)+,a1
	subq.w	#2,d7
	bgt.w	.l00384
	move.w	d5,-(sp)
	lsr.w	#1,d3
	subx.w	d4,d4
	swap	d4
	lsr.w	#1,d3
	subx.w	d4,d4
	lsr.w	#1,d3
	subx.w	d0,d0
	swap	d0
	lsr.w	#1,d3
	subx.w	d0,d0
	movea.l	d0,a4
	lsr.w	#1,d2
	subx.w	d3,d3
	swap	d3
	lsr.w	#1,d2
	subx.w	d3,d3
	lsr.w	#1,d2
	subx.w	d0,d0
	swap	d0
	lsr.w	#1,d2
	subx.w	d0,d0
	movea.l	d0,a3
	tst.w	d7
	beq.w	.l002e0
	neg.b	d6
	addi.b	#$18,d6
	moveq	#7,d7
.l00242:
	moveq	#0,d1
	move.b	(a2)+,d1
	asl.l	d6,d1
	moveq	#0,d2
	move.b	(a2)+,d2
	asl.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d5
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d5
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d5
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d5
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	adda.w	#$90,a0
	dbra	d7,.l00242
	move.w	(sp)+,d5
	dbra	d5,.l001e2
	bra.w	vbl_bump_vbclock
.l002e0:
	moveq	#15,d7
.l002e2:
	moveq	#0,d1
	move.w	(a2)+,d1
	swap	d1
	lsr.l	d6,d1
	moveq	#0,d2
	move.w	(a2)+,d2
	swap	d2
	lsr.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d5
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d5
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d5
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d5
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	exg	d3,a3
	exg	d4,a4
	adda.w	#$90,a0
	dbra	d7,.l002e2
	move.w	(sp)+,d5
	dbra	d5,.l001e2
	bra.w	vbl_bump_vbclock
.l00384:
	subq.w	#2,d7
	bgt.w	.l00484
	move.w	d5,-(sp)
	lsr.w	#1,d3
	subx.w	d4,d4
	swap	d4
	lsr.w	#1,d3
	subx.w	d4,d4
	lsr.w	#1,d2
	subx.w	d3,d3
	swap	d3
	lsr.w	#1,d2
	subx.w	d3,d3
	tst.w	d7
	beq.s	.l00400
	moveq	#7,d7
.l003a6:
	moveq	#0,d1
	move.w	(a2)+,d1
	swap	d1
	lsr.l	d6,d1
	moveq	#0,d2
	move.w	(a2)+,d2
	swap	d2
	lsr.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	adda.w	#$98,a0
	dbra	d7,.l003a6
	move.w	(sp)+,d5
	dbra	d5,.l001e2
	bra.w	vbl_bump_vbclock
.l00400:
	moveq	#15,d7
.l00402:
	move.l	(a2)+,d1
	lsr.l	d6,d1
	move.l	(a2)+,d2
	lsr.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d1
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d2
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	moveq	#0,d1
	move.w	-$6(a2),d1
	swap	d1
	lsr.l	d6,d1
	moveq	#0,d2
	move.w	-$2(a2),d2
	swap	d2
	lsr.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	move.l	d1,d5
	swap	d5
	move.w	d1,d5
	or.l	d5,d0
	and.l	d3,d5
	eor.l	d5,d0
	move.l	d2,d5
	swap	d5
	move.w	d2,d5
	and.l	d4,d5
	eor.l	d5,d0
	move.l	d0,(a0)+
	adda.w	#$94,a0
	dbra	d7,.l00402
	move.w	(sp)+,d5
	dbra	d5,.l001e2
	bra.w	vbl_bump_vbclock
.l00484:
	lsr.w	#1,d3
	subx.l	d4,d4
	lsr.w	#1,d2
	subx.l	d3,d3
	subq.w	#2,d7
	beq.s	.l004e2
	neg.b	d6
	addi.b	#$10,d6
	moveq	#7,d7
.l00498:
	moveq	#0,d1
	move.w	(a2)+,d1
	asl.l	d6,d1
	moveq	#0,d2
	move.w	(a2)+,d2
	asl.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	or.l	d1,d0
	and.l	d3,d1
	eor.l	d1,d0
	and.l	d4,d2
	eor.l	d2,d0
	move.l	d0,(a0)
	moveq	#0,d1
	move.w	(a2)+,d1
	asl.l	d6,d1
	moveq	#0,d2
	move.w	(a2)+,d2
	asl.l	d6,d2
	move.l	$50(a0),d0
	move.l	d0,(a1)+
	or.l	d1,d0
	and.l	d3,d1
	eor.l	d1,d0
	and.l	d4,d2
	eor.l	d2,d0
	move.l	d0,$50(a0)
	adda.w	#$a0,a0
	dbra	d7,.l00498
	dbra	d5,.l001e2
	bra.s	vbl_bump_vbclock
.l004e2:
	moveq	#31,d7
.l004e4:
	move.l	(a2)+,d1
	lsr.l	d6,d1
	move.l	(a2)+,d2
	lsr.l	d6,d2
	move.l	(a0),d0
	move.l	d0,(a1)+
	or.l	d1,d0
	and.l	d3,d1
	eor.l	d1,d0
	and.l	d4,d2
	eor.l	d2,d0
	move.l	d0,(a0)+
	moveq	#0,d1
	move.w	-$6(a2),d1
	swap	d1
	lsr.l	d6,d1
	moveq	#0,d2
	move.w	-$2(a2),d2
	swap	d2
	lsr.l	d6,d2
	move.w	(a0),d0
	move.w	d0,(a1)+
	or.w	d1,d0
	and.w	d3,d1
	eor.w	d1,d0
	and.w	d4,d2
	eor.w	d2,d0
	move.w	d0,(a0)+
	adda.w	#$4a,a0
	dbra	d7,.l004e4
	dbra	d5,.l001e2

;------------------------------------------------------------------------------
; VBL part: increments _vbclock.
;------------------------------------------------------------------------------
vbl_bump_vbclock:
	addq.l	#1,$462.w                       ; _vbclock

;------------------------------------------------------------------------------
; VBL part: text cursor blink; counts down the blink counter in the current window record ($1024(a5)) and
; toggles the cursor (mod_143_part12) when it expires.
; Piece $143 of the library (needs mod_145, mod_152, rt_hcopy_text, mod_1e9, mod_1ff)
;------------------------------------------------------------------------------
vbl_cursor_blink:
	lea	cur_window(a5),a0
	movea.l	(a0)+,a3
	move.b	(a0),d1
	subq.b	#1,(a0)
	addq.b	#1,d1
	beq.s	.l0054e
	cmpi.b	#$d3,d1
	beq.s	.l0054e
	cmpi.b	#$bc,d1
	bne.s	vbl_floppy_check
	clr.b	(a0)
	bra.s	vbl_floppy_check
.l0054e:
	move.w	(a3),d5
	move.w	2(a3),d6
	bsr.w	cursor_toggle_stub

;------------------------------------------------------------------------------
; VBL part (as the TOS VBL): every 8th frame samples the write-protect state of the floppy drives via the PSG
; and FDC (table at $f6(a5)), deselects the drives when the motor is off; then runs the _vblqueue routines,
; does the ALT-HELP screen dump (_dumpflg) and restores the registers.
;------------------------------------------------------------------------------
vbl_floppy_check:
	movea.l	wplatch_ptr(a5),a3
	st	$c(a3)
	tst.w	$43e.w                          ; flock, floppy locked: skip the drive checks
	bne.w	.l005f8
	move.w	$468.w,d0
	andi.w	#$7,d0
	bne.s	.l005bc
	move.w	$468.w,d0
	lsr.w	#3,d0
	andi.w	#$1,d0
	lea	0(a3,d0.w),a1
	cmp.w	$4a6.w,d0                       ; _nflops
	bcs.s	.l00588
	clr.w	d0
.l00588:
	addq.w	#1,d0
	add.w	d0,d0
	eori.w	#$7,d0
	move.w	sr,-(sp)
	ori.w	#$700,sr
	move.b	#$e,$ffff8800.w                 ; PSG register select
	move.b	$ffff8800.w,d1                  ; PSG register select
	move.w	d1,d2
	andi.w	#$f8,d2
	or.w	d0,d2
	move.b	d2,$ffff8802.w                  ; PSG write data
	move.w	$ffff8604.w,d0                  ; DMA sector count / FDC access
	btst	#$6,d0
	sne	(a1)
	move.b	d1,$ffff8802.w                  ; PSG write data
	move.w	(sp)+,sr
.l005bc:
	tst.w	$e(a3)
	bne.s	.l005ee
	moveq	#20,d2
.l005c4:
	dbra	d2,.l005c4
	move.w	$ffff8604.w,d0                  ; DMA sector count / FDC access
	moveq	#20,d2
.l005ce:
	dbra	d2,.l005ce
	moveq	#7,d2
	btst	d2,d0
	bne.s	.l005ee
	move.b	#$e,$ffff8800.w                 ; PSG register select
	move.b	$ffff8800.w,d1                  ; PSG register select
	or.w	d2,d1
	move.b	d1,$ffff8802.w                  ; PSG write data
	move.w	#$1,$e(a3)
.l005ee:
	move.w	(a3),d0
	or.w	d0,2(a3)
	clr.w	$c(a3)
.l005f8:
	move.w	$454.w,d0                       ; nvbls, run the _vblqueue
	movea.l	$456.w,a0                       ; _vblqueue
	bra.s	.l00612
.l00602:
	move.l	(a0)+,d1
	beq.s	.l00612
	movea.l	d1,a1
	movem.l	d0/a0,-(sp)
	jsr	(a1)
	movem.l	(sp)+,d0/a0
.l00612:
	dbra	d0,.l00602
	tst.w	$4ee.w                          ; _dumpflg, ALT-HELP pressed: Scrdmp
	bne.s	.l00630
	moveq	#46,d0
	sub.l	d0,$4a2.w                       ; savptr
	move.w	#$14,-(sp)
	trap	#14                             ; Scrdmp
	addq.l	#2,sp
	moveq	#46,d0
	add.l	d0,$4a2.w                       ; savptr
.l00630:
	movem.l	(sp)+,d0-d7/a0-a6

;------------------------------------------------------------------------------
; VBL exit: releases vblsem and returns from the interrupt.
;------------------------------------------------------------------------------
vbl_exit:
	addq.w	#1,$452.w                       ; vblsem

;------------------------------------------------------------------------------
; An empty exception handler (rte).
;------------------------------------------------------------------------------
null_rte:
	rte

; 'A:\OM-BASIC.INF' (the drive letter is changed to C: at init when a hard disk exists).
inf_file_name:
	dc.b	'A:\OM-BASIC.INF',0

; Copyright banner 'OMIKRON.BASLIB 3.05 (C) 1988 ASY' (also used as the lower bound of the program code
; when deciding whether an interrupt hit compiled code).
copyright_text:
	dc.b	'OMIKRON.BASLIB 3.05 (C) 1988 ASY',13,10,0
	dc.b	$00

;------------------------------------------------------------------------------
; Library init: a6 = basepage, a5 = a5_base, stack in the a5 area; runs the main init (init_super) under
; Supexec, which calls the program; when the program ends, chains to the next program if $337(a5)
; is set, else Pterm0.
;------------------------------------------------------------------------------
lib_init:
	suba.w	#$100,a6
	lea	a5_base(pc),a5
	lea	font_8x16(a5),sp
	pea	init_super(pc)
	move.w	#$26,-(sp)
	trap	#14                             ; Supexec
	lea	a5_base(pc),a5
	tst.b	chain_pending(a5)
	bne.w	chain_pexec_exit
	clr.l	-(sp)
	trap	#1                              ; GEMDOS

;------------------------------------------------------------------------------
; Replacement 200 Hz Timer C interrupt handler ($114): calls the old handler, then, if events are enabled
; ($84(a5) >= 0) and the interrupted PC lies inside the program (above the library code, below the ROM),
; runs the ON KEY/ON TIMER event handlers at once; otherwise marks them pending and arms the trace hook.
; Piece $147 of the library (needs mod_14a, mod_148, mod_155)
;------------------------------------------------------------------------------
timer_c_handler:
	movem.l	d0/a5,-(sp)
	lea	a5_base(pc),a5
	pea	timer_c_after_old(pc)
	move.w	sr,-(sp)
	move.l	old_timer_c(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; Timer C hook: return point after the old Timer C handler; decides whether events can run now.
;------------------------------------------------------------------------------
timer_c_after_old:
	tst.b	events_disabled(a5)
	bmi.s	timer_c_defer_events
	pea	copyright_text(pc)
	move.l	$e(sp),d0                       ; interrupted PC (in the old handler's frame)
	cmp.l	(sp)+,d0
	bcs.s	timer_c_defer_events
	cmpi.l	#$fa0000,d0                     ; PC in ROM: cannot run BASIC handlers now
	bcc.s	timer_c_defer_events

;------------------------------------------------------------------------------
; Runs the key/mouse/HELP event handlers (mod_149_part5) and the ON TIMER handler (sub_0083c).
; Piece $149 of the library (needs mod_147, mod_14a, mod_148, mod_155)
;------------------------------------------------------------------------------
run_pending_events:
	bsr.w	dispatch_key_events
	bsr.w	dispatch_timer_event

;------------------------------------------------------------------------------
; Timer C hook exit: restores d0/a5, rte.
;------------------------------------------------------------------------------
timer_c_return:
	movem.l	(sp)+,d0/a5
	rte

;------------------------------------------------------------------------------
; Timer C hook: events cannot run now; sets both pending flags ($328/$329) and arms the deferred check
; (mod_148), then rte.
;------------------------------------------------------------------------------
timer_c_defer_events:
	st	key_event_pending(a5)
	st	timer_event_pending(a5)
	bsr.w	arm_statement_hook
	movem.l	(sp)+,d0/a5
	rte

;------------------------------------------------------------------------------
; Replacement keyboard ACIA interrupt handler ($118): when $33c(a5) is set peeks the IKBD data byte, flags
; the HELP key for ON HELP and stores the byte in the key buffer; then calls the old handler and runs or
; defers the event handlers like the Timer C hook.
;------------------------------------------------------------------------------
acia_handler:
	movem.l	d0-d1/a0/a5,-(sp)
	lea	a5_base(pc),a5
	tst.b	ikbd_peek_flag(a5)
	beq.s	acia_call_old
	tst.b	$fffffc00.w                     ; keyboard ACIA control
	bpl.s	acia_call_old
	moveq	#0,d0
	move.b	$fffffc02.w,d0                  ; keyboard ACIA data
	cmpi.b	#$62,d0                         ; HELP key scancode
	bne.s	.l0070c
	tst.l	on_help_handler(a5)
	beq.s	.l0070c
	st	help_pressed(a5)
.l0070c:
	move.w	keybuf_head(a5),d1
	lea	keybuf(a5),a0
	move.l	d0,0(a0,d1.w)
	addq.b	#4,d1
	cmp.w	keybuf_tail(a5),d1
	beq.s	acia_call_old
	move.w	d1,keybuf_head(a5)

;------------------------------------------------------------------------------
; ACIA hook: calls the old ACIA handler through a fake exception frame.
;------------------------------------------------------------------------------
acia_call_old:
	pea	acia_after_old(pc)
	move.w	sr,-(sp)
	move.l	old_acia(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; ACIA hook: return point after the old handler; runs the key events now or defers them.
;------------------------------------------------------------------------------
acia_after_old:
	tst.b	events_disabled(a5)
	bmi.s	.l00752
	pea	copyright_text(pc)
	move.l	$16(sp),d0
	cmp.l	(sp)+,d0
	bcs.s	.l00752
	cmpi.l	#$fa0000,d0
	bcc.s	.l00752
	bsr.s	dispatch_key_events
	movem.l	(sp)+,d0-d1/a0/a5
	rte
.l00752:
	st	key_event_pending(a5)
	bsr.w	arm_statement_hook
	movem.l	(sp)+,d0-d1/a0/a5
	rte

;------------------------------------------------------------------------------
; Deferred event check (reached via a trace exception frame): if events are enabled and not traced, saves
; the string-temporary pointer, runs the pending event handlers, restores it; returns with rte.
; Piece $14a of the library
;------------------------------------------------------------------------------
event_check_trace:
	move.w	sr,-(sp)
	tst.b	events_disabled(a5)
	bne.s	event_rte
	bra.s	event_check_body

;------------------------------------------------------------------------------
; Same as event_check_trace without the $84(a5) test (sr pushed, ends with rte).
;------------------------------------------------------------------------------
event_check_now:
	move.w	sr,-(sp)

;------------------------------------------------------------------------------
; Event check body: returns if the trace bit is set, else saves $6c(a5) and frees temporaries.
;------------------------------------------------------------------------------
event_check_body:
	tst.w	(sp)
	bmi.s	event_rte
	move.l	strtemp_base(a5),-(sp)
	move.l	strtemp_free(a5),strtemp_base(a5)

;------------------------------------------------------------------------------
; Runs the key events if $328(a5) is set and the ON TIMER handler if $329(a5) is set.
;------------------------------------------------------------------------------
event_run_pending:
	tst.b	key_event_pending(a5)
	beq.s	.l00782
	bsr.s	dispatch_key_events
.l00782:
	tst.b	timer_event_pending(a5)
	beq.s	event_restore_strtemp
	bsr.w	dispatch_timer_event

;------------------------------------------------------------------------------
; Restores the string temporary pointers saved by event_check_body and returns (rte).
;------------------------------------------------------------------------------
event_restore_strtemp:
	move.l	strtemp_base(a5),strtemp_free(a5)
	move.l	(sp)+,strtemp_base(a5)

;------------------------------------------------------------------------------
; rte.
;------------------------------------------------------------------------------
event_rte:
	rte
	rts

;------------------------------------------------------------------------------
; Runs the keyboard related event handlers: polls the keyboard (sub_008f4); calls the ON KEY handler
; ($364(a5)) when a key is buffered, the ON MOUSEBUT handler ($358) when the mouse buttons changed and the
; ON HELP handler ($35c) after HELP; repeats while $328(a5) is set again. Handlers run with a6 = $4c(a5)+$8000.
;------------------------------------------------------------------------------
dispatch_key_events:
	movem.l	d0-d2/a0-a2,-(sp)
	st	in_event_handler(a5)

;------------------------------------------------------------------------------
; Loop of dispatch_key_events (with events disabled while handlers run).
;------------------------------------------------------------------------------
dispatch_key_events_loop:
	subq.b	#1,events_disabled(a5)
	sf	key_event_pending(a5)
	bsr.w	poll_keyboard
	beq.s	.l007cc
	move.l	on_key_handler(a5),d0
	beq.s	.l007cc
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l007cc:
	movea.l	mouse_buttons_ptr(a5),a0
	move.w	mouse_buttons_last(a5),d0
	moveq	#3,d1
	and.w	6(a0),d1
	move.w	d1,mouse_buttons_last(a5)
	or.w	d0,d1
	eor.w	d0,d1
	beq.s	.l00800
	move.l	on_mousebut_handler(a5),d0
	beq.s	.l00800
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l00800:
	tst.b	help_pressed(a5)
	beq.s	dispatch_key_events_end
	clr.b	help_pressed(a5)
	move.l	on_help_handler(a5),d0
	beq.s	dispatch_key_events_end
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6

;------------------------------------------------------------------------------
; End of dispatch_key_events: re-enables events, loops if new events came in, restores the registers.
;------------------------------------------------------------------------------
dispatch_key_events_end:
	addq.b	#1,events_disabled(a5)
	tst.b	key_event_pending(a5)
	bne.w	dispatch_key_events_loop
	sf	in_event_handler(a5)
	movem.l	(sp)+,d0-d2/a0-a2
	rts

;------------------------------------------------------------------------------
; Runs the ON TIMER handler ($368(a5)) when _hz_200 has reached the due time $36c(a5), then sets the next
; due time (+ $370(a5) ticks); repeats while $329(a5) is set again.
;------------------------------------------------------------------------------
dispatch_timer_event:
	movem.l	d0-d2/a0-a2,-(sp)
	st	in_event_handler(a5)
.l00844:
	subq.b	#1,events_disabled(a5)
	sf	timer_event_pending(a5)
	move.l	on_timer_handler(a5),d0
	beq.s	.l00882
	move.l	on_timer_due(a5),d1
	move.l	$4ba.w,d2                       ; _hz_200
	cmp.l	d2,d1
	bgt.s	.l00882
	add.l	on_timer_interval(a5),d1
	cmp.l	d2,d1
	bgt.s	.l00868
	move.l	d2,d1
.l00868:
	move.l	d1,on_timer_due(a5)
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l00882:
	addq.b	#1,events_disabled(a5)
	tst.b	timer_event_pending(a5)
	bne.s	.l00844
	sf	in_event_handler(a5)
	movem.l	(sp)+,d0-d2/a0-a2
	rts

;------------------------------------------------------------------------------
; Handles one key read from the keyboard (d0 = scancode<<16 | ascii): CTRL-C raises ERROR 33 (Break,
; with ON ERROR switched off) unless break is disabled ($344(a5)); else falls into key_to_buffer.
;------------------------------------------------------------------------------
key_check_break:
	cmpi.b	#$3,d0
	bne.s	key_to_buffer
	tst.b	break_off(a5)
	bne.s	key_to_buffer
	clr.l	on_error_handler(a5)                        ; no ON ERROR for a Break
	moveq	#33,d0                          ; CTRL-C: ERROR 33 (Break)
	bra.w	rt_error

;------------------------------------------------------------------------------
; Stores a key in the keyboard buffer: CTRL-Q clears and CTRL-S sets the pause flag $33f(a5); the HELP key
; only flags ON HELP when a handler exists; other keys are appended at $3a4+$3a0(a5) (ring of 64 longs);
; a full buffer goes to mod_14b.
; Piece $142 of the library (needs mod_149, mod_14b, mod_14a, mod_155)
;------------------------------------------------------------------------------
key_to_buffer:
	cmpi.b	#$11,d0                         ; CTRL-Q: resume output
	bne.s	.l008b6
	clr.b	output_paused(a5)
.l008b6:
	cmpi.b	#$13,d0                         ; CTRL-S: pause output
	bne.s	.l008c0
	st	output_paused(a5)
.l008c0:
	swap	d0
	cmpi.b	#$62,d0
	bne.s	.l008d4
	tst.l	on_help_handler(a5)
	beq.s	.l008d4
	st	help_pressed(a5)
	rts
.l008d4:
	swap	d0

;------------------------------------------------------------------------------
; Appends the key long d0 to the key ring buffer; full -> mod_14b.
;------------------------------------------------------------------------------
key_buffer_append:
	move.w	keybuf_head(a5),d1
	lea	keybuf(a5),a0
	move.l	d0,0(a0,d1.w)
	addq.b	#4,d1
	cmp.w	keybuf_tail(a5),d1
	beq.w	key_buffer_full
	move.w	d1,keybuf_head(a5)
	rts

;------------------------------------------------------------------------------
; Stores the key d0 (key_check_break) and polls on.
;------------------------------------------------------------------------------
poll_keys_store:
	bsr.s	key_check_break

;------------------------------------------------------------------------------
; Moves all keys waiting in the BIOS console into the key buffer; F1-F10 and SHIFT F1-F10 are expanded to
; the function key strings at $10ec(a5) (32 bytes each). CTRL+ALT flushes the buffer.
; Out: d0 = buffered byte count (Z set when empty).
;------------------------------------------------------------------------------
poll_keyboard:
	move.l	#$10002,-(sp)                   ; Bconstat(CON)
	trap	#13                             ; Bconstat
	addq.l	#4,sp
	tst.w	d0
	beq.s	poll_keyboard_shift_check
	move.l	#$20002,-(sp)                   ; Bconin(CON)
	trap	#13                             ; Bconin
	addq.l	#4,sp
	move.l	d0,d1
	swap	d1
	subi.b	#$3b,d1                         ; F1..F10 = scancodes $3b..$44
	bcs.s	poll_keys_store
	cmpi.b	#$a,d1
	bcs.s	expand_function_key
	cmpi.b	#$19,d1                         ; SHIFT F1..F10 = $54..$5d
	bcs.s	poll_keys_store
	cmpi.b	#$23,d1

;------------------------------------------------------------------------------
; Part of poll_keyboard: tests the SHIFT-function-key scancode range.
;------------------------------------------------------------------------------
poll_keyboard_fkey_test:
	bcc.s	poll_keys_store
	subi.b	#$f,d1

;------------------------------------------------------------------------------
; Copies the function key string number d1 (from $10ec(a5)) into the key buffer.
;------------------------------------------------------------------------------
expand_function_key:
	asl.w	#8,d1
	lsr.w	#3,d1
	lea	fkey_strings(a5),a1
	adda.w	d1,a1
	moveq	#32,d2
	bra.s	.l0093e
.l0093a:
	bsr.w	key_check_break
.l0093e:
	move.b	(a1)+,d0
	dbeq	d2,.l0093a
	bra.s	poll_keyboard

;------------------------------------------------------------------------------
; Part of poll_keyboard: Kbshift; CTRL+ALT clears the key buffer and the pause flag.
; Out: d0 = buffer fill difference (0 = empty).
;------------------------------------------------------------------------------
poll_keyboard_shift_check:
	move.l	#$bffff,-(sp)                   ; Kbshift(-1)
	trap	#13                             ; Kbshift
	addq.l	#4,sp
	moveq	#12,d1                          ; CTRL+ALT
	and.w	d1,d0
	cmp.w	d1,d0
	bne.s	.l00962
	move.w	keybuf_tail(a5),keybuf_head(a5)
	clr.b	output_paused(a5)
.l00962:
	move.w	keybuf_head(a5),d0
	sub.w	keybuf_tail(a5),d0
	rts
	move.l	#$10002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	tst.w	d0
	rts

;------------------------------------------------------------------------------
; Reads one character from the current input channel $2e6(a5): channel 0 waits for a key in the key buffer
; (running events meanwhile); other channels go to get_char_from_channel.
; Out: d0.l = key (scancode<<16 | ascii) or the byte read.
;------------------------------------------------------------------------------
get_char_channel:
	move.w	input_channel(a5),d0
	bne.s	get_char_from_channel

;------------------------------------------------------------------------------
; Waits until the key buffer holds a key (polling and running events), then removes it. Out: d0 = key long.
;------------------------------------------------------------------------------
wait_key_buffer:
	subq.b	#1,events_disabled(a5)
	bsr.w	poll_keyboard
	move.w	sr,-(sp)
	addq.b	#1,events_disabled(a5)
	bmi.s	.l00996
	bsr.w	event_check_trace
.l00996:
	move.w	(sp)+,sr
	beq.s	wait_key_buffer
	lea	keybuf_tail(a5),a0
	move.w	(a0)+,d1
	move.l	0(a0,d1.w),d0
	addq.b	#4,d1
	move.w	d1,-(a0)
	rts
	move.l	#$20002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Reads one byte from channel d0 (record at $1d0+16*(n-1)(a5)): not open -> ERROR 56, device -> BIOS
; (get_char_device), file open for 'I' -> read byte (mod_14e), CHR$(26) -> ERROR 62; other mode -> ERROR 54.
;------------------------------------------------------------------------------
get_char_from_channel:
	subq.w	#1,d0
	asl.w	#4,d0
	movem.l	a3-a4,-(sp)
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
	beq.s	get_char_device
	cmpi.b	#$49,3(a3)
	bne.w	err_bad_file_mode
	bsr.w	file_read_byte
	cmpi.b	#$1a,d0
	beq.s	err_input_past_end
	addq.w	#1,d1
	move.w	d1,$e(a3)
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Raises ERROR 62 (Input past end).
; Piece $14f of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
err_input_past_end:
	moveq	#62,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Reads a byte from a device channel: 'P' Bconin(PRN), 'V' Bconin(AUX), 'M' Bconin(MIDI), 'C' the keyboard
; buffer; other device -> ERROR 54 (Bad file mode).
;------------------------------------------------------------------------------
get_char_device:
	move.b	3(a3),d0
	movem.l	(sp)+,a3-a4
	cmpi.b	#$50,d0                         ; 'P' printer
	beq.s	.l00a1c
	cmpi.b	#$56,d0                         ; 'V' serial (V24)
	beq.s	.l00a20
	cmpi.b	#$43,d0                         ; 'C' console
	beq.w	wait_key_buffer
	cmpi.b	#$4d,d0                         ; 'M' MIDI
	beq.s	.l00a24
	bra.w	err_bad_file_mode
.l00a1c:
	moveq	#0,d0
	bra.s	.l00a22
.l00a20:
	moveq	#1,d0
.l00a22:
	bra.s	.l00a26
.l00a24:
	moveq	#3,d0
.l00a26:
	move.l	d0,-(sp)
	addq.w	#2,(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Main init, run in supervisor mode by Supexec: saves usp.
;------------------------------------------------------------------------------
init_super:
	lea	a5_base(pc),a5
	move.l	usp,a1
	move.l	a1,saved_usp(a5)

;------------------------------------------------------------------------------
; Without a program (data segment length 0) prints the copyright banner and returns. Otherwise sets up the
; runtime: pointers in the a5 area, Mshrink, critical error handler, joystick vector, INF file drive,
; floppy table, interrupt hooks (ACIA, Timer C, VBL), Line-A, fonts, windows, exception vectors, AES.
;------------------------------------------------------------------------------
init_main:
	tst.l	$14(a6)                         ; data segment length 0: library run on its own
	bne.s	.l00a5a
	pea	copyright_text(pc)
	move.w	#$9,-(sp)
	trap	#1                              ; Cconws
	addq.l	#6,sp
	moveq	#-1,d0
.l00a50:
	movem.l	(sp),d1-d7/a0-a6
	dbra	d0,.l00a50
	rts
.l00a5a:
	move.l	(sp)+,init_return(a5)
	move.l	$10(a6),prog_header(a5)
	lea	font_8x16(a5),a0
	move.l	a0,$38(a5)
	lea	$2c(a5),a1
	lea	user_coords(a5),a0
	move.l	a0,-(a1)
	lea	default_hook_block(pc),a0
	move.l	a0,-(a1)
	lea	$1388(a5),a0
	move.l	a0,-(a1)
	move.l	a0,-(a1)
	bsr.w	relocate_program
	movea.l	prog_header(a5),a3
	lea	$30(a3),a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	suba.l	a6,a1
	move.l	a1,-(sp)
	move.l	a6,-(sp)
	move.l	#$4a0000,-(sp)                  ; Mshrink to the program size
	trap	#1                              ; Mshrink
	addq.l	#8,sp
	bsr.w	alloc_variables
	move.l	$404.w,old_etv_critic(a5)                  ; etv_critic
	lea	critic_handler(pc),a0
	move.l	a0,$404.w                       ; etv_critic
	move.w	#$22,-(sp)                      ; Kbdvbase
	trap	#14                             ; Kbdvbase
	movea.l	d0,a0
	lea	$18(a0),a0                      ; joyvec
	movea.l	(a0),a1
	movem.l	a0-a1,joyvec_ptr(a5)
	lea	joystick_handler(pc),a1
	move.l	a1,(a0)
	lea	inf_file_name(pc),a0
	moveq	#2,d3
	btst	d3,$4c5.w                       ; _drvbits bit 2: drive C exists -> C:\OM-BASIC.INF
	beq.s	init_floppy_table
	add.b	d3,(a0)

;------------------------------------------------------------------------------
; Init: probes the floppy drive (Mediach/Getbpb) until it answers; marks the end of the floppy table at
; $fc(a5) and sets the write-protect table pointer $f6(a5).
;------------------------------------------------------------------------------
init_floppy_table:
	lea	$fc(a5),a0
	tst.w	$4a6.w                          ; _nflops
	beq.s	.l00b00
	move.l	#$90000,(sp)                    ; Mediach(0)
	trap	#13                             ; BIOS
	subq.w	#2,d0
	bcs.s	.l00b00
	clr.l	(sp)
	addq.w	#7,(sp)                         ; Getbpb(0)
	trap	#13                             ; BIOS
	tst.l	d0
	beq.s	init_floppy_table
.l00b00:
	move.w	#$ffff,(a0)
	subq.l	#2,a0
	move.l	a0,wplatch_ptr(a5)

;------------------------------------------------------------------------------
; Init: sets $84(a5) = -1 (events disabled).
;------------------------------------------------------------------------------
init_disable_events:
	st	events_disabled(a5)

;------------------------------------------------------------------------------
; Init: clears vblsem.
;------------------------------------------------------------------------------
init_clear_vblsem:
	clr.w	$452.w                          ; vblsem

;------------------------------------------------------------------------------
; Init: a1 = $118 (the ACIA vector), start of the interrupt hook installation.
;------------------------------------------------------------------------------
init_hooks:
	lea	$118.w,a1                       ; MFP FDC/HDC

;------------------------------------------------------------------------------
; Init: saves the ACIA vector in $ee(a5) and installs acia_handler.
;------------------------------------------------------------------------------
init_hook_acia:
	move.l	(a1),old_acia(a5)
	lea	acia_handler(pc),a0
	move.l	a0,(a1)

;------------------------------------------------------------------------------
; Init: saves the Timer C vector ($114) in $ea(a5) and installs timer_c_handler.
;------------------------------------------------------------------------------
init_hook_timer_c:
	move.l	-(a1),old_timer_c(a5)
	lea	timer_c_handler(pc),a0
	move.l	a0,(a1)

;------------------------------------------------------------------------------
; Init: saves the VBL vector in $f2(a5), installs vbl_handler; Line-A init, stores the Line-A variable
; base - 6 in $105a(a5).
;------------------------------------------------------------------------------
init_hook_vbl:
	move.l	$70.w,old_vbl(a5)                   ; VBL vector
	lea	vbl_handler(pc),a0
	move.l	a0,$70.w                        ; VBL vector
	dc.w	$a000                           ; Line-A Initialise
	subq.l	#6,a0
	move.l	a0,linea_base(a5)

;------------------------------------------------------------------------------
; Init: finds the address of the mouse button state by decoding the first instruction of the Line-A
; hide-mouse routine (lea abs.w / abs.l); stores it - 4 in $10a(a5).
; Piece $153 of the library (needs mod_152)
;------------------------------------------------------------------------------
init_find_mouse_buttons:
	movea.l	$28(a2),a0
	move.w	(a0)+,d0
	andi.w	#$f1ff,d0
	movea.w	(a0),a2
	subi.w	#$41f8,d0                       ; lea abs.w,a0
	beq.s	.l00b62
	movea.l	(a0),a2
	subq.w	#1,d0
	beq.s	.l00b62
	tst.w	(a0)
	bne.s	.l00b5e
	addq.l	#4,a0
.l00b5e:
	movea.w	4(a0),a2
.l00b62:
	subq.l	#4,a2
	move.l	a2,mouse_buttons_ptr(a5)

;------------------------------------------------------------------------------
; Init: font data addresses (8x8 in $1018, 8x16 in $1014(a5)), three window/cursor records at $102a(a5)
; (screen base, columns, rows per resolution), conterm (keyclick off saved in $5ee), copies exception
; vectors 2-9 to dat_07902 and installs the error handlers; interrupts on (sr = $2300).
;------------------------------------------------------------------------------
init_screen_windows:
	addq.l	#4,a1
	movea.l	(a1)+,a0
	move.l	$4c(a0),$1018(a5)
	movea.l	(a1)+,a0
	move.l	$4c(a0),font_8x16(a5)
	lea	window_records(a5),a0
	move.l	a0,cur_window(a5)
	moveq	#-1,d4
	clr.w	d4
	moveq	#2,d3
.l00b88:
	moveq	#0,d0
	move.l	d0,(a0)+
	move.l	d0,(a0)+
	move.l	#$ff0000ff,(a0)+
	move.l	d4,(a0)+
	move.b	$44c.w,d0                       ; sshiftmd
	move.w	d0,(a0)+
	move.l	$44e.w,(a0)+                    ; _v_bas_ad
	moveq	#79,d1
	moveq	#24,d2
	tst.w	d0
	bgt.s	.l00baa
	moveq	#39,d1
.l00baa:
	move.l	d1,(a0)+
	move.l	d2,(a0)+
	move.l	#$ff00,d4
	dbra	d3,.l00b88
	lea	text_screen_buf(a5),a0
	move.l	a0,cursor_ptr(a5)
	move.l	a0,$101c(a5)
	move.l	a6,basepage(a5)
	move.l	$44e.w,screen_base(a5)                 ; _v_bas_ad
	move.b	$484.w,saved_conterm(a5)                 ; conterm
	bset	#$3,$484.w                      ; conterm, conterm: return Kbshift state in Bconin
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#7,d0
.l00be4:
	move.l	(a0)+,(a1)+
	dbra	d0,.l00be4
	lea	$8.w,a0                         ; bus error vector
	tst.b	(a0)
	beq.s	.l00c04
	lea	exception_error_stubs(pc),a2
	movea.l	a2,a1
	moveq	#7,d0
.l00bfa:
	movea.l	a1,a3
	adda.w	(a2)+,a3
	move.l	a3,(a0)+
	dbra	d0,.l00bfa
.l00c04:
	movea.l	prog_header(a5),a3
	move.l	#$1000,stack_size(a5)
	move.l	#$10000,mem_reserve(a5)
	move.w	#$2300,sr

;------------------------------------------------------------------------------
; Init: AES appl_init (ap_id -> $4a4(a5)) and graf_handle (VDI handle -> $4d4(a5)) via mod_1c4.
; Piece $150 of the library (needs mod_1c4)
;------------------------------------------------------------------------------
init_aes:
	moveq	#1,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$4c4(a5)
	moveq	#10,d0                          ; appl_init
	bsr.w	aes_call
	move.w	aes_intout(a5),ap_id(a5)
	moveq	#5,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$4c4(a5)
	moveq	#77,d0                          ; graf_handle
	bsr.w	aes_call
	move.w	aes_intout(a5),$4d4(a5)
	moveq	#1,d0
	lea	aes_control_counts(a5),a0
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	clr.w	(a0)+
	clr.w	aes_intin(a5)
	moveq	#78,d0
	bsr.w	aes_call
	st	aes_used(a5)

;------------------------------------------------------------------------------
; Init: opens the VDI virtual workstation (mod_1e5, v_opnvwk), then allocates the runtime memory
; (init_alloc_memory).
; Piece $151 of the library (needs mod_1e5, mod_1f8)
;------------------------------------------------------------------------------
init_memory:
	bsr.w	vdi_open_virtual_workstation
	bsr.w	init_alloc_memory

;------------------------------------------------------------------------------
; Init: enables the VBL, show/hide mouse; unless the program header forbids it (bit 7 of byte $2c),
; loads the function key strings ($286 bytes at $10e8(a5)) from OM-BASIC.INF (Fopen/Fread/Fclose).
;------------------------------------------------------------------------------
init_load_inf:
	addq.w	#1,$452.w                       ; vblsem
	addq.w	#1,$326(a5)
	dc.w	$a009                           ; Line-A Show mouse
	dc.w	$a00a                           ; Line-A Hide mouse
	movea.l	prog_header(a5),a0
	tst.b	$2c(a0)
	bmi.s	init_start_program
	clr.w	-(sp)
	pea	inf_file_name(pc)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	addq.l	#8,sp
	bmi.s	init_start_program
	move.w	d0,d6
	pea	date_mode(a5)
	pea	$286.w
	move.w	d6,-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	subq.w	#1,(sp)
	bsr.w	rt_gemdos
	lea	$c(sp),sp

;------------------------------------------------------------------------------
; Init end: resets the screen (mod_143_part13), CLEAR, then enables events and jumps to the program
; code (header + $30).
;------------------------------------------------------------------------------
init_start_program:
	clr.w	d0
	bsr.w	screen_select
	bsr.w	rt_clear
	movea.l	prog_header(a5),a0

;------------------------------------------------------------------------------
; Clears $84(a5) (events enabled), checks pending events, jumps to the program code ($30(a0)).
;------------------------------------------------------------------------------
enable_events_and_run:
	sf	events_disabled(a5)
	bsr.w	event_check_trace
	jmp	$30(a0)

;------------------------------------------------------------------------------
; Joystick packet handler (installed in the Kbdvbase joyvec): copies the two joystick bytes of the IKBD
; packet (a0+1) to dat_079b0 (read by STICK/STRIG).
;------------------------------------------------------------------------------
joystick_handler:
	lea	startup_word_buf(pc),a1
	addq.l	#1,a0
	move.b	(a0)+,(a1)+
	move.b	(a0),(a1)
	rts

;------------------------------------------------------------------------------
; Critical error handler (etv_critic): if the mouse is hidden, shows it and removes the text cursor
; around the call of the old handler (the TOS alert box), then restores both.
;------------------------------------------------------------------------------
critic_handler:
	lea	a5_base(pc),a0
	movea.l	$10a(a0),a1
	addq.l	#4,a1
	move.w	(a1),d0
	beq.s	call_old_critic
	move.l	d0,-(sp)
	move.w	#$1,(a1)

;------------------------------------------------------------------------------
; Critical error handler: hides the text cursor, shows the mouse and calls the old handler.
;------------------------------------------------------------------------------
critic_hide_cursor:
	movea.l	$1024(a0),a1
	move.b	$b(a1),(sp)
	clr.b	$b(a1)
	dc.w	$a009                           ; Line-A Show mouse
	move.l	8(sp),-(sp)
	lea	a5_base(pc),a0
	bsr.s	call_old_critic
	addq.l	#4,sp
	dc.w	$a00a                           ; Line-A Hide mouse
	lea	a5_base(pc),a0

;------------------------------------------------------------------------------
; Critical error handler: restores the text cursor flag and the mouse hide count.
;------------------------------------------------------------------------------
critic_restore_cursor:
	movea.l	$1024(a0),a1
	move.b	(sp),$b(a1)
	addq.l	#2,sp
	movea.l	$10a(a0),a1
	move.w	(sp)+,4(a1)
	rts

;------------------------------------------------------------------------------
; Jumps to the saved etv_critic handler ($e6(a0)).
;------------------------------------------------------------------------------
call_old_critic:
	movea.l	$e6(a0),a1
	jmp	(a1)

;------------------------------------------------------------------------------
; Allocates the runtime memory blocks with Malloc: the stack ($ce(a5) bytes, base in $ca), then the
; largest free block less $d2(a5) bytes for strings/arrays ($d6 address, $da size, at least $1000);
; sp = top of the stack block. Fails -> mod_1e6 (out of memory).
;------------------------------------------------------------------------------
init_alloc_memory:
	movea.l	(sp)+,a4
	move.l	stack_size(a5),d0
	addq.l	#1,d0
	andi.w	#$fffe,d0
	move.l	d0,stack_size(a5)
	movea.l	d0,a3
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	tst.l	d0
	ble.s	err_alloc_failed
	move.l	d0,stack_block(a5)
	adda.l	d0,a3
	clr.l	(sp)
	subq.l	#1,(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	tst.l	d0
	ble.s	err_alloc_failed
	move.l	mem_reserve(a5),d1
	addq.l	#1,d1
	andi.w	#$fffe,d1
	move.l	d1,mem_reserve(a5)
	sub.l	d1,d0
	move.l	#$1000,d1
	cmp.l	d1,d0
	bmi.s	err_alloc_failed
	move.l	d0,(sp)
	move.l	d0,heap_size(a5)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	tst.l	d0
	ble.s	err_alloc_failed
	move.l	d0,heap_block(a5)
	movea.l	a3,sp
	jmp	(a4)

;------------------------------------------------------------------------------
; Memory allocation failed: mod_1e6.
;------------------------------------------------------------------------------
err_alloc_failed:
	bra.w	err_malloc

;------------------------------------------------------------------------------
; Re-Mallocs the program block (header + text + data + bss) and checks it lands at the same address
; ($c6(a5)); falls into alloc_variables.
;------------------------------------------------------------------------------
alloc_program_block:
	movea.l	prog_header(a5),a3
	moveq	#48,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	addq.l	#6,sp
	cmp.l	prog_header(a5),d0
	bne.s	err_alloc_failed

;------------------------------------------------------------------------------
; Mallocs the variable area (sum of the 5 variable section sizes of the program header at a3+4);
; address -> $4c(a5). Fails -> out of memory.
;------------------------------------------------------------------------------
alloc_variables:
	addq.l	#4,a3
	move.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	addq.l	#6,sp
	tst.l	d0
	ble.s	err_alloc_failed
	move.l	d0,var_base(a5)
	rts

;------------------------------------------------------------------------------
; Mfree's the variable area and the program block, and (once, guarded by $346(a5)) Mshrinks the
; TPA back to the basepage length.
; Piece $154 of the library
;------------------------------------------------------------------------------
free_variables_shrink:
	move.l	var_base(a5),-(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	move.l	prog_header(a5),2(sp)
	trap	#1                              ; GEMDOS
	addq.l	#2,sp
	move.l	basepage(a5),d0
	sub.l	d0,(sp)
	move.l	d0,-(sp)
	move.l	#$4a0000,-(sp)
	tas	$346(a5)
	bmi.s	.l00df4
	trap	#1                              ; GEMDOS
.l00df4:
	lea	$c(sp),sp
	rts

;------------------------------------------------------------------------------
; Resets sp to the init stack and Mfree's the string area ($d6) and the stack block ($ca(a5)).
;------------------------------------------------------------------------------
free_runtime_memory:
	movea.l	(sp)+,a3
	lea	font_8x16(a5),sp
	move.l	heap_block(a5),-(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	move.l	stack_block(a5),(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	addq.l	#8,sp
	jmp	(a3)

;------------------------------------------------------------------------------
; END: disables events and the 200 Hz timer IRQ hook, closes all files, resets the screen, joystick
; vector, VDI/AES, exception and interrupt vectors, and returns to the init (program exit).
; jsr $1390(a5): END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
;------------------------------------------------------------------------------
rt_end:
	st	events_disabled(a5)
	bclr	#$6,$fffffa11.w                 ; MFP ISRB
	moveq	#0,d0
	bsr.w	rt_close
	move.l	screen_base(a5),screen0_base(a5)

;------------------------------------------------------------------------------
; END: resets the screen state (mod_143_part13) and restores the joystick vector.
;------------------------------------------------------------------------------
end_reset_screen:
	moveq	#0,d0
	bsr.w	screen_select
	movem.l	joyvec_ptr(a5),a0-a1
	move.l	a1,(a0)

;------------------------------------------------------------------------------
; END: if the AES was used ($83f(a5)) closes it (mod_1f8, appl_exit).
;------------------------------------------------------------------------------
end_aes_exit:
	tst.b	aes_used(a5)
	beq.s	end_restore_exceptions

;------------------------------------------------------------------------------
; END: closes the VDI virtual workstation (mod_1f8, v_clsvwk).
;------------------------------------------------------------------------------
end_close_vwk:
	bsr.w	vdi_close_virtual_workstation

;------------------------------------------------------------------------------
; END: AES appl_exit.
;------------------------------------------------------------------------------
end_appl_exit:
	clr.l	aes_control_counts(a5)
	clr.l	$4c4(a5)
	moveq	#19,d0
	bsr.w	aes_call

;------------------------------------------------------------------------------
; END: restores the exception vectors 2-9 saved in dat_07902.
;------------------------------------------------------------------------------
end_restore_exceptions:
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#7,d0
.l00e5e:
	move.l	(a1)+,(a0)+
	dbra	d0,.l00e5e

;------------------------------------------------------------------------------
; Restores the system state: interrupts off, puts back the Timer C, ACIA and VBL vectors, conterm and
; etv_critic; then usp and returns to the address saved at init ($de(a5)).
; Piece $155 of the library
;------------------------------------------------------------------------------
restore_vectors:
	move.w	#$2700,sr

;------------------------------------------------------------------------------
; Restores the Timer C vector ($114).
;------------------------------------------------------------------------------
restore_timer_c:
	move.l	old_timer_c(a5),$114.w

;------------------------------------------------------------------------------
; Restores the ACIA vector ($118).
;------------------------------------------------------------------------------
restore_acia:
	move.l	old_acia(a5),$118.w                  ; MFP FDC/HDC

;------------------------------------------------------------------------------
; Restores the VBL vector, conterm and etv_critic.
;------------------------------------------------------------------------------
restore_vbl_conterm_critic:
	move.l	old_vbl(a5),$70.w                   ; VBL vector
	move.b	saved_conterm(a5),$484.w                 ; conterm
	move.l	old_etv_critic(a5),$404.w                  ; etv_critic

;------------------------------------------------------------------------------
; Interrupts on, restores usp and returns to the init caller.
;------------------------------------------------------------------------------
restore_usp_return:
	move.w	#$2300,sr
	movea.l	saved_usp(a5),a0
	move.l	a0,usp
	move.l	init_return(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; Relocates the compiled program: header at $c6(a5) (text/data/bss lengths, relocation info), adds the
; code base to each long given by the GEMDOS style relocation table (byte offsets, 1 = skip 254).
;------------------------------------------------------------------------------
relocate_program:
	movea.l	prog_header(a5),a0
	lea	$30(a0),a1
	movea.l	a1,a2
	move.l	a1,d1
	adda.l	(a0)+,a2
	adda.l	(a0)+,a2
	adda.l	(a0)+,a2
	move.l	(a0)+,d0
	beq.s	relocate_done
	adda.l	(a2)+,a1
	add.l	d1,(a1)
	subq.w	#3,d0
	moveq	#0,d2
	bra.s	relocate_count

;------------------------------------------------------------------------------
; Relocation table loop.
;------------------------------------------------------------------------------
relocate_loop:
	move.b	(a2)+,d2
	bne.s	.l00ec4
	adda.w	#$1fe,a1
	subq.w	#1,d0
	bne.s	relocate_loop
	bra.s	relocate_done
.l00ec4:
	adda.l	d2,a1
	adda.l	d2,a1
	add.l	d1,(a1)

;------------------------------------------------------------------------------
; Relocation loop counter.
;------------------------------------------------------------------------------
relocate_count:
	subq.w	#1,d0

;------------------------------------------------------------------------------
; Inner branch of relocate_program; the jump table slot $1384 is a template: copied over slot $1388 by
; arm_statement_hook its bra.w lands 4 bytes further, at the 'lea jt_1388' just before rt_1380.
; jsr $1384(a5): not a routine: template slot copied over $1388 when an event is pending; its bra.w lands on the 'lea
; jt_1388(pc),a0' before rt_between_statements_events
;------------------------------------------------------------------------------
rt_event_hook_template:
	bne.s	relocate_loop

;------------------------------------------------------------------------------
; rts.
;------------------------------------------------------------------------------
relocate_done:
	rts
	lea	jt_1388(pc),a0

;------------------------------------------------------------------------------
; Statement hook (reached through the patched slot $1388 via the lea before it): copies slot $1380 back
; over slot $1388 (restoring rt_between_statements), runs the pending events (sub_0076a), then falls into
; rt_between_statements.
; jsr $1380(a5): patched-in statement hook: restores slot $1388 from slot $1380 (a0 -> jt_1388), runs the pending events
; (ON ... handlers), then continues as rt_between_statements
;------------------------------------------------------------------------------
rt_between_statements_events:
	move.l	-$8(a0),(a0)
	bsr.w	event_check_now

;------------------------------------------------------------------------------
; Between statements: records the statement's sp ($8e) and address ($64(a5)) for errors/RESUME.
; jsr $1388(a5): called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME;
; patched to run pending events
;------------------------------------------------------------------------------
rt_between_statements:
	movea.l	(sp)+,a0
	move.l	sp,stmt_sp(a5)
	move.l	a0,stmt_pc(a5)
	jmp	(a0)

;------------------------------------------------------------------------------
; CLEAR: disables events, resets sprites, screen, files, MEMORY blocks, ON handlers, all variables and the
; string area, RESTORE; then re-enables events.
; jsr $138c(a5): CLEAR: closes all channels, frees MEMORY blocks, resets sprites/screen/event handlers, clears all
; variables and the string area, RESTORE
;------------------------------------------------------------------------------
rt_clear:
	st	events_disabled(a5)

;------------------------------------------------------------------------------
; CLEAR part: resets the 8 sprite records (inactive, background save pointers to the screen end + $7d00).
;------------------------------------------------------------------------------
clear_sprites:
	lea	sprite_table(a5),a0
	movea.l	screen0_base(a5),a1
	adda.w	#$7d00,a1
	moveq	#7,d0
.l00efa:
	clr.w	(a0)+
	move.l	a1,(a0)+
	move.l	a1,(a0)+
	move.l	#$ffff,(a0)+
	clr.w	(a0)+
	clr.l	(a0)+
	move.l	a1,(a0)+
	dbra	d0,.l00efa

;------------------------------------------------------------------------------
; CLEAR part: resets the screen state and closes all files (CLOSE 0).
;------------------------------------------------------------------------------
clear_screen_close:
	moveq	#0,d0
	bsr.w	screen_select
	moveq	#0,d0
	bsr.w	rt_close

;------------------------------------------------------------------------------
; CLEAR part: Mfree's all blocks in the chain $354(a5) (memory allocated by the program).
; Piece $156 of the library (needs rt_mouseon, mod_174)
;------------------------------------------------------------------------------
clear_free_mallocs:
	move.l	malloc_chain(a5),d0
	beq.s	clear_reset_vars
	movea.l	d0,a0
	move.l	(a0),malloc_chain(a5)
	move.l	d0,-(sp)
	move.w	#$49,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bra.s	clear_free_mallocs

;------------------------------------------------------------------------------
; CLEAR part: clears the ON ERROR/ON KEY/ON HELP/ON TIMER/ON MOUSEBUT handlers and other state.
; Piece $157 of the library (needs rt_single_to_long, rt_print_char, mod_16c, mod_162, rt_using, rt_def_sprite_word_e,
; mod_161, mod_17d)
;------------------------------------------------------------------------------
clear_reset_vars:
	clr.w	defsng_flag(a5)
	sf	in_on_error(a5)
	clr.l	on_error_handler(a5)
	clr.l	on_key_handler(a5)
	clr.l	on_help_handler(a5)
	clr.l	on_timer_handler(a5)
	clr.l	on_mousebut_handler(a5)
	clr.l	common_list_size(a5)
	tst.b	keep_strtemp_size(a5)
	bne.s	clear_init_areas
	clr.l	strtemp_size(a5)

;------------------------------------------------------------------------------
; CLEAR part: sets up the program data pointers ($40-$7c(a5): code, data, variables, string area, stack),
; zeroes every variable (doubles, singles, longs, strings, words, per the header counts), resets DATA
; (rt_on_2), then enables events and calls the caller on the new stack; returning from there raises
; ERROR 3 (RETURN without GOSUB, loc_07874).
;------------------------------------------------------------------------------
clear_init_areas:
	move.l	screen0_base(a5),linea_base(a5)
	move.l	screen0_base(a5),$1078(a5)
	sf	ndc_on(a5)
	st	rad_mode(a5)
	movea.l	prog_header(a5),a0
	movea.l	a0,a1
	lea	$30(a1),a2
	move.l	a2,prog_text(a5)
	adda.l	(a1)+,a2
	move.l	a2,prog_data(a5)
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	move.l	a2,$48(a5)
	movea.l	var_base(a5),a2
	addq.l	#4,a1
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	move.l	a2,$50(a5)
	movea.l	heap_block(a5),a2
	move.l	a2,$86(a5)
	move.l	a2,heap_bottom(a5)
	move.l	a2,heap_ptr4(a5)
	move.l	a2,str_heap_ptr(a5)
	adda.l	heap_size(a5),a2
	subq.l	#2,a2
	move.l	a2,heap_top(a5)
	suba.l	strtemp_size(a5),a2
	move.l	a2,strtemp_free(a5)
	move.l	a2,strtemp_base(a5)
	movea.l	stack_block(a5),a2
	lea	$400(a2),a3
	move.l	a3,stack_limit(a5)
	adda.l	stack_size(a5),a2
	move.l	a2,stack_top(a5)
	subq.l	#4,a2
	move.l	a2,stack_top4(a5)
	movea.l	var_base(a5),a6
	movea.l	a6,a3
	move.l	#$8000,d3
	adda.l	d3,a6
	moveq	#0,d1
	adda.w	#$10,a0
	move.l	(a0)+,d0
	divu.w	#$a,d0
	bra.s	.l0100a
.l01004:
	move.w	d3,(a3)+
	move.l	d1,(a3)+
	move.l	d1,(a3)+
.l0100a:
	dbra	d0,.l01004
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l0101a
.l01016:
	move.w	d3,(a3)+
	move.l	d1,(a3)+
.l0101a:
	dbra	d0,.l01016
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l01026
	move.w	d1,(a3)+
.l01026:
	lsr.l	#1,d0
	bcc.s	.l01030
	bra.s	.l0102e
.l0102c:
	move.l	d1,(a3)+
.l0102e:
	move.l	d1,(a3)+
.l01030:
	dbra	d0,.l0102c
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l01040
.l0103c:
	move.l	a5,(a3)+
	move.w	d1,(a3)+
.l01040:
	dbra	d0,.l0103c
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l0104c
	move.w	d1,(a3)+
.l0104c:
	lsr.l	#1,d0
	bcc.s	.l01056
	bra.s	.l01054
.l01052:
	move.l	d1,(a3)+
.l01054:
	move.l	d1,(a3)+
.l01056:
	dbra	d0,.l01052
	suba.l	a0,a0
	bsr.w	rt_restore

;------------------------------------------------------------------------------
; Clears $84(a5), checks events, switches to the program stack $7c(a5), calls back the caller and then
; exits via loc_07874.
;------------------------------------------------------------------------------
clear_enable_events:
	sf	events_disabled(a5)
	bsr.w	event_check_trace
	movea.l	(sp)+,a0
	movea.l	stack_top(a5),sp
	jsr	(a0)
	bra.w	err_return_without_gosub

;------------------------------------------------------------------------------
; Double to long: falls into the single conversion (the low mantissa long d4 only matters for -2^31).
; Overflow -> ERROR 6.
; jsr $1394(a5): double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_to_long:
	nop

;------------------------------------------------------------------------------
; Single (d0 mantissa, d1 = exponent*2 + sign) to long d0, rounded. Overflow -> ERROR 6.
; jsr $1398(a5): single d0/d1 (d1 = exponent*2 + sign) to long d0 (rounded); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_to_long:
	move.l	d6,-(sp)
	asr.w	#1,d1
	bmi.s	single_to_long_zero
	bcs.s	.l01092
	moveq	#32,d6
	sub.w	d1,d6
	beq.s	single_to_long_overflow
	bcs.s	single_to_long_overflow
	moveq	#0,d1
	lsr.l	d6,d0
	addx.l	d1,d0
	bmi.s	single_to_long_overflow
	move.l	(sp)+,d6
	rts
.l01092:
	subi.w	#$20,d1
	beq.s	.l010a8
	bcc.s	single_to_long_overflow
	neg.w	d1
	moveq	#0,d6
	lsr.l	d1,d0
	addx.l	d6,d0
	neg.l	d0
	move.l	(sp)+,d6
	rts
.l010a8:
	cmpi.l	#$80000000,d0
	bne.s	single_to_long_overflow
	move.l	a0,-(sp)
	movea.l	8(sp),a0
	move.w	-(a0),d6
	movea.l	(sp)+,a0
	cmpi.w	#$1398,d6
	beq.s	single_to_long_ret2
	tst.l	d4
	bmi.s	single_to_long_overflow

;------------------------------------------------------------------------------
; Restores d6 and returns.
; Piece $158 of the library (needs mod_159)
;------------------------------------------------------------------------------
single_to_long_ret:
	move.l	(sp)+,d6
	rts

;------------------------------------------------------------------------------
; Result 0.
;------------------------------------------------------------------------------
single_to_long_zero:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Restores d6 (keeping the flags) and returns.
;------------------------------------------------------------------------------
single_to_long_ret2:
	movem.l	(sp)+,d6
	rts

;------------------------------------------------------------------------------
; Overflow in a float to integer conversion: mod_159 (ERROR 6).
;------------------------------------------------------------------------------
single_to_long_overflow:
	bra.w	err_overflow

;------------------------------------------------------------------------------
; Double d0/d1/d4 to single d0/d1: rounds with the top bit of d4. Overflow -> ERROR 6.
; jsr $139c(a5): double d0/d1/d4 to single d0/d1, rounding with the top bit of d4; overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_to_single:
	tst.l	d4
	bpl.s	.l010e4
	addq.l	#1,d0
	bmi.s	.l010e4
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l010e4:
	rts

;------------------------------------------------------------------------------
; Long d0 to single d0/d1 (normalised mantissa, exponent word with the sign in bit 0; 0 -> d1 = $8000).
; jsr $13a0(a5): long d0 to single d0/d1 (normalised mantissa, d1 = exponent*2 + sign; 0 -> d1 = $8000)
;------------------------------------------------------------------------------
rt_long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.s	.l0110e
	bpl.s	.l010f4
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l0110c
.l010f4:
	cmpi.l	#$8000,d0
	bcc.s	.l01102
	subi.w	#$20,d1
	swap	d0
.l01102:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l01102
	subq.w	#1,d1
.l0110c:
	rts
.l0110e:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; REPEAT/WHILE: nothing to do (rts).
; jsr $13a4(a5): REPEAT/WHILE marker: does nothing (rts)
;------------------------------------------------------------------------------
rt_repeat:
	rts

;------------------------------------------------------------------------------
; jsr $13a8(a5): PRINT a long integer (d0) with ';' : converts it with STR$ and prints the string; the
; temporary is freed again.
; jsr $13a8(a5): PRINT of a long d0 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_long:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; jsr $13ac(a5): PRINT a long integer followed by ',' (STR$(d0), then the string and a TAB).
; jsr $13ac(a5): PRINT of a long d0 followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_long_comma:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; jsr $13b0(a5): PRINT a long integer followed by a new line (STR$(d0), the string, CR LF).
; jsr $13b0(a5): PRINT of a long d0 followed by a new line
;------------------------------------------------------------------------------
rt_print_long_newline:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; ASC/MID$ byte of a string variable: a2 -> descriptor (address.l, length.w at 4); d0 = position (1-based).
; Returns d0 = the byte, 0 when past the end. A FIELD string (flag byte at -4) is read from the channel's
; record buffer.
; jsr $13b4(a5): ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end;
; handles FIELD strings
;------------------------------------------------------------------------------
rt_asc:
	move.w	d1,-(sp)
	move.w	4(a2),d1
	sub.w	d0,d1
	bcs.s	.l0117e
	movea.l	(a2),a2
	tst.b	-$4(a2)
	bne.s	.l01162
	adda.w	d0,a2
	moveq	#0,d0
	move.b	-(a2),d0
	move.w	(sp)+,d1                        ; byte at position d0
	rts
.l01162:
	move.w	(a2)+,d1                        ; FIELD variable: the record buffer of channel (a2)
	move.l	(a2),-(sp)
	lea	channel_table(a5),a2
	asl.w	#4,d1
	adda.w	d1,a2
	movea.l	8(a2),a2
	adda.l	(sp)+,a2
	adda.w	d0,a2
	moveq	#0,d0
	move.b	-(a2),d0
	move.w	(sp)+,d1
	rts
.l0117e:
	moveq	#0,d0
	move.w	(sp)+,d1
	rts

;------------------------------------------------------------------------------
; DATA: pops the return address (the DATA values that follow the jsr) into the READ pointer $348(a5) and
; returns to the caller's caller.
; jsr $13b8(a5): DATA block: pops the return address (the data after the jsr) into the READ pointer and returns to the
; caller's caller (RESTORE calls the block)
;------------------------------------------------------------------------------
rt_data:
	move.l	(sp)+,data_ptr(a5)
	rts

;------------------------------------------------------------------------------
; BITBLT screen -> memory: a0/a1 = source/destination memory form addresses, d0 = mode, d2-d5 = rectangles.
; Sets the two MFDBs (dat_078da/dat_078ee) and goes to bitblt_common.
; jsr $13bc(a5): BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
;------------------------------------------------------------------------------
rt_bitblt_screen_to_mem:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	bitblt_src_mfdb(pc),a2
	lea	bitblt_dst_mfdb(pc),a3
	st	-(sp)
	bra.s	bitblt_common

;------------------------------------------------------------------------------
; BITBLT memory -> screen: as rt_bitblt with the MFDBs exchanged; the destination is clipped to the
; clip rectangle when clipping is on.
; jsr $13c0(a5): BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when
; on
;------------------------------------------------------------------------------
rt_bitblt_mem_to_screen:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	bitblt_dst_mfdb(pc),a2
	lea	bitblt_src_mfdb(pc),a3
	sf	-(sp)

;------------------------------------------------------------------------------
; BITBLT body: fills the memory MFDB (width, height, words per line), clips the rectangles to the form
; sizes and to the screen clip rectangle ($31c(a5)), then calls VDI vro_cpyfm (opcode 109) via sub_053e6.
; In: a2/a3 = source/dest MFDB, a0/a1 = addresses, d0 = mode, d2-d5 = coordinates; flag byte on the stack.
; Piece $15a of the library (needs mod_1f9)
;------------------------------------------------------------------------------
bitblt_common:
	move.l	a0,(a2)
	move.l	a1,(a3)
	move.w	d0,vdi_intin(a5)
	lea	bitblt_dst_mfdb_size(pc),a0
	move.l	d3,(a0)+
	move.l	d3,d0
	swap	d0
	moveq	#15,d1
	add.w	d0,d1
	lsr.w	#4,d1
	move.w	d1,(a0)
	move.l	d2,d0
	swap	d0
	move.w	d2,d1
	move.l	d3,d2
	swap	d2
	move.w	d5,d7
	move.l	d5,d6
	swap	d6
	move.w	d4,d5
	swap	d4
	cmp.w	d6,d2
	bcs.s	.l011dc
	move.w	d6,d2
.l011dc:
	cmp.w	d7,d3
	bcs.s	.l011e2
	move.w	d7,d3
.l011e2:
	subq.w	#1,d2
	subq.w	#1,d3
	move.w	d2,d6
	move.w	d3,d7
	add.w	d0,d2
	add.w	d1,d3
	add.w	d4,d6
	add.w	d5,d7
	tst.w	d0
	bpl.s	.l011fa
	sub.w	d0,d4
	clr.w	d0
.l011fa:
	tst.w	d1
	bpl.s	.l01202
	sub.w	d1,d5
	clr.w	d1
.l01202:
	tst.w	d4
	bpl.s	.l0120a
	sub.w	d4,d0
	clr.w	d4
.l0120a:
	tst.w	d5
	bpl.s	.l01212
	sub.w	d5,d1
	clr.w	d5
.l01212:
	tst.b	(sp)+
	bne.s	.l01248
	tst.b	clip_on(a5)
	beq.s	.l01248
	lea	$322(a5),a1
	cmp.w	(a1),d7
	blt.s	.l0122a
	sub.w	(a1),d7
	sub.w	d7,d3
	move.w	(a1),d7
.l0122a:
	cmp.w	-(a1),d6
	blt.s	.l01234
	sub.w	(a1),d6
	sub.w	d6,d2
	move.w	(a1),d6
.l01234:
	cmp.w	-(a1),d5
	bgt.s	.l0123e
	sub.w	(a1),d5
	sub.w	d5,d1
	move.w	(a1),d5
.l0123e:
	cmp.w	-(a1),d4
	bgt.s	.l01248
	sub.w	(a1),d4
	sub.w	d4,d0
	move.w	(a1),d4
.l01248:
	cmp.w	d0,d2
	blt.s	.l0124e
	cmp.w	d1,d3                           ; empty rectangle: nothing to do
.l0124e:
	blt.s	.l0126e
	movem.l	a2-a3,$4d6(a5)
	move.l	#$6d0004,vdi_control(a5)               ; vro_cpyfm: opcode 109, 4 ptsin, 1 intin
	move.w	#$1,$4ce(a5)
	movem.w	d0-d7,input_line(a5)
	bsr.w	vdi_call
.l0126e:
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; jsr $13c4(a5): adds 1 to the double d0/d1/d4 (sub_054b6). Overflow -> ERROR 6.
; jsr $13c4(a5): double + 1: d0/d1/d4 = d0/d1/d4 + 1 (keeps d2-d3/d5-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_inc:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_add_half_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; jsr $13c8(a5): subtracts 1 from the double d0/d1/d4 (sub_0552c). Overflow -> ERROR 6.
; jsr $13c8(a5): double - 1: d0/d1/d4 = d0/d1/d4 - 1 (keeps d2-d3/d5-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_dec:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_sub_half_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; Single + 1: adds 1 to the single d0/d1 (sub_0541c), keeping d2-d7.
; jsr $13cc(a5): single + 1: d0/d1 = d0/d1 + 1 (keeps d2-d7)
;------------------------------------------------------------------------------
rt_single_inc:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_add_half_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; Single - 1: subtracts 1 from the single d0/d1 (sub_0546a), keeping d2-d7.
; jsr $13d0(a5): single - 1: d0/d1 = d0/d1 - 1 (keeps d2-d7)
;------------------------------------------------------------------------------
rt_single_dec:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_sub_half_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; Single addition: d0/d1 = d0/d1 + d2/d3 (mod_15f), keeping d4-d7. Overflow -> ERROR 6.
; jsr $13d4(a5): single addition d0/d1 = d0/d1 + d2/d3 (keeps d4-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_add:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_add_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; Double addition: d0/d1/d4 = d0/d1/d4 + d2/d3/d5 (mod_160), keeping d6/d7. Overflow -> ERROR 6.
; jsr $13d8(a5): double addition d0/d1/d4 = d0/d1/d4 + d2/d3/d5 (keeps d6-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_add:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_add_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; String concatenation: d2/d3 (address/length) + d0/d1; the result is a new temporary (mod_162).
; Out: d0/d1 = result. Length > 32767 -> ERROR 15 (String too long, mod_161).
; jsr $13dc(a5): string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR
; 15
;------------------------------------------------------------------------------
rt_string_concat:
	movem.l	d4-d5/a0-a1,-(sp)
	move.w	d1,d5
	move.l	d0,d4
	add.w	d3,d1
	bvs.w	err_string_too_long
	bsr.w	str_alloc_temp
	movea.l	d2,a1
	lsr.w	#1,d3
	bcc.s	.l012e2
	move.b	(a1)+,(a0)+
.l012e2:
	lsr.w	#1,d3
	bcc.s	.l012f0
	bra.s	.l012ec
.l012e8:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l012ec:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l012f0:
	dbra	d3,.l012e8
	movea.l	d4,a1
	lsr.w	#1,d5
	bcc.s	.l012fc
	move.b	(a1)+,(a0)+
.l012fc:
	lsr.w	#1,d5
	bcc.s	.l0130a
	bra.s	.l01306
.l01302:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l01306:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0130a:
	dbra	d5,.l01302
	movem.l	(sp)+,d4-d5/a0-a1
	rts

;------------------------------------------------------------------------------
; PRINT a string (d0 = address, d1 = length) on the current output channel, character by character.
; jsr $13e0(a5): PRINT of the string d0 (address)/d1 (length) on the current output, no separator
;------------------------------------------------------------------------------
rt_print_string:
	move.l	a0,-(sp)
	movea.l	d0,a0
	bsr.s	print_chars
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; Prints the next character of a0 (mod_164) while d1 counts down.
; Piece $163 of the library (needs mod_164)
;------------------------------------------------------------------------------
print_chars_loop:
	move.b	(a0)+,d0
	bsr.s	print_char

;------------------------------------------------------------------------------
; Prints d1 characters from a0 (a0 advanced).
;------------------------------------------------------------------------------
print_chars:
	dbra	d1,print_chars_loop
	rts

;------------------------------------------------------------------------------
; PRINT a string followed by ',' : prints the string then a TAB (CHR$(9)).
; jsr $13e4(a5): PRINT of the string d0/d1 followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_string_comma:
	bsr.s	rt_print_string
	moveq	#9,d0                           ; ',' in PRINT: TAB

;------------------------------------------------------------------------------
; Prints the character d0 on the current output (mod_166).
; Piece $164 of the library (needs mod_166)
;------------------------------------------------------------------------------
print_char:
	bra.w	char_out_stub

;------------------------------------------------------------------------------
; PRINT a string followed by a new line (CR LF).
; jsr $13e8(a5): PRINT of the string d0/d1 followed by a new line (CR LF)
;------------------------------------------------------------------------------
rt_print_string_newline:
	bsr.s	rt_print_string

;------------------------------------------------------------------------------
; Prints CR LF on the current output (keeps d0); clears the column counter of the current window.
; Piece $165 of the library (needs mod_166)
;------------------------------------------------------------------------------
print_newline:
	move.l	d0,-(sp)

;------------------------------------------------------------------------------
; Clears byte $f of the current window record before the CR LF.
;------------------------------------------------------------------------------
print_newline_clear_col:
	move.l	a0,-(sp)
	movea.l	cur_window(a5),a0
	clr.b	$f(a0)
	movea.l	(sp)+,a0

;------------------------------------------------------------------------------
; Prints CR and LF (mod_166), restores d0.
;------------------------------------------------------------------------------
print_crlf:
	moveq	#13,d0                          ; CR
	bsr.w	char_out_stub
	moveq	#10,d0                          ; LF
	bsr.w	char_out_stub
	move.l	(sp)+,d0
	rts

;------------------------------------------------------------------------------
; Reads the string constant that follows the jsr (length byte, text, padded to even) and returns past it.
; Out: d0 = text address, d1 = length.
; jsr $13ec(a5): string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length;
; returns past it
;------------------------------------------------------------------------------
rt_string_constant:
	move.l	a0,-(sp)
	movea.l	4(sp),a0
	moveq	#0,d1
	move.b	(a0)+,d1
	move.l	a0,d0
	adda.l	d1,a0                           ; skip the text
	btst	#$0,d1
	bne.s	.l01366                         ; pad to an even address
	addq.l	#1,a0
.l01366:
	move.l	a0,4(sp)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; DIM: creates (or re-creates) an array. d0 = offset of the array pointer in the variables (a6), d1 =
; number of dimensions, d2 = element size (high word: type), bounds on the stack. Moves the other arrays and
; the FIELD buffers, writes the header (size, element size, offset, dims, bounds) and clears the elements
; (0, 0.0 or empty strings).
; jsr $13f0(a5): DIM: creates the array whose pointer is at d0(a6); d1 = dimensions, d2 = element size (high word type),
; bounds on the stack; moves other arrays and clears the elements
;------------------------------------------------------------------------------
rt_dim:
	movem.l	a3-a4,-(sp)
	movea.l	a6,a0
	adda.w	d0,a0
	move.l	d1,d7
	subq.w	#1,d7
	move.l	d7,d5
	add.w	d5,d5
	bne.s	.l01382
	moveq	#2,d5
.l01382:
	addi.w	#$e,d5
	lea	$c(sp),a1
	addq.l	#1,(a1)
	move.l	(a1)+,d6
	bra.s	.l013a0
.l01390:
	addq.l	#2,a1
	addq.w	#1,(a1)
	move.l	d6,d3
	swap	d3
	mulu.w	(a1),d3
	swap	d3
	mulu.w	(a1)+,d6
	add.l	d3,d6
.l013a0:
	dbra	d7,.l01390
	move.w	d6,d7
	swap	d6
	mulu.w	d2,d6
	swap	d6
	clr.w	d6
	mulu.w	d2,d7
	add.l	d7,d6
	addq.l	#8,d6
	addq.l	#7,d6
	lsr.l	#4,d6
	add.l	d6,d6
	moveq	#0,d3
	moveq	#0,d4
	movea.l	heap_bottom(a5),a3
	movea.l	a3,a4
	tst.l	(a0)
	beq.s	.l013d8
	movea.l	(a0),a3
	suba.l	d5,a3
	movea.l	a3,a4
	movea.l	a3,a1
	move.l	(a1)+,d4
	adda.l	d4,a4
	sub.l	d5,d4
	move.l	d5,d3
.l013d8:
	move.l	d6,d7
	add.l	d5,d7
	sub.l	d4,d7
	sub.l	d3,d7
	move.l	d4,-(sp)
	move.l	d7,d4
	move.l	d4,-(sp)
	movem.l	a0-a1,-(sp)
	movea.l	a4,a0
	bra.s	.l013f8
.l013ee:
	movea.l	a6,a1
	adda.w	8(a0),a1
	add.l	d4,(a1)
	adda.l	(a0),a0
.l013f8:
	cmpa.l	heap_bottom(a5),a0
	bne.s	.l013ee
	movem.l	(sp)+,a0-a1
	add.l	d4,heap_bottom(a5)
	bsr.w	str_heap_shift
	move.l	(sp)+,d4
	lea	channel_buffers(a5),a1                     ; move the FIELD buffer pointers of the 16 channels too
	moveq	#15,d3
.l01412:
	add.l	d4,(a1)
	adda.w	#$10,a1
	dbra	d3,.l01412
	move.l	(sp)+,d4
	move.l	d6,(a3)
	add.l	d5,(a3)+
	move.l	d2,(a3)+
	move.w	d0,(a3)+
	move.w	d1,(a3)+
	lea	$c(sp),a1
	subq.w	#1,d1
	bne.s	.l01434
	move.l	(a1),(a3)+
	bra.s	.l0143c
.l01434:
	addq.l	#2,a1
	move.w	(a1)+,(a3)+
	dbra	d1,.l01434
.l0143c:
	move.l	a3,(a0)
	adda.l	d4,a3
	sub.l	d4,d6
	ble.s	.l0147c
	moveq	#0,d0                           ; fill the new elements: 0 / 0.0 / empty string per type
	move.w	#$8000,d1
	moveq	#10,d3
	swap	d2
	subq.b	#1,d2
	beq.s	.l01482
	bcs.s	.l0148c
	bmi.s	.l01498
	lsr.l	#2,d6
	bcc.s	.l0145c
	move.w	d0,(a3)+
.l0145c:
	lsr.l	#1,d6
	bcc.s	.l01462
	move.l	d0,(a3)+
.l01462:
	lsr.l	#1,d6
	bcs.s	.l0146e
	bra.s	.l01472
.l01468:
	swap	d6
.l0146a:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l0146e:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l01472:
	dbra	d6,.l0146a
	swap	d6
	dbra	d6,.l01468
.l0147c:
	movem.l	(sp)+,a3-a4
	rts
.l01482:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l01482
	bra.s	.l0147c
.l0148c:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	sub.l	d3,d6
	bgt.s	.l0148c
	bra.s	.l0147c
.l01498:
	move.l	a5,(a3)+
	move.w	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l01498
	bra.s	.l0147c

;------------------------------------------------------------------------------
; jsr $13f4(a5): PRINT a double (d0/d1/d4) with ';' : STR$ (rt_str_str_3) then prints the string.
; jsr $13f4(a5): PRINT of a double d0/d1/d4 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_double:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; jsr $13f8(a5): PRINT a double followed by ',' (TAB).
; jsr $13f8(a5): PRINT of a double followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_double_comma:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; jsr $13fc(a5): PRINT a double followed by a new line.
; jsr $13fc(a5): PRINT of a double followed by a new line
;------------------------------------------------------------------------------
rt_print_double_newline:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; jsr $1400(a5): PRINT a single (d0/d1) with ';' : STR$ (rt_str_str_2) then prints the string.
; jsr $1400(a5): PRINT of a single d0/d1 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_single:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; jsr $1404(a5): PRINT a single followed by ',' (TAB).
; jsr $1404(a5): PRINT of a single followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_single_comma:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; jsr $1408(a5): PRINT a single followed by a new line.
; jsr $1408(a5): PRINT of a single followed by a new line
;------------------------------------------------------------------------------
rt_print_single_newline:
	move.l	strtemp_free(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,strtemp_free(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; jsr $140c(a5): single subtraction d0/d1 = d0/d1 - d2/d3 (mod_167), keeping d4-d7. Overflow -> ERROR 6.
; jsr $140c(a5): single subtraction d0/d1 = d2/d3 (left) - d0/d1 (keeps d4-d7)
;------------------------------------------------------------------------------
rt_single_sub:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_rsub_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; jsr $1410(a5): double subtraction d0/d1/d4 = d0/d1/d4 - d2/d3/d5 (mod_168), keeping d6/d7.
; jsr $1410(a5): double subtraction d0/d1/d4 = d2/d3/d5 (left) - d0/d1/d4 (keeps d6-d7)
;------------------------------------------------------------------------------
rt_double_sub:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; Single division: d0/d1 = d2/d3 / d0/d1 (sub_05226), keeping d4-d7. Division by zero -> ERROR 11.
; jsr $1414(a5): single division d0/d1 = d2/d3 (left) / d0/d1 (keeps d4-d7); division by zero -> ERROR 11
;------------------------------------------------------------------------------
rt_single_div:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_div_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; Double division (mod_16a), keeping d6/d7. Division by zero -> ERROR 11 (mod_1f0).
; jsr $1418(a5): double division d0/d1/d4 = d2/d3/d5 (left) / d0/d1/d4 (keeps d6-d7); division by zero -> ERROR 11
;------------------------------------------------------------------------------
rt_double_div:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_div_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; PRINT one character d0 on the current output (mod_166).
; jsr $141c(a5): PRINT of the single character d0 on the current output
;------------------------------------------------------------------------------
rt_print_char:
	bra.w	char_out_stub

;------------------------------------------------------------------------------
; STR$ of a long integer d0 (as a single when $32a(a5) is set): leading space or '-', decimal digits.
; Out: d0/d1 = temporary string.
; jsr $1420(a5): STR$ of a long d0: out d0/d1 = temporary string (sign or space, digits); formatted as a single when
; USING is active
;------------------------------------------------------------------------------
rt_str_long:
	tst.b	defsng_flag(a5)
	beq.s	.l0154a
	bsr.w	rt_long_to_single
	bra.s	rt_str_single
.l0154a:
	movem.l	d2-d6/a0,-(sp)
	moveq	#10,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc_temp

;------------------------------------------------------------------------------
; Writes the long d2 as decimal (base d6) right-aligned into the new temporary a0 (length d1), with a
; leading space or '-'.
; Piece $18b of the library
;------------------------------------------------------------------------------
long_to_decimal:
	moveq	#32,d5
	tst.l	d2
	bpl.s	.l01562
	neg.l	d2
	moveq	#45,d5
.l01562:
	adda.w	d1,a0
	moveq	#1,d1
.l01566:
	move.w	d2,d3
	clr.w	d2
	swap	d2
	divu.w	d6,d2
	move.l	d2,d4
	move.w	d3,d4
	divu.w	d6,d4
	swap	d2
	move.w	d4,d2
	swap	d4
	addi.b	#$30,d4
	cmpi.b	#$3a,d4
	bcs.s	.l01586
	addq.w	#7,d4
.l01586:
	move.b	d4,-(a0)
	addq.w	#1,d1
	tst.l	d2
	bne.s	.l01566
	move.b	d5,-(a0)
	move.l	a0,d0
	movem.l	(sp)+,d2-d6/a0
	rts

;------------------------------------------------------------------------------
; STR$ of a single (d0/d1): converts with mod_16b into a 48-byte temporary. Out: d0/d1 = string.
; With $32a(a5) set the text is reformatted (mod_157_part6) and copied from $5ea(a5).
; jsr $1424(a5): STR$ of a single d0/d1: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_single:
	movem.l	d0-d7/a0-a4,-(sp)
	moveq	#48,d1
	bsr.w	str_alloc_temp
	move.l	(sp)+,d0
	move.l	(sp)+,d1
	movea.l	a0,a3
	moveq	#1,d6
	move.l	a3,-(sp)
	bsr.w	double_to_str
	move.w	a3,d1
	move.l	(sp)+,d0
	sub.w	d0,d1

;------------------------------------------------------------------------------
; STR$ of a float, second part: when $32a(a5) is set reformats the number text (mod_157_part6) and copies
; the result ($5ea(a5), length $5e8(a5)) into a new temporary.
;------------------------------------------------------------------------------
str_float_reformat:
	tst.b	defsng_flag(a5)
	beq.s	.l015f4
	clr.b	(a3)
	movea.l	d0,a2
	bsr.w	using_fill_number
	move.w	fmt_len(a5),d1
	bsr.w	str_alloc_temp
	movea.l	fmt_buf(a5),a1
	addq.l	#1,a1
	move.w	d1,d3
	addq.w	#1,d3
	lsr.w	#2,d3
	bcc.s	.l015dc
	move.w	(a1)+,(a0)+
.l015dc:
	lsr.w	#1,d3
	bcc.s	.l015e2
	move.l	(a1)+,(a0)+
.l015e2:
	lsr.w	#1,d3
	bcc.s	.l015f0
	bra.s	.l015ec
.l015e8:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l015ec:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l015f0:
	dbra	d3,.l015e8
.l015f4:
	movem.l	(sp)+,d2-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; STR$ of a double (d0/d1/d4): as rt_str_str_2 with the double conversion. Out: d0/d1 = string.
; jsr $1428(a5): STR$ of a double d0/d1/d4: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_double:
	movem.l	d0-d3/d5-d7/a0-a4,-(sp)
	moveq	#48,d1
	bsr.w	str_alloc_temp
	move.l	(sp)+,d0
	move.l	(sp)+,d1
	movea.l	a0,a3
	moveq	#0,d6
	move.l	a3,-(sp)
	bsr.w	double_to_str
	move.w	a3,d1
	move.l	(sp)+,d0
	sub.w	d0,d1

;------------------------------------------------------------------------------
; STR$ of a double, second part: optional reformat as str_float_reformat.
;------------------------------------------------------------------------------
str_double_reformat:
	tst.b	defsng_flag(a5)
	beq.s	.l01656
	clr.b	(a3)
	movea.l	d0,a2
	bsr.w	using_fill_number
	move.w	fmt_len(a5),d1
	bsr.w	str_alloc_temp
	movea.l	fmt_buf(a5),a1
	addq.l	#1,a1
	move.w	d1,d3
	addq.w	#1,d3
	lsr.w	#2,d3
	bcc.s	.l0163e
	move.w	(a1)+,(a0)+
.l0163e:
	lsr.w	#1,d3
	bcc.s	.l01644
	move.l	(a1)+,(a0)+
.l01644:
	lsr.w	#1,d3
	bcc.s	.l01652
	bra.s	.l0164e
.l0164a:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l0164e:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01652:
	dbra	d3,.l0164a
.l01656:
	movem.l	(sp)+,d2-d3/d5-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; Single multiplication d0/d1 = d0/d1 * d2/d3 (mod_16d), keeping d4-d7. Overflow -> ERROR 6.
; jsr $142c(a5): single multiplication d0/d1 = d0/d1 * d2/d3 (keeps d4-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_mul:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_mul_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; jsr $1430(a5): double multiplication d0/d1/d4 * d2/d3/d5 (sub_05702), keeping d6/d7.
; jsr $1430(a5): double multiplication d0/d1/d4 = d0/d1/d4 * d2/d3/d5 (keeps d6-d7)
;------------------------------------------------------------------------------
rt_double_mul:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_mul_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; INT of a single d0/d1 (mod_16f), keeping d6/d7.
; jsr $1434(a5): INT of a single d0/d1 (floor), keeps d6-d7
;------------------------------------------------------------------------------
rt_int_single:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_int_single
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; INT of a double d0/d1/d4 (mod_170), keeping d6/d7.
; jsr $1438(a5): INT of a double d0/d1/d4 (floor), keeps d6-d7
;------------------------------------------------------------------------------
rt_int_double:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_int_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; jsr $143c(a5): integer division '' of longs: d0 = d0 \ d1 (truncated, sign by the operands). Uses
; divu when the divisor < $10000, else a shift-subtract loop.
; jsr $143c(a5): integer division of longs (\): d0 = d0 \ d1, truncated, signed
;------------------------------------------------------------------------------
rt_long_intdiv:
	tst.l	d1
	smi	-(sp)
	bpl.s	.l0169c
	neg.l	d1
.l0169c:
	tst.l	d0
	bpl.s	.l016a4
	not.w	(sp)
	neg.l	d0
.l016a4:
	cmpi.l	#$10000,d1
	bcc.s	.l016ca
	move.w	d0,-(sp)
	clr.w	d0
	swap	d0
	divu.w	d1,d0
	swap	d1
	move.w	d0,d1
	swap	d1
	move.w	(sp)+,d0
	divu.w	d1,d0
	move.w	d0,d1
	move.l	d1,d0
	tst.b	(sp)+
	beq.s	.l016c8
	neg.l	d0
.l016c8:
	rts
.l016ca:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	moveq	#0,d4
	bra.s	.l016dc
.l016d6:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l016dc:
	bcc.s	.l016d6
.l016de:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l016f2
	move.l	d4,d0
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l016f0
	neg.l	d0
.l016f0:
	rts
.l016f2:
	cmp.l	d1,d0
	bcs.s	.l016de
	sub.l	d1,d0
	bset	d3,d4
	bra.s	.l016de

;------------------------------------------------------------------------------
; jsr $1440(a5): MOD of singles: d0/d1 = d2/d3 - INT(d2/d3 / d0/d1) * d0/d1 (divide, mod_171, multiply,
; subtract), keeping d4-d7.
; jsr $1440(a5): MOD of singles: d0/d1 = d2/d3 - FIX(d2/d3 / d0/d1) * d0/d1 (keeps d4-d7)
;------------------------------------------------------------------------------
rt_single_mod:
	movem.l	d0-d7,-(sp)
	bsr.w	fp_div_single
	bsr.w	fp_fix_single
	movem.l	(sp)+,d2-d3
	bsr.w	fp_mul_single
	movem.l	(sp)+,d2-d3
	bsr.w	fp_rsub_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; jsr $1444(a5): MOD of doubles: x - INT(x/y)*y with mod_16a, mod_172, sub_05702 and mod_168.
; jsr $1444(a5): MOD of doubles: d0/d1/d4 = d2/d3/d5 - FIX(d2/d3/d5 / d0/d1/d4) * d0/d1/d4
;------------------------------------------------------------------------------
rt_double_mod:
	movem.l	d6-d7,-(sp)
	movem.l	d2-d3/d5,-(sp)
	movem.l	d0-d1/d4,-(sp)
	bsr.w	fp_div_double
	bsr.w	fp_fix_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; MOD of longs: d0 = d0 MOD d1 (remainder, sign of the dividend).
; jsr $1448(a5): MOD of longs: d0 = d0 MOD d1 (remainder, sign of the dividend)
;------------------------------------------------------------------------------
rt_long_mod:
	tst.l	d1
	smi	-(sp)
	bpl.s	.l01750
	neg.l	d1
.l01750:
	tst.l	d0
	bpl.s	.l01758
	not.w	(sp)
	neg.l	d0
.l01758:
	cmpi.l	#$10000,d1
	bcc.s	.l01778
	move.w	d0,-(sp)
	clr.w	d0
	swap	d0
	divu.w	d1,d0
	move.w	(sp)+,d0
	divu.w	d1,d0
	clr.w	d0
	swap	d0
	tst.b	(sp)+
	beq.s	.l01776
	neg.l	d0
.l01776:
	rts
.l01778:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	bra.s	.l01788
.l01782:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l01788:
	bcc.s	.l01782
.l0178a:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l0179c
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l0179a
	neg.l	d0
.l0179a:
	rts
.l0179c:
	cmp.l	d1,d0
	bcs.s	.l0178a
	sub.l	d1,d0
	bra.s	.l0178a

;------------------------------------------------------------------------------
; STRING$-style repetition: d0/d1 = the string, d2 = count; makes a temporary of the string repeated d2
; times. Result >= 32768 bytes -> ERROR 15.
; jsr $144c(a5): a string times a count: new temporary = d2 copies of the string d0/d1; out d0/d1; too long -> ERROR 15
;------------------------------------------------------------------------------
rt_string_times:
	movem.l	d3-d5/a0-a1,-(sp)
	move.w	d1,d5
	move.l	d0,d4
	mulu.w	d2,d1
	cmpi.l	#$8000,d1
	bcc.w	err_string_too_long
	bsr.w	str_alloc_temp
	bra.s	.l017da
.l017be:
	movea.l	d4,a1
	move.w	d5,d3
	lsr.w	#1,d3
	bcc.s	.l017c8
	move.b	(a1)+,(a0)+
.l017c8:
	lsr.w	#1,d3
	bcc.s	.l017d6
	bra.s	.l017d2
.l017ce:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l017d2:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l017d6:
	dbra	d3,.l017ce
.l017da:
	dbra	d2,.l017be
	movem.l	(sp)+,d3-d5/a0-a1
	rts

;------------------------------------------------------------------------------
; Assigns the string d0/d1 to the string variable at a2 (descriptor: address.l, length.w): allocates a new
; block in the string area ($60(a5); garbage collection by mod_173, ERROR 7 via mod_174 when full), with a
; back pointer to the descriptor, and copies the text. Empty strings point at a5.
; jsr $1450(a5): assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer;
; GC, ERROR 7 when full)
;------------------------------------------------------------------------------
rt_string_assign:
	tst.w	d1
	bne.s	.l017ee
	move.l	a5,(a2)+
	move.w	d1,(a2)
	rts
.l017ee:
	movem.l	d2/a0-a1,-(sp)
	movea.l	strtemp_free(a5),a1
	suba.w	d1,a1
	subq.l	#7,a1
	movea.l	str_heap_ptr(a5),a0
	cmpa.l	a0,a1
	bcc.s	.l01810
	bsr.w	str_garbage_collect
	movea.l	str_heap_ptr(a5),a0
	cmpa.l	a0,a1
	bcs.w	err_out_of_memory
.l01810:
	move.w	d1,d2
	addq.w	#1,d2
	andi.w	#$fffe,d2
	move.w	d2,(a0)+
	movea.l	a0,a1
	addq.w	#4,d2
	adda.w	d2,a0
	move.l	a0,str_heap_ptr(a5)
	move.l	a2,(a1)+
	move.l	a1,(a2)+
	move.w	d1,(a2)
	movem.l	(sp)+,d2/a0
	movea.l	d0,a2
	btst	#$0,d0
	beq.s	.l01850
	lsr.w	#1,d1
	bcc.s	.l0183c
	move.b	(a2)+,(a1)+
.l0183c:
	lsr.w	#1,d1
	bcc.s	.l0184a
	bra.s	.l01846
.l01842:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l01846:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l0184a:
	dbra	d1,.l01842
	bra.s	.l01870
.l01850:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l01858
	move.w	(a2)+,(a1)+
.l01858:
	lsr.w	#1,d1
	bcc.s	.l0185e
	move.l	(a2)+,(a1)+
.l0185e:
	lsr.w	#1,d1
	bcc.s	.l0186c
	bra.s	.l01868
.l01864:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l01868:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l0186c:
	dbra	d1,.l01864
.l01870:
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Compares two singles: sets the flags as for right (d0/d1) - left (d2/d3) (sign in bit 0 of the exponent
; word); different signs return d0 = 1 or -1.
; jsr $1454(a5): compares two singles: flags as for right (d0/d1) - left (d2/d3)
;------------------------------------------------------------------------------
rt_single_compare:
	bclr	#$0,d1
	bne.s	.l01890
	bclr	#$0,d3
	bne.s	cmp_result_greater
	cmp.w	d3,d1
	beq.s	.l01886
	rts
.l01886:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l01890:
	bclr	#$0,d3
	beq.s	cmp_result_less
	cmp.w	d1,d3
	beq.s	.l0189c
	rts
.l0189c:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = 1 (flags: greater).
; Piece $175 of the library
;------------------------------------------------------------------------------
cmp_result_greater:
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = -1 (flags: less).
;------------------------------------------------------------------------------
cmp_result_less:
	moveq	#-1,d0
	rts

;------------------------------------------------------------------------------
; Compares two doubles (d0/d1/d4 against d2/d3/d5): flags as for right - left.
; jsr $1458(a5): compares two doubles: flags as for right (d0/d1/d4) - left (d2/d3/d5)
;------------------------------------------------------------------------------
rt_double_compare:
	bclr	#$0,d1
	bne.s	.l018d4
	bclr	#$0,d3
	bne.s	cmp_result_greater
	cmp.w	d3,d1
	beq.s	.l018c0
	rts
.l018c0:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l018cc
	rts
.l018cc:
	bchg	d1,d4
	bchg	d1,d5
	cmp.l	d5,d4
	rts
.l018d4:
	bclr	#$0,d3
	beq.s	cmp_result_less
	cmp.w	d1,d3
	beq.s	.l018e0
	rts
.l018e0:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l018ec
	rts
.l018ec:
	bchg	d1,d4
	bchg	d1,d5
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; PRINT #n: selects the output channel d0 for the following PRINTs (0 = screen); stored in $2e8(a5).
; jsr $145c(a5): PRINT #: selects output channel d0 for the following PRINTs (0 = the screen again)
;------------------------------------------------------------------------------
rt_print_channel:
	lea	output_channel(a5),a1

;------------------------------------------------------------------------------
; Checks that channel d0 is open for output (modes O, A, K, P, V, C, M) and stores it at (a1).
; Wrong mode -> ERROR 54, not open -> ERROR 56.
; Piece $177 of the library (needs mod_176, mod_14d)
;------------------------------------------------------------------------------
set_output_channel:
	bsr.s	get_channel_mode
	cmpi.w	#$4f,d1
	beq.s	.l01926
	cmpi.w	#$41,d1
	beq.s	.l01926
	cmpi.w	#$4b,d1
	beq.s	.l01926
	cmpi.w	#$50,d1
	beq.s	.l01926
	cmpi.w	#$56,d1
	beq.s	.l01926
	cmpi.w	#$43,d1
	beq.s	.l01926
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l01926:
	move.w	d0,(a1)
	rts

;------------------------------------------------------------------------------
; Returns d1 = the mode letter of channel d0 (record at $1d0+16*(n-1)(a5)), 'V' for channel <= 0.
; a0 -> the record's mode word. Not open -> ERROR 56.
; Piece $176 of the library (needs mod_14c)
;------------------------------------------------------------------------------
get_channel_mode:
	lea	$1d2(a5),a0
	move.w	d0,d1
	bpl.s	.l01936
.l01932:
	moveq	#86,d1
	rts
.l01936:
	subq.w	#1,d1
	bmi.s	.l01932
	asl.w	#4,d1
	adda.w	d1,a0
	move.w	(a0),d1
	beq.w	err_file_not_open
	rts

;------------------------------------------------------------------------------
; INPUT #n: selects the input channel d0 (modes I, V, C, M) for the following INPUTs; stored in $2e6(a5).
; Wrong mode -> ERROR 54, not open -> ERROR 56.
; jsr $1460(a5): INPUT #: selects input channel d0 for the following INPUT/INPUT$ (0 = the keyboard again); not open ->
; ERROR 56, wrong mode -> ERROR 54
;------------------------------------------------------------------------------
rt_input_channel:
	movem.l	d1/a0,-(sp)
	bsr.s	get_channel_mode
	cmpi.w	#$49,d1
	beq.s	.l01966
	cmpi.w	#$56,d1
	beq.s	.l01966
	cmpi.w	#$43,d1
	beq.s	.l01966
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l01966:
	move.w	d0,input_channel(a5)
	movem.l	(sp)+,d1/a0
	rts

;------------------------------------------------------------------------------
; CMD n: selects channel d0 as the output for the listing/system output ($2ea(a5)); same checks as PRINT #.
; jsr $1464(a5): CMD: selects channel d0 for the CMD output (checks as PRINT #)
;------------------------------------------------------------------------------
rt_cmd:
	lea	cmd_channel(a5),a1
	bra.s	set_output_channel

; Table of (BASIC error, internal code) word pairs: TOS errors arrive as (-TOS error)<<8 | 57 and are
; mapped to BASIC errors (e.g. -33 -> 53 File not found, -13 -> 70 Disk write protected); others stay
; ERROR 57 (TOS error #).
tos_error_map:
	dc.w	$0035,$2139,$0041,$2239,$0041,$2e39,$003c,$3139
	dc.w	$003c,$0239,$003c,$0439,$003c,$0639,$003c,$0739
	dc.w	$003c,$0839,$0044,$0a39,$0045,$0b39,$0046,$0d39
	dc.w	$0044,$1039

;------------------------------------------------------------------------------
; ERROR n (d0 = error number, or (-TOS error)<<8 | 57): maps TOS errors (tos_error_map), stores ERR
; ($2ec), finds the message (TOS error number put into the text), the statement address and ERL
; (mod_178); resets PRINT USING, channels and temporaries; jumps to the ON ERROR handler if any, else
; prints '? message in line', waits for a key and ENDs.
; jsr $1468(a5): ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON
; ERROR target or prints the message and ends
;------------------------------------------------------------------------------
rt_error:
	lea	a5_base(pc),a5

;------------------------------------------------------------------------------
; ERROR n body (a5 already set): disables events and handles the error as described for rt_error_n.
;------------------------------------------------------------------------------
error_raise:
	subq.b	#1,events_disabled(a5)
	lea	tos_error_map(pc),a0
	moveq	#12,d2
.l019b8:
	move.w	(a0)+,d1
	cmp.w	(a0)+,d0
	dbeq	d2,.l019b8
	bne.s	.l019c4
	move.w	d1,d0
.l019c4:
	sf	keep_strtemp_size(a5)
	move.w	d0,err_number(a5)
	moveq	#0,d1
	move.w	d0,d1
	andi.w	#$ff,d0
	cmpi.w	#$39,d0
	bne.s	.l019f0
	lsr.w	#8,d1
	divu.w	#$a,d1
	ori.l	#$300030,d1
	lea	tos_error_digits(pc),a0
	move.b	d1,(a0)+
	swap	d1
	move.b	d1,(a0)+
.l019f0:
	lea	error_messages(pc),a0
	clr.w	d1
.l019f6:
	move.b	(a0),d1
	adda.w	d1,a0
	dbra	d0,.l019f6
	clr.w	d0
	move.b	(a0)+,d1
	subq.w	#1,d1
	ble.s	.l019f0
	move.l	a0,err_msg_ptr(a5)
	move.w	d1,err_msg_len(a5)
	move.l	stmt_pc(a5),d0
	beq.s	error_reset_io
	move.l	stmt_sp(a5),resume_sp(a5)
	move.l	d0,resume_pc(a5)
	move.l	d0,$2f0(a5)
	bsr.w	find_line_number
	move.w	(a0),erl(a5)

;------------------------------------------------------------------------------
; Error handling: ends PRINT USING, frees temporaries, resets the I/O channels, Fcloses the file of a
; pending LOAD/CHAIN ($2e0(a5)); jumps to the ON ERROR handler ($360(a5)) unless already inside one
; ($341(a5)); else resets the stack.
;------------------------------------------------------------------------------
error_reset_io:
	bsr.w	rt_print_using_end
	clr.w	d1
	bsr.w	rt_using
	move.l	strtemp_base(a5),strtemp_free(a5)
	clr.w	input_channel(a5)
	clr.w	output_channel(a5)
	clr.w	cmd_channel(a5)
	move.w	load_handle(a5),d7
	beq.s	.l01a56
	move.w	d7,-(sp)
	move.w	#$3e,-(sp)
	trap	#1                              ; Fclose
	addq.l	#4,sp
.l01a56:
	tas	in_on_error(a5)
	bne.s	.l01a6e
	move.l	on_error_handler(a5),d0
	beq.s	.l01a6e
	movea.l	d0,a0
	addq.b	#1,events_disabled(a5)
	bsr.w	event_check_trace
	jmp	(a0)
.l01a6e:
	movea.l	stack_top(a5),sp

;------------------------------------------------------------------------------
; Unhandled error: resets the screen, prints CR LF ESC-l '? ' + the message + ' in ' + the line number,
; waits for a key and ENDs.
;------------------------------------------------------------------------------
error_print_and_end:
	move.l	screen_base(a5),screen0_base(a5)
	moveq	#0,d0
	bsr.w	screen_select
	lea	error_text_prefix(pc),a0
	move.l	a0,d0
	moveq	#8,d1
	bsr.w	rt_print_string
	move.l	err_msg_ptr(a5),d0
	move.w	err_msg_len(a5),d1
	bsr.w	rt_print_string
	lea	error_text_in(pc),a0
	move.l	a0,d0
	moveq	#4,d1
	bsr.w	rt_print_string
	moveq	#0,d0
	move.w	erl(a5),d0
	bsr.w	rt_print_long_newline
	move.w	#$2300,sr
	move.w	keybuf_head(a5),keybuf_tail(a5)
	bsr.w	get_char_channel
	bra.w	rt_end

; CR LF ESC 'l' '? ' (preceded by two zero bytes): start of the error message line.
error_text_prefix:
	dc.w	$0000,$0d0a,$1b6c,$3f20

; ' in ' (between the error message and the line number).
error_text_in:
	dc.w	$2069,$6e20

;------------------------------------------------------------------------------
; Finds the BASIC line number of the code address d0 by binary search in the line table of the program
; (data segment + 2: entries of address.l, line.w). Out: a0 -> the entry (line at (a0)).
; Piece $178 of the library
;------------------------------------------------------------------------------
find_line_number:
	movea.l	prog_data(a5),a0
	addq.l	#2,a0
	movea.l	prog_header(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
	sub.l	prog_text(a5),d0
	bgt.s	.l01ae2
	moveq	#2,d0
.l01ae2:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l01af0
	subq.l	#3,a2
.l01af0:
	cmp.l	(a2),d0
	ble.s	.l01afa
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l01afe
.l01afa:
	movea.l	a2,a1
	subq.l	#6,a1
.l01afe:
	cmpa.l	a0,a1
	bcc.s	.l01ae2
	subq.l	#8,a0
	rts

;------------------------------------------------------------------------------
; Fetches the value of the string variable a1 (descriptor) into a new temporary (FIELD strings read from
; the channel buffer). Out: d0/d1 = the copy.
; jsr $146c(a5): value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address,
; d1 = length
;------------------------------------------------------------------------------
rt_string_var_value:
	move.l	a0,-(sp)
	move.l	a2,-(sp)
	move.w	4(a1),d1
	bsr.w	str_alloc_temp
	movea.l	(a1)+,a2
	tst.b	-$4(a2)
	beq.s	.l01b3e
	move.l	a3,-(sp)
	move.w	(a2)+,d0
	asl.w	#4,d0
	lea	channel_buffers(a5),a3
	movea.l	(a2),a2
	adda.l	0(a3,d0.w),a2
	movea.l	(sp)+,a3
	move.l	a0,d0
	bra.s	.l01b32
.l01b30:
	move.b	(a2)+,(a0)+
.l01b32:
	dbra	d1,.l01b30
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts
.l01b3e:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l01b46
	move.w	(a2)+,(a0)+
.l01b46:
	lsr.w	#1,d1
	bcc.s	.l01b4c
	move.l	(a2)+,(a0)+
.l01b4c:
	lsr.w	#1,d1
	bcc.s	.l01b5a
	bra.s	.l01b56
.l01b52:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01b56:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01b5a:
	dbra	d1,.l01b52
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts

;------------------------------------------------------------------------------
; Sets word +0 (state/type) of the sprite record d5 (records at $110(a5), $18 bytes) to d0.
; jsr $1470(a5): DEF SPRITE: stores the word d0 at +0 of sprite d5's record
;------------------------------------------------------------------------------
rt_def_sprite_word0:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	sprite_table(a5),a0
	move.w	d0,0(a0,d4.w)
	rts

;------------------------------------------------------------------------------
; Sets long +$14 (background save buffer) of the sprite record d5 to d0.
; jsr $1474(a5): DEF SPRITE: stores the long d0 (background save buffer) at +$14 of sprite d5's record
;------------------------------------------------------------------------------
rt_def_sprite_buffer:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	sprite_table(a5),a0
	move.l	d0,$14(a0,d4.w)
	rts

;------------------------------------------------------------------------------
; Sets word +$e of the sprite record d5 to d0.
; jsr $1478(a5): DEF SPRITE: stores the word d0 at +$e of sprite d5's record
;------------------------------------------------------------------------------
rt_def_sprite_word_e:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	sprite_table(a5),a0
	move.w	d0,$e(a0,d4.w)
	rts

;------------------------------------------------------------------------------
; jsr $147c(a5): DEF USR: stores the machine code address d0 for USR in $e2(a5).
; jsr $147c(a5): DEF USR: stores the machine code address d0 for USR
;------------------------------------------------------------------------------
rt_def_usr:
	move.l	d0,usr_address(a5)
	rts

;------------------------------------------------------------------------------
; USING format (statement): d0/d1 = format string (d1 = 0: off); parses it into the buffer $617(a5)
; (sub_0739c) and makes it the default for STR$/PRINT. Format >= 250 chars -> ERROR 15.
; jsr $1480(a5): USING format d0/d1 as a statement: sets the default format for later STR$/PRINT (d1 = 0: off); format
; too long -> ERROR 15
;------------------------------------------------------------------------------
rt_using:
	lea	using_fmt_buf(a5),a0
	move.l	a0,fmt_buf(a5)
	bsr.s	using_parse_format
	move.l	using_state(a5),using_saved_state(a5)
	move.b	defsng_flag(a5),using_saved_flag(a5)
	rts

;------------------------------------------------------------------------------
; PRINT USING format: parses the format d0/d1 into $73f(a5) for the items that follow.
; jsr $1484(a5): PRINT USING format d0/d1: sets the format for the items that follow
;------------------------------------------------------------------------------
rt_print_using:
	lea	$73f(a5),a0
	move.l	a0,fmt_buf(a5)

;------------------------------------------------------------------------------
; Parses the USING format d0/d1 (sub_0739c) into the buffer at $5ea(a5); sets $32a(a5) when a format is
; given. Length >= 250 -> ERROR 15.
;------------------------------------------------------------------------------
using_parse_format:
	clr.w	using_state(a5)
	tst.w	d1
	sne	defsng_flag(a5)
	beq.s	.l01be8
	cmpi.w	#$fa,d1
	bcc.w	err_string_too_long
	movem.l	d6-d7/a3-a4,-(sp)
	bsr.w	using_parse_format_2
	movem.l	(sp)+,d6-d7/a3-a4
.l01be8:
	rts

;------------------------------------------------------------------------------
; End of PRINT USING items: restores the USING state of the USING statement ($617 buffer, $5e2, $32b).
; jsr $1488(a5): end of PRINT USING's items: restores the USING format and flag in force before
;------------------------------------------------------------------------------
rt_print_using_end:
	lea	using_fmt_buf(a5),a0
	move.l	a0,fmt_buf(a5)
	move.l	using_saved_state(a5),using_state(a5)
	move.b	using_saved_flag(a5),defsng_flag(a5)
	rts

;------------------------------------------------------------------------------
; jsr $148c(a5): INPUT of a long: reads the next item (rt_1494), VAL, converts to a long.
; jsr $148c(a5): INPUT of a long: reads the next item (rt_input_item), VAL, converts to long d0
;------------------------------------------------------------------------------
rt_input_long:
	bsr.s	rt_input_item
	bsr.w	rt_val
	bra.w	rt_double_to_long

;------------------------------------------------------------------------------
; jsr $1490(a5): INPUT of a single: reads the next item, VAL, converts to a single.
; jsr $1490(a5): INPUT of a number: reads the next item and converts it with VAL (out double d0/d1/d4)
;------------------------------------------------------------------------------
rt_input_double:
	bsr.s	rt_input_item
	bra.w	rt_val

;------------------------------------------------------------------------------
; Data (6 bytes): the default set of allowed characters/ranges for INPUT items (used as a4/d2).
; Piece $17b of the library (needs mod_14a, mod_17c, mod_1e8, mod_1ff, mod_17d, mod_17e, mod_17f, mod_179)
;------------------------------------------------------------------------------
input_default_charset:
	addq.b	#7,-(a5)
	move.w	d5,(a0)
	moveq	#3,d4

;------------------------------------------------------------------------------
; jsr $1494(a5): INPUT: reads the next comma separated item (prompting with '?' first unless d0/$9c(a5)
; says it was shown). Out: d0/d1 = the item text.
; jsr $1494(a5): INPUT: reads the next comma-separated item (d0 = prompt-shown flag); out d0/d1 = the item text
;------------------------------------------------------------------------------
rt_input_item:
	move.w	d0,prompt_shown(a5)
	movem.l	d6-d7/a3-a4,-(sp)
	lea	input_default_charset(pc),a4
	moveq	#6,d2
	clr.w	d3
	clr.w	d4
	move.w	#$ff,d5
	clr.w	d6
	bsr.w	input_next_item
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; End of an INPUT: clears the LINE INPUT flag, the item position and the input channel.
; jsr $1498(a5): end of an INPUT: clears the LINE INPUT flag, the input line position and the input channel
;------------------------------------------------------------------------------
rt_input_end:
	sf	line_input_flag(a5)
	clr.w	input_pos(a5)
	clr.w	input_channel(a5)
	rts

;------------------------------------------------------------------------------
; INPUT USING: edits the string variable a2 with the line editor (sub_01e5a): d0/d1 = allowed characters
; (0: default), d2 = max length, d3/d4 = cursor/start values; stores the result in the variable.
; jsr $149c(a5): INPUT USING: edits the string variable a2 with mask d0/d1, max length d2, cursor/start d3/d4; out d0 =
; exit code, d4 = cursor
;------------------------------------------------------------------------------
rt_input_using:
	move.l	a3,-(sp)
	movem.l	d6-d7/a2/a4,-(sp)
	move.w	d3,d6
	move.w	d2,d5
	move.w	d4,d3
	movea.l	d0,a4
	move.w	d1,d2
	bne.s	.l01c5e
	lea	input_default_charset(pc),a4
	moveq	#6,d2
.l01c5e:
	movea.l	(a2)+,a0
	move.w	(a2),d4
	cmp.w	d4,d5
	bcc.s	.l01c68
	move.w	d5,d4
.l01c68:
	cmp.w	d3,d4
	bcc.s	.l01c6e
	move.w	d4,d3
.l01c6e:
	move.w	d4,d0
	lea	input_line(a5),a3
	bra.s	.l01c78
.l01c76:
	move.b	(a0)+,(a3)+
.l01c78:
	dbra	d0,.l01c76
	bsr.w	line_editor
	movem.l	(sp)+,d6-d7/a2/a4
	move.l	d0,-(sp)
	move.w	d3,-(sp)
	move.l	a3,d0
	move.w	d4,d1
	bsr.w	rt_string_assign
	moveq	#0,d4
	move.w	(sp)+,d4
	move.l	(sp)+,d0
	movea.l	(sp)+,a3
	bra.s	rt_input_end

;------------------------------------------------------------------------------
; LINE INPUT: sets $334(a5) so the next INPUT reads the whole line.
; jsr $14a0(a5): LINE INPUT: sets the flag so the next INPUT reads the whole line
;------------------------------------------------------------------------------
rt_line_input:
	st	line_input_flag(a5)
	clr.w	input_pos(a5)
	rts

;------------------------------------------------------------------------------
; Reads a line (to CR) from the current input channel into the string area, moves it to the
; temporaries ($68(a5)) and $4de(a5); skips a LF after the CR on a file. Line >= 32K -> ERROR 15, no
; space -> ERROR 7. Out: a3 = line, d4 = length.
;------------------------------------------------------------------------------
read_line_channel:
	movea.l	str_heap_ptr(a5),a3
	movea.l	a3,a4
	move.l	strtemp_free(a5),d4
.l01cae:
	bsr.w	get_char_channel
	cmpa.l	d4,a4
	bcc.s	.l01cc0
	cmpi.b	#$d,d0
	beq.s	.l01d00
	move.b	d0,(a4)+
	bra.s	.l01cae
.l01cc0:
	bsr.w	str_garbage_collect
	movea.l	str_heap_ptr(a5),a2
	suba.l	a3,a4
	move.l	a4,d5
	move.l	a4,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	a4,d0
	lsr.w	#1,d0
	bra.s	.l01ce0
.l01cde:
	move.w	(a3)+,(a2)+
.l01ce0:
	dbra	d0,.l01cde
	movea.l	str_heap_ptr(a5),a3
	lea	0(a3,d5.l),a4
.l01cec:
	cmpa.l	d4,a4
	bcc.w	err_out_of_memory
	cmpi.b	#$d,d0
	beq.s	.l01d00
	move.b	d0,(a4)+
	bsr.w	get_char_channel
	bra.s	.l01cec
.l01d00:
	clr.b	(a4)+
	move.l	a4,d1
	sub.l	a3,d1
	move.l	d1,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	d1,d2
	btst	#$0,d2
	beq.s	.l01d1e
	addq.w	#1,d2
	addq.l	#1,a4
.l01d1e:
	movea.l	d4,a3
	subq.w	#1,d1
	lsr.w	#1,d2
	bra.s	.l01d28
.l01d26:
	move.w	-(a4),-(a3)
.l01d28:
	dbra	d2,.l01d26
	move.l	a3,strtemp_free(a5)
	move.l	a3,input_line(a5)
	move.l	a3,-(sp)
	move.w	d1,-(sp)
	move.w	input_channel(a5),d0
	subq.w	#1,d0
	bmi.s	.l01d5e
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.b	#$49,3(a3)
	bne.s	.l01d5e
	bsr.w	file_read_byte
	cmpi.b	#$a,d0
	bne.s	.l01d5e
	bsr.w	get_char_channel
.l01d5e:
	move.w	(sp)+,d4
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Returns the whole line (d0 = a3, d1 = d4).
;------------------------------------------------------------------------------
input_return_line:
	move.l	a3,d0
	move.w	d4,d1
	rts

;------------------------------------------------------------------------------
; INPUT from a file/device channel: reads a new line when needed, then returns the whole line (LINE
; INPUT) or splits off the next item.
;------------------------------------------------------------------------------
input_from_channel:
	tst.w	input_pos(a5)
	bne.s	.l01d7a
	move.l	strtemp_base(a5),strtemp_free(a5)
	bsr.w	read_line_channel
.l01d7a:
	tst.b	line_input_flag(a5)
	bne.s	input_return_line
	movea.l	input_line(a5),a3
	bra.s	input_split_item

;------------------------------------------------------------------------------
; Returns the whole line, length limited to 255.
;------------------------------------------------------------------------------
input_return_line_byte:
	move.l	a3,d0
	move.w	d4,d1
	andi.w	#$ff,d1
	rts

;------------------------------------------------------------------------------
; Returns the next INPUT item: from the keyboard edits a line (prompt '?' via sub_09702/mod_17a, line
; editor sub_01e5a, CR LF), else reads from the channel; LINE INPUT returns it all.
;------------------------------------------------------------------------------
input_next_item:
	tst.w	input_channel(a5)
	bne.s	input_from_channel
	tst.b	line_input_flag(a5)
	bne.s	.l01db6
	tst.w	input_pos(a5)
	bne.s	.l01dc2
	tst.w	prompt_shown(a5)
	bne.s	.l01db6
	moveq	#63,d0
	bsr.w	output_char
	bsr.w	print_space
	st	prompt_shown(a5)
.l01db6:
	bsr.w	line_editor
	bsr.w	print_newline
	clr.b	0(a3,d4.w)
.l01dc2:
	tst.b	line_input_flag(a5)
	bne.s	input_return_line_byte
	lea	input_line(a5),a3

;------------------------------------------------------------------------------
; Splits the next item off the input line at $302(a5): a quoted string up to '"' or text up to ','.
; Out: d0/d1 = item; $302(a5) = next position (0 at the end).
;------------------------------------------------------------------------------
input_split_item:
	moveq	#0,d3
	move.w	input_pos(a5),d3
	adda.l	d3,a3
	movea.l	a3,a4
	moveq	#34,d1
	cmp.b	(a4)+,d1
	beq.s	.l01e02
	subq.l	#1,a4
	moveq	#44,d1
.l01de0:
	move.b	(a4)+,d0
	beq.s	.l01de8
	cmp.b	d1,d0
	bne.s	.l01de0
.l01de8:
	subq.l	#1,a4
	move.l	a3,d0
	move.w	a4,d1
	sub.w	a3,d1
	add.w	d1,d3
.l01df2:
	addq.w	#1,d3
	move.w	d3,input_pos(a5)
	tst.b	(a4)
	bne.s	.l01e00
	clr.w	input_pos(a5)
.l01e00:
	rts
.l01e02:
	move.b	(a4)+,d0
	beq.s	.l01e0a
	cmp.b	d1,d0
	bne.s	.l01e02
.l01e0a:
	subq.l	#1,a4
	move.l	a3,d0
	addq.l	#1,d0
	move.w	a4,d1
	sub.w	d0,d1
	moveq	#44,d2
.l01e16:
	move.b	(a4)+,d4
	beq.s	.l01e1e
	cmp.b	d2,d4
	bne.s	.l01e16
.l01e1e:
	subq.l	#1,a4
	move.w	a4,d2
	sub.w	a3,d2
	add.w	d2,d3
	bra.s	.l01df2

;------------------------------------------------------------------------------
; Line editor: waits for a key (polling, running events); returns -3 to the editor when the flag
; dat_07926 was set (window/menu event).
;------------------------------------------------------------------------------
editor_wait_key:
	subq.b	#1,events_disabled(a5)
	bsr.w	poll_keyboard
	move.w	sr,-(sp)
	addq.b	#1,events_disabled(a5)
	bmi.s	.l01e3c
	bsr.w	event_check_trace
.l01e3c:
	move.w	(sp)+,sr
	bne.w	get_char_channel
	move.b	async_break_flag(pc),d0
	beq.s	editor_wait_key
	lea	async_break_flag(pc),a0
	clr.b	(a0)
	addq.l	#4,sp
	moveq	#-3,d0
	bra.w	line_editor_exit

;------------------------------------------------------------------------------
; Line editor for INPUT / INPUT USING in the buffer $4de(a5) (a3): a4/2(sp) = the format of allowed
; characters (X, S, C, M, A, U, L, %, 0, +, -, ^, <, > ...), d3 = cursor, d4 = length, d5 = max length,
; d6 = fill char. Handles dead keys (accents), Backspace, Delete, Insert (SHIFT: insert mode $136c),
; cursor left/right. Out: d0 = 0 (Return), -1 (full), -2 (left at the start), -3 (event), or the exit key.
;------------------------------------------------------------------------------
line_editor:
	move.w	d2,-(sp)
	lea	input_line(a5),a3
	moveq	#-1,d0
	moveq	#0,d7
	bsr.w	line_editor_check_exit_key
	move.w	d3,-(sp)
	clr.w	d3
	bsr.w	line_editor_redraw
	move.w	(sp)+,d3
	move.w	d3,d7
	bra.s	.l01e78
.l01e72:
	moveq	#67,d0
	bsr.w	print_esc_sequence
.l01e78:
	dbra	d7,.l01e72

;------------------------------------------------------------------------------
; Line editor main loop: reads a key, applies dead-key accents and the character format checks.
;------------------------------------------------------------------------------
line_editor_loop:
	cmp.w	d3,d5
	bne.s	.l01e8a
	tst.l	d7
	bpl.s	.l01e8a
	moveq	#-1,d0                          ; length reached and no exit allowed: -1
	bra.w	line_editor_exit
.l01e8a:
	bsr.s	editor_wait_key
	move.b	dead_key(a5),d1
	bne.s	.l01e98
	sf	dead_key_shown(a5)
	bra.s	.l01eee
.l01e98:
	sf	dead_key(a5)
	lea	accent_acute_table(pc),a1       ; dead key accents: tables per accent
	cmpi.b	#$ba,d1
	beq.s	.l01ece
	lea	accent_grave_table(pc),a1
	cmpi.b	#$60,d1
	beq.s	.l01ece
	lea	accent_circumflex_table(pc),a1
	cmpi.b	#$5e,d1
	beq.s	.l01ece
	lea	accent_umlaut_table(pc),a1
	cmpi.b	#$b9,d1
	beq.s	.l01ece
	lea	accent_tilde_table(pc),a1
	cmpi.b	#$7e,d1
	bne.s	.l01eee
.l01ece:
	cmpi.b	#$20,d0
	bne.s	.l01eda
	moveq	#-1,d0
	move.b	d1,d0
	bra.s	.l01eee
.l01eda:
	move.w	(a1)+,d1
.l01edc:
	move.w	(a1)+,d7
	cmp.b	d0,d7
	dbeq	d1,.l01edc
	bne.s	.l01eee
	move.b	-$2(a1),d0
	bset	#$1e,d0
.l01eee:
	cmpi.b	#$d,d0                          ; Return ends the input
	beq.w	line_editor_return
	bsr.w	line_editor_check_exit_key
	cmpi.b	#$1,d0
	bne.s	.l01f06
	bsr.w	editor_wait_key
	bra.s	.l01f16
.l01f06:
	cmpi.b	#$20,d0                         ; control key: scancode handling
	bcs.w	line_editor_ctrl_key
	cmpi.b	#$7f,d0
	beq.w	line_editor_ctrl_key
.l01f16:
	andi.w	#$ff,d0
	cmp.w	d3,d5
	beq.w	line_editor_loop
	movea.l	a4,a0
	moveq	#0,d1
	move.w	(sp),d2
	bra.s	.l01f30
.l01f28:
	subq.w	#1,d2
	bmi.w	err_syntax
.l01f2e:
	addq.l	#1,a0
.l01f30:
	subq.w	#1,d2
	bmi.w	.l020dc
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l01f30
	cmpi.b	#$5e,d7
	bne.s	.l01f4e
	cmpi.b	#$20,d0
	bcc.s	.l01f30
	moveq	#-1,d1
	bra.s	.l01f30
.l01f4e:
	cmpi.b	#$3c,d7
	beq.s	.l01f30
	cmpi.b	#$3e,d7
	beq.s	.l01f30
	cmpi.b	#$2b,d7
	beq.w	.l020cc
	cmpi.b	#$2d,d7
	beq.w	.l020be
	cmpi.b	#$b6,d7
	beq.s	.l01f7a
	cmpi.b	#$61,d7
	bcs.s	.l01f7a
	andi.w	#$df,d7
.l01f7a:
	cmpi.b	#$58,d7
	beq.s	.l01f28
	cmpi.b	#$53,d7
	beq.s	.l01f28
	cmpi.b	#$4d,d7
	beq.s	.l01f30
	cmpi.b	#$43,d7
	bne.s	.l01fa0
	subq.w	#2,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01f2e
	move.b	(a0)+,d0
	bra.s	.l01f30
.l01fa0:
	cmpi.b	#$20,d0
	bcs.w	.l0208a
	cmpi.b	#$30,d0
	bcs.s	.l01ff8
	cmpi.b	#$3a,d0
	bcs.s	.l0202e
	cmpi.b	#$41,d0
	bcs.s	.l01ff8
	cmpi.b	#$5b,d0
	bcs.w	.l02058
	cmpi.b	#$61,d0
	bcs.s	.l01ff8
	cmpi.b	#$7b,d0
	bcs.w	.l02058
	lea	upper_table(pc),a1
	suba.w	#$80,a1
	adda.w	d0,a1
	cmpi.b	#$9e,d0
	beq.s	.l02040
	cmpi.b	#$e1,d0
	beq.s	.l02040
	tst.b	d0
	bpl.s	.l01ff8
	move.w	d0,-(sp)
	move.b	(a1),d0
	cmp.b	$b0(a1),d0
	movem.w	(sp)+,d0
	bne.s	.l02040
.l01ff8:
	cmpi.b	#$ba,d0
	beq.s	.l02024
	cmpi.b	#$60,d0
	beq.s	.l02024
	cmpi.b	#$b9,d0
	beq.s	.l02024
	cmpi.b	#$7e,d0
	beq.s	.l02024
	btst	#$1e,d0
	bne.s	.l0201e
	cmpi.w	#$3,date_mode(a5)
	bne.s	.l02034
.l0201e:
	cmpi.b	#$5e,d0
	bne.s	.l02034
.l02024:
	tst.l	d0
	bmi.s	.l02052
	move.b	d0,dead_key(a5)
	bra.s	.l02052
.l0202e:
	cmpi.b	#$30,d7
	bra.s	.l02038
.l02034:
	cmpi.b	#$25,d7
.l02038:
	bne.s	.l0208a
.l0203a:
	moveq	#-1,d1
	bra.w	.l01f30
.l02040:
	cmpi.b	#$55,d7
	bne.s	.l02048
	move.b	(a1),d0
.l02048:
	cmpi.b	#$4c,d7
	bne.s	.l02052
	move.b	$b0(a1),d0
.l02052:
	cmpi.b	#$25,d7
	bra.s	.l02070
.l02058:
	cmpi.b	#$55,d7
	bne.s	.l02062
	andi.b	#$df,d0
.l02062:
	cmpi.b	#$4c,d7
	bne.s	.l0206c
	ori.b	#$20,d0
.l0206c:
	cmpi.b	#$41,d7
.l02070:
	beq.s	.l0203a
	cmpi.b	#$b6,d7
	beq.s	.l0203a
	cmpi.b	#$85,d7
	beq.s	.l0203a
	tst.w	date_mode(a5)
	beq.s	.l0208a
	cmpi.b	#$41,d7
	beq.s	.l0203a
.l0208a:
	cmpi.b	#$25,d7
	beq.s	.l020d8
	cmpi.b	#$30,d7
	beq.s	.l020d8
	cmpi.b	#$41,d7
	beq.s	.l020d8
	cmpi.b	#$85,d7
	beq.s	.l020d8
	cmpi.b	#$b6,d7
	beq.s	.l020d8
	cmpi.b	#$4c,d7
	beq.s	.l020d8
	cmpi.b	#$55,d7
	beq.s	.l020d8
	cmpi.b	#$4d,d7
	beq.s	.l020d8
	bra.w	err_syntax
.l020be:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l020d8
	moveq	#0,d1
	bra.s	.l020d8
.l020cc:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l020d8
	moveq	#-1,d1
.l020d8:
	bra.w	.l01f30
.l020dc:
	tst.w	d1
	beq.w	line_editor_loop
	tst.b	dead_key_shown(a5)
	bne.s	.l02116
	tst.b	insert_mode(a5)
	beq.s	.l0211c
	cmp.w	d3,d4
	beq.s	.l0211c
	move.w	d0,-(sp)
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l02106
	addq.w	#1,d4
.l02106:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l02106
	bsr.w	line_editor_redraw
	move.w	(sp)+,d0
.l02116:
	move.b	dead_key(a5),dead_key_shown(a5)
.l0211c:
	move.b	d0,0(a3,d3.w)

;------------------------------------------------------------------------------
; Line editor: marks the window column state and echoes the stored character.
;------------------------------------------------------------------------------
line_editor_store_char:
	movea.l	cur_window(a5),a0
	move.b	#$1,$f(a0)

;------------------------------------------------------------------------------
; Line editor: prints the character; after a dead key steps back (ESC D); advances the cursor/length.
;------------------------------------------------------------------------------
line_editor_echo:
	bsr.w	output_char
	tst.b	dead_key(a5)
	beq.s	.l02142
	moveq	#68,d0                          ; ESC D: cursor left (after a dead key)
	bsr.w	print_esc_sequence
	st	dead_key_shown(a5)
	bra.w	line_editor_loop
.l02142:
	addq.w	#1,d3
	cmp.w	d3,d4
	bcc.w	line_editor_loop
	addq.w	#1,d4
	bra.s	line_editor_next

;------------------------------------------------------------------------------
; Line editor: control keys by scancode: Backspace ($0e) deletes left of the cursor.
;------------------------------------------------------------------------------
line_editor_ctrl_key:
	swap	d0
	cmpi.b	#$e,d0
	bne.s	line_editor_delete
	tst.w	d3
	beq.s	line_editor_next
	cmp.w	d3,d4
	beq.s	line_editor_back_delete
	tst.b	insert_mode(a5)
	bne.s	line_editor_back_delete
	subq.w	#1,d3
	moveq	#68,d0                          ; ESC D
	bsr.w	print_esc_sequence
	moveq	#32,d0
	bsr.w	output_char
	moveq	#68,d0
	bsr.w	print_esc_sequence
	move.b	#$20,0(a3,d3.w)

;------------------------------------------------------------------------------
; Back to the line editor loop.
;------------------------------------------------------------------------------
line_editor_next:
	bra.w	line_editor_loop

;------------------------------------------------------------------------------
; Line editor: Delete ($53) removes the character under the cursor.
;------------------------------------------------------------------------------
line_editor_delete:
	cmpi.b	#$53,d0
	bne.s	line_editor_cursor_keys
	tst.w	d3
	beq.s	line_editor_remove_char
	tst.b	insert_mode(a5)
	bne.s	line_editor_remove_char

;------------------------------------------------------------------------------
; Line editor: moves the cursor left (ESC D) then deletes.
;------------------------------------------------------------------------------
line_editor_back_delete:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc_sequence

;------------------------------------------------------------------------------
; Line editor: removes the character at the cursor and redraws the rest of the line.
;------------------------------------------------------------------------------
line_editor_remove_char:
	move.w	d4,d7
	sub.w	d3,d7
	beq.s	line_editor_next
	subq.w	#1,d4
	lea	0(a3,d3.w),a2
.l021a6:
	move.b	1(a2),(a2)+
	dbra	d7,.l021a6
	bsr.s	line_editor_redraw
	bra.s	line_editor_next

;------------------------------------------------------------------------------
; Line editor: Insert ($52; SHIFT toggles insert mode) inserts a space, right ($4d) and left ($4b) move
; the cursor (left at position 0 exits with -2 when the format allows).
;------------------------------------------------------------------------------
line_editor_cursor_keys:
	cmpi.b	#$52,d0
	bne.s	.l021ea
	btst	#$a,d0
	beq.s	.l021c6
	not.b	insert_mode(a5)                       ; SHIFT Insert: toggle insert mode
	bra.w	line_editor_loop
.l021c6:
	cmp.w	d3,d4
	beq.s	line_editor_next
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l021dc
	addq.w	#1,d4
.l021dc:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l021dc
	bsr.s	line_editor_redraw
	bra.s	line_editor_next
.l021ea:
	cmpi.b	#$4d,d0
	bne.s	.l02200
	cmp.w	d3,d4
	beq.s	line_editor_next
	addq.w	#1,d3
	moveq	#67,d0                          ; ESC C: cursor right
	bsr.w	print_esc_sequence
	bra.w	line_editor_loop
.l02200:
	cmpi.b	#$4b,d0
	bne.s	.l02222
	tst.w	d3
	bne.s	.l02216
	btst	#$1e,d7
	beq.w	line_editor_loop
	moveq	#-2,d0
	bra.s	line_editor_exit
.l02216:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc_sequence
	bra.w	line_editor_loop
.l02222:
	bra.w	line_editor_loop

;------------------------------------------------------------------------------
; Line editor: redraws the line from the cursor to the end (raw characters via ESC-less output), pads
; with the fill char d6 or a space and moves the cursor back (ESC D).
;------------------------------------------------------------------------------
line_editor_redraw:
	lea	0(a3,d3.w),a2
	move.w	d4,d7
	sub.w	d3,d7
	bra.s	.l0223c
.l02230:
	moveq	#1,d0
	bsr.w	output_char
	move.b	(a2)+,d0
	bsr.w	output_char
.l0223c:
	dbra	d7,.l02230
	move.b	d6,d0
	bne.s	.l0225a
	moveq	#32,d0
	bsr.w	output_char
	move.w	d4,d7
	sub.w	d3,d7
.l0224e:
	moveq	#68,d0
	bsr.w	print_esc_sequence
.l02254:
	dbra	d7,.l0224e
	rts
.l0225a:
	move.w	d5,d7
	sub.w	d4,d7
	bra.s	.l02264
.l02260:
	bsr.w	output_char
.l02264:
	dbra	d7,.l02260
	move.w	d5,d7
	sub.w	d3,d7
	bra.s	.l02254

;------------------------------------------------------------------------------
; Line editor exit with d0 = 0 (Return).
;------------------------------------------------------------------------------
line_editor_return:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Line editor exit (d0 = code): redraws with spaces when a fill char was used.
;------------------------------------------------------------------------------
line_editor_exit:
	addq.l	#2,sp
	tst.b	d6
	beq.s	.l0227e
	moveq	#32,d6
	move.l	d0,-(sp)
	bsr.s	line_editor_redraw
	move.l	(sp)+,d0
.l0227e:
	rts

;------------------------------------------------------------------------------
; Checks the key d0 against the exit keys of the format (X<char> for an ASCII code, S<char> for a
; scancode, '<' / '>' flags); a match leaves the editor with that key. Bad format -> ERROR 2.
;------------------------------------------------------------------------------
line_editor_check_exit_key:
	movea.l	a4,a0
	move.w	4(sp),d2
	bra.s	.l02294
.l02288:
	subq.w	#1,d2
	addq.l	#1,a0
.l0228c:
	subq.w	#1,d2
	bmi.w	err_syntax
	addq.l	#1,a0
.l02294:
	subq.w	#1,d2
	bpl.s	.l0229a
	rts
.l0229a:
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l02294
	cmpi.b	#$5e,d7
	beq.s	.l02294
	cmpi.b	#$61,d7
	bcs.s	.l022b2
	subi.b	#$20,d7
.l022b2:
	cmpi.b	#$43,d7
	beq.s	.l02288
	cmpi.b	#$2b,d7
	beq.s	.l0228c
	cmpi.b	#$2d,d7
	beq.s	.l0228c
	cmpi.b	#$3e,d7
	bne.s	.l022ce
	bset	#$1f,d7
.l022ce:
	cmpi.b	#$3c,d7
	bne.s	.l022d8
	bset	#$1e,d7
.l022d8:
	move.l	d0,d1
	cmpi.b	#$58,d7
	beq.s	.l022e8
	swap	d1
	cmpi.b	#$53,d7
	bne.s	.l02294
.l022e8:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d1
	bne.s	.l02294
	addq.l	#4,sp
	bra.w	line_editor_exit

;------------------------------------------------------------------------------
; Reads the next byte of the buffered input file a3 (channel record: handle, buffer at 8, size at $c,
; position at $e); refills the buffer with Fread, putting CHR$(26) after the end of file.
; Out: d0 = byte, d1 = position. Fread error -> mod_182.
; Piece $14e of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
file_read_byte:
	moveq	#0,d1
	move.w	$e(a3),d1
	movea.l	8(a3),a4
	cmp.w	$c(a3),d1
	bne.s	.l02330
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$3f,-(sp)                      ; Fread
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
	cmp.w	$c(a3),d0
	beq.s	.l0232a
	move.b	#$1a,0(a4,d0.w)                 ; end of file marker CHR$(26)
.l0232a:
	clr.w	$e(a3)
	clr.w	d1
.l02330:
	moveq	#0,d0
	move.b	0(a4,d1.w),d0
	rts

;------------------------------------------------------------------------------
; jsr $14a4(a5): INPUT of a single (rt_1490) followed by another rt_double_to_single rounding with d4.
; jsr $14a4(a5): INPUT of a single: reads a number (rt_input_double) and converts it to single d0/d1
;------------------------------------------------------------------------------
rt_input_single:
	bsr.w	rt_input_double
	bra.w	rt_double_to_single

;------------------------------------------------------------------------------
; CLOSE #n: d0 = channel (0: closes all channels 1-16).
; jsr $14a8(a5): CLOSE channel d0 (0: all channels 1-16)
;------------------------------------------------------------------------------
rt_close:
	subq.w	#1,d0
	bcc.s	close_channel
	moveq	#15,d0
.l02346:
	move.w	d0,-(sp)
	bsr.s	close_channel
	move.w	(sp)+,d0
	subq.w	#1,d0
	bne.s	.l02346

;------------------------------------------------------------------------------
; Closes channel d0+1 (0-15): clears CMD if it used it; flushes the buffer of an 'O' file (with a
; CHR$(26) end marker) by Fwrite, Fcloses the handle, frees the buffer (moving the other FIELD buffers
; and removing FIELD strings that point into it). 'K' channels decrement $33c(a5). GEMDOS error -> mod_182.
;------------------------------------------------------------------------------
close_channel:
	move.l	a3,-(sp)
	andi.w	#$f,d0
	move.w	d0,d3
	addq.w	#1,d3
	cmp.w	cmd_channel(a5),d3
	bne.s	.l02364
	clr.w	cmd_channel(a5)
.l02364:
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	move.w	(a3),d4
	beq.s	.l023d2
	move.b	3(a3),d0
	cmpi.b	#$4b,d0
	bne.s	.l0237e
	subq.b	#1,ikbd_peek_flag(a5)                     ; 'K' channel: one keyboard peek user less
.l0237e:
	cmpi.b	#$4f,d0                         ; 'O' file: write the buffer
	bne.s	.l023ac
	movea.l	8(a3),a0
	moveq	#0,d2
	move.w	$e(a3),d2
	move.b	#$1a,0(a0,d2.w)
	addq.w	#1,d2
	move.l	a0,-(sp)
	move.l	d2,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)                      ; Fwrite
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
.l023ac:
	subq.w	#3,d4
	bcs.s	.l023c2
	move.w	(a3),-(sp)
	move.w	#$3e,-(sp)                      ; Fclose
	clr.l	(a3)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
.l023c2:
	clr.l	(a3)
	moveq	#0,d4
	move.w	$c(a3),d4
	addq.w	#1,d4
	andi.w	#$fffe,d4
	bne.s	.l023d6
.l023d2:
	movea.l	(sp)+,a3
	rts
.l023d6:
	movea.l	8(a3),a4
	lea	channel_buffers(a5),a1
	moveq	#15,d0
.l023e0:
	cmpa.l	(a1),a4
	bcc.s	.l023e6
	sub.l	d4,(a1)
.l023e6:
	adda.w	#$10,a1
	dbra	d0,.l023e0
	adda.l	d4,a4
	neg.l	d4
	bsr.w	str_heap_shift
	movea.l	heap_ptr4(a5),a0
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l02418
.l02402:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bpl.s	.l02416
	movea.l	d3,a1
	cmpa.l	(a1),a0
	bne.s	.l02416
	cmp.w	(a0),d2
	bne.s	.l02416
	move.l	a5,(a1)+
	clr.w	(a1)
.l02416:
	adda.l	d0,a0
.l02418:
	cmpa.l	d1,a0
	bcs.s	.l02402
	bra.s	.l023d2

;------------------------------------------------------------------------------
; CHAIN: d0/d1 = file name, d2 = line (0 = start). Opens the file, saves the COMMON variables (list at
; $34c(a5)) at the top of the string area, CLEAR, frees memory, loads the new program (header $1c bytes,
; Fseek, text+data) over the old one, relocates it, reopens the workstation/memory, CLEAR (keeping the
; common strings) and jumps to it. Errors: GEMDOS -> mod_182, short file -> ERROR 62.
; jsr $14ac(a5): CHAIN file d0/d1 (d2 = line, 0 = start): keeps COMMON variables, CLEARs, loads and relocates the new
; program and starts it
;------------------------------------------------------------------------------
rt_chain:
	move.w	d2,prompt_shown(a5)
	bsr.w	str_garbage_collect
	lea	input_line(a5),a1
	bsr.w	make_prg_name
	bsr.w	open_file_read
	move.w	d0,load_handle(a5)
	movea.l	heap_top(a5),a0
	movea.l	stack_top(a5),a1
	subq.l	#4,a1
	move.l	common_list_size(a5),d5
	suba.l	d5,a1
	divu.w	#$6,d5
	bra.s	.l02498
.l0244c:
	move.w	(a1)+,d2
	movea.l	(a1)+,a2
	move.l	a0,-(sp)
	tst.b	d2
	bmi.s	.l0247a
	move.l	#$6000a,d0
	subq.b	#2,d2
	bcs.s	.l02468
	move.l	#$20004,d0
	subq.b	#2,d2
.l02468:
	addq.b	#1,d2
	bmi.s	.l0246e
	swap	d0
.l0246e:
	adda.w	d0,a2
	bra.s	.l02474
.l02472:
	move.b	-(a2),-(a0)
.l02474:
	dbra	d0,.l02472
	bra.s	.l02496
.l0247a:
	move.w	4(a2),d1
	movea.l	(a2),a2
	move.w	d1,d0
	addq.b	#1,d0
	andi.w	#$fffe,d0
	adda.w	d0,a2
	lsr.w	#1,d0
	bra.s	.l02490
.l0248e:
	move.w	-(a2),-(a0)
.l02490:
	dbra	d0,.l0248e
	move.w	d1,-(a0)
.l02496:
	move.l	(sp)+,-(a0)
.l02498:
	dbra	d5,.l0244c
	move.l	heap_top(a5),d0
	sub.l	a0,d0
	move.l	d0,strtemp_size(a5)
	st	keep_strtemp_size(a5)
	bsr.w	rt_clear
	bsr.w	free_runtime_memory

;------------------------------------------------------------------------------
; CHAIN part: closes the workstation, frees the variable block, reads the program header and code
; (Fread/Fseek on $2e0(a5)), closes the file, re-Mallocs and relocates the program.
;------------------------------------------------------------------------------
chain_load_program:
	bsr.w	vdi_close_virtual_workstation
	bsr.w	free_variables_shrink
	pea	input_line(a5)
	pea	$1c.w
	move.w	load_handle(a5),-(sp)
	move.w	#$3f,-(sp)                      ; Fread the $1c-byte header
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	err_input_past_end
	move.w	#$1,(sp)
	move.w	load_handle(a5),-(sp)
	move.l	chain_hdr(a5),-(sp)
	move.w	#$42,-(sp)                      ; Fseek
	bsr.w	rt_gemdos
	bmi.w	err_input_past_end
	move.l	prog_header(a5),(sp)
	move.l	$4e4(a5),-(sp)
	move.w	load_handle(a5),-(sp)
	move.w	#$3f,-(sp)                      ; Fread text + data
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	err_input_past_end
	bsr.w	close_load_file
	bsr.w	alloc_program_block
	bsr.w	relocate_program

;------------------------------------------------------------------------------
; CHAIN part: reopens the workstation, allocates memory, CLEAR, then jumps to the start or to the line
; $9c(a5) (rt_goto).
;------------------------------------------------------------------------------
chain_start_program:
	bsr.w	vdi_open_virtual_workstation
	bsr.w	init_alloc_memory
	bsr.w	rt_clear
	sf	keep_strtemp_size(a5)
	moveq	#0,d0
	move.w	prompt_shown(a5),d0
	bne.s	.l0253c
	movea.l	prog_text(a5),a0
	jmp	(a0)
.l0253c:
	bsr.s	rt_goto_line
	jmp	(a0)

;------------------------------------------------------------------------------
; GOTO line d0: binary search of the line table (data segment + 2: line.w, offset.l entries).
; Out: a0 = code address. Line not found -> ERROR 8 (mod_184).
; jsr $14b0(a5): line number d0 to code address a0 (binary search of the line table), for GOTO/GOSUB/RESTORE to a
; computed line; not found -> ERROR 8
;------------------------------------------------------------------------------
rt_goto_line:
	movea.l	prog_data(a5),a0
	movea.l	prog_header(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
.l0254e:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l0255c
	subq.l	#3,a2
.l0255c:
	cmp.w	(a2),d0
	bcs.s	.l02566
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l0256a
.l02566:
	movea.l	a2,a1
	subq.l	#6,a1
.l0256a:
	cmpa.l	a0,a1
	bcc.s	.l0254e
	subq.l	#6,a0
	cmp.w	(a0)+,d0
	bne.s	err_undefined_statement
	movea.l	(a0),a0
	adda.l	prog_text(a5),a0
	rts

;------------------------------------------------------------------------------
; Finds the label named by the string d0/d1 (first 8 characters) in the program's label table (after
; text+data). Out: a0 = code address. Not found -> ERROR 8.
; jsr $14b4(a5): the label named by the string d0/d1 (first 8 chars) to code address a0, for RESTORE/GOTO/GOSUB to it;
; not found -> ERROR 8
;------------------------------------------------------------------------------
rt_find_label:
	movea.l	d0,a0
	movea.l	a5,a1
	clr.l	(a5)
	clr.l	4(a5)
	subq.w	#8,d1
	bcs.s	.l0258c
	moveq	#0,d1
.l0258c:
	addq.w	#8,d1
	bra.s	.l02592
.l02590:
	move.b	(a0)+,(a1)+
.l02592:
	dbra	d1,.l02590
	movem.l	(a5),d0-d1
	movea.l	prog_header(a5),a2
	movea.l	(a2)+,a0
	adda.l	(a2)+,a0
	adda.l	prog_text(a5),a0
	movea.l	a0,a1
	adda.l	(a2)+,a1
	bra.s	.l025b6
.l025ac:
	cmp.l	(a0)+,d0
	bne.s	.l025b4
	cmp.l	(a0),d1
	beq.s	label_found
.l025b4:
	addq.l	#8,a0
.l025b6:
	cmpa.l	a1,a0
	bcs.s	.l025ac

;------------------------------------------------------------------------------
; Raises ERROR 8 (Undefined statement).
; Piece $184 of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
err_undefined_statement:
	moveq	#8,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Label found: a0 = its code address.
;------------------------------------------------------------------------------
label_found:
	movea.l	4(a0),a0
	adda.l	prog_text(a5),a0
	rts

;------------------------------------------------------------------------------
; KEY n,s$: sets function key string n (d2 = 1..32) to d0/d1 (at most 32 characters, NUL-terminated
; when shorter) in $10ec(a5).
; jsr $14b8(a5): KEY n,s$: sets function key d2 to the string d0/d1 (at most 32 characters)
;------------------------------------------------------------------------------
rt_key:
	subq.w	#1,d2
	moveq	#32,d3
	cmp.w	d3,d2
	bcc.s	.l025ee
	cmp.w	d3,d1
	scc	d4
	bcs.s	.l025da
	move.w	d3,d1
.l025da:
	movea.l	d0,a0
	asl.w	#5,d2
	lea	fkey_strings(a5),a1
	adda.w	d2,a1
	bra.s	.l025e8
.l025e6:
	move.b	(a0)+,(a1)+
.l025e8:
	dbra	d1,.l025e6
	and.b	d4,(a1)
.l025ee:
	rts

;------------------------------------------------------------------------------
; DEG/RAD: d0 = 0 sets $343(a5) (radians), else degrees.
; jsr $14bc(a5): DEG (d0 = 1) or RAD (d0 = 0): sets the angle mode flag
;------------------------------------------------------------------------------
rt_deg_rad:
	tst.w	d0
	seq	rad_mode(a5)
	rts

;------------------------------------------------------------------------------
; String comparison: d2/d3 (left) against d0/d1 (right): flags as for cmp right - left (bytewise, then
; by length).
; jsr $14c0(a5): compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
;------------------------------------------------------------------------------
rt_string_compare:
	movem.l	d4/a0-a1,-(sp)
	movea.l	d0,a0
	movea.l	d2,a1
	move.w	d1,d4
	cmp.w	d1,d3
	bcc.s	.l02608
	move.w	d3,d4
.l02608:
	cmp.w	d4,d4
	bra.s	.l0260e
.l0260c:
	cmpm.b	(a1)+,(a0)+
.l0260e:
	dbne	d4,.l0260c
	bne.s	.l0261c
	cmp.w	d3,d1
	movem.l	(sp)+,d4/a0-a1
	rts
.l0261c:
	bcc.s	.l02626
	moveq	#-1,d4
	movem.l	(sp)+,d4/a0-a1
	rts
.l02626:
	moveq	#1,d4
	movem.l	(sp)+,d4/a0-a1
	rts

;------------------------------------------------------------------------------
; jsr $14c4(a5): single power d2/d3 ^ d0/d1 (mod_185), keeping d4-d7/a2.
; jsr $14c4(a5): single power d0/d1 = d0/d1 (base) ^ d2/d3 (exponent) (keeps d4-d7/a2); negative base needs an integer
; exponent, else ERROR 5
;------------------------------------------------------------------------------
rt_single_pow:
	movem.l	d4-d7/a2,-(sp)
	bsr.w	fp_pow_single_entry
	movem.l	(sp)+,d4-d7/a2
	rts

;------------------------------------------------------------------------------
; jsr $14c8(a5): double power (mod_186), keeping d6/d7/a2/a3.
; jsr $14c8(a5): double power d0/d1/d4 = d0/d1/d4 (base) ^ d2/d3/d5 (exponent) (keeps d6-d7/a2-a3)
;------------------------------------------------------------------------------
rt_double_pow:
	movem.l	d6-d7/a2-a3,-(sp)
	bsr.w	fp_pow_double_entry
	movem.l	(sp)+,d6-d7/a2-a3

;------------------------------------------------------------------------------
; rts; also the base for the UPPER$ table (indexed by negative byte values -> mod_17e).
;------------------------------------------------------------------------------
upper_table_base:
	rts

;------------------------------------------------------------------------------
; ON ERROR GOTO: stores the handler address a0 in $360(a5) (0 = off).
; jsr $14cc(a5): ON ERROR GOTO: stores the handler address a0 (0 = off)
;------------------------------------------------------------------------------
rt_on_error_goto:
	move.l	a0,on_error_handler(a5)
	rts

;------------------------------------------------------------------------------
; jsr $14d0(a5): @(row,column) in a PRINT: returns the 4-byte temporary string ESC 'Y' row+32 col+32.
; jsr $14d0(a5): @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
;------------------------------------------------------------------------------
rt_print_at:
	move.l	a0,-(sp)
	addi.b	#$20,d0
	addi.b	#$20,d1
	move.b	d0,-(sp)
	move.b	d1,1(sp)
	moveq	#4,d1
	bsr.w	str_alloc_temp
	move.w	#$1b59,(a0)+                    ; ESC Y
	move.w	(sp)+,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; DET: determinant of the square matrix a0 (d0/d1 = dimensions, d4 = type: 0 single, 1 double; others
; ERROR 5). Calls mod_188 and sub_075d4.
; jsr $14d4(a5): DET of the square matrix a0 (d0/d1 = bounds, d4 = type: single/double, else ERROR 5): returns the
; determinant
;------------------------------------------------------------------------------
rt_det:
	addq.w	#1,d0
	addq.w	#1,d1
	move.b	d4,det_type(a5)
	subq.b	#2,d4
	bcc.w	err_illegal_function_call_2
	movem.l	d2-d3/d5-d7/a0-a4,-(sp)
	move.w	d1,d4
	move.w	d4,det_dim(a5)
	movea.l	a0,a3
	bsr.w	mat_elem_offset
	bsr.w	mat_det_invert
	movem.l	(sp)+,d2-d3/d5-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; UPPER$: converts the string d0/d1 to upper case in place (umlauts and accents via mod_17e).
; jsr $14d8(a5): UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
;------------------------------------------------------------------------------
rt_upper:
	movem.l	d0-d1/a0,-(sp)
	movea.l	d0,a0
	clr.w	d0
	bra.s	.l026be
.l026a2:
	move.b	(a0),d0
	bmi.s	.l026b8
	cmpi.b	#$61,d0
	bcs.s	.l026bc
	cmpi.b	#$7b,d0
	bcc.s	.l026bc
	subi.b	#$20,d0
	bra.s	.l026bc
.l026b8:
	move.b	upper_table_base(pc,d0.w),d0
.l026bc:
	move.b	d0,(a0)+
.l026be:
	dbra	d1,.l026a2
	movem.l	(sp)+,d0-d1/a0
	rts

; UPPER$ table for the bytes $80..$ff (Atari character set: lower case accented letters -> upper case).
; Piece $17e of the library
upper_table:
	dc.w	$809a,$9041,$8eb6,$8f80,$4545,$4549,$4949,$8e8f
	dc.w	$9092,$924f,$994f,$5555,$5999,$9a9b,$9c9d,$9e9f
	dc.w	$4149,$4f55,$a5a5,$414f,$a8a9,$aaab,$acad,$aeaf

; LOWER$ table for the bytes $80..$ff (upper case umlauts -> lower case).
lower_table:
	dc.w	$b7b8,$b2b2,$b5b5,$b6b7,$b8b9,$babb,$bcbd,$bebf
	dc.w	$c1c1,$c2c3,$c4c5,$c6c7,$c8c9,$cacb,$cccd,$cecf
	dc.w	$d0d1,$d2d3,$d4d5,$d6d7,$d8d9,$dadb,$dcdd,$dedf
	dc.w	$e0e1,$e2e3,$e4e5,$e6e7,$e8e9,$eaeb,$eced,$eeef
	dc.w	$f0f1,$f2f3,$f4f5,$f6f7,$f8f9,$fafb,$fcfd,$feff

;------------------------------------------------------------------------------
; LOWER$: converts the string d0/d1 to lower case in place.
; jsr $14dc(a5): LOWER$: converts the string d0/d1 to lower case in place
;------------------------------------------------------------------------------
rt_lower:
	movem.l	d0-d1/a0,-(sp)
	movea.l	d0,a0
	clr.w	d0
	bra.s	.l0276e
.l02752:
	move.b	(a0),d0
	bmi.s	.l02768
	cmpi.b	#$41,d0
	bcs.s	.l0276c
	cmpi.b	#$5b,d0
	bcc.s	.l0276c
	addi.b	#$20,d0
	bra.s	.l0276c
.l02768:
	move.b	lower_table(pc,d0.w),d0
.l0276c:
	move.b	d0,(a0)+
.l0276e:
	dbra	d1,.l02752
	movem.l	(sp)+,d0-d1/a0
	rts

; LOWER$ / character class table for the bytes $80..$ff (second table).
; Piece $17f of the library
lower_table_data:
	dc.w	$8781,$8283,$8485,$8687,$8889,$8a8b,$8c8d,$8486
	dc.w	$8291,$9193,$9495,$9697,$9894,$819b,$9c9d,$9e9f
	dc.w	$a0a1,$a2a3,$a4a4,$a6a7,$a8a9,$aaab,$acad,$aeaf
	dc.w	$b0b1,$b3b3,$b4b4,$85b0,$b1b9,$babb,$bcbd,$bebf
	dc.w	$c0c0,$c2c3,$c4c5,$c6c7,$c8c9,$cacb,$cccd,$cecf
	dc.w	$d0d1,$d2d3,$d4d5,$d6d7,$d8d9,$dadb,$dcdd,$dedf
	dc.w	$e0e1,$e2e3,$e4e5,$e6e7,$e8e9,$eaeb,$eced,$eeef
	dc.w	$f0f1,$f2f3,$f4f5,$f6f7,$f8f9,$fafb,$fcfd,$feff

;------------------------------------------------------------------------------
; MIRROR$: returns a new temporary with the characters of d0/d1 in reverse order.
; jsr $14e0(a5): MIRROR$: new temporary = the string d0/d1 reversed
;------------------------------------------------------------------------------
rt_mirror:
	movem.l	d1/a0-a1,-(sp)
	movea.l	d0,a1
	adda.w	d1,a1
	bsr.w	str_alloc_temp
	bra.s	.l02808
.l02806:
	move.b	-(a1),(a0)+
.l02808:
	dbra	d1,.l02806
	movem.l	(sp)+,d1/a0-a1
	rts

; Per resolution (low, medium, high): bytes per plane group and line width words for rt_bitblt_3.
res_plane_table:
	dc.w	$0008,$00a0,$0004,$00a0,$0002,$0050

;------------------------------------------------------------------------------
; BITBLT form conversion: a0 = monochrome block (word 2, width, height, data), a1 = destination;
; writes per plane of the current resolution the source words masked with the colour bit of d0.
; Wrong block format -> ERROR 5.
; jsr $14e4(a5): BITBLT conversion: copies a one-plane image a0 (header 2, width, height, data) into screen-format
; planes at a1 using colour bits d0; bad header -> ERROR 5
;------------------------------------------------------------------------------
rt_bitblt_convert:
	movem.l	d6-d7/a4,-(sp)
	moveq	#3,d7
	and.b	$44c.w,d7                       ; sshiftmd
	asl.w	#2,d7
	lea	res_plane_table(pc,d7.w),a4
	move.w	(a4)+,d7
	move.w	(a4)+,d6
	move.w	d7,d6
	cmpi.w	#$2,(a0)+
	bne.w	err_illegal_function_call_2
	move.w	d7,(a1)+
	movem.w	(a0)+,d1-d2
	move.w	d1,(a1)+
	move.w	d2,(a1)+
	addi.w	#$f,d1
	lsr.w	#4,d1
	mulu.w	d2,d1
.l0284e:
	movem.l	d1/a0-a1,-(sp)
	lsr.w	#1,d0
	subx.l	d2,d2
	bra.s	.l02862
.l02858:
	swap	d1
.l0285a:
	move.w	(a0)+,d3
	and.w	d2,d3
	move.w	d3,(a1)
	adda.w	d6,a1
.l02862:
	dbra	d1,.l0285a
	swap	d1
	dbra	d1,.l02858
	movem.l	(sp)+,d1/a0-a1
	addq.l	#2,a1
	subq.w	#2,d7
	bne.s	.l0284e
	movem.l	(sp)+,d6-d7/a4
	rts

;------------------------------------------------------------------------------
; BITBLT memory -> memory: both MFDBs from dat_078da, no clipping (bitblt_common).
; jsr $14e8(a5): BITBLT with both MFDBs the same (screen -> screen in 3.57; the 3.05 header says memory -> memory), via
; bitblt_common; d0 = mode, d2-d5 = rectangles
;------------------------------------------------------------------------------
rt_bitblt_screen_to_screen:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	bitblt_src_mfdb(pc),a2
	lea	bitblt_src_mfdb(pc),a3
	sf	-(sp)
	bra.w	bitblt_common

;------------------------------------------------------------------------------
; CSRLIN: d0 = cursor row + 1 of the current window.
; jsr $14ec(a5): CSRLIN: d0 = the cursor row
;------------------------------------------------------------------------------
rt_csrlin:
	move.l	a3,-(sp)
	moveq	#0,d0
	movea.l	cur_window(a5),a3
	move.w	2(a3),d0
	addq.w	#1,d0
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; POS(0): d0 = cursor column of the current window.
; jsr $14f0(a5): POS(0): d0 = the cursor column
;------------------------------------------------------------------------------
rt_pos:
	move.l	a3,-(sp)
	moveq	#0,d0
	movea.l	cur_window(a5),a3
	move.w	(a3),d0
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; ERR: d0 = number of the last error ($2ec(a5)).
; jsr $14f4(a5): ERR: d0 = number of the last error
;------------------------------------------------------------------------------
rt_err:
	moveq	#0,d0
	move.w	err_number(a5),d0
	rts

;------------------------------------------------------------------------------
; ERL: d0 = line of the last error ($2ee(a5)).
; jsr $14f8(a5): ERL: d0 = line number of the last error
;------------------------------------------------------------------------------
rt_erl:
	moveq	#0,d0
	move.w	erl(a5),d0
	rts

;------------------------------------------------------------------------------
; ERR$: d0/d1 = text of the last error message.
; jsr $14fc(a5): ERR$: d0/d1 = message of the last error
;------------------------------------------------------------------------------
rt_err_str:
	move.l	err_msg_ptr(a5),d0
	move.w	err_msg_len(a5),d1
	rts

;------------------------------------------------------------------------------
; MEMORY(n): d0 >= 0: Mallocs n bytes (linked into $354(a5), freed by CLEAR), clears them, d0 = address;
; d0 = -1: returns the largest free block (Malloc(-1)). No memory -> ERROR 7.
; jsr $1500(a5): MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free
; block; no memory -> ERROR 7
;------------------------------------------------------------------------------
rt_memory:
	movem.l	d0-d2/a0-a2,-(sp)
	tst.l	d0
	bmi.s	.l02904
	bsr.s	malloc_linked
	moveq	#0,d1
	move.l	(sp)+,d2
	addq.l	#1,d2
	lsr.l	#2,d2
	bcc.s	.l028de
	move.w	d1,(a0)+
.l028de:
	lsr.l	#1,d2
	bcc.s	.l028e4
	move.l	d1,(a0)+
.l028e4:
	lsr.l	#1,d2
	bcc.s	.l028f4
	bra.s	.l028f0
.l028ea:
	swap	d2
.l028ec:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l028f0:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l028f4:
	dbra	d2,.l028ec
	swap	d2
	dbra	d2,.l028ea
	movem.l	(sp)+,d1-d2/a0-a2
	rts
.l02904:
	move.w	#$48,-(sp)                      ; MEMORY(-1): Malloc(-1)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movem.l	(sp)+,d1-d2/a0-a2
	rts

;------------------------------------------------------------------------------
; MEMORY(s$): Mallocs a copy of the string d0/d1 (NUL-terminated). Out: d0 = its address.
; jsr $1504(a5): MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
;------------------------------------------------------------------------------
rt_memory_string:
	movem.l	d0-d2/a0-a2,-(sp)
	moveq	#1,d0
	add.w	d1,d0
	bsr.s	malloc_linked
	movea.l	(sp)+,a1
	move.l	(sp)+,d1
	bra.s	.l02926
.l02924:
	move.b	(a1)+,(a0)+
.l02926:
	dbra	d1,.l02924
	clr.b	(a0)
	movem.l	(sp)+,d2/a0-a2
	rts

;------------------------------------------------------------------------------
; Mallocs d0+4 bytes (even), links the block into the chain $354(a5). Out: d0/a0 = usable address.
; Fails -> ERROR 7 (mod_174).
;------------------------------------------------------------------------------
malloc_linked:
	addq.l	#5,d0
	andi.w	#$fffe,d0
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movea.l	d0,a0
	tst.l	d0
	ble.w	err_out_of_memory
	move.l	malloc_chain(a5),(a0)
	move.l	a0,malloc_chain(a5)
	addq.l	#4,a0
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; MOUSEX: d0 = mouse x (Line-A mouse state, $10a(a5)).
; jsr $1508(a5): MOUSEX: d0 = mouse x (Line-A)
;------------------------------------------------------------------------------
rt_mousex:
	move.l	a0,-(sp)
	movea.l	mouse_buttons_ptr(a5),a0
	moveq	#0,d0
	move.w	(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MOUSEY: d0 = mouse y.
; jsr $150c(a5): MOUSEY: d0 = mouse y (Line-A)
;------------------------------------------------------------------------------
rt_mousey:
	move.l	a0,-(sp)
	movea.l	mouse_buttons_ptr(a5),a0
	moveq	#0,d0
	move.w	2(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MOUSEBUT: d0 = mouse button state.
; jsr $1510(a5): MOUSEBUT: d0 = mouse button state (Line-A)
;------------------------------------------------------------------------------
rt_mousebut:
	move.l	a0,-(sp)
	movea.l	mouse_buttons_ptr(a5),a0
	moveq	#0,d0
	move.w	6(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; Jumps to event_check_trace (mod_14a).
; Piece $1f7 of the library (needs mod_14a)
;------------------------------------------------------------------------------
check_events_stub:
	bra.w	event_check_trace

;------------------------------------------------------------------------------
; Jumps to the cursor toggle (mod_143_part15).
;------------------------------------------------------------------------------
cursor_toggle_stub:
	bra.w	cursor_toggle

;------------------------------------------------------------------------------
; Key buffer full: mod_1e9.
; Piece $14b of the library (needs mod_1e9)
;------------------------------------------------------------------------------
key_buffer_full:
	bra.w	bell

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output (sub_09702).
; Piece $166 of the library (needs mod_179)
;------------------------------------------------------------------------------
char_out_stub:
	bra.w	output_char

;------------------------------------------------------------------------------
; Jumps to poll_keyboard.
; Piece $1ea of the library (needs mod_1f6)
;------------------------------------------------------------------------------
poll_keyboard_stub:
	bra.w	poll_keyboard

;------------------------------------------------------------------------------
; TIME$: 'hh:mm:ss' from Tgettime (as a new temporary).
; jsr $1514(a5): TIME$: d0/d1 = 'hh:mm:ss' (Tgettime)
;------------------------------------------------------------------------------
rt_time:
	movem.l	d2-d4/a0-a2,-(sp)
	move.w	#$2c,-(sp)                      ; Tgettime
	bsr.w	rt_gemdos
	move.w	d0,d2
	addq.l	#2,sp
	moveq	#8,d1
	bsr.w	str_alloc_temp
	move.w	d2,d3
	rol.w	#5,d3
	moveq	#31,d4
	bsr.s	two_digits
	move.b	#$3a,(a0)+
	move.w	d2,d3
	lsr.w	#5,d3
	moveq	#63,d4
	bsr.s	two_digits
	move.b	#$3a,(a0)+
	move.w	d2,d3
	add.w	d3,d3
	moveq	#63,d4
	bsr.s	two_digits
	movem.l	(sp)+,d2-d4/a0-a2
	rts

;------------------------------------------------------------------------------
; Writes the value d3 AND d4 as two decimal digits to (a0)+.
; Piece $189 of the library
;------------------------------------------------------------------------------
two_digits:
	and.l	d4,d3
	divu.w	#$a,d3
	ori.l	#$300030,d3
	move.b	d3,(a0)+
	swap	d3
	move.b	d3,(a0)+
	rts

;------------------------------------------------------------------------------
; DATE$: from Tgetdate; format by the INF word $10e8(a5): 0 'mm/dd/yy', 2 'dd.mm.yy', else 'dd/mm/yy'.
; jsr $1518(a5): DATE$: d0/d1 = the date (Tgetdate) as MM/DD/YY, DD.MM.YY or DD/MM/YY depending on the country mode
;------------------------------------------------------------------------------
rt_date:
	movem.l	d2-d5/a0-a2,-(sp)
	move.w	#$2a,-(sp)                      ; Tgetdate
	bsr.w	rt_gemdos
	move.w	d0,d2
	addq.l	#2,sp
	moveq	#8,d1
	bsr.w	str_alloc_temp
	move.w	d2,d3
	moveq	#47,d5
	move.w	date_mode(a5),d4
	bne.s	.l02a38
	lsr.w	#5,d3
	moveq	#15,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	moveq	#31,d4
	move.w	d2,d3
.l02a18:
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#8,d3
	lsr.w	#1,d3
	addi.w	#$50,d3                         ; years since 1980 -> two digits
	moveq	#100,d4
	cmp.w	d4,d3
	bcs.s	.l02a2e
	sub.w	d4,d3
.l02a2e:
	moveq	#127,d4
	bsr.s	two_digits
	movem.l	(sp)+,d2-d5/a0-a2
	rts
.l02a38:
	subq.w	#2,d4
	bne.s	.l02a3e
	moveq	#46,d5
.l02a3e:
	moveq	#31,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#5,d3
	moveq	#15,d4
	bra.s	.l02a18

;------------------------------------------------------------------------------
; EOF(n): -1 when channel n is at the end ('R' files: position flag; input files: next byte is CHR$(26)).
; Not open -> ERROR 56, device or output file -> ERROR 54.
; jsr $151c(a5): EOF(channel d0): d0 = -1 at the end of file, else 0; not open -> ERROR 56
;------------------------------------------------------------------------------
rt_eof:
	movem.l	d1-d2/a0-a4,-(sp)
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bcs.w	err_file_not_open
.l02a66:
	beq.w	err_bad_file_mode
	cmpi.b	#$52,3(a3)
	beq.s	.l02a8e
	cmpi.b	#$4f,3(a3)
	beq.s	.l02a66
	bsr.w	file_read_byte
	cmpi.b	#$1a,d0
	seq	d0
.l02a84:
	ext.w	d0
	ext.l	d0
	movem.l	(sp)+,d1-d2/a0-a4
	rts
.l02a8e:
	tst.w	$e(a3)
	sne	d0
	bra.s	.l02a84

;------------------------------------------------------------------------------
; LOF(n): length of the file of channel n (Fseek to the end and back); for 'R' files in records.
; Errors: ERROR 56/54, GEMDOS -> mod_182.
; jsr $1520(a5): LOF(channel d0): length of the file (records for random files)
;------------------------------------------------------------------------------
rt_lof:
	movem.l	d1-d3/a0-a4,-(sp)
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
.l02ab0:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02ab0
	cmpi.b	#$4f,3(a3)
	beq.s	.l02ab0
	move.w	#$1,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)                      ; Fseek(0,h,1): current position
	bsr.w	rt_gemdos
	bmi.s	lof_check_error
	addq.l	#8,sp
	clr.w	(sp)
	move.w	(a3),-(sp)
	move.l	d0,-(sp)
	move.w	#$2,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)                           ; Fseek(0,h,2): end of file
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	move.l	d0,d3
	bmi.s	lof_check_error
	addq.l	#8,sp
	move.w	#$42,(sp)
	bsr.w	rt_gemdos                       ; Fseek(pos,h,0): back

;------------------------------------------------------------------------------
; GEMDOS error -> mod_182; else drops the Fseek parameters.
; Piece $18a of the library (needs mod_182)
;------------------------------------------------------------------------------
lof_check_error:
	bmi.w	err_tos
	lea	$a(sp),sp

;------------------------------------------------------------------------------
; Returns d3 as the result, divided by the record length for random ('R') files.
;------------------------------------------------------------------------------
lof_loc_result:
	move.l	d3,d0
	cmpi.b	#$52,3(a3)
	bne.s	.l02b2a
	tst.w	$c(a3)
	beq.s	.l02b2a
	move.l	d3,d1
	clr.w	d1
	swap	d1
	divu.w	$c(a3),d1
	move.w	d1,d0
	move.w	d3,d1
	swap	d0
	divu.w	$c(a3),d1
	move.w	d1,d0
.l02b2a:
	movem.l	(sp)+,d1-d3/a0-a4
	rts

;------------------------------------------------------------------------------
; LOC(n): current file position of channel n (Fseek(0,h,1)); for 'R' files the record number.
; jsr $1524(a5): LOC(channel d0): current file position (record number for random files)
;------------------------------------------------------------------------------
rt_loc:
	movem.l	d1-d3/a0-a4,-(sp)
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
.l02b4a:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02b4a
	cmpi.b	#$4f,3(a3)
	beq.s	.l02b4a
	move.w	#$1,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.s	lof_check_error
	lea	$a(sp),sp
	move.l	d0,d3
	bra.s	lof_loc_result

;------------------------------------------------------------------------------
; HEX$(d0): hexadecimal string of the long.
; jsr $1528(a5): HEX$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_hex:
	movem.l	d2-d6/a0,-(sp)
	moveq	#16,d6
	move.l	d0,d2
	moveq	#10,d1
	bsr.w	str_alloc_temp
	bra.w	long_to_decimal

;------------------------------------------------------------------------------
; OCT$(d0): octal string of the long.
; jsr $152c(a5): OCT$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_oct:
	movem.l	d2-d6/a0,-(sp)
	moveq	#8,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc_temp
	bra.w	long_to_decimal

;------------------------------------------------------------------------------
; BIN$(d0): binary string of the long.
; jsr $1530(a5): BIN$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_bin:
	movem.l	d2-d6/a0,-(sp)
	moveq	#2,d6
	move.l	d0,d2
	moveq	#34,d1
	bsr.w	str_alloc_temp
	bra.w	long_to_decimal

;------------------------------------------------------------------------------
; FRE: without argument / with a number: garbage collects and returns the free string space ($68-$60);
; FRE("X:"): free bytes on drive X (Dfree: free clusters * sectors * bytes).
; jsr $1534(a5): FRE: argument empty or a number: garbage collect, d0 = free string space; FRE("x:"): d0 = free bytes on
; drive x (Dfree)
;------------------------------------------------------------------------------
rt_fre:
	subq.w	#2,d1
	bcs.s	.l02be8
	bmi.s	.l02bec
	move.l	a0,-(sp)
	movea.l	d0,a0
	move.b	(a0)+,d0
	cmpi.b	#$3a,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02be8
	subi.b	#$40,d0
	andi.w	#$1f,d0
	move.w	d0,-(sp)
	pea	input_line(a5)
	move.w	#$36,-(sp)                      ; Dfree
	bsr.w	rt_gemdos
	addq.l	#8,sp
	move.w	$4e8(a5),d0
	mulu.w	$4ec(a5),d0
	mulu.w	chain_hdr(a5),d0
	rts
.l02be8:
	bsr.w	str_garbage_collect
.l02bec:
	move.l	strtemp_free(a5),d0
	sub.l	str_heap_ptr(a5),d0
	rts

;------------------------------------------------------------------------------
; LPOS: d0 = printer head position ($2e2(a5)).
; jsr $1538(a5): LPOS: d0 = the printer column
;------------------------------------------------------------------------------
rt_lpos:
	move.l	#$0,d0
	move.w	lpos(a5),d0
	rts

;------------------------------------------------------------------------------
; USR: calls the DEF USR routine ($e2(a5)) with a0 = $40(a5); no DEF USR -> ERROR 15.
; jsr $153c(a5): USR: calls the DEF USR machine code routine with a0 = parameter; none set -> ERROR 15
;------------------------------------------------------------------------------
rt_usr:
	movem.l	d1-d7/a0-a6,-(sp)
	tst.l	usr_address(a5)
	beq.s	.l02c1c
	movea.l	usr_address(a5),a1
	lea	prog_data(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d1-d7/a0-a6
	rts
.l02c1c:
	moveq	#15,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; INPUT$(n): reads d0 characters from the current input channel into a new temporary.
; jsr $1540(a5): INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out
; d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_input_chars:
	movem.l	d2-d3/a0-a3,-(sp)
	move.w	d0,d1
	bsr.w	str_alloc_temp
	movem.l	d0-d1,-(sp)
	move.w	d1,d3
	movea.l	a0,a3
	bra.s	.l02c44
.l02c36:
	movem.l	d3/a3,-(sp)
	bsr.w	get_char_channel
	movem.l	(sp)+,d3/a3
	move.b	d0,(a3)+
.l02c44:
	dbra	d3,.l02c36
	movem.l	(sp)+,d0-d3/a0-a3
	rts

;------------------------------------------------------------------------------
; INKEY$: polls the keyboard; returns the key as a 4-byte string (scancode word, ascii) or "".
; jsr $1544(a5): INKEY$: d0/d1 = the key pressed (4 bytes: scan code word, ASCII) or empty; runs pending events
;------------------------------------------------------------------------------
rt_inkey:
	movem.l	d2/a0-a2,-(sp)

;------------------------------------------------------------------------------
; INKEY$: polls the keyboard with events disabled.
;------------------------------------------------------------------------------
inkey_poll:
	subq.b	#1,events_disabled(a5)
	bsr.w	poll_keyboard

;------------------------------------------------------------------------------
; INKEY$: re-enables events (running pending ones) and fetches the key if there is one.
;------------------------------------------------------------------------------
inkey_check_events:
	move.w	sr,d0
	addq.b	#1,events_disabled(a5)
	bmi.s	.l02c66
	bsr.w	event_check_trace
.l02c66:
	move.w	d0,sr
	beq.s	.l02c7e
	bsr.w	get_char_channel
	move.l	d0,d2
	moveq	#4,d1
	bsr.w	str_alloc_temp
	move.l	d2,(a0)
	movem.l	(sp)+,d2/a0-a2
	rts
.l02c7e:
	moveq	#0,d1
	move.l	a5,d0
	movem.l	(sp)+,d2/a0-a2
	rts

;------------------------------------------------------------------------------
; CHR$(d0): 1-byte temporary string.
; jsr $1548(a5): CHR$(d0): out d0/d1 = one-character temporary string
;------------------------------------------------------------------------------
rt_chr:
	move.l	a0,-(sp)
	move.b	d0,-(sp)
	moveq	#1,d1
	bsr.w	str_alloc_temp
	move.b	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; VAL: converts the string d0/d1 to a double (mod_18c_part2). Out: d0/d1/d4. Empty string -> 0.
; jsr $154c(a5): VAL of the string d0/d1: out d0/d1/d4 = double
;------------------------------------------------------------------------------
rt_val:
	tst.w	d1
	beq.w	fp_zero_double
	movem.l	d2-d3/d5-d7/a2-a4,-(sp)
	movea.l	d0,a3
	movea.l	d0,a4
	adda.w	d1,a4
	bsr.w	str_to_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a4
	rts

;------------------------------------------------------------------------------
; STRING$(n, c): d1 = count, d0 = character code; new temporary of d1 copies of the byte.
; jsr $1550(a5): STRING$(count d1, character d0): out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_string_fill:
	movem.l	a0,-(sp)
	move.w	d2,-(sp)
	move.w	d1,-(sp)
	move.w	d0,d2
	bsr.w	str_alloc_temp
	bra.s	.l02cc4
.l02cc2:
	move.b	d2,(a0)+
.l02cc4:
	dbra	d1,.l02cc2
	move.w	(sp)+,d1
	move.w	(sp)+,d2
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; INSTR: searches d0/d1 in d2/d3 from position d4. Out: d0 = position (1-based), 0 = not found.
; jsr $1554(a5): INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
;------------------------------------------------------------------------------
rt_instr:
	movem.l	d5/a0-a1,-(sp)
	move.w	d4,d5
	subq.w	#1,d4
	add.l	d4,d2
	sub.w	d1,d3
	bcs.s	.l02d1e
	sub.w	d4,d3
	bcs.s	.l02d1e
	add.w	d3,d5
	swap	d5
	subq.w	#1,d1
	bcs.s	.l02d14
	subq.w	#1,d1
	movea.l	d0,a0
	move.b	(a0)+,d4
	move.l	a0,d0
.l02cf2:
	movea.l	d2,a1
.l02cf4:
	cmp.b	(a1)+,d4
	dbeq	d3,.l02cf4
	bne.s	.l02d1e
	move.w	d1,d5
	bmi.s	.l02d14
	move.l	a0,d0
	move.l	a1,d2
.l02d04:
	cmpm.b	(a0)+,(a1)+
	dbne	d5,.l02d04
	beq.s	.l02d14
	movea.l	d0,a0
	dbra	d3,.l02cf2
	bra.s	.l02d1e
.l02d14:
	swap	d5
	sub.w	d3,d5
	moveq	#0,d0
	move.w	d5,d0
	bra.s	.l02d20
.l02d1e:
	moveq	#0,d0
.l02d20:
	movem.l	(sp)+,d5/a0-a1
	rts

;------------------------------------------------------------------------------
; POINT(x,y): d0 = x, d1 = y; returns the colour index of the screen pixel (4/2/1 planes by resolution).
; jsr $1558(a5): POINT(x d0, y d1): d0 = colour index of the pixel
;------------------------------------------------------------------------------
rt_point:
	move.l	a0,-(sp)
	movea.l	$44e.w,a0                       ; _v_bas_ad
	cmpi.b	#$1,$44c.w                      ; sshiftmd, medium resolution: 2 planes
	bgt.s	.l02d6e
	bcs.s	.l02d8c
	asl.w	#5,d1
	adda.w	d1,a0
	asl.w	#2,d1
	adda.w	d1,a0
	move.w	d0,d1
	not.w	d1
	lsr.w	#3,d0
	adda.w	d0,a0
	andi.w	#$fffe,d0
	adda.w	d0,a0
	btst	d1,2(a0)
	bne.s	.l02d60
	btst	d1,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02d5c
	moveq	#0,d0
	rts
.l02d5c:
	moveq	#2,d0
	rts
.l02d60:
	btst	d1,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02d6a
	moveq	#1,d0
	rts
.l02d6a:
	moveq	#3,d0
	rts
.l02d6e:
	asl.w	#4,d1                           ; high resolution: 1 plane
	adda.w	d1,a0
	asl.w	#2,d1
	adda.w	d1,a0
	move.w	d0,d1
	not.w	d1
	lsr.w	#3,d0
	adda.w	d0,a0
	btst	d1,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02d88
	moveq	#0,d0
	rts
.l02d88:
	moveq	#1,d0
	rts
.l02d8c:
	asl.w	#5,d1                           ; low resolution: 4 planes
	adda.w	d1,a0
	asl.w	#2,d1
	adda.w	d1,a0
	move.w	d0,d1
	not.w	d1
	lsr.w	#3,d0
	adda.w	d0,a0
	andi.w	#$fffe,d0
	adda.w	d0,a0
	add.w	d0,d0
	adda.w	d0,a0
	moveq	#0,d0
	btst	d1,6(a0)
	beq.s	.l02db0
	addq.w	#8,d0
.l02db0:
	btst	d1,4(a0)
	beq.s	.l02db8
	addq.w	#4,d0
.l02db8:
	btst	d1,2(a0)
	beq.s	.l02dc0
	addq.w	#2,d0
.l02dc0:
	btst	d1,(a0)
	beq.s	.l02dc6
	addq.w	#1,d0
.l02dc6:
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; SPACE$(n): n spaces as a temporary.
; jsr $155c(a5): SPACE$(d0) (also SPC): out d0/d1 = d0 spaces
;------------------------------------------------------------------------------
rt_space:
	move.w	d0,d1
	moveq	#32,d0
	bra.w	rt_string_fill

;------------------------------------------------------------------------------
; TAB(n) in a PRINT: on the screen moves the cursor to column n (rt_locate); on a file/printer channel
; prints spaces up to column n (column from $2cf+channel or LPOS).
; jsr $1560(a5): TAB(n) in a PRINT: moves to / outputs spaces up to column d0 of the current output
;------------------------------------------------------------------------------
rt_tab:
	move.w	d0,d1
	move.w	cmd_channel(a5),d2
	bne.s	.l02dde
	move.w	output_channel(a5),d2
.l02dde:
	bmi.s	.l02e04
	beq.s	.l02dfe
	lea	$2cf(a5),a0
	moveq	#0,d3
	move.b	0(a0,d2.w),d3
	sub.w	d3,d1
.l02dee:
	bcc.s	.l02df8
	rts
.l02df2:
	moveq	#32,d0
	bsr.w	output_char
.l02df8:
	dbra	d1,.l02df2
	rts
.l02dfe:
	moveq	#-1,d1
	bra.w	rt_locate
.l02e04:
	sub.w	lpos(a5),d1
	bra.s	.l02dee

;------------------------------------------------------------------------------
; RUN "file": stores the name in $55e(a5), checks it can be opened, CLEAR, frees memory and ENDs with
; the CHAIN flag $337(a5) set, so the init Pexecs the new program.
; jsr $1564(a5): RUN file name d0/d1: checks the file, CLEARs, frees memory and ends with the flag set so the init
; Pexecs the new program
;------------------------------------------------------------------------------
rt_run_file:
	lea	path_buffer(a5),a1
	bsr.w	make_prg_name
	bsr.w	open_file_read
	move.w	d0,load_handle(a5)
	bsr.w	close_load_file
	bsr.w	rt_clear
	st	chain_pending(a5)
	bsr.w	free_runtime_memory
	bsr.w	free_variables_shrink
	bra.w	rt_end

;------------------------------------------------------------------------------
; EXP of a double (mod_18d).
; jsr $1568(a5): EXP of a double d0/d1/d4
;------------------------------------------------------------------------------
rt_exp_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_exp_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; EXP of a single (mod_18e).
; jsr $156c(a5): EXP of a single d0/d1
;------------------------------------------------------------------------------
rt_exp_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_exp_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; LN of a double (mod_18f_part2). x <= 0 -> ERROR 5.
; jsr $1570(a5): LN of a double d0/d1/d4; x <= 0 -> ERROR 5
;------------------------------------------------------------------------------
rt_ln_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; LN of a single (mod_190).
; jsr $1574(a5): LN of a single d0/d1
;------------------------------------------------------------------------------
rt_ln_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_ln_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; LOG(base,x) of doubles (mod_191).
; jsr $1578(a5): LOG(base, x) of doubles
;------------------------------------------------------------------------------
rt_log_double:
	movem.l	d6-d7/a2-a3,-(sp)
	exg	d0,d2
	exg	d1,d3
	exg	d4,d5
	bsr.w	fp_log_base_double
	movem.l	(sp)+,d6-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; LOG(base,x) of singles (mod_192).
; jsr $157c(a5): LOG(base, x) of singles
;------------------------------------------------------------------------------
rt_log_single:
	movem.l	d4-d7/a2,-(sp)
	exg	d0,d2
	exg	d1,d3
	bsr.w	fp_log_base_single
	movem.l	(sp)+,d4-d7/a2
	rts

;------------------------------------------------------------------------------
; SQR of a double (mod_193). Negative -> ERROR 5.
; jsr $1580(a5): SQR of a double d0/d1/d4; negative -> ERROR 5
;------------------------------------------------------------------------------
rt_sqr_double:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_sqr_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; SQR of a single (mod_194).
; jsr $1584(a5): SQR of a single d0/d1
;------------------------------------------------------------------------------
rt_sqr_single:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_sqr_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $1588(a5): MAT a = a + x: adds the number d2/d3/d5 to every element of the matrix a0 (rt_mat_scalar_mul with the
; MAT flag set) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_scalar_add:
	illegal

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $158c(a5): MAT copy: copies the array data a0..a1 to d0..a2 (the smaller size, plus d4) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_copy:
	illegal

;------------------------------------------------------------------------------
; jsr $1590(a5): FACT (n!) as a double: d0/d1 = n (mod_195). Negative/fraction -> ERROR 5.
; jsr $1590(a5): FACT (n!) as a double: d0/d1/d4 = n!; negative or fraction -> ERROR 5
;------------------------------------------------------------------------------
rt_fact_double:
	movem.l	d2-d3/d5-d7,-(sp)
	moveq	#0,d7
	bsr.w	fp_factorial
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; jsr $1594(a5): FACT (n!) as a single (mod_195).
; jsr $1594(a5): FACT (n!) as a single: d0/d1 = n!
;------------------------------------------------------------------------------
rt_fact_single:
	movem.l	d2-d7,-(sp)
	moveq	#1,d7
	bsr.w	fp_factorial
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; FIX of a double (mod_172): integer part, truncated toward 0.
; jsr $1598(a5): FIX of a double d0/d1/d4 (truncated toward 0)
;------------------------------------------------------------------------------
rt_fix_double:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_fix_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; FIX of a single (mod_171).
; jsr $159c(a5): FIX of a single d0/d1 (truncated toward 0)
;------------------------------------------------------------------------------
rt_fix_single:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_fix_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; FRAC of a double: x - FIX(x).
; jsr $15a0(a5): FRAC of a double: x - FIX(x)
;------------------------------------------------------------------------------
rt_frac_double:
	movem.l	d2-d3/d5-d7,-(sp)
	move.l	d0,d2
	move.l	d1,d3
	move.l	d4,d5
	bsr.w	fp_fix_double
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; FRAC of a single: x - FIX(x).
; jsr $15a4(a5): FRAC of a single: x - FIX(x)
;------------------------------------------------------------------------------
rt_frac_single:
	movem.l	d2-d7,-(sp)
	move.l	d0,d2
	move.l	d1,d3
	bsr.w	fp_fix_single
	bsr.w	fp_rsub_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; MKD$: the double d0/d1/d4 as a 10-byte string (exponent word, mantissa longs).
; jsr $15a8(a5): MKD$: the double d0/d1/d4 as a 10-byte temporary string
;------------------------------------------------------------------------------
rt_mkd:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	moveq	#10,d1
	bsr.w	str_alloc_temp
	move.w	(sp)+,(a0)+
	move.l	(sp)+,(a0)+
	move.l	d4,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVD: 10-byte string d0/d1 -> double d0/d1/d4 (bytes copied through the a5 area to allow odd
; addresses). Shorter string -> ERROR 5.
; jsr $15ac(a5): CVD: double d0/d1/d4 from the first 10 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvd:
	cmpi.w	#$a,d1
	bcs.s	err_illegal_function_call
	move.l	a0,d4
	movea.l	d0,a0
	move.b	(a0)+,(a5)+                     ; a5 used as a scratch buffer (odd source address)
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.l	-(a5),a0
	move.l	-(a5),d0
	move.w	-(a5),d1
	exg	d4,a0
	rts

;------------------------------------------------------------------------------
; Raises ERROR 5 (Illegal function call) via mod_187.
; Piece $196 of the library (needs mod_187)
;------------------------------------------------------------------------------
err_illegal_function_call:
	bra.w	err_illegal_function_call_2

;------------------------------------------------------------------------------
; MKS$: the single d0/d1 as a 6-byte string.
; jsr $15b0(a5): MKS$: the single d0/d1 as a 6-byte temporary string
;------------------------------------------------------------------------------
rt_mks:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	moveq	#6,d1
	bsr.w	str_alloc_temp
	move.w	(sp)+,(a0)+
	move.l	(sp)+,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVS: 6-byte string -> single d0/d1. Shorter -> ERROR 5.
; jsr $15b4(a5): CVS: single d0/d1 from the first 6 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvs:
	subq.w	#6,d1
	bcs.s	err_illegal_function_call
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.l	-(a5),a0
	move.w	-(a5),d1
	exg	d0,a0
	rts

;------------------------------------------------------------------------------
; MKIL$: the long d0 as a 4-byte string.
; jsr $15b8(a5): MKIL$: the long d0 as a 4-byte temporary string
;------------------------------------------------------------------------------
rt_mkil:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	moveq	#4,d1
	bsr.w	str_alloc_temp
	move.l	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVIL: 4-byte string -> long d0. Shorter -> ERROR 5.
; jsr $15bc(a5): CVIL: long d0 from the first 4 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvil:
	subq.w	#4,d1
	bcs.s	err_illegal_function_call
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.l	-(a5),a0
	exg	d0,a0
	rts

;------------------------------------------------------------------------------
; MKI$: the word d0 as a 2-byte string.
; jsr $15c0(a5): MKI$: the word d0 as a 2-byte temporary string
;------------------------------------------------------------------------------
rt_mki:
	move.l	a0,-(sp)
	move.w	d0,-(sp)
	moveq	#2,d1
	bsr.w	str_alloc_temp
	move.w	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVI: 2-byte string -> word d0 (sign extended). Shorter -> ERROR 5.
; jsr $15c4(a5): CVI: word d0 (sign-extended) from the first 2 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvi:
	subq.w	#2,d1
	bcs.s	err_illegal_function_call
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.w	-(a5),a0
	exg	d0,a0
	rts

;------------------------------------------------------------------------------
; RND(n): random number (mod_197) for the argument d0 converted to a single.
; jsr $15c8(a5): RND(d0): random number for the long argument (converted to a single); out d0/d1
;------------------------------------------------------------------------------
rt_rnd:
	movem.l	d2-d7,-(sp)
	bsr.w	rt_long_to_single
	bsr.w	fp_rnd
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $15cc(a5): CASE of a string d0/d1: d0 = its first (up to 4) characters as a long, for comparing (illegal stub in
; 3.05)
;------------------------------------------------------------------------------
rt_case_string:
	illegal

;------------------------------------------------------------------------------
; NEXT step for a double FOR loop: adds 1 to the double loop variable at a2 (sub_054b6) and compares it
; with the limit on the stack (4(sp)). Flags/d0 as for a double comparison (limit - value).
; jsr $15d0(a5): NEXT of a double FOR without STEP: adds 1 to the double variable at a2 and compares it with the limit
; on the stack (4(sp)); out flags (d0 = 1/-1 for different signs)
;------------------------------------------------------------------------------
rt_next_double:
	move.w	(a2)+,d1
	move.l	(a2)+,d0
	move.l	(a2)+,d4
	bsr.w	fp_add_half_double
	move.l	d4,-(a2)
	move.l	d0,-(a2)
	move.w	d1,-(a2)
	lea	4(sp),a1
	move.w	(a1)+,d3
	move.l	(a1)+,d2
	move.l	(a1)+,d5
	bclr	#$0,d1
	bne.s	.l0301e
	bclr	#$0,d3
	bne.s	next_cmp_greater
	cmp.w	d3,d1
	beq.s	.l0300e
	rts
.l0300e:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l0301a
	rts
.l0301a:
	cmp.l	d5,d4
	rts
.l0301e:
	bclr	#$0,d3
	beq.s	next_cmp_less
	cmp.w	d1,d3
	beq.s	.l0302a
	rts
.l0302a:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l03036
	rts
.l03036:
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = 1.
; Piece $1fe of the library
;------------------------------------------------------------------------------
next_cmp_greater:
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = -1.
;------------------------------------------------------------------------------
next_cmp_less:
	moveq	#-1,d0
	rts

;------------------------------------------------------------------------------
; NEXT step for a single FOR loop: adds 1 to the single loop variable at a2 (sub_0541c) and compares it
; with the limit on the stack.
; jsr $15d4(a5): NEXT of a single FOR without STEP: adds 1 to the single variable at a2 and compares it with the limit
; on the stack; out flags
;------------------------------------------------------------------------------
rt_next_single:
	move.w	(a2)+,d1
	move.l	(a2)+,d0
	bsr.w	fp_add_half_single
	move.l	d0,-(a2)
	move.w	d1,-(a2)
	lea	4(sp),a1
	move.w	(a1)+,d3
	move.l	(a1)+,d2
	bclr	#$0,d1
	bne.s	.l03072
	bclr	#$0,d3
	bne.s	next_cmp_greater
	cmp.w	d3,d1
	beq.s	.l03068
	rts
.l03068:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l03072:
	bclr	#$0,d3
	beq.s	next_cmp_less
	cmp.w	d1,d3
	beq.s	.l0307e
	rts
.l0307e:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $15d8(a5): MAT a = b + c element by element (a0 = a, a1/a2 = b/c, bounds d0-d5, type d6); dimension mismatch ->
; ERROR 5 (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_add:
	illegal

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $15dc(a5): MAT a = b - c element by element (as rt_mat_add with the MAT flag set) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_sub:
	illegal

;------------------------------------------------------------------------------
; SIN of a double (degrees converted to radians unless RAD, $343(a5)).
; jsr $15e0(a5): SIN of a double d0/d1/d4 (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sin_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03098
	bsr.s	deg_to_rad_double
.l03098:
	bsr.w	fp_sin_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COS of a double (degree conversion as SIN).
; jsr $15e8(a5): COS of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cos_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l030ae
	bsr.s	deg_to_rad_double
.l030ae:
	bsr.w	fp_cos_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; TAN of a double.
; jsr $15f0(a5): TAN of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_tan_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l030c4
	bsr.s	deg_to_rad_double
.l030c4:
	bsr.w	fp_tan_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COT of a double.
; jsr $15f8(a5): COT of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cot_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l030da
	bsr.s	deg_to_rad_double
.l030da:
	bsr.w	fp_cot_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by pi/180 (degrees -> radians).
; Piece $19c of the library (needs mod_16e)
;------------------------------------------------------------------------------
deg_to_rad_double:
	move.l	#$8efa3512,d2                   ; pi/180
	move.l	#$94e9c8af,d5
	moveq	#-10,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Double trig function of an angle (mod_19d: 1/x then mod_1c0), with degree conversion.
; jsr $1660(a5): ARCOTH of a double = ARTANH(1/x) (the argument is converted from degrees unless RAD, a quirk of the
; library)
;------------------------------------------------------------------------------
rt_arcoth_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03102
	bsr.s	deg_to_rad_double
.l03102:
	bsr.w	fp_arcoth_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SEC of a double: 1/COS (mod_19e), with degree conversion.
; jsr $1668(a5): SEC of a double = 1/COS (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sec_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03118
	bsr.s	deg_to_rad_double
.l03118:
	bsr.w	fp_sec_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; jsr $1670(a5): COSEC of a double: 1/SIN (mod_19f), with degree conversion.
; jsr $1670(a5): COSEC of a double = 1/SIN (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cosec_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l0312e
	bsr.s	deg_to_rad_double
.l0312e:
	bsr.w	fp_csc_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SIN of a single (degree conversion via mod_1a4).
; jsr $15e4(a5): SIN of a single d0/d1 (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sin_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03144
	bsr.s	deg_to_rad_single
.l03144:
	bsr.w	fp_sin_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COS of a single.
; jsr $15ec(a5): COS of a single (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cos_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l0315a
	bsr.s	deg_to_rad_single
.l0315a:
	bsr.w	fp_cos_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; TAN of a single.
; jsr $15f4(a5): TAN of a single (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_tan_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03170
	bsr.s	deg_to_rad_single
.l03170:
	bsr.w	fp_tan_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COT of a single.
; jsr $15fc(a5): COT of a single (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cot_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l03186
	bsr.s	deg_to_rad_single
.l03186:
	bsr.w	fp_cot_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by pi/180.
; Piece $1a4 of the library (needs mod_16d)
;------------------------------------------------------------------------------
deg_to_rad_single:
	move.l	#$8efa3513,d2
	moveq	#-10,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; Single version of rt_arcoth (mod_1a5), with degree conversion.
; jsr $1664(a5): ARCOTH of a single = ARTANH(1/x) (argument converted from degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcoth_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l031a8
	bsr.s	deg_to_rad_single
.l031a8:
	bsr.w	fp_arcoth_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SEC of a single (mod_1a6).
; jsr $166c(a5): SEC of a single = 1/COS (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sec_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l031be
	bsr.s	deg_to_rad_single
.l031be:
	bsr.w	fp_sec_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; jsr $1674(a5): COSEC of a single (mod_1a7), with degree conversion.
; jsr $1674(a5): COSEC of a single = 1/SIN (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cosec_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l031d4
	bsr.s	deg_to_rad_single
.l031d4:
	bsr.w	fp_csc_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCSIN of a double (mod_1a8); result converted to degrees unless RAD.
; jsr $1600(a5): ARCSIN of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcsin_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arcsin_double
	tst.b	rad_mode(a5)
	bne.s	.l031ee
	bsr.s	rad_to_deg_double
.l031ee:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCSIN of a single (mod_1a9).
; jsr $1604(a5): ARCSIN of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcsin_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arcsin_single
	tst.b	rad_mode(a5)
	bne.s	.l03204
	bsr.s	rad_to_deg_single
.l03204:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCCOS of a double (mod_1aa).
; jsr $1608(a5): ARCCOS of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccos_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arccos_double
	tst.b	rad_mode(a5)
	bne.s	.l0321a
	bsr.s	rad_to_deg_double
.l0321a:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCCOS of a single (mod_1ab).
; jsr $160c(a5): ARCCOS of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccos_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arccos_single
	tst.b	rad_mode(a5)
	bne.s	.l03230
	bsr.s	rad_to_deg_single
.l03230:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by 180/pi (radians -> degrees).
; Piece $1ac of the library (needs mod_16e)
;------------------------------------------------------------------------------
rad_to_deg_double:
	move.l	#$e52ee0d3,d2                   ; 180/pi
	move.l	#$1e0fbdc2,d5
	moveq	#12,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by 180/pi.
; Piece $1ad of the library (needs mod_16d)
;------------------------------------------------------------------------------
rad_to_deg_single:
	move.l	#$e52ee0d3,d2
	moveq	#12,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; ATN of a double (mod_1ae), result in degrees unless RAD.
; jsr $1610(a5): ATN of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_atn_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_atn_double
	tst.b	rad_mode(a5)
	bne.s	.l03264
	bsr.s	rad_to_deg_double
.l03264:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ATN of a single (mod_1af).
; jsr $1614(a5): ATN of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_atn_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_atn_single
	tst.b	rad_mode(a5)
	bne.s	.l0327a
	bsr.s	rad_to_deg_single
.l0327a:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCCOT of a double (mod_1b0).
; jsr $1618(a5): ARCCOT of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccot_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arccot_double
	tst.b	rad_mode(a5)
	bne.s	.l03290
	bsr.s	rad_to_deg_double
.l03290:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCCOT of a single (mod_1b1).
; jsr $161c(a5): ARCCOT of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccot_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arccot_single
	tst.b	rad_mode(a5)
	bne.s	.l032a6
	bsr.s	rad_to_deg_single
.l032a6:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SINH of a double (d0/d1/d4).
; jsr $1620(a5): SINH of a double d0/d1/d4
;------------------------------------------------------------------------------
rt_sinh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_sinh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SINH of a single (d0/d1).
; jsr $1624(a5): SINH of a single d0/d1
;------------------------------------------------------------------------------
rt_sinh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_sinh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COSH of a double (d0/d1/d4).
; jsr $1628(a5): COSH of a double
;------------------------------------------------------------------------------
rt_cosh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_cosh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COSH of a single (d0/d1).
; jsr $162c(a5): COSH of a single
;------------------------------------------------------------------------------
rt_cosh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_cosh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; TANH of a double (d0/d1/d4).
; jsr $1630(a5): TANH of a double
;------------------------------------------------------------------------------
rt_tanh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_tanh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; TANH of a single (d0/d1).
; jsr $1634(a5): TANH of a single
;------------------------------------------------------------------------------
rt_tanh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_tanh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COTH of a double (d0/d1/d4).
; jsr $1638(a5): COTH of a double
;------------------------------------------------------------------------------
rt_coth_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_coth_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COTH of a single (d0/d1).
; jsr $163c(a5): COTH of a single
;------------------------------------------------------------------------------
rt_coth_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_coth_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SECH of a double (d0/d1/d4).
; jsr $1640(a5): SECH of a double
;------------------------------------------------------------------------------
rt_sech_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_sech_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SECH of a single (d0/d1).
; jsr $1644(a5): SECH of a single
;------------------------------------------------------------------------------
rt_sech_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_sech_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COSECH of a double (d0/d1/d4).
; jsr $1648(a5): COSECH of a double
;------------------------------------------------------------------------------
rt_cosech_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_csch_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COSECH of a single (d0/d1).
; jsr $164c(a5): COSECH of a single
;------------------------------------------------------------------------------
rt_cosech_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_csch_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARSINH of a double (d0/d1/d4).
; jsr $1650(a5): ARSINH of a double
;------------------------------------------------------------------------------
rt_arsinh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arsinh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARSINH of a single (d0/d1).
; jsr $1654(a5): ARSINH of a single
;------------------------------------------------------------------------------
rt_arsinh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arsinh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARTANH of a double (d0/d1/d4).
; jsr $1658(a5): ARTANH of a double
;------------------------------------------------------------------------------
rt_artanh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_artanh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARTANH of a single (d0/d1).
; jsr $165c(a5): ARTANH of a single
;------------------------------------------------------------------------------
rt_artanh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_artanh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; jsr $1678(a5): MODE "x" for the character set/keyboard: country code into $10ea(a5) (mode_country).
; jsr $1678(a5): MODE for the printer: looks up the country name d0/d1 and stores its index in the printer translation
; word (national characters sent as ESC R n + ASCII)
;------------------------------------------------------------------------------
rt_mode_lprint:
	lea	char_country(a5),a1
	bra.w	mode_country

;------------------------------------------------------------------------------
; Not implemented in this library (illegal).
; jsr $167c(a5): MAT a = b * INV(c) on square matrices: copies c to a temporary, inverts it (rt_mat_inv) and multiplies
; (rt_mat_mul); mismatch -> ERROR 5 (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_div:
	illegal

;------------------------------------------------------------------------------
; CLEAR n,m: d0 >= 0 sets the memory left to the system ($d2(a5)), d1 >= 0 the stack size (+$400, at
; least $600); then CLEAR, frees and re-allocates the runtime memory and CLEARs again.
; jsr $1680(a5): CLEAR mem, stack: d0 >= 0 sets the memory left to the system, d1 >= 0 the stack size (-1: left out);
; CLEARs and re-allocates stack and string area
;------------------------------------------------------------------------------
rt_clear_mem:
	move.l	(sp)+,prompt_shown(a5)
	tst.l	d0
	bmi.s	.l033a2
	move.l	d0,mem_reserve(a5)
.l033a2:
	tst.l	d1
	bmi.s	.l033b8
	movea.w	#$200,a0
	cmp.l	a0,d1
	bcc.s	.l033b0
	move.l	a0,d1
.l033b0:
	add.l	a0,d1
	add.l	a0,d1
	move.l	d1,stack_size(a5)
.l033b8:
	bsr.w	rt_clear
	bsr.w	free_runtime_memory
	bsr.w	init_alloc_memory
	move.l	prompt_shown(a5),-(sp)
	bra.w	rt_clear

;------------------------------------------------------------------------------
; READ: jumps to the current DATA pointer $348(a5) (the DATA code stores the next value and updates it).
; jsr $1684(a5): READ: jumps to the DATA pointer (the DATA code stores the next value and advances the pointer)
;------------------------------------------------------------------------------
rt_read:
	movea.l	data_ptr(a5),a0
	jmp	(a0)

;------------------------------------------------------------------------------
; MOUSEON: decrements the Line-A hide count; shows the mouse (Line-A $a009) when it reaches 1.
; jsr $1688(a5): MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
;------------------------------------------------------------------------------
rt_mouseon:
	movea.l	mouse_buttons_ptr(a5),a0
	addq.l	#4,a0
	move.w	(a0),d0
	beq.s	.l033e2
	subq.w	#1,d0
	beq.s	.l033e4
	move.w	d0,(a0)
.l033e2:
	rts
.l033e4:
	move.w	sr,d3
	tst.b	$44c.w                          ; sshiftmd
	beq.s	.l033f0
	move.w	#$2700,sr
.l033f0:
	dc.w	$a009                           ; Line-A Show mouse
	move.w	d3,sr
	rts

;------------------------------------------------------------------------------
; MOUSEOFF: hides the mouse (Line-A $a00a) or increments the hide count.
; jsr $168c(a5): MOUSEOFF: hides the mouse (or increments the hide count)
;------------------------------------------------------------------------------
rt_mouseoff:
	movea.l	mouse_buttons_ptr(a5),a0
	addq.l	#4,a0
	tst.w	(a0)
	beq.s	.l03404
	addq.w	#1,(a0)
	rts
.l03404:
	move.w	sr,d3
	tst.b	$44c.w                          ; sshiftmd
	beq.s	.l03410
	move.w	#$2700,sr
.l03410:
	dc.w	$a00a                           ; Line-A Hide mouse
	move.w	d3,sr
	rts

;------------------------------------------------------------------------------
; GEMDOS call: trap #1 with the parameters on the caller's stack (events disabled meanwhile; d1-d2/a0-a2
; kept). Out: d0 with the flags set (negative = error).
; jsr $1690(a5): GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with
; flags set
;------------------------------------------------------------------------------
rt_gemdos:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#1                              ; GEMDOS

;------------------------------------------------------------------------------
; Common return of the trap wrappers: restores d1-d2/a0-a2 and the return address, re-enables events
; (running pending ones), tst.l d0.
; Piece $1c3 of the library
;------------------------------------------------------------------------------
trap_return:
	move.l	(a5)+,-(sp)
	movem.l	8(a5),d1-d2/a0-a2
	addq.b	#1,events_disabled(a5)
	bne.s	.l03436
	bsr.w	event_check_trace
.l03436:
	tst.l	d0
	rts

;------------------------------------------------------------------------------
; BIOS call: trap #13 with the parameters on the stack (as rt_bios).
; jsr $1694(a5): BIOS call (trap #13) with the parameters on the caller's stack; out d0 with flags set
;------------------------------------------------------------------------------
rt_bios:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#13                             ; BIOS
	bra.s	trap_return

;------------------------------------------------------------------------------
; XBIOS call: trap #14 with the parameters on the stack (as rt_bios).
; jsr $1698(a5): XBIOS call (trap #14) with the parameters on the caller's stack; out d0 with flags set
;------------------------------------------------------------------------------
rt_xbios:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#14                             ; XBIOS
	bra.s	trap_return

;------------------------------------------------------------------------------
; Copies the string d0/d1 to (a3) as a C string (NUL-terminated). Length >= 64 -> ERROR 15.
;------------------------------------------------------------------------------
copy_cstring:
	cmpi.w	#$40,d1
	bcc.w	err_string_too_long
	movea.l	d0,a2
.l03464:
	move.b	(a2)+,(a3)+
	dbra	d1,.l03464
	clr.b	-(a3)
	rts

;------------------------------------------------------------------------------
; FILESELECT: AES fsel_input with the path (string variable a0) and name (a1) copied to $55e/$59e(a5);
; writes the results back into the variables. Out: d0 = the exit button (0 = Cancel). Empty path ->
; ERROR 5.
; jsr $169c(a5): FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 =
; exit button (0 = Cancel)
;------------------------------------------------------------------------------
rt_fileselect:
	movem.l	a0-a1/a3-a4,-(sp)
	lea	path_buffer(a5),a3
	move.l	(a0)+,d0
	move.w	(a0)+,d1
	beq.w	err_illegal_function_call_2
	bsr.s	copy_cstring
	lea	fsel_name(a5),a3
	move.l	(a1)+,d0
	move.w	(a1)+,d1
	bsr.s	copy_cstring
	lea	path_buffer(a5),a4
	move.l	a4,aes_addrin(a5)
	lea	fsel_name(a5),a4
	move.l	a4,$514(a5)
	moveq	#2,d0
	move.l	d0,aes_control_counts(a5)
	swap	d0
	move.l	d0,$4c4(a5)
	moveq	#90,d0                          ; fsel_input
	bsr.s	aes_call
	movem.l	(sp)+,a0/a2
	lea	fsel_name(a5),a3
	bsr.s	cstring_to_var
	movea.l	a0,a2
	lea	path_buffer(a5),a3
	bsr.s	cstring_to_var
	moveq	#0,d0
	movea.l	$4f2.w,a0                       ; _sysbase, TOS >= 1.04: fsel_exinput style return
	cmpi.w	#$104,2(a0)
	bcs.s	.l034d0
	tst.w	aes_intout(a5)
	beq.s	.l034d4
.l034d0:
	move.w	$51c(a5),d0
.l034d4:
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Stores the C string at a3 in the string variable a2 (rt_a_string_variable).
;------------------------------------------------------------------------------
cstring_to_var:
	move.l	a3,d0
.l034dc:
	tst.b	(a3)+
	bne.s	.l034dc
	move.l	a3,d1
	subq.w	#1,d1
	sub.w	d0,d1
	bra.w	rt_string_assign

;------------------------------------------------------------------------------
; AES call d0 (opcode): builds the parameter block at $4a6(a5) (control $4be, global $4de, intin $4fc,
; intout $51a, addrin $510, addrout $52e) and calls trap #2 with d0 = 200, events disabled.
; Piece $1c4 of the library (needs mod_150, mod_1eb)
;------------------------------------------------------------------------------
aes_call:
	lea	gem_pb(a5),a1
	move.l	a1,d1
	lea	aes_control(a5),a0
	move.l	a0,(a1)+
	move.w	d0,(a0)
	lea	input_line(a5),a0
	move.l	a0,(a1)+
	addq.l	#4,a0
	move.w	ap_id(a5),(a0)+
	clr.l	(a0)+
	lea	aes_intin(a5),a0
	move.l	a0,(a1)+
	lea	aes_intout(a5),a0
	move.l	a0,(a1)+
	lea	aes_addrin(a5),a0
	move.l	a0,(a1)+
	lea	aes_addrout(a5),a0
	move.l	a0,(a1)+
	move.w	#$c8,d0                         ; AES magic $c8

;------------------------------------------------------------------------------
; Disables events before the trap #2.
;------------------------------------------------------------------------------
gem_trap_disable_events:
	subq.b	#1,events_disabled(a5)

;------------------------------------------------------------------------------
; trap #2 (AES/VDI) with usp set to the area below $10e8(a5).
; Piece $1eb of the library
;------------------------------------------------------------------------------
gem_trap:
	lea	date_mode(a5),a0
	move.l	a0,usp
	trap	#2                              ; AES/VDI

;------------------------------------------------------------------------------
; Re-enables events after the trap #2 (running pending ones).
;------------------------------------------------------------------------------
gem_trap_enable_events:
	addq.b	#1,events_disabled(a5)
	beq.w	event_check_trace

;------------------------------------------------------------------------------
; rts.
;------------------------------------------------------------------------------
gem_trap_rts:
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 to (a1) as a C string and appends '.PRG' when it has no extension.
; Length >= 120 -> ERROR 15.
; Piece $180 of the library (needs mod_161)
;------------------------------------------------------------------------------
make_prg_name:
	move.l	a1,-(sp)
	movea.l	d0,a0
	cmpi.w	#$78,d1
	bcc.w	err_string_too_long
	sf	d2
	moveq	#46,d3
	bra.s	.l0355c
.l0354a:
	move.b	(a0)+,d0
	move.b	d0,(a1)+
	cmpi.b	#$5c,d0
	bne.s	.l03556
	sf	d2
.l03556:
	cmp.b	d3,d0
	bne.s	.l0355c
	st	d2
.l0355c:
	dbra	d1,.l0354a
	tst.b	d2
	bne.s	.l03572
	move.b	d3,(a1)+
	move.b	#$50,(a1)+
	move.b	#$52,(a1)+
	move.b	#$47,(a1)+
.l03572:
	clr.b	(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 to $4de(a5) as a C string (sub_03574).
; Piece $1ed of the library (needs mod_161)
;------------------------------------------------------------------------------
name_to_buffer:
	lea	input_line(a5),a1

;------------------------------------------------------------------------------
; Copies the string d0/d1 to (a1) as a C string. Length >= 124 -> ERROR 15.
;------------------------------------------------------------------------------
copy_name_cstring:
	move.l	a1,-(sp)
	movea.l	d0,a0
	cmpi.w	#$7c,d1
	bcc.w	err_string_too_long
.l03588:
	move.b	(a0)+,(a1)+
	dbra	d1,.l03588
	clr.b	-(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; OPEN mode,#channel,name,reclen: d1 = mode letter, d0 = channel (1-16), d2/d3 = name, d4 = record
; length. Dispatches on the mode: I input, O output, A append, U update, R random, P/V/C/M devices,
; K keyboard, F FIELD...; other -> ERROR 54.
; jsr $16a0(a5): OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left
; out); unknown mode -> ERROR 54
;------------------------------------------------------------------------------
rt_open:
	bsr.w	str_garbage_collect
	move.l	a3,-(sp)
	andi.w	#$df,d1
	subq.w	#1,d0
	andi.w	#$f,d0
	lea	chan_column(a5),a3
	clr.b	0(a3,d0.w)
	lea	channel_table(a5),a3
	asl.w	#4,d0
	adda.w	d0,a3
	lea	input_line(a5),a1
	movea.l	d2,a0
	cmpi.w	#$7c,d3
	bcc.w	err_string_too_long
	bra.s	.l035c6
.l035c4:
	move.b	(a0)+,(a1)+
.l035c6:
	dbra	d3,.l035c4
	clr.b	(a1)
	lea	input_line(a5),a1
	cmpi.w	#$49,d1                         ; 'I'
	beq.w	open_input
	cmpi.w	#$4f,d1                         ; 'O'
	beq.w	open_output

;------------------------------------------------------------------------------
; OPEN: modes 'A' (append), 'U' (update) and 'R' (random).
; Piece $1c5 of the library (needs rt_mouseon, mod_182, mod_14c, mod_14d, mod_1fb, mod_1f7)
;------------------------------------------------------------------------------
open_mode_a_u_r:
	cmpi.w	#$41,d1
	beq.w	open_append
	cmpi.w	#$55,d1
	beq.w	open_update
	cmpi.w	#$52,d1
	beq.w	open_random

;------------------------------------------------------------------------------
; OPEN: modes 'P', 'V', 'C', 'M' (devices), 'K' (keyboard), 'F'; other -> ERROR 54 (Bad file mode).
; Piece $1c6 of the library (needs mod_1ec)
;------------------------------------------------------------------------------
open_mode_devices:
	cmpi.w	#$50,d1
	beq.w	open_device
	cmpi.w	#$56,d1
	beq.w	open_device
	cmpi.w	#$43,d1
	beq.w	open_device
	cmpi.w	#$4d,d1
	beq.w	open_device
	cmpi.w	#$4b,d1
	beq.w	open_keyboard
	cmpi.w	#$46,d1
	beq.w	open_dir_search
	moveq	#54,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Allocates the buffer of channel a3 ($c(a3) bytes, even) at the bottom of the arrays area (mod_1e7);
; stores its address at 8(a3).
;------------------------------------------------------------------------------
alloc_channel_buffer:
	moveq	#0,d4
	move.w	$c(a3),d4
	move.l	heap_ptr4(a5),d0
	movea.l	d0,a4
	addq.w	#1,d4
	andi.w	#$fffe,d4
	bsr.w	str_heap_shift
	move.l	d0,8(a3)
	rts

;------------------------------------------------------------------------------
; OPEN checks: channel already open -> ERROR 55 (mod_1ec); empty file name -> ERROR 22.
;------------------------------------------------------------------------------
open_check_channel:
	tst.w	(a3)
	bne.w	err_file_already_open
	tst.b	(a1)
	beq.s	.l03656
	rts
.l03656:
	moveq	#22,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; OPEN "I": Fopen for reading; channel record: handle, mode, record 1, buffer $400 bytes (empty).
;------------------------------------------------------------------------------
open_input:
	bsr.s	open_check_channel
	bsr.w	open_file_read
	move.w	d1,2(a3)
	move.w	d0,(a3)
	moveq	#1,d1
	move.l	d1,4(a3)
	move.l	#$4000400,$c(a3)
	bsr.s	alloc_channel_buffer
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "A": Fopen read/write, buffer $400 bytes, Fseek to the end of the file; the channel then works as
; an 'O' channel.
;------------------------------------------------------------------------------
open_append:
	moveq	#79,d1
	bsr.s	open_check_channel
	move.w	#$1,-(sp)
	move.l	a1,-(sp)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	move.w	d1,2(a3)
	move.w	d0,(a3)
	moveq	#1,d1
	move.l	d1,4(a3)
	move.l	#$4000000,$c(a3)
	bsr.s	alloc_channel_buffer
	move.w	#$2,-(sp)
	move.w	(a3),-(sp)
	pea	$ffffffff.w
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$12(sp),sp
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "O": creates the file (mod_1ee: Fdelete + Fcreate); buffer $400 bytes.
;------------------------------------------------------------------------------
open_output:
	bsr.s	open_check_channel
	bsr.w	create_file
	move.w	d1,2(a3)
	move.w	d0,(a3)
	moveq	#1,d1
	move.l	d1,4(a3)
	move.l	#$4000000,$c(a3)
	bsr.w	alloc_channel_buffer
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "U": as 'R' with record length 0.
;------------------------------------------------------------------------------
open_update:
	moveq	#0,d4
	moveq	#82,d1

;------------------------------------------------------------------------------
; OPEN "R" (and U): Fopen read/write, creating the file when not found (-33); record length d4, record
; buffer allocated.
;------------------------------------------------------------------------------
open_random:
	bsr.w	open_check_channel
	move.w	#$2,-(sp)
	move.l	a1,-(sp)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	addq.l	#8,sp
	bpl.s	.l0371c
	moveq	#-33,d2                         ; file not found: create it
	cmp.l	d2,d0
	bne.w	err_tos
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
.l0371c:
	move.w	d0,(a3)
	move.w	d1,2(a3)
	moveq	#1,d1
	move.l	d1,4(a3)
	clr.w	$e(a3)
	move.w	d4,$c(a3)
	bsr.w	alloc_channel_buffer
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "F": directory search channel: Fsetdta($374(a5)), Fsfirst(name); mode 'FR', 44-byte buffer
; receiving the DTA (empty when no file matches).
;------------------------------------------------------------------------------
open_dir_search:
	pea	dta(a5)
	move.w	#$1a,-(sp)                      ; Fsetdta
	bsr.w	rt_gemdos
	addq.l	#6,sp
	tst.w	(a3)
	bne.w	err_file_already_open
	move.l	#$46527878,2(a3)                ; mode 'FRxx'
	move.w	#$2,(a3)
	move.l	#$2c0000,$c(a3)
	move.w	d4,-(sp)
	bsr.w	alloc_channel_buffer
	move.l	a1,-(sp)
	move.w	#$4e,-(sp)                      ; Fsfirst
	bsr.w	rt_gemdos
	bpl.s	.l03780
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
	not.w	$e(a3)
	moveq	#0,d0
.l03780:
	addq.l	#8,sp

;------------------------------------------------------------------------------
; Copies the 44-byte DTA at $374(a5) into the channel buffer.
;------------------------------------------------------------------------------
copy_dta_to_buffer:
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l0378c:
	move.l	(a1)+,(a0)+
	dbra	d0,.l0378c
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "K": counts a keyboard peek user ($33c(a5)), then as a device channel.
;------------------------------------------------------------------------------
open_keyboard:
	addq.b	#1,ikbd_peek_flag(a5)

;------------------------------------------------------------------------------
; OPEN of a device channel (P, V, C, M, K): marks the record used (handle 1) with the mode letter.
; Already open -> ERROR 55.
;------------------------------------------------------------------------------
open_device:
	tst.w	(a3)
	bne.w	err_file_already_open
	addq.w	#1,(a3)
	move.w	d1,2(a3)
	clr.l	$c(a3)
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; FIELD #n: selects channel d0 for the FIELD items that follow ($b2 = channel-1, $b4 = offset).
; jsr $16a4(a5): FIELD #channel d0: starts the FIELD items that follow (offset 0)
;------------------------------------------------------------------------------
rt_field_channel:
	subq.w	#1,d0
	moveq	#15,d1
	and.l	d1,d0
	move.l	d0,field_channel(a5)
	rts

;------------------------------------------------------------------------------
; FIELD item: d1 bytes AS the string variable a0: points the variable at the channel's record buffer
; (flag byte -4 set, descriptor = channel, offset) and advances the FIELD offset.
; jsr $16a8(a5): FIELD item: d1 bytes AS the string variable a0 (becomes a FIELD string into the channel's record
; buffer)
;------------------------------------------------------------------------------
rt_field_item:
	move.w	d1,-(sp)
	move.l	a5,d0
	movea.l	a5,a2
	move.w	$b4(a5),(a2)+
	clr.w	(a2)+
	move.w	field_channel(a5),(a2)
	moveq	#6,d1
	movea.l	a0,a2
	bsr.w	rt_string_assign
	movea.l	(a0)+,a1
	st	-$4(a1)
	move.w	(sp)+,d0
	add.w	d0,field_channel(a5)
	move.w	d0,(a0)
	rts

;------------------------------------------------------------------------------
; FIELD item without a variable: skips d1 bytes of the record.
; jsr $16ac(a5): FIELD item of a size alone (d1), no variable: skips d1 bytes of the record
;------------------------------------------------------------------------------
rt_field_skip:
	add.w	d1,field_channel(a5)
	rts

;------------------------------------------------------------------------------
; GET #n,record: d0 = channel, d1 = record number; reads the record into the channel buffer
; (sub_03868 seeks). For an OPEN "F" channel reads the next directory entry (Fsnext) into the buffer.
; Not open -> ERROR 56, not 'R' -> ERROR 54, record < 1 -> ERROR 5.
; jsr $16b0(a5): GET #channel d0, record d1: reads the record into the channel buffer (OPEN "F" channel: next directory
; entry); not open -> ERROR 56, not random -> ERROR 54
;------------------------------------------------------------------------------
rt_get_record:
	move.l	a3,-(sp)
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	tst.w	(a3)
	beq.w	err_file_not_open
	cmpi.w	#$4652,2(a3)
	beq.s	.l03830
	bsr.s	seek_record
	move.l	a0,-(sp)
	move.w	$c(a3),-(sp)
	clr.w	-(sp)
	move.w	(a3),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
	move.w	$c(a3),d1
	sub.w	d0,d1
	move.w	d1,$e(a3)
	movea.l	(sp)+,a3
	rts
.l03830:
	tst.w	$e(a3)
	bne.s	.l03868
	tst.w	4(a3)
	bne.s	.l03868
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l03846:
	move.l	(a0)+,(a1)+
	dbra	d0,.l03846
	move.w	#$4f,-(sp)                      ; Fsnext
	bsr.w	rt_gemdos
	bpl.s	.l03862
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	not.w	$e(a3)
.l03862:
	addq.l	#2,sp
	bra.w	copy_dta_to_buffer
.l03868:
	clr.w	4(a3)
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Seeks to record d1 (1-based) of the random file a3 (Fseek (d1-1)*reclen); a position past the end
; seeks to the end. Out: d3 = bytes missing up to the record, a0 = record buffer.
;------------------------------------------------------------------------------
seek_record:
	cmpi.w	#$52,2(a3)
	bne.w	err_bad_file_mode
	subq.l	#1,d1
	bmi.w	err_illegal_function_call_2
	move.l	d1,4(a3)
	move.w	d1,d0
	swap	d1
	mulu.w	$c(a3),d1
	swap	d1
	clr.w	d1
	mulu.w	$c(a3),d0
	add.l	d1,d0
	bmi.w	err_illegal_function_call_2
	move.l	d0,-(sp)
	clr.w	-(sp)
	move.w	(a3),-(sp)
	move.l	d0,-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bpl.s	.l038c6
	moveq	#-64,d1
	cmp.l	d1,d0
	bne.w	err_tos
	addq.l	#8,sp
	move.w	#$2,(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
.l038c6:
	lea	$a(sp),sp
	move.l	(sp)+,d3
	sub.l	d0,d3
	movea.l	8(a3),a0
	rts

;------------------------------------------------------------------------------
; PUT #n,record: seeks to record d1 (extending the file up to it in $70000-byte pieces) and writes the
; record buffer with Fwrite (mod_1fb).
; jsr $16b4(a5): PUT #channel d0, record d1: writes the channel buffer as record d1 (extending the file up to it first)
;------------------------------------------------------------------------------
rt_put_record:
	move.l	a3,-(sp)
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	tst.w	(a3)
	beq.w	err_file_not_open
	bsr.s	seek_record
.l038ec:
	tst.l	d3
	beq.s	.l03918
	pea	$1000.w                         ; fill from address $1000 (any data)
	move.l	d3,d0
	cmpi.l	#$70000,d0
	bcs.s	.l03904
	move.l	#$70000,d0
.l03904:
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	sub.l	d0,d3
	bra.s	.l038ec
.l03918:
	move.l	a0,-(sp)
	move.w	$c(a3),-(sp)
	clr.w	-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	clr.w	$e(a3)
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Creates the file named at a1: Fdelete (file not found is fine), then Fcreate. Out: d0 = handle.
; Errors -> mod_182.
; Piece $1ee of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
create_file:
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bpl.s	.l0394c
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
.l0394c:
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fopen(a1, 0) (read). Out: d0 = handle. Error -> mod_182.
; Piece $181 of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
open_file_read:
	clr.w	-(sp)

;------------------------------------------------------------------------------
; Fopen(a1, mode on the stack). Error -> mod_182.
;------------------------------------------------------------------------------
open_file_mode:
	move.l	a1,-(sp)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fcloses the file $2e0(a5) and clears it.
; Piece $183 of the library (needs rt_mouseon)
;------------------------------------------------------------------------------
close_load_file:
	move.w	load_handle(a5),-(sp)
	move.w	#$3e,-(sp)
	bsr.w	rt_gemdos
	addq.l	#4,sp
	clr.w	load_handle(a5)
	rts

;------------------------------------------------------------------------------
; BLOAD name,address: d0/d1 = name, d2 = address; Fopen, Fread up to 4 MB, Fclose.
; jsr $16b8(a5): BLOAD name d0/d1, address d2: reads the whole file to the address
;------------------------------------------------------------------------------
rt_bload:
	bsr.w	name_to_buffer
	bsr.s	open_file_read
	move.w	d0,load_handle(a5)
	move.l	d2,-(sp)
	move.l	#$400000,-(sp)                  ; read at most 4 MB
	move.w	d0,-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$c(sp),sp
	bra.s	close_load_file

;------------------------------------------------------------------------------
; BSAVE name,address,length: d2 = address, d3 = length; Fcreate, Fwrite (mod_1fb), Fclose.
; jsr $16bc(a5): BSAVE name d0/d1, address d2, length d3: writes the memory block to the file
;------------------------------------------------------------------------------
rt_bsave:
	bsr.w	name_to_buffer
	bsr.s	create_file
	move.w	d0,load_handle(a5)
	move.l	d2,-(sp)
	move.l	d3,-(sp)
	move.w	d0,-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	bmi.w	err_tos
	lea	$c(sp),sp
	bra.s	close_load_file

;------------------------------------------------------------------------------
; SCREEN n,address,mode: d1 = screen number (0-2; others ERROR 5), d0 = new screen address (rounded
; to 256), d2 = mode bits; sets _v_bas_ad to the screen and selects it (mod_143_part13).
; jsr $16c0(a5): SCREEN a,b,c (d1 = screen number, d0 = address, d2 = mode; 0 for those left out): sets up/selects the
; logical or physical screen
;------------------------------------------------------------------------------
rt_screen:
	move.w	d1,-(sp)
	lea	screen0_base(a5),a0
	cmpi.w	#$3,d1
	bcc.w	err_illegal_function_call_2
	mulu.w	#$1e,d1
	adda.w	d1,a0
	tst.l	d0
	beq.s	.l039fa
	addi.l	#$ff,d0
	andi.l	#$ffff00,d0
	tst.w	d1
	beq.s	.l039fa
	move.l	d0,(a0)
.l039fa:
	move.l	(a0),d0
	move.l	d0,$44e.w                       ; _v_bas_ad
	moveq	#1,d1
	cmp.w	-(a0),d1
	bcs.s	.l03a10
	tst.w	d2
	beq.s	.l03a10
	lsr.w	#2,d2
	and.w	d1,d2
	move.w	d2,(a0)
.l03a10:
	move.w	(sp)+,d0
	bra.w	screen_select

;------------------------------------------------------------------------------
; SORT a(n) (no TO): sorts the array a0 (element type d0), at most d4 elements; ascending.
; jsr $16c4(a5): SORT a(n): sorts the one-dimensional array a0 (element type d0), d4 elements, ascending
;------------------------------------------------------------------------------
rt_sort_asc:
	moveq	#0,d2
	bra.s	sort_no_index

;------------------------------------------------------------------------------
; SORT DESC a(n) (no TO): as rt_sort_asc_a with the descending compare routines.
; jsr $16c8(a5): SORT DESC a(n): sorts the array a0 (type d0), d4 elements, descending
;------------------------------------------------------------------------------
rt_sort_desc:
	moveq	#12,d2

;------------------------------------------------------------------------------
; SORT without an index array: d3 = -1, swap routines dat_03e02.
;------------------------------------------------------------------------------
sort_no_index:
	movem.l	d6-d7/a3-a4,-(sp)
	moveq	#-1,d3
	lea	sort_swap_routines(pc),a3
	bra.s	sort_setup

;------------------------------------------------------------------------------
; SORT a(n) TO b(0): sorts a0 and moves the index array a1 (type d1) along; ascending.
; jsr $16cc(a5): SORT a(n) TO b(0): sorts a0 ascending, moving the index array a1 (type d1) along
;------------------------------------------------------------------------------
rt_sort_asc_to:
	moveq	#0,d2
	bra.s	sort_with_index

;------------------------------------------------------------------------------
; SORT DESC a(n) TO b(0): as rt_sort_asc_a_3, descending.
; jsr $16d0(a5): SORT DESC a(n) TO b(0): sorts a0 descending, moving the index array a1 along
;------------------------------------------------------------------------------
rt_sort_desc_to:
	moveq	#12,d2

;------------------------------------------------------------------------------
; SORT with an index array: limits by its size, sets the swap routine for both arrays (dat_03df2,
; dat_03b82 by type of b).
;------------------------------------------------------------------------------
sort_with_index:
	movem.l	d6-d7/a3-a4,-(sp)
	move.l	-$4(a1),d3
	lea	sort_swap_with_index(pc),a3
	lea	sort_element_table(pc),a4
	ext.w	d1
	add.w	d1,d1
	adda.w	0(a4,d1.w),a4
	move.l	a4,(a5)

;------------------------------------------------------------------------------
; SORT common setup: picks the element routines by type (dat_03b82) and the compare routine (dat_03b6a
; + d2), count = min(sizes, d4) - 1, saves d0/d1/sp at 4(a5) and runs the sort (sub_03aa0).
;------------------------------------------------------------------------------
sort_setup:
	ext.w	d0
	lea	sort_element_table(pc),a2
	add.w	d0,d0
	adda.w	0(a2,d0.w),a2
	move.l	-$4(a0),d1
	cmp.l	d1,d3
	bcc.s	.l03a5e
	move.l	d3,d1
.l03a5e:
	tst.l	d4
	beq.s	.l03a68
	cmp.l	d1,d4
	bcc.s	.l03a68
	move.l	d4,d1
.l03a68:
	subq.l	#1,d1
	exg	a3,a0
	movea.l	a1,a4
	lea	sort_compare_table(pc),a1
	add.w	d2,d0
	adda.w	0(a1,d0.w),a1
	moveq	#0,d0
	movem.l	d0-d1/sp,4(a5)
	bsr.s	quicksort
	bra.s	sort_done

;------------------------------------------------------------------------------
; Fallback bubble sort pass loop over the elements (compare a1, swap a0) between d0 and d1.
;------------------------------------------------------------------------------
sort_bubble:
	movem.l	4(a5),d0-d1/sp
.l03a8a:
	move.l	d0,d2
.l03a8c:
	move.l	d2,d4
	addq.l	#1,d2
	move.l	d2,d5
	jsr	(a1)
	bcc.s	.l03a98
	jsr	(a0)
.l03a98:
	cmp.l	d1,d2
	bcs.s	.l03a8c
	subq.l	#1,d1
	cmp.l	d1,d0
	bcs.s	.l03a8a

;------------------------------------------------------------------------------
; SORT exit: restores d6/d7/a3/a4.
;------------------------------------------------------------------------------
sort_done:
	movem.l	(sp)+,d6-d7/a3-a4

;------------------------------------------------------------------------------
; rts.
;------------------------------------------------------------------------------
sort_rts:
	rts

;------------------------------------------------------------------------------
; Recursive quicksort of the elements d0..d1 (median of three pivot) using the compare routine a1
; (carry = out of order for elements d4/d5) and the swap routine a0; when the stack gets below the limit
; $74(a5) it falls back to sort_bubble.
;------------------------------------------------------------------------------
quicksort:
	cmp.l	d1,d0
	bcc.s	sort_rts
	cmpa.l	stack_limit(a5),sp
	bcs.s	sort_bubble
	move.l	d0,d4
	move.l	d1,d5
	jsr	(a1)
	bcc.s	.l03abc
	jsr	(a0)
.l03abc:
	move.l	d0,d2
	move.l	d1,d3
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	sort_rts
	subq.l	#1,d2
	move.l	d0,d4
	add.l	d1,d4
	lsr.l	#1,d4
	move.l	d1,d5
	jsr	(a1)
	bcc.s	.l03ad8
	jsr	(a0)
	bra.s	.l03af0
.l03ad8:
	move.l	d4,d5
	move.l	d0,d4
	jsr	(a1)
	bcc.s	.l03ae2
	jsr	(a0)
.l03ae2:
	move.l	d5,d4
	bra.s	.l03af0
.l03ae6:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
	move.l	d5,d4
.l03af0:
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03b48
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03ae6
	cmp.l	d3,d4
	beq.s	.l03ae6
	move.l	d4,d5
	move.l	d2,d4
	addq.l	#1,d2
	jsr	(a1)
	bcc.s	.l03b20
	move.l	d4,d2
	move.l	d5,-(sp)
	move.l	d3,d5
	jsr	(a0)
	move.l	(sp)+,d5
	subq.l	#1,d3
	bra.s	.l03b20
.l03b18:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
.l03b20:
	move.l	d5,d4
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03b48
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03b18
	cmp.l	d3,d4
	beq.s	.l03b18
	move.l	d3,d5
	subq.l	#1,d3
	jsr	(a1)
	bcc.s	.l03af0
	move.l	d5,d3
	move.l	d4,-(sp)
	move.l	d2,d4
	jsr	(a0)
	move.l	(sp)+,d4
	addq.l	#1,d2
	bra.s	.l03af0
.l03b48:
	subq.l	#1,d2
	exg	d2,d4
	move.l	d3,d5
	jsr	(a1)
	bcc.s	.l03b5a
	jsr	(a0)
	add.l	d4,d5
	sub.l	d2,d5
	move.l	d5,d2
.l03b5a:
	move.l	d1,-(sp)
	move.l	d2,-(sp)
	move.l	d2,d1
	subq.l	#1,d2
	bsr.w	quicksort
	move.l	(sp)+,d0
	move.l	(sp)+,d1
	addq.l	#1,d0
	bra.w	quicksort
	dc.w	$018c

; Offsets (from here) of the SORT compare routines per element type: 6 ascending, then 6 descending.
sort_compare_table:
	dc.w	$00ce,$0068,$0022,$0042,$005e,$0144,$00ce,$0068
	dc.w	$0022,$0042,$005e,$0320

; Offsets of the SORT swap routines per element type, followed by the compare routines (long, word,
; byte, single, double, string) as raw code.
sort_element_table:
	dc.w	$02ee,$02c2,$0282,$029a,$02b2,$2c04,$2e05,$e586
	dc.w	$e587,$2c33,$6800,$2e33,$7800,$0686,$8000,$0000
	dc.w	$0687,$8000,$0000,$be86,$4e75,$2c04,$2e05,$dc86
	dc.w	$de87,$3c33,$6800,$3e33,$7800,$0646,$8000,$0647
	dc.w	$8000,$be46,$4e75,$1e33,$5800,$be33,$4800,$4e75
	dc.w	$48e7,$00c0,$2c04,$2e05,$dc86,$de87,$dc84,$de85
	dc.w	$dc86,$de87,$41f3,$6800,$43f3,$7800,$3c18,$3e19
	dc.w	$0646,$8000,$0647,$8000,$0806,$0000
	bne.s	.l03c18
	btst	#$0,d7
	bne.s	.l03c2c
	cmp.w	d6,d7
	bne.s	.l03c26
	move.l	(a1)+,d7
	cmp.l	(a0)+,d7
	bra.s	.l03c26
.l03c18:
	btst	#$0,d7
	beq.s	.l03c36
	cmp.w	d7,d6
	bne.s	.l03c26
	move.l	(a0)+,d7
	cmp.l	(a1)+,d7
.l03c26:
	movem.l	(sp)+,a0-a1
	rts
.l03c2c:
	move.w	#$ff,ccr
	movem.l	(sp)+,a0-a1
	rts
.l03c36:
	move.w	#$0,ccr
	movem.l	(sp)+,a0-a1
	rts
	movem.l	a0-a1,-(sp)
	move.l	d4,d6
	move.l	d5,d7
	asl.l	#2,d6
	asl.l	#2,d7
	add.l	d4,d6
	add.l	d5,d7
	add.l	d6,d6
	add.l	d7,d7
	lea	0(a3,d6.l),a0
	lea	0(a3,d7.l),a1
	move.w	(a0)+,d6
	move.w	(a1)+,d7
	addi.w	#$8000,d6
	addi.w	#$8000,d7
	btst	#$0,d6
	bne.s	.l03c86
	btst	#$0,d7
	bne.s	.l03ca2
	cmp.w	d6,d7
	bne.s	.l03c9c
	move.l	(a1)+,d7
	cmp.l	(a0)+,d7
	bne.s	.l03c9c
	move.l	(a1)+,d7
	move.l	(a0)+,d6
	cmp.l	d6,d7
	bra.s	.l03c9c
.l03c86:
	btst	#$0,d7
	beq.s	.l03cac
	cmp.w	d7,d6
	bne.s	.l03c9c
	move.l	(a0)+,d7
	cmp.l	(a1)+,d7
	bne.s	.l03c9c
	move.l	(a0)+,d7
	move.l	(a1)+,d6
	cmp.l	d6,d7
.l03c9c:
	movem.l	(sp)+,a0-a1
	rts
.l03ca2:
	move.w	#$ff,ccr
	movem.l	(sp)+,a0-a1
	rts
.l03cac:
	move.w	#$0,ccr
	movem.l	(sp)+,a0-a1
	rts
	movem.l	a0-a1,-(sp)
	move.l	d4,d6
	move.l	d5,d7
	add.l	d6,d6
	add.l	d7,d7
	add.l	d4,d6
	add.l	d5,d7
	add.l	d6,d6
	add.l	d7,d7
	movea.l	0(a3,d6.l),a0
	move.w	4(a3,d6.l),d6
	movea.l	0(a3,d7.l),a1
	move.w	4(a3,d7.l),-(sp)
	move.w	d6,d7
	swap	d7
	move.w	(sp)+,d7
	cmp.w	d6,d7
	bcc.s	.l03ce6
	move.w	d7,d6
.l03ce6:
	cmp.w	d6,d6
	bra.s	.l03cec
.l03cea:
	cmpm.b	(a0)+,(a1)+
.l03cec:
	dbne	d6,.l03cea
	bne.s	.l03cf8
	move.w	d7,d6
	swap	d7
	cmp.w	d7,d6
.l03cf8:
	movem.l	(sp)+,a0-a1
	rts
	movem.l	d0-d1/a0-a2,-(sp)
	move.l	d4,d6
	move.l	d5,d7
	add.l	d6,d6
	add.l	d7,d7
	add.l	d4,d6
	add.l	d5,d7
	add.l	d6,d6
	add.l	d7,d7
	movea.l	0(a3,d6.l),a0
	move.w	4(a3,d6.l),d6
	movea.l	0(a3,d7.l),a1
	move.w	4(a3,d7.l),d7
	moveq	#0,d0
	moveq	#0,d1

;------------------------------------------------------------------------------
; Alphabetical string compare (SORT of strings): next character of the first string, skipping the
; ignored ones.
;------------------------------------------------------------------------------
strcmp_alpha_loop:
	dbra	d6,strcmp_alpha_get_a

;------------------------------------------------------------------------------
; First string ended: result 'less or equal' (ccr = 0).
;------------------------------------------------------------------------------
strcmp_alpha_first_ended:
	move.w	#$0,ccr
	bra.s	strcmp_alpha_done

;------------------------------------------------------------------------------
; Gets the sort key of the next character of the first string.
;------------------------------------------------------------------------------
strcmp_alpha_get_a:
	move.b	(a0)+,d0
	bsr.s	char_sort_key
	beq.s	strcmp_alpha_loop

;------------------------------------------------------------------------------
; Gets the sort key of the next character of the second string; the second string ended: ccr = $ff.
;------------------------------------------------------------------------------
strcmp_alpha_get_b:
	dbra	d7,strcmp_alpha_compare
	move.w	#$ff,ccr

;------------------------------------------------------------------------------
; Alphabetical compare exit (restores d0-d1/a0-a2).
;------------------------------------------------------------------------------
strcmp_alpha_done:
	movem.l	(sp)+,d0-d1/a0-a2
	rts

;------------------------------------------------------------------------------
; Compares the sort keys of the two characters (two-letter keys for umlauts/sharp s).
;------------------------------------------------------------------------------
strcmp_alpha_compare:
	exg	d0,d1
	move.b	(a1)+,d0
	bsr.s	char_sort_key
	exg	d0,d1
	beq.s	strcmp_alpha_get_b
.l03d4e:
	cmp.b	d0,d1
	bne.s	strcmp_alpha_done
	lsr.w	#8,d1
	bne.s	.l03d5c
	lsr.w	#8,d0
	beq.s	strcmp_alpha_loop
	bra.s	strcmp_alpha_get_b
.l03d5c:
	lsr.w	#8,d0
	bne.s	.l03d4e
.l03d60:
	dbra	d6,.l03d66
	bra.s	strcmp_alpha_first_ended
.l03d66:
	move.b	(a0)+,d0
	bsr.s	char_sort_key
	beq.s	.l03d60
	bra.s	.l03d4e

;------------------------------------------------------------------------------
; Sort key of the character d0 for alphabetical SORT: letters case-insensitive (1-26), digits as
; themselves, accented letters via the table after it (umlauts as two letters, sharp s as 'SS'),
; space and others 0 (ignored).
;------------------------------------------------------------------------------
char_sort_key:
	cmpi.b	#$20,d0
	beq.s	.l03db4
	cmpi.b	#$30,d0
	bcs.s	.l03dbc
	cmpi.b	#$3a,d0
	bcs.s	.l03dba
	cmpi.b	#$41,d0
	bcs.s	.l03dbc
	cmpi.b	#$5b,d0
	bcs.s	.l03db4
	cmpi.b	#$61,d0
	bcs.s	.l03dbc
	cmpi.b	#$7b,d0
	bcs.s	.l03db4
	cmpi.b	#$39,d0
	bvc.s	.l03dbc
	move.b	strcmp_alpha_done+2(pc,d0.w),d0
	bpl.s	char_sort_key
	addi.w	#$541,d0
	cmpi.b	#$14,d0
	bne.s	.l03db2
	move.w	#$2020,d0
.l03db2:
	rts
.l03db4:
	andi.w	#$1f,d0
	addq.w	#1,d0
.l03dba:
	rts
.l03dbc:
	moveq	#0,d0
	rts
	dc.w	$43d5,$4541
	dc.b	$c1
	dc.b	'AACEEEIII'
	dc.w	$c141,$45c1,$c14f,$cf4f,$5555,$59cf,$d52e,$2e2e
	dc.b	$d3
	dc.b	'.AIOUNNAO........AOOO'
	dc.w	$cfcf,$4141,$4f00

; Swap routine used with an index array: swaps the elements (a2) and the index array entries (a4).
sort_swap_with_index:
	dc.w	$4e92,$2f0a,$c94b,$2455,$4e92,$c94b,$245f,$4e75

; Swap routines (raw code) for the SORT element types: long, word, byte, single, double, string
; descriptor (fixing the strings' back pointers).
sort_swap_routines:
	dc.w	$4ed2,$2c04,$2e05,$e586,$e587,$2f33,$6800,$27b3
	dc.w	$7800,$6800,$279f,$7800,$4e75,$2c04,$2e05,$dc86
	dc.w	$de87,$3f33,$6800,$37b3,$7800,$6800,$379f,$7800
	dc.w	$4e75,$1c33,$4800,$17b3,$5800,$4800,$1786,$5800
	dc.w	$4e75,$48e7,$0090,$204b,$2c04,$2e05,$dc86,$de87
	dc.w	$dc84,$de85,$dc86,$de87,$d1c6,$d7c7,$3c10,$30d3
	dc.w	$36c6,$2c10,$20d3,$26c6,$4cdf,$0900,$4e75,$48e7
	dc.w	$0090,$204b,$2c04,$2e05,$e586,$e587,$dc84,$de85
	dc.w	$dc86,$de87,$d1c6,$d7c7,$3c10,$30d3,$36c6,$2c10
	dc.w	$20d3,$26c6,$2c10,$20d3,$26c6,$4cdf,$0900,$4e75
	dc.w	$48e7,$00c0,$2c04,$2e05,$dc86,$de87,$dc84,$de85
	dc.w	$dc86,$de87,$41f3,$6800,$43f3,$7800,$2e18,$2c19
	dc.w	$3f10,$3091,$329f,$2106,$2307,$cd88,$2106,$2047
	dc.w	$2109,$4cdf,$0300,$4e75

;------------------------------------------------------------------------------
; KILL name: Fdelete(d0/d1). Error -> mod_182.
; jsr $16d4(a5): KILL name d0/d1: Fdelete; errors -> TOS error
;------------------------------------------------------------------------------
rt_kill:
	bsr.w	name_to_buffer
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; Copies the path a0 (d3+1 bytes) to a1, NUL-terminated; a2 = start of the name part (after ':' or
; ''); d4 set when the name has wildcards ('?' / '*').
; Piece $1c8 of the library
;------------------------------------------------------------------------------
copy_path_find_name:
	move.b	(a0)+,d2
	move.b	d2,(a1)+
	cmpi.b	#$3a,d2
	beq.s	.l03f08
	cmpi.b	#$5c,d2
	bne.s	.l03f0c
.l03f08:
	movea.l	a1,a2
	sf	d4
.l03f0c:
	cmpi.b	#$3f,d2
	bne.s	.l03f14
	st	d4
.l03f14:
	cmpi.b	#$2a,d2
	bne.s	copy_path_loop
	st	d4

;------------------------------------------------------------------------------
; Loop counter of copy_path_find_name, then the terminating NUL.
;------------------------------------------------------------------------------
copy_path_loop:
	dbra	d3,copy_path_find_name
	clr.b	(a1)
	rts

;------------------------------------------------------------------------------
; COPY/NAME part: builds the destination file name from the destination pattern (d5: whole name /
; keep the source extension / wildcards) and the found source name.
; Piece $1d2 of the library (needs rt_mouseon, mod_174, mod_181, mod_182, mod_183, mod_1ee, mod_1fb)
;------------------------------------------------------------------------------
copy_build_names:
	movem.l	a3-a4,-(sp)
	move.l	(a1)+,d7
	tst.b	d5
	beq.s	.l03f5e
	bpl.s	.l03f3a
.l03f30:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	move.b	d0,(a4)+
	bne.s	.l03f30
	bra.s	.l03f62
.l03f3a:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	cmpi.b	#$2e,d0
	beq.s	.l03f4c
	move.b	d0,(a4)+
	bne.s	.l03f3a
	subq.l	#1,a0
	subq.l	#1,a4
.l03f4c:
	move.b	#$2e,(a4)+                      ; no extension: '.BAK'
	move.b	#$42,(a4)+
	move.b	#$41,(a4)+
	move.b	#$4b,(a4)+
	clr.b	(a4)+
.l03f5e:
	move.b	(a1)+,(a3)+
	bne.s	.l03f5e
.l03f62:
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; COPY src TO dest: d0/d1 = source (wildcards allowed), d2/d3 = destination. Collects the matching
; files (Fsfirst/Fsnext, 18-byte DTA entries in the string area), then copies each one through the free
; string space in chunks (Fread / Fwrite). Wildcard mismatch -> ERROR 5, errors -> mod_182.
; jsr $16d8(a5): COPY source TO destination (wildcards allowed): copies the matching files through the free string space
; (Fsfirst/Fsnext, Fread/Fwrite)
;------------------------------------------------------------------------------
rt_copy:
	bsr.w	str_garbage_collect
	movem.l	d6-d7/a3-a4,-(sp)
	lea	input_line(a5),a1
	movea.l	a1,a2
	movea.l	d2,a0
	sf	d4
	bsr.s	copy_path_loop
	move.b	d4,d5
	movea.l	a2,a3
	lea	path_buffer(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	sf	d4
	bsr.s	copy_path_loop
	movea.l	a2,a4
	cmp.b	d4,d5
	bcs.w	err_illegal_function_call_2
	tst.b	(a4)
	bne.s	copy_collect_files
	st	d5

;------------------------------------------------------------------------------
; COPY: Fsetdta, then lists the source files (name, size) into the string area.
;------------------------------------------------------------------------------
copy_collect_files:
	pea	dta(a5)
	move.w	#$1a,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movea.l	str_heap_ptr(a5),a2
	move.l	strtemp_free(a5),d3
	move.l	d3,d4
	moveq	#18,d0
	sub.l	d0,d3
	clr.w	-(sp)
	pea	input_line(a5)
	move.w	#$4e,-(sp)                      ; Fsfirst
.l03fc2:
	bsr.w	rt_gemdos
	bmi.s	.l03fe0
	moveq	#8,d0
	lea	dta_size(a5),a0
	cmp.l	a2,d3
	bcs.w	err_out_of_memory
.l03fd4:
	move.w	(a0)+,(a2)+
	dbra	d0,.l03fd4
	move.w	#$4f,(sp)                       ; Fsnext
	bra.s	.l03fc2
.l03fe0:
	move.l	a2,d3
	movea.l	str_heap_ptr(a5),a0
	movea.l	a0,a2
	addq.l	#8,sp
	moveq	#0,d1
	moveq	#0,d2

;------------------------------------------------------------------------------
; COPY: loop over the collected files; reads as much of the next file(s) as fits into memory.
;------------------------------------------------------------------------------
copy_next_file:
	move.l	d3,d6
	cmp.l	a0,d3
	bne.s	.l03ffa
	movem.l	(sp)+,d6-d7/a3-a4
	rts
.l03ffa:
	movea.l	a0,a1
	bsr.w	copy_build_names
	lea	input_line(a5),a1
	bsr.w	open_file_read
	move.w	d0,load_handle(a5)
	clr.w	-(sp)
	move.w	d0,-(sp)
	move.l	d1,-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$a(sp),sp
	sub.l	d1,d7
	move.l	d4,d0
	sub.l	d6,d0
	cmp.l	d7,d0
	bcs.s	.l04056
	move.l	d6,-(sp)
	add.l	d7,d6
	move.l	d7,-(sp)
	moveq	#0,d1
	move.w	load_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	lea	$c(sp),sp
	bmi.w	err_tos
	bsr.w	close_load_file
	lea	$12(a0),a0
	cmp.l	a0,d3
	beq.s	.l04076
	bra.s	.l03ffa
.l04056:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d1
	move.w	load_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	lea	$c(sp),sp
	bmi.w	err_tos
	bsr.w	close_load_file
.l04076:
	move.l	d3,d6

;------------------------------------------------------------------------------
; COPY: writes the buffered data to the destination file(s) (created by mod_1ee or opened for append).
;------------------------------------------------------------------------------
copy_write_files:
	movea.l	a2,a1
	bsr.w	copy_build_names
	lea	path_buffer(a5),a1
	pea	copy_write_chunk(pc)
	tst.l	d2
	beq.w	create_file
	move.w	#$1,-(sp)
	bra.w	open_file_mode

;------------------------------------------------------------------------------
; COPY: Fseek in the destination and Fwrite (mod_1fb) the buffered chunk.
;------------------------------------------------------------------------------
copy_write_chunk:
	move.w	d0,load_handle(a5)
	clr.w	-(sp)
	move.w	d0,-(sp)
	move.l	d2,-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$a(sp),sp
	sub.l	d2,d7
	move.l	d4,d0
	sub.l	d6,d0
	cmp.l	d7,d0
	bcs.s	.l040de
	move.l	d6,-(sp)
	add.l	d7,d6
	move.l	d7,-(sp)
	moveq	#0,d2
	move.w	load_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	bsr.w	close_load_file
	lea	$12(a2),a2
	cmp.l	a2,d3
	beq.s	.l040fa
	bra.s	copy_write_files
.l040de:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d2
	move.w	load_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	bsr.w	close_load_file
.l040fa:
	bra.w	copy_next_file

;------------------------------------------------------------------------------
; LSET var$ = s$: copies d0/d1 left-justified into the (FIELD) string variable a2, padding with spaces
; and cutting to the variable's length.
; jsr $16dc(a5): LSET var$ = s$: copies the string d0/d1 left-justified into the (FIELD) string variable a2, padding
; with spaces
;------------------------------------------------------------------------------
rt_lset:
	movea.l	(a2)+,a0
	move.w	(a2),d2
	tst.b	-$4(a0)
	bpl.s	.l04116
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l04116:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l0411e
	move.w	d2,d1
.l0411e:
	sub.w	d1,d2
	bra.s	.l04124
.l04122:
	move.b	(a1)+,(a0)+
.l04124:
	dbra	d1,.l04122
	moveq	#32,d0
	bra.s	.l0412e
.l0412c:
	move.b	d0,(a0)+
.l0412e:
	dbra	d2,.l0412c
	rts

;------------------------------------------------------------------------------
; RSET var$ = s$: copies d0/d1 right-justified into the string variable a2 (spaces on the left).
; jsr $16e0(a5): RSET var$ = s$: copies the string d0/d1 right-justified into the (FIELD) string variable a2, padding on
; the left with spaces
;------------------------------------------------------------------------------
rt_rset:
	movea.l	(a2)+,a0
	move.w	(a2),d2
	tst.b	-$4(a0)
	bpl.s	.l0414c
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l0414c:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l04154
	move.w	d2,d1
.l04154:
	sub.w	d1,d2
	moveq	#32,d0
	bra.s	.l0415c
.l0415a:
	move.b	d0,(a0)+
.l0415c:
	dbra	d2,.l0415a
	bra.s	.l04164
.l04162:
	move.b	(a1)+,(a0)+
.l04164:
	dbra	d1,.l04162
	rts

;------------------------------------------------------------------------------
; LINE COLOR = n: sets VDI line attribute (opcode 17, vsl_color) via mod_1ef.
; jsr $16e4(a5): LINE COLOR = d0 (vsl_color, VDI 17)
;------------------------------------------------------------------------------
rt_line_color:
	moveq	#17,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; LINE STYLE = n: sets VDI line type (opcode 15, vsl_type) via mod_1ef.
; jsr $16e8(a5): LINE STYLE = d0 (vsl_type, VDI 15)
;------------------------------------------------------------------------------
rt_line_style:
	moveq	#15,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; SPRITE n,x,y: d5 = sprite number, d0/d1 = position (negative: unchanged); clips to the screen by
; resolution and sprite size, stores the screen address and pixel shift in the sprite record (+2).
; jsr $16ec(a5): SPRITE n,x,y: sets the screen position of sprite d5 from x d0 / y d1 (clipped; -1 = unchanged)
;------------------------------------------------------------------------------
rt_sprite_pos:
	movem.l	d5-d7,-(sp)
	subq.w	#1,d5
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	asl.w	#3,d4
	lea	sprite_table(a5),a0
	adda.w	d4,a0
	move.w	d0,d2
	or.w	d1,d2
	bmi.s	.l041fe
	move.w	#$280,d2
	moveq	#16,d4
	move.w	#$190,d3
	moveq	#16,d5
	moveq	#80,d6
	moveq	#1,d7
	cmpi.w	#$5,(a0)
	bcc.s	.l041be
	move.w	#$c8,d3
	moveq	#8,d5
	add.w	d6,d6
	moveq	#2,d7
	cmpi.w	#$3,(a0)
	bcc.s	.l041be
	move.w	#$140,d2
	moveq	#8,d4
	moveq	#3,d7
.l041be:
	btst	#$0,1(a0)
	bne.s	.l041ca
	add.w	d4,d4
	add.w	d5,d5
.l041ca:
	sub.w	d4,d2
	sub.w	d5,d3
	cmp.w	d2,d0
	bcs.s	.l041d4
	move.w	d2,d0
.l041d4:
	cmp.w	d3,d1
	bcs.s	.l041da
	move.w	d3,d1
.l041da:
	mulu.w	d6,d1
	move.w	d0,d2
	lsr.w	#4,d0
	asl.w	d7,d0
	add.w	d0,d1
	movea.l	$44e.w,a2                       ; _v_bas_ad
	adda.w	d1,a2
	move.w	sr,-(sp)
	move.w	#$2700,sr
	move.l	a2,2(a0)
	andi.w	#$f,d2
	move.b	d2,2(a0)
	move.w	(sp)+,sr
.l041fe:
	movem.l	(sp)+,d5-d7
	rts

;------------------------------------------------------------------------------
; SPRITE n,...,a: stores d0 (sprite data address) at +6 of the sprite record d5.
; jsr $16f0(a5): SPRITE n,,,a: stores the long d0 (sprite data address) at +6 of sprite d5's record
;------------------------------------------------------------------------------
rt_sprite_data:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	sprite_table(a5),a0
	move.l	d0,6(a0,d4.w)
	rts

;------------------------------------------------------------------------------
; SPRITE n,...,b,c: stores d0/d1 (colours/mode words) at +$a/+$c of the sprite record d5.
; jsr $16f4(a5): SPRITE n,,,,b,c: stores d0 and d1 (colour/mode words) at +$a/+$c of sprite d5's record
;------------------------------------------------------------------------------
rt_sprite_colors:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	$11a(a5),a0
	adda.w	d4,a0
	move.w	d0,(a0)+
	move.w	d1,(a0)+
	rts

;------------------------------------------------------------------------------
; RESTORE (also at CLEAR with a0 = 0): finds the DATA block at or after the code address a0 via the
; chain in the program header (+$28), sets the READ pointer $348(a5).
; jsr $16f8(a5): RESTORE (also used by ON ... and CLEAR with a0 = 0): sets the READ pointer to the first DATA block at
; or after code address a0
;------------------------------------------------------------------------------
rt_restore:
	movea.l	prog_header(a5),a1
	lea	$30(a1),a2
	adda.w	#$28,a1
.l0423a:
	movea.l	(a1),a1
	adda.l	a2,a1
	cmpa.l	a1,a0
	bcc.s	.l0423a
	addq.l	#4,a1
	move.l	a1,data_ptr(a5)
	rts

;------------------------------------------------------------------------------
; Data: '*.*' (the default pattern of FILES).
;------------------------------------------------------------------------------
files_default_pattern:
	move.l	$2a00(a6),d5

;------------------------------------------------------------------------------
; FILES pattern: lists the matching directory entries (Fsfirst attribute $37 / Fsnext) as name
; (directories with '\*.*') padded to 16 columns plus the size on the current output.
; jsr $16fc(a5): FILES mask d0/d1 ('*.*' if empty): lists the matching directory entries (name, folder mark, size) on
; the current output
;------------------------------------------------------------------------------
rt_files:
	movea.l	d0,a0
	move.w	d1,d3
	bne.s	.l0425a
	lea	files_default_pattern(pc),a0
	moveq	#3,d3
.l0425a:
	lea	input_line(a5),a1
	movea.l	a1,a2
	bsr.w	copy_path_loop
	pea	dta(a5)
	move.w	#$1a,-(sp)                      ; Fsetdta
	bsr.w	rt_gemdos
	addq.l	#6,sp
	move.w	#$37,-(sp)                      ; attribute $37: all entries
	pea	input_line(a5)
	move.w	#$4e,-(sp)
.l0427e:
	bsr.w	rt_gemdos
	bpl.s	.l0428e
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	bra.s	.l042f6
.l0428e:
	tst.w	cmd_channel(a5)
	bne.s	.l0429a
	moveq	#75,d0                          ; ESC K: clear to end of line
	bsr.w	print_esc_sequence
.l0429a:
	lea	files_padding(pc),a0
	moveq	#6,d1
	bsr.w	print_chars
	lea	$392(a5),a0
	movea.l	a2,a1
.l042aa:
	move.b	(a0)+,(a1)+
	bne.s	.l042aa
	subq.l	#1,a1
	btst	#$4,$389(a5)                    ; directory: show '\*.*'
	beq.s	.l042c8
	moveq	#42,d2
	move.b	#$5c,(a1)+
	move.b	d2,(a1)+
	move.b	#$2e,(a1)+
	move.b	d2,(a1)+
	clr.b	(a1)
.l042c8:
	move.w	a1,d2
	sub.w	a2,d2
	move.w	a1,d1
	lea	input_line(a5),a0
	sub.w	a0,d1
	bsr.w	print_chars
	lea	files_padding(pc,d2.w),a0
	moveq	#16,d1
	sub.w	d2,d1
	bsr.w	print_chars
	move.l	dta_size(a5),d0
	bsr.w	rt_str_long
	bsr.w	rt_print_string_newline
	move.w	#$4f,(sp)
	bra.s	.l0427e
.l042f6:
	addq.l	#8,sp
	rts

; Data: quote char + spaces used to pad the FILES output.
files_padding:
	dc.b	$27,'               '

;------------------------------------------------------------------------------
; ON HELP GOSUB: handler address a0 -> $35c(a5).
; jsr $1700(a5): ON HELP GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_help_gosub:
	move.l	a0,on_help_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON KEY GOSUB: handler address a0 -> $364(a5).
; jsr $1704(a5): ON KEY GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_key_gosub:
	move.l	a0,on_key_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON MOUSEBUT GOSUB: handler address a0 -> $358(a5).
; jsr $1708(a5): ON MOUSEBUT GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_mousebut_gosub:
	move.l	a0,on_mousebut_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON TIMER t GOSUB: d0/d1 = t seconds (single); interval t*200 ticks -> $370(a5), next due time
; _hz_200 + interval, handler a0 -> $368(a5).
; jsr $170c(a5): ON TIMER t GOSUB: d0/d1 = seconds (single) -> interval in 200 Hz ticks and next due time, handler
; address a0
;------------------------------------------------------------------------------
rt_on_timer_gosub:
	moveq	#16,d3
	move.l	#$c8000000,d2                   ; single 200.0: seconds -> 200 Hz ticks
	bsr.w	fp_mul_single
	bsr.w	rt_single_to_long
	move.l	d0,on_timer_interval(a5)
	add.l	$4ba.w,d0                       ; _hz_200
	move.l	d0,on_timer_due(a5)
	move.l	a0,on_timer_handler(a5)
	rts

;------------------------------------------------------------------------------
; MAT a = identity: clears the square matrix a0 (d0 = d1 dims, d4 = type; not square -> ERROR 5) and
; sets the diagonal to 1.
; jsr $1710(a5): MAT a = unit matrix: clears the square matrix a0 (bounds d0/d1, type d4) and sets the diagonal to 1;
; not square -> ERROR 5
;------------------------------------------------------------------------------
rt_mat_identity:
	addq.w	#1,d0
	addq.w	#1,d1
	movem.l	d1/d6-d7/a3-a4,-(sp)
	move.b	d4,det_type(a5)
	cmp.w	d0,d1
	bne.w	err_illegal_function_call_2
	movea.l	a0,a3
	subq.w	#1,d0
	move.w	d0,d4
	bsr.w	mat_elem_offset
	lea	0(a3,d3.l),a1
	move.b	det_type(a5),d4
	bsr.w	rt_mat_clear
	move.l	(sp)+,d4
	moveq	#2,d2
	move.l	#$80000000,d1
	bra.s	.l04380
.l04372:
	move.l	d4,d0
	bsr.w	mat_elem_offset
	move.w	d2,0(a3,d3.l)
	move.l	d1,2(a3,d3.l)
.l04380:
	dbra	d4,.l04372
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; MAT row operation: calls mod_1c9 for every row of the matrix a0 (d4 = type: 0 single, 1 double,
; others ERROR 5).
; jsr $1714(a5): MAT a = a * x: multiplies every element of the matrix a0 (bounds d0/d1, type d4 single/double) by the
; number d2/d3/d5 (adds it when the MAT flag is set)
;------------------------------------------------------------------------------
rt_mat_scalar_mul:
	addq.w	#1,d0
	addq.w	#1,d1
	movem.l	d6-d7/a3-a4,-(sp)
	movem.l	d2-d3/d5,-(sp)
	movea.l	a0,a3
	move.b	d4,det_type(a5)
	subq.w	#2,d4
	bcc.w	err_illegal_function_call_2
	move.w	d1,det_dim(a5)
	move.w	d0,d7
	clr.w	mat_row(a5)
.l043ac:
	movem.l	(sp),d0-d1/d4
	move.w	d7,-(sp)
	bsr.w	mat_row_scale
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d1
	move.w	(sp)+,d7
	cmp.w	d7,d1
	bcs.s	.l043ac
	movem.l	(sp)+,d3-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; MAT c = a * b: matrix multiplication (a1, a2 -> a0; dims d0-d5, type d6) with the element routines
; mod_1ca/mod_1cb/mod_1cc/mod_1cd. Mismatched dimensions -> ERROR 5.
; jsr $1718(a5): MAT a = b * c (matrix product, a1/a2 -> a0, bounds d0-d5, type d6); mismatched dimensions -> ERROR 5
;------------------------------------------------------------------------------
rt_mat_mul:
	addq.w	#1,d0
	addq.w	#1,d1
	addq.w	#1,d2
	addq.w	#1,d3
	addq.w	#1,d4
	addq.w	#1,d5
	movem.l	d7/a3-a4,-(sp)
	move.b	d6,det_type(a5)
	move.w	d2,$96(a5)
	move.w	d3,$98(a5)
	move.w	d5,$9a(a5)
	move.l	a1,prompt_shown(a5)
	move.l	a2,mat_inverse_ptr(a5)
	move.l	a0,$a4(a5)
	cmp.w	d3,d4
	bne.w	err_illegal_function_call_2
	cmp.w	d5,d1
	bne.w	err_illegal_function_call_2
	cmp.w	d2,d0
	bne.w	err_illegal_function_call_2
	clr.w	mat_row(a5)
.l0440c:
	clr.w	mat_pivot(a5)
.l04410:
	clr.w	mat_col(a5)
	bsr.w	fp_zero_double
	movem.l	d0-d1/d4,-(sp)
.l0441c:
	movea.l	prompt_shown(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	movea.l	mat_inverse_ptr(a5),a3
	move.w	mat_pivot(a5),d4
	move.w	mat_col(a5),d0
	bsr.w	mat_elem_offset
	move.w	0(a3,d3.l),d1
	move.l	2(a3,d3.l),d0
	move.l	6(a3,d3.l),d4
	movea.l	prompt_shown(a5),a3
	move.w	0(a3,a4.l),d3
	move.l	2(a3,a4.l),d2
	move.l	6(a3,a4.l),d5
	bsr.w	mat_fp_mul
	movem.l	(sp)+,d2-d3/d5
	bsr.w	mat_fp_add
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d1
	cmp.w	$98(a5),d1
	bcs.s	.l0441c
	movea.l	$a4(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_pivot(a5),d4
	bsr.w	mat_elem_offset
	movem.l	(sp)+,d0-d1/d4
	movea.l	d3,a4
	bsr.w	mat_store_elem
	addq.w	#1,mat_pivot(a5)
	move.w	mat_pivot(a5),d4
	cmp.w	$9a(a5),d4
	bcs.w	.l04410
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$96(a5),d0
	bcs.w	.l0440c
	movem.l	(sp)+,d7/a3-a4
	rts

;------------------------------------------------------------------------------
; Arms the deferred event check: copies the jump table slot $1384 over slot $1388 (between statements),
; so the next statement boundary branches 4 bytes past rt_1384 (to the hook that restores the slot and
; runs the pending events).
; Piece $148 of the library
;------------------------------------------------------------------------------
arm_statement_hook:
	move.l	a0,-(sp)
	lea	jt_1384(pc),a0
	move.l	(a0)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MAT CLEAR: clears the elements from a0 up to a1 by type d4 (0 single 0.0, 1 double 0.0, 2 string "",
; others: bytes/words/longs to 0).
; jsr $171c(a5): MAT CLEAR: clears the elements a0..a1 of an array of type d4 (numbers to 0, strings to empty)
;------------------------------------------------------------------------------
rt_mat_clear:
	subq.b	#1,d4
	bcs.s	.l04528
	ble.s	.l04510
	moveq	#1,d0
	subq.b	#2,d4
	bgt.s	.l044d8
	bmi.s	.l044d6
	moveq	#2,d0
	bra.s	.l044d8
.l044d6:
	moveq	#4,d0
.l044d8:
	add.l	a1,d0
	sub.l	a0,d0
	moveq	#1,d1
	and.w	d0,d1
	moveq	#0,d2
	lsr.l	#2,d0
	bcc.s	.l044e8
	move.w	d2,(a0)+
.l044e8:
	lsr.l	#1,d0
	bcc.s	.l044ee
	move.l	d2,(a0)+
.l044ee:
	lsr.l	#1,d0
	bcc.s	.l044fe
	bra.s	.l044fa
.l044f4:
	swap	d0
.l044f6:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l044fa:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l044fe:
	dbra	d0,.l044f6
	swap	d0
	dbra	d0,.l044f4
	tst.w	d1
	beq.s	.l0450e
	move.b	d2,(a0)+
.l0450e:
	rts
.l04510:
	beq.s	.l04516
	move.l	a5,d1
	bra.s	.l0451c
.l04516:
	move.l	#$80000000,d1
.l0451c:
	clr.w	d2
.l0451e:
	move.l	d1,(a0)+
	move.w	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l0451e
	rts
.l04528:
	move.w	#$8000,d1
	moveq	#0,d2
.l0452e:
	move.w	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l0452e
	rts

;------------------------------------------------------------------------------
; MAT a = INV(b): sets a to the identity (rt_mat_7), then solves with mod_1ce_part2 (Gauss elimination).
; Non-square or mismatched -> ERROR 5.
; jsr $1720(a5): MAT a = INV(b): sets a to the unit matrix and solves by Gauss elimination; not square/mismatch -> ERROR
; 5, singular -> ERROR 47
;------------------------------------------------------------------------------
rt_mat_inv:
	movem.l	d0-d3/a0-a1,-(sp)
	bsr.w	rt_mat_identity
	movem.l	(sp)+,d0-d3/a0-a1
	addq.w	#1,d0
	addq.w	#1,d1
	addq.w	#1,d2
	addq.w	#1,d3
	movem.l	d6-d7/a3-a4,-(sp)
	cmp.w	d0,d1
	bne.w	err_illegal_function_call_2
	cmp.w	d2,d3
	bne.w	err_illegal_function_call_2
	cmp.w	d0,d2
	bne.w	err_illegal_function_call_2
	move.w	d0,det_dim(a5)
	move.l	a0,mat_inverse_ptr(a5)
	movea.l	a1,a3
	move.w	d1,d4
	bsr.w	mat_elem_offset
	st	mat_inv_flag(a5)
	bsr.w	mat_gauss_eliminate
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; RESUME: d0 = -2 retries the statement that failed, -1 (RESUME NEXT) continues at the next line, else
; d0 = the label address. Restores the stack saved at the error. No error -> ERROR 20.
; jsr $1724(a5): RESUME (d0 = -2), RESUME NEXT (d0 = -1) or RESUME label (address d0): continues after an error with the
; stack saved at the error; no error -> ERROR 20
;------------------------------------------------------------------------------
rt_resume:
	move.l	d0,d2
	moveq	#20,d0
	move.l	resume_pc(a5),d1
	beq.w	rt_error
	sf	in_on_error(a5)
	movea.l	resume_sp(a5),sp
	clr.l	resume_pc(a5)
	tst.l	d2
	bmi.s	.l045a2
	movea.l	d2,a0
	jmp	(a0)
.l045a2:
	addq.w	#1,d2
	beq.s	.l045ac
	movea.l	d1,a0
	jmp	-$4(a0)
.l045ac:
	move.l	d1,d0
	bsr.w	find_line_number
	movea.l	8(a0),a0
	movea.l	prog_header(a5),a1
	jmp	$30(a1,a0.l)

;------------------------------------------------------------------------------
; MODE "x" for DATE$: stores the country code of the string (mode_country) in $10e8(a5).
; jsr $1728(a5): MODE "x" for DATE$: sets the country (date format) from the string d0/d1
;------------------------------------------------------------------------------
rt_mode_date:
	lea	date_mode(a5),a1

;------------------------------------------------------------------------------
; Converts the string d0/d1 (upper-cased) to a country code via dat_045de ('GB' 1, 'D' 2, 'F' 3,
; 'F^' 4, 'I' 5, other 0 = US) and stores it at (a1).
; Piece $1c2 of the library (needs rt_print_at)
;------------------------------------------------------------------------------
mode_country:
	bsr.w	rt_upper
	movea.l	d0,a0
	moveq	#0,d0
	bra.s	.l045d0
.l045cc:
	asl.l	#8,d0
	move.b	(a0)+,d0
.l045d0:
	dbra	d1,.l045cc
	lea	country_codes(pc),a0
	moveq	#4,d1
.l045da:
	cmp.l	(a0)+,d0
	dbeq	d1,.l045da
	addq.w	#1,d1
	move.w	d1,(a1)
	rts

; Country strings for MODE: 'I', 'F^', 'F', 'D', 'GB' (as right-aligned longs).
country_codes:
	dc.w	$0000,$0049,$0000,$465e,$0000,$0046,$0000,$0044
	dc.w	$0000,$4742

;------------------------------------------------------------------------------
; MODE = n: VDI vswr_mode (opcode 32) with d0 (mod_1ef).
; jsr $172c(a5): MODE = d0: the VDI writing mode (vswr_mode, VDI 32)
;------------------------------------------------------------------------------
rt_mode_write:
	moveq	#32,d1

;------------------------------------------------------------------------------
; VDI call with one intin: opcode d1, intin[0] = d0 (sub_053da).
; Piece $1ef of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_set_attribute:
	move.w	d1,vdi_control(a5)
	clr.w	$4ca(a5)
	move.w	#$1,$4ce(a5)
	move.w	d0,vdi_intin(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; LOCATE row,column: moves the text cursor of the current window (relative to the origin $324/$326(a5)),
; keeping it inside the window; with bit 15 of the arguments set, stores the new origin instead.
; jsr $1730(a5): LOCATE row d0, column d1: positions the text cursor (ESC Y)
;------------------------------------------------------------------------------
rt_locate:
	move.l	d0,d2
	or.l	d1,d2
	bmi.s	.l0462a
	add.w	d2,d2
	bcc.s	.l0462a
	bmi.w	err_illegal_function_call_2
	move.b	d0,$325(a5)
	move.b	d1,$327(a5)
	rts
.l0462a:
	sub.w	$324(a5),d0
	sub.w	$326(a5),d1
	exg	d0,d1
	movea.l	cur_window(a5),a2
	move.w	$1c(a2),d2
	cmp.w	d0,d2
	bcs.s	.l04658
	move.w	d0,d2
	moveq	#0,d0
	bsr.w	print_esc_sequence
	sub.w	2(a2),d2
	add.w	d2,2(a2)
	muls.w	#$50,d2
	add.l	d2,cursor_ptr(a5)
.l04658:
	move.w	$18(a2),d2
	cmp.w	d1,d2
	bcs.s	.l04670
	moveq	#0,d0
	bsr.w	print_esc_sequence
	sub.w	(a2),d1
	add.w	d1,(a2)
	ext.l	d1
	add.l	d1,cursor_ptr(a5)
.l04670:
	rts

;------------------------------------------------------------------------------
; IPL n: sets the interrupt mask to n (0-7); a negative n also disables CTRL-C ($344(a5)).
; jsr $1734(a5): IPL d0: sets the interrupt mask (0-7); negative also disables break (CTRL-C)
;------------------------------------------------------------------------------
rt_ipl:
	tst.l	d0
	smi	break_off(a5)
	asl.w	#8,d0
	andi.w	#$700,d0
	ori.w	#$2000,d0
	move.w	d0,sr
	rts

;------------------------------------------------------------------------------
; VDI call from BASIC: parameter arrays from the variables (offsets in d1-d5 from a6), counts in the high
; words; with user coordinates on ($306(a5)) scales the ptsin coordinates by $308-$30e(a5) before and the
; ptsout back after the call.
; jsr $1738(a5): VDI call: control/intin/ptsin/intout/ptsout arrays from the program's variables (offsets d1-d5 from a6,
; counts in the high words); scales coordinates when user coordinates are on
;------------------------------------------------------------------------------
rt_vdi_call:
	lea	gem_pb(a5),a1
	movea.l	0(a6,d1.w),a2
	move.l	a1,d1
	move.l	a2,(a1)+
	move.l	0(a6,d2.w),(a1)+
	movea.l	0(a6,d3.w),a0
	move.l	a0,(a1)+
	move.l	0(a6,d4.w),(a1)+
	move.l	0(a6,d5.w),(a1)+
	swap	d2
	swap	d3
	swap	d4
	swap	d5
	move.w	d0,(a2)+
	swap	d0
	move.w	d3,(a2)+
	move.w	d5,(a2)+
	move.w	d2,(a2)+
	move.w	d4,(a2)+
	tst.w	user_coords(a5)
	beq.s	vdi_trap
	move.w	d5,-(sp)
	swap	d5
	move.l	0(a6,d5.w),-(sp)
	movem.w	coord_transform(a5),d4-d7
	move.w	d0,-(sp)
	move.b	(sp),d2
	bra.s	.l046f6
.l046d2:
	movem.w	(a0),d0-d1
	btst	#$0,d2
	bne.s	.l046de
	not.w	d1
.l046de:
	add.w	d0,d0
	add.w	d1,d1
	mulu.w	d6,d0
	mulu.w	d7,d1
	swap	d0
	swap	d1
	lsr.b	#1,d1
	bcs.s	.l046f2
	add.w	d4,d0
	add.w	d5,d1
.l046f2:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l046f6:
	dbra	d3,.l046d2
	bsr.s	vdi_trap
	move.w	(sp)+,d2
	movea.l	(sp)+,a0
	move.w	(sp)+,d3
	movem.w	coord_transform(a5),d4-d7
	bra.s	.l04736
.l0470a:
	movem.w	(a0),d0-d1
	btst	#$0,d3
	bne.s	.l04718
	sub.w	d4,d0
	sub.w	d5,d1
.l04718:
	swap	d0
	swap	d1
	clr.w	d0
	clr.w	d1
	lsr.l	#1,d0
	lsr.l	#1,d1
	divu.w	d6,d0
	divu.w	d7,d1
	lsr.b	#1,d3
	bcs.s	.l04732
	not.w	d1
	bclr	#$f,d1
.l04732:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l04736:
	dbra	d3,.l0470a
	rts

;------------------------------------------------------------------------------
; VDI trap #2 (d0 = 115) with events disabled.
;------------------------------------------------------------------------------
vdi_trap:
	moveq	#115,d0
	bra.w	gem_trap_disable_events

;------------------------------------------------------------------------------
; AES call from BASIC: builds the parameter block from the variables (control, global, intin, intout,
; addrin, addrout) and calls trap #2 with d0 = 200.
; jsr $173c(a5): AES call: control/global/intin/intout/addrin/addrout arrays from the program's variables; trap #2 with
; d0 = 200
;------------------------------------------------------------------------------
rt_aes_call:
	lea	gem_pb(a5),a1
	lea	aes_control(a5),a2
	movea.l	0(a6,d1.w),a0
	move.l	a1,d1
	move.l	a2,(a1)+
	move.l	a0,(a1)+
	move.l	0(a6,d2.w),(a1)+
	move.l	0(a6,d4.w),(a1)+
	move.l	0(a6,d3.w),(a1)+
	move.l	0(a6,d5.w),(a1)+
	swap	d2
	swap	d3
	swap	d4
	swap	d5
	move.w	d0,(a2)+
	move.w	d2,(a2)+
	move.w	d4,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+
	move.w	ap_id(a5),4(a0)
	move.w	#$c8,d0
	bra.w	gem_trap_disable_events

;------------------------------------------------------------------------------
; TIME$ = s$: d0 = address, d1 = length (at least 8 chars, "hh:mm:ss"); error 5 when shorter.
; Packs the fields into DOS time format and calls GEMDOS Tsettime.
; jsr $1740(a5): TIME$ = "hh:mm:ss" (d0/d1): sets the time (Tsettime); shorter than 8 -> ERROR 5
;------------------------------------------------------------------------------
rt_time_set:
	subq.w	#8,d1
	bcs.w	err_illegal_function_call_2
	movea.l	d0,a1
	bsr.s	parse_time_field
	move.w	d1,d0
	bsr.s	parse_time_field
	asl.w	#6,d0
	or.w	d1,d0
	bsr.s	parse_time_field
	asl.w	#5,d0
	lsr.w	#1,d1
	or.w	d1,d0
	move.w	d0,-(sp)
	move.w	#$2d,-(sp)                      ; GEMDOS Tsettime
	bsr.w	rt_gemdos
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Reads one numeric field of TIME$/DATE$ at a1: up to two digits (spaces skipped), value in d1;
; steps over a following separator.
; Piece $1cf of the library
;------------------------------------------------------------------------------
parse_time_field:
	moveq	#0,d1
	moveq	#0,d2
	moveq	#32,d3
	moveq	#48,d4
	moveq	#10,d5
	bsr.s	parse_digit_accum
	beq.s	.l047be
	cmp.b	(a1),d5
	beq.s	.l047c8
.l047be:
	bsr.s	parse_digit_accum
	move.b	(a1),d2
	sub.b	d4,d2
	cmp.b	d5,d2
	bcs.s	.l047ca
.l047c8:
	addq.l	#1,a1
.l047ca:
	rts

;------------------------------------------------------------------------------
; Next character at a1: space -> Z set; digit -> d1 = d1*10 + digit; anything else ends the field
; (drops the caller's return address and returns to its caller).
;------------------------------------------------------------------------------
parse_digit_accum:
	move.b	(a1)+,d2
	cmp.b	d3,d2
	beq.s	.l047e0
	sub.b	d4,d2
	bcs.s	.l047e2
	cmp.b	d5,d2
	bcc.s	.l047e2
	mulu.w	d5,d1
	add.w	d2,d1
	tst.w	d5
.l047e0:
	rts
.l047e2:
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; DATE$ = s$: d0 = address, d1 = length (at least 8 chars); field order by $10e8(a5) (country).
; Packs day/month/year (two-digit year: 80-99 -> 1980-1999, 00-79 -> 2000-2079) and calls GEMDOS Tsetdate.
; jsr $1744(a5): DATE$ = date (d0/d1, country format): sets the date (Tsetdate); shorter than 8 -> ERROR 5
;------------------------------------------------------------------------------
rt_date_set:
	subq.w	#8,d1
	bcs.w	err_illegal_function_call_2
	movea.l	d0,a1
	bsr.s	parse_time_field
	move.w	d1,d0
	bsr.s	parse_time_field
	tst.w	date_mode(a5)
	bne.s	.l047fe
	asl.w	#5,d0
	bra.s	.l04800
.l047fe:
	asl.w	#5,d1
.l04800:
	or.w	d1,d0
	bsr.s	parse_time_field
	subi.w	#$50,d1                         ; two-digit year: -80, +100 below 80
	bcc.s	.l0480e
	addi.w	#$64,d1
.l0480e:
	ror.w	#7,d1
	or.w	d1,d0
	move.w	d0,-(sp)
	move.w	#$2b,-(sp)                      ; GEMDOS Tsetdate
	bsr.w	rt_gemdos
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; MID$(var$,start,length) = s$: copies s$ (d0/d1) over the variable's text from start (d2), at most
; length (d3) chars and never past the variable's length. FIELD strings are resolved through $1d8(a5).
; jsr $1748(a5): MID$(var$, start d2, length d3 (-1 left out)) = s$ (d0/d1): overwrites part of the string variable a2
; in place
;------------------------------------------------------------------------------
rt_mid_assign:
	movea.l	d0,a1
	movea.l	(a2)+,a0
	move.w	(a2),d0
	tst.b	-$4(a0)
	bpl.s	.l0483a
	move.w	(a0)+,d4
	asl.w	#4,d4
	lea	channel_buffers(a5),a2
	movea.l	(a0)+,a0
	adda.l	0(a2,d4.w),a0
.l0483a:
	subq.w	#1,d2
	sub.w	d2,d0
	bcs.s	.l04856
	adda.w	d2,a0
	cmp.w	d0,d3
	bcc.s	.l04848
	move.w	d3,d0
.l04848:
	cmp.w	d0,d1
	bcc.s	.l0484e
	move.w	d1,d0
.l0484e:
	bra.s	.l04852
.l04850:
	move.b	(a1)+,(a0)+
.l04852:
	dbra	d0,.l04850
.l04856:
	rts

;------------------------------------------------------------------------------
; DRAW x,y: plots one point (v_pline with the point twice) and remembers it in $ac(a5) for DRAW TO.
; jsr $174c(a5): DRAW x,y: plots one point (v_pline) and remembers it as the last DRAW position
;------------------------------------------------------------------------------
rt_draw:
	move.w	d0,d2
	movem.w	d1-d2,draw_last_xy(a5)
	lea	input_line(a5),a0
	move.w	d1,(a0)+
	movem.w	d0-d2,(a0)
	bra.s	vdi_pline_2points

;------------------------------------------------------------------------------
; DRAW TO x,y (d0/d1 swapped in): v_pline from the last DRAW position ($ac(a5)) to x,y; updates $ac(a5).
; jsr $1750(a5): DRAW ... TO x,y: line from the last DRAW position to x,y (v_pline), which becomes the new position
;------------------------------------------------------------------------------
rt_draw_to:
	move.w	d0,d3
	move.w	d1,d2
	movem.w	draw_last_xy(a5),d0-d1
	movem.w	d2-d3,draw_last_xy(a5)
	movem.w	d0-d3,input_line(a5)

;------------------------------------------------------------------------------
; v_pline (VDI 6) with the 2 points already in ptsin ($4de(a5)), NDC-transformed when on.
; Piece $1d0 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_pline_2points:
	move.l	#$60002,vdi_control(a5)                ; VDI v_pline (6), 2 points
	clr.w	$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; BOX x1,y1,x2,y2 (d2-d5): v_pline with 5 points around the rectangle.
; jsr $1754(a5): BOX x1 d2, y1 d3, x2 d4, y2 d5: rectangle outline (v_pline, 5 points)
;------------------------------------------------------------------------------
rt_box:
	lea	input_line(a5),a0
	move.w	d2,(a0)+
	move.w	d3,(a0)+
	move.w	d4,(a0)+
	move.w	d3,(a0)+
	move.w	d4,(a0)+
	move.w	d5,(a0)+
	move.w	d2,(a0)+
	move.w	d5,(a0)+
	move.w	d2,(a0)+
	cmp.w	d3,d5
	beq.s	.l048b2
	bgt.s	.l048b0
	subq.w	#2,d3
.l048b0:
	addq.w	#1,d3
.l048b2:
	move.w	d3,(a0)+
	move.l	#$60005,vdi_control(a5)                ; v_pline, 5 points
	clr.w	$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PBOX x1,y1,x2,y2 (d2-d5): VDI v_bar (GDP 1).
; jsr $1758(a5): PBOX x1,y1,x2,y2 (d2-d5): filled rectangle (v_bar)
;------------------------------------------------------------------------------
rt_pbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)                ; GDP (11), sub-opcode in $4d2(a5)
	clr.w	$4ce(a5)
	move.w	#$1,$4d2(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; RBOX x1,y1,x2,y2 (d2-d5): VDI v_rbox (GDP 8).
; jsr $175c(a5): RBOX x1,y1,x2,y2 (d2-d5): rounded rectangle (v_rbox)
;------------------------------------------------------------------------------
rt_rbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	clr.w	$4ce(a5)
	move.w	#$8,$4d2(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PRBOX x1,y1,x2,y2 (d2-d5): VDI v_rfbox (GDP 9).
; jsr $1760(a5): PRBOX x1,y1,x2,y2 (d2-d5): filled rounded rectangle (v_rfbox)
;------------------------------------------------------------------------------
rt_prbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	clr.w	$4ce(a5)
	move.w	#$9,$4d2(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; CLIP x,y,w,h (d2-d5): turns clipping on (d0 = 1) and falls into clip_set_common.
; jsr $1764(a5): CLIP x,y,w,h (d2-d5): sets the clipping rectangle (vs_clip on) and remembers it
;------------------------------------------------------------------------------
rt_clip_set:
	moveq	#1,d0

;------------------------------------------------------------------------------
; CLIP: d0 = on/off flag (to $31b/$718(a5)), d2-d5 = rectangle; vs_clip (VDI 129) after the NDC transform;
; remembers the rectangle in $31c(a5).
;------------------------------------------------------------------------------
clip_set_common:
	move.b	d0,clip_on(a5)
	move.w	d0,vdi_intin(a5)
	movem.w	d2-d5,input_line(a5)
	move.l	#$810002,vdi_control(a5)               ; vs_clip (129)
	move.w	#$1,$4ce(a5)
	tst.b	ndc_on(a5)
	beq.s	.l04942
	moveq	#2,d0
	bsr.w	ndc_transform_ptsin
.l04942:
	movem.w	input_line(a5),d2-d5
	movem.w	d2-d5,$31c(a5)
	bra.w	vdi_call

;------------------------------------------------------------------------------
; CIRCLE x,y,r: full circle (start 0, end 3600) through rt_circle_x.
; jsr $1768(a5): CIRCLE x,y,r: full circle (start 0, end 3600) via rt_circle_arc
;------------------------------------------------------------------------------
rt_circle:
	clr.w	d4
	move.w	#$e10,d5

;------------------------------------------------------------------------------
; CIRCLE x,y,r,start,end: d1/d2 = centre, d3 = radius, d4/d5 = angles (1/10 degree); VDI v_arc (GDP 2).
; jsr $176c(a5): CIRCLE x d1, y d2, r d3, start d4, end d5 (1/10 degree): v_arc
;------------------------------------------------------------------------------
rt_circle_arc:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$4ea(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0004,vdi_control(a5)                ; GDP (11) with 4 points
	moveq	#2,d0
	move.w	d0,$4ce(a5)
	move.w	d0,$4d2(a5)
	bra.w	vdi_arc_ndc

;------------------------------------------------------------------------------
; PCIRCLE x,y,r: d1/d2 = centre, d3 = radius; VDI v_circle (GDP 4).
; jsr $1770(a5): PCIRCLE x d1, y d2, r d3: filled circle (v_circle)
;------------------------------------------------------------------------------
rt_pcircle:
	move.w	d3,$4e6(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0003,vdi_control(a5)
	clr.w	$4ce(a5)
	move.w	#$4,$4d2(a5)
	bra.w	vdi_pcircle_ndc

;------------------------------------------------------------------------------
; PCIRCLE x,y,r,start,end: VDI v_pieslice (GDP 3).
; jsr $1774(a5): PCIRCLE x,y,r,start,end: pie slice (v_pieslice)
;------------------------------------------------------------------------------
rt_pcircle_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$4ea(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0004,vdi_control(a5)
	move.w	#$2,$4ce(a5)
	move.w	#$3,$4d2(a5)
	bra.w	vdi_arc_ndc

;------------------------------------------------------------------------------
; ELLIPSE x,y,rx,ry: full ellipse through rt_ellipse_x.
; jsr $1778(a5): ELLIPSE x,y,rx,ry: full ellipse via rt_ellipse_arc
;------------------------------------------------------------------------------
rt_ellipse:
	clr.w	d4
	move.w	#$e10,d5

;------------------------------------------------------------------------------
; ELLIPSE x,y,rx,ry,start,end: d1/d2 = centre, d3/d0 = radii, d4/d5 = angles; VDI v_ellarc (GDP 6).
; jsr $177c(a5): ELLIPSE x d1, y d2, rx d3, ry d0, start d4, end d5: elliptical arc (v_ellarc)
;------------------------------------------------------------------------------
rt_ellipse_arc:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	move.w	#$2,$4ce(a5)
	move.w	#$6,$4d2(a5)
	bra.w	vdi_ellipse_ndc

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry: VDI v_ellipse (GDP 5).
; jsr $1780(a5): PELLIPSE x,y,rx,ry: filled ellipse (v_ellipse)
;------------------------------------------------------------------------------
rt_pellipse:
	move.l	#$e10,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	move.w	#$0,$4ce(a5)
	move.w	#$5,$4d2(a5)
	bra.w	vdi_ellipse_ndc

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry,start,end: VDI v_ellpie (GDP 7).
; jsr $1784(a5): PELLIPSE x,y,rx,ry,start,end: elliptical pie (v_ellpie)
;------------------------------------------------------------------------------
rt_pellipse_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	move.w	#$2,$4ce(a5)
	move.w	#$7,$4d2(a5)
	bra.w	vdi_ellipse_ndc

;------------------------------------------------------------------------------
; TEXT COLOR = d0: vst_color (VDI 22) through mod_1ef.
; jsr $1788(a5): TEXT COLOR = d0 (vst_color, VDI 22)
;------------------------------------------------------------------------------
rt_text_color:
	moveq	#22,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; TEXT HEIGHT = d0: positive -> vst_point (VDI 107) through mod_1ef; negative -> vst_height (VDI 12) with -d0.
; jsr $178c(a5): TEXT HEIGHT = d0: vst_point (VDI 107); negative: height in pixels (vst_height, VDI 12)
;------------------------------------------------------------------------------
rt_text_height:
	moveq	#107,d1
	move.l	d0,input_line(a5)
	neg.l	d0
	bpl.w	vdi_set_attribute
	move.l	#$c0001,vdi_control(a5)                ; vst_height (12)
	clr.w	$4ce(a5)
	bra.w	vdi_call_scale_first

;------------------------------------------------------------------------------
; TEXT STYLE = d0: vst_effects (VDI 106) through mod_1ef.
; jsr $1790(a5): TEXT STYLE = d0 (vst_effects, VDI 106)
;------------------------------------------------------------------------------
rt_text_style:
	moveq	#106,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; TEXT x,y,s$: d2/d3 = position, d0/d1 = string; VDI v_gtext (8). Error 15 if longer than 256.
; jsr $1794(a5): TEXT x d2, y d3, s$ d0/d1: graphic text (v_gtext)
;------------------------------------------------------------------------------
rt_text:
	movem.w	d2-d3,input_line(a5)
	lea	vdi_intin(a5),a0
	bsr.s	text_to_intin
	move.l	#$80001,vdi_control(a5)                ; v_gtext (8)
	move.w	#$a,$4d2(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; Copies the string d0 (length d1) to a0 as one word per character and sets contrl[3] ($4ce(a5)) = d1.
; Error 15 when longer than 256.
; Piece $1d1 of the library (needs mod_161)
;------------------------------------------------------------------------------
text_to_intin:
	move.w	d1,$4ce(a5)
	cmpi.w	#$101,d1
	bcc.w	err_string_too_long
	movea.l	d0,a1
	clr.w	d0
	bra.s	.l04a9c
.l04a98:
	move.b	(a1)+,d0
	move.w	d0,(a0)+
.l04a9c:
	dbra	d1,.l04a98
	rts

;------------------------------------------------------------------------------
; TEXT x,y,s$,w,a,b: VDI v_justified (GDP 10); d2/d3 = position, d5 = width, d4 = the two spacing flags.
; jsr $1798(a5): TEXT x,y,s$,w,a,b: justified graphic text (v_justified); d2/d3 = position, d5 = width, d4 = spacing
; flags
;------------------------------------------------------------------------------
rt_text_justified:
	lea	vdi_intin(a5),a0
	move.l	d4,(a0)+
	movem.w	d2-d3/d5,input_line(a5)
	bsr.s	text_to_intin
	move.l	#$b0002,vdi_control(a5)
	addq.w	#2,$4ce(a5)
	move.w	#$a,$4d2(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; FILL COLOR = d0: vsf_color (VDI 25).
; jsr $179c(a5): FILL COLOR = d0 (vsf_color, VDI 25)
;------------------------------------------------------------------------------
rt_fill_color:
	moveq	#25,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL STYLE = d1,d0: vsf_interior (VDI 23) with d1, then vsf_style (VDI 24) with d0.
; jsr $17a0(a5): FILL STYLE = d1,d0: vsf_interior (VDI 23) d1, then vsf_style (VDI 24) d0
;------------------------------------------------------------------------------
rt_fill_style:
	move.l	#$170000,vdi_control(a5)
	move.w	#$1,$4ce(a5)
	move.w	d1,vdi_intin(a5)
	move.l	d0,-(sp)
	bsr.w	vdi_call_ndc
	move.l	(sp)+,d0
	moveq	#24,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL x,y,colour: d2/d3 = seed point, d0 = colour; VDI v_contourfill (103).
; jsr $17a4(a5): FILL x d2, y d3, colour d0: seed fill (v_contourfill)
;------------------------------------------------------------------------------
rt_fill:
	move.w	d0,vdi_intin(a5)
	movem.w	d2-d3,input_line(a5)
	move.l	#$670001,vdi_control(a5)               ; v_contourfill (103)
	move.w	#$1,$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; Frees a MALLOC block: d0 = its address. Unlinks it from the block list at $354(a5) and calls GEMDOS Mfree.
; jsr $17a8(a5): FRE(address d0) as a statement: unlinks a MEMORY block from the block list and Mfrees it
;------------------------------------------------------------------------------
rt_fre_block:
	subq.l	#4,d0
	lea	malloc_chain(a5),a0
	bra.s	.l04b16
.l04b10:
	cmp.l	d1,d0
	beq.s	.l04b1c
	movea.l	d1,a0
.l04b16:
	move.l	(a0),d1
	bne.s	.l04b10
	bra.s	.l04b20
.l04b1c:
	movea.l	d1,a1
	move.l	(a1),(a0)
.l04b20:
	move.l	d0,-(sp)
	move.w	#$49,-(sp)                      ; GEMDOS Mfree
	bsr.w	rt_gemdos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; COMMON: hands the next value of the COMMON block (left by the chaining program) to the variable at a2;
; d2 = type (string, long, word, byte, single, double). Error 5 if the block does not match.
; jsr $17ac(a5): COMMON variable (a2, type d2): takes the value kept by CHAIN for it (first run: notes the variable for
; CHAIN); out of order -> ERROR 5
;------------------------------------------------------------------------------
rt_common:
	movea.l	(sp)+,a0
	cmpa.l	stack_top4(a5),sp
	bne.s	.l04b54
	move.l	a2,-(sp)
	move.w	d2,-(sp)
	addq.l	#6,common_list_size(a5)
	subq.l	#6,stack_top4(a5)
	move.l	a0,-(sp)
	movea.l	heap_top(a5),a0
	move.l	strtemp_size(a5),d0
	beq.s	.l04b88
	suba.l	d0,a0
	cmpa.l	strtemp_base(a5),a0
.l04b54:
	bne.w	err_illegal_function_call_2
	move.l	a0,d1
	move.l	(a0)+,d0
	sub.l	d1,d0
	add.l	d0,strtemp_base(a5)
	sub.l	d0,strtemp_size(a5)
	subq.b	#1,d2
	beq.s	.l04b80
	bcs.s	.l04b7e
	bpl.s	.l04b76
	move.w	(a0)+,d1
	move.l	a0,d0
	bra.w	rt_string_assign
.l04b76:
	subq.b	#2,d2
	bcs.s	.l04b82
	beq.s	.l04b84
	bra.s	.l04b86
.l04b7e:
	move.l	(a0)+,(a2)+
.l04b80:
	move.w	(a0)+,(a2)+
.l04b82:
	move.w	(a0)+,(a2)+
.l04b84:
	move.b	(a0)+,(a2)+
.l04b86:
	move.b	(a0)+,(a2)+
.l04b88:
	rts

;------------------------------------------------------------------------------
; BACKUP old$,new$: converts both names to C strings ($4de/$55e(a5)) and copies the file (mod_1d2_part2).
; jsr $17b0(a5): BACKUP name d0/d1: makes .BAK copies of the matching files (via the COPY code)
;------------------------------------------------------------------------------
rt_backup:
	bsr.w	str_garbage_collect
	movem.l	d6-d7/a3-a4,-(sp)
	lea	input_line(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	copy_path_loop
	movea.l	a2,a3
	lea	path_buffer(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	copy_path_loop
	movea.l	a2,a4
	moveq	#1,d5
	bra.w	copy_collect_files

;------------------------------------------------------------------------------
; NAME old$ AS new$: old$ in d2/d3, new$ in d0/d1; GEMDOS Frename. Error 5 on bad names, TOS error on failure.
; jsr $17b4(a5): NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names -> ERROR 5, failure -> TOS error
;------------------------------------------------------------------------------
rt_name_as:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	path_buffer(a5),a1
	movea.l	d2,a0
	sf	d4
	bsr.w	copy_path_loop
	tst.b	d4
	bne.w	err_illegal_function_call_2
	lea	input_line(a5),a1
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	copy_path_loop
	tst.b	d4
	bne.w	err_illegal_function_call_2
	pea	input_line(a5)
	pea	path_buffer(a5)
	move.l	#$560000,-(sp)                  ; GEMDOS Frename
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$c(sp),sp
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; CLIP (no arguments): turns clipping off (d0 = 0) through clip_set_common.
; jsr $17b8(a5): CLIP without arguments: switches clipping off (vs_clip 0)
;------------------------------------------------------------------------------
rt_clip_off:
	moveq	#0,d0
	bra.w	clip_set_common

;------------------------------------------------------------------------------
; CHDIR path$: sets the drive (GEMDOS Dsetdrv) when the path starts with "X:", then Dsetpath.
; jsr $17bc(a5): CHDIR path d0/d1: Dsetdrv for a leading drive letter, then Dsetpath
;------------------------------------------------------------------------------
rt_chdir:
	bsr.w	name_to_buffer
	moveq	#-33,d0
	and.b	(a1)+,d0
	cmpi.b	#$3a,(a1)
	bne.s	.l04c2a
	subi.w	#$ff41,d0                       ; drive letter -> drive number
	cmpi.w	#$10,d0
	bcc.s	.l04c2a
	move.w	d0,-(sp)
	move.w	#$e,-(sp)                       ; GEMDOS Dsetdrv
	bsr.w	rt_gemdos
	addq.l	#4,sp
.l04c2a:
	pea	input_line(a5)
	move.w	#$3b,-(sp)                      ; GEMDOS Dsetpath
	bsr.w	rt_gemdos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; MKDIR path$: GEMDOS Dcreate; TOS error on failure.
; jsr $17c0(a5): MKDIR path d0/d1: Dcreate; failure -> TOS error
;------------------------------------------------------------------------------
rt_mkdir:
	bsr.w	name_to_buffer
	move.l	a1,-(sp)
	move.w	#$39,-(sp)                      ; GEMDOS Dcreate
	bsr.w	rt_gemdos
	bne.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; RMDIR path$: GEMDOS Ddelete; TOS error on failure.
; jsr $17c4(a5): RMDIR path d0/d1: Ddelete; failure -> TOS error
;------------------------------------------------------------------------------
rt_rmdir:
	bsr.w	name_to_buffer
	move.l	a1,-(sp)
	move.w	#$3a,-(sp)                      ; GEMDOS Ddelete
	bsr.w	rt_gemdos
	bne.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; FORM_ALERT(button, text$): d2 = default button, d0/d1 = text (temporarily 0-terminated); AES form_alert (52).
; Returns the button pressed in d0.
; jsr $17c8(a5): FORM_ALERT(button d2, text d0/d1): form_alert (AES 52); out d0 = the button chosen
;------------------------------------------------------------------------------
rt_form_alert:
	move.l	a3,-(sp)
	move.w	d2,aes_intin(a5)
	move.l	d0,aes_addrin(a5)
	movea.l	d0,a3
	adda.w	d1,a3
	move.b	(a3),d3
	clr.b	(a3)
	moveq	#1,d0
	lea	aes_control_counts(a5),a0
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	clr.w	(a0)+
	moveq	#52,d0                          ; AES form_alert
	bsr.w	aes_call
	move.b	d3,(a3)
	moveq	#0,d0
	move.w	aes_intout(a5),d0
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; HCOPY: prints the 25x80 text screen buffer ($844(a5)) to the printer, line by line ($2e8(a5) = -1 meanwhile).
; jsr $17cc(a5): HCOPY (text form): prints the text screen buffer to the printer in 3.05; does nothing (rts) in 3.57
;------------------------------------------------------------------------------
rt_hcopy_text:
	lea	text_screen_buf(a5),a3
	move.w	#$ffff,output_channel(a5)
	moveq	#25,d3
	bra.s	.l04cb2
.l04ca6:
	moveq	#79,d4
.l04ca8:
	move.b	(a3)+,d0
	bsr.w	output_char
	dbra	d4,.l04ca8
.l04cb2:
	bsr.w	print_newline
	dbra	d3,.l04ca6
	clr.w	output_channel(a5)
	rts

;------------------------------------------------------------------------------
; HCOPY (graphic): XBIOS Scrdmp (20).
; jsr $17d0(a5): HCOPY: hard copy of the screen (XBIOS Scrdmp, 20)
;------------------------------------------------------------------------------
rt_hcopy:
	move.w	#$14,-(sp)                      ; XBIOS Scrdmp
	bsr.w	rt_xbios
	addq.l	#2,sp
	rts

;------------------------------------------------------------------------------
; WVBL: waits for the next vertical blank by watching the video address counter; when interrupts are masked
; (IPL >= 4) it calls the VBL handler directly.
; jsr $17d4(a5): WVBL: waits for the next vertical blank (calls the VBL handler itself when IPL >= 4)
;------------------------------------------------------------------------------
rt_wvbl:
	lea	$ffff8200.w,a0
	move.l	#$7d00,d1                       ; screen size: 32000 bytes
.l04cd6:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	beq.s	.l04cd6
.l04cec:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	bne.s	.l04cec
	move.w	sr,d0
	andi.w	#$f00,d0
	cmpi.w	#$400,d0
	bcs.s	.l04d16
	move.w	sr,-(sp)
	movea.l	$70.w,a0                        ; VBL vector
	jmp	(a0)
.l04d16:
	rts

;------------------------------------------------------------------------------
; CLS: outputs ESC E (clear screen, home).
; jsr $17d8(a5): CLS: clears the screen (ESC E)
;------------------------------------------------------------------------------
rt_cls:
	moveq	#69,d0
	bra.w	print_esc_sequence

;------------------------------------------------------------------------------
; WAIT seconds: d0/d1 = single seconds; * 200 -> ticks, then waits on _hz_200 calling rt_between_statements.
; jsr $17dc(a5): WAIT seconds (single d0/d1): waits seconds*200 ticks of _hz_200, calling rt_between_statements
; meanwhile
;------------------------------------------------------------------------------
rt_wait:
	moveq	#16,d3
	move.l	#$c8000000,d2                   ; 200.0 (ticks per second)
	bsr.w	rt_single_mul
	bsr.w	rt_single_to_long
	add.l	$4ba.w,d0                       ; _hz_200
	bra.s	.l04d3c
.l04d34:
	move.l	d0,-(sp)
	bsr.w	rt_between_statements
	move.l	(sp)+,d0
.l04d3c:
	cmp.l	$4ba.w,d0                       ; _hz_200
	bgt.s	.l04d34
	rts

;------------------------------------------------------------------------------
; TUNE channel,period: d1 = channel (1-3), d0 = tone period; writes the PSG period registers and
; enables (d0 <> 0) or disables the channel's tone in the mixer (falls into mod_1d3).
; jsr $17e0(a5): TUNE channel d1, period d0: PSG tone period and mixer (0 = off)
;------------------------------------------------------------------------------
rt_tune:
	subq.w	#1,d1
	move.w	sr,-(sp)
	move.w	#$2700,sr
	lea	$ffff8800.w,a0                  ; PSG register select
	lea	2(a0),a1
	move.w	d1,d3
	move.w	d0,d2
	add.b	d1,d1                           ; PSG period register (fine/coarse)
	move.b	d1,(a0)
	move.b	d0,(a1)
	addq.b	#1,d1
	lsr.w	#8,d0
	move.b	d1,(a0)
	move.b	d0,(a1)

;------------------------------------------------------------------------------
; PSG mixer (reg 7): enables (d2 <> 0) or disables channel d3's tone, touches reg 13, restores SR from the stack.
; Piece $1d3 of the library
;------------------------------------------------------------------------------
psg_mixer_tone:
	move.b	#$7,(a0)                        ; PSG mixer register
	move.b	(a0),d0
	tst.w	d2
	bne.s	.l04d74
	bset	d3,d0
	bra.s	.l04d76
.l04d74:
	bclr	d3,d0
.l04d76:
	move.b	d0,(a1)
	move.b	#$d,(a0)
	move.b	(a0),(a1)
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; VOLUME channel,volume: d1 = channel (1-3), d0 = level; sets the PSG amplitude register and the tone mixer bit.
; jsr $17e4(a5): VOLUME channel d1, volume d0: PSG amplitude register and tone mixer bit
;------------------------------------------------------------------------------
rt_volume:
	subq.w	#1,d1
	move.w	sr,-(sp)
	move.w	#$2700,sr
	lea	$ffff8800.w,a0                  ; PSG register select
	lea	2(a0),a1
	move.w	d1,d3
	move.w	d0,d2
	addq.b	#8,d1
	move.b	d1,(a0)
	move.b	d0,(a1)
	bra.s	psg_mixer_tone

;------------------------------------------------------------------------------
; VOLUME channel,volume,duration: envelope mode: d1 = channel, d2 = envelope period, d0 = envelope shape.
; jsr $17e8(a5): VOLUME channel d1, envelope shape d0, duration d2: envelope mode, period and shape
;------------------------------------------------------------------------------
rt_volume_envelope:
	move.w	sr,-(sp)
	subq.w	#1,d1
	move.w	#$2700,sr
	lea	$ffff8800.w,a0                  ; PSG register select
	lea	2(a0),a1
	move.w	d1,d3
	addq.b	#8,d1
	move.b	d1,(a0)
	move.b	#$10,(a1)
	move.b	#$7,(a0)
	move.b	(a0),d1
	bclr	d3,d1
	move.b	d1,(a1)
	move.b	#$b,(a0)
	move.b	d2,(a1)
	lsr.w	#8,d2
	move.b	#$c,(a0)
	move.b	d2,(a1)
	move.b	#$d,(a0)
	move.b	d0,(a1)
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; NOISE period,mask: d0 = noise period (PSG reg 6), d1 = channels mask for the noise mixer bits.
; jsr $17ec(a5): NOISE period d0, channel mask d1: PSG noise period and mixer noise bits
;------------------------------------------------------------------------------
rt_noise:
	move.w	sr,-(sp)
	move.w	#$2700,sr
	lea	$ffff8800.w,a0                  ; PSG register select
	lea	2(a0),a1
	move.b	#$6,(a0)
	move.b	d0,(a1)
	move.b	#$7,(a0)
	move.b	(a0),d0
	asl.w	#3,d1
	andi.w	#$38,d1
	ori.w	#$38,d0
	eor.w	d1,d0
	move.b	d0,(a1)
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; MID$ past the end: returns an empty string (d1 = 0) and restores a2/a0.
;------------------------------------------------------------------------------
mid_str_empty_result:
	move.l	a5,d0
	moveq	#0,d1
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MID$(s$,start,len) / LEFT$: the string descriptor at a2, d0 = start (1-based, 0 = 1), d1 = length.
; Returns a new temporary string in d0/d1 (address/length); empty result when start is past the end.
; jsr $17f0(a5): MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
;------------------------------------------------------------------------------
rt_mid:
	move.l	a0,-(sp)
	move.l	a1,-(sp)
	movea.l	(a2)+,a1
	tst.b	-$4(a1)
	beq.s	.l04e32
	move.l	a3,-(sp)
	move.w	d3,-(sp)
	move.w	(a1)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a3
	movea.l	(a1),a1
	adda.l	0(a3,d3.w),a1
	move.w	(sp)+,d3
	movea.l	(sp)+,a3
.l04e32:
	tst.w	d0
	beq.s	.l04e38
	subq.w	#1,d0
.l04e38:
	adda.w	d0,a1
	sub.w	(a2),d0
	bcc.s	mid_str_empty_result
	neg.w	d0
	cmp.w	d1,d0
	bcc.s	.l04e46
	move.w	d0,d1
.l04e46:
	bsr.w	str_alloc_temp
	move.w	d1,-(sp)
	bra.s	.l04e50
.l04e4e:
	move.b	(a1)+,(a0)+
.l04e50:
	dbra	d1,.l04e4e
	move.w	(sp)+,d1
	movea.l	(sp)+,a1
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; TEXT ROTATION = d0: vst_rotation (VDI 13).
; jsr $17f4(a5): TEXT ROTATION = d0 (vst_rotation, VDI 13)
;------------------------------------------------------------------------------
rt_text_rotation:
	moveq	#13,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL PATTERN = a%(0): copies the planes' 16-word patterns (d1, d2, d3, ... = addresses, d0 = planes) to intin
; and calls vsf_udpat (VDI 112).
; jsr $17f8(a5): FILL PATTERN = a%(0): d1 = address of the pattern words, d0 = planes; vsf_udpat (VDI 112)
;------------------------------------------------------------------------------
rt_fill_pattern:
	lea	vdi_intin(a5),a1
	moveq	#0,d5
	bra.s	.l04e7c
.l04e6a:
	movea.l	d1,a0
	moveq	#7,d1
	addq.w	#8,d5
.l04e70:
	move.l	(a0)+,(a1)+
	dbra	d1,.l04e70
	move.l	d2,d1
	move.l	d3,d2
	move.l	d4,d3
.l04e7c:
	dbra	d0,.l04e6a
	add.w	d5,d5
	move.l	#$700000,vdi_control(a5)               ; vsf_udpat (112)
	move.w	d5,$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; LINE PATTERN = d0: vsl_udsty (VDI 113).
; jsr $17fc(a5): LINE PATTERN = d0 (vsl_udsty, VDI 113)
;------------------------------------------------------------------------------
rt_line_pattern:
	moveq	#113,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; LINE WIDTH = d0: vsl_width (VDI 16).
; jsr $1800(a5): LINE WIDTH = d0 (vsl_width, VDI 16); scaled when NDC is on
;------------------------------------------------------------------------------
rt_line_width:
	move.w	d0,input_line(a5)
	move.l	#$100001,vdi_control(a5)               ; vsl_width (16)
	clr.w	$4ce(a5)
	bra.w	vdi_call_scale_first

;------------------------------------------------------------------------------
; jsr $1804(a5): NDC x1,y1,x2,y2 (d2-d5): turns normalised coordinates on ($310(a5)) and stores the
; target rectangle (x, y, width, height) at $312(a5).
; jsr $1804(a5): NDC x1,y1,x2,y2 (d2-d5): sets the normalised-coordinate window and switches NDC mode on
;------------------------------------------------------------------------------
rt_ndc_window:
	st	ndc_on(a5)
	sub.w	d2,d4
	sub.w	d3,d5
	addq.w	#1,d4
	addq.w	#1,d5
	movem.w	d2-d5,ndc_rect(a5)
	rts

;------------------------------------------------------------------------------
; EXEC prog$,cmd$: prog$ in d0/d1, command line in d2/d3. Shuts the runtime down (CLEAR, restore system), runs
; the program with GEMDOS Pexec 0, then reinitialises and returns.
; jsr $1808(a5): EXEC program, command line: shuts the runtime down, Pexec(0) of the program, then reinitialises and
; returns
;------------------------------------------------------------------------------
rt_exec:
	move.l	(sp)+,prompt_shown(a5)
	bsr.w	name_to_buffer
	move.l	d2,d0
	move.w	d3,d1
	lea	path_buffer(a5),a1
	bsr.w	copy_name_cstring
	bsr.w	rt_clear
	bsr.w	free_runtime_memory
	lea	$83e(a5),sp
	move.b	saved_conterm(a5),$484.w                 ; conterm
	movea.l	basepage(a5),a0
	move.l	$2c(a0),-(sp)
	pea	path_buffer(a5)
	pea	input_line(a5)
	move.l	#$4b0000,-(sp)                  ; GEMDOS Pexec mode 0
	bsr.w	rt_gemdos
	bset	#$3,$484.w                      ; conterm
	bsr.w	init_alloc_memory
	bsr.w	rt_clear
	move.l	prompt_shown(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; SEEK channel,position,mode: d0 = channel, d1 = offset, d2 = mode; GEMDOS Fseek.
; Errors: file not open (56), bad file mode (54, not opened "R"), TOS error.
; jsr $180c(a5): SEEK channel d0, position d1, mode d2 (0 when left out): Fseek; not open -> ERROR 56, not random ->
; ERROR 54
;------------------------------------------------------------------------------
rt_seek:
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a0
	adda.w	d0,a0
	move.w	d2,-(sp)
	move.w	(a0)+,-(sp)
	beq.w	err_file_not_open
	move.l	d1,-(sp)
	cmpi.w	#$52,(a0)
	bne.w	err_bad_file_mode
	move.w	#$42,-(sp)                      ; GEMDOS Fseek
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$a(sp),sp
	rts

;------------------------------------------------------------------------------
; GET channel,address,count: d0 = channel, d1 = address, d2 = count; GEMDOS Fread. Error mod_14f on a short read.
; jsr $1810(a5): GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62
;------------------------------------------------------------------------------
rt_get_block:
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a0
	adda.w	d0,a0
	move.l	d2,-(sp)
	move.l	d1,-(sp)
	move.w	(a0)+,-(sp)
	beq.w	err_file_not_open
	cmpi.w	#$52,(a0)
	bne.w	err_bad_file_mode
	move.w	#$3f,-(sp)                      ; GEMDOS Fread
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	err_input_past_end
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; PUT channel,address,count: GEMDOS Fwrite. Disk full (61) when fewer bytes were written.
; jsr $1814(a5): PUT channel d0, address/string d2, length d1: Fwrite from memory; fewer bytes written -> ERROR 61 (disk
; full)
;------------------------------------------------------------------------------
rt_put_block:
	subq.w	#1,d0
	andi.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a0
	adda.w	d0,a0
	move.l	d2,-(sp)
	move.l	d1,-(sp)
	move.w	(a0)+,-(sp)
	beq.w	err_file_not_open
	cmpi.w	#$52,(a0)
	bne.w	err_bad_file_mode
	move.w	#$40,-(sp)                      ; GEMDOS Fwrite
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	err_disk_full
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; POLYGON: d0 = number of points, a0 -> pointer to the coordinate array; VDI v_pline (6), NDC-transformed if on.
; jsr $1818(a5): POLYGON: d0 points of the coordinate array whose address is at (a0); v_pline (NDC-transformed when on)
;------------------------------------------------------------------------------
rt_polygon:
	move.w	#$6,vdi_control(a5)
	move.w	d0,$4ca(a5)
	clr.w	$4ce(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	ndc_on(a5)
	beq.s	.l04fd2
	bsr.w	ndc_transform_points
.l04fd2:
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PPOLYGON: d0 = number of points, a0 -> pointer to the coordinate array; VDI v_fillarea (9).
; jsr $181c(a5): PPOLYGON: d0 points of the coordinate array at (a0); filled polygon (v_fillarea)
;------------------------------------------------------------------------------
rt_ppolygon:
	move.w	#$9,vdi_control(a5)
	move.w	d0,$4ca(a5)
	clr.w	$4ce(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	ndc_on(a5)
	beq.s	.l04ff2
	bsr.w	ndc_transform_points
.l04ff2:
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104).
; jsr $1820(a5): OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104)
;------------------------------------------------------------------------------
rt_outline:
	move.w	d0,vdi_intin(a5)
	move.l	#$680000,vdi_control(a5)               ; vsf_perimeter (104)
	move.w	#$1,$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; jsr $1824(a5): not implemented in this library (ILLEGAL).
; jsr $1824(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1824:
	illegal

;------------------------------------------------------------------------------
; INLINE hex$: decodes the hex string (d0/d1, at most 511 chars) to machine code at $4de(a5), appends RTS and
; runs it with a0 = $40(a5). Error 15 when too long.
; jsr $1828(a5): INLINE hex$: converts the hex string d0/d1 (at most 511 chars, else ERROR 15) into code, appends rts
; and calls it with a0 = parameter
;------------------------------------------------------------------------------
rt_inline:
	cmpi.w	#$200,d1
	bcc.w	err_string_too_long
	movea.l	d0,a0
	lea	input_line(a5),a1
	lsr.w	#1,d1
	moveq	#64,d2
	moveq	#15,d3
	bra.s	.l05042
.l05024:
	moveq	#-33,d0
	and.b	(a0)+,d0
	cmp.b	d2,d0
	bcs.s	.l0502e
	subq.w	#7,d0
.l0502e:
	and.w	d3,d0
	asl.w	#4,d0
	moveq	#-33,d4
	and.b	(a0)+,d4
	cmp.b	d2,d4
	bcs.s	.l0503c
	subq.w	#7,d4
.l0503c:
	and.w	d3,d4
	add.w	d4,d0
	move.b	d0,(a1)+
.l05042:
	dbra	d1,.l05024
	lea	prog_data(a5),a0
	move.w	#$4e75,(a1)                     ; rts after the decoded code
	jmp	input_line(a5)

;------------------------------------------------------------------------------
; NDC (off): clears the normalised-coordinates flag $310(a5).
; jsr $182c(a5): NDC without arguments: switches NDC (normalised coordinates) mode off
;------------------------------------------------------------------------------
rt_ndc_off:
	sf	ndc_on(a5)
	rts

;------------------------------------------------------------------------------
; jsr $1830(a5): not implemented in this library (ILLEGAL).
; jsr $1830(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1830:
	illegal

;------------------------------------------------------------------------------
; jsr $1834(a5): not implemented in this library (ILLEGAL).
; jsr $1834(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1834:
	illegal

;------------------------------------------------------------------------------
; jsr $1838(a5): not implemented in this library (ILLEGAL).
; jsr $1838(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1838:
	illegal

;------------------------------------------------------------------------------
; jsr $183c(a5): not implemented in this library (ILLEGAL).
; jsr $183c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_183c:
	illegal

;------------------------------------------------------------------------------
; jsr $1840(a5): not implemented in this library (ILLEGAL).
; jsr $1840(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1840:
	illegal

;------------------------------------------------------------------------------
; jsr $1844(a5): not implemented in this library (ILLEGAL).
; jsr $1844(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1844:
	illegal

;------------------------------------------------------------------------------
; jsr $1848(a5): not implemented in this library (ILLEGAL).
; jsr $1848(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1848:
	illegal

;------------------------------------------------------------------------------
; jsr $184c(a5): not implemented in this library (ILLEGAL).
; jsr $184c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_184c:
	illegal

;------------------------------------------------------------------------------
; jsr $1850(a5): not implemented in this library (ILLEGAL).
; jsr $1850(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1850:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $1854(a5): USING format d0/d1 as a statement, FPU library (BASLIB_4): parses the format into the default USING
; buffer (illegal in 3.05)
;------------------------------------------------------------------------------
rt_using_fpu:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $1858(a5): PRINT USING format d0/d1, FPU library (BASLIB_4): parses the format into the PRINT USING buffer for the
; items that follow (illegal in 3.05)
;------------------------------------------------------------------------------
rt_print_using_fpu:
	illegal

;------------------------------------------------------------------------------
; jsr $185c(a5): not implemented in this library (ILLEGAL).
; jsr $185c(a5): end of PRINT USING's items, FPU library (BASLIB_4): points the USING buffer back to the default format
; buffer (illegal in 3.05)
;------------------------------------------------------------------------------
rt_print_using_end_fpu:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $1860(a5): MAT CLEAR, FPU library (BASLIB_4): FPU-number elements a0..a1 set to 0.0 (types >= 2 via rt_mat_clear)
; (illegal in 3.05)
;------------------------------------------------------------------------------
rt_mat_clear_fpu:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $1864(a5): MAT a = unit matrix, FPU library (BASLIB_4) (types >= 2 via rt_mat_identity); not square -> ERROR 5
; (illegal in 3.05)
;------------------------------------------------------------------------------
rt_mat_identity_fpu:
	illegal

;------------------------------------------------------------------------------
; jsr $1868(a5): not implemented in this library (ILLEGAL).
; jsr $1868(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1868:
	illegal

;------------------------------------------------------------------------------
; jsr $186c(a5): not implemented in this library (ILLEGAL).
; jsr $186c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_186c:
	illegal

;------------------------------------------------------------------------------
; jsr $1870(a5): not implemented in this library (ILLEGAL).
; jsr $1870(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1870:
	illegal

;------------------------------------------------------------------------------
; jsr $1874(a5): not implemented in this library (ILLEGAL).
; jsr $1874(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1874:
	illegal

;------------------------------------------------------------------------------
; jsr $1878(a5): not implemented in this library (ILLEGAL).
; jsr $1878(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1878:
	illegal

;------------------------------------------------------------------------------
; jsr $187c(a5): not implemented in this library (ILLEGAL).
; jsr $187c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_187c:
	illegal

;------------------------------------------------------------------------------
; jsr $1880(a5): not implemented in this library (ILLEGAL).
; jsr $1880(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1880:
	illegal

;------------------------------------------------------------------------------
; jsr $1884(a5): not implemented in this library (ILLEGAL).
; jsr $1884(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1884:
	illegal

;------------------------------------------------------------------------------
; Allocates a temporary string of d1 bytes (even-aligned) below $68(a5); garbage-collects when it would meet
; the string heap ($60(a5)). Returns the address in a0 and d0. Error 7 (out of memory).
; Piece $162 of the library (needs mod_173, mod_174)
;------------------------------------------------------------------------------
str_alloc_temp:
	movea.l	strtemp_free(a5),a0
	suba.w	d1,a0
	btst	#$0,d1
	beq.s	.l05092
	subq.l	#1,a0
.l05092:
	cmpa.l	str_heap_ptr(a5),a0
	bcc.s	.l050a2
	bsr.s	str_garbage_collect
	cmpa.l	str_heap_ptr(a5),a0
	bcs.w	err_out_of_memory
.l050a2:
	move.l	a0,strtemp_free(a5)
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; Compacts the string heap from $8a(a5) to $60(a5): keeps the blocks whose back-pointer still points at them,
; updates those pointers and sets $60(a5) to the new end. Preserves all registers.
; Piece $173 of the library
;------------------------------------------------------------------------------
str_garbage_collect:
	movem.l	d0-d1/a0-a2,-(sp)
	movea.l	heap_ptr4(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l050f0
.l050bc:
	move.w	(a0)+,d0
	movea.l	(a0)+,a2
	cmpa.l	(a2),a0
	bne.s	.l050ee
	move.w	d0,(a1)+
	move.l	a2,(a1)+
	move.l	a1,(a2)
	lsr.w	#2,d0
	bcc.s	.l050d0
	move.w	(a0)+,(a1)+
.l050d0:
	lsr.w	#1,d0
	bcc.s	.l050d6
	move.l	(a0)+,(a1)+
.l050d6:
	lsr.w	#1,d0
	bcs.s	.l050e0
	bra.s	.l050e4
.l050dc:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l050e0:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l050e4:
	dbra	d0,.l050dc
	cmpa.l	d1,a0
	bcs.s	.l050bc
	bra.s	.l050f4
.l050ee:
	adda.l	d0,a0
.l050f0:
	cmpa.l	d1,a0
	bcs.s	.l050bc
.l050f4:
	move.l	a1,str_heap_ptr(a5)
	movem.l	(sp)+,d0-d1/a0-a2
	rts

;------------------------------------------------------------------------------
; Single subtract: d0/d1 = d2/d3 - d0/d1 (negates d0/d1 and adds).
; Piece $167 of the library (needs mod_15f)
;------------------------------------------------------------------------------
fp_rsub_single:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Single add: d0/d1 = d0/d1 + d2/d3 (mantissa d0, d1 = exponent*2 + sign bit). Error 6 on overflow.
; Piece $15f of the library (needs mod_1d4, mod_1d5, mod_159)
;------------------------------------------------------------------------------
fp_add_single:
	move.w	d1,d6
	move.w	d3,d7
	asr.w	#1,d1
	scs	d5
	asr.w	#1,d3
	scs	d4
	sub.w	d1,d3
	ble.s	.l0514c
	cmpi.w	#$21,d3
	bcc.s	.l05146
	lsr.l	d3,d0
	move.w	d7,d1
	eor.b	d5,d4
	beq.s	.l05188
	subx.l	d0,d2
	move.l	d2,d0
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l05144
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l0517a
	swap	d0
	moveq	#-17,d4
.l05138:
	add.l	d0,d0
	dbmi	d4,.l05138
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l05144:
	rts
.l05146:
	move.l	d2,d0
	move.w	d7,d1
	rts
.l0514c:
	neg.w	d3
	cmpi.w	#$21,d3
	bcc.s	.l05196
	lsr.l	d3,d2
	move.w	d6,d1
	eor.b	d4,d5
	beq.s	.l05188
	subx.l	d2,d0
	bcc.s	.l05166
	neg.l	d0
	eori.w	#$1,d1
.l05166:
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l05186
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l0517a
	swap	d0
	moveq	#-17,d4
.l0517a:
	add.l	d0,d0
	dbmi	d4,.l0517a
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l05186:
	rts
.l05188:
	addx.l	d2,d0
	bcc.s	.l05186
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l05196:
	move.w	d6,d1
	rts

;------------------------------------------------------------------------------
; Returns single 0 (d0 = 0, d1 = $8000).
; Piece $1d5 of the library (needs mod_1d4)
;------------------------------------------------------------------------------
fp_zero_single:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Sets d1 = $8000 (the zero exponent).
; Piece $1d4 of the library
;------------------------------------------------------------------------------
fp_set_zero_exp:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Exponent overflowed in a multiply: overflow (error 6) when it went too big, else returns 0.
; Piece $1d6 of the library (needs mod_159, mod_1d5)
;------------------------------------------------------------------------------
fp_exp_out_of_range:
	tst.w	d1
	bmi.w	err_overflow
	moveq	#0,d4
	bra.s	fp_zero_single

;------------------------------------------------------------------------------
; Single multiply: d0/d1 = d0/d1 * d2/d3. Error 6 on overflow; underflow gives 0.
; Piece $16d of the library (needs mod_1d6, mod_1d5, mod_159)
;------------------------------------------------------------------------------
fp_mul_single:
	moveq	#0,d7
	bclr	d7,d1
	beq.s	.l051b4
	bchg	d7,d3
.l051b4:
	add.w	d3,d1
	bvs.s	fp_exp_out_of_range
	move.l	d2,d4
	move.l	d0,d5
	swap	d0
	move.w	d0,d6
	swap	d2
	mulu.w	d2,d0
	mulu.w	d5,d2
	mulu.w	d4,d6
	mulu.w	d5,d4
	add.l	d6,d2
	swap	d0
	addx.w	d7,d0
	clr.w	d4
	swap	d4
	add.l	d4,d2
	addx.w	d7,d0
	swap	d0
	move.w	d2,d5
	clr.w	d2
	swap	d2
	add.l	d2,d0
	bmi.s	.l051ee
	add.w	d5,d5
	addx.l	d0,d0
	beq.s	.l05202
	subq.w	#2,d1
	bvs.s	fp_zero_single
.l051ee:
	add.w	d5,d5
	addx.l	d7,d0
	bcs.s	.l051f6
	rts
.l051f6:
	bset	#$1f,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l05202:
	moveq	#0,d0
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Exponent overflowed in a divide: division by zero (11) if the divisor is 0, overflow (6) or 0.
; Piece $1d7 of the library (needs mod_1f0, mod_159, mod_1ca)
;------------------------------------------------------------------------------
fp_div_exp_out_of_range:
	tst.l	d0
	beq.w	err_division_by_zero
	tst.w	d1
	bmi.w	err_overflow
	bra.w	fp_zero_double

;------------------------------------------------------------------------------
; Divide with equal mantissas: result mantissa $80000000 (exponent adjusted). Error 11 if divisor 0.
; Piece $169 of the library (needs mod_1f0, mod_159, mod_1d7)
;------------------------------------------------------------------------------
fp_div_equal_mantissas:
	tst.l	d0
	beq.w	err_division_by_zero
	move.l	#$80000000,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts

;------------------------------------------------------------------------------
; Single divide: d0/d1 = d2/d3 / d0/d1. Errors 11 (division by zero), 6 (overflow).
;------------------------------------------------------------------------------
fp_div_single:
	bclr	#$0,d1
	beq.s	.l05238
	eori.w	#$1,d3
.l05238:
	sub.w	d1,d3
	bvs.s	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.w	d0
	beq.w	.l052fc
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l05250
	moveq	#-1,d3
	sub.l	d0,d2
	beq.s	fp_div_equal_mantissas
.l05250:
	swap	d0
	divu.w	d0,d2
	bvc.s	.l0527e
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	moveq	#-1,d4
.l05262:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l05262
	sub.l	d5,d2
	swap	d2
	tst.w	d2
	beq.s	.l05282
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	clr.w	d2
	sub.l	d5,d2
	bra.s	.l05292
.l0527e:
	move.w	d2,d4
	clr.w	d2
.l05282:
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l05292
.l0528c:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l0528c
.l05292:
	swap	d4
	swap	d0
	divu.w	d0,d2
	bvc.s	.l052b6
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	move.w	#$ffff,d4
.l052a8:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l052a8
	sub.l	d5,d2
	swap	d2
	bra.s	.l052ba
.l052b6:
	move.w	d2,d4
	clr.w	d2
.l052ba:
	move.w	d4,d5
	swap	d0
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l052ca
.l052c4:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l052c4
.l052ca:
	dbra	d3,.l052e4
	lsr.l	#1,d0
	cmp.l	d0,d2
	bcs.s	.l052e0
.l052d4:
	addq.l	#1,d4
	bcc.s	.l052e0
	roxr.l	#1,d4
.l052da:
	addq.w	#2,d1
	bvs.w	err_overflow
.l052e0:
	move.l	d4,d0
	rts
.l052e4:
	move.w	#$ff,ccr
	roxr.l	#1,d4
	bcc.s	.l052da
	addq.l	#1,d4
	bcc.s	.l052da
	roxr.l	#1,d4
	addq.w	#4,d1
	bvs.w	err_overflow
	move.l	d4,d0
	rts
.l052fc:
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l0530a
	moveq	#-1,d3
	sub.l	d0,d2
	beq.w	fp_div_equal_mantissas
.l0530a:
	swap	d0
	divu.w	d0,d2
	move.w	d2,d4
	swap	d4
	clr.w	d2
	divu.w	d0,d2
	move.w	d2,d4
	dbra	d3,.l052e4
	swap	d2
	lsr.w	#1,d0
	cmp.w	d0,d2
	bcc.s	.l052d4
	move.l	d4,d0
	rts

;------------------------------------------------------------------------------
; v_opnvwk (VDI 100) with intin = 1,1,...,1,2 (11 words).
; Piece $1e5 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_open_virtual_workstation:
	move.l	#$640000,vdi_control(a5)               ; v_opnvwk (100)
	move.w	#$b,$4ce(a5)
	moveq	#10,d0
	lea	vdi_intin(a5),a0
.l0533c:
	move.w	#$1,(a0)+
	dbra	d0,.l0533c
	addq.w	#1,-(a0)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; v_clsvwk (VDI 101).
; Piece $1f8 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_close_virtual_workstation:
	move.l	#$650000,vdi_control(a5)               ; v_clsvwk (101)
	clr.w	$4ce(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; NDC: scales the x,y size pair at a0 by the window width/height ($316/$318(a5)).
; Piece $1f9 of the library (needs mod_150, mod_151, mod_1eb)
;------------------------------------------------------------------------------
ndc_scale_size:
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$316(a5),d1
	swap	d1
	move.w	d1,(a0)+
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$318(a5),d1
	swap	d1
	move.w	d1,(a0)
	rts

;------------------------------------------------------------------------------
; VDI call for CIRCLE/PCIRCLE with start/end: with NDC on, transforms the centre and scales the radius at $4ea(a5).
;------------------------------------------------------------------------------
vdi_arc_ndc:
	tst.b	ndc_on(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_first_point
	lea	$4ea(a5),a0
	bra.s	vdi_scale_size_and_call

;------------------------------------------------------------------------------
; VDI call for PCIRCLE: with NDC on, transforms the centre and scales the radius at $4e6(a5).
;------------------------------------------------------------------------------
vdi_pcircle_ndc:
	tst.b	ndc_on(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_first_point
	lea	$4e6(a5),a0
	bra.s	vdi_scale_size_and_call

;------------------------------------------------------------------------------
; VDI call for the ELLIPSE family: with NDC on, transforms the centre and scales the radii at $4e2(a5).
;------------------------------------------------------------------------------
vdi_ellipse_ndc:
	tst.b	ndc_on(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_first_point
	lea	$4e2(a5),a0

;------------------------------------------------------------------------------
; Scales the size pair at a0 (ndc_scale_size), then makes the VDI call.
;------------------------------------------------------------------------------
vdi_scale_size_and_call:
	bsr.s	ndc_scale_size
	bra.s	vdi_call

;------------------------------------------------------------------------------
; VDI call whose first ptsin pair is a size (line width, text height): scaled when NDC is on.
;------------------------------------------------------------------------------
vdi_call_scale_first:
	tst.b	ndc_on(a5)
	beq.s	vdi_call
	lea	input_line(a5),a0
	bra.s	vdi_scale_size_and_call

;------------------------------------------------------------------------------
; NDC: transforms the first point of ptsin ($4de(a5)).
;------------------------------------------------------------------------------
ndc_transform_first_point:
	moveq	#1,d0

;------------------------------------------------------------------------------
; NDC: transforms d0 points of ptsin ($4de(a5)).
;------------------------------------------------------------------------------
ndc_transform_ptsin:
	lea	input_line(a5),a0

;------------------------------------------------------------------------------
; NDC: transforms d0 points at a0 from 0..32767 normalised coordinates into the rectangle at $312(a5)
; (y counted upwards).
;------------------------------------------------------------------------------
ndc_transform_points:
	move.w	d7,-(sp)
	move.w	d6,-(sp)
	movem.w	ndc_rect(a5),d4-d7
	bra.s	.l053d8
.l053be:
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	d6,d1
	swap	d1
	add.w	d4,d1
	move.w	d1,(a0)+
	move.w	(a0),d1
	not.w	d1
	add.w	d1,d1
	mulu.w	d7,d1
	swap	d1
	add.w	d5,d1
	move.w	d1,(a0)+
.l053d8:
	dbra	d0,.l053be
	move.w	(sp)+,d6
	move.w	(sp)+,d7
	rts

;------------------------------------------------------------------------------
; VDI call with ptsin at $4de(a5); with NDC on first transforms contrl[1] ($4ca(a5)) points.
;------------------------------------------------------------------------------
vdi_call_ndc:
	tst.b	ndc_on(a5)
	beq.s	vdi_call
	move.w	$4ca(a5),d0
	bsr.s	ndc_transform_ptsin

;------------------------------------------------------------------------------
; VDI call with ptsin at $4de(a5).
;------------------------------------------------------------------------------
vdi_call:
	lea	input_line(a5),a2

;------------------------------------------------------------------------------
; VDI call with ptsin at a2: builds the parameter block at $4a6(a5) (contrl $4c8, intin $718, ptsin a2,
; intout $4de, ptsout $52e) and calls trap #2 with d0 = 115.
;------------------------------------------------------------------------------
vdi_call_ptsin_a2:
	lea	gem_pb(a5),a0
	move.l	a0,d1
	lea	vdi_control(a5),a1
	move.l	a1,(a0)+
	lea	vdi_intin(a5),a1
	move.l	a1,(a0)+
	move.l	a2,(a0)+
	lea	input_line(a5),a2
	move.l	a2,(a0)+
	lea	aes_addrout(a5),a1
	move.l	a1,(a0)
	moveq	#115,d0                         ; VDI magic for trap #2
	bra.w	gem_trap_disable_events

;------------------------------------------------------------------------------
; x + 0.5 (single) by a full add; used by fp_add_half_single for small or large exponents.
; Piece $15e of the library (needs mod_15f)
;------------------------------------------------------------------------------
fp_add_half_single_slow:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_add_single

;------------------------------------------------------------------------------
; Single d0/d1 + 0.5 (rounding helper): adds the half-unit bit directly into the mantissa when possible.
;------------------------------------------------------------------------------
fp_add_half_single:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l05448
	subq.w	#2,d6
	blt.s	fp_add_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l0543e
	rts
.l0543e:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l05448:
	subq.w	#2,d6
	blt.s	fp_add_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l0545c
	rts
.l0545c:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 0.5 (single) by a full subtract.
; Piece $15d of the library (needs mod_167)
;------------------------------------------------------------------------------
fp_sub_half_single_slow:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$80000000,d0
	moveq	#2,d1
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single d0/d1 - 0.5 (rounding helper).
;------------------------------------------------------------------------------
fp_sub_half_single:
	move.w	d1,d6
	asr.w	#1,d6
	bcc.s	.l05496
	subq.w	#2,d6
	blt.s	fp_sub_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l0548c
	rts
.l0548c:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l05496:
	subq.w	#2,d6
	blt.s	fp_sub_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l054aa
	rts
.l054aa:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x + 0.5 (double) by a full add.
; Piece $15b of the library (needs mod_160)
;------------------------------------------------------------------------------
fp_add_half_double_slow:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Double d0/d4/d1 + 0.5 (rounding helper).
;------------------------------------------------------------------------------
fp_add_half_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l054f8
	subq.w	#2,d6
	blt.s	fp_add_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l054e0
	add.l	d6,d4
	bcs.s	.l054de
	rts
.l054de:
	moveq	#1,d6
.l054e0:
	add.l	d6,d0
	bcs.s	.l054e6
	rts
.l054e6:
	addq.l	#1,d4
	bcc.s	.l054ec
	addq.l	#1,d0
.l054ec:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l054f8:
	subq.w	#2,d6
	blt.s	fp_add_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l05514
	sub.l	d6,d4
	bcs.s	.l05512
	rts
.l05512:
	moveq	#1,d6
.l05514:
	sub.l	d6,d0
	bpl.s	.l0551a
	rts
.l0551a:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 0.5 (double) by a full subtract.
; Piece $15c of the library (needs mod_168)
;------------------------------------------------------------------------------
fp_sub_half_double_slow:
	move.l	d0,d2
	move.w	d1,d3
	move.l	d4,d5
	move.l	#$80000000,d0
	moveq	#0,d4
	moveq	#2,d1
	bra.s	fp_rsub_double

;------------------------------------------------------------------------------
; Double d0/d4/d1 - 0.5 (rounding helper).
;------------------------------------------------------------------------------
fp_sub_half_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcc.s	.l0556e
	subq.w	#2,d6
	blt.s	fp_sub_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l05556
	add.l	d6,d4
	bcs.s	.l05554
	rts
.l05554:
	moveq	#1,d6
.l05556:
	add.l	d6,d0
	bcs.s	.l0555c
	rts
.l0555c:
	addq.l	#1,d4
	bcc.s	.l05562
	addq.l	#1,d0
.l05562:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l0556e:
	subq.w	#2,d6
	blt.s	fp_sub_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l0558a
	sub.l	d6,d4
	bcs.s	.l05588
	rts
.l05588:
	moveq	#1,d6
.l0558a:
	sub.l	d6,d0
	bpl.s	.l05590
	rts
.l05590:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; Double subtract: d0/d4/d1 = d2/d5/d3 - d0/d4/d1.
; Piece $168 of the library (needs mod_160)
;------------------------------------------------------------------------------
fp_rsub_double:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Double add: d0/d4/d1 = d0/d4/d1 + d2/d5/d3 (mantissa d0:d4, d1 = exponent*2 + sign). Error 6 on overflow.
; Piece $160 of the library (needs mod_159, mod_1ca)
;------------------------------------------------------------------------------
fp_add_double:
	move.w	d1,d6
	eor.w	d3,d6
	moveq	#1,d7
	and.w	d7,d6
	move.w	d6,-(sp)
	move.w	d1,d6
	asr.w	d7,d1
	move.w	d3,d7
	asr.w	#1,d3
	sub.w	d3,d1
	bge.s	.l055ba
	neg.w	d1
	exg	d0,d2
	exg	d4,d5
	exg	d6,d7
.l055ba:
	move.w	d1,d3
	move.w	d6,d1
	cmpi.w	#$41,d3
	bcc.s	.l05600
	cmpi.w	#$20,d3
	bcs.s	.l055d6
	move.l	d2,d5
	moveq	#0,d2
	subi.w	#$20,d3
	lsr.l	d3,d5
	bra.s	.l055ea
.l055d6:
	move.l	d2,d6
	lsr.l	d3,d2
	lsr.l	d3,d5
	move.w	sr,d7
	neg.w	d3
	addi.w	#$20,d3
	asl.l	d3,d6
	or.l	d6,d5
	move.w	d7,ccr
.l055ea:
	tst.w	(sp)+
	bne.s	.l05604
	addx.l	d5,d4
	addx.l	d2,d0
	bcc.s	.l055fe
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	bvs.w	err_overflow
.l055fe:
	rts
.l05600:
	addq.l	#2,sp
	rts
.l05604:
	subx.l	d5,d4
	subx.l	d2,d0
	bcc.s	.l05612
	neg.l	d4
	negx.l	d0
	eori.w	#$1,d1
.l05612:
	tst.l	d0
	bmi.s	.l055fe
	bne.s	.l0561c
	tst.l	d4
	beq.s	fp_zero_double
.l0561c:
	clr.w	d6
	tst.l	d0
	bne.s	.l0562a
	move.l	d4,d0
	moveq	#0,d4
	subi.w	#$20,d6
.l0562a:
	cmpi.l	#$10000,d0
	bcc.s	.l0563e
	swap	d0
	swap	d4
	move.w	d4,d0
	clr.w	d4
	subi.w	#$10,d6
.l0563e:
	tst.l	d0
	bmi.s	.l0564c
	subq.w	#1,d6
.l05644:
	add.l	d4,d4
	addx.l	d0,d0
	dbmi	d6,.l05644
.l0564c:
	add.w	d6,d6
	add.w	d6,d1
	bvs.s	fp_zero_double
	rts

;------------------------------------------------------------------------------
; Returns double 0 (d0 = d4 = 0, d1 = $8000).
; Piece $1ca of the library
;------------------------------------------------------------------------------
fp_zero_double:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Double divide: d0/d4/d1 = d2/d5/d3 / d0/d4/d1 (64-step restoring division). Errors 11, 6.
; Piece $16a of the library (needs mod_1d7, mod_1f0, mod_159)
;------------------------------------------------------------------------------
fp_div_double:
	bclr	#$0,d1
	beq.s	.l05668
	eori.w	#$1,d3
.l05668:
	sub.w	d1,d3
	bvs.w	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.l	d0
	beq.w	err_division_by_zero
	clr.w	-(sp)
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l05684
	add.l	d4,d5
	addx.l	d0,d2
	subq.w	#1,(sp)
.l05684:
	moveq	#64,d3
	move.w	#$ff,ccr
	bra.s	.l05696
.l0568c:
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l05696
	add.l	d4,d5
	addx.l	d0,d2
.l05696:
	addx.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcs.s	.l056a6
.l056a0:
	dbra	d3,.l0568c
	bra.s	.l056c6
.l056a6:
	subq.w	#1,d3
	bmi.s	.l056bc
.l056aa:
	sub.l	d4,d5
	subx.l	d0,d2
	add.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcc.s	.l056a0
	dbra	d3,.l056aa
.l056bc:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l056dc
	bne.s	.l056d4
.l056c6:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l056dc
	sub.l	d4,d5
	subx.l	d0,d2
	bcs.s	.l056fc
.l056d4:
	addq.l	#1,d7
	bcc.s	.l056fc
	addq.l	#1,d6
	bcc.s	.l056fc
.l056dc:
	move.w	#$ff,ccr
	roxr.l	#1,d6
	roxr.l	#1,d7
	bcc.s	.l056f6
	addq.l	#1,d7
	bcc.s	.l056f6
	addq.l	#1,d6
	bcc.s	.l056f6
	roxr.l	#1,d6
	addq.w	#2,d1
	bvs.w	err_overflow
.l056f6:
	addq.w	#2,d1
	bvs.w	err_overflow
.l056fc:
	move.l	d7,d4
	move.l	d6,d0
	rts

;------------------------------------------------------------------------------
; Double multiply exponent overflow: restores a5 and goes to fp_exp_out_of_range.
; Piece $16e of the library (needs mod_1d6, mod_1ca, mod_159)
;------------------------------------------------------------------------------
fp_mul_double_exp_out_of_range:
	suba.w	#$c,a5
	bra.w	fp_exp_out_of_range

;------------------------------------------------------------------------------
; Double multiply: d0/d4/d1 = d0/d4/d1 * d2/d5/d3. Builds the 128-bit product in the 12 bytes at 0(a5).
; Error 6 on overflow; underflow gives 0.
;------------------------------------------------------------------------------
fp_mul_double:
	moveq	#0,d7
	move.l	d7,(a5)+
	move.l	d7,(a5)+
	move.l	d7,(a5)+
	bclr	#$0,d1
	beq.s	.l0571c
	eori.w	#$1,d3
.l0571c:
	add.w	d3,d1
	bvs.s	fp_mul_double_exp_out_of_range
	clr.w	d3
	move.w	d4,d6
	mulu.w	d5,d6
	move.l	d6,(a5)
	move.l	d4,d6
	swap	d6
	mulu.w	d5,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05738
	addq.w	#1,-sort_state(a5)
.l05738:
	move.l	d5,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05748
	addq.w	#1,-sort_state(a5)
.l05748:
	move.l	d4,d6
	swap	d6
	move.l	d5,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,-(a5)
	bcc.s	.l0575a
	addq.w	#1,-$2(a5)
.l0575a:
	move.l	d0,d6
	mulu.w	d5,d6
	add.l	d6,(a5)
	bcc.s	.l05766
	addq.w	#1,-$2(a5)
.l05766:
	move.w	d4,d6
	mulu.w	d2,d6
	add.l	d6,(a5)
	bcc.s	.l05772
	addq.w	#1,-$2(a5)
.l05772:
	move.l	d5,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05782
	addq.w	#1,-sort_state(a5)
.l05782:
	move.l	d4,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05792
	addq.w	#1,-sort_state(a5)
.l05792:
	move.l	d0,d6
	swap	d6
	mulu.w	d5,d6
	add.l	d6,-$2(a5)
	bcc.s	.l057a2
	addq.w	#1,-sort_state(a5)
.l057a2:
	move.l	d2,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l057b2
	addq.w	#1,-sort_state(a5)
.l057b2:
	move.l	d0,d6
	mulu.w	d2,d6
	add.l	d6,-(a5)
	bcc.s	.l057be
	addq.w	#1,-$2(a5)
.l057be:
	move.l	d5,d6
	swap	d6
	move.l	d0,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l057d0
	addq.w	#1,-$2(a5)
.l057d0:
	move.l	d2,d6
	move.l	d4,d7
	swap	d7
	swap	d6
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l057e2
	addq.w	#1,-$2(a5)
.l057e2:
	move.l	d0,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l057f2
	addq.w	#1,-sort_state(a5)
.l057f2:
	move.l	d2,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05802
	addq.w	#1,-sort_state(a5)
.l05802:
	move.l	d0,d6
	move.l	d2,d7
	swap	d6
	swap	d7
	mulu.w	d7,d6
	move.w	4(a5),d3
	move.l	(a5),d4
	move.l	-(a5),d0
	add.l	d6,d0
	bmi.s	.l05826
	beq.s	.l05830
	add.w	d3,d3
	addx.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	bvs.w	fp_zero_double
.l05826:
	tst.w	d3
	bpl.s	.l0582e
	addq.l	#1,d4
	bcs.s	.l0583a
.l0582e:
	rts
.l05830:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l0583a:
	addq.l	#1,d0
	bcc.s	.l0582e
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts

;------------------------------------------------------------------------------
; Compare result: CCR = 0 (greater).
; Piece $1d8 of the library
;------------------------------------------------------------------------------
fp_cmp_ret_gt:
	move.w	#$0,ccr
	rts

;------------------------------------------------------------------------------
; Compare result: CCR = Z (equal).
;------------------------------------------------------------------------------
fp_cmp_ret_eq:
	move.w	#$4,ccr
	rts

;------------------------------------------------------------------------------
; Compares d0/d1 with d2/d3 (sign, exponent, then mantissa high long); returns CCR like cmp (C = less, Z = equal).
; Double callers compare the low longs themselves.
;------------------------------------------------------------------------------
fp_cmp:
	move.w	d3,-(sp)
	eor.w	d1,d3
	andi.w	#$1,d3
	beq.s	.l0586c
	move.w	(sp)+,d3
	btst	#$0,d1
	beq.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l0586c:
	move.w	(sp)+,d3
	cmp.w	d1,d3
	beq.s	.l0587a
	blt.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l0587a:
	cmp.l	d2,d0
	beq.s	fp_cmp_ret_eq
	rts
	cmp.w	d1,d3
	beq.s	.l0588c
	bge.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l0588c:
	cmp.l	d0,d2
	beq.s	fp_cmp_ret_eq
	rts

;------------------------------------------------------------------------------
; Converts the long d0 to floating point (d0 = mantissa, d1 = exponent/sign; also valid as a double with d4 = 0).
; Piece $1d9 of the library (needs mod_1d4)
;------------------------------------------------------------------------------
fp_from_long:
	moveq	#64,d1
	tst.l	d0
	beq.w	fp_set_zero_exp
	bpl.s	.l058a2
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l058ba
.l058a2:
	cmpi.l	#$8000,d0
	bcc.s	.l058b0
	subi.w	#$20,d1
	swap	d0
.l058b0:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l058b0
	subq.w	#1,d1
.l058ba:
	rts

;------------------------------------------------------------------------------
; Converts the float d0/d1 to a long in d0 (truncating). Error 6 when out of range.
; Piece $1da of the library (needs mod_159)
;------------------------------------------------------------------------------
fp_to_long:
	tst.w	d1
	bmi.s	.l058fa
	lsr.w	#1,d1
	beq.s	.l058fa
	bcs.s	.l058d8
	cmpi.w	#$20,d1
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	rts
.l058d8:
	cmpi.w	#$20,d1
	beq.s	.l058ee
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	neg.l	d0
	rts
.l058ee:
	cmpi.l	#$80000000,d0
	bne.w	err_overflow
	rts
.l058fa:
	moveq	#0,d0
	rts

; Number bases for VAL: 4 entries of (base word, base as a float): 10, 16, 2, 8.
; Piece $18c of the library (needs mod_16e, mod_1d9, mod_160, mod_159, mod_1db, mod_16a)
radix_table:
	dc.w	$000a,$a000,$0000,$0000,$0000,$0008,$0010,$8000
	dc.w	$0000,$0000,$0000,$000a,$0002,$8000,$0000,$0000
	dc.w	$0000,$0004,$0008,$8000,$0000,$0000,$0000,$0008

; Doubles 10^1, 10^2, 10^4, ... 10^2048 (mantissa 8 bytes, exponent word); 10^4096 follows at pow10_4096.
; Piece $1db of the library (needs mod_16e)
pow10_table:
	dc.w	$a000,$0000,$0000,$0000,$0008,$c800,$0000,$0000
	dc.w	$0000,$000e,$9c40,$0000,$0000,$0000,$001c,$bebc
	dc.w	$2000,$0000,$0000,$0036,$8e1b,$c9bf,$0400,$0000
	dc.w	$006c,$9dc5,$ada8,$2b70,$b59e,$00d6,$c278,$1f49
	dc.w	$ffcf,$a6d5,$01aa,$93ba,$47c9,$80e9,$8cdf,$0354
	dc.w	$aa7e,$ebfb,$9df9,$de8c,$06a6,$e319,$a0ae,$a60e
	dc.w	$91c2,$0d4a,$c976,$7586,$8175,$0c0f,$1a94,$9e8b
	dc.w	$3b5d,$c53d,$5dd7,$3528

; The last entry of pow10_table: 10^4096.
pow10_4096:
	dc.w	$c460,$5202,$8a20,$9779,$6a4e

;------------------------------------------------------------------------------
; Parses a number from a3 (end a4): sign, &H/&O/&B/&D or $/% prefixes, digits, point, E/D exponent.
; Returns the double in d0/d4/d1; $b0(a5) = digits read. Error 6 on overflow.
;------------------------------------------------------------------------------
str_to_double:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	moveq	#0,d2
	move.w	d2,num_digit_count(a5)
.l059be:
	bsr.w	parse_next_char
	cmpi.b	#$9,d2
	beq.s	.l059be
	cmpi.b	#$20,d2
	beq.s	.l059be
	lea	radix_table(pc),a2
	clr.w	-(sp)
	cmpi.b	#$2b,d2
	beq.s	.l059e4
	cmpi.b	#$2d,d2
	bne.s	.l059e8
	move.w	#$ffff,(sp)
.l059e4:
	bsr.w	parse_next_char
.l059e8:
	cmpi.b	#$24,d2
	beq.s	.l05a3c
	cmpi.b	#$25,d2
	beq.s	.l05a38
	cmpi.b	#$26,d2
	bne.s	.l05a44
	bsr.w	parse_next_char
	cmpi.b	#$48,d2
	beq.s	.l05a3c
	cmpi.b	#$44,d2
	beq.s	.l05a40
	cmpi.b	#$42,d2
	beq.s	.l05a38
	cmpi.b	#$4f,d2
	beq.s	.l05a34
	cmpi.b	#$68,d2
	beq.s	.l05a3c
	cmpi.b	#$64,d2
	beq.s	.l05a40
	cmpi.b	#$62,d2
	beq.s	.l05a38
	cmpi.b	#$6f,d2
	beq.s	.l05a34
	adda.w	#$24,a2
	bra.s	.l05a44
.l05a34:
	adda.w	#$c,a2
.l05a38:
	adda.w	#$c,a2
.l05a3c:
	adda.w	#$c,a2
.l05a40:
	bsr.w	parse_next_char
.l05a44:
	cmpi.b	#$2d,d2
	bne.s	.l05a58
	not.w	(sp)
	bne.s	.l05a54
	movea.l	a3,a4
	clr.b	d2
	bra.s	.l05a58
.l05a54:
	bsr.w	parse_next_char
.l05a58:
	clr.w	-(sp)
.l05a5a:
	cmpi.b	#$2e,d2
	bne.s	.l05a68
	move.w	#$ffff,(sp)
	bsr.w	parse_next_char
.l05a68:
	cmpi.b	#$30,d2
	bcs.s	.l05ac4
	addq.w	#1,num_digit_count(a5)
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l05a8e
	subq.b	#7,d2
	cmpi.b	#$a,d2
	bcs.s	.l05ac0
	cmpi.b	#$2a,d2
	bcs.s	.l05a8e
	subi.b	#$20,d2
.l05a8e:
	cmp.w	(a2),d2
	bcc.s	.l05ac0
	move.l	d2,-(sp)
	move.l	2(a2),d2
	move.l	6(a2),d5
	move.w	$a(a2),d3
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	move.l	(sp)+,d0
	bsr.w	fp_from_long
	bsr.w	fp_add_double
	bsr.w	parse_next_char
	tst.w	(sp)
	beq.s	.l05a5a
	subq.w	#1,(sp)
	bra.s	.l05a68
.l05ac0:
	move.b	-$1(a3),d2
.l05ac4:
	moveq	#0,d5
	tst.w	(sp)
	beq.s	.l05acc
	addq.w	#1,(sp)
.l05acc:
	cmpi.b	#$65,d2
	beq.s	.l05ae4
	cmpi.b	#$45,d2
	beq.s	.l05ae4
	cmpi.b	#$64,d2
	beq.s	.l05ae4
	cmpi.b	#$44,d2
	bne.s	.l05b3e
.l05ae4:
	bsr.w	parse_next_char
	moveq	#0,d7
	cmpi.b	#$2b,d2
	beq.s	.l05af8
	cmpi.b	#$2d,d2
	bne.s	.l05afc
	moveq	#-1,d7
.l05af8:
	bsr.w	parse_next_char
.l05afc:
	move.w	(a2),d3
.l05afe:
	cmpi.b	#$30,d2
	bcs.s	.l05b38
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l05b22
	subi.b	#$7,d2
	cmpi.b	#$a,d2
	bcs.s	.l05b38
	cmpi.b	#$2a,d2
	bcs.s	.l05b22
	subi.b	#$20,d2
.l05b22:
	cmp.b	d3,d2
	bcc.s	.l05b38
	cmpi.l	#$ffff,d5
	bcc.s	.l05b32
	mulu.w	d3,d5
	add.l	d2,d5
.l05b32:
	bsr.w	parse_next_char
	bra.s	.l05afe
.l05b38:
	tst.w	d7
	bpl.s	.l05b3e
	neg.l	d5
.l05b3e:
	moveq	#0,d2
	move.w	(sp),d2
	ext.l	d2
	add.l	d5,d2
	beq.s	.l05b98
	smi	d7
	bpl.s	.l05b4e
	neg.l	d2
.l05b4e:
	cmpi.l	#$3fff,d2
	bcs.s	.l05b5e
.l05b56:
	tst.b	d7
	bne.s	.l05ba8
	bra.w	err_overflow
.l05b5e:
	move.w	(a2),d3
	cmpi.w	#$a,d3
	beq.s	.l05bb4
	cmpi.w	#$2,d3
	bne.s	.l05b6e
	clr.w	d3
.l05b6e:
	cmpi.w	#$8,d3
	bne.s	.l05b76
	moveq	#2,d3
.l05b76:
	cmpi.w	#$10,d3
	bne.s	.l05b7e
	moveq	#3,d3
.l05b7e:
	add.w	d2,d2
	tst.b	d7
	bmi.s	.l05b90
.l05b84:
	add.w	d2,d1
	bvs.w	err_overflow
	dbra	d3,.l05b84
	bra.s	.l05b98
.l05b90:
	sub.w	d2,d1
	bvs.s	.l05ba8
	dbra	d3,.l05b90
.l05b98:
	tst.w	2(sp)
	beq.s	.l05ba4
	tst.l	d0
	beq.s	.l05ba4
	addq.w	#1,d1
.l05ba4:
	addq.l	#4,sp
	rts
.l05ba8:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	addq.l	#4,sp
	rts
.l05bb4:
	move.w	d2,d3
	cmpi.w	#$1388,d3
	bcc.s	.l05b56
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,-(sp)
	bsr.s	pow10_double
	move.w	(sp)+,d3
	tst.b	d7
	bne.s	.l05bd0
	bsr.w	fp_mul_double
	bra.s	.l05b98
.l05bd0:
	bsr.w	fp_div_double
	bra.s	.l05b98

;------------------------------------------------------------------------------
; Returns 10^d3 (d3 < 8192) as a double in d0/d4/d1, multiplying the pow10_table entries for d3's bits.
;------------------------------------------------------------------------------
pow10_double:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$2,d1
	movem.l	d2-d3/d5-d7/a2,-(sp)
	moveq	#12,d6
	lea	pow10_4096(pc),a2
.l05bec:
	move.w	d6,-(sp)
	btst	d6,d3
	beq.s	.l05c0c
	movem.w	d3/d6,-(sp)
	move.l	(a2),d2
	move.l	4(a2),d5
	move.w	8(a2),d3
	move.l	a2,-(sp)
	bsr.w	fp_mul_double
	movea.l	(sp)+,a2
	movem.w	(sp)+,d3/d6
.l05c0c:
	subq.l	#8,a2
	subq.l	#2,a2
	move.w	(sp)+,d6
	dbra	d6,.l05bec
	movem.l	(sp)+,d2-d3/d5-d7/a2
	rts

;------------------------------------------------------------------------------
; Next character of the number being parsed: d2 = byte at a3 (a3 advanced), 0 past the end (a4).
;------------------------------------------------------------------------------
parse_next_char:
	moveq	#0,d2
	move.b	(a3)+,d2
	cmpa.l	a3,a4
	bcs.s	.l05c26
	rts
.l05c26:
	clr.b	d2
	rts

;------------------------------------------------------------------------------
; Converts the float in d0/d4/d1 to decimal text at a3 (sign or space first); d6 <> 0 for double.
; Fixed or exponent form by the size and the flags $5e6/$5e7(a5); exponent letter E (single) or D (double).
; Piece $16b of the library (needs mod_1d9, mod_16d, mod_1da, mod_1db, mod_16a, mod_16e, mod_1d8, mod_160, mod_15f)
;------------------------------------------------------------------------------
double_to_str:
	moveq	#45,d2
	bclr	#$0,d1
	bne.s	.l05c34
	moveq	#32,d2
.l05c34:
	move.b	d2,(a3)+
	tst.l	d0
	beq.w	num_str_zero
	movem.l	d0-d1/d4,-(sp)
	move.w	d1,d0
	asr.w	#1,d0
	ext.l	d0
	subi.l	#$15,d0
	tst.w	d6
	bne.s	.l05c56
	subi.l	#$20,d0
.l05c56:
	move.w	d6,-(sp)
	bsr.w	fp_from_long
	move.l	#$9a209a7e,d2                   ; log10(2), to estimate the decimal exponent
	move.w	#$fffe,d3
	bsr.w	fp_mul_single
	bsr.w	fp_to_long
	move.w	(sp)+,d6
	movem.l	(sp)+,d2-d3/d5
	movem.w	d0/d6,-(sp)
	move.w	d3,d7
	move.w	d0,d3
	bpl.s	.l05c88
	neg.w	d3
	cmpi.w	#$1344,d3
	bcc.w	num_str_zero_drop
.l05c88:
	bsr.w	pow10_double
	move.w	d7,d3
	tst.w	(sp)
	bmi.s	.l05c98
	bsr.w	fp_div_double
	bra.s	.l05c9c
.l05c98:
	bsr.w	fp_mul_double
.l05c9c:
	tst.w	2(sp)
	beq.s	.l05cc8
.l05ca2:
	move.l	#$98967fe6,d2
	move.w	#$30,d3
	bsr.w	fp_cmp
	beq.s	.l05cb6
	bcc.w	num_str_digits_single
.l05cb6:
	move.l	#$a0000000,d2
	move.w	#$8,d3
	bsr.w	fp_mul_single
	subq.w	#1,(sp)
	bra.s	.l05ca2
.l05cc8:
	move.l	#$8e1bc9bf,d2
	move.l	#$3ffff9d,d5
	move.w	#$6c,d3
	bsr.w	fp_cmp
	bne.s	.l05ce0
	cmp.l	d5,d4
.l05ce0:
	beq.s	.l05ce4
	bcc.s	.l05cf8
.l05ce4:
	move.l	#$a0000000,d2
	moveq	#0,d5
	move.w	#$8,d3
	bsr.w	fp_mul_double
	subq.w	#1,(sp)
	bra.s	.l05cc8
.l05cf8:
	move.l	#$80000000,d2
	moveq	#0,d5
	clr.w	d3
	bsr.w	fp_add_double
	lsr.w	#1,d1
	neg.w	d1
	addi.w	#$3f,d1
.l05d0e:
	lsr.l	#1,d0
	roxr.l	#1,d4
	dbra	d1,.l05d0e
	addi.w	#$10,(sp)
	bmi.s	.l05d3c
	tst.b	using_state(a5)
	bne.s	.l05d52
	tst.b	num_fixed_form(a5)
	bne.s	.l05d2e
	cmpi.w	#$e,(sp)
	bcc.s	.l05d52
.l05d2e:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l05d54
	move.w	#$28,d7
	bra.s	.l05d54
.l05d3c:
	tst.b	using_state(a5)
	bne.s	.l05d52
	lea	pow10_quad_table(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l05d8c
	tst.b	num_fixed_form(a5)
	bne.s	.l05d8c
.l05d52:
	clr.w	d7
.l05d54:
	lea	pow10_quad_table(pc),a2
.l05d58:
	moveq	#48,d6
	move.l	(a2),d3
.l05d5c:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l05d5c
	bne.s	.l05d6c
	tst.l	d4
	beq.s	.l05d74
.l05d6c:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l05d74:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l05d80
	subq.l	#8,a2
.l05d80:
	dbra	d7,.l05d58
	tst.l	d4
	bne.s	.l05d8c
	tst.l	d0
	beq.s	.l05de8
.l05d8c:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l05db8
	tst.b	using_state(a5)
	bne.s	.l05db8
	not.w	d6
	beq.s	.l05da6
	tst.b	num_fixed_form(a5)
	beq.s	.l05db8
.l05da6:
	cmpi.w	#$20,d6
	bcs.s	.l05db0
	move.w	#$20,d6
.l05db0:
	move.b	#$30,(a3)+
	dbra	d6,.l05db0
.l05db8:
	moveq	#48,d6
	move.l	(a2),d3
.l05dbc:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l05dbc
	bne.s	.l05dcc
	tst.l	d4
	beq.s	.l05dd4
.l05dcc:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l05dd4:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l05de0
	subq.l	#8,a2
.l05de0:
	tst.l	d4
	bne.s	.l05db8
	tst.l	d0
	bne.s	.l05db8
.l05de8:
	moveq	#68,d6

;------------------------------------------------------------------------------
; Number formatting: appends the exponent (letter in d6, sign, digits) when required; drops 2 stack words.
;------------------------------------------------------------------------------
num_str_exponent:
	tst.b	using_state(a5)
	bne.s	.l05e12
	tst.b	num_fixed_form(a5)
	bne.s	.l05e02
	cmpi.w	#$fffe,(sp)
	blt.s	.l05e06
	cmpi.w	#$8,(sp)
	bge.s	.l05e06
.l05e02:
	addq.w	#4,sp
	rts
.l05e06:
	cmpi.b	#$44,d6
	bne.s	.l05e12
	cmpi.w	#$e,(sp)
	bcs.s	.l05e02
.l05e12:
	move.b	d6,(a3)+
	moveq	#43,d2
	move.w	(sp)+,d6
	bpl.s	.l05e1e
	neg.w	d6
	moveq	#45,d2
.l05e1e:
	move.b	d2,(a3)+
	tst.w	d6
	bne.s	.l05e2c
	move.b	#$30,(a3)+
	addq.l	#2,sp
	rts
.l05e2c:
	lea	exp_digit_divisors(pc),a2
.l05e30:
	move.w	(a2)+,d0
	moveq	#47,d7
	addq.w	#1,d7
	cmp.w	d0,d6
	bcs.s	.l05e30
.l05e3a:
	moveq	#48,d7
.l05e3c:
	addq.w	#1,d7
	sub.w	d0,d6
	bhi.s	.l05e3c
	beq.s	.l05e48
	add.w	d0,d6
	subq.w	#1,d7
.l05e48:
	move.b	d7,(a3)+
	move.w	(a2)+,d0
	bne.s	.l05e3a
	addq.l	#2,sp
	rts

; 1000, 100, 10, 1, 0: divisors for writing the exponent digits.
exp_digit_divisors:
	dc.w	$03e8,$0064,$000a,$0001,$0000

;------------------------------------------------------------------------------
; Number formatting for singles: rounds and writes the digits from a 32-bit integer using pow10_long_table.
;------------------------------------------------------------------------------
num_str_digits_single:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_add_single
	bsr.w	fp_to_long
	addq.w	#7,(sp)
	bmi.s	.l05e90
	tst.b	using_state(a5)
	bne.s	.l05ea6
	tst.b	num_fixed_form(a5)
	bne.s	.l05e82
	cmpi.w	#$8,(sp)
	bcc.s	.l05ea6
.l05e82:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l05ea8
	move.w	#$28,d7
	bra.s	.l05ea8
.l05e90:
	tst.b	using_state(a5)
	bne.s	.l05ea6
	lea	pow10_long_table(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l05ece
	tst.b	num_fixed_form(a5)
	bne.s	.l05ece
.l05ea6:
	clr.w	d7
.l05ea8:
	lea	pow10_long_table(pc),a2
.l05eac:
	moveq	#48,d6
.l05eae:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l05eae
	beq.s	.l05eba
	add.l	(a2),d0
	subq.w	#1,d6
.l05eba:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l05ec4
	subq.l	#4,a2
.l05ec4:
	move.b	d6,(a3)+
	dbra	d7,.l05eac
	tst.l	d0
	beq.s	.l05f16
.l05ece:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l05ef8
	tst.b	using_state(a5)
	bne.s	.l05ef8
	not.w	d6
	beq.s	.l05ee8
	tst.b	num_fixed_form(a5)
	beq.s	.l05ef8
.l05ee8:
	cmpi.w	#$20,d6
	bcs.s	.l05ef0
	moveq	#32,d6
.l05ef0:
	move.b	#$30,(a3)+
	dbra	d6,.l05ef0
.l05ef8:
	moveq	#48,d6
.l05efa:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l05efa
	beq.s	.l05f06
	add.l	(a2),d0
	subq.w	#1,d6
.l05f06:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l05f10
	subq.l	#4,a2
.l05f10:
	move.b	d6,(a3)+
	tst.l	d0
	bne.s	.l05ef8
.l05f16:
	move.b	#$45,d6
	bra.w	num_str_exponent

;------------------------------------------------------------------------------
; Writes 0 for a value too small to print (drops a stack long first).
;------------------------------------------------------------------------------
num_str_zero_drop:
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Writes the digit 0 (plus E0/D0 when exponent form is forced by $5e6(a5)).
;------------------------------------------------------------------------------
num_str_zero:
	move.b	#$30,(a3)+
	tst.b	using_state(a5)
	beq.s	.l05f38
	moveq	#69,d0
	tst.b	d6
	bne.s	.l05f32
	moveq	#68,d0
.l05f32:
	move.b	d0,(a3)+
	move.b	#$30,(a3)+
.l05f38:
	rts

; Longs 10^7 down to 10^0 for the single digit loop (0-terminated).
pow10_long_table:
	dc.w	$0098,$9680,$000f,$4240,$0001,$86a0,$0000,$2710
	dc.w	$0000,$03e8,$0000,$0064,$0000,$000a,$0000,$0001

; 64-bit 10^16 down to 10^0 for the double digit loop.
pow10_quad_table:
	dc.w	$0023,$86f2,$6fc1,$0000,$0003,$8d7e,$a4c6,$8000
	dc.w	$0000,$5af3,$107a,$4000,$0000,$0918,$4e72,$a000
	dc.w	$0000,$00e8,$d4a5,$1000,$0000,$0017,$4876,$e800
	dc.w	$0000,$0002,$540b,$e400,$0000,$0000,$3b9a,$ca00
	dc.w	$0000,$0000,$05f5,$e100,$0000,$0000,$0098,$9680
	dc.w	$0000,$0000,$000f,$4240,$0000,$0000,$0001,$86a0
	dc.w	$0000,$0000,$0000,$2710,$0000,$0000,$0000,$03e8
	dc.w	$0000,$0000,$0000,$0064,$0000,$0000,$0000,$000a
	dc.w	$0000,$0000,$0000,$0001

;------------------------------------------------------------------------------
; SQR (single): d0/d1 = sqrt(d0/d1); start value by a linear guess, two Newton steps, then the exponent halved
; (times sqrt 2 when odd). Error 5 for a negative argument.
; Piece $194 of the library (needs mod_187, mod_1d5, mod_15f, mod_16d, mod_169, mod_159)
;------------------------------------------------------------------------------
fp_sqr_single:
	btst	#$0,d1
	bne.w	err_illegal_function_call_2
	tst.l	d0
	beq.w	fp_zero_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	clr.w	d1
	cmpi.l	#$925119ce,d0
	bcc.s	.l06008
	move.l	#$be77a2cf,d2
	clr.w	d3
	bra.s	.l06010
.l06008:
	move.l	#$c203c4b1,d2
	clr.w	d3
.l06010:
	bsr.w	fp_add_single
	move.w	#$2,d1
	move.l	#$925119ce,d2
	clr.w	d3
	bsr.w	fp_mul_single
	move.l	(sp),d2
	clr.w	d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_div_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	clr.w	d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_div_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	subq.w	#4,d3
	bsr.w	fp_add_single
	cmpi.l	#$80000000,d0
	bne.s	.l0605c
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l0605c:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l06070
	add.w	d1,d1
	move.l	#$b504f334,d2
	moveq	#2,d3
	bra.w	fp_mul_single
.l06070:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; SQR (double): Newton iteration until it converges. Error 5 for a negative argument.
; Piece $193 of the library (needs mod_187, mod_1ca, mod_16e, mod_160, mod_16a, mod_159)
;------------------------------------------------------------------------------
fp_sqr_double:
	btst	#$0,d1
	bne.w	err_illegal_function_call_2
	tst.l	d0
	beq.w	fp_zero_double
	move.w	d1,-(sp)
	movem.l	d0/d4,-(sp)
	clr.w	d1
	move.l	#$977de69b,d2
	moveq	#0,d5
	clr.w	d3
	bsr.w	fp_mul_double
	move.l	#$d5a85878,d2
	moveq	#0,d5
	moveq	#-2,d3
	bsr.w	fp_add_double
.l060a6:
	movem.l	d0/d4,-(sp)
	move.w	d1,-(sp)
	move.l	$a(sp),d2
	move.l	$e(sp),d5
	clr.w	d3
	bsr.w	fp_div_double
	move.w	(sp),d3
	move.l	2(sp),d2
	move.l	6(sp),d5
	bsr.w	fp_add_double
	subq.w	#2,d1
	move.w	(sp)+,d3
	movem.l	(sp)+,d2/d5
	cmp.l	d0,d2
	bne.s	.l060a6
	cmp.l	d4,d5
	bne.s	.l060a6
	addq.l	#8,sp
	cmpi.l	#$80000000,d0
	bne.s	.l060e8
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l060e8:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l06102
	add.w	d1,d1
	move.l	#$b504f333,d2
	move.l	#$f9de6484,d5
	moveq	#2,d3
	bra.w	fp_mul_double
.l06102:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; INT (single): rounds d0/d1 down to an integer (towards minus infinity).
; Piece $16f of the library (needs mod_1d5, mod_159)
;------------------------------------------------------------------------------
fp_int_single:
	move.w	d1,d6
	bpl.s	.l0611c
.l0610a:
	btst	#$0,d1
	beq.w	fp_zero_single
	moveq	#3,d1
	move.l	#$80000000,d0
.l0611a:
	rts
.l0611c:
	lsr.w	#1,d6
	beq.s	.l0610a
	cmpi.w	#$20,d6
	bcc.s	.l0611a
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0
	btst	#$0,d1
	beq.s	.l0614a
	cmp.l	d0,d6
	beq.s	.l0614a
	not.l	d7
	addq.l	#1,d7
	add.l	d7,d0
	bcc.s	.l0614a
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l0614a:
	rts

;------------------------------------------------------------------------------
; EXP (single): x/ln 2 split into integer and fraction; 2^fraction by the polynomial at exp_coeffs_single,
; then the integer added to the exponent. Error 6 on overflow, 0 on underflow.
; Piece $18e of the library (needs mod_169, mod_16f, mod_1da, mod_167, mod_16d, mod_15f, mod_159, mod_1d5, mod_1d6)
;------------------------------------------------------------------------------
fp_exp_single:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$b17217f8,d0                   ; ln 2
	clr.w	d1
	bsr.w	fp_div_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.s	fp_int_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_to_long
	move.l	d0,d7
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	move.l	d7,-(sp)
	bsr.w	fp_rsub_single
	lea	exp_coeffs_single(pc),a2
	move.w	(a2)+,-(sp)
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	(a2)+,d0
	move.w	(a2)+,d1
.l06184:
	move.l	(sp),d2
	move.w	4(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,6(sp)
	bne.s	.l06184
	addq.l	#8,sp
	move.l	(sp)+,d3
	bmi.s	.l061ae
	cmpi.l	#$3fff,d3
	bcc.w	err_overflow
	bra.s	.l061b8
.l061ae:
	cmpi.l	#$ffffc001,d3
	bcs.w	fp_zero_single
.l061b8:
	asl.w	#1,d3
	add.w	d3,d1
	bvs.w	fp_exp_out_of_range
	rts

; Polynomial for 2^x (single): count, then mantissa/exponent pairs.
exp_coeffs_single:
	dc.w	$0007,$b458,$3e56,$ffe2,$967e,$b31b,$ffe8,$afee
	dc.w	$e385,$ffee,$9d84,$1c2a,$fff4,$e359,$580a,$fff8
	dc.w	$f5fd,$e7c6,$fffc,$b172,$1810,$0000,$8000,$0000
	dc.w	$0002

;------------------------------------------------------------------------------
; Single x * P(x^2) with the table at a2 (count word, then coefficients as mantissa long + exponent word).
; Piece $1f1 of the library (needs mod_16d, mod_15f)
;------------------------------------------------------------------------------
fp_poly_odd_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.w	d1,d3
	move.l	d0,d2
	bsr.w	fp_mul_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.w	(a2)+,-(sp)
	move.l	(a2)+,d0
	move.w	(a2)+,d1
.l0620a:
	move.l	2(sp),d2
	move.w	6(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,(sp)
	bne.s	.l0620a
	addq.l	#8,sp
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; ATN (single): reduces |x| > 1 by 1/x and |x| > 2-sqrt 3 by the sqrt 3 identity, then a polynomial;
; adds pi/6 / subtracts from pi/2 as needed and restores the sign.
; Piece $1af of the library (needs mod_169, mod_1d8, mod_15f, mod_16d, mod_167)
;------------------------------------------------------------------------------
fp_atn_single:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	cmpi.w	#$2,d1
	blt.s	.l06248
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	subq.w	#1,(sp)
.l06248:
	clr.w	-(sp)
	move.l	#$8930a2f5,d2
	move.w	#$fffe,d3
	bsr.w	fp_cmp
	bcs.s	.l06294
	subq.w	#1,(sp)
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	#$93cd3a2c,d2
	moveq	#1,d3
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	#$93cd3a2c,d0
	clr.w	d1
	bsr.w	fp_mul_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_div_single
.l06294:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.w	d1,d3
	move.l	d0,d2
	bsr.w	fp_mul_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	#$8e1853c4,d2
	clr.w	d3
	bsr.w	fp_mul_single
	move.l	#$a858f3b1,d2
	moveq	#1,d3
	bsr.w	fp_add_single
	move.w	d1,d3
	move.l	d0,d2
	bsr.w	fp_mul_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_add_single
	move.l	#$fecbd17b,d2
	move.w	#$fffc,d3
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	#$b33eff85,d0
	move.w	#$fffc,d1
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	move.l	#$960cc98b,d2
	clr.w	d3
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	tst.w	(sp)+
	beq.s	.l06320
	move.l	#$860a91c1,d2
	clr.w	d3
	bsr.w	fp_add_single
.l06320:
	tst.w	(sp)+
	beq.s	.l06330
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
.l06330:
	move.w	(sp)+,d3
	andi.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; FACT(n): n! for the integer part of d0/d1 (single, or double when d6 = 0). Error 5 for a negative n.
; Piece $195 of the library (needs mod_187, mod_1da, mod_15f, mod_16d, mod_160, mod_16e)
;------------------------------------------------------------------------------
fp_factorial:
	btst	#$0,d1
	bne.w	err_illegal_function_call_2
	bsr.w	fp_to_long
	move.w	d0,d7
	moveq	#2,d1
	move.w	d1,d3
	moveq	#0,d4
	moveq	#0,d5
	move.l	#$80000000,d0
	move.l	d0,d2
	subq.w	#2,d7
	bcs.s	.l06388
	tst.w	d6
	beq.s	.l0638a
.l06360:
	movem.w	d1/d7,-(sp)
	move.l	d0,-(sp)
	move.l	#$80000000,d0
	moveq	#2,d1
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_mul_single
	move.l	(sp)+,d2
	movem.w	(sp)+,d3/d7
	dbra	d7,.l06360
.l06388:
	rts
.l0638a:
	movem.w	d1/d7,-(sp)
	movem.l	d0/d4,-(sp)
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bsr.w	fp_add_double
	movem.l	(sp)+,d2/d5
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	movem.l	d0/d4,-(sp)
	bsr.w	fp_mul_double
	movem.l	(sp)+,d2/d5
	movem.w	(sp)+,d3/d7
	dbra	d7,.l0638a
	rts

;------------------------------------------------------------------------------
; COS (single) = SIN(x + pi/2).
; Piece $1a1 of the library (needs mod_15f, mod_1a0)
;------------------------------------------------------------------------------
fp_cos_single:
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_add_single

;------------------------------------------------------------------------------
; SIN (single): reduces x modulo 2 pi into -pi/2..pi/2, then the odd polynomial at sin_coeffs_single.
; Piece $1a0 of the library (needs mod_169, mod_16f, mod_167, mod_15f, mod_1f1)
;------------------------------------------------------------------------------
fp_sin_single:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c90fdaa2,d0
	moveq	#6,d1
	cmpi.w	#$fffe,d1
	blt.s	.l06416
	bsr.w	fp_div_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_int_single
	bsr.w	fp_rsub_single
	cmpi.w	#$fffe,d1
	blt.s	.l06416
	beq.s	.l0640a
	cmpi.l	#$c0000000,d0
	bcs.s	.l0640a
	moveq	#3,d3
	move.l	#$80000000,d2
	bsr.w	fp_add_single
	bra.s	.l06416
.l0640a:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_rsub_single
.l06416:
	lea	sin_coeffs_single(pc),a2
	bra.w	fp_poly_odd_single

; Polynomial coefficients for SIN (single).
sin_coeffs_single:
	dc.w	$0005,$e61a,$2d1b,$0009,$a807,$fbf8,$000c,$9968
	dc.w	$8901,$000f,$a335,$dfe1,$000e,$a55d,$e728,$000d
	dc.w	$c90f,$daa2,$0006

;------------------------------------------------------------------------------
; COS (double) = SIN(x + pi/2).
; Piece $199 of the library (needs mod_160, mod_198)
;------------------------------------------------------------------------------
fp_cos_double:
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; SIN (double): x/(2 pi), reduced, divided by 9, odd polynomial, then the triple-angle formula twice.
; Piece $198 of the library (needs mod_16e, mod_170, mod_168, mod_1f2)
;------------------------------------------------------------------------------
fp_sin_double:
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	move.l	#$a2f9836e,d2
	move.l	#$4e441529,d5
	move.w	#$fffc,d3
	bsr.w	fp_mul_double
	cmpi.w	#$2,d1
	blt.s	.l06484
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	fp_rsub_double
.l06484:
	addq.w	#6,d1
	move.l	#$e38e38e3,d2
	move.l	#$8e38e38e,d5
	move.w	#$fffa,d3
	bsr.w	fp_mul_double
	lea	sin_coeffs_double(pc),a2
	bsr.w	fp_poly_odd_double
	bsr.w	sin_triple_angle_step

;------------------------------------------------------------------------------
; sin 3x = 3 sin x - 4 sin^3 x on the double d0/d4/d1.
;------------------------------------------------------------------------------
sin_triple_angle_step:
	movem.l	d0-d1/d4,-(sp)
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
	addq.w	#4,d1
	move.l	#$c0000000,d2
	moveq	#0,d5
	moveq	#4,d3
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d2-d3/d5
	bra.w	fp_mul_double

; Polynomial coefficients for SIN (double).
sin_coeffs_double:
	dc.w	$0007,$b613,$4e57,$5eed,$174c,$ffa7,$f477,$055d
	dc.w	$50fc,$003b,$ffb6,$f183,$a513,$1ebc,$62a9,$ffc7
	dc.w	$a83c,$1a42,$7433,$dff4,$ffd6,$9969,$6673,$1504
	dc.w	$049f,$ffe5,$a335,$e33b,$ad56,$7ada,$fff0,$a55d
	dc.w	$e731,$2df2,$95a2,$fffb,$c90f,$daa2,$2168,$c236
	dc.w	$0000

;------------------------------------------------------------------------------
; INT (double): rounds d0/d4/d1 down to an integer (towards minus infinity).
; Piece $170 of the library
;------------------------------------------------------------------------------
fp_int_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l0655c
	ble.s	.l06552
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l06542
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	not.l	d6
	cmpi.w	#$20,d7
	bcs.s	.l06540
	and.l	d6,d0
	moveq	#0,d4
	rts
.l06540:
	and.l	d6,d4
.l06542:
	rts
.l06544:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$3,d1
	rts
.l06552:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l0655c:
	ble.s	.l06544
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l06542
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	cmpi.w	#$20,d7
	bcs.s	.l06588
	tst.l	d4
	bne.s	.l06576
	subq.l	#1,d0
.l06576:
	moveq	#0,d4
	or.l	d6,d0
.l0657a:
	addq.l	#1,d0
	bcs.s	.l06580
	rts
.l06580:
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l06588:
	subq.l	#1,d4
	or.l	d6,d4
	addq.l	#1,d4
	bcs.s	.l0657a
	rts

;------------------------------------------------------------------------------
; Double x * P(x^2) with the table at a2 (count word, then double coefficients).
; Piece $1f2 of the library (needs mod_16e, mod_160)
;------------------------------------------------------------------------------
fp_poly_odd_double:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	movea.l	a2,a3
	move.w	d1,d3
	move.l	d0,d2
	move.l	d4,d5
	bsr.w	fp_mul_double
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.w	(a3)+,-(sp)

;------------------------------------------------------------------------------
; Horner loop of fp_poly_odd_double: count and x^2 on the stack, coefficients at a3.
;------------------------------------------------------------------------------
poly_horner_loop_double:
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	move.w	(a3)+,d1
.l065b2:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l065b2
	addq.l	#8,sp
	addq.l	#4,sp
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Double P(x) by Horner's rule with the table at a2.
; Piece $1fa of the library (needs mod_16e, mod_160)
;------------------------------------------------------------------------------
fp_poly_double:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	movea.l	a2,a3
	move.w	(a3)+,-(sp)
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	move.w	(a3)+,d1
.l065ee:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l065ee
	addq.l	#8,sp
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Series x + x^3/3 + x^5/5 ... (double): carry clear -> the table at a2 (fp_poly_odd_double); carry set -> the
; short 8-term table atanh_coeffs_short.
; Piece $18f of the library (needs mod_1f2, mod_16e, mod_187, mod_193, mod_160, mod_16a, mod_1d8, mod_1d9)
;------------------------------------------------------------------------------
fp_atanh_series_double:
	bcc.w	fp_poly_odd_double
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	movea.l	a2,a3
	move.w	d1,d3
	move.l	d0,d2
	move.l	d4,d5
	bsr.w	fp_mul_double
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.w	#$7,-(sp)
	lea	atanh_coeffs_short(pc),a3
	bra.w	poly_horner_loop_double

; Coefficients 1/23, 1/21, ... (continues into atanh_coeffs_short) for the LN series.
atanh_coeffs_long:
	dc.w	$000b,$b216,$42c8,$590b,$2164,$fff8,$c30c,$30c3
	dc.w	$0c30,$c30c,$fff8,$d794,$35e5,$0d79,$435e,$fff8
	dc.w	$f0f0,$f0f0,$f0f0,$f0f1,$fff8

; Coefficients 1/15, 1/13, ... 1/3, 1.
atanh_coeffs_short:
	dc.w	$8888,$8888,$8888,$8889,$fffa,$9d89,$d89d,$89d8
	dc.w	$9d8a,$fffa,$ba2e,$8ba2,$e8ba,$2e8c,$fffa,$e38e
	dc.w	$38e3,$8e38,$e38e,$fffa,$9249,$2492,$4924,$9249
	dc.w	$fffc,$cccc,$cccc,$cccc,$cccd,$fffc,$aaaa,$aaaa
	dc.w	$aaaa,$aaab,$fffe,$8000,$0000,$0000,$0000,$0002

;------------------------------------------------------------------------------
; EXP (double): x*log10(e) split into integer and fraction; 10^fraction from the polynomial at exp_coeffs_double
; (squared twice), times 10^integer from pow10_double.
; Piece $18d of the library (needs mod_16e, mod_170, mod_1da, mod_168, mod_1fa, mod_1db, mod_16a)
;------------------------------------------------------------------------------
fp_exp_double:
	move.l	#$de5bd8a9,d2
	move.l	#$37287195,d5
	move.w	#$fffe,d3
	move.w	d1,-(sp)
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	fp_to_long
	move.l	d0,-(sp)
	moveq	#0,d4
	moveq	#0,d0
	move.w	#$8000,d1
	move.l	8(a2),d6
	asr.w	#1,d3
	beq.s	.l0672a
	bmi.s	.l0672a
	cmpi.w	#$40,d3
	bcc.w	.l06790
	cmpi.w	#$20,d3
	bcs.s	.l06704
	move.l	d5,d2
	move.l	d6,d5
	subi.w	#$20,d3
	beq.s	.l06716
.l06704:
	asl.l	d3,d2
	move.l	d5,d7
	asl.l	d3,d5
	neg.w	d3
	addi.w	#$20,d3
	lsr.l	d3,d7
	or.l	d7,d2
	clr.w	d3
.l06716:
	tst.l	d2
	bmi.s	.l0672a
	bne.s	.l06720
	tst.l	d5
	beq.s	.l06790
.l06720:
	subq.w	#1,d3
.l06722:
	add.l	d5,d5
	addx.l	d2,d2
	dbmi	d3,.l06722
.l0672a:
	add.w	d3,d3
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	move.w	4(sp),d2
	andi.w	#$1,d2
	beq.s	.l0674a
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
.l0674a:
	lea	exp_coeffs_double(pc),a2
	bsr.w	fp_poly_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
.l06766:
	move.l	(sp)+,d3
	addq.l	#2,sp
	movem.l	d0-d1/d4,-(sp)
	tst.l	d3
	bmi.s	.l06780
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	rts
.l06780:
	neg.l	d3
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	rts
.l06790:
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bra.s	.l06766

; Polynomial coefficients for EXP (double).
exp_coeffs_double:
	dc.w	$000e,$b650,$51be,$da99,$1d55,$ffa2,$8a9d,$a801
	dc.w	$9ccb,$3e0a,$ffac,$c27e,$3869,$3a4b,$7b93,$ffb4
	dc.w	$fd66,$b0a8,$691d,$93be,$ffbc,$9752,$95ef,$0735
	dc.w	$df37,$ffc6,$a44b,$e2a6,$e051,$0b77,$ffce,$a08b
	dc.w	$582f,$c3d5,$6712,$ffd6,$8b72,$6fe1,$68b0,$44b7
	dc.w	$ffde,$d3f6,$b842,$3e5a,$cf6b,$ffe4,$8a14,$ffe8
	dc.w	$ea80,$55a0,$ffec,$95eb,$b04f,$ecc6,$1d1b,$fff2
	dc.w	$8238,$2c8e,$f165,$1b5f,$fff8,$a9a9,$2639,$e753
	dc.w	$443c,$fffc,$935d,$8ddd,$aaa8,$ac1b,$0000,$8000
	dc.w	$0000,$0000,$0000,$0002

;------------------------------------------------------------------------------
; ATN (double): picks one of 7 ranges (atn_ranges_double), reduces x by the tangent addition formula, odd
; polynomial at atn_coeffs_double, adds the range's angle; restores the sign.
; Piece $1ae of the library (needs mod_1d8, mod_16a, mod_160, mod_16e, mod_1f2, mod_168)
;------------------------------------------------------------------------------
fp_atn_double:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	lea	atn_ranges_double(pc),a2
.l06840:
	move.l	(a2)+,d2
	move.l	(a2)+,d5
	move.w	(a2)+,d3
	addq.l	#8,a2
	addq.l	#2,a2
	bsr.w	fp_cmp
	bne.s	.l06852
	cmp.l	d5,d4
.l06852:
	bcs.s	.l0685c
	addq.w	#1,(sp)
	cmpi.w	#$7,(sp)
	bne.s	.l06840
.l0685c:
	move.w	(sp),d7
	beq.s	.l068c8
	cmpi.w	#$7,d7
	bne.s	.l06876
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	.l068c8
.l06876:
	asl.w	#2,d7
	move.w	d7,d6
	asl.w	#2,d7
	add.w	d6,d7
	lea	atn_pi_half_minus_tail+4(pc),a3
	ext.l	d7
	adda.l	d7,a3
	movem.l	d0-d1/d4,-(sp)
	move.l	(a3),d2
	move.l	4(a3),d5
	move.w	8(a3),d3
	eori.w	#$1,d3
	bsr.w	fp_add_double
	movem.l	(sp)+,d2-d3/d5
	movem.l	d0-d1/d4,-(sp)
	move.l	(a3),d0
	move.l	4(a3),d4
	move.w	8(a3),d1
	bsr.w	fp_mul_double
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_add_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
.l068c8:
	lea	atn_coeffs_double(pc),a2
	bsr.w	fp_poly_odd_double
	move.w	(sp)+,d7
	beq.s	atn_apply_sign
	cmpi.w	#$7,d7
	beq.s	atn_pi_half_minus
	add.w	d7,d7
	move.w	d7,d6
	asl.w	#2,d6
	add.w	d7,d6
	ext.l	d6
	lea	atn_offsets_double(pc),a3
	adda.l	d6,a3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; Gives the ATN result the sign of the argument (saved on the stack).
;------------------------------------------------------------------------------
atn_apply_sign:
	move.w	(sp)+,d7
	andi.w	#$1,d7
	eor.w	d7,d1
	rts

;------------------------------------------------------------------------------
; ATN of a large argument: pi/2 minus the result for 1/x.
;------------------------------------------------------------------------------
atn_pi_half_minus:
	move.l	#$c90fdaa2,d2

;------------------------------------------------------------------------------
; Middle of atn_pi_half_minus; its address + 4 is also the base of the range table lookup.
;------------------------------------------------------------------------------
atn_pi_half_minus_tail:
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
	bra.s	atn_apply_sign

; Range limits and tangents for fp_atn_double (pairs of doubles).
atn_ranges_double:
	dc.w	$86cf,$e98e,$4c5f,$c5bb,$fffc,$8930,$a2f4,$f66a
	dc.w	$b18a,$fffe,$d413,$cccf,$e779,$9211,$fffe,$93cd
	dc.w	$3a2c,$8198,$e269,$0000,$c46f,$8a9e,$b533,$add3
	dc.w	$0000,$8000,$0000,$0000,$0000,$0002,$a6d0,$16c9
	dc.w	$d5cf,$2faf,$0002,$ddb3,$d742,$c265,$539d,$0002
	dc.w	$9a82,$7999,$fcef,$3242,$0004,$eed9,$eba1,$6132
	dc.w	$a9d0,$0004

; Angles added back per range in fp_atn_double.
atn_offsets_double:
	dc.w	$f310,$6aed,$d395,$a7fe,$0006,$860a,$91c1,$6b9b
	dc.w	$2c24,$fffe,$860a,$91c1,$6b9b,$2c24,$0000,$c90f
	dc.w	$daa2,$2168,$c236,$0000,$860a,$91c1,$6b9b,$2c24
	dc.w	$0002,$a78d,$3631,$c681,$f72d,$0002

; Polynomial coefficients for ATN (double).
atn_coeffs_double:
	dc.w	$0008,$dfef,$da58,$a06d,$2536,$fff8,$883e,$2a97
	dc.w	$3daf,$d579,$fffb,$9d88,$724e,$d815,$e6cb,$fffa
	dc.w	$ba2e,$879d,$fb5c,$61e4,$fffb,$e38e,$38dc,$91d3
	dc.w	$61ee,$fffa,$9249,$2492,$4592,$d8bf,$fffd,$cccc
	dc.w	$cccc,$ccca,$d2d1,$fffc,$aaaa,$aaaa,$aaaa,$aa6b
	dc.w	$ffff,$8000,$0000,$0000,$0000,$0002

;------------------------------------------------------------------------------
; TAN (single) = SIN/COS.
; Piece $1a2 of the library (needs mod_1a0, mod_1a1, mod_169)
;------------------------------------------------------------------------------
fp_tan_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_sin_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	6(sp),d0
	move.w	$a(sp),d1
	bsr.w	fp_cos_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	addq.l	#6,sp
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; TAN (double) = SIN/COS.
; Piece $19a of the library (needs mod_198, mod_199, mod_16a)
;------------------------------------------------------------------------------
fp_tan_double:
	movem.l	d0-d1/d4,-(sp)
	bsr.w	fp_sin_double
	movem.l	(sp)+,d2-d3/d5
	movem.l	d0-d1/d4,-(sp)
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	bsr.w	fp_cos_double
	movem.l	(sp)+,d2-d3/d5
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; COT (single) = COS/SIN.
; Piece $1a3 of the library (needs mod_1a1, mod_1a0, mod_169)
;------------------------------------------------------------------------------
fp_cot_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_cos_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	6(sp),d0
	move.w	$a(sp),d1
	bsr.w	fp_sin_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	addq.l	#6,sp
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; COT (double) = COS/SIN.
; Piece $19b of the library (needs mod_199, mod_198, mod_16a)
;------------------------------------------------------------------------------
fp_cot_double:
	movem.l	d0-d1/d4,-(sp)
	bsr.w	fp_cos_double
	movem.l	(sp)+,d2-d3/d5
	movem.l	d0-d1/d4,-(sp)
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	bsr.w	fp_sin_double
	movem.l	(sp)+,d2-d3/d5
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/COS (single).
; Piece $1a6 of the library (needs mod_1a1, mod_1dc)
;------------------------------------------------------------------------------
fp_sec_single:
	bsr.w	fp_cos_single

;------------------------------------------------------------------------------
; Single 1/x.
; Piece $1dc of the library (needs mod_169)
;------------------------------------------------------------------------------
fp_recip_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SIN (single).
; Piece $1a7 of the library (needs mod_1a0, mod_1dc)
;------------------------------------------------------------------------------
fp_csc_single:
	bsr.w	fp_sin_single
	bra.s	fp_recip_single

;------------------------------------------------------------------------------
; 1/COS (double).
; Piece $19e of the library (needs mod_199, mod_1dd)
;------------------------------------------------------------------------------
fp_sec_double:
	bsr.w	fp_cos_double

;------------------------------------------------------------------------------
; Double 1/x.
; Piece $1dd of the library (needs mod_16a)
;------------------------------------------------------------------------------
fp_recip_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/SIN (double).
; Piece $19f of the library (needs mod_198, mod_1dd)
;------------------------------------------------------------------------------
fp_csc_double:
	bsr.w	fp_sin_double
	bra.s	fp_recip_double

;------------------------------------------------------------------------------
; ARCSIN (single) = ATN(x/SQR(1-x^2)); +-pi/2 when x = +-1.
; Piece $1a9 of the library (needs mod_16d, mod_167, mod_194, mod_169, mod_1af, mod_1de)
;------------------------------------------------------------------------------
fp_arcsin_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_mul_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
	bsr.w	fp_sqr_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	tst.l	d0
	beq.s	fp_signed_pi_half
	bsr.w	fp_div_single
	bra.w	fp_atn_single

;------------------------------------------------------------------------------
; Returns pi/2 (double precision) with the sign of d3.
; Piece $1de of the library
;------------------------------------------------------------------------------
fp_signed_pi_half:
	move.l	#$c90fdaa2,d0
	move.l	#$2168c236,d4
	moveq	#2,d1
	andi.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; ARCSIN (double) = ATN(x/SQR(1-x^2)).
; Piece $1a8 of the library (needs mod_16e, mod_168, mod_193, mod_1de, mod_16a, mod_1ae)
;------------------------------------------------------------------------------
fp_arcsin_double:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d4,-(sp)
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
	bsr.w	fp_sqr_double
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	tst.l	d0
	beq.s	fp_signed_pi_half
	bsr.w	fp_div_double
	bra.w	fp_atn_double

;------------------------------------------------------------------------------
; ARCCOT (single) = pi/2 - ATN(x).
; Piece $1b1 of the library (needs mod_1af, mod_167)
;------------------------------------------------------------------------------
fp_arccot_single:
	bsr.w	fp_atn_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOT (double) = pi/2 - ATN(x).
; Piece $1b0 of the library (needs mod_1ae, mod_168)
;------------------------------------------------------------------------------
fp_arccot_double:
	bsr.w	fp_atn_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; ARCCOS (single) = pi/2 - ARCSIN(x).
; Piece $1ab of the library (needs mod_1a9, mod_167)
;------------------------------------------------------------------------------
fp_arccos_single:
	bsr.w	fp_arcsin_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOS (double) = pi/2 - ARCSIN(x).
; Piece $1aa of the library (needs mod_1a8, mod_168)
;------------------------------------------------------------------------------
fp_arccos_double:
	bsr.s	fp_arcsin_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; SINH (single) = (e^x - e^-x)/2.
; Piece $1b3 of the library (needs mod_1e1, mod_167, mod_1df)
;------------------------------------------------------------------------------
fp_sinh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single x/2 (exponent - 1); underflow gives 0.
; Piece $1df of the library (needs mod_1d5)
;------------------------------------------------------------------------------
fp_half_single:
	subq.w	#2,d1
	bvs.w	fp_zero_single
	rts

;------------------------------------------------------------------------------
; COSH (single) = (e^x + e^-x)/2.
; Piece $1b5 of the library (needs mod_1e1, mod_15f, mod_1df)
;------------------------------------------------------------------------------
fp_cosh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_add_single
	bra.s	fp_half_single

;------------------------------------------------------------------------------
; SINH (double).
; Piece $1b2 of the library (needs mod_1e2, mod_168, mod_1e0)
;------------------------------------------------------------------------------
fp_sinh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_rsub_double

;------------------------------------------------------------------------------
; Double x/2; underflow gives 0.
; Piece $1e0 of the library (needs mod_1ca)
;------------------------------------------------------------------------------
fp_half_double:
	subq.w	#2,d1
	bvs.w	fp_zero_double
	rts

;------------------------------------------------------------------------------
; COSH (double).
; Piece $1b4 of the library (needs mod_1e2, mod_160, mod_1e0)
;------------------------------------------------------------------------------
fp_cosh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_add_double
	bra.s	fp_half_double

;------------------------------------------------------------------------------
; Single e^x and e^-x: returns e^-x in d0/d1 and e^x in d2/d3.
; Piece $1e1 of the library (needs mod_18e, mod_169)
;------------------------------------------------------------------------------
fp_exp_pair_single:
	bsr.w	fp_exp_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	moveq	#2,d3
	move.l	#$80000000,d2
	bsr.w	fp_div_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	rts

;------------------------------------------------------------------------------
; Double e^x and e^-x: returns e^-x in d0/d4/d1 and e^x in d2/d5/d3.
; Piece $1e2 of the library (needs mod_18d, mod_16a)
;------------------------------------------------------------------------------
fp_exp_pair_double:
	bsr.w	fp_exp_double
	movem.l	d0-d1/d4,-(sp)
	moveq	#2,d3
	move.l	#$80000000,d2
	moveq	#0,d5
	bsr.w	fp_div_double
	movem.l	(sp)+,d2-d3/d5
	rts

;------------------------------------------------------------------------------
; TANH (single) = (e^x - e^-x)/(e^x + e^-x).
; Piece $1b7 of the library (needs mod_1e1, mod_167, mod_15f, mod_169)
;------------------------------------------------------------------------------
fp_tanh_single:
	bsr.s	fp_exp_pair_single
	movem.l	d0-d3,-(sp)
	bsr.w	fp_rsub_single
	move.l	d0,d4
	move.w	d1,d5
	movem.l	(sp)+,d0-d3
	move.w	d5,-(sp)
	move.l	d4,-(sp)
	bsr.w	fp_add_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; COTH (single) = (e^x + e^-x)/(e^x - e^-x).
; Piece $1b9 of the library (needs mod_1e1, mod_15f, mod_167, mod_169)
;------------------------------------------------------------------------------
fp_coth_single:
	bsr.s	fp_exp_pair_single
	movem.l	d0-d3,-(sp)
	bsr.w	fp_add_single
	move.l	d0,d4
	move.w	d1,d5
	movem.l	(sp)+,d0-d3
	move.w	d5,-(sp)
	move.l	d4,-(sp)
	bsr.w	fp_rsub_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/COSH (single).
; Piece $1bb of the library (needs mod_1b5, mod_1e3)
;------------------------------------------------------------------------------
fp_sech_single:
	bsr.w	fp_cosh_single

;------------------------------------------------------------------------------
; Single 1/x (second copy, for the hyperbolic pieces).
; Piece $1e3 of the library (needs mod_169)
;------------------------------------------------------------------------------
fp_recip_single_2:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SINH (single).
; Piece $1bd of the library (needs mod_1b3, mod_1e3)
;------------------------------------------------------------------------------
fp_csch_single:
	bsr.w	fp_sinh_single
	bra.s	fp_recip_single_2

;------------------------------------------------------------------------------
; TANH (double).
; Piece $1b6 of the library (needs mod_1e2, mod_168, mod_160, mod_16a)
;------------------------------------------------------------------------------
fp_tanh_double:
	bsr.s	fp_exp_pair_double
	movem.l	d0-d5,-(sp)
	bsr.w	fp_rsub_double
	move.l	d0,d6
	move.w	d1,d7
	movea.l	d4,a2
	movem.l	(sp)+,d0-d5
	move.w	d7,-(sp)
	move.l	d6,-(sp)
	move.l	a2,-(sp)
	bsr.w	fp_add_double
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; COTH (double) = 1/TANH.
; Piece $1b8 of the library (needs mod_1b6, mod_1e4)
;------------------------------------------------------------------------------
fp_coth_double:
	bsr.s	fp_tanh_double

;------------------------------------------------------------------------------
; Double 1/x (second copy).
; Piece $1e4 of the library (needs mod_16a)
;------------------------------------------------------------------------------
fp_recip_double_2:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/COSH (double).
; Piece $1ba of the library (needs mod_1b4, mod_1e4)
;------------------------------------------------------------------------------
fp_sech_double:
	bsr.w	fp_cosh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; 1/SINH (double).
; Piece $1bc of the library (needs mod_1b2, mod_1e4)
;------------------------------------------------------------------------------
fp_csch_double:
	bsr.w	fp_sinh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; ARSINH (single) = LN(x + SQR(x^2+1)).
; Piece $1bf of the library (needs mod_16d, mod_15f, mod_194, mod_190)
;------------------------------------------------------------------------------
fp_arsinh_single:
	movem.l	d0-d1,-(sp)
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_mul_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_add_single
	bsr.w	fp_sqr_single
	movem.l	(sp)+,d2-d3
	bsr.w	fp_add_single
	bra.w	fp_ln_single

;------------------------------------------------------------------------------
; LN (single): mantissa scaled around sqrt 2, (m-1)/(m+1) style polynomial (ln_coeffs_single), plus
; exponent * ln 2. Error 5 for x <= 0.
; Piece $190 of the library (needs mod_187, mod_15f, mod_169, mod_167, mod_1f1, mod_1d9, mod_16d)
;------------------------------------------------------------------------------
fp_ln_single:
	tst.l	d0
	beq.w	err_illegal_function_call_2
	btst	#$0,d1
	bne.w	err_illegal_function_call_2
	move.w	d1,-(sp)
	clr.w	d1
	move.l	#$b504f334,d2                   ; sqrt(2)/2
	clr.w	d3
	bsr.w	fp_add_single
	move.l	#$b504f334,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
	lea	ln_coeffs_single(pc),a2
	bsr.w	fp_poly_odd_single
	move.l	#$80000000,d2
	moveq	#1,d3
	bsr.w	fp_add_single
	move.l	d0,d2
	move.w	d1,d3
	move.w	(sp)+,d0
	ext.l	d0
	asr.w	#1,d0
	bsr.w	fp_from_long
	bsr.w	fp_add_single
	move.l	#$b17217f8,d2
	clr.w	d3
	bra.w	fp_mul_single

; Polynomial coefficients for LN (single).
ln_coeffs_single:
	dc.w	$0003,$de56,$cb79,$fffe,$939b,$0b64,$0000,$f638
	dc.w	$9316,$0000,$b8aa,$3b20,$0004

;------------------------------------------------------------------------------
; ARSINH (double) = LN(x + SQR(x^2+1)).
; Piece $1be of the library (needs mod_16e, mod_160, mod_193, mod_18f)
;------------------------------------------------------------------------------
fp_arsinh_double:
	movem.l	d0-d1/d4,-(sp)
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
	move.l	#$80000000,d2
	moveq	#2,d3
	moveq	#0,d5
	bsr.w	fp_add_double
	bsr.w	fp_sqr_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_add_double
	bra.w	fp_ln_double

;------------------------------------------------------------------------------
; LN (double): m in 1..2 from the mantissa, z = (m-1)/(m+1) style, series (fp_atanh_series_double, short form
; for small z), plus exponent * ln 2. Error 5 for x <= 0.
;------------------------------------------------------------------------------
fp_ln_double:
	tst.l	d0
	beq.w	err_illegal_function_call_2
	btst	#$0,d1
	bne.w	err_illegal_function_call_2
	move.w	d1,-(sp)
	clr.w	d1
	bsr.w	fp_sqr_double
	movem.l	d0-d1/d4,-(sp)
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#3,d3
	bsr.w	fp_add_double
	movem.l	(sp)+,d2-d3/d5
	movem.l	d0-d1/d4,-(sp)
	move.l	#$80000000,d0
	moveq	#0,d4
	moveq	#2,d1
	bsr.w	fp_add_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	move.l	#$f5c28f5d,d2
	move.w	#$fff9,d3
	bsr.w	fp_cmp
	lea	atanh_coeffs_long(pc),a2
	bsr.w	fp_atanh_series_double
	addq.w	#4,d1
	move.w	(sp)+,d3
	movem.l	d0-d1/d4,-(sp)
	move.w	d3,d0
	asr.w	#1,d0
	ext.l	d0
	bsr.w	fp_from_long
	moveq	#0,d4
	move.l	#$b17217f7,d2
	move.l	#$d1cf79ac,d5
	clr.w	d3
	bsr.w	fp_mul_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_add_double
	rts

;------------------------------------------------------------------------------
; ARTANH (single) = LN((1+x)/(1-x))/2.
; Piece $1c1 of the library (needs mod_15f, mod_167, mod_169, mod_190, mod_1d5)
;------------------------------------------------------------------------------
fp_artanh_single:
	movem.l	d0-d1,-(sp)
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_add_single
	exg	d0,d2
	exg	d1,d3
	movem.l	(sp)+,d0-d1
	movem.l	d2-d3,-(sp)
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
	movem.l	(sp)+,d2-d3
	bsr.w	fp_div_single
	bsr.w	fp_ln_single
	subq.w	#2,d1
	bvs.w	fp_zero_single
	rts

;------------------------------------------------------------------------------
; ARTANH (double) = LN((1+x)/(1-x))/2.
; Piece $1c0 of the library (needs mod_160, mod_168, mod_16a, mod_18f, mod_1ca)
;------------------------------------------------------------------------------
fp_artanh_double:
	movem.l	d0-d1/d4,-(sp)
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_add_double
	exg	d0,d2
	exg	d1,d3
	exg	d4,d5
	movem.l	(sp)+,d0-d1/d4
	movem.l	d2-d3/d5,-(sp)
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	bsr.w	fp_ln_double
	subq.w	#2,d1
	bvs.w	fp_zero_double
	rts

;------------------------------------------------------------------------------
; ARCOTH (single) = ARTANH(1/x).
; Piece $1a5 of the library (needs mod_169, mod_1c1)
;------------------------------------------------------------------------------
fp_arcoth_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	bra.w	fp_artanh_single

;------------------------------------------------------------------------------
; ARCOTH (double) = ARTANH(1/x).
; Piece $19d of the library (needs mod_16a, mod_1c0)
;------------------------------------------------------------------------------
fp_arcoth_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	fp_artanh_double

;------------------------------------------------------------------------------
; Returns 1.0 single in d0/d1 (x^0 = 1 for fp_pow_single_entry).
; Piece $185 of the library (needs mod_1d5, mod_16f, mod_1d8, mod_187, mod_190, mod_16d, mod_18e)
;------------------------------------------------------------------------------
fp_one_single:
	move.l	#$80000000,d0                   ; mantissa $80000000, d1 = 2: 1.0
	moveq	#2,d1
	rts

;------------------------------------------------------------------------------
; Single power entry (jsr $14c4): exponent d2/d3 = 0 -> 1.0 (fp_one_single); else falls into fp_pow_single.
;------------------------------------------------------------------------------
fp_pow_single_entry:
	tst.l	d2                              ; y = 0?
	beq.s	fp_one_single

;------------------------------------------------------------------------------
; Single power: d0/d1 ^ d2/d3 = EXP(y*LN x). A negative base needs an integer exponent (else error 5); the
; result is negated for an odd exponent. 0^y = 0.
;------------------------------------------------------------------------------
fp_pow_single:
	tst.l	d0
	beq.w	fp_zero_single
	bclr	#$0,d1
	beq.s	fp_pow_single_pos
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.w	d3,d1
	move.l	d2,d0
	bsr.w	fp_int_single
	bsr.w	fp_cmp
	bne.w	err_illegal_function_call_2
	subq.w	#2,d1
	subq.w	#2,d3
	bsr.w	fp_int_single
	bsr.w	fp_cmp
	bne.s	.l06ec8
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bra.s	fp_pow_single_pos
.l06ec8:
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bsr.s	fp_pow_single_pos
	eori.w	#$1,d1
	rts

;------------------------------------------------------------------------------
; EXP(d2/d3 * LN(d0/d1)) (single).
;------------------------------------------------------------------------------
fp_pow_single_pos:
	move.l	d2,-(sp)
	move.w	d3,-(sp)
	bsr.w	fp_ln_single
	move.w	(sp)+,d3
	move.l	(sp)+,d2
	bsr.w	fp_mul_single
	bra.w	fp_exp_single

;------------------------------------------------------------------------------
; Returns 1.0 double in d0/d4/d1 (x^0 = 1 for fp_pow_double_entry).
; Piece $186 of the library (needs mod_1ca, mod_170, mod_1d8, mod_187, mod_18f, mod_16e, mod_18d)
;------------------------------------------------------------------------------
fp_one_double:
	move.l	#$80000000,d0
	moveq	#2,d1
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
; Double power entry (jsr $14c8): exponent d2/d5/d3 = 0 -> 1.0 (fp_one_double); else falls into fp_pow_double.
;------------------------------------------------------------------------------
fp_pow_double_entry:
	tst.l	d2
	beq.s	fp_one_double

;------------------------------------------------------------------------------
; Double power: d0/d4/d1 ^ d2/d5/d3, as fp_pow_single.
;------------------------------------------------------------------------------
fp_pow_double:
	tst.l	d0
	beq.w	fp_zero_double
	bclr	#$0,d1
	beq.s	fp_pow_double_pos
	movem.l	d0-d1/d4,-(sp)
	move.w	d3,d1
	move.l	d2,d0
	move.l	d5,d4
	bsr.w	fp_int_double
	bsr.w	fp_cmp
	bne.w	err_illegal_function_call_2
	cmp.l	d5,d4
	bne.w	err_illegal_function_call_2
	subq.w	#2,d1
	subq.w	#2,d3
	bsr.w	fp_int_double
	bsr.w	fp_cmp
	bne.s	.l06f3c
	cmp.l	d5,d4
	bne.s	.l06f3c
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bra.s	fp_pow_double_pos
.l06f3c:
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	fp_pow_double_pos
	eori.w	#$1,d1
	rts

;------------------------------------------------------------------------------
; EXP(y * LN x) (double).
;------------------------------------------------------------------------------
fp_pow_double_pos:
	movem.l	d2-d3/d5,-(sp)
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	bra.w	fp_exp_double

;------------------------------------------------------------------------------
; SGN: returns 0, 1.0 or -1.0 in d0/d1 (d4 = 0). Followed by an unlabelled ABS (clears the sign bit).
;------------------------------------------------------------------------------
fp_sgn:
	moveq	#0,d4
	tst.l	d0
	beq.w	fp_zero_single
	move.l	#$80000000,d0
	andi.w	#$1,d1
	bne.s	.l06f76
	moveq	#2,d1
	rts
.l06f76:
	moveq	#3,d1
	rts
	andi.w	#$fffe,d1                       ; ABS: clears the sign bit
	rts

;------------------------------------------------------------------------------
; RND(x) (single): x = 0 -> the last value ($b6/$ba(a5)); x = 1 -> a new value in 0..1; otherwise INT(RND*x).
; Piece $197 of the library (needs mod_16d, mod_16f, mod_1d9)
;------------------------------------------------------------------------------
fp_rnd:
	tst.l	d0
	beq.s	.l06fa6
	cmpi.l	#$80000000,d0
	bne.s	.l06f92
	cmpi.w	#$2,d1
	beq.s	fp_rnd_unit
.l06f92:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.s	fp_rnd_unit
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	bsr.w	fp_int_single
	bra.s	rnd_store_last
.l06fa6:
	move.l	rnd_last(a5),d0
	move.w	$ba(a5),d1
	rts

;------------------------------------------------------------------------------
; New random single in 0..1 from XBIOS Random (scaled and reduced to the fraction); stored in $b6/$ba(a5).
;------------------------------------------------------------------------------
fp_rnd_unit:
	movem.l	a0-a2,-(sp)
	move.w	sr,-(sp)
	move.w	#$2700,sr
	move.w	#$11,-(sp)
	trap	#14                             ; Random
	addq.l	#2,sp
	move.w	(sp)+,sr
	movem.l	(sp)+,a0-a2
	bsr.w	fp_from_long
	tst.l	d1
	bmi.s	rnd_store_last
	subi.w	#$30,d1

;------------------------------------------------------------------------------
; Stores d0/d1 as the last RND value ($b6/$ba(a5)).
;------------------------------------------------------------------------------
rnd_store_last:
	move.l	d0,rnd_last(a5)
	move.w	d1,$ba(a5)
	rts

;------------------------------------------------------------------------------
; FIX (double): truncates d0/d4/d1 towards zero.
; Piece $172 of the library (needs mod_1ca, mod_1fd)
;------------------------------------------------------------------------------
fp_fix_double:
	move.w	d1,d6
	bmi.w	fp_zero_double
	lsr.w	#1,d6
	beq.w	fp_zero_double
	cmpi.w	#$40,d6
	bcc.s	mantissa_mask_lo_done
	cmpi.w	#$20,d6
	bcc.s	mantissa_mask_lo
	moveq	#0,d4
	bra.s	mantissa_mask_hi

;------------------------------------------------------------------------------
; FIX (single): truncates d0/d1 towards zero.
; Piece $171 of the library (needs mod_1d5, mod_1fd)
;------------------------------------------------------------------------------
fp_fix_single:
	move.w	d1,d6
	bmi.w	fp_zero_single
	lsr.w	#1,d6
	beq.w	fp_zero_single
	cmpi.w	#$20,d6
	bcc.s	mantissa_mask_done

;------------------------------------------------------------------------------
; Clears the fraction bits of the mantissa high long d0 below bit position d6.
; Piece $1fd of the library
;------------------------------------------------------------------------------
mantissa_mask_hi:
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0

;------------------------------------------------------------------------------
; Returns (integer already).
;------------------------------------------------------------------------------
mantissa_mask_done:
	rts

;------------------------------------------------------------------------------
; Clears the fraction bits of the mantissa low long d4 (d6 = 32..63 bits kept).
;------------------------------------------------------------------------------
mantissa_mask_lo:
	moveq	#-1,d7
	subi.w	#$20,d6
	lsr.l	d6,d7
	not.l	d7
	move.l	d4,d6
	and.l	d7,d4

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
mantissa_mask_lo_done:
	rts

;------------------------------------------------------------------------------
; LOG(b,x) (single): LN(d2/d3) / LN(d0/d1).
; Piece $192 of the library (needs mod_190, mod_169)
;------------------------------------------------------------------------------
fp_log_base_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	d2,d0
	move.w	d3,d1
	bsr.w	fp_ln_single
	move.l	d0,d2
	move.w	d1,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	move.w	d3,-(sp)
	move.l	d2,-(sp)
	bsr.w	fp_ln_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; LOG(b,x) (double): LN(d2/d5/d3) / LN(d0/d4/d1).
; Piece $191 of the library (needs mod_18f, mod_16a)
;------------------------------------------------------------------------------
fp_log_base_double:
	movem.l	d0-d1/d4,-(sp)
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5
	exg	d2,d0
	exg	d4,d5
	exg	d1,d3
	movem.l	d2-d3/d5,-(sp)
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; GEMDOS call (parameters already pushed by the caller, usually Fwrite); TOS error if negative, disk full (61)
; when fewer bytes were written than requested (4(sp)). Return address kept in $1c(a5).
; Piece $1fb of the library (needs rt_mouseon, mod_182, mod_1f3)
;------------------------------------------------------------------------------
gemdos_write_checked:
	move.l	(sp)+,saved_return_gemdos(a5)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	cmp.l	4(sp),d0
	bne.w	err_disk_full
	move.l	saved_return_gemdos(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; Switches the text console to screen d0 (0-15): hides the cursor, selects the window descriptor ($102a(a5) +
; 30*d0) as current ($1024(a5)), sets the cursor pointer, logical/physical screen base and resolution, Line-A setup.
;------------------------------------------------------------------------------
screen_select:
	movem.l	d5-d6/a3/a5-a6,-(sp)
	move.w	sr,-(sp)
	move.w	#$2400,sr
	andi.w	#$f,d0
	lea	cur_window(a5),a4
	movea.l	(a4),a3
	move.w	(a3),d5
	move.w	2(a3),d6
	tst.b	5(a4)
	beq.s	.l070b2
	bsr.w	cursor_toggle
.l070b2:
	mulu.w	#$1e,d0
	lea	window_records(a5),a3
	adda.w	d0,a3
	move.l	a3,(a4)+
	clr.w	(a4)
	move.w	2(a3),d0
	add.w	$1a(a3),d0
	mulu.w	#$50,d0
	add.w	(a3),d0
	add.w	$16(a3),d0
	subq.l	#8,a4
	lea	text_screen_buf(a5),a0
	adda.w	d0,a0
	move.l	a0,(a4)
	move.l	$12(a3),$44e.w                  ; _v_bas_ad, logical screen base
	lea	$70.w,a1                        ; VBL vector
	movea.l	(a1),a2
	lea	null_rte(pc),a0
	move.l	a0,(a1)
	move.w	#$2700,sr
	bsr.w	rt_wvbl
	moveq	#3,d3
	and.b	$11(a3),d3
	move.b	d3,$44c.w                       ; sshiftmd
	move.b	d3,$ffff8260.w                  ; shift mode
	move.b	$13(a3),$ffff8201.w             ; video base high
	move.b	$14(a3),$ffff8203.w             ; video base mid
	move.w	#$2400,sr
	move.l	a2,(a1)
	ext.w	d3
	asl.w	#2,d3

;------------------------------------------------------------------------------
; Sets the Line-A screen maximum for resolution d3*4 (res_max_xy) and clamps the mouse position to it.
;------------------------------------------------------------------------------
mouse_clamp_to_res:
	movea.l	mouse_buttons_ptr(a5),a0
	move.w	#$2700,sr
	move.l	res_max_xy(pc,d3.w),-$5a(a0)
	movem.w	(a0),d0-d1
	move.w	-$5a(a0),d2
	cmp.w	d2,d0
	bcs.s	.l07136
	move.w	d2,d0
.l07136:
	move.w	-$58(a0),d2
	cmp.w	d2,d1
	bcs.s	.l07140
	move.w	d2,d1
.l07140:
	movem.w	d0-d1,(a0)

;------------------------------------------------------------------------------
; Line-A init; sets planes/bytes per line and fills the BITBLT source MFDB geometry for resolution d3*4.
;------------------------------------------------------------------------------
linea_set_res_info:
	move.w	(sp)+,sr
	dc.w	$a000                           ; Line-A Initialise
	move.l	res_planes_bytes(pc,d3.w),(a0)
	lea	bitblt_src_mfdb_size(pc),a0
	move.l	res_max_xy(pc,d3.w),(a0)
	addq.w	#1,(a0)+
	addq.w	#1,(a0)+
	move.w	res_width_words(pc,d3.w),(a0)+
	moveq	#0,d0
	move.w	res_planes_bytes(pc,d3.w),d0
	move.l	d0,(a0)
	move.l	d0,$14(a0)
	movem.l	(sp)+,d5-d6/a3/a5-a6
	rts

; Per resolution: planes, bytes per line (4/160, 2/160, 1/80).
res_planes_bytes:
	dc.w	$0004,$00a0,$0002,$00a0,$0001,$0050

; Per resolution: maximum x, y (319/199, 639/199, 639/399).
res_max_xy:
	dc.w	$013f,$00c7,$027f,$00c7,$027f,$018f

; Per resolution: screen width in words (20, 40, 40).
res_width_words:
	dc.w	$0014,$0000,$0028,$0000,$0028

;------------------------------------------------------------------------------
; Moves the string heap ($8a(a5)..$60(a5)) by d4 bytes from address a4 on (for growing/shrinking memory
; below it), adjusting the descriptors that point into the moved part. Error 7 if there is no room.
; Piece $1e7 of the library (needs mod_173, mod_174)
;------------------------------------------------------------------------------
str_heap_shift:
	tst.l	d4
	bne.s	.l07196
	rts
.l07196:
	movem.l	d0-d2/a0-a2,-(sp)
	movea.l	strtemp_free(a5),a0
	suba.l	d4,a0
	cmpa.l	str_heap_ptr(a5),a0
	bcc.s	.l071b2
	bsr.w	str_garbage_collect
	cmpa.l	str_heap_ptr(a5),a0
	bcs.w	err_out_of_memory
.l071b2:
	movea.l	heap_ptr4(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l071d8
.l071c0:
	move.w	(a0)+,d0
	movea.l	(a0)+,a2
	cmpa.l	(a2),a0
	bne.s	.l071d6
	add.l	d4,(a2)
	cmpa.l	d1,a2
	bcc.s	.l071d6
	cmpa.l	a4,a2
	bcs.s	.l071d6
	add.l	d4,-$4(a0)
.l071d6:
	adda.l	d0,a0
.l071d8:
	cmpa.l	d1,a0
	bcs.s	.l071c0
	add.l	d4,str_heap_ptr(a5)
	add.l	d4,heap_ptr4(a5)
	tst.l	d4
	bmi.s	.l0721e
	movea.l	d1,a0
	movea.l	d1,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l071f8
	move.w	-(a0),-(a1)
.l071f8:
	lsr.l	#1,d0
	bcc.s	.l071fe
	move.l	-(a0),-(a1)
.l071fe:
	lsr.l	#1,d0
	bcs.s	.l0720a
	bra.s	.l0720e
.l07204:
	swap	d0
.l07206:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0720a:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0720e:
	dbra	d0,.l07206
	swap	d0
	dbra	d0,.l07204
	movem.l	(sp)+,d0-d2/a0-a2
	rts
.l0721e:
	movea.l	a4,a0
	movea.l	a4,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l0722e
	move.w	(a0)+,(a1)+
.l0722e:
	lsr.l	#1,d0
	bcc.s	.l07234
	move.l	(a0)+,(a1)+
.l07234:
	lsr.l	#1,d0
	bcs.s	.l07240
	bra.s	.l07244
.l0723a:
	swap	d0
.l0723c:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l07240:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l07244:
	dbra	d0,.l0723c
	swap	d0
	dbra	d0,.l0723a
	movem.l	(sp)+,d0-d2/a0-a2
	rts

;------------------------------------------------------------------------------
; PRINT USING: merges the formatted number (text at a2) into the field template at $5ea(a5): digits, thousands
; separators, sign, decimals, exponent; '%' when it does not fit.
;------------------------------------------------------------------------------
using_fill_number:
	moveq	#0,d2
	movea.l	fmt_buf(a5),a3
	move.b	(a2),using_sign_char(a5)
	moveq	#0,d7
	moveq	#0,d1
	moveq	#-2,d0
.l07264:
	addq.l	#1,d0
	move.b	1(a2,d0.w),d2
	beq.s	.l0727e
	cmpi.b	#$2e,d2
	beq.s	.l0727e
	cmpi.b	#$45,d2
	beq.s	.l0727e
	cmpi.b	#$44,d2
	bne.s	.l07264
.l0727e:
	move.b	-$28(a3),d1
	tst.w	d0
	bne.s	.l0728e
	move.b	#$30,(a2)
	addq.l	#1,d0
	subq.w	#1,a2
.l0728e:
	move.w	d0,d6
	sub.w	d0,d1
	tst.b	-$24(a3)
	beq.s	.l072a6
	subq.l	#1,d0
	divu.w	#$3,d0
	move.w	d0,d5
	swap	d0
	move.w	d0,d6
	sub.w	d5,d1
.l072a6:
	tst.w	d1
	bmi.w	.l07384
	bne.s	.l072b8
	tst.b	-$22(a3)
	beq.w	.l07384
	bra.s	.l072ca
.l072b8:
	move.w	d1,d0
	subq.w	#1,d0
.l072bc:
	move.b	-$1e(a3,d0.w),d2
	move.b	-$23(a3),0(a3,d2.w)
	dbra	d0,.l072bc
.l072ca:
	move.w	#$20,d3
	move.b	-$22(a3),d2
	bne.s	.l072dc
	move.b	-$1f(a3,d1.w),d2
	move.b	-$23(a3),d3
.l072dc:
	move.b	using_sign_char(a5),0(a3,d2.w)
	addq.w	#1,a2
	cmpi.b	#$2d,using_sign_char(a5)
	beq.s	.l072fc
	move.b	d3,0(a3,d2.w)
	tst.b	-$21(a3)
	beq.s	.l072fc
	move.b	#$2b,0(a3,d2.w)
.l072fc:
	tst.b	-$24(a3)
	bne.s	.l07312
	clr.w	d5
	bra.s	.l0731c
.l07306:
	move.b	-$1e(a3,d1.w),d2
	move.b	-$24(a3),0(a3,d2.w)
	addq.w	#1,d1
.l07312:
	move.b	-$1e(a3,d1.w),d2
	move.b	(a2)+,0(a3,d2.w)
	addq.w	#1,d1
.l0731c:
	dbra	d6,.l07312
	moveq	#2,d6
	dbra	d5,.l07306
	tst.b	-$26(a3)
	beq.s	.l0735a
	move.b	-$27(a3),d7
	cmpi.b	#$2e,(a2)+
	bne.s	.l07346
.l07336:
	move.b	(a2)+,d3
	beq.s	.l07346
	cmpi.b	#$45,d3
	beq.s	.l07346
	cmpi.b	#$44,d3
	bne.s	.l0734c
.l07346:
	subq.l	#1,a2
	move.b	#$30,d3
.l0734c:
	move.b	-$1e(a3,d1.w),d2
	addq.w	#1,d1
	move.b	d3,0(a3,d2.w)
	dbra	d7,.l07336
.l0735a:
	move.b	-$25(a3),d3
	beq.s	.l073ac
.l07360:
	move.b	(a2)+,d0
	cmpi.b	#$45,d0
	beq.s	.l0736e
	cmpi.b	#$44,d0
	bne.s	.l07360
.l0736e:
	subq.l	#1,a2
	move.b	(a2)+,0(a3,d3.w)
	move.b	-$20(a3),d2
	subq.w	#1,d2
	move.l	a2,d7
.l0737c:
	tst.b	(a2)+
	dbeq	d2,.l0737c
	beq.s	.l0739a
.l07384:
	clr.w	d0
	move.b	-$1e(a3),d0
	move.b	#$25,0(a3,d0.w)
	rts
.l07392:
	addq.w	#1,d3
	move.b	#$20,0(a3,d3.w)
.l0739a:
	dbra	d2,.l07392
	movea.l	d7,a2
.l073a0:
	addq.w	#1,d3
	move.b	(a2)+,d0
	beq.s	.l073ac
	move.b	d0,0(a3,d3.w)
	bra.s	.l073a0
.l073ac:
	rts

;------------------------------------------------------------------------------
; PRINT USING: analyses the format string d0/d1 into the descriptor bytes below fmt_buf $5ea(a5) (digits
; before/after the point, separators, sign, fill char, ^^^^ exponent); sets $5e8(a5). Error 2 on a bad format.
;------------------------------------------------------------------------------
using_parse_format_2:
	movea.l	d0,a1
	move.w	d1,d7
	movea.l	fmt_buf(a5),a3
	clr.b	-$28(a3)
	move.l	#$ff000000,-$27(a3)
	clr.b	-$22(a3)
	clr.l	-$21(a3)
	move.b	#$20,-$23(a3)
	moveq	#-2,d0
	moveq	#0,d2
	clr.w	d3
	clr.w	d4
	move.l	#$202c202e,d5
.l073de:
	addq.w	#1,d0
.l073e0:
	bsr.w	using_next_format_char
	bcc.s	.l0740e
	cmpi.b	#$5f,d1
	beq.s	.l073de
	cmpi.b	#$23,d1
	bne.s	.l073f6
	move.b	d2,-$1e(a3)
.l073f6:
	cmpi.b	#$2c,d1
	bne.s	.l07402
	addi.w	#$100,d4
	move.b	d2,d4
.l07402:
	cmp.b	d5,d1
	bne.s	.l073e0
	addi.w	#$100,d3
	move.b	d2,d3
	bra.s	.l073e0
.l0740e:
	subq.w	#1,d2
	move.w	d2,fmt_len(a5)
	addq.w	#1,d2
	tst.w	d3
	beq.s	.l07436
	tst.w	d4
	beq.s	.l0743e
	cmp.b	d3,d4
	bcs.s	.l07426
	move.w	d4,d3
	swap	d5
.l07426:
	move.b	d5,-$1f(a3)
	swap	d5
	move.b	d5,-$24(a3)
	move.b	d3,-$26(a3)
	bra.s	.l07452
.l07436:
	tst.w	d4
	beq.s	.l07452
	move.w	d4,d3
	swap	d5
.l0743e:
	cmpi.w	#$200,d3
	bcc.s	.l0744e
	move.b	d3,-$26(a3)
	move.b	d5,-$1f(a3)
	bra.s	.l07452
.l0744e:
	move.b	d5,-$24(a3)
.l07452:
	moveq	#-2,d0
	moveq	#0,d2
	moveq	#0,d4
.l07458:
	addq.w	#1,d0
.l0745a:
	bsr.w	using_next_format_char
	bcc.w	.l07552
.l07462:
	cmpi.b	#$5e,d1
	bne.s	.l07482
	addq.b	#1,-$20(a3)
	cmpi.b	#$5e,-$1(a1,d0.w)
	beq.s	.l0745a
	tst.b	-$25(a3)
	bne.w	err_syntax
	move.b	d2,-$25(a3)
	bra.s	.l0745a
.l07482:
	cmpi.b	#$5f,d1
	bne.s	.l07490
	move.b	1(a1,d0.w),0(a3,d2.w)
	bra.s	.l07458
.l07490:
	cmpi.b	#$2a,d1
	bne.s	.l074c2
	tst.b	-$26(a3)
	beq.s	.l074a4
	cmp.b	-$26(a3),d2
	bcc.w	err_syntax
.l074a4:
	addq.b	#2,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	bsr.w	using_next_format_char
	bcc.w	err_syntax
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	move.b	d1,-$23(a3)
	bra.s	.l0745a
.l074c2:
	cmpi.b	#$2d,d1
	beq.s	.l074d4
	cmpi.b	#$2b,d1
	bne.s	.l07514
	move.b	#$1,-$21(a3)
.l074d4:
	move.b	d2,-$22(a3)
	tst.b	-$28(a3)
	bne.w	.l0745a
	tst.b	-$27(a3)
	bpl.w	.l0745a
	bsr.s	using_next_format_char
	bcc.w	err_syntax
	cmpi.b	#$23,d1
	beq.s	.l074fc
	cmpi.b	#$2a,d1
	bne.w	.l07462
.l074fc:
	clr.b	-$22(a3)
	addi.b	#$1,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	subq.b	#1,-$1e(a3,d4.w)
	addq.w	#1,d4
	bra.w	.l07462
.l07514:
	cmpi.b	#$23,d1
	bne.s	.l0753c
.l0751a:
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	tst.b	-$26(a3)
	beq.s	.l07534
	cmp.b	-$26(a3),d2
	bcs.s	.l07534
	addq.b	#1,-$27(a3)
	bra.w	.l0745a
.l07534:
	addq.b	#1,-$28(a3)
	bra.w	.l0745a
.l0753c:
	cmp.b	-$24(a3),d1
	beq.s	.l0751a
	cmp.b	-$1f(a3),d1
	bne.w	.l0745a
	cmp.b	-$26(a3),d2
	beq.w	.l0745a
.l07552:
	tst.b	-$25(a3)
	sne	using_state(a5)
	seq	num_fixed_form(a5)

;------------------------------------------------------------------------------
; Next format character: d1 = char at a1+d0 (copied to the template); CCR from cmp d7,d0 (end of string).
;------------------------------------------------------------------------------
using_next_format_char:
	addq.w	#1,d0
	addq.w	#1,d2
	move.b	0(a1,d0.w),d1
	move.b	d1,0(a3,d2.w)
	cmp.w	d7,d0
	rts

;------------------------------------------------------------------------------
; MAT: byte offset of element (row d4, column d0) in d3: (d4 * columns + d0) * 6 (single, $338(a5) set) or 10.
; Piece $188 of the library
;------------------------------------------------------------------------------
mat_elem_offset:
	move.l	d2,-(sp)
	moveq	#0,d3
	move.l	-$4(a3),d3
	andi.l	#$ffff,d0
	mulu.w	d4,d3
	add.l	d0,d3
	move.l	d3,-(sp)
	add.l	d3,d3
	tst.b	det_type(a5)
	bne.s	.l0758c
	add.l	d3,d3
.l0758c:
	add.l	(sp)+,d3
	add.l	d3,d3
	move.l	(sp)+,d2
	rts

;------------------------------------------------------------------------------
; MAT: swaps rows d4 and d5 of the matrix at a3 (all $92(a5) columns); toggles the sign flag $33a(a5).
; Piece $1ce of the library (needs mod_188, mod_1f4, mod_1ca, mod_1f5, mod_1cb, mod_169, mod_16a, mod_167, mod_168,
; mod_1cd, mod_1c9, mod_173, mod_174)
;------------------------------------------------------------------------------
mat_swap_rows:
	movem.l	d0-d6/a4,-(sp)
	moveq	#0,d4
.l0759a:
	bsr.s	mat_elem_offset
	movea.l	d3,a4
	exg	d0,d5
	bsr.s	mat_elem_offset
	exg	d0,d5
	move.w	0(a3,d3.l),d6
	move.w	0(a3,a4.l),0(a3,d3.l)
	move.w	d6,0(a3,a4.l)
	move.l	2(a3,d3.l),d6
	move.l	2(a3,a4.l),2(a3,d3.l)
	move.l	d6,2(a3,a4.l)
	tst.b	det_type(a5)
	bne.s	.l075d4
	move.l	6(a3,d3.l),d6
	move.l	6(a3,a4.l),6(a3,d3.l)
	move.l	d6,6(a3,a4.l)
.l075d4:
	addq.w	#1,d4
	cmp.w	det_dim(a5),d4
	bcs.s	.l0759a
	movem.l	(sp)+,d0-d6/a4
	not.b	mat_det_negate(a5)
	rts

;------------------------------------------------------------------------------
; MAT DET/INV entry: clears the flags; error 5 if the matrix is not square (d0 <> d4).
;------------------------------------------------------------------------------
mat_det_invert:
	sf	mat_inv_flag(a5)
	sf	mat_det_negate(a5)
	cmp.w	d0,d4
	bne.w	err_illegal_function_call_2

;------------------------------------------------------------------------------
; MAT: Gaussian elimination with row swaps on a work copy; with $339(a5) set also applies the steps to the
; matrix at $a0(a5) (inverse). Returns the determinant in d0/d4/d1 (d6 = single flag). Error 47 when singular.
;------------------------------------------------------------------------------
mat_gauss_eliminate:
	bsr.w	mat_copy_to_work
	clr.w	mat_pivot(a5)
	clr.w	mat_row(a5)
.l07600:
	move.w	mat_pivot(a5),d4
	move.w	d4,d0
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	bne.s	.l07646
.l07610:
	addq.w	#1,d0
	cmp.w	det_dim(a5),d0
	bcs.s	.l07624
	tst.b	mat_inv_flag(a5)
	bne.w	err_matrix_not_regular
	bra.w	fp_zero_double
.l07624:
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	beq.s	.l07610
	move.w	d4,d5
	bsr.w	mat_swap_rows
	tst.b	mat_inv_flag(a5)
	beq.s	.l07646
	move.l	a3,-(sp)
	movea.l	mat_inverse_ptr(a5),a3
	bsr.w	mat_swap_rows
	movea.l	(sp)+,a3
.l07646:
	move.w	mat_row(a5),d0
.l0764a:
	move.w	mat_pivot(a5),d4
	cmp.w	d0,d4
	bne.s	.l0765e
	addq.w	#1,d0
	move.w	d0,mat_row(a5)
	cmp.w	det_dim(a5),d0
	bcc.s	.l076ae
.l0765e:
	move.w	d4,d0
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	move.w	mat_row(a5),d0
	bsr.w	mat_elem_offset
	move.w	0(a3,a4.l),d1
	move.l	2(a3,a4.l),d0
	move.l	6(a3,a4.l),d4
	move.l	2(a3,d3.l),d2
	move.l	6(a3,d3.l),d5
	move.w	0(a3,d3.l),d3
	bsr.w	mat_fp_div
	bsr.w	mat_row_subtract
	tst.b	mat_inv_flag(a5)
	beq.s	.l076a0
	move.l	a3,-(sp)
	movea.l	mat_inverse_ptr(a5),a3
	bsr.w	mat_row_subtract
	movea.l	(sp)+,a3
.l076a0:
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	det_dim(a5),d0
	bcs.s	.l0764a
.l076ae:
	addq.w	#1,mat_pivot(a5)
	clr.w	mat_row(a5)
	move.w	mat_pivot(a5),d4
	cmp.w	det_dim(a5),d4
	bcs.w	.l07600
	clr.w	mat_pivot(a5)
	clr.w	mat_row(a5)
	clr.w	d0
	clr.w	d4
	tst.b	mat_inv_flag(a5)
	bne.w	mat_normalize_inverse_rows
	bsr.s	mat_load_elem
.l076d8:
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,mat_pivot(a5)
	move.w	mat_pivot(a5),d4
	move.w	d4,d0
	cmp.w	det_dim(a5),d0
	bcc.s	.l07704
	bsr.w	mat_elem_offset
	move.l	2(a3,d3.l),d2
	move.l	6(a3,d3.l),d5
	move.w	0(a3,d3.l),d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	mat_fp_mul
	bra.s	.l076d8
.l07704:
	movem.l	(sp)+,d0-d1/d4
	tst.b	mat_det_negate(a5)
	beq.s	.l07712
	eori.w	#$1,d1
.l07712:
	clr.w	d6
	move.b	det_type(a5),d6
	rts

;------------------------------------------------------------------------------
; Multiplies single or double by $338(a5).
; Piece $1cb of the library (needs mod_16d, mod_16e)
;------------------------------------------------------------------------------
mat_fp_mul:
	tst.b	det_type(a5)
	bne.w	fp_mul_single
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Divides (d2 / d0) single or double by $338(a5).
;------------------------------------------------------------------------------
mat_fp_div:
	tst.b	det_type(a5)
	bne.w	fp_div_single
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; Subtracts (d2 - d0) single or double by $338(a5).
;------------------------------------------------------------------------------
mat_fp_sub:
	tst.b	det_type(a5)
	bne.w	fp_rsub_single
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; Adds single or double by $338(a5).
; Piece $1cc of the library (needs mod_15f, mod_160)
;------------------------------------------------------------------------------
mat_fp_add:
	tst.b	det_type(a5)
	bne.w	fp_add_single
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Loads element (d4, d0) of the matrix at a3 into d0/d4/d1 (offset in d3).
; Piece $1f5 of the library (needs mod_188)
;------------------------------------------------------------------------------
mat_load_elem:
	bsr.w	mat_elem_offset
	move.w	0(a3,d3.l),d1
	move.l	2(a3,d3.l),d0
	move.l	6(a3,d3.l),d4
	rts

;------------------------------------------------------------------------------
; Row $94(a5) -= factor (d0/d4/d1) * row $a8(a5), over all columns.
;------------------------------------------------------------------------------
mat_row_subtract:
	movem.l	d0-d5/a4,-(sp)
	move.w	#$0,mat_col(a5)
	movem.l	d0-d1/d4,-(sp)
	move.w	mat_col(a5),d4
.l0776e:
	move.w	mat_pivot(a5),d0
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	move.w	mat_row(a5),d0
	bsr.w	mat_elem_offset
	movem.l	(sp),d0-d1/d4
	move.l	d3,-(sp)
	move.l	2(a3,a4.l),d2
	move.l	6(a3,a4.l),d5
	move.w	0(a3,a4.l),d3
	bsr.s	mat_fp_mul
	movea.l	(sp)+,a4
	move.l	2(a3,a4.l),d2
	move.l	6(a3,a4.l),d5
	move.w	0(a3,a4.l),d3
	bsr.s	mat_fp_sub
	bsr.w	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	det_dim(a5),d4
	bcs.s	.l0776e
	addq.l	#8,sp
	addq.l	#4,sp
	movem.l	(sp)+,d0-d5/a4
	rts

;------------------------------------------------------------------------------
; Inverse: divides each row of the matrix at $a0(a5) by its pivot element.
;------------------------------------------------------------------------------
mat_normalize_inverse_rows:
	move.w	d0,d4
	bsr.s	mat_load_elem
	move.w	#$2,d3
	move.l	#$80000000,d2
	moveq	#0,d5
	bsr.w	mat_fp_div
	move.l	a3,-(sp)
	movea.l	mat_inverse_ptr(a5),a3
	bsr.s	mat_row_scale
	movea.l	(sp)+,a3
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	det_dim(a5),d0
	bcs.s	mat_normalize_inverse_rows
	rts

;------------------------------------------------------------------------------
; Multiplies row $94(a5) of the matrix at a3 by the value on the stack (d0/d4/d1).
; Piece $1c9 of the library (needs mod_1f5, mod_1cb, mod_1cd)
;------------------------------------------------------------------------------
mat_row_scale:
	movem.l	d0-d1/d4,-(sp)
	clr.w	mat_col(a5)
	move.w	mat_col(a5),d4
.l077fa:
	move.w	mat_row(a5),d0
	bsr.w	mat_load_elem
	move.l	d3,d7
	movem.l	(sp),d2-d3/d5
	move.l	d7,-(sp)
	bsr.w	mat_fp_mul
	movea.l	(sp)+,a4
	bsr.s	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	det_dim(a5),d4
	bcs.s	.l077fa
	adda.w	#$c,sp
	rts

;------------------------------------------------------------------------------
; Stores d0/d4/d1 as the element at offset a4 of the matrix at a3.
; Piece $1cd of the library
;------------------------------------------------------------------------------
mat_store_elem:
	move.w	d1,0(a3,a4.l)
	move.l	d0,2(a3,a4.l)
	tst.b	det_type(a5)
	bne.s	.l07838
	move.l	d4,6(a3,a4.l)
.l07838:
	rts

;------------------------------------------------------------------------------
; ERROR 47: Matrix not regular.
; Piece $1f4 of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
err_matrix_not_regular:
	moveq	#47,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Copies the matrix at a3 (d3 bytes + header) to free string space at $60(a5) and points a3 at the copy.
; Garbage-collects first if needed; error 7.
;------------------------------------------------------------------------------
mat_copy_to_work:
	move.l	d3,d0
	addi.l	#$e,d0
	move.l	strtemp_free(a5),d1
	sub.l	str_heap_ptr(a5),d1
	cmp.l	d1,d0
	bcs.s	.l07866
	bsr.w	str_garbage_collect
	move.l	strtemp_free(a5),d1
	sub.l	str_heap_ptr(a5),d1
	cmp.l	d1,d0
	bcs.s	.l07866
	bra.s	err_out_of_memory
.l07866:
	movea.l	str_heap_ptr(a5),a0
	subq.l	#6,a3
	lsr.l	#1,d0
.l0786e:
	move.w	(a3)+,(a0)+
	subq.l	#1,d0
	bne.s	.l0786e
	movea.l	str_heap_ptr(a5),a3
	addq.l	#6,a3
	rts

;------------------------------------------------------------------------------
; TOS error: ERROR 57 ("TOS error #nn") with the negated GEMDOS code in the high byte.
; Piece $182 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_tos:
	neg.l	d0
	asl.w	#8,d0
	move.b	#$39,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 3: RETURN without GOSUB.
;------------------------------------------------------------------------------
err_return_without_gosub:
	moveq	#3,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 6: Overflow.
; Piece $159 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_overflow:
	moveq	#6,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 44: Out of memory or odd MALLOCation.
; Piece $1e6 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_malloc:
	moveq	#44,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 7: Out of memory (resets sp from $7c(a5) first).
; Piece $174 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_out_of_memory:
	movea.l	stack_top(a5),sp
	moveq	#7,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 56: File not open.
; Piece $14c of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_file_not_open:
	moveq	#56,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 54: Bad file mode.
; Piece $14d of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_bad_file_mode:
	moveq	#54,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 61: Disk full.
; Piece $1f3 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_disk_full:
	moveq	#61,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 5: Illegal function call (d0 = 5, raise_error).
; Piece $187 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_illegal_function_call_2:
	moveq	#5,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 11: Division by zero.
; Piece $1f0 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_division_by_zero:
	moveq	#11,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 15: String too long.
; Piece $161 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_string_too_long:
	moveq	#15,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 55: File already open.
; Piece $1ec of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_file_already_open:
	moveq	#55,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 2: Syntax error (bad PRINT USING format).
; Piece $17d of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_syntax:
	moveq	#2,d0

;------------------------------------------------------------------------------
; Raises ERROR d0 (rt_error_n).
; Piece $1fc of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
raise_error:
	bra.w	rt_error

;------------------------------------------------------------------------------
; Exception handlers: 8 word offsets ($10..$2c, misread as ori.b) to stubs moveq #34..#41,d0 / bra raise_error
; (bus error, address error, illegal, zero divide, CHK, TRAPV, privilege, trace).
;------------------------------------------------------------------------------
exception_error_stubs:
	ori.b	#$14,(a0)
	ori.b	#$1c,(a0)+
	ori.b	#$24,-(a0)
	ori.b	#$2c,$7022(a0)
	bra.s	raise_error
	moveq	#35,d0
	bra.s	raise_error
	moveq	#36,d0
	bra.s	raise_error
	moveq	#37,d0
	bra.s	raise_error
	moveq	#38,d0
	bra.s	raise_error
	moveq	#39,d0
	bra.s	raise_error
	moveq	#40,d0
	bra.s	raise_error
	moveq	#41,d0
	bra.s	raise_error

; BITBLT source MFDB (address long, then the geometry at bitblt_src_mfdb_size).
bitblt_src_mfdb:
	dc.w	$0000,$0000

; Source MFDB width, height, width in words, standard flag, planes (set for the screen by linea_set_res_info).
bitblt_src_mfdb_size:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

; BITBLT destination MFDB (address long).
bitblt_dst_mfdb:
	dc.w	$0000,$0000

; Destination MFDB geometry.
bitblt_dst_mfdb_size:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

; The 8 exception vectors from $8 (bus error ...) saved at start-up and restored at exit.
saved_exception_vectors:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000

; Zeroed 10-byte block put in the runtime's hook pointer list at start-up.
default_hook_block:
	dc.w	$0000,$0000,$0000,$0000,$0000

; Byte set asynchronously; when found set, cleared and the program is interrupted (code -3).
async_break_flag:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000
a5_base:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000

; Two bytes copied from the command line/basepage at start-up (loc_00ccc); start of the zero area.
startup_word_buf:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000

;------------------------------------------------------------------------------
; The jump table: the runtime's routines, a bra.w each.  The start-up moves everything from a5_base on
; up by $1380 (the runtime's variables go below it), so entry i is at $1380+4*i(a5): a program calls
; routine i-2 as jsr $1388+4*(i-2)(a5).
;------------------------------------------------------------------------------
jump_table:
	bra.w	rt_between_statements_events    ; $1380(a5): patched-in statement hook: restores slot $1388 from slot
                                                ;   $1380 (a0 -> jt_1388), runs the pending events (ON ... handlers),
                                                ;   then continues as rt_between_statements

jt_1384:
	bra.w	rt_event_hook_template          ; $1384(a5): not a routine: template slot copied over $1388 when an
                                                ;   event is pending; its bra.w lands on the 'lea jt_1388(pc),a0' before
                                                ;   rt_between_statements_events

jt_1388:
	bra.w	rt_between_statements           ; $1388(a5): called between statements (multitasking, TRON): records the
                                                ;   statement address and sp for errors/RESUME; patched to run pending
                                                ;   events

jt_138c:
	bra.w	rt_clear                        ; $138c(a5): CLEAR: closes all channels, frees MEMORY blocks, resets
                                                ;   sprites/screen/event handlers, clears all variables and the string
                                                ;   area, RESTORE

jt_1390:
	bra.w	rt_end                          ; $1390(a5): END: restores the system (events, vectors, screen,
                                                ;   VDI/AES), closes files and exits the program

jt_1394:
	bra.w	rt_double_to_long               ; $1394(a5): double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6

jt_1398:
	bra.w	rt_single_to_long               ; $1398(a5): single d0/d1 (d1 = exponent*2 + sign) to long d0 (rounded);
                                                ;   overflow -> ERROR 6

jt_139c:
	bra.w	rt_double_to_single             ; $139c(a5): double d0/d1/d4 to single d0/d1, rounding with the top bit
                                                ;   of d4; overflow -> ERROR 6

jt_13a0:
	bra.w	rt_long_to_single               ; $13a0(a5): long d0 to single d0/d1 (normalised mantissa, d1 =
                                                ;   exponent*2 + sign; 0 -> d1 = $8000)

jt_13a4:
	bra.w	rt_repeat                       ; $13a4(a5): REPEAT/WHILE marker: does nothing (rts)

jt_13a8:
	bra.w	rt_print_long                   ; $13a8(a5): PRINT of a long d0 (STR$ then printed, no separator)

jt_13ac:
	bra.w	rt_print_long_comma             ; $13ac(a5): PRINT of a long d0 followed by ',' (TAB)

jt_13b0:
	bra.w	rt_print_long_newline           ; $13b0(a5): PRINT of a long d0 followed by a new line

jt_13b4:
	bra.w	rt_asc                          ; $13b4(a5): ASC/MID$ byte of the string variable a2 at position d0
                                                ;   (1-based): d0 = character code, 0 past the end; handles FIELD
                                                ;   strings

jt_13b8:
	bra.w	rt_data                         ; $13b8(a5): DATA block: pops the return address (the data after the
                                                ;   jsr) into the READ pointer and returns to the caller's caller
                                                ;   (RESTORE calls the block)

jt_13bc:
	bra.w	rt_bitblt_screen_to_mem         ; $13bc(a5): BITBLT screen -> memory: a1 = destination form, d0 = mode,
                                                ;   d2-d5 = positions and size; no clipping

jt_13c0:
	bra.w	rt_bitblt_mem_to_screen         ; $13c0(a5): BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5
                                                ;   = positions and size; clipped to CLIP when on

jt_13c4:
	bra.w	rt_double_inc                   ; $13c4(a5): double + 1: d0/d1/d4 = d0/d1/d4 + 1 (keeps d2-d3/d5-d7);
                                                ;   overflow -> ERROR 6

jt_13c8:
	bra.w	rt_double_dec                   ; $13c8(a5): double - 1: d0/d1/d4 = d0/d1/d4 - 1 (keeps d2-d3/d5-d7);
                                                ;   overflow -> ERROR 6

jt_13cc:
	bra.w	rt_single_inc                   ; $13cc(a5): single + 1: d0/d1 = d0/d1 + 1 (keeps d2-d7)

jt_13d0:
	bra.w	rt_single_dec                   ; $13d0(a5): single - 1: d0/d1 = d0/d1 - 1 (keeps d2-d7)

jt_13d4:
	bra.w	rt_single_add                   ; $13d4(a5): single addition d0/d1 = d0/d1 + d2/d3 (keeps d4-d7);
                                                ;   overflow -> ERROR 6

jt_13d8:
	bra.w	rt_double_add                   ; $13d8(a5): double addition d0/d1/d4 = d0/d1/d4 + d2/d3/d5 (keeps
                                                ;   d6-d7); overflow -> ERROR 6

jt_13dc:
	bra.w	rt_string_concat                ; $13dc(a5): string concatenation: new temporary = string d2/d3 (left) +
                                                ;   string d0/d1; out d0/d1; too long -> ERROR 15

jt_13e0:
	bra.w	rt_print_string                 ; $13e0(a5): PRINT of the string d0 (address)/d1 (length) on the current
                                                ;   output, no separator

jt_13e4:
	bra.w	rt_print_string_comma           ; $13e4(a5): PRINT of the string d0/d1 followed by ',' (TAB)

jt_13e8:
	bra.w	rt_print_string_newline         ; $13e8(a5): PRINT of the string d0/d1 followed by a new line (CR LF)

jt_13ec:
	bra.w	rt_string_constant              ; $13ec(a5): string constant after the call (length byte, text, padded
                                                ;   to even): out d0 = address, d1 = length; returns past it

jt_13f0:
	bra.w	rt_dim                          ; $13f0(a5): DIM: creates the array whose pointer is at d0(a6); d1 =
                                                ;   dimensions, d2 = element size (high word type), bounds on the stack;
                                                ;   moves other arrays and clears the elements

jt_13f4:
	bra.w	rt_print_double                 ; $13f4(a5): PRINT of a double d0/d1/d4 (STR$ then printed, no
                                                ;   separator)

jt_13f8:
	bra.w	rt_print_double_comma           ; $13f8(a5): PRINT of a double followed by ',' (TAB)

jt_13fc:
	bra.w	rt_print_double_newline         ; $13fc(a5): PRINT of a double followed by a new line

jt_1400:
	bra.w	rt_print_single                 ; $1400(a5): PRINT of a single d0/d1 (STR$ then printed, no separator)

jt_1404:
	bra.w	rt_print_single_comma           ; $1404(a5): PRINT of a single followed by ',' (TAB)

jt_1408:
	bra.w	rt_print_single_newline         ; $1408(a5): PRINT of a single followed by a new line

jt_140c:
	bra.w	rt_single_sub                   ; $140c(a5): single subtraction d0/d1 = d2/d3 (left) - d0/d1 (keeps
                                                ;   d4-d7)

jt_1410:
	bra.w	rt_double_sub                   ; $1410(a5): double subtraction d0/d1/d4 = d2/d3/d5 (left) - d0/d1/d4
                                                ;   (keeps d6-d7)

jt_1414:
	bra.w	rt_single_div                   ; $1414(a5): single division d0/d1 = d2/d3 (left) / d0/d1 (keeps d4-d7);
                                                ;   division by zero -> ERROR 11

jt_1418:
	bra.w	rt_double_div                   ; $1418(a5): double division d0/d1/d4 = d2/d3/d5 (left) / d0/d1/d4
                                                ;   (keeps d6-d7); division by zero -> ERROR 11

jt_141c:
	bra.w	rt_print_char                   ; $141c(a5): PRINT of the single character d0 on the current output

jt_1420:
	bra.w	rt_str_long                     ; $1420(a5): STR$ of a long d0: out d0/d1 = temporary string (sign or
                                                ;   space, digits); formatted as a single when USING is active

jt_1424:
	bra.w	rt_str_single                   ; $1424(a5): STR$ of a single d0/d1: out d0/d1 = temporary string (USING
                                                ;   format applied when active)

jt_1428:
	bra.w	rt_str_double                   ; $1428(a5): STR$ of a double d0/d1/d4: out d0/d1 = temporary string
                                                ;   (USING format applied when active)

jt_142c:
	bra.w	rt_single_mul                   ; $142c(a5): single multiplication d0/d1 = d0/d1 * d2/d3 (keeps d4-d7);
                                                ;   overflow -> ERROR 6

jt_1430:
	bra.w	rt_double_mul                   ; $1430(a5): double multiplication d0/d1/d4 = d0/d1/d4 * d2/d3/d5 (keeps
                                                ;   d6-d7)

jt_1434:
	bra.w	rt_int_single                   ; $1434(a5): INT of a single d0/d1 (floor), keeps d6-d7

jt_1438:
	bra.w	rt_int_double                   ; $1438(a5): INT of a double d0/d1/d4 (floor), keeps d6-d7

jt_143c:
	bra.w	rt_long_intdiv                  ; $143c(a5): integer division of longs (\): d0 = d0 \ d1, truncated,
                                                ;   signed

jt_1440:
	bra.w	rt_single_mod                   ; $1440(a5): MOD of singles: d0/d1 = d2/d3 - FIX(d2/d3 / d0/d1) * d0/d1
                                                ;   (keeps d4-d7)

jt_1444:
	bra.w	rt_double_mod                   ; $1444(a5): MOD of doubles: d0/d1/d4 = d2/d3/d5 - FIX(d2/d3/d5 /
                                                ;   d0/d1/d4) * d0/d1/d4

jt_1448:
	bra.w	rt_long_mod                     ; $1448(a5): MOD of longs: d0 = d0 MOD d1 (remainder, sign of the
                                                ;   dividend)

jt_144c:
	bra.w	rt_string_times                 ; $144c(a5): a string times a count: new temporary = d2 copies of the
                                                ;   string d0/d1; out d0/d1; too long -> ERROR 15

jt_1450:
	bra.w	rt_string_assign                ; $1450(a5): assigns the string d0/d1 to the string variable at a2
                                                ;   (allocates in the string heap with back pointer; GC, ERROR 7 when
                                                ;   full)

jt_1454:
	bra.w	rt_single_compare               ; $1454(a5): compares two singles: flags as for right (d0/d1) - left
                                                ;   (d2/d3)

jt_1458:
	bra.w	rt_double_compare               ; $1458(a5): compares two doubles: flags as for right (d0/d1/d4) - left
                                                ;   (d2/d3/d5)

jt_145c:
	bra.w	rt_print_channel                ; $145c(a5): PRINT #: selects output channel d0 for the following PRINTs
                                                ;   (0 = the screen again)

jt_1460:
	bra.w	rt_input_channel                ; $1460(a5): INPUT #: selects input channel d0 for the following
                                                ;   INPUT/INPUT$ (0 = the keyboard again); not open -> ERROR 56, wrong
                                                ;   mode -> ERROR 54

jt_1464:
	bra.w	rt_cmd                          ; $1464(a5): CMD: selects channel d0 for the CMD output (checks as PRINT
                                                ;   #)

jt_1468:
	bra.w	rt_error                        ; $1468(a5): ERROR n (d0; STOP is error $21): maps TOS errors, sets
                                                ;   ERR/ERL/ERR$, resets output; jumps to the ON ERROR target or prints
                                                ;   the message and ends

jt_146c:
	bra.w	rt_string_var_value             ; $146c(a5): value of the string variable a1: copies it into a new
                                                ;   temporary (also FIELD strings); out d0 = address, d1 = length

jt_1470:
	bra.w	rt_def_sprite_word0             ; $1470(a5): DEF SPRITE: stores the word d0 at +0 of sprite d5's record

jt_1474:
	bra.w	rt_def_sprite_buffer            ; $1474(a5): DEF SPRITE: stores the long d0 (background save buffer) at
                                                ;   +$14 of sprite d5's record

jt_1478:
	bra.w	rt_def_sprite_word_e            ; $1478(a5): DEF SPRITE: stores the word d0 at +$e of sprite d5's record

jt_147c:
	bra.w	rt_def_usr                      ; $147c(a5): DEF USR: stores the machine code address d0 for USR

jt_1480:
	bra.w	rt_using                        ; $1480(a5): USING format d0/d1 as a statement: sets the default format
                                                ;   for later STR$/PRINT (d1 = 0: off); format too long -> ERROR 15

jt_1484:
	bra.w	rt_print_using                  ; $1484(a5): PRINT USING format d0/d1: sets the format for the items
                                                ;   that follow

jt_1488:
	bra.w	rt_print_using_end              ; $1488(a5): end of PRINT USING's items: restores the USING format and
                                                ;   flag in force before

jt_148c:
	bra.w	rt_input_long                   ; $148c(a5): INPUT of a long: reads the next item (rt_input_item), VAL,
                                                ;   converts to long d0

jt_1490:
	bra.w	rt_input_double                 ; $1490(a5): INPUT of a number: reads the next item and converts it with
                                                ;   VAL (out double d0/d1/d4)

jt_1494:
	bra.w	rt_input_item                   ; $1494(a5): INPUT: reads the next comma-separated item (d0 =
                                                ;   prompt-shown flag); out d0/d1 = the item text

jt_1498:
	bra.w	rt_input_end                    ; $1498(a5): end of an INPUT: clears the LINE INPUT flag, the input line
                                                ;   position and the input channel

jt_149c:
	bra.w	rt_input_using                  ; $149c(a5): INPUT USING: edits the string variable a2 with mask d0/d1,
                                                ;   max length d2, cursor/start d3/d4; out d0 = exit code, d4 = cursor

jt_14a0:
	bra.w	rt_line_input                   ; $14a0(a5): LINE INPUT: sets the flag so the next INPUT reads the whole
                                                ;   line

jt_14a4:
	bra.w	rt_input_single                 ; $14a4(a5): INPUT of a single: reads a number (rt_input_double) and
                                                ;   converts it to single d0/d1

jt_14a8:
	bra.w	rt_close                        ; $14a8(a5): CLOSE channel d0 (0: all channels 1-16)

jt_14ac:
	bra.w	rt_chain                        ; $14ac(a5): CHAIN file d0/d1 (d2 = line, 0 = start): keeps COMMON
                                                ;   variables, CLEARs, loads and relocates the new program and starts it

jt_14b0:
	bra.w	rt_goto_line                    ; $14b0(a5): line number d0 to code address a0 (binary search of the
                                                ;   line table), for GOTO/GOSUB/RESTORE to a computed line; not found ->
                                                ;   ERROR 8

jt_14b4:
	bra.w	rt_find_label                   ; $14b4(a5): the label named by the string d0/d1 (first 8 chars) to code
                                                ;   address a0, for RESTORE/GOTO/GOSUB to it; not found -> ERROR 8

jt_14b8:
	bra.w	rt_key                          ; $14b8(a5): KEY n,s$: sets function key d2 to the string d0/d1 (at most
                                                ;   32 characters)

jt_14bc:
	bra.w	rt_deg_rad                      ; $14bc(a5): DEG (d0 = 1) or RAD (d0 = 0): sets the angle mode flag

jt_14c0:
	bra.w	rt_string_compare               ; $14c0(a5): compares the string d2/d3 (left) with d0/d1 (right): flags
                                                ;   as for cmp of right - left

jt_14c4:
	bra.w	rt_single_pow                   ; $14c4(a5): single power d0/d1 = d0/d1 (base) ^ d2/d3 (exponent) (keeps
                                                ;   d4-d7/a2); negative base needs an integer exponent, else ERROR 5

jt_14c8:
	bra.w	rt_double_pow                   ; $14c8(a5): double power d0/d1/d4 = d0/d1/d4 (base) ^ d2/d3/d5
                                                ;   (exponent) (keeps d6-d7/a2-a3)

jt_14cc:
	bra.w	rt_on_error_goto                ; $14cc(a5): ON ERROR GOTO: stores the handler address a0 (0 = off)

jt_14d0:
	bra.w	rt_print_at                     ; $14d0(a5): @(row d0, column d1) in a PRINT: out d0/d1 = temporary
                                                ;   string ESC 'Y' row+32 column+32

jt_14d4:
	bra.w	rt_det                          ; $14d4(a5): DET of the square matrix a0 (d0/d1 = bounds, d4 = type:
                                                ;   single/double, else ERROR 5): returns the determinant

jt_14d8:
	bra.w	rt_upper                        ; $14d8(a5): UPPER$: converts the string d0/d1 to upper case in place
                                                ;   (incl. Atari characters >= $80)

jt_14dc:
	bra.w	rt_lower                        ; $14dc(a5): LOWER$: converts the string d0/d1 to lower case in place

jt_14e0:
	bra.w	rt_mirror                       ; $14e0(a5): MIRROR$: new temporary = the string d0/d1 reversed

jt_14e4:
	bra.w	rt_bitblt_convert               ; $14e4(a5): BITBLT conversion: copies a one-plane image a0 (header 2,
                                                ;   width, height, data) into screen-format planes at a1 using colour
                                                ;   bits d0; bad header -> ERROR 5

jt_14e8:
	bra.w	rt_bitblt_screen_to_screen      ; $14e8(a5): BITBLT with both MFDBs the same (screen -> screen in 3.57;
                                                ;   the 3.05 header says memory -> memory), via bitblt_common; d0 =
                                                ;   mode, d2-d5 = rectangles

jt_14ec:
	bra.w	rt_csrlin                       ; $14ec(a5): CSRLIN: d0 = the cursor row

jt_14f0:
	bra.w	rt_pos                          ; $14f0(a5): POS(0): d0 = the cursor column

jt_14f4:
	bra.w	rt_err                          ; $14f4(a5): ERR: d0 = number of the last error

jt_14f8:
	bra.w	rt_erl                          ; $14f8(a5): ERL: d0 = line number of the last error

jt_14fc:
	bra.w	rt_err_str                      ; $14fc(a5): ERR$: d0/d1 = message of the last error

jt_1500:
	bra.w	rt_memory                       ; $1500(a5): MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out
                                                ;   d0 = address; n negative: d0 = largest free block; no memory ->
                                                ;   ERROR 7

jt_1504:
	bra.w	rt_memory_string                ; $1504(a5): MEMORY of a string: Mallocs a NUL-terminated copy of the
                                                ;   string d0/d1; out d0 = address

jt_1508:
	bra.w	rt_mousex                       ; $1508(a5): MOUSEX: d0 = mouse x (Line-A)

jt_150c:
	bra.w	rt_mousey                       ; $150c(a5): MOUSEY: d0 = mouse y (Line-A)

jt_1510:
	bra.w	rt_mousebut                     ; $1510(a5): MOUSEBUT: d0 = mouse button state (Line-A)

jt_1514:
	bra.w	rt_time                         ; $1514(a5): TIME$: d0/d1 = 'hh:mm:ss' (Tgettime)

jt_1518:
	bra.w	rt_date                         ; $1518(a5): DATE$: d0/d1 = the date (Tgetdate) as MM/DD/YY, DD.MM.YY or
                                                ;   DD/MM/YY depending on the country mode

jt_151c:
	bra.w	rt_eof                          ; $151c(a5): EOF(channel d0): d0 = -1 at the end of file, else 0; not
                                                ;   open -> ERROR 56

jt_1520:
	bra.w	rt_lof                          ; $1520(a5): LOF(channel d0): length of the file (records for random
                                                ;   files)

jt_1524:
	bra.w	rt_loc                          ; $1524(a5): LOC(channel d0): current file position (record number for
                                                ;   random files)

jt_1528:
	bra.w	rt_hex                          ; $1528(a5): HEX$ of the long d0: out d0/d1 = temporary string

jt_152c:
	bra.w	rt_oct                          ; $152c(a5): OCT$ of the long d0: out d0/d1 = temporary string

jt_1530:
	bra.w	rt_bin                          ; $1530(a5): BIN$ of the long d0: out d0/d1 = temporary string

jt_1534:
	bra.w	rt_fre                          ; $1534(a5): FRE: argument empty or a number: garbage collect, d0 = free
                                                ;   string space; FRE("x:"): d0 = free bytes on drive x (Dfree)

jt_1538:
	bra.w	rt_lpos                         ; $1538(a5): LPOS: d0 = the printer column

jt_153c:
	bra.w	rt_usr                          ; $153c(a5): USR: calls the DEF USR machine code routine with a0 =
                                                ;   parameter; none set -> ERROR 15

jt_1540:
	bra.w	rt_input_chars                  ; $1540(a5): INPUT$(n[,channel]): reads d0 characters from the input
                                                ;   channel (chosen with rt_input_channel); out d0/d1 = temporary string

jt_1544:
	bra.w	rt_inkey                        ; $1544(a5): INKEY$: d0/d1 = the key pressed (4 bytes: scan code word,
                                                ;   ASCII) or empty; runs pending events

jt_1548:
	bra.w	rt_chr                          ; $1548(a5): CHR$(d0): out d0/d1 = one-character temporary string

jt_154c:
	bra.w	rt_val                          ; $154c(a5): VAL of the string d0/d1: out d0/d1/d4 = double

jt_1550:
	bra.w	rt_string_fill                  ; $1550(a5): STRING$(count d1, character d0): out d0/d1 = temporary
                                                ;   string

jt_1554:
	bra.w	rt_instr                        ; $1554(a5): INSTR: finds d0/d1 in the string d2/d3 from position d4 (1
                                                ;   when left out); out d0 = position or 0

jt_1558:
	bra.w	rt_point                        ; $1558(a5): POINT(x d0, y d1): d0 = colour index of the pixel

jt_155c:
	bra.w	rt_space                        ; $155c(a5): SPACE$(d0) (also SPC): out d0/d1 = d0 spaces

jt_1560:
	bra.w	rt_tab                          ; $1560(a5): TAB(n) in a PRINT: moves to / outputs spaces up to column
                                                ;   d0 of the current output

jt_1564:
	bra.w	rt_run_file                     ; $1564(a5): RUN file name d0/d1: checks the file, CLEARs, frees memory
                                                ;   and ends with the flag set so the init Pexecs the new program

jt_1568:
	bra.w	rt_exp_double                   ; $1568(a5): EXP of a double d0/d1/d4

jt_156c:
	bra.w	rt_exp_single                   ; $156c(a5): EXP of a single d0/d1

jt_1570:
	bra.w	rt_ln_double                    ; $1570(a5): LN of a double d0/d1/d4; x <= 0 -> ERROR 5

jt_1574:
	bra.w	rt_ln_single                    ; $1574(a5): LN of a single d0/d1

jt_1578:
	bra.w	rt_log_double                   ; $1578(a5): LOG(base, x) of doubles

jt_157c:
	bra.w	rt_log_single                   ; $157c(a5): LOG(base, x) of singles

jt_1580:
	bra.w	rt_sqr_double                   ; $1580(a5): SQR of a double d0/d1/d4; negative -> ERROR 5

jt_1584:
	bra.w	rt_sqr_single                   ; $1584(a5): SQR of a single d0/d1

jt_1588:
	bra.w	rt_mat_scalar_add               ; $1588(a5): MAT a = a + x: adds the number d2/d3/d5 to every element of
                                                ;   the matrix a0 (rt_mat_scalar_mul with the MAT flag set) (illegal
                                                ;   stub in 3.05)

jt_158c:
	bra.w	rt_mat_copy                     ; $158c(a5): MAT copy: copies the array data a0..a1 to d0..a2 (the
                                                ;   smaller size, plus d4) (illegal stub in 3.05)

jt_1590:
	bra.w	rt_fact_double                  ; $1590(a5): FACT (n!) as a double: d0/d1/d4 = n!; negative or fraction
                                                ;   -> ERROR 5

jt_1594:
	bra.w	rt_fact_single                  ; $1594(a5): FACT (n!) as a single: d0/d1 = n!

jt_1598:
	bra.w	rt_fix_double                   ; $1598(a5): FIX of a double d0/d1/d4 (truncated toward 0)

jt_159c:
	bra.w	rt_fix_single                   ; $159c(a5): FIX of a single d0/d1 (truncated toward 0)

jt_15a0:
	bra.w	rt_frac_double                  ; $15a0(a5): FRAC of a double: x - FIX(x)

jt_15a4:
	bra.w	rt_frac_single                  ; $15a4(a5): FRAC of a single: x - FIX(x)

jt_15a8:
	bra.w	rt_mkd                          ; $15a8(a5): MKD$: the double d0/d1/d4 as a 10-byte temporary string

jt_15ac:
	bra.w	rt_cvd                          ; $15ac(a5): CVD: double d0/d1/d4 from the first 10 bytes of the string
                                                ;   d0/d1; too short -> ERROR 5

jt_15b0:
	bra.w	rt_mks                          ; $15b0(a5): MKS$: the single d0/d1 as a 6-byte temporary string

jt_15b4:
	bra.w	rt_cvs                          ; $15b4(a5): CVS: single d0/d1 from the first 6 bytes of the string
                                                ;   d0/d1; too short -> ERROR 5

jt_15b8:
	bra.w	rt_mkil                         ; $15b8(a5): MKIL$: the long d0 as a 4-byte temporary string

jt_15bc:
	bra.w	rt_cvil                         ; $15bc(a5): CVIL: long d0 from the first 4 bytes of the string d0/d1;
                                                ;   too short -> ERROR 5

jt_15c0:
	bra.w	rt_mki                          ; $15c0(a5): MKI$: the word d0 as a 2-byte temporary string

jt_15c4:
	bra.w	rt_cvi                          ; $15c4(a5): CVI: word d0 (sign-extended) from the first 2 bytes of the
                                                ;   string d0/d1; too short -> ERROR 5

jt_15c8:
	bra.w	rt_rnd                          ; $15c8(a5): RND(d0): random number for the long argument (converted to
                                                ;   a single); out d0/d1

jt_15cc:
	bra.w	rt_case_string                  ; $15cc(a5): CASE of a string d0/d1: d0 = its first (up to 4) characters
                                                ;   as a long, for comparing (illegal stub in 3.05)

jt_15d0:
	bra.w	rt_next_double                  ; $15d0(a5): NEXT of a double FOR without STEP: adds 1 to the double
                                                ;   variable at a2 and compares it with the limit on the stack (4(sp));
                                                ;   out flags (d0 = 1/-1 for different signs)

jt_15d4:
	bra.w	rt_next_single                  ; $15d4(a5): NEXT of a single FOR without STEP: adds 1 to the single
                                                ;   variable at a2 and compares it with the limit on the stack; out
                                                ;   flags

jt_15d8:
	bra.w	rt_mat_add                      ; $15d8(a5): MAT a = b + c element by element (a0 = a, a1/a2 = b/c,
                                                ;   bounds d0-d5, type d6); dimension mismatch -> ERROR 5 (illegal stub
                                                ;   in 3.05)

jt_15dc:
	bra.w	rt_mat_sub                      ; $15dc(a5): MAT a = b - c element by element (as rt_mat_add with the
                                                ;   MAT flag set) (illegal stub in 3.05)

jt_15e0:
	bra.w	rt_sin_double                   ; $15e0(a5): SIN of a double d0/d1/d4 (argument in degrees unless RAD)

jt_15e4:
	bra.w	rt_sin_single                   ; $15e4(a5): SIN of a single d0/d1 (argument in degrees unless RAD)

jt_15e8:
	bra.w	rt_cos_double                   ; $15e8(a5): COS of a double (argument in degrees unless RAD)

jt_15ec:
	bra.w	rt_cos_single                   ; $15ec(a5): COS of a single (argument in degrees unless RAD)

jt_15f0:
	bra.w	rt_tan_double                   ; $15f0(a5): TAN of a double (argument in degrees unless RAD)

jt_15f4:
	bra.w	rt_tan_single                   ; $15f4(a5): TAN of a single (argument in degrees unless RAD)

jt_15f8:
	bra.w	rt_cot_double                   ; $15f8(a5): COT of a double (argument in degrees unless RAD)

jt_15fc:
	bra.w	rt_cot_single                   ; $15fc(a5): COT of a single (argument in degrees unless RAD)

jt_1600:
	bra.w	rt_arcsin_double                ; $1600(a5): ARCSIN of a double (result in degrees unless RAD)

jt_1604:
	bra.w	rt_arcsin_single                ; $1604(a5): ARCSIN of a single (result in degrees unless RAD)

jt_1608:
	bra.w	rt_arccos_double                ; $1608(a5): ARCCOS of a double (result in degrees unless RAD)

jt_160c:
	bra.w	rt_arccos_single                ; $160c(a5): ARCCOS of a single (result in degrees unless RAD)

jt_1610:
	bra.w	rt_atn_double                   ; $1610(a5): ATN of a double (result in degrees unless RAD)

jt_1614:
	bra.w	rt_atn_single                   ; $1614(a5): ATN of a single (result in degrees unless RAD)

jt_1618:
	bra.w	rt_arccot_double                ; $1618(a5): ARCCOT of a double (result in degrees unless RAD)

jt_161c:
	bra.w	rt_arccot_single                ; $161c(a5): ARCCOT of a single (result in degrees unless RAD)

jt_1620:
	bra.w	rt_sinh_double                  ; $1620(a5): SINH of a double d0/d1/d4

jt_1624:
	bra.w	rt_sinh_single                  ; $1624(a5): SINH of a single d0/d1

jt_1628:
	bra.w	rt_cosh_double                  ; $1628(a5): COSH of a double

jt_162c:
	bra.w	rt_cosh_single                  ; $162c(a5): COSH of a single

jt_1630:
	bra.w	rt_tanh_double                  ; $1630(a5): TANH of a double

jt_1634:
	bra.w	rt_tanh_single                  ; $1634(a5): TANH of a single

jt_1638:
	bra.w	rt_coth_double                  ; $1638(a5): COTH of a double

jt_163c:
	bra.w	rt_coth_single                  ; $163c(a5): COTH of a single

jt_1640:
	bra.w	rt_sech_double                  ; $1640(a5): SECH of a double

jt_1644:
	bra.w	rt_sech_single                  ; $1644(a5): SECH of a single

jt_1648:
	bra.w	rt_cosech_double                ; $1648(a5): COSECH of a double

jt_164c:
	bra.w	rt_cosech_single                ; $164c(a5): COSECH of a single

jt_1650:
	bra.w	rt_arsinh_double                ; $1650(a5): ARSINH of a double

jt_1654:
	bra.w	rt_arsinh_single                ; $1654(a5): ARSINH of a single

jt_1658:
	bra.w	rt_artanh_double                ; $1658(a5): ARTANH of a double

jt_165c:
	bra.w	rt_artanh_single                ; $165c(a5): ARTANH of a single

jt_1660:
	bra.w	rt_arcoth_double                ; $1660(a5): ARCOTH of a double = ARTANH(1/x) (the argument is converted
                                                ;   from degrees unless RAD, a quirk of the library)

jt_1664:
	bra.w	rt_arcoth_single                ; $1664(a5): ARCOTH of a single = ARTANH(1/x) (argument converted from
                                                ;   degrees unless RAD)

jt_1668:
	bra.w	rt_sec_double                   ; $1668(a5): SEC of a double = 1/COS (argument in degrees unless RAD)

jt_166c:
	bra.w	rt_sec_single                   ; $166c(a5): SEC of a single = 1/COS (argument in degrees unless RAD)

jt_1670:
	bra.w	rt_cosec_double                 ; $1670(a5): COSEC of a double = 1/SIN (argument in degrees unless RAD)

jt_1674:
	bra.w	rt_cosec_single                 ; $1674(a5): COSEC of a single = 1/SIN (argument in degrees unless RAD)

jt_1678:
	bra.w	rt_mode_lprint                  ; $1678(a5): MODE for the printer: looks up the country name d0/d1 and
                                                ;   stores its index in the printer translation word (national
                                                ;   characters sent as ESC R n + ASCII)

jt_167c:
	bra.w	rt_mat_div                      ; $167c(a5): MAT a = b * INV(c) on square matrices: copies c to a
                                                ;   temporary, inverts it (rt_mat_inv) and multiplies (rt_mat_mul);
                                                ;   mismatch -> ERROR 5 (illegal stub in 3.05)

jt_1680:
	bra.w	rt_clear_mem                    ; $1680(a5): CLEAR mem, stack: d0 >= 0 sets the memory left to the
                                                ;   system, d1 >= 0 the stack size (-1: left out); CLEARs and
                                                ;   re-allocates stack and string area

jt_1684:
	bra.w	rt_read                         ; $1684(a5): READ: jumps to the DATA pointer (the DATA code stores the
                                                ;   next value and advances the pointer)

jt_1688:
	bra.w	rt_mouseon                      ; $1688(a5): MOUSEON: decrements the Line-A hide count, shows the mouse
                                                ;   when it reaches 0

jt_168c:
	bra.w	rt_mouseoff                     ; $168c(a5): MOUSEOFF: hides the mouse (or increments the hide count)

jt_1690:
	bra.w	rt_gemdos                       ; $1690(a5): GEMDOS call (trap #1) with the parameters on the caller's
                                                ;   stack; events disabled meanwhile; out d0 with flags set

jt_1694:
	bra.w	rt_bios                         ; $1694(a5): BIOS call (trap #13) with the parameters on the caller's
                                                ;   stack; out d0 with flags set

jt_1698:
	bra.w	rt_xbios                        ; $1698(a5): XBIOS call (trap #14) with the parameters on the caller's
                                                ;   stack; out d0 with flags set

jt_169c:
	bra.w	rt_fileselect                   ; $169c(a5): FILESELECT: fsel_input with path (string variable a0) and
                                                ;   name (a1); writes the results back; out d0 = exit button (0 =
                                                ;   Cancel)

jt_16a0:
	bra.w	rt_open                         ; $16a0(a5): OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0,
                                                ;   name d2/d3, record length d4 (128 if left out); unknown mode ->
                                                ;   ERROR 54

jt_16a4:
	bra.w	rt_field_channel                ; $16a4(a5): FIELD #channel d0: starts the FIELD items that follow
                                                ;   (offset 0)

jt_16a8:
	bra.w	rt_field_item                   ; $16a8(a5): FIELD item: d1 bytes AS the string variable a0 (becomes a
                                                ;   FIELD string into the channel's record buffer)

jt_16ac:
	bra.w	rt_field_skip                   ; $16ac(a5): FIELD item of a size alone (d1), no variable: skips d1
                                                ;   bytes of the record

jt_16b0:
	bra.w	rt_get_record                   ; $16b0(a5): GET #channel d0, record d1: reads the record into the
                                                ;   channel buffer (OPEN "F" channel: next directory entry); not open ->
                                                ;   ERROR 56, not random -> ERROR 54

jt_16b4:
	bra.w	rt_put_record                   ; $16b4(a5): PUT #channel d0, record d1: writes the channel buffer as
                                                ;   record d1 (extending the file up to it first)

jt_16b8:
	bra.w	rt_bload                        ; $16b8(a5): BLOAD name d0/d1, address d2: reads the whole file to the
                                                ;   address

jt_16bc:
	bra.w	rt_bsave                        ; $16bc(a5): BSAVE name d0/d1, address d2, length d3: writes the memory
                                                ;   block to the file

jt_16c0:
	bra.w	rt_screen                       ; $16c0(a5): SCREEN a,b,c (d1 = screen number, d0 = address, d2 = mode;
                                                ;   0 for those left out): sets up/selects the logical or physical
                                                ;   screen

jt_16c4:
	bra.w	rt_sort_asc                     ; $16c4(a5): SORT a(n): sorts the one-dimensional array a0 (element type
                                                ;   d0), d4 elements, ascending

jt_16c8:
	bra.w	rt_sort_desc                    ; $16c8(a5): SORT DESC a(n): sorts the array a0 (type d0), d4 elements,
                                                ;   descending

jt_16cc:
	bra.w	rt_sort_asc_to                  ; $16cc(a5): SORT a(n) TO b(0): sorts a0 ascending, moving the index
                                                ;   array a1 (type d1) along

jt_16d0:
	bra.w	rt_sort_desc_to                 ; $16d0(a5): SORT DESC a(n) TO b(0): sorts a0 descending, moving the
                                                ;   index array a1 along

jt_16d4:
	bra.w	rt_kill                         ; $16d4(a5): KILL name d0/d1: Fdelete; errors -> TOS error

jt_16d8:
	bra.w	rt_copy                         ; $16d8(a5): COPY source TO destination (wildcards allowed): copies the
                                                ;   matching files through the free string space (Fsfirst/Fsnext,
                                                ;   Fread/Fwrite)

jt_16dc:
	bra.w	rt_lset                         ; $16dc(a5): LSET var$ = s$: copies the string d0/d1 left-justified into
                                                ;   the (FIELD) string variable a2, padding with spaces

jt_16e0:
	bra.w	rt_rset                         ; $16e0(a5): RSET var$ = s$: copies the string d0/d1 right-justified
                                                ;   into the (FIELD) string variable a2, padding on the left with spaces

jt_16e4:
	bra.w	rt_line_color                   ; $16e4(a5): LINE COLOR = d0 (vsl_color, VDI 17)

jt_16e8:
	bra.w	rt_line_style                   ; $16e8(a5): LINE STYLE = d0 (vsl_type, VDI 15)

jt_16ec:
	bra.w	rt_sprite_pos                   ; $16ec(a5): SPRITE n,x,y: sets the screen position of sprite d5 from x
                                                ;   d0 / y d1 (clipped; -1 = unchanged)

jt_16f0:
	bra.w	rt_sprite_data                  ; $16f0(a5): SPRITE n,,,a: stores the long d0 (sprite data address) at
                                                ;   +6 of sprite d5's record

jt_16f4:
	bra.w	rt_sprite_colors                ; $16f4(a5): SPRITE n,,,,b,c: stores d0 and d1 (colour/mode words) at
                                                ;   +$a/+$c of sprite d5's record

jt_16f8:
	bra.w	rt_restore                      ; $16f8(a5): RESTORE (also used by ON ... and CLEAR with a0 = 0): sets
                                                ;   the READ pointer to the first DATA block at or after code address a0

jt_16fc:
	bra.w	rt_files                        ; $16fc(a5): FILES mask d0/d1 ('*.*' if empty): lists the matching
                                                ;   directory entries (name, folder mark, size) on the current output

jt_1700:
	bra.w	rt_on_help_gosub                ; $1700(a5): ON HELP GOSUB: stores the handler address a0

jt_1704:
	bra.w	rt_on_key_gosub                 ; $1704(a5): ON KEY GOSUB: stores the handler address a0

jt_1708:
	bra.w	rt_on_mousebut_gosub            ; $1708(a5): ON MOUSEBUT GOSUB: stores the handler address a0

jt_170c:
	bra.w	rt_on_timer_gosub               ; $170c(a5): ON TIMER t GOSUB: d0/d1 = seconds (single) -> interval in
                                                ;   200 Hz ticks and next due time, handler address a0

jt_1710:
	bra.w	rt_mat_identity                 ; $1710(a5): MAT a = unit matrix: clears the square matrix a0 (bounds
                                                ;   d0/d1, type d4) and sets the diagonal to 1; not square -> ERROR 5

jt_1714:
	bra.w	rt_mat_scalar_mul               ; $1714(a5): MAT a = a * x: multiplies every element of the matrix a0
                                                ;   (bounds d0/d1, type d4 single/double) by the number d2/d3/d5 (adds
                                                ;   it when the MAT flag is set)

jt_1718:
	bra.w	rt_mat_mul                      ; $1718(a5): MAT a = b * c (matrix product, a1/a2 -> a0, bounds d0-d5,
                                                ;   type d6); mismatched dimensions -> ERROR 5

jt_171c:
	bra.w	rt_mat_clear                    ; $171c(a5): MAT CLEAR: clears the elements a0..a1 of an array of type
                                                ;   d4 (numbers to 0, strings to empty)

jt_1720:
	bra.w	rt_mat_inv                      ; $1720(a5): MAT a = INV(b): sets a to the unit matrix and solves by
                                                ;   Gauss elimination; not square/mismatch -> ERROR 5, singular -> ERROR
                                                ;   47

jt_1724:
	bra.w	rt_resume                       ; $1724(a5): RESUME (d0 = -2), RESUME NEXT (d0 = -1) or RESUME label
                                                ;   (address d0): continues after an error with the stack saved at the
                                                ;   error; no error -> ERROR 20

jt_1728:
	bra.w	rt_mode_date                    ; $1728(a5): MODE "x" for DATE$: sets the country (date format) from the
                                                ;   string d0/d1

jt_172c:
	bra.w	rt_mode_write                   ; $172c(a5): MODE = d0: the VDI writing mode (vswr_mode, VDI 32)

jt_1730:
	bra.w	rt_locate                       ; $1730(a5): LOCATE row d0, column d1: positions the text cursor (ESC Y)

jt_1734:
	bra.w	rt_ipl                          ; $1734(a5): IPL d0: sets the interrupt mask (0-7); negative also
                                                ;   disables break (CTRL-C)

jt_1738:
	bra.w	rt_vdi_call                     ; $1738(a5): VDI call: control/intin/ptsin/intout/ptsout arrays from the
                                                ;   program's variables (offsets d1-d5 from a6, counts in the high
                                                ;   words); scales coordinates when user coordinates are on

jt_173c:
	bra.w	rt_aes_call                     ; $173c(a5): AES call: control/global/intin/intout/addrin/addrout arrays
                                                ;   from the program's variables; trap #2 with d0 = 200

jt_1740:
	bra.w	rt_time_set                     ; $1740(a5): TIME$ = "hh:mm:ss" (d0/d1): sets the time (Tsettime);
                                                ;   shorter than 8 -> ERROR 5

jt_1744:
	bra.w	rt_date_set                     ; $1744(a5): DATE$ = date (d0/d1, country format): sets the date
                                                ;   (Tsetdate); shorter than 8 -> ERROR 5

jt_1748:
	bra.w	rt_mid_assign                   ; $1748(a5): MID$(var$, start d2, length d3 (-1 left out)) = s$ (d0/d1):
                                                ;   overwrites part of the string variable a2 in place

jt_174c:
	bra.w	rt_draw                         ; $174c(a5): DRAW x,y: plots one point (v_pline) and remembers it as the
                                                ;   last DRAW position

jt_1750:
	bra.w	rt_draw_to                      ; $1750(a5): DRAW ... TO x,y: line from the last DRAW position to x,y
                                                ;   (v_pline), which becomes the new position

jt_1754:
	bra.w	rt_box                          ; $1754(a5): BOX x1 d2, y1 d3, x2 d4, y2 d5: rectangle outline (v_pline,
                                                ;   5 points)

jt_1758:
	bra.w	rt_pbox                         ; $1758(a5): PBOX x1,y1,x2,y2 (d2-d5): filled rectangle (v_bar)

jt_175c:
	bra.w	rt_rbox                         ; $175c(a5): RBOX x1,y1,x2,y2 (d2-d5): rounded rectangle (v_rbox)

jt_1760:
	bra.w	rt_prbox                        ; $1760(a5): PRBOX x1,y1,x2,y2 (d2-d5): filled rounded rectangle
                                                ;   (v_rfbox)

jt_1764:
	bra.w	rt_clip_set                     ; $1764(a5): CLIP x,y,w,h (d2-d5): sets the clipping rectangle (vs_clip
                                                ;   on) and remembers it

jt_1768:
	bra.w	rt_circle                       ; $1768(a5): CIRCLE x,y,r: full circle (start 0, end 3600) via
                                                ;   rt_circle_arc

jt_176c:
	bra.w	rt_circle_arc                   ; $176c(a5): CIRCLE x d1, y d2, r d3, start d4, end d5 (1/10 degree):
                                                ;   v_arc

jt_1770:
	bra.w	rt_pcircle                      ; $1770(a5): PCIRCLE x d1, y d2, r d3: filled circle (v_circle)

jt_1774:
	bra.w	rt_pcircle_pie                  ; $1774(a5): PCIRCLE x,y,r,start,end: pie slice (v_pieslice)

jt_1778:
	bra.w	rt_ellipse                      ; $1778(a5): ELLIPSE x,y,rx,ry: full ellipse via rt_ellipse_arc

jt_177c:
	bra.w	rt_ellipse_arc                  ; $177c(a5): ELLIPSE x d1, y d2, rx d3, ry d0, start d4, end d5:
                                                ;   elliptical arc (v_ellarc)

jt_1780:
	bra.w	rt_pellipse                     ; $1780(a5): PELLIPSE x,y,rx,ry: filled ellipse (v_ellipse)

jt_1784:
	bra.w	rt_pellipse_pie                 ; $1784(a5): PELLIPSE x,y,rx,ry,start,end: elliptical pie (v_ellpie)

jt_1788:
	bra.w	rt_text_color                   ; $1788(a5): TEXT COLOR = d0 (vst_color, VDI 22)

jt_178c:
	bra.w	rt_text_height                  ; $178c(a5): TEXT HEIGHT = d0: vst_point (VDI 107); negative: height in
                                                ;   pixels (vst_height, VDI 12)

jt_1790:
	bra.w	rt_text_style                   ; $1790(a5): TEXT STYLE = d0 (vst_effects, VDI 106)

jt_1794:
	bra.w	rt_text                         ; $1794(a5): TEXT x d2, y d3, s$ d0/d1: graphic text (v_gtext)

jt_1798:
	bra.w	rt_text_justified               ; $1798(a5): TEXT x,y,s$,w,a,b: justified graphic text (v_justified);
                                                ;   d2/d3 = position, d5 = width, d4 = spacing flags

jt_179c:
	bra.w	rt_fill_color                   ; $179c(a5): FILL COLOR = d0 (vsf_color, VDI 25)

jt_17a0:
	bra.w	rt_fill_style                   ; $17a0(a5): FILL STYLE = d1,d0: vsf_interior (VDI 23) d1, then
                                                ;   vsf_style (VDI 24) d0

jt_17a4:
	bra.w	rt_fill                         ; $17a4(a5): FILL x d2, y d3, colour d0: seed fill (v_contourfill)

jt_17a8:
	bra.w	rt_fre_block                    ; $17a8(a5): FRE(address d0) as a statement: unlinks a MEMORY block from
                                                ;   the block list and Mfrees it

jt_17ac:
	bra.w	rt_common                       ; $17ac(a5): COMMON variable (a2, type d2): takes the value kept by
                                                ;   CHAIN for it (first run: notes the variable for CHAIN); out of order
                                                ;   -> ERROR 5

jt_17b0:
	bra.w	rt_backup                       ; $17b0(a5): BACKUP name d0/d1: makes .BAK copies of the matching files
                                                ;   (via the COPY code)

jt_17b4:
	bra.w	rt_name_as                      ; $17b4(a5): NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names ->
                                                ;   ERROR 5, failure -> TOS error

jt_17b8:
	bra.w	rt_clip_off                     ; $17b8(a5): CLIP without arguments: switches clipping off (vs_clip 0)

jt_17bc:
	bra.w	rt_chdir                        ; $17bc(a5): CHDIR path d0/d1: Dsetdrv for a leading drive letter, then
                                                ;   Dsetpath

jt_17c0:
	bra.w	rt_mkdir                        ; $17c0(a5): MKDIR path d0/d1: Dcreate; failure -> TOS error

jt_17c4:
	bra.w	rt_rmdir                        ; $17c4(a5): RMDIR path d0/d1: Ddelete; failure -> TOS error

jt_17c8:
	bra.w	rt_form_alert                   ; $17c8(a5): FORM_ALERT(button d2, text d0/d1): form_alert (AES 52); out
                                                ;   d0 = the button chosen

jt_17cc:
	bra.w	rt_hcopy_text                   ; $17cc(a5): HCOPY (text form): prints the text screen buffer to the
                                                ;   printer in 3.05; does nothing (rts) in 3.57

jt_17d0:
	bra.w	rt_hcopy                        ; $17d0(a5): HCOPY: hard copy of the screen (XBIOS Scrdmp, 20)

jt_17d4:
	bra.w	rt_wvbl                         ; $17d4(a5): WVBL: waits for the next vertical blank (calls the VBL
                                                ;   handler itself when IPL >= 4)

jt_17d8:
	bra.w	rt_cls                          ; $17d8(a5): CLS: clears the screen (ESC E)

jt_17dc:
	bra.w	rt_wait                         ; $17dc(a5): WAIT seconds (single d0/d1): waits seconds*200 ticks of
                                                ;   _hz_200, calling rt_between_statements meanwhile

jt_17e0:
	bra.w	rt_tune                         ; $17e0(a5): TUNE channel d1, period d0: PSG tone period and mixer (0 =
                                                ;   off)

jt_17e4:
	bra.w	rt_volume                       ; $17e4(a5): VOLUME channel d1, volume d0: PSG amplitude register and
                                                ;   tone mixer bit

jt_17e8:
	bra.w	rt_volume_envelope              ; $17e8(a5): VOLUME channel d1, envelope shape d0, duration d2: envelope
                                                ;   mode, period and shape

jt_17ec:
	bra.w	rt_noise                        ; $17ec(a5): NOISE period d0, channel mask d1: PSG noise period and
                                                ;   mixer noise bits

jt_17f0:
	bra.w	rt_mid                          ; $17f0(a5): MID$(string variable a2, start d0, length d1) (LEFT$ from
                                                ;   1, RIGHT$): out d0/d1 = new temporary string

jt_17f4:
	bra.w	rt_text_rotation                ; $17f4(a5): TEXT ROTATION = d0 (vst_rotation, VDI 13)

jt_17f8:
	bra.w	rt_fill_pattern                 ; $17f8(a5): FILL PATTERN = a%(0): d1 = address of the pattern words, d0
                                                ;   = planes; vsf_udpat (VDI 112)

jt_17fc:
	bra.w	rt_line_pattern                 ; $17fc(a5): LINE PATTERN = d0 (vsl_udsty, VDI 113)

jt_1800:
	bra.w	rt_line_width                   ; $1800(a5): LINE WIDTH = d0 (vsl_width, VDI 16); scaled when NDC is on

jt_1804:
	bra.w	rt_ndc_window                   ; $1804(a5): NDC x1,y1,x2,y2 (d2-d5): sets the normalised-coordinate
                                                ;   window and switches NDC mode on

jt_1808:
	bra.w	rt_exec                         ; $1808(a5): EXEC program, command line: shuts the runtime down,
                                                ;   Pexec(0) of the program, then reinitialises and returns

jt_180c:
	bra.w	rt_seek                         ; $180c(a5): SEEK channel d0, position d1, mode d2 (0 when left out):
                                                ;   Fseek; not open -> ERROR 56, not random -> ERROR 54

jt_1810:
	bra.w	rt_get_block                    ; $1810(a5): GET channel d0, address, count (d1/d2): Fread into memory;
                                                ;   short read -> ERROR 62

jt_1814:
	bra.w	rt_put_block                    ; $1814(a5): PUT channel d0, address/string d2, length d1: Fwrite from
                                                ;   memory; fewer bytes written -> ERROR 61 (disk full)

jt_1818:
	bra.w	rt_polygon                      ; $1818(a5): POLYGON: d0 points of the coordinate array whose address is
                                                ;   at (a0); v_pline (NDC-transformed when on)

jt_181c:
	bra.w	rt_ppolygon                     ; $181c(a5): PPOLYGON: d0 points of the coordinate array at (a0); filled
                                                ;   polygon (v_fillarea)

jt_1820:
	bra.w	rt_outline                      ; $1820(a5): OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104)

jt_1824:
	bra.w	rt_unused_1824                  ; $1824(a5): unused jump-table entry (illegal)

jt_1828:
	bra.w	rt_inline                       ; $1828(a5): INLINE hex$: converts the hex string d0/d1 (at most 511
                                                ;   chars, else ERROR 15) into code, appends rts and calls it with a0 =
                                                ;   parameter

jt_182c:
	bra.w	rt_ndc_off                      ; $182c(a5): NDC without arguments: switches NDC (normalised
                                                ;   coordinates) mode off

jt_1830:
	bra.w	rt_unused_1830                  ; $1830(a5): unused jump-table entry (illegal)

jt_1834:
	bra.w	rt_unused_1834                  ; $1834(a5): unused jump-table entry (illegal)

jt_1838:
	bra.w	rt_unused_1838                  ; $1838(a5): unused jump-table entry (illegal)

jt_183c:
	bra.w	rt_unused_183c                  ; $183c(a5): unused jump-table entry (illegal)

jt_1840:
	bra.w	rt_unused_1840                  ; $1840(a5): unused jump-table entry (illegal)

jt_1844:
	bra.w	rt_unused_1844                  ; $1844(a5): unused jump-table entry (illegal)

jt_1848:
	bra.w	rt_unused_1848                  ; $1848(a5): unused jump-table entry (illegal)

jt_184c:
	bra.w	rt_unused_184c                  ; $184c(a5): unused jump-table entry (illegal)

jt_1850:
	bra.w	rt_unused_1850                  ; $1850(a5): unused jump-table entry (illegal)

jt_1854:
	bra.w	rt_using_fpu                    ; $1854(a5): USING format d0/d1 as a statement, FPU library (BASLIB_4):
                                                ;   parses the format into the default USING buffer (illegal in 3.05)

jt_1858:
	bra.w	rt_print_using_fpu              ; $1858(a5): PRINT USING format d0/d1, FPU library (BASLIB_4): parses
                                                ;   the format into the PRINT USING buffer for the items that follow
                                                ;   (illegal in 3.05)

jt_185c:
	bra.w	rt_print_using_end_fpu          ; $185c(a5): end of PRINT USING's items, FPU library (BASLIB_4): points
                                                ;   the USING buffer back to the default format buffer (illegal in 3.05)

jt_1860:
	bra.w	rt_mat_clear_fpu                ; $1860(a5): MAT CLEAR, FPU library (BASLIB_4): FPU-number elements
                                                ;   a0..a1 set to 0.0 (types >= 2 via rt_mat_clear) (illegal in 3.05)

jt_1864:
	bra.w	rt_mat_identity_fpu             ; $1864(a5): MAT a = unit matrix, FPU library (BASLIB_4) (types >= 2 via
                                                ;   rt_mat_identity); not square -> ERROR 5 (illegal in 3.05)

jt_1868:
	bra.w	rt_unused_1868                  ; $1868(a5): unused jump-table entry (illegal)

jt_186c:
	bra.w	rt_unused_186c                  ; $186c(a5): unused jump-table entry (illegal)

jt_1870:
	bra.w	rt_unused_1870                  ; $1870(a5): unused jump-table entry (illegal)

jt_1874:
	bra.w	rt_unused_1874                  ; $1874(a5): unused jump-table entry (illegal)

jt_1878:
	bra.w	rt_unused_1878                  ; $1878(a5): unused jump-table entry (illegal)

jt_187c:
	bra.w	rt_unused_187c                  ; $187c(a5): unused jump-table entry (illegal)

jt_1880:
	bra.w	rt_unused_1880                  ; $1880(a5): unused jump-table entry (illegal)

jt_1884:
	bra.w	rt_unused_1884                  ; $1884(a5): unused jump-table entry (illegal)

; Error message table: length-prefixed strings indexed by error number (length 1 = no message).
error_messages:
	dc.w	$0112
	dc.b	'Unprintable error'
	dc.b	$01
	dc.b	13,'Syntax error'
	dc.b	$15
	dc.b	'RETURN without GOSUB'
	dc.b	$0c
	dc.b	'Out of DATA'
	dc.b	$16
	dc.b	'Illegal function call',9,'Overflow'
	dc.b	$0e
	dc.b	'Out of memory'
	dc.b	$14
	dc.b	'Undefined Statement'
	dc.b	$01,$01,$11
	dc.b	'Division by zero'
	dc.w	$010e
	dc.b	'Type mismatch'
	dc.b	$01,$10
	dc.b	'String too long'
	dc.w	$0101,$0101
	dc.b	$15
	dc.b	'RESUME without error'
	dc.b	$01,$10
	dc.b	'Missing Operand'
	dc.w	$0101,$0101,$0101,$0101,$0101
	dc.b	$06
	dc.b	'Break',10,'Bus error',13,'Adress error'
	dc.b	$0f
	dc.b	'Unknown opcode'
	dc.b	$11
	dc.b	'Division by zero',10,'CHK error'
	dc.b	$0c
	dc.b	'TRAPV error'
	dc.b	$14
	dc.b	'Privilege violation'
	dc.b	$06,$54,$72,$61,$63,$65,$01,$01
	dc.b	'!Out of memory or odd MALLOCation'
	dc.w	$0101
	dc.b	$13
	dc.b	'Matrix not regular'
	dc.b	$01,$01,$0f
	dc.b	'FIELD overflow'
	dc.w	$0110
	dc.b	'Bad file number'
	dc.b	$0f
	dc.b	'File not found'
	dc.b	$0e
	dc.b	'Bad file mode'
	dc.b	$12
	dc.b	'File already open'
	dc.b	$0e
	dc.b	'File not open'
	dc.b	$0e
	dc.b	'TOS error #'

; The two digits of "TOS error #nn", filled in when error 57 is printed.
tos_error_digits:
	dc.w	$3030
	dc.b	$14
	dc.b	'File already exists'
	dc.b	$13
	dc.b	'File type mismatch',9,'Bad disk',10,'Disk full'
	dc.b	$0f
	dc.b	'Input past end'
	dc.b	$12
	dc.b	'Bad record number'
	dc.b	$0e
	dc.b	'Bad file name'
	dc.b	$0f
	dc.b	'Path not found'
	dc.w	$010f
	dc.b	'Too many files'
	dc.b	$0c
	dc.b	'Write error'
	dc.b	$0b
	dc.b	'Read error'
	dc.b	$15
	dc.b	'Disk write protected',0
	dc.b	$00

;------------------------------------------------------------------------------
; Inverts the text cursor cell (8 or 16 lines, all planes) when the cursor is enabled ($b(a3)); flips the
; cursor-drawn flag $1029(a5).
;------------------------------------------------------------------------------
cursor_toggle:
	tst.b	$b(a3)
	beq.s	.l094f0
	lea	a5_base(pc),a0
	lea	$1029(a0),a0
	not.b	(a0)
	move.w	d0,-(sp)
	move.l	a6,-(sp)
	bsr.w	cursor_screen_addr
	movea.l	(sp)+,a6
	move.w	(sp)+,d0
	moveq	#7,d1
	subq.w	#1,d2
	bmi.s	.l09502
	beq.s	.l094f2
	moveq	#80,d2
.l094e4:
	not.b	(a0)
	adda.w	d2,a0
	not.b	(a0)
	adda.w	d2,a0
	dbra	d1,.l094e4
.l094f0:
	rts
.l094f2:
	not.b	(a0)
	not.b	2(a0)
	adda.w	#$a0,a0
	dbra	d1,.l094f2
	rts
.l09502:
	not.b	(a0)
	not.b	2(a0)
	not.b	4(a0)
	not.b	6(a0)
	adda.w	#$a0,a0
	dbra	d1,.l09502
	rts

;------------------------------------------------------------------------------
; Output to a channel opened on a device: "P" printer, "V" RS232 (aux), "M" MIDI, "C" console, else device 4;
; BIOS Bconout.
;------------------------------------------------------------------------------
output_to_device_channel:
	move.b	3(a3),d1
	cmpi.b	#$50,d1
	beq.s	.l0953c
	cmpi.b	#$56,d1
	beq.s	.l09540
	cmpi.b	#$43,d1
	beq.w	screen_output_char
	cmpi.b	#$4d,d1
	beq.s	.l09544
	moveq	#4,d1
	bra.s	.l0953e
.l0953c:
	moveq	#0,d1
.l0953e:
	bra.s	.l09542
.l09540:
	moveq	#1,d1
.l09542:
	bra.s	.l09546
.l09544:
	moveq	#3,d1
.l09546:
	andi.w	#$ff,d0
	move.w	d0,-(sp)
	move.l	d1,-(sp)
	bra.w	bios_bconout_dev

;------------------------------------------------------------------------------
; Outputs d0 to the channel in $2e8(a5) (printer when negative): updates the channel's column ($2d0(a5)),
; buffers into the channel's file buffer and writes it when full. Errors 56, 54.
;------------------------------------------------------------------------------
output_char_channel:
	move.w	output_channel(a5),d1
	bmi.w	.l095f2
	subq.w	#1,d1
	lea	chan_column(a5),a0
	adda.w	d1,a0
	moveq	#-1,d2
	moveq	#1,d3
	cmpi.b	#$20,d0
	bcc.s	.l0958c
	moveq	#-8,d2
	moveq	#8,d3
	cmpi.b	#$9,d0
	beq.s	.l0958c
	moveq	#0,d2
	moveq	#0,d3
	cmpi.b	#$d,d0
	beq.s	.l0958c
	moveq	#-1,d2
	cmpi.b	#$8,d0
	bne.s	.l0958c
	tst.b	(a0)
	sne	d3
.l0958c:
	and.b	d2,(a0)
	add.b	d3,(a0)
	asl.w	#4,d1
	lea	channel_table(a5),a3
	adda.w	d1,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
	beq.w	output_to_device_channel
	cmpi.b	#$4f,3(a3)
	bne.w	err_bad_file_mode
	movea.l	8(a3),a4
	moveq	#0,d1
	move.w	$e(a3),d1
	move.b	d0,0(a4,d1.w)
	addq.w	#1,d1
	cmp.w	$c(a3),d1
	bne.s	.l095d8
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	adda.w	#$c,sp
	clr.w	d1
.l095d8:
	move.w	d1,$e(a3)
	movem.l	(sp)+,d0-d7/a0-a6
	rts
.l095e2:
	subq.w	#1,(a0)
	bcc.s	bios_bconout_char
	clr.w	(a0)
	bra.s	bios_bconout_char
.l095ea:
	addq.w	#8,(a0)
	andi.w	#$fff8,(a0)
	bra.s	bios_bconout_char
.l095f2:
	andi.w	#$ff,d0
	lea	lpos(a5),a0
	cmpi.b	#$7f,d0
	beq.s	.l095e2
	addq.w	#1,(a0)
	cmpi.b	#$20,d0
	bcc.s	printer_translate_char
	subq.w	#1,(a0)
	cmpi.b	#$8,d0
	beq.s	.l095e2
	cmpi.b	#$9,d0
	beq.s	.l095ea
	cmpi.b	#$d,d0
	bne.s	bios_bconout_char
	clr.w	(a0)

;------------------------------------------------------------------------------
; BIOS Bconout of d0 to the printer (device 0); restores the saved registers and returns.
;------------------------------------------------------------------------------
bios_bconout_char:
	move.w	d0,-(sp)
	clr.l	-(sp)

;------------------------------------------------------------------------------
; BIOS Bconout with device/char already pushed; checks for break ($84(a5)).
;------------------------------------------------------------------------------
bios_bconout_dev:
	addq.w	#3,(sp)
	subq.b	#1,events_disabled(a5)
	trap	#13                             ; BIOS, BIOS Bconout
	addq.b	#1,events_disabled(a5)
	bne.s	.l09634
	bsr.w	check_events_stub
.l09634:
	addq.l	#6,sp
	movem.l	(sp)+,d0-d7/a0-a6
	rts

;------------------------------------------------------------------------------
; Printer output with charset translation ($10ea(a5)): national characters are sent as ESC R n + ASCII.
;------------------------------------------------------------------------------
printer_translate_char:
	tst.w	char_country(a5)
	beq.s	bios_bconout_char
	lea	printer_translate_table(pc),a3
	moveq	#45,d1
.l09648:
	cmp.b	(a3)+,d0
	dbeq	d1,.l09648
	bne.s	bios_bconout_char
	subq.b	#1,events_disabled(a5)
	moveq	#27,d0                          ; ESC R n: select the printer's national character set
	bsr.s	bios_bconout_printer
	moveq	#82,d0
	bsr.s	bios_bconout_printer
	move.b	$2d(a3),d0
	moveq	#15,d3
	and.b	d0,d3
	lsr.b	#4,d0
	bsr.s	bios_bconout_printer
	move.b	printer_intl_chars(pc,d3.w),d0
	addq.b	#1,events_disabled(a5)
	bra.s	bios_bconout_char

; ASCII characters used for national characters after ESC R n.
printer_intl_chars:
	dc.b	'#$@[\]^`{|}~'

;------------------------------------------------------------------------------
; BIOS Bconout(0, d0): one byte to the printer.
;------------------------------------------------------------------------------
bios_bconout_printer:
	move.w	d0,-(sp)
	clr.l	-(sp)
	addq.w	#3,(sp)
	trap	#13                             ; BIOS
	addq.l	#6,sp
	rts

; Atari characters translated for the printer, followed by the country number / ASCII code for each.
printer_translate_table:
	dc.b	'#$@[\]^`{|}~'
	dc.w	$8182,$8485,$8687,$8a8d,$8e8f,$9091,$9294,$9597
	dc.w	$999a,$9c9d,$9ea0,$a1a2,$a3a4,$a5a8,$adb2,$b3b9
	dc.w	$ddf8,$0001,$0203,$0405,$0607,$0809,$0a0b,$2a18
	dc.w	$2812,$4a14
	dc.b	$1a
	dc.b	'k#ERHC)ig$%0'
	dc.b	$84,$2b,$b2,$b8,$ba,$bb,$79,$74,$75,$73,$44,$49,$1b,$22,$13

;------------------------------------------------------------------------------
; Outputs a space (preserving d0).
; Piece $17a of the library (needs mod_179)
;------------------------------------------------------------------------------
print_space:
	move.l	d0,-(sp)

;------------------------------------------------------------------------------
; Clears the console's escape state, then outputs a space.
;------------------------------------------------------------------------------
print_space_plain:
	move.l	a0,-(sp)
	movea.l	cur_window(a5),a0
	clr.b	$f(a0)
	movea.l	(sp)+,a0

;------------------------------------------------------------------------------
; Outputs a space, restores d0.
;------------------------------------------------------------------------------
print_space_tail:
	moveq	#32,d0
	bsr.s	output_char
	move.l	(sp)+,d0
	rts

;------------------------------------------------------------------------------
; Outputs d0 as an ESC command (sets the console's escape state to ESC first).
;------------------------------------------------------------------------------
print_esc_sequence:
	move.l	a0,-(sp)
	movea.l	cur_window(a5),a0
	move.b	#$1b,$f(a0)
	movea.l	(sp)+,a0
	bra.s	output_char

;------------------------------------------------------------------------------
; Outputs ESC (preserving d0), then d0.
; Piece $17c of the library
;------------------------------------------------------------------------------
print_esc:
	move.l	d0,-(sp)
	moveq	#27,d0
	bsr.s	output_char
	move.l	(sp)+,d0

;------------------------------------------------------------------------------
; Outputs d0 to the current output; when $2ea(a5) is set, to that channel instead.
;------------------------------------------------------------------------------
output_char:
	tst.w	cmd_channel(a5)
	beq.s	output_char_current
	move.w	output_channel(a5),-(sp)
	move.w	cmd_channel(a5),output_channel(a5)
	bsr.s	output_char_current
	move.w	(sp)+,output_channel(a5)
	rts

;------------------------------------------------------------------------------
; Outputs d0 to channel $2e8(a5) (saving all registers).
;------------------------------------------------------------------------------
output_char_current:
	movem.l	d0-d7/a0-a6,-(sp)

;------------------------------------------------------------------------------
; Channel <> 0 -> output_char_channel, else the screen.
;------------------------------------------------------------------------------
output_char_dispatch:
	tst.w	output_channel(a5)
	bne.w	output_char_channel

;------------------------------------------------------------------------------
; Screen output: waits while output is paused ($33f(a5)), checking keys ($328(a5)), then console_put_char.
;------------------------------------------------------------------------------
screen_output_char:
	tst.b	in_event_handler(a5)
	beq.s	.l09744
	sf	output_paused(a5)
	bra.s	.l09752
.l09744:
	tst.b	key_event_pending(a5)
	beq.s	.l09752
	move.w	d0,-(sp)
	bsr.w	poll_keyboard_stub
	move.w	(sp)+,d0
.l09752:
	tst.b	output_paused(a5)
	bne.s	screen_output_char

;------------------------------------------------------------------------------
; The text console: outputs d0 at the cursor of the current window ($1024(a5)): control characters, escape
; sequences, dead-key accents, printable characters. Registers: a4 = text buffer pointer, d5/d6 = column/row,
; d3/d7 = right/bottom limits, d4 = flags.
;------------------------------------------------------------------------------
console_put_char:
	move.w	sr,-(sp)
	move.w	#$2400,sr
	andi.w	#$ff,d0
	lea	cursor_ptr(a5),a5
	movea.l	(a5)+,a4
	movea.l	(a5),a3
	move.w	(a3),d5
	move.w	2(a3),d6
	move.l	$c(a3),d4
	move.w	$18(a3),d3
	move.w	$1c(a3),d7
	tst.b	5(a5)
	beq.s	.l09786
	bsr.w	cursor_toggle
.l09786:
	clr.w	4(a5)
	pea	console_put_done(pc)
	tst.b	d4
	bne.w	console_esc_state

;------------------------------------------------------------------------------
; Control characters: CR, LF, ESC, ^A literal, ^B insert, ^C delete, ^D/^E window corners, BEL, BS, TAB.
;------------------------------------------------------------------------------
console_control_char:
	cmpi.b	#$20,d0
	bcc.s	.l097ee
	cmpi.b	#$d,d0
	beq.w	console_cr
	cmpi.b	#$a,d0
	beq.w	console_lf
	cmpi.b	#$1b,d0
	beq.w	console_esc
	subq.b	#1,d0
	beq.w	console_ctrl_a_literal
	subq.b	#1,d0
	beq.w	console_insert_char
	subq.b	#1,d0
	beq.w	console_delete_char
	subq.b	#1,d0
	beq.w	console_set_window_origin
	subq.b	#1,d0
	beq.w	console_set_window_end
	subq.b	#2,d0
	beq.w	bell
	subq.b	#1,d0
	beq.w	console_backspace
	subq.b	#1,d0
	beq.w	console_tab
	subq.b	#1,d0
	bmi.s	console_rts
	subq.b	#3,d0
	bmi.w	console_lf
	rts
.l097ee:
	cmpi.b	#$5e,d0
	bne.w	console_draw_char
	lea	a5_base(pc),a0
	cmpi.w	#$3,$10e8(a0)
	bne.s	console_put_literal
	bra.w	console_draw_char

;------------------------------------------------------------------------------
; Stores the new cursor (pointer, column, row) and restores the registers.
;------------------------------------------------------------------------------
console_put_done:
	move.l	a4,-(a5)
	move.w	d5,(a3)
	move.w	d6,2(a3)
	move.w	(sp)+,sr
	movem.l	(sp)+,d0-d7/a0-a6

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts:
	rts

;------------------------------------------------------------------------------
; Pending escape state ($f(a3)): literal char, ESC Y row/column, ESC b/c colours, ESC command, dead-key accents.
;------------------------------------------------------------------------------
console_esc_state:
	clr.b	$f(a3)
	subq.b	#1,d4
	beq.s	console_put_literal
	cmpi.b	#$1a,d4
	beq.w	vt52_dispatch
	subq.b	#2,d4
	bcs.w	esc_y_row
	beq.w	esc_y_col
	subq.b	#2,d4
	bcs.w	esc_b_store_fg
	beq.w	esc_c_store_bg
	lea	accent_acute_table(pc),a0
	cmpi.b	#$b5,d4
	beq.w	console_compose_accent
	lea	accent_grave_table(pc),a0
	cmpi.b	#$5b,d4
	beq.w	console_compose_accent
	lea	accent_circumflex_table(pc),a0
	cmpi.b	#$59,d4
	beq.w	console_compose_accent
	lea	accent_umlaut_table(pc),a0
	cmpi.b	#$b4,d4
	beq.w	console_compose_accent
	lea	accent_tilde_table(pc),a0
	cmpi.b	#$79,d4
	bra.s	console_compose_accent

;------------------------------------------------------------------------------
; Draws d0 and advances, completing a deferred cursor step.
;------------------------------------------------------------------------------
console_put_literal:
	bsr.w	console_draw_char
	move.b	$f(a3),d4
	beq.s	console_rts
	clr.b	$f(a3)
	bra.w	vt52_cursor_right
	dc.w	$286d,$105a,$7200,$2a41,$1200,$2078,$04a8,$4e90
	dc.w	$4cdf,$7fff,$4e75

; Dead key accent table (count, then result/base pairs): acute.
; Piece $1ff of the library
accent_acute_table:
	dc.w	$0006,$a061,$8265,$9045,$a169,$a26f,$a375,$5e60

; Dead key accent table: grave.
accent_grave_table:
	dc.w	$0006,$8561,$b641,$8a65,$8d69,$956f,$9775,$5eba

; Dead key accent table: circumflex.
accent_circumflex_table:
	dc.w	$0004,$8361,$8865,$8c69,$936f,$9675

; Dead key accent table: diaeresis.
accent_umlaut_table:
	dc.w	$0008,$8461,$8e41,$8965,$8b69,$946f,$994f,$8175
	dc.w	$9a55,$9879

; Dead key accent table: tilde.
accent_tilde_table:
	dc.w	$0005,$b061,$b741,$a46e,$a54e,$b16f,$b84f

;------------------------------------------------------------------------------
; Combines the accent table at a0 with d0: draws the accented character, or d0 itself if no pair matches.
;------------------------------------------------------------------------------
console_compose_accent:
	cmpi.b	#$20,d0
	beq.w	vt52_cursor_right
	move.w	(a0)+,d1
	clr.w	d2
.l098f6:
	move.b	(a0)+,d2
	cmp.b	(a0)+,d0
	dbeq	d1,.l098f6
	bne.w	console_control_char
	move.w	d2,d0
	bra.w	console_draw_char

;------------------------------------------------------------------------------
; ESC + letter: jumps through vt52_jump_table (A..w).
;------------------------------------------------------------------------------
vt52_dispatch:
	subi.w	#$41,d0
	bcs.s	vt52_ignore
	cmpi.w	#$37,d0
	bcc.s	vt52_ignore
	add.w	d0,d0
	move.w	vt52_jump_table(pc,d0.w),d0
	jmp	vt52_jump_table(pc,d0.w)

;------------------------------------------------------------------------------
; Unsupported escape: ignored.
;------------------------------------------------------------------------------
vt52_ignore:
	rts

; Offsets of the ESC A .. ESC w handlers.
vt52_jump_table:
	dc.w	vt52_cursor_up-vt52_jump_table
	dc.w	vt52_cursor_down-vt52_jump_table
	dc.w	vt52_cursor_right-vt52_jump_table
	dc.w	vt52_cursor_left-vt52_jump_table
	dc.w	vt52_clear_screen-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_home-vt52_jump_table
	dc.w	vt52_reverse_index-vt52_jump_table
	dc.w	vt52_clear_to_end_of_screen-vt52_jump_table
	dc.w	vt52_clear_to_eol-vt52_jump_table
	dc.w	vt52_insert_line-vt52_jump_table
	dc.w	vt52_delete_line-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_set_cursor_pos-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_set_fg_colour-vt52_jump_table
	dc.w	vt52_set_bg_colour-vt52_jump_table
	dc.w	vt52_clear_to_start_of_screen-vt52_jump_table
	dc.w	vt52_cursor_on-vt52_jump_table
	dc.w	vt52_cursor_off-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_save_cursor-vt52_jump_table
	dc.w	vt52_restore_cursor-vt52_jump_table
	dc.w	vt52_clear_line-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_clear_to_start_of_line-vt52_jump_table
	dc.w	vt52_reverse_on-vt52_jump_table
	dc.w	vt52_reverse_off-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_ignore-vt52_jump_table
	dc.w	vt52_wrap_on-vt52_jump_table
	dc.w	vt52_wrap_off-vt52_jump_table

;------------------------------------------------------------------------------
; ESC A: cursor up (stops at the top).
;------------------------------------------------------------------------------
vt52_cursor_up:
	tst.w	d6
	beq.s	vt52_rts
	subq.w	#1,d6
	suba.w	#$50,a4
	rts

;------------------------------------------------------------------------------
; ESC B / LF: cursor down; scrolls the window up at the bottom.
;------------------------------------------------------------------------------
vt52_cursor_down:
	cmp.w	d6,d7
	beq.s	.l099a6
	addq.w	#1,d6
	adda.w	#$50,a4
	rts
.l099a6:
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.w	cursor_home
	bsr.w	vt52_delete_line
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	rts

;------------------------------------------------------------------------------
; ESC C: cursor right; at the right edge wraps (logical line mode adds a '|' continuation line).
;------------------------------------------------------------------------------
vt52_cursor_right:
	cmp.w	d5,d3
	beq.s	cursor_right_wrap
	addq.w	#1,d5
	addq.l	#1,a4

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
vt52_rts:
	rts

;------------------------------------------------------------------------------
; Cursor at the right edge: wrap to the next line (CR LF) or continue the logical line.
;------------------------------------------------------------------------------
cursor_right_wrap:
	tst.l	d4
	bmi.s	.l099d8
	clr.b	d4
	tst.w	d4
	bpl.s	vt52_rts
	bsr.w	console_cr
	bra.w	console_lf
.l099d8:
	suba.w	d5,a4
	clr.w	d5
	bsr.s	vt52_cursor_down
	cmpi.b	#$7c,(a4)
	beq.s	vt52_cursor_right
	bsr.w	vt52_insert_line
	moveq	#124,d0
	bra.w	console_draw_char

;------------------------------------------------------------------------------
; ESC D: cursor left; in logical line mode back onto the previous '|' line.
;------------------------------------------------------------------------------
vt52_cursor_left:
	tst.w	d5
	beq.s	.l099fa
	subq.w	#1,d5
	subq.l	#1,a4
	tst.w	d5
	bne.s	vt52_rts
.l099fa:
	tst.l	d4
	bpl.s	vt52_rts
	tst.w	d6
	beq.s	vt52_rts
	cmpi.b	#$7c,(a4)
	bne.s	vt52_rts
	lea	1(a4),a0
	moveq	#32,d0
	move.w	d3,d1
	bra.s	.l09a14
.l09a12:
	or.b	(a0)+,d0
.l09a14:
	dbra	d1,.l09a12
	cmpi.b	#$20,d0
	bne.s	.l09a22
	bsr.w	vt52_delete_line
.l09a22:
	bsr.w	vt52_cursor_up
	suba.w	d5,a4
	move.w	d3,d5
	adda.w	d3,a4
	rts

;------------------------------------------------------------------------------
; ESC E: clears the window and homes the cursor.
;------------------------------------------------------------------------------
vt52_clear_screen:
	bsr.s	cursor_to_bottom_line
	bra.s	.l09a36
.l09a32:
	bsr.w	vt52_cursor_up
.l09a36:
	bsr.s	vt52_clear_to_eol
	tst.w	d6
	bne.s	.l09a32
	rts

;------------------------------------------------------------------------------
; ESC H: cursor home; when already home, resets the window to the whole screen.
;------------------------------------------------------------------------------
vt52_home:
	tst.w	d5
	bne.s	cursor_home
	tst.w	d6
	bne.s	cursor_home
	add.w	$16(a3),d5
	add.w	$1a(a3),d6
	moveq	#79,d0
	moveq	#24,d1
	tst.w	$10(a3)
	bne.s	.l09a5a
	moveq	#39,d0
.l09a5a:
	move.l	d0,$16(a3)
	move.l	d1,$1a(a3)
	move.w	d0,d3
	move.w	d1,d7

;------------------------------------------------------------------------------
; Cursor to column 0, row 0 of the window.
;------------------------------------------------------------------------------
cursor_home:
	clr.w	d6
	clr.w	d5
	bra.w	update_text_cursor_ptr

;------------------------------------------------------------------------------
; Loop of cursor_to_bottom_line.
;------------------------------------------------------------------------------
cursor_to_bottom_loop:
	bsr.w	vt52_cursor_down

;------------------------------------------------------------------------------
; Moves the cursor to the start of the bottom line.
;------------------------------------------------------------------------------
cursor_to_bottom_line:
	cmp.w	d6,d7
	bne.s	cursor_to_bottom_loop
	suba.w	d5,a4
	clr.w	d5
	rts

;------------------------------------------------------------------------------
; ESC I: cursor up; at the top inserts a line (scrolls down).
;------------------------------------------------------------------------------
vt52_reverse_index:
	tst.w	d6
	bne.w	vt52_cursor_up
	move.w	d5,-(sp)
	bsr.w	vt52_insert_line
	move.w	(sp)+,d5
	adda.w	d5,a4
	rts

;------------------------------------------------------------------------------
; ESC J: clears from the cursor to the end of the window.
;------------------------------------------------------------------------------
vt52_clear_to_end_of_screen:
	bsr.s	vt52_clear_to_eol
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.s	cursor_to_bottom_line
	bra.s	.l09aa0
.l09a9a:
	bsr.s	vt52_clear_to_eol
	bsr.w	vt52_cursor_up
.l09aa0:
	cmp.w	(sp),d6
	bne.s	.l09a9a
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	rts

;------------------------------------------------------------------------------
; ESC K: clears to the end of the line (in logical line mode also its '|' continuation lines).
;------------------------------------------------------------------------------
vt52_clear_to_eol:
	tst.l	d4
	bmi.w	clear_eol_logical

;------------------------------------------------------------------------------
; Clears the screen bitmap from the cursor to the end of the line with the background colour (all resolutions).
;------------------------------------------------------------------------------
clear_eol_bitmap:
	bsr.w	cursor_screen_addr
	move.w	d3,d0
	sub.w	d5,d0
	addq.w	#1,d0
	swap	d3
	move.l	d4,-(sp)
	swap	d5
	swap	d6
	swap	d7
	move.b	9(a3),d7
	lsr.w	#1,d7
	subx.l	d4,d4
	move.l	a0,d1
	andi.w	#$1,d1
	sub.w	d1,d0
	subq.w	#1,d2
	bmi.w	.l09b82
	beq.s	.l09b28
	move.w	#$f,d3
.l09ae2:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l09aee
	move.b	d4,(a1)+
.l09aee:
	lsr.w	#1,d2
	bcc.s	.l09af4
	move.w	d4,(a1)+
.l09af4:
	lsr.w	#1,d2
	bcc.s	.l09afa
	move.l	d4,(a1)+
.l09afa:
	lsr.w	#1,d2
	bcc.s	.l09b08
	bra.s	.l09b04
.l09b00:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09b04:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09b08:
	dbra	d2,.l09b00
	btst	#$0,d0
	beq.s	.l09b14
	move.b	d4,(a1)+
.l09b14:
	adda.w	#$50,a0
	dbra	d3,.l09ae2
	swap	d3
	move.l	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
	rts
.l09b28:
	move.w	#$7,d3
	swap	d4
	lsr.w	#1,d7
	subx.w	d4,d4
.l09b32:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l09b46
	swap	d4
	move.b	d4,(a1)+
	swap	d4
	addq.l	#1,a1
	move.b	d4,(a1)+
.l09b46:
	lsr.w	#1,d2
	bcc.s	.l09b4c
	move.l	d4,(a1)+
.l09b4c:
	lsr.w	#1,d2
	bcs.s	.l09b56
	bra.s	.l09b5a
.l09b52:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09b56:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09b5a:
	dbra	d2,.l09b52
	btst	#$0,d0
	beq.s	.l09b6e
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
.l09b6e:
	adda.w	#$a0,a0
	dbra	d3,.l09b32
	swap	d3
	move.l	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
	rts
.l09b82:
	swap	d5
	move.w	d5,-(sp)
	move.w	#$7,d3
	swap	d4
	lsr.w	#1,d7
	subx.w	d4,d4
	lsr.w	#1,d7
	subx.w	d5,d5
	swap	d5
	lsr.w	#1,d7
	subx.w	d5,d5
.l09b9a:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l09bba
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
	swap	d5
	move.b	d5,4(a1)
	swap	d5
	addq.l	#6,a1
	move.b	d5,(a1)+
.l09bba:
	lsr.w	#1,d2
	bcs.s	.l09bc4
	bra.s	.l09bc8
.l09bc0:
	move.l	d4,(a1)+
	move.l	d5,(a1)+
.l09bc4:
	move.l	d4,(a1)+
	move.l	d5,(a1)+
.l09bc8:
	dbra	d2,.l09bc0
	btst	#$0,d0
	beq.s	.l09be8
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
	swap	d5
	move.b	d5,4(a1)
	swap	d5
	move.b	d5,6(a1)
.l09be8:
	adda.w	#$a0,a0
	dbra	d3,.l09b9a
	swap	d3
	move.w	(sp)+,d5
	move.l	(sp)+,d4
	swap	d6
	swap	d7
	rts

;------------------------------------------------------------------------------
; Clear to end of line in logical line mode: blanks the text buffer and deletes the continuation lines.
;------------------------------------------------------------------------------
clear_eol_logical:
	bsr.w	clear_eol_bitmap
	moveq	#32,d0
	move.w	d3,d1
	sub.w	d5,d1
	movea.l	a4,a0
.l09c08:
	move.b	d0,(a0)+
	dbra	d1,.l09c08
	cmp.w	d6,d7
	beq.s	console_rts_2
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.w	vt52_cursor_down
.l09c1c:
	suba.w	d5,a4
	clr.w	d5
	cmpi.b	#$7c,(a4)
	bne.s	.l09c2c
	bsr.w	vt52_delete_line
	bra.s	.l09c1c
.l09c2c:
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts_2:
	rts

;------------------------------------------------------------------------------
; ESC L: inserts a blank line at the cursor row (scrolls the rest of the window down).
;------------------------------------------------------------------------------
vt52_insert_line:
	suba.w	d5,a4
	clr.w	d5
	bsr.s	scroll_down_bitmap
	tst.l	d4
	bpl.w	vt52_clear_to_eol
	cmpi.b	#$7c,(a4)
	move.w	sr,-(sp)
	move.w	d7,d2
	sub.w	d6,d2
	move.w	d2,d1
	movea.l	a4,a1
	bra.s	.l09c54
.l09c50:
	adda.w	#$50,a1
.l09c54:
	dbra	d1,.l09c50
	lea	-$50(a1),a0
	bra.s	.l09c6c
.l09c5e:
	move.b	(a2)+,(a6)+
	dbra	d1,.l09c5e
	suba.w	#$50,a0
	suba.w	#$50,a1
.l09c6c:
	movea.l	a0,a2
	movea.l	a1,a6
	move.w	d3,d1
	dbra	d2,.l09c5e
	move.l	d4,-(sp)
	moveq	#0,d4
	bsr.w	vt52_clear_to_eol
	moveq	#32,d0
	move.w	d3,d1
	movea.l	a4,a0
.l09c84:
	move.b	d0,(a0)+
	dbra	d1,.l09c84
	move.l	(sp)+,d4
	move.w	(sp)+,sr
	bne.s	console_rts_2
	moveq	#124,d0
	bra.w	console_draw_char

;------------------------------------------------------------------------------
; Scrolls the screen bitmap of the window down one text line from the cursor row.
;------------------------------------------------------------------------------
scroll_down_bitmap:
	cmp.w	d6,d7
	beq.s	console_rts_2
	bsr.w	cursor_screen_addr
	move.w	d3,d0
	addq.w	#1,d0
	swap	d3
	swap	d5
	move.w	d7,d5
	subq.w	#1,d5
	sub.w	d6,d5
	swap	d6
	move.w	#$ffb0,d6
	move.w	d5,d3
.l09cb4:
	adda.w	#$500,a0
	dbra	d3,.l09cb4
	lea	$500(a0),a1
	move.l	a0,d1
	andi.w	#$1,d1
	sub.w	d1,d0
	subq.w	#1,d2
	bmi.w	scroll_copy_low
	beq.s	scroll_copy_medium

;------------------------------------------------------------------------------
; Line copy loop for high resolution (16 scan lines per text line).
;------------------------------------------------------------------------------
scroll_copy_mono:
	move.w	#$f,d3
.l09cd4:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09ce4
	move.b	(a2)+,(a6)+
.l09ce4:
	lsr.w	#2,d2
	bcc.s	.l09cea
	move.w	(a2)+,(a6)+
.l09cea:
	lsr.w	#1,d2
	bcc.s	.l09cf0
	move.l	(a2)+,(a6)+
.l09cf0:
	lsr.w	#1,d2
	bcc.s	.l09cfe
	bra.s	.l09cfa
.l09cf6:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09cfa:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09cfe:
	dbra	d2,.l09cf6
	btst	#$0,d0
	beq.s	.l09d0a
	move.b	(a2)+,(a6)+
.l09d0a:
	dbra	d3,.l09cd4
	dbra	d5,scroll_copy_mono
	swap	d5
	swap	d6
	swap	d3
	rts

;------------------------------------------------------------------------------
; Line copy loop for medium resolution.
;------------------------------------------------------------------------------
scroll_copy_medium:
	add.w	d6,d6
.l09d1c:
	move.w	#$7,d3
.l09d20:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09d36
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09d36:
	lsr.w	#2,d2
	bcc.s	.l09d3c
	move.l	(a2)+,(a6)+
.l09d3c:
	lsr.w	#1,d2
	bcc.s	.l09d4a
	bra.s	.l09d46
.l09d42:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09d46:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09d4a:
	dbra	d2,.l09d42
	btst	#$0,d0
	beq.s	.l09d5c
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09d5c:
	dbra	d3,.l09d20
	dbra	d5,.l09d1c
	swap	d5
	swap	d6
	swap	d3
	rts

;------------------------------------------------------------------------------
; Line copy loop for low resolution.
;------------------------------------------------------------------------------
scroll_copy_low:
	add.w	d6,d6
.l09d6e:
	move.w	#$7,d3
.l09d72:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09d94
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09d94:
	lsr.w	#2,d2
	bcc.s	.l09da2
	bra.s	.l09d9e
.l09d9a:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09d9e:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09da2:
	dbra	d2,.l09d9a
	btst	#$0,d0
	beq.s	.l09dc0
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09dc0:
	dbra	d3,.l09d72
	dbra	d5,.l09d6e
	swap	d5
	swap	d6
	swap	d3

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts_3:
	rts

;------------------------------------------------------------------------------
; ESC M: deletes the cursor row (scrolls the rest of the window up).
;------------------------------------------------------------------------------
vt52_delete_line:
	suba.w	d5,a4
	clr.w	d5
	bsr.s	scroll_up_bitmap
	tst.l	d4
	bpl.s	clear_bottom_line
	cmpi.b	#$7c,(a4)
	move.w	sr,-(sp)
	move.w	d7,d2
	sub.w	d6,d2
	movea.l	a4,a1
	lea	$50(a1),a0
	bra.s	.l09dfa
.l09dec:
	move.b	(a2)+,(a6)+
	dbra	d1,.l09dec
	adda.w	#$50,a0
	adda.w	#$50,a1
.l09dfa:
	movea.l	a0,a2
	movea.l	a1,a6
	move.w	d3,d1
	dbra	d2,.l09dec
	bsr.s	clear_bottom_line
	move.w	(sp)+,d0
	cmpi.b	#$7c,(a4)
	bne.s	console_rts_3
	move.w	d0,sr
	beq.w	vt52_cursor_right
	moveq	#32,d0
	bsr.w	console_draw_char
	bra.w	vt52_cursor_left

;------------------------------------------------------------------------------
; Clears the bottom line of the window (cursor kept).
;------------------------------------------------------------------------------
clear_bottom_line:
	move.l	a4,-(sp)
	move.w	d6,-(sp)
.l09e22:
	cmp.w	d6,d7
	beq.s	.l09e2c
	bsr.w	vt52_cursor_down
	bra.s	.l09e22
.l09e2c:
	bsr.w	vt52_clear_to_eol
	move.w	(sp)+,d6
	movea.l	(sp)+,a4
	rts

;------------------------------------------------------------------------------
; Scrolls the screen bitmap of the window up one text line from the cursor row.
;------------------------------------------------------------------------------
scroll_up_bitmap:
	cmp.w	d6,d7
	beq.s	console_rts_3
	bsr.w	cursor_screen_addr
	move.w	d3,d0
	addq.w	#1,d0
	swap	d3
	swap	d5
	move.w	d7,d5
	subq.w	#1,d5
	sub.w	d6,d5
	swap	d6
	move.w	#$50,d6
	lea	-$50(a0),a1
	lea	$4b0(a0),a0
	move.l	a0,d1
	andi.w	#$1,d1
	sub.w	d1,d0
	subq.w	#2,d2
	beq.w	scroll_copy_mono
	suba.w	#$50,a0
	suba.w	#$50,a1
	addq.w	#1,d2
	bmi.w	scroll_copy_low
	bra.w	scroll_copy_medium

;------------------------------------------------------------------------------
; ESC Y: the next two characters are row and column + 32.
;------------------------------------------------------------------------------
vt52_set_cursor_pos:
	addq.b	#2,$f(a3)
	rts

;------------------------------------------------------------------------------
; ESC b: the next character is the foreground colour.
;------------------------------------------------------------------------------
vt52_set_fg_colour:
	addq.b	#4,$f(a3)
	rts

;------------------------------------------------------------------------------
; ESC c: the next character is the background colour.
;------------------------------------------------------------------------------
vt52_set_bg_colour:
	addq.b	#5,$f(a3)
	rts

;------------------------------------------------------------------------------
; ESC d: clears from the start of the window to the cursor.
;------------------------------------------------------------------------------
vt52_clear_to_start_of_screen:
	move.l	d4,-(sp)
	moveq	#0,d4
	bsr.s	vt52_clear_to_start_of_line
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
.l09e98:
	tst.w	d6
	beq.s	.l09ea4
	bsr.w	vt52_cursor_up
	bsr.s	vt52_clear_line
	bra.s	.l09e98
.l09ea4:
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	move.l	(sp)+,d4
	rts

;------------------------------------------------------------------------------
; ESC e: cursor on.
;------------------------------------------------------------------------------
vt52_cursor_on:
	move.b	#$ff,$b(a3)
	rts

;------------------------------------------------------------------------------
; ESC f: cursor off.
;------------------------------------------------------------------------------
vt52_cursor_off:
	clr.b	$b(a3)
	rts

;------------------------------------------------------------------------------
; ESC j: saves the cursor position.
;------------------------------------------------------------------------------
vt52_save_cursor:
	move.l	(a3),4(a3)
	rts

;------------------------------------------------------------------------------
; ESC k: restores the saved cursor position (clamped to the window).
;------------------------------------------------------------------------------
vt52_restore_cursor:
	move.w	4(a3),d5
	move.w	6(a3),d6
	bsr.w	clamp_row
	bsr.w	clamp_col
	bra.w	update_text_cursor_ptr

;------------------------------------------------------------------------------
; ESC l: clears the cursor line.
;------------------------------------------------------------------------------
vt52_clear_line:
	bsr.w	console_cr
	bra.w	vt52_clear_to_eol

;------------------------------------------------------------------------------
; ESC o: clears from the start of the line to the cursor.
;------------------------------------------------------------------------------
vt52_clear_to_start_of_line:
	tst.l	d4
	bmi.s	.l09ef6
	move.w	d3,-(sp)
	suba.w	d5,a4
	move.w	d5,d3
	clr.w	d5
	bsr.w	vt52_clear_to_eol
	move.w	d3,d5
	adda.w	d5,a4
	move.w	(sp)+,d3
	rts
.l09ef6:
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.w	console_cr
.l09efe:
	cmp.w	(sp),d6
	beq.s	.l09f0a
	bsr.w	vt52_delete_line
	subq.w	#1,(sp)
	bra.s	.l09efe
.l09f0a:
	addq.l	#2,sp
	move.w	(sp)+,d5
	move.l	d4,-(sp)
	move.w	d5,d4
.l09f12:
	move.b	#$20,(a4)+
	dbra	d4,.l09f12
	subq.l	#1,a4
	moveq	#0,d4
	move.l	(sp)+,d4
	rts

;------------------------------------------------------------------------------
; ESC p: reverse video on.
;------------------------------------------------------------------------------
vt52_reverse_on:
	move.b	#$ff,$a(a3)
	rts

;------------------------------------------------------------------------------
; ESC q: reverse video off.
;------------------------------------------------------------------------------
vt52_reverse_off:
	clr.b	$a(a3)
	rts

;------------------------------------------------------------------------------
; ESC v: line wrap on.
;------------------------------------------------------------------------------
vt52_wrap_on:
	move.b	#$ff,$e(a3)
	rts

;------------------------------------------------------------------------------
; ESC w: line wrap off.
;------------------------------------------------------------------------------
vt52_wrap_off:
	clr.b	$e(a3)
	rts

;------------------------------------------------------------------------------
; Draws character d0 at the cursor (text buffer and bitmap, 8x16 or 8x8 font, colours/reverse from the window),
; then moves right; an accent character with dead keys enabled becomes the pending accent state instead.
;------------------------------------------------------------------------------
console_draw_char:
	move.w	d0,-(sp)
	tst.l	d4
	bpl.s	.l09f56
	tst.w	d6
	bne.s	.l09f54
	tst.w	d5
	bne.s	.l09f54
	cmpi.b	#$7c,d0
	bne.s	.l09f54
	moveq	#63,d0
.l09f54:
	move.b	d0,(a4)
.l09f56:
	lea	8(a3),a6
	swap	d3
	swap	d7
	move.b	(a6)+,d3
	move.b	(a6)+,d7
	tst.w	(a6)+
	bpl.s	.l09f6c
	move.b	d3,d2
	move.b	d7,d3
	move.b	d2,d7
.l09f6c:
	addq.l	#4,a6
	move.w	(a6)+,d2
	movea.l	$44e.w,a1                       ; _v_bas_ad
	addq.l	#4,a6
	move.w	4(a6),d1
	add.w	d6,d1
	swap	d6
	move.w	d1,d6
	ror.w	#2,d1
	add.w	d6,d1
	ror.w	#6,d1
	move.w	(a6),d6
	add.w	d5,d6
	subq.w	#1,d2
	bmi.w	.l0a068
	beq.s	.l09fd4
	add.w	d6,d1
	adda.w	d1,a1
	movea.l	-$10(a5),a0
	lsr.w	#1,d3
	subx.w	d3,d3
	lsr.w	#1,d7
	subx.w	d7,d7
	eor.w	d7,d3
	adda.w	d0,a0
	moveq	#80,d1
	move.w	#$100,d0
	move.w	#$7,d6
.l09fb0:
	move.b	(a0),d2
	and.w	d3,d2
	eor.w	d7,d2
	move.b	d2,(a1)
	adda.w	d0,a0
	adda.w	d1,a1
	move.b	(a0),d2
	and.w	d3,d2
	eor.w	d7,d2
	move.b	d2,(a1)
	adda.w	d0,a0
	adda.w	d1,a1
	dbra	d6,.l09fb0
	swap	d3
	swap	d6
	swap	d7
	bra.s	.l0a02e
.l09fd4:
	add.w	d6,d6
	bclr	#$1,d6
	beq.s	.l09fde
	addq.w	#1,d6
.l09fde:
	add.w	d6,d1
	adda.w	d1,a1
	movea.l	-$c(a5),a0
	adda.w	d0,a0
	move.w	d4,-(sp)
	swap	d5
	eor.w	d7,d3
	lsr.w	#1,d3
	subx.w	d4,d4
	lsr.w	#1,d3
	subx.w	d3,d3
	lsr.w	#1,d7
	subx.w	d5,d5
	lsr.w	#1,d7
	subx.w	d7,d7
	move.w	#$9e,d1
	move.w	#$100,d0
	move.w	#$7,d6
.l0a00a:
	move.b	(a0),d2
	and.w	d4,d2
	eor.w	d5,d2
	move.b	d2,(a1)
	addq.l	#2,a1
	move.b	(a0),d2
	and.w	d3,d2
	eor.w	d7,d2
	move.b	d2,(a1)
	adda.w	d0,a0
	adda.w	d1,a1
	dbra	d6,.l0a00a
	swap	d3
	move.w	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
.l0a02e:
	move.w	(sp)+,d0
	btst	#$17,d4
	beq.w	vt52_cursor_right
	cmpi.b	#$5e,d0
	bcs.w	vt52_cursor_right
	beq.s	.l0a062
	cmpi.b	#$60,d0
	beq.s	.l0a062
	cmpi.b	#$7e,d0
	bcs.w	vt52_cursor_right
	beq.s	.l0a062
	cmpi.b	#$b9,d0
	bcs.w	vt52_cursor_right
	cmpi.b	#$bb,d0
	bcc.w	vt52_cursor_right
.l0a062:
	move.b	d0,$f(a3)
	rts
.l0a068:
	asl.w	#2,d6
	bclr	#$2,d6
	beq.s	.l0a072
	addq.w	#1,d6
.l0a072:
	add.w	d6,d1
	adda.w	d1,a1
	movea.l	-$c(a5),a0
	adda.w	d0,a0
	move.l	d4,-(sp)
	move.w	d5,d6
	eor.w	d7,d3
	lsr.w	#1,d3
	subx.w	d4,d4
	lsr.w	#1,d3
	subx.b	d4,d4
	swap	d4
	lsr.w	#1,d3
	subx.w	d4,d4
	lsr.w	#1,d3
	subx.b	d4,d4
	lsr.w	#1,d7
	subx.w	d5,d5
	lsr.w	#1,d7
	subx.b	d5,d5
	swap	d5
	lsr.w	#1,d7
	subx.w	d5,d5
	lsr.w	#1,d7
	subx.b	d5,d5
	move.w	#$a0,d1
	move.w	#$100,d0
	move.w	#$7,d7
.l0a0b2:
	movep.w	0(a0),d2
	move.b	(a0),d2
	move.w	d2,d3
	swap	d2
	move.w	d3,d2
	and.l	d4,d2
	eor.l	d5,d2
	movep.l	d2,0(a1)
	adda.w	d0,a0
	adda.w	d1,a1
	dbra	d7,.l0a0b2
	swap	d3
	move.l	(sp)+,d4
	move.w	d6,d5
	swap	d6
	swap	d7
	bra.w	.l0a02e

;------------------------------------------------------------------------------
; CR: cursor to column 0 (to the first line of a logical line).
;------------------------------------------------------------------------------
console_cr:
	suba.w	d5,a4
	clr.w	d5
	tst.l	d4
	bpl.s	console_rts_4
.l0a0e4:
	cmpi.b	#$7c,(a4)
	bne.s	console_rts_4
	bsr.w	vt52_cursor_up
	bra.s	.l0a0e4

;------------------------------------------------------------------------------
; LF: cursor down (past the continuation lines in logical line mode).
;------------------------------------------------------------------------------
console_lf:
	tst.l	d4
	bpl.w	vt52_cursor_down
.l0a0f6:
	bsr.w	vt52_cursor_down
	move.w	d5,d0
	neg.w	d0
	cmpi.b	#$7c,0(a4,d0.w)
	beq.s	.l0a0f6

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts_4:
	rts

;------------------------------------------------------------------------------
; ESC: sets the escape state.
;------------------------------------------------------------------------------
console_esc:
	move.b	#$1b,$f(a3)
	rts

;------------------------------------------------------------------------------
; ^A: the next character is drawn literally (when dead keys are enabled).
;------------------------------------------------------------------------------
console_ctrl_a_literal:
	btst	#$17,d4
	beq.s	console_rts_4
	addq.b	#1,$f(a3)
	rts

;------------------------------------------------------------------------------
; ^B: inserts a space at the cursor, shifting the logical line right.
;------------------------------------------------------------------------------
console_insert_char:
	tst.l	d4
	bpl.s	console_rts_4
	move.l	d4,-(sp)
	andi.l	#$ff00ffff,d4
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	moveq	#32,d2
.l0a130:
	move.w	d2,d0
	move.b	(a4),d2
	move.w	d2,-(sp)
	addq.w	#1,d3
	bsr.w	console_draw_char
	subq.w	#1,d3
	move.w	(sp)+,d2
	cmp.w	d5,d3
	bcc.s	.l0a130
	cmp.w	d7,d6
	beq.s	.l0a176
	move.w	d2,-(sp)
	bsr.w	vt52_cursor_down
	suba.w	d5,a4
	moveq	#1,d5
	move.w	(sp)+,d2
	cmpi.b	#$7c,(a4)+
	beq.s	.l0a130
	clr.w	d5
	subq.l	#1,a4
	cmpi.b	#$20,d2
	beq.s	.l0a176
	move.w	d2,-(sp)
	bsr.w	vt52_insert_line
	moveq	#124,d0
	bsr.w	console_draw_char
	move.w	(sp)+,d0
	bsr.w	console_draw_char
.l0a176:
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	move.l	(sp)+,d4

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts_5:
	rts

;------------------------------------------------------------------------------
; ^D: makes the cursor position the window's top-left corner (bell at the right edge).
;------------------------------------------------------------------------------
console_set_window_origin:
	cmp.w	d3,d5
	beq.w	bell
	sub.w	d5,d3
	add.w	d5,$16(a3)
	clr.w	d5
	sub.w	d6,d7
	add.w	d6,$1a(a3)
	clr.w	d6

;------------------------------------------------------------------------------
; Stores the right/bottom limits ($18/$1c(a3)) and recomputes the cursor pointer.
;------------------------------------------------------------------------------
console_set_window_limits:
	move.w	d3,$18(a3)
	move.w	d7,$1c(a3)
	bra.w	update_text_cursor_ptr

;------------------------------------------------------------------------------
; ^E: makes the cursor position the window's bottom-right corner (bell in column 0).
;------------------------------------------------------------------------------
console_set_window_end:
	tst.w	d5
	beq.s	bell
	move.w	d5,d3
	move.w	d6,d7
	bra.s	console_set_window_limits

;------------------------------------------------------------------------------
; ^C: deletes the character at the cursor, shifting the logical line left.
;------------------------------------------------------------------------------
console_delete_char:
	tst.l	d4
	bpl.s	console_rts_5
	bsr.w	vt52_cursor_left
	move.l	d4,-(sp)
	andi.l	#$ff00ffff,d4
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	move.w	#$21,-(sp)
	bra.s	.l0a1d4
.l0a1c8:
	clr.w	d0
	move.b	1(a4),d0
	or.b	d0,(sp)
	bsr.w	console_draw_char
.l0a1d4:
	cmp.w	d3,d5
	bne.s	.l0a1c8
	cmp.w	d6,d7
	beq.s	.l0a1f8
	move.w	d5,d0
	neg.w	d0
	lea	$50(a4,d0.w),a0
	cmpi.b	#$7c,(a0)+
	bne.s	.l0a1f8
	clr.w	d0
	move.b	(a0),d0
	bsr.w	console_draw_char
	move.w	#$20,(sp)
	bra.s	.l0a1c8
.l0a1f8:
	moveq	#32,d0
	addq.w	#1,d3
	bsr.w	console_draw_char
	subq.w	#1,d3
	cmpi.b	#$20,(sp)+
	bne.s	.l0a210
	cmp.w	(sp),d6
	beq.s	.l0a210
	bsr.w	vt52_delete_line
.l0a210:
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	move.l	(sp)+,d4
	rts

;------------------------------------------------------------------------------
; BIOS Bconout(2, 7): rings the bell.
; Piece $1e9 of the library
;------------------------------------------------------------------------------
bell:
	move.w	sr,-(sp)
	move.w	#$2700,sr
	move.w	#$7,-(sp)
	pea	$30002
	trap	#13                             ; BIOS, BIOS Bconout(2, 7)
	addq.l	#6,sp
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; BS: cursor left; with dead keys enabled also erases the character.
;------------------------------------------------------------------------------
console_backspace:
	btst	#$17,d4
	beq.w	vt52_cursor_left
	tst.l	d4
	bpl.s	.l0a248
	movea.l	a4,a0
	suba.w	d5,a0
	cmpi.b	#$7c,(a0)
	beq.s	.l0a24c
.l0a248:
	tst.w	d5
	beq.s	console_rts_6
.l0a24c:
	bsr.w	vt52_cursor_left
	addq.w	#1,d3
	moveq	#32,d0
	bsr.w	console_draw_char
	subq.w	#1,d3
	subq.w	#1,d5
	subq.l	#1,a4
	rts

;------------------------------------------------------------------------------
; TAB: cursor right to the next multiple of 8.
;------------------------------------------------------------------------------
console_tab:
	moveq	#7,d0
	sub.w	d5,d0
	andi.w	#$7,d0
.l0a268:
	move.w	d0,-(sp)
	bsr.w	vt52_cursor_right
	move.w	(sp)+,d0
	dbra	d0,.l0a268

;------------------------------------------------------------------------------
; Returns.
;------------------------------------------------------------------------------
console_rts_6:
	rts

;------------------------------------------------------------------------------
; ESC Y row character: row = char - 32 (clamped); next state column.
;------------------------------------------------------------------------------
esc_y_row:
	addq.b	#3,$f(a3)
	subi.b	#$20,d0
	bcs.s	esc_y_row_zero
	move.b	d0,d6

;------------------------------------------------------------------------------
; Clamps the row d6 to the bottom limit d7, then updates the cursor pointer.
;------------------------------------------------------------------------------
clamp_row:
	cmp.b	d6,d7
	bcc.s	update_text_cursor_ptr
	move.b	d7,d6
	bra.s	update_text_cursor_ptr

;------------------------------------------------------------------------------
; ESC Y row below 32: row 0.
;------------------------------------------------------------------------------
esc_y_row_zero:
	clr.w	d6
	bra.s	update_text_cursor_ptr

;------------------------------------------------------------------------------
; ESC Y column character: column = char - 32 (clamped).
;------------------------------------------------------------------------------
esc_y_col:
	subi.b	#$20,d0
	bcs.s	esc_y_col_zero
	move.b	d0,d5

;------------------------------------------------------------------------------
; Clamps the column d5 to the right limit d3, then updates the cursor pointer.
;------------------------------------------------------------------------------
clamp_col:
	cmp.b	d5,d3
	bcc.s	update_text_cursor_ptr
	move.b	d3,d5
	bra.s	update_text_cursor_ptr

;------------------------------------------------------------------------------
; ESC Y column below 32: column 0.
;------------------------------------------------------------------------------
esc_y_col_zero:
	clr.w	d5

;------------------------------------------------------------------------------
; a4 = text buffer ($101c(a5) via a5 = $1024 block) + (window top + row) * 80 + window left + column.
;------------------------------------------------------------------------------
update_text_cursor_ptr:
	move.w	$1a(a3),d1
	add.w	d6,d1
	move.w	d1,d0
	asl.w	#2,d1
	add.w	d0,d1
	asl.w	#4,d1
	add.w	$16(a3),d1
	add.w	d5,d1
	movea.l	-trap_saved_regs(a5),a4
	adda.w	d1,a4
	rts

;------------------------------------------------------------------------------
; Stores the ESC b foreground colour (8(a3)).
;------------------------------------------------------------------------------
esc_b_store_fg:
	move.b	d0,8(a3)
	rts

;------------------------------------------------------------------------------
; Stores the ESC c background colour (9(a3)).
;------------------------------------------------------------------------------
esc_c_store_bg:
	move.b	d0,9(a3)
	rts

;------------------------------------------------------------------------------
; a0 = screen address ($44e) of the cursor's character cell; d2 = resolution of the window (0 low .. 2 high).
;------------------------------------------------------------------------------
cursor_screen_addr:
	lea	$10(a3),a6
	move.w	(a6)+,d2
	movea.l	$44e.w,a0                       ; _v_bas_ad
	addq.l	#4,a6
	move.w	4(a6),d1
	add.w	d6,d1
	move.w	d1,d0
	ror.w	#2,d1
	add.w	d0,d1
	ror.w	#6,d1
	swap	d6
	move.w	(a6),d6
	add.w	d5,d6
	moveq	#2,d0
	sub.w	d2,d0
	asl.w	d0,d6
	bclr	d0,d6
	beq.s	.l0a2f4
	addq.w	#1,d6
.l0a2f4:
	add.w	d6,d1
	swap	d6
	adda.w	d1,a0
	rts
	dc.w	$0000

text_end:

	end
