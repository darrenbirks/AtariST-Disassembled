; BASLIB35  -  Omikron BASIC runtime library (OMIKRON.BASLIB 3.56 (C) 1991 ASY/SR)
;
; Devpac source, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives BASLIB35 byte for byte:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o BASLIB35 BASLIB35.S
;
; The runtime library CUTLIB links into a program (only the parts it needs) (OMIKRON.BASLIB 3.56 (C) 1991 ASY/SR).
;
; (-Fbin: the program header is written in the source, the library being marked as needing
; no relocation by GEMDOS (the word $ffff ending its header), which -Ftos does not write.)
;
; Its data segment is the tables CUTLIB cuts it with: for each piece of the library the pieces it
; needs, and for each word of the text the piece it belongs to.
;
; Names and descriptions of internal routines carried from the routines whose code matches in: BASLIB35 3.57 (474).
;
; The library starts with lea -2(pc),a6 and a bra.w over the code that moves everything from a5_base on up by
; $1380, clearing the room it leaves: that is the runtime's variable area, which a compiled program reaches
; through a5.  After it, at $1380(a5), is the jump table: a bra.w to each routine.  A program calls routine n
; as jsr $1388+4*n(a5).  The routines are named after the calls: what gfadec's decompiler knows of them, or
; the statements and functions whose code the 4.08E compiler makes call them; rt_xxxx (the offset from a5)
; otherwise.  mod_xxx is a piece of the library that CUTLIB keeps or leaves out as a whole (from the library's
; CUTLIB tables), not called through the table.

; The runtime's variables, as offsets from a5 (a5_base, once the start-up has moved the library up).
trap_save_regs	equ	$8			; d1-d2/a0-a2 saved by the trap wrappers (the return address is pushed at -4(a5))
saved_return	equ	$1c			; return address saved by gemdos_rw_checked
program_data_start	equ	$40		; start of the program's data segment
program_code	equ	$44			; start of the program code (header + $30)
program_end	equ	$48			; end of the program code (upper bound of the PC test in the Timer C hook)
var_base	equ	$4c			; base of the program's variables (event handlers run with a6 = this + $8000)
string_heap_ptr	equ	$58			; string heap pointer (set to the start by CLEAR)
string_heap_top	equ	$60			; top of the used string heap (set to the start by CLEAR)
statement_pc	equ	$64			; address of the current statement (return address of rt_between_statements)
temp_string_ptr	equ	$68			; string temporaries pointer (temporaries freed by move.l $6c,$68)
temp_string_base	equ	$6c		; base of the string temporaries
string_area_end	equ	$70			; end of the string area - 2
stack_limit	equ	$74			; lowest allowed stack pointer (below = stack overflow)
stack_top_minus_4	equ	$78		; top of stack - 4
stack_top	equ	$7c			; top of the program stack
basepage	equ	$80			; address of the basepage
events_disabled	equ	$84			; 0 = events enabled; decremented while an event handler or critical code runs (negative = disabled)
string_heap_ptr_2	equ	$8a		; another string heap pointer (set to the start by CLEAR)
statement_sp	equ	$8e			; stack pointer at the start of the current statement
screen_width	equ	$92			; screen width in pixels
screen_height	equ	$94			; screen height in pixels
screen_planes	equ	$9a			; bit planes
bsave_length	equ	$9c			; default length of BSAVE when 0 is given
mat_size	equ	$a0			; matrix dimension N (Gaussian elimination)
mat_row	equ	$a2				; row counter of the matrix product
input_prompt_flag	equ	$aa		; INPUT: set after the '?' prompt was shown; CHAIN: the line to start at
mat_inverse	equ	$ae			; result matrix when inverting
mat_col	equ	$b6				; column counter of the matrix product
draw_last_xy	equ	$ba			; last position of DRAW (x, y)
val_digits	equ	$be			; number of digits read by str_to_double
field_offset	equ	$c0			; FIELD: offset of the next item in the record
rnd_last	equ	$c4			; last RND value (single mantissa, exponent at $c8)
program_data	equ	$d4			; address of the program's data segment (holds the program header)
stack_block	equ	$d8			; address of the Malloc'ed stack block
stack_size	equ	$dc			; size of the stack block (default $1000)
memory_reserve	equ	$e0			; memory left free for the system when allocating the string area (default $10000)
string_area	equ	$e4			; start of the string area (Malloc'ed)
string_area_size	equ	$e8		; size of the string area
init_return_address	equ	$ec		; return address of init_runtime (used to end the program)
usr_address	equ	$f0			; address of the USR machine code routine (DEF USR)
linea_mouse_ptr	equ	$10c			; pointer to the Line-A mouse variables (GCURX; +2 GCURY, +6 MOUSE_BT)
mouse_buttons_old	equ	$110		; last mouse button state (for ON MOUSEBUT)
sprite_table	equ	$112			; sprite table, 24 bytes per sprite (DEF SPRITE / SPRITE)
channel_table	equ	$1d2			; table of open channels, 16 bytes each (+0 type word, +3 mode char, +$e counter)
channel_column_1	equ	$2d2		; column byte of channel 1 (one byte per channel, cleared by OPEN)
load_file_handle	equ	$2e2		; GEMDOS handle of a file being read/written by a statement (closed on error)
printer_column	equ	$2e4			; printer column (LPOS)
input_channel	equ	$2e8			; current input channel number (0 = keyboard)
print_channel	equ	$2ea			; current PRINT # output channel (0 = screen)
cmd_channel	equ	$2ec			; current CMD output channel
error_number	equ	$2ee			; ERR: number of the last error
error_line	equ	$2f0			; ERL: line number of the last error (0 = unknown)
error_message_ptr	equ	$2f6		; address of the error message text
error_message_len	equ	$2fa		; length of the error message text
error_address_2	equ	$2fc			; address of the error statement (for RESUME)
error_sp	equ	$300			; stack pointer of the error statement (for RESUME)
input_line_pos	equ	$304			; position of the next item in the INPUT line (0 = read a new line)
coord_scaling	equ	$308			; set: the VDI calls of the program use scaled coordinates
coord_scale	equ	$30a			; coordinate origin x/y and scale factors x/y (words $30a-$310)
coord_transform	equ	$312			; set: CLIP rectangles are converted by sub_06e1c (scaled coordinates)
ndc_window	equ	$314			; NDC window x, y, width, height (words, $314-$31a)
clip_on	equ	$31d				; set when a CLIP rectangle is active
clip_rect	equ	$31e			; CLIP rectangle x1,y1,x2,y2 (words $31e-$324)
key_event_pending	equ	$32a		; set when a key event (ON KEY/MOUSE/HELP/break) waits to be handled
timer_event_pending	equ	$32b		; set when the ON TIMER event waits to be handled
using_flag	equ	$32c			; set while a USING format applies to STR$ / PRINT
using_flag_saved	equ	$32d		; USING flag saved during a PRINT USING
joyvec_slot	equ	$32e			; address of the joystick vector in Kbdvbase (+4: its old value)
line_input_flag	equ	$336			; set for LINE INPUT (whole line, no splitting at commas)
dead_key	equ	$337			; accent dead key pressed in edit_line (waiting for the next letter)
dead_key_used	equ	$338			; dead key handling state in edit_line
pexec_pending	equ	$339			; set when another program ($498(a5)) is to be Pexec'd at exit
mat_type	equ	$33a			; element type of the matrices of the current MAT/DET
mat_flag	equ	$33b			; selects the variant of the MAT operation
mat_invert_flag	equ	$33c			; flag set by rt_mat_10 for the elimination
mat_det_neg	equ	$33d			; determinant sign (toggled by row swaps)
using_sign	equ	$33e			; sign character of the number being formatted by PRINT USING
kbd_channels_open	equ	$33f		; number of open 'K' channels
help_key_pressed	equ	$340		; set by the keyboard hook when the Help key is pressed and an ON HELP handler exists
output_paused	equ	$342			; set by Ctrl-S, cleared by Ctrl-Q (screen output waits)
in_error_handler	equ	$344		; set while an ON ERROR handler runs (an error in it stops the program)
keep_common	equ	$345			; set during CHAIN: CLEAR keeps the reserved COMMON area ($352)
rad_mode	equ	$346			; set: angles in radians (RAD), clear: DEG
break_disabled	equ	$347			; set: Ctrl-C does not stop the program
in_event_handler	equ	$348		; set while run_key_events / run_timer_event run
data_pointer	equ	$34a			; READ pointer into the DATA
common_size	equ	$34e			; size of the COMMON variable list (6 bytes per entry) kept over CHAIN
temp_string_reserve	equ	$352		; space reserved for string temporaries at the end of the string area (kept by CLEAR if $345 set)
malloc_list	equ	$356			; linked list of the blocks Malloc'ed by the program (freed by CLEAR)
on_mousebut_handler	equ	$35a		; address of the ON MOUSEBUT handler (called when the mouse buttons change)
on_help_handler	equ	$35e			; address of the ON HELP handler
on_error_target	equ	$362			; address of the ON ERROR handler (0 = none); cleared before a break raises ERROR 33
on_key_handler	equ	$366			; address of the ON KEY handler (0 = none)
on_timer_handler	equ	$36a		; address of the ON TIMER handler
on_timer_due	equ	$36e			; _hz_200 value when the ON TIMER handler runs next
on_timer_interval	equ	$372		; ON TIMER interval in 200 Hz ticks
dta	equ	$376				; DTA used by OPEN "F" / GET of a directory channel (Fsetdta)
kbd_iorec_tail	equ	$3a6			; address of the tail index of the keyboard Iorec buffer (Iorec+8)
break_pending	equ	$3aa			; set when Ctrl-C was pressed while events were disabled; raises ERROR 33
ap_id	equ	$3ac				; AES application id (appl_init)
aes_pb	equ	$3ae				; AES parameter block (pointers to control, global, intin, intout, addrin, addrout)
aes_control	equ	$3c6			; AES control array (opcode, intin/intout/addrin/addrout counts)
vdi_contrl	equ	$3d0			; VDI contrl array (handle at $3dc, MFDB pointers at $3de)
vdi_handle	equ	$3dc			; VDI workstation handle (from graf_handle)
vdi_intout	equ	$3e6			; VDI intout
work_buffer	equ	$418			; general buffer (input line, file header in CHAIN; also the VDI ptsin)
aes_intin	equ	$436			; AES intin array
aes_addrin	equ	$44a			; AES addrin array
aes_intout	equ	$454			; AES intout array
aes_addrout	equ	$468			; AES addrout array
pexec_filename	equ	$498			; name of the program to Pexec at exit
fsel_name_buffer	equ	$4d8		; file name buffer of FILESELECT
using_format_pos_saved	equ	$51c		; USING state saved during a PRINT USING
using_format_pos	equ	$520		; state of the USING format
using_fixed_format	equ	$521		; PRINT USING without exponent: fixed-point output
format_length	equ	$522			; length of the number formatted by the USING formatter
using_buffer_ptr	equ	$524		; pointer to the active USING format buffer ($551 or $679)
saved_conterm	equ	$528			; conterm at start-up
using_format_buffer	equ	$551		; buffer of the USING format (statement)
vdi_intin	equ	$652			; VDI intin array
aes_initialised	equ	$779			; set after appl_init at start-up (appl_exit at the end)
screen_base_start	equ	$77a		; screen address (_v_bas_ad) at start-up
raw_next	equ	$78c			; ^A seen: the next character goes out raw
vt52_state	equ	$78d			; VT52 escape state: $ff = command letter expected, else parameters left
screen_buffers	equ	$790			; screen buffer addresses per screen number (longs)
screen_current	equ	$79c			; current screen number
cursor_on	equ	$7a0			; VT52 cursor visible (ESC e / ESC f)
screen_cmd_flag	equ	$7a1			; set during SCREEN a,b,c
mfdb_screen	equ	$7a2			; MFDB for BITBLT (source or destination)
mfdb_memory	equ	$7b6			; second MFDB for BITBLT
country_mode	equ	$8f6			; country/format setting (MODE "D"; 0 = US date format; read from OM-BASIC.INF)
printer_translate	equ	$8f8		; translate national characters for the printer
function_key_strings	equ	$8fa		; KEY strings of F1-F10 and Shift+F1-F10, 32 bytes each
insert_mode	equ	$b7a			; edit_line insert mode (toggled by Shift+Insert)
linea_base	equ	$b7c			; Line-A variable base
option_flags	equ	$b80			; compiler option flags from the program header (bit0: no exception handlers, bit1: no Ctrl-C break, bit2: no critical-error handler)

; The program header, written here: GEMDOS is not to relocate the library (the word $ffff at its end),
; which -Ftos does not write.
	dc.w	$601a
	dc.l	text_end-start,data_end-text_end,$1380,0,0,$0
	dc.w	$ffff


;------------------------------------------------------------------------------
; Runtime entry: a6 = start of the code (the basepage is at a6-$100).
;------------------------------------------------------------------------------
start:
	lea	start(pc),a6

;------------------------------------------------------------------------------
; Program entry of the runtime (after the `lea start(pc),a6`): jumps to the runtime start-up.
; Piece $146 of the library (needs mod_1d5)
;------------------------------------------------------------------------------
startup_entry:
	bra.w	startup_main

;------------------------------------------------------------------------------
; Start-up variant that moves the program's data/BSS up by $1380 bytes and clears the freed space,\nmaking room for the
; runtime variable area (a5). Patches the basepage data/BSS pointers and lengths. Then joins the start-up.
; Piece $140 of the library (needs mod_149, rt_mouseoff, mod_1e6, rt_backup, mod_17c, rt_mouseon, mod_1f9, rt_rbox,
; mod_1fc, mod_1ea, mod_1f7)
;------------------------------------------------------------------------------
startup_make_a5_area:
	lea	a5_base(pc),a0
	move.l	#$1380,d1
	move.l	-$e8(a6),d0
	add.l	d1,-$f0(a6)
	add.l	d1,-$e8(a6)
	sub.l	d1,-$e4(a6)
	add.l	d1,-$f4(a6)
	sub.l	a0,d0
	adda.l	d0,a0
	movea.l	a0,a1
	adda.l	d1,a1
	lsr.l	#1,d0
	bcc.s	.l00034
	move.b	-(a0),-(a1)
.l00034:
	lsr.l	#1,d0
	bcc.s	.l0003a
	move.w	-(a0),-(a1)
.l0003a:
	lsr.l	#1,d0
	bcc.s	.l00040
	move.l	-(a0),-(a1)
.l00040:
	lsr.l	#1,d0
	bcc.s	.l0004e
	bra.s	.l0004a
.l00046:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0004a:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0004e:
	dbra	d0,.l00046
	move.l	#$4df,d1
	moveq	#0,d0
.l0005a:
	move.l	d0,-(a1)
	dbra	d1,.l0005a
	bra.w	startup_main

;------------------------------------------------------------------------------
; Called after the program ended with a pending program-to-run ($339(a5)): Mshrink to 512 bytes, then Pexec the\nfile
; named at $498(a5) with the original command line, and Pterm0 when it returns.
;------------------------------------------------------------------------------
exit_and_pexec:
	lea	start(pc),a4
	suba.w	#$100,a4
	pea	$200.w
	pea	(a4)
	move.l	#$4a0000,-(sp)
	trap	#1                              ; Mshrink, Mshrink to 512 bytes (basepage + 256)
	lea	$200(a4),sp
	move.l	$2c(a4),-(sp)
	pea	$28(a4)
	pea	pexec_filename(a5)
	move.l	#$4b0000,-(sp)
	trap	#1                              ; Pexec
	clr.l	(sp)
	trap	#1                              ; GEMDOS
	illegal

; File name 'A:\OM-BASIC.INF' (the drive letter is changed to C: at start-up when a drive C exists), CR/LF.
om_basic_inf_name:
	dc.b	'A:\OM-BASIC.INF',0
	dc.w	$0d0a

; 'OMIKRON.BASLIB 3.57 (C) 1991 ASY/SR' text, also used as the lower bound of the runtime code area.
copyright_string:
	dc.b	'OMIKRON.BASLIB 3.56 (C) 1991 ASY/SR',13,10,0
	dc.w	$0000

;------------------------------------------------------------------------------
; Runtime start-up: a5 = variable area, stack in the variable area, enters supervisor mode and calls
; init_runtime\n(which runs the program); back in user mode it either Pexecs a pending program or terminates with
; Pterm0.
;------------------------------------------------------------------------------
startup_main:
	suba.w	#$100,a6
	lea	a5_base(pc),a5
	lea	$892(a5),sp
	pea	init_runtime(pc)
	move.w	#$26,-(sp)
	trap	#14                             ; Supexec
	lea	a5_base(pc),a5
	tst.b	pexec_pending(a5)
	bne.w	exit_and_pexec

;------------------------------------------------------------------------------
; Pterm0: ends the program.
;------------------------------------------------------------------------------
startup_pterm0:
	clr.l	-(sp)
	trap	#1                              ; GEMDOS
	illegal

; XBRA header ('XBRA','OMBA') of the ikbdsys hook, followed by the old vector.
; Piece $149 of the library (needs mod_148, rt_input_channel, mod_155)
xbra_ikbdsys:
	dc.b	'XBRAOMBA'

; The previous ikbdsys vector (Kbdvbase+$20), called by ikbdsys_hook.
old_ikbdsys_vector:
	dc.w	$0000,$0000

;------------------------------------------------------------------------------
; ikbdsys interrupt hook: calls the old handler, then if a new key arrived in the keyboard Iorec buffer\nmarks a key
; event ($32a), signals it (mod_148) and lets handle_key_event look at the key (Ctrl-C, Ctrl-S/Q, Help).
;------------------------------------------------------------------------------
ikbdsys_hook:
	lea	a5_base(pc),a2
	movea.l	$3a6(a2),a2
	move.w	(a2),-(sp)
	movea.l	old_ikbdsys_vector(pc),a2
	jsr	(a2)
	movem.l	d0-d1/a0-a2/a5,-(sp)
	move.w	$18(sp),d1
	lea	a5_base(pc),a5
	movea.l	kbd_iorec_tail(a5),a0
	movea.l	-$8(a0),a1
	adda.w	(a0),a1
	cmp.w	(a0),d1
	beq.s	.l0013e
	st	key_event_pending(a5)                        ; new key arrived: flag a key event
	bsr.w	signal_event
	move.l	(a1),d0
	bsr.w	handle_key_event
.l0013e:
	movem.l	(sp)+,d0-d1/a0-a2/a5
	addq.l	#2,sp
	rts

; XBRA header ('XBRA','OMBA') of the 200 Hz Timer C hook, followed by the old vector.
; Piece $147 of the library (needs mod_14a, mod_148, mod_155)
xbra_timer_c:
	dc.b	'XBRAOMBA'

; The previous Timer C ($114) vector.
old_timer_c_vector:
	dc.w	$0000,$0000

; Timer C interrupt hook (starts with movem.l d0/a5,-(sp) as data): when events are enabled and the interrupted PC
; lies\nin the program code, runs the pending key and timer events right away, else flags them for later; then
; chains\nto the old Timer C vector.
timer_c_hook:
	dc.w	$48e7,$8006
	lea	a5_base(pc),a5
	tst.b	events_disabled(a5)
	bmi.s	timer_c_defer_events
	pea	copyright_string(pc)
	move.l	$12(sp),d0
	cmp.l	(sp)+,d0
	bcs.s	timer_c_defer_events
	cmp.l	program_end(a5),d0
	bcc.s	timer_c_defer_events

;------------------------------------------------------------------------------
; Part of timer_c_hook: runs the key events and the ON TIMER event directly.
;------------------------------------------------------------------------------
timer_c_run_events:
	bsr.w	run_key_events
	bsr.w	run_timer_event

;------------------------------------------------------------------------------
; Part of timer_c_hook: raises the stack-overflow error (mod_174) when sp went below the limit $74(a5), else\nchains to
; the old Timer C handler.
;------------------------------------------------------------------------------
timer_c_check_stack:
	cmpa.l	stack_limit(a5),sp
	ble.w	err_out_of_memory
	move.l	old_timer_c_vector(pc),8(sp)
	movem.l	(sp)+,d0/a5
	rts

;------------------------------------------------------------------------------
; Part of timer_c_hook: marks key and timer events as pending ($32a/$32b), signals them, and chains to the old handler.
;------------------------------------------------------------------------------
timer_c_defer_events:
	st	key_event_pending(a5)
	st	timer_event_pending(a5)
	bsr.w	signal_event
	move.l	old_timer_c_vector(pc),8(sp)
	movem.l	(sp)+,d0/a5
	rts

;------------------------------------------------------------------------------
; Runs pending event handlers (ON KEY / MOUSE / HELP / TIMER) if events are enabled ($84(a5) = 0).\nPreserves the string
; temporaries and the SR flags.
; Piece $14a of the library
;------------------------------------------------------------------------------
check_pending_events:
	move.w	sr,-(sp)
	tst.b	events_disabled(a5)
	bne.s	check_events_exit
	bra.s	check_pending_events_2

;------------------------------------------------------------------------------
; Like check_pending_events but without the $84(a5) test (only skipped when the caller's SR has the trace bit).
;------------------------------------------------------------------------------
check_pending_events_sr:
	move.w	sr,-(sp)

;------------------------------------------------------------------------------
; Common part: saves the string temporaries and runs the pending key and timer events.
;------------------------------------------------------------------------------
check_pending_events_2:
	tst.w	(sp)
	bmi.s	check_events_exit
	move.l	temp_string_base(a5),-(sp)
	move.l	temp_string_ptr(a5),temp_string_base(a5)

;------------------------------------------------------------------------------
; Runs the key events if $32a(a5) is set and the timer event if $32b(a5) is set.
;------------------------------------------------------------------------------
dispatch_pending_events:
	tst.b	key_event_pending(a5)
	beq.s	.l001c8
	bsr.s	run_key_events
.l001c8:
	tst.b	timer_event_pending(a5)
	beq.s	restore_string_temps
	bsr.w	run_timer_event

;------------------------------------------------------------------------------
; Restores the string-temporary pointers saved by check_pending_events.
;------------------------------------------------------------------------------
restore_string_temps:
	move.l	temp_string_base(a5),temp_string_ptr(a5)
	move.l	(sp)+,temp_string_base(a5)

;------------------------------------------------------------------------------
; Restores SR and returns.
;------------------------------------------------------------------------------
check_events_exit:
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; A lone rts (a do-nothing routine).
;------------------------------------------------------------------------------
dummy_rts:
	rts

;------------------------------------------------------------------------------
; Runs the key-driven events with events disabled: a pending break raises ERROR 33; a key (not Ctrl+Alt)\ncalls the ON
; KEY handler $366(a5); a mouse button change calls the ON MOUSEBUT handler $35a(a5); a Help key calls\n$35e(a5). Loops
; while new key events arrive.
;------------------------------------------------------------------------------
run_key_events:
	movem.l	d0-d2/a0-a2/a5,-(sp)
	lea	a5_base(pc),a5
	st	in_event_handler(a5)

;------------------------------------------------------------------------------
; Loop of run_key_events (one round per pending key event).
;------------------------------------------------------------------------------
run_key_events_loop:
	subq.b	#1,events_disabled(a5)
	sf	key_event_pending(a5)
	tst.b	break_pending(a5)
	beq.s	.l00206
	clr.l	on_error_target(a5)
	moveq	#33,d0
	bra.w	rt_error                        ; ERROR 33 (break)
.l00206:
	bsr.w	key_available
	beq.s	.l00228
	move.l	on_key_handler(a5),d0
	beq.s	.l00228
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l00228:
	movea.l	linea_mouse_ptr(a5),a0
	move.w	mouse_buttons_old(a5),d0
	moveq	#3,d1
	and.w	6(a0),d1
	move.w	d1,mouse_buttons_old(a5)
	or.w	d0,d1
	eor.w	d0,d1
	beq.s	.l0025c
	move.l	on_mousebut_handler(a5),d0
	beq.s	.l0025c
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l0025c:
	tst.b	help_key_pressed(a5)
	beq.s	run_key_events_next
	clr.b	help_key_pressed(a5)
	move.l	on_help_handler(a5),d0
	beq.s	run_key_events_next
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6

;------------------------------------------------------------------------------
; End of one round of run_key_events: re-enables events, repeats if another key event came in.
;------------------------------------------------------------------------------
run_key_events_next:
	addq.b	#1,events_disabled(a5)
	tst.b	key_event_pending(a5)
	bne.w	run_key_events_loop
	sf	in_event_handler(a5)
	movem.l	(sp)+,d0-d2/a0-a2/a5
	rts

;------------------------------------------------------------------------------
; Runs the ON TIMER handler $36a(a5) when the _hz_200 counter reached the due time $36e(a5); the next due time\nis
; advanced by the interval $372(a5). Loops while further timer events are flagged.
;------------------------------------------------------------------------------
run_timer_event:
	movem.l	d0-d2/a0-a2/a5,-(sp)
	lea	a5_base(pc),a5
	st	in_event_handler(a5)
.l002a4:
	subq.b	#1,events_disabled(a5)
	sf	timer_event_pending(a5)
	move.l	on_timer_handler(a5),d0
	beq.s	.l002e2
	move.l	on_timer_due(a5),d1
	move.l	$4ba.w,d2                       ; _hz_200, due time of ON TIMER reached?
	cmp.l	d2,d1
	bgt.s	.l002e2
	add.l	on_timer_interval(a5),d1
	cmp.l	d2,d1
	bgt.s	.l002c8
	move.l	d2,d1
.l002c8:
	move.l	d1,on_timer_due(a5)
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l002e2:
	addq.b	#1,events_disabled(a5)
	tst.b	timer_event_pending(a5)
	bne.s	.l002a4
	sf	in_event_handler(a5)
	movem.l	(sp)+,d0-d2/a0-a2/a5
	rts

;------------------------------------------------------------------------------
; Inspects a key just typed (d0 = scan code<<16 | ASCII): Ctrl-C raises ERROR 33 (or flags a break while inside\nan
; event), unless break is disabled ($347(a5) / option bit 1 of $b7e(a5)); Ctrl-Q/Ctrl-S clear/set the output pause\nflag
; $342(a5); the Help key (scan code $62) flags the ON HELP event when a handler is set.
; Piece $141 of the library (needs rt_input_channel, mod_148)
;------------------------------------------------------------------------------
handle_key_event:
	cmpi.b	#$3,d0                          ; Ctrl-C?
	bne.s	handle_key_xon_xoff
	tst.b	break_disabled(a5)
	bne.s	handle_key_xon_xoff
	btst	#$1,option_flags(a5)
	bne.s	handle_key_xon_xoff
	tst.b	events_disabled(a5)
	bmi.s	.l0031a
	clr.l	on_error_target(a5)
	moveq	#33,d0
	bra.w	rt_error
.l0031a:
	st	break_pending(a5)
	st	key_event_pending(a5)
	bsr.w	signal_event

;------------------------------------------------------------------------------
; Part of handle_key_event: Ctrl-Q / Ctrl-S (XON/XOFF) and Help key test.
;------------------------------------------------------------------------------
handle_key_xon_xoff:
	cmpi.b	#$11,d0
	bne.s	.l00330
	clr.b	output_paused(a5)
.l00330:
	cmpi.b	#$13,d0
	bne.s	.l0033a
	st	output_paused(a5)
.l0033a:
	swap	d0
	cmpi.b	#$62,d0                         ; Help key scan code
	bne.s	handle_key_exit
	tst.l	on_help_handler(a5)
	beq.s	handle_key_exit
	st	help_key_pressed(a5)
	swap	d0
	rts

;------------------------------------------------------------------------------
; Part of handle_key_event: restores d0 and returns.
;------------------------------------------------------------------------------
handle_key_exit:
	swap	d0
	rts

;------------------------------------------------------------------------------
; Bconstat(CON): returns d0 <> 0 (Z clear) if a key is waiting. When Ctrl+Alt are held, empties the keyboard\nbuffer,
; clears the output pause flag and returns 0.
;------------------------------------------------------------------------------
key_available:
	move.l	#$10002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	move.l	d0,-(sp)
	move.l	#$bffff,-(sp)                   ; Kbshift(-1)
	bsr.w	rt_bios
	addq.l	#4,sp
	moveq	#12,d1                          ; Ctrl and Alt both held: flush keyboard
	and.w	d1,d0
	cmp.w	d1,d0
	bne.s	.l00398
	clr.b	output_paused(a5)
.l0037a:
	move.l	#$10002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	tst.w	d0
	beq.s	.l0039c
	move.l	#$20002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	bra.s	.l0037a
.l00398:
	move.l	(sp)+,d0
	rts
.l0039c:
	move.l	(sp)+,d0
	moveq	#0,d0
	rts
	move.l	#$10002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	tst.w	d0
	rts

;------------------------------------------------------------------------------
; Reads one character from the current input channel $2e8(a5) (0 = keyboard via wait_key, else from the channel).
;------------------------------------------------------------------------------
input_char:
	move.w	input_channel(a5),d0
	bne.w	input_char_from_channel

;------------------------------------------------------------------------------
; Waits for a key on the console (running pending events while waiting), reads it with Bconin(CON) and expands\nfunction
; keys. Out: d0 = scan code<<16 | ASCII.
; Piece $1e8 of the library (needs mod_140, mod_14a, rt_mouseoff)
;------------------------------------------------------------------------------
wait_key:
	subq.b	#1,events_disabled(a5)
	bsr.s	key_available
	move.w	sr,-(sp)
	addq.b	#1,events_disabled(a5)
	bmi.s	.l003cc
	bsr.w	check_pending_events
.l003cc:
	move.w	(sp)+,sr
	beq.s	wait_key
	move.l	#$20002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	bsr.s	expand_function_key
	rts

;------------------------------------------------------------------------------
; For F1-F10 / Shift+F1-F10 (no ASCII code): looks up the KEY string of that key in $8f8(a5) (32 bytes each),
; returns\nits first character in d0 and pushes the rest into the keyboard buffer.
;------------------------------------------------------------------------------
expand_function_key:
	movem.l	d0-d1/a1,-(sp)
	move.l	d0,d1
	tst.b	d1
	bne.s	.l00426
	swap	d1
	subi.b	#$3b,d1                         ; F1 = scan code $3b; Shift+F1..F10 = $54..$5d
	bcs.s	.l00426
	cmpi.b	#$a,d1
	bcs.s	.l00408
	cmpi.b	#$19,d1
	bcs.s	.l00426
	cmpi.b	#$23,d1
	bcc.s	.l00426
	subi.b	#$f,d1
.l00408:
	asl.w	#8,d1
	lsr.w	#3,d1
	lea	function_key_strings(a5),a1
	adda.w	d1,a1
	move.b	(a1)+,d0
	beq.s	.l0041a
	move.b	d0,3(sp)
.l0041a:
	moveq	#31,d2
	bra.s	.l00420
.l0041e:
	bsr.s	push_key_to_buffer
.l00420:
	move.b	(a1)+,d0
	dbeq	d2,.l0041e
.l00426:
	movem.l	(sp)+,d0-d1/a1
	rts

;------------------------------------------------------------------------------
; Appends the key d0 (long) to the keyboard Iorec buffer (tail pointer at $3a6(a5)).
;------------------------------------------------------------------------------
push_key_to_buffer:
	movem.l	d1/a0-a1,-(sp)
	movea.l	kbd_iorec_tail(a5),a0
	move.w	(a0),d1
	addq.w	#4,d1
	cmp.w	-$4(a0),d1
	bne.s	.l00440
	moveq	#0,d1
.l00440:
	move.w	d1,(a0)
	movea.l	-$8(a0),a1
	move.l	d0,0(a1,d1.w)
	movem.l	(sp)+,d1/a0-a1
	rts

;------------------------------------------------------------------------------
; Reads a character from channel d0 (entry in the channel table $1d2(a5), 16 bytes each): a device channel goes
; to\ninput_char_from_device; a file must be open for input ('I', else mod_14d); EOF (^Z) raises ERROR 62. Counts in
; +$e.
;------------------------------------------------------------------------------
input_char_from_channel:
	subq.w	#1,d0
	asl.w	#4,d0
	movem.l	a3-a4,-(sp)
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
	beq.s	input_char_from_device
	cmpi.b	#$49,3(a3)                      ; file must be open for input
	bne.w	err_bad_file_mode
	bsr.w	file_read_byte
	cmpi.b	#$1a,d0                         ; ^Z = end of file
	beq.s	error_62_input_past_end
	addq.w	#1,d1
	move.w	d1,$e(a3)
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Raises ERROR 62 (input past end of file).
; Piece $14f of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
error_62_input_past_end:
	moveq	#62,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Reads a character from a device channel: 'P' printer (Bconin 0), 'V' AUX (1), 'M' MIDI (3), 'C' console
; (wait_key);\nother devices go to mod_14d.
;------------------------------------------------------------------------------
input_char_from_device:
	move.b	3(a3),d0
	movem.l	(sp)+,a3-a4
	cmpi.b	#$50,d0
	beq.s	.l004b4
	cmpi.b	#$56,d0
	beq.s	.l004b8
	cmpi.b	#$43,d0
	beq.w	wait_key
	cmpi.b	#$4d,d0
	beq.s	.l004bc
	bra.w	err_bad_file_mode
.l004b4:
	moveq	#0,d0
	bra.s	.l004ba
.l004b8:
	moveq	#1,d0
.l004ba:
	bra.s	.l004be
.l004bc:
	moveq	#3,d0
.l004be:
	move.l	d0,-(sp)
	addq.w	#2,(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Converts d0+1 word offsets at a2 (each relative to the table start) into long addresses stored at a0.
;------------------------------------------------------------------------------
offsets_to_addresses:
	movea.l	a2,a3
	adda.w	(a2)+,a3
	move.l	a3,(a0)+
	dbra	d0,offsets_to_addresses
	rts

;------------------------------------------------------------------------------
; Runtime initialisation (in supervisor mode): sets up the variable area, system hooks, AES and screen, then runs the
; program.
;------------------------------------------------------------------------------
init_runtime:
	lea	a5_base(pc),a5
	move.l	usp,a1
	move.l	a1,$cc(a5)

;------------------------------------------------------------------------------
; When the basepage's text length field is 0 (the library started on its own), prints the copyright text and ends.
;------------------------------------------------------------------------------
print_copyright_if_direct:
	tst.l	$14(a6)
	bne.s	init_runtime_main
	pea	copyright_string(pc)
	move.w	#$9,-(sp)
	trap	#1                              ; Cconws
	addq.l	#6,sp
	moveq	#-1,d0
.l004f4:
	movem.l	(sp),d1-d7/a0-a6
	dbra	d0,.l004f4
	rts

;------------------------------------------------------------------------------
; Saves the return address and the data address of the basepage, sets the pointers $1c-$28(a5), reads the option
; flags\n$b7e(a5) from the program header, Mshrinks the program, installs the critical-error handler (unless option bit
; 2)\nand the joystick vector hook.
;------------------------------------------------------------------------------
init_runtime_main:
	move.l	(sp)+,init_return_address(a5)
	move.l	$10(a6),program_data(a5)
	lea	$77e(a5),a0
	move.l	a0,$38(a5)
	lea	$2c(a5),a1
	lea	coord_scaling(a5),a0
	move.l	a0,-(a1)
	lea	null_block(pc),a0
	move.l	a0,-(a1)
	lea	$1388(a5),a0
	move.l	a0,-(a1)
	move.l	a0,-(a1)
	moveq	#0,d1
	movea.l	program_data(a5),a3
	move.l	$24(a3),d0
	beq.s	.l00544
	lea	$30(a3),a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	move.b	$27(a0),d1
.l00544:
	move.b	d1,option_flags(a5)
	bsr.w	relocate_program
	move.l	$18(a6),d0
	add.l	$1c(a6),d0
	sub.l	a6,d0
	move.l	d0,-(sp)
	move.l	a6,-(sp)
	move.l	#$4a0000,-(sp)
	trap	#1                              ; Mshrink
	addq.l	#8,sp
	bsr.w	set_var_base
	lea	old_etv_critic(pc),a0
	move.l	$404.w,(a0)                     ; etv_critic
	btst	#$2,option_flags(a5)
	bne.s	.l00580
	lea	critic_handler(pc),a0
	move.l	a0,$404.w                       ; etv_critic
.l00580:
	move.w	#$22,-(sp)
	trap	#14                             ; Kbdvbase
	movea.l	d0,a0
	lea	$18(a0),a0
	movea.l	(a0),a1
	movem.l	a0-a1,joyvec_slot(a5)
	lea	joystick_hook(pc),a1
	move.l	a1,(a0)

;------------------------------------------------------------------------------
; Changes 'A:\OM-BASIC.INF' to 'C:' when drive C exists (_drvbits).
;------------------------------------------------------------------------------
init_inf_drive:
	lea	om_basic_inf_name(pc),a0
	moveq	#2,d3
	btst	d3,$4c5.w                       ; drive C present? then use C:\OM-BASIC.INF
	beq.s	init_disable_events
	add.b	d3,(a0)

;------------------------------------------------------------------------------
; Disables events during the start-up ($84(a5) = -1).
;------------------------------------------------------------------------------
init_disable_events:
	st	events_disabled(a5)

;------------------------------------------------------------------------------
; Gets the keyboard Iorec (pointer to its tail into $3a6(a5)) and installs the ikbdsys hook.
;------------------------------------------------------------------------------
init_install_ikbd_hook:
	move.l	#$e0001,-(sp)
	trap	#14                             ; Iorec, Iorec(keyboard)
	addq.l	#4,sp
	addq.l	#8,d0
	move.l	d0,kbd_iorec_tail(a5)
	move.w	#$22,-(sp)
	trap	#14                             ; Kbdvbase
	addq.l	#2,sp
	movea.l	d0,a0
	lea	old_ikbdsys_vector(pc),a1
	move.l	$20(a0),(a1)
	lea	ikbdsys_hook(pc),a1
	move.l	a1,$20(a0)

;------------------------------------------------------------------------------
; Installs the Timer C hook (vector $114).
;------------------------------------------------------------------------------
init_install_timer_c_hook:
	lea	old_timer_c_vector(pc),a0
	lea	$114.w,a1
	move.l	(a1),(a0)
	lea	timer_c_hook(pc),a0
	move.l	a0,(a1)

;------------------------------------------------------------------------------
; Line-A init: base address to $b7a(a5).
;------------------------------------------------------------------------------
init_linea:
	dc.w	$a000                           ; Line-A Initialise
	move.l	a0,linea_base(a5)

;------------------------------------------------------------------------------
; Sets $10c(a5) to the Line-A mouse variables (GCURX at -$25a; +6 = MOUSE_BT).
; Piece $153 of the library (needs mod_152)
;------------------------------------------------------------------------------
init_mouse_ptr:
	lea	-$25a(a0),a2
	move.l	a2,linea_mouse_ptr(a5)

;------------------------------------------------------------------------------
; Saves basepage, screen address and conterm (sets the shift-state bit in conterm), saves the exception\nvectors $8-$3c,
; $14 and $c0-$d8, installs the runtime exception handlers (unless option bit 0) and the\ndivide-by-zero handler, then
; enables interrupts.
;------------------------------------------------------------------------------
init_save_vectors:
	move.l	a6,basepage(a5)
	move.l	$44e.w,screen_base_start(a5)                 ; _v_bas_ad
	move.b	$484.w,saved_conterm(a5)                 ; conterm
	bset	#$3,$484.w                      ; conterm, conterm bit 3: Bconin returns the shift state
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#13,d0
.l00614:
	move.l	(a0)+,(a1)+
	dbra	d0,.l00614
	lea	xbra_old_divzero_vector(pc),a0
	move.l	$14.w,(a0)
	lea	$c0.w,a0
	moveq	#6,d0
.l00628:
	move.l	(a0)+,(a1)+
	dbra	d0,.l00628
	btst	#$0,option_flags(a5)
	bne.s	.l00644
	lea	$8.w,a0                         ; bus error vector
	lea	exception_handler_offsets(pc),a2
	moveq	#13,d0
	bsr.w	offsets_to_addresses
.l00644:
	lea	divzero_handler(pc),a0
	move.l	a0,$14.w
	movea.l	program_data(a5),a3
	move.l	#$1000,stack_size(a5)
	move.l	#$10000,memory_reserve(a5)
	move.w	#$2300,sr

;------------------------------------------------------------------------------
; appl_init (ap_id to $3ac(a5)), graf_handle (handle to $3dc(a5)), graf_mouse(ARROW).
; Piece $150 of the library (needs mod_1c4)
;------------------------------------------------------------------------------
init_aes:
	moveq	#1,d0
	move.l	d0,$3c8(a5)
	clr.l	$3cc(a5)
	moveq	#10,d0
	bsr.w	aes_call                        ; appl_init
	move.w	aes_intout(a5),ap_id(a5)
	moveq	#5,d0
	move.l	d0,$3c8(a5)
	clr.l	$3cc(a5)
	moveq	#77,d0
	bsr.w	aes_call                        ; graf_handle
	move.w	aes_intout(a5),$78e(a5)
	move.w	aes_intout(a5),vdi_handle(a5)
	moveq	#1,d0
	lea	$3c8(a5),a0
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	clr.w	(a0)+
	clr.w	aes_intin(a5)
	moveq	#78,d0
	bsr.w	aes_call                        ; graf_mouse(ARROW)
	st	aes_initialised(a5)

;------------------------------------------------------------------------------
; Calls mod_1e5 (screen set-up), then continues the start-up.
; Piece $151 of the library (needs mod_1e5, mod_1f8)
;------------------------------------------------------------------------------
init_screen_state:
	bsr.w	vdi_open_workstation

;------------------------------------------------------------------------------
; Continues the start-up (calls mod_140_part16).
;------------------------------------------------------------------------------
init_runtime_3:
	bsr.w	alloc_stack_and_strings

;------------------------------------------------------------------------------
; Start-up: increments vblsem, then continues.
; Piece $145 of the library (needs mod_155)
;------------------------------------------------------------------------------
init_vblsem:
	addq.w	#1,$452.w                       ; vblsem

;------------------------------------------------------------------------------
; Start-up: counts the mouse as hidden once more ($328(a5)) (followed by Line-A show/hide mouse words).
;------------------------------------------------------------------------------
init_mouse_hidden:
	addq.w	#1,$328(a5)
	dc.w	$a009                           ; Line-A Show mouse
	dc.w	$a00a                           ; Line-A Hide mouse

;------------------------------------------------------------------------------
; Unless option bit 7 or the program header says otherwise, opens OM-BASIC.INF and reads $286 bytes of
; settings\n(function key strings etc.) to $8f4(a5).
; Piece $13f of the library (needs rt_mouseon)
;------------------------------------------------------------------------------
load_om_basic_inf:
	btst	#$7,option_flags(a5)
	bne.s	install_etv_term_and_start
	movea.l	program_data(a5),a0
	tst.b	$2c(a0)
	bmi.s	install_etv_term_and_start
	clr.w	-(sp)
	pea	om_basic_inf_name(pc)
	move.w	#$3d,-(sp)                      ; Fopen OM-BASIC.INF
	bsr.w	rt_gemdos
	addq.l	#8,sp
	bmi.s	install_etv_term_and_start
	move.w	d0,d6
	pea	country_mode(a5)
	pea	$286.w
	move.w	d6,-(sp)
	move.w	#$3f,-(sp)                      ; Fread $286 bytes
	bsr.w	rt_gemdos
	subq.w	#1,(sp)
	bsr.w	rt_gemdos                       ; Fclose
	lea	$c(sp),sp

;------------------------------------------------------------------------------
; Installs the etv_term hook, runs CLEAR, enables events and starts the compiled program.
;------------------------------------------------------------------------------
install_etv_term_and_start:
	lea	xbra_old_vector(pc),a0
	move.l	$408.w,(a0)                     ; etv_term
	lea	xbra_vector_handler(pc),a0
	move.l	a0,$408.w                       ; etv_term
	bsr.w	rt_clear
	movea.l	program_data(a5),a0

;------------------------------------------------------------------------------
; Enables events ($84(a5) = 0) and runs pending ones.
;------------------------------------------------------------------------------
start_enable_events:
	sf	events_disabled(a5)
	bsr.w	check_pending_events

;------------------------------------------------------------------------------
; Stores a5 in the program header (+$3c) and jumps to the program code (header+$30).
;------------------------------------------------------------------------------
start_program_code:
	move.l	a5,$3c(a0)
	jmp	$30(a0)

;------------------------------------------------------------------------------
; Joystick packet handler (joyvec): copies the two joystick state bytes to dat_052f0.
;------------------------------------------------------------------------------
joystick_hook:
	lea	mouse_delta(pc),a1
	addq.l	#1,a0
	move.b	(a0)+,(a1)+
	move.b	(a0),(a1)
	rts
	dc.b	'XBRAOMBA'

; The previous etv_critic vector (after an XBRA 'OMBA' header).
old_etv_critic:
	dc.w	$0000,$0000

; Critical-error (etv_critic) hook: if the mouse is hidden, shows it while the old handler (the alert) runs\nand
; restores the hide count afterwards; else chains to the old handler.
critic_handler:
	dc.w	$48e7,$80e6
	lea	a5_base(pc),a5
	movea.l	linea_mouse_ptr(a5),a1
	addq.l	#4,a1
	move.w	(a1),d0
	beq.s	critic_chain_old
	move.l	d0,-(sp)
	move.w	#$1,(a1)
	dc.w	$a009                           ; Line-A Show mouse
	move.l	$20(sp),-(sp)
	lea	a5_base(pc),a5
	bsr.s	call_old_critic
	addq.l	#4,sp
	dc.w	$a00a                           ; Line-A Hide mouse
	lea	a5_base(pc),a5
	addq.l	#2,sp
	movea.l	linea_mouse_ptr(a5),a1
	move.w	(sp)+,4(a1)
	movem.l	(sp)+,d0/a0-a2/a5
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Jumps to the old etv_critic handler.
;------------------------------------------------------------------------------
call_old_critic:
	movea.l	old_etv_critic(pc),a1
	jmp	(a1)

;------------------------------------------------------------------------------
; Restores the registers and continues in the old etv_critic handler.
;------------------------------------------------------------------------------
critic_chain_old:
	movem.l	(sp)+,d0/a0-a2/a5
	move.l	old_etv_critic(pc),(sp)
	rts

;------------------------------------------------------------------------------
; Start-up: allocates the stack ($dc(a5) bytes, or the size from the header's BRA block) and the string area\n(the size
; from the header, or all free memory minus $e0(a5), at least $1000 bytes); sp = new stack. Out of memory -> mod_1e6.
;------------------------------------------------------------------------------
alloc_stack_and_strings:
	movea.l	(sp)+,a4
	movea.l	program_data(a5),a3
	lea	$30(a3),a1
	move.l	a1,d4
	cmpi.b	#$60,(a1)                       ; $60 = BRA: the header holds stack/string sizes
	bne.s	.l007da
	move.l	6(a1),d0
	addq.l	#1,d0
	andi.w	#$fffe,d0
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	addq.l	#4,a3
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	move.l	a1,d5
	sub.l	d4,d5
	tst.l	d0
	beq.s	.l007da
	move.l	d0,stack_size(a5)
	move.l	a1,stack_block(a5)
	adda.l	d0,a1
	movea.l	a1,a3
	bra.s	.l007fc
.l007da:
	move.l	stack_size(a5),d0
	addq.l	#1,d0
	andi.w	#$fffe,d0
	move.l	d0,stack_size(a5)
	movea.l	d0,a3
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc, Malloc stack
	tst.l	d0
	ble.s	out_of_memory_at_start
	move.l	d0,stack_block(a5)
	adda.l	d0,a3
.l007fc:
	movea.l	d4,a1
	cmpi.b	#$60,(a1)
	bne.s	.l00822
	move.l	2(a1),d0
	tst.l	d0
	beq.s	.l00822
	addq.l	#1,d0
	andi.w	#$fffe,d0
	move.l	d0,string_area_size(a5)
	adda.l	d5,a1
	adda.l	stack_size(a5),a1
	move.l	a1,string_area(a5)
	bra.s	.l0085e
.l00822:
	clr.l	(sp)
	subq.l	#1,(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc, Malloc(-1): free memory
	tst.l	d0
	ble.s	out_of_memory_at_start
	move.l	memory_reserve(a5),d1
	addq.l	#1,d1
	andi.w	#$fffe,d1
	move.l	d1,memory_reserve(a5)
	sub.l	d1,d0
	move.l	#$1000,d1
	cmp.l	d1,d0
	bmi.s	out_of_memory_at_start
	move.l	d0,(sp)
	move.l	d0,string_area_size(a5)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc, Malloc string area
	tst.l	d0
	ble.s	out_of_memory_at_start
	move.l	d0,string_area(a5)
.l0085e:
	movea.l	a3,sp
	jmp	(a4)

;------------------------------------------------------------------------------
; Not enough memory at start-up: goes to mod_1e6.
;------------------------------------------------------------------------------
out_of_memory_at_start:
	bra.w	err_malloc

;------------------------------------------------------------------------------
; Mallocs a block of header size + code/data sizes, copies the 48-byte program header into it and makes $d4(a5) point to
; it.\nOut: d0 = size without the header.
;------------------------------------------------------------------------------
copy_program_header:
	movea.l	program_data(a5),a3
	moveq	#48,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	add.l	(a3)+,d0
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	addq.l	#2,sp
	move.l	(sp)+,d1
	tst.l	d0
	beq.s	out_of_memory_at_start
	movea.l	program_data(a5),a0
	movea.l	d0,a1
	moveq	#11,d2
.l0088c:
	move.l	(a0)+,(a1)+
	dbra	d2,.l0088c
	move.l	d0,program_data(a5)
	move.l	d1,d0
	moveq	#48,d1
	sub.l	d1,d0
	rts

;------------------------------------------------------------------------------
; Sets $4c(a5) (start of the program's variables) = program header + $30 + the three segment sizes.
;------------------------------------------------------------------------------
set_var_base:
	movea.l	program_data(a5),a3
	lea	$30(a3),a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	adda.l	(a3)+,a1
	move.l	a1,d0
	move.l	d0,var_base(a5)
	rts

;------------------------------------------------------------------------------
; Mfree of the program block $d4(a5), then Mshrink of the own TPA to the text segment.
; Piece $154 of the library
;------------------------------------------------------------------------------
free_program_block:
	move.l	var_base(a5),-(sp)
	move.w	#$49,-(sp)
	move.l	program_data(a5),2(sp)
	trap	#1                              ; GEMDOS
	addq.l	#6,sp
	movea.l	basepage(a5),a0
	move.l	8(a0),d0
	add.l	$c(a0),d0
	sub.l	a0,d0
	move.l	d0,-(sp)
	move.l	a0,-(sp)
	move.l	#$4a0000,-(sp)
	trap	#1                              ; Mshrink
	lea	$c(sp),sp
	rts

;------------------------------------------------------------------------------
; Mfree of the string area $e4(a5) and the stack block $d8(a5) (sp moved into the variable area first).
;------------------------------------------------------------------------------
free_stack_and_strings:
	movea.l	(sp)+,a3
	lea	$892(a5),sp
	move.l	string_area(a5),-(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	move.l	stack_block(a5),(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	addq.l	#8,sp
	jmp	(a3)

; XBRA block of the library's vector handler: 'XBRA', the id 'OMBA', then the previous vector.
xbra_id_omba:
	dc.b	'XBRAOMBA'
xbra_old_vector:
	dc.w	$0000,$0000

; The vector handler (kept as data words where it is not traced): passes on to the previous vector unless the call is
; the library's.
xbra_vector_handler:
	dc.w	$2f0d,$2078,$04f2,$2268,$0028,$0c68,$0102,$0002
	bcc.s	.l00934
	lea	$602c.w,a1
	move.w	$1c(a1),d0
	lsr.w	#1,d0
	subq.w	#4,d0
	bne.s	.l00934
	adda.w	#$2710,a1
.l00934:
	lea	a5_base(pc),a5
	movea.l	basepage(a5),a0
	cmpa.l	(a1),a0
	bne.s	.l00942
	bsr.s	restore_system_vectors
.l00942:
	movea.l	xbra_old_vector(pc),a0
	movea.l	(sp)+,a5
	jmp	(a0)

;------------------------------------------------------------------------------
; Restores etv_term, MFP, the screen address, the joystick vector, the exception vectors, Timer C, ikbdsys,\nconterm and
; etv_critic.
;------------------------------------------------------------------------------
restore_system_vectors:
	move.l	xbra_old_vector(pc),$408.w      ; etv_term
	bclr	#$6,$fffffa11.w                 ; MFP ISRB
	move.l	screen_base_start(a5),$44e.w                 ; _v_bas_ad
	movem.l	joyvec_slot(a5),a0-a1
	move.l	a1,(a0)

;------------------------------------------------------------------------------
; Restores the exception vectors $8-$3c, $14 and $c0-$d8 saved at start-up.
;------------------------------------------------------------------------------
restore_exception_vectors:
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#13,d0
.l0096e:
	move.l	(a1)+,(a0)+
	dbra	d0,.l0096e
	move.l	xbra_old_divzero_vector(pc),$14.w
	lea	$c0.w,a0
	moveq	#6,d0
.l00980:
	move.l	(a1)+,(a0)+
	dbra	d0,.l00980

;------------------------------------------------------------------------------
; Disables interrupts and restores Timer C, ikbdsys, conterm and etv_critic.
; Piece $155 of the library
;------------------------------------------------------------------------------
restore_timer_c:
	move.w	#$2700,sr

;------------------------------------------------------------------------------
; Restores the old Timer C vector.
;------------------------------------------------------------------------------
restore_timer_c_vector:
	move.l	old_timer_c_vector(pc),$114.w

;------------------------------------------------------------------------------
; Restores the old ikbdsys vector.
;------------------------------------------------------------------------------
restore_ikbdsys:
	move.w	#$22,-(sp)
	trap	#14                             ; Kbdvbase
	addq.l	#2,sp
	movea.l	d0,a0
	move.l	old_ikbdsys_vector(pc),$20(a0)

;------------------------------------------------------------------------------
; Restores conterm and etv_critic.
;------------------------------------------------------------------------------
restore_conterm_critic:
	move.b	saved_conterm(a5),$484.w                 ; conterm
	move.l	old_etv_critic(pc),$404.w       ; etv_critic

;------------------------------------------------------------------------------
; IPL 3 and return.
;------------------------------------------------------------------------------
enable_interrupts_rts:
	move.w	#$2300,sr
	rts

;------------------------------------------------------------------------------
; End of program: disables events, closes all channels, restores the screen and calls appl_exit if the AES was
; used,\nthen returns to the start-up code.
;------------------------------------------------------------------------------
end_program_cleanup:
	st	events_disabled(a5)
	moveq	#0,d0
	bsr.w	rt_close

;------------------------------------------------------------------------------
; Skips the screen restore / appl_exit when the AES was not initialised ($779(a5)).
;------------------------------------------------------------------------------
exit_check_aes:
	tst.b	aes_initialised(a5)
	beq.s	restore_usp_on_exit

;------------------------------------------------------------------------------
; Calls mod_1f8 (screen restore).
;------------------------------------------------------------------------------
exit_restore_screen:
	bsr.w	vdi_close_workstation

;------------------------------------------------------------------------------
; appl_exit.
;------------------------------------------------------------------------------
exit_appl_exit:
	clr.l	$3c8(a5)
	clr.l	$3cc(a5)
	moveq	#19,d0
	bsr.w	aes_call

;------------------------------------------------------------------------------
; Restores the user stack pointer saved at start-up, then returns to the start-up code.
;------------------------------------------------------------------------------
restore_usp_on_exit:
	movea.l	$cc(a5),a0
	move.l	a0,usp

;------------------------------------------------------------------------------
; Returns to the address saved by init_runtime ($ec(a5)).
;------------------------------------------------------------------------------
return_to_startup:
	move.l	init_return_address(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; Relocates the program code using its GEMDOS-style relocation table (first long offset, then byte steps,\n1 = skip 254
; bytes).
;------------------------------------------------------------------------------
relocate_program:
	movea.l	program_data(a5),a0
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
	bra.s	relocate_next

;------------------------------------------------------------------------------
; Loop of relocate_program.
;------------------------------------------------------------------------------
relocate_loop:
	move.b	(a2)+,d2
	bne.s	.l00a0e
	adda.w	#$1fe,a1
	subq.w	#1,d0
	bne.s	relocate_loop
	bra.s	relocate_done
.l00a0e:
	adda.l	d2,a1
	adda.l	d2,a1
	add.l	d1,(a1)

;------------------------------------------------------------------------------
; Counts down the relocation table bytes.
;------------------------------------------------------------------------------
relocate_next:
	subq.w	#1,d0

;------------------------------------------------------------------------------
; Jump table entry that lands inside relocate_program's loop (bne/rts): when copied over jt_1388 by\nsignal_event it is
; the patch that makes the next statement run the pending events.
; jsr $1384(a5): not a routine: template slot copied over $1388 when an event is pending; its bra.w lands on the 'lea
; jt_1388(pc),a0' before rt_between_statements_events
;------------------------------------------------------------------------------
rt_event_hook_template:
	bne.s	relocate_loop

;------------------------------------------------------------------------------
; End of relocate_program.
;------------------------------------------------------------------------------
relocate_done:
	rts
	lea	jt_1388(pc),a0

;------------------------------------------------------------------------------
; Entry patched into jt_1388 when an event is pending: restores the original jt_1388 entry (held at jt_1380 =
; -8(a0))\nand runs the pending events, then continues as rt_between_statements.
; jsr $1380(a5): patched-in statement hook: restores slot $1388 from slot $1380 (a0 -> jt_1388), runs the pending events
; (ON ... handlers), then continues as rt_between_statements
;------------------------------------------------------------------------------
rt_between_statements_events:
	move.l	-$8(a0),(a0)
	bsr.w	check_pending_events_sr

;------------------------------------------------------------------------------
; Between statements: notes the statement's address ($64(a5)) and stack pointer ($8e(a5)) for errors and RESUME.
; jsr $1388(a5): called between statements (multitasking, TRON): records the statement address and sp for errors/RESUME;
; patched to run pending events
;------------------------------------------------------------------------------
rt_between_statements:
	movea.l	(sp)+,a0
	move.l	sp,statement_sp(a5)
	move.l	a0,statement_pc(a5)
	jmp	(a0)

;------------------------------------------------------------------------------
; CLEAR: closes all channels, frees all Malloc'ed blocks, resets the event handlers and clears all variables.
; jsr $138c(a5): CLEAR: closes all channels, frees MEMORY blocks, resets sprites/screen/event handlers, clears all
; variables and the string area, RESTORE
;------------------------------------------------------------------------------
rt_clear:
	lea	using_format_buffer(a5),a0
	move.l	a0,using_buffer_ptr(a5)
	st	events_disabled(a5)
	moveq	#0,d0
	bsr.w	rt_close

;------------------------------------------------------------------------------
; Frees every block on the list of Malloc'ed blocks $356(a5) (linked through their first long).
; Piece $156 of the library (needs rt_mouseon, mod_174)
;------------------------------------------------------------------------------
clear_free_blocks:
	move.l	malloc_list(a5),d0
	beq.s	clear_reset_state
	movea.l	d0,a0
	move.l	(a0),malloc_list(a5)
	move.l	d0,-(sp)
	move.w	#$49,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bra.s	clear_free_blocks

;------------------------------------------------------------------------------
; Resets ON KEY/TIMER/HELP/MOUSE/break handlers, sets the memory pointers (program, variables, string heap,\nstack
; limits) from the program header, clears all variables (doubles, singles, integers, strings) and\nthe ON ERROR target,
; enables events.
; Piece $157 of the library (needs rt_single_to_long, rt_print_char, rt_volume, mod_162, rt_using, rt_def_sprite_word_e,
; mod_161, mod_17d)
;------------------------------------------------------------------------------
clear_reset_state:
	clr.w	using_flag(a5)
	sf	in_error_handler(a5)
	clr.l	on_error_target(a5)
	clr.l	on_key_handler(a5)
	clr.l	on_help_handler(a5)
	clr.l	on_timer_handler(a5)
	clr.l	on_mousebut_handler(a5)
	clr.l	common_size(a5)
	tst.b	keep_common(a5)
	bne.s	clear_set_pointers
	clr.l	temp_string_reserve(a5)

;------------------------------------------------------------------------------
; Part of clear_reset_state: sets $40-$50 (program segments), the string heap pointers and the stack limits.
;------------------------------------------------------------------------------
clear_set_pointers:
	sf	coord_transform(a5)
	st	rad_mode(a5)
	movea.l	program_data(a5),a0
	movea.l	a0,a1
	lea	$30(a1),a2
	move.l	a2,program_code(a5)
	adda.l	(a1)+,a2
	move.l	a2,program_data_start(a5)
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	move.l	a2,program_end(a5)
	movea.l	var_base(a5),a2
	addq.l	#4,a1
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	adda.l	(a1)+,a2
	move.l	a2,$50(a5)
	movea.l	string_area(a5),a2
	move.l	a2,$86(a5)
	move.l	a2,string_heap_ptr(a5)
	move.l	a2,string_heap_ptr_2(a5)
	move.l	a2,string_heap_top(a5)
	adda.l	string_area_size(a5),a2
	subq.l	#2,a2
	move.l	a2,string_area_end(a5)
	suba.l	temp_string_reserve(a5),a2

;------------------------------------------------------------------------------
; Part of clear_reset_state: string temporaries, stack limits, then clears the variables by type.
;------------------------------------------------------------------------------
clear_set_stack_and_vars:
	move.l	a2,temp_string_ptr(a5)
	move.l	a2,temp_string_base(a5)
	movea.l	stack_block(a5),a2
	lea	$400(a2),a3
	move.l	a3,stack_limit(a5)
	adda.l	stack_size(a5),a2
	move.l	a2,stack_top(a5)
	subq.l	#4,a2
	move.l	a2,stack_top_minus_4(a5)
	movea.l	var_base(a5),a6
	movea.l	a6,a3
	move.l	#$8000,d3
	adda.l	d3,a6
	moveq	#0,d1
	adda.w	#$10,a0
	move.l	(a0)+,d0
	divu.w	#$a,d0
	bra.s	.l00b26
.l00b20:
	move.w	d3,(a3)+                        ; double: $8000 0 0 = zero
	move.l	d1,(a3)+
	move.l	d1,(a3)+
.l00b26:
	dbra	d0,.l00b20
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00b36
.l00b32:
	move.w	d3,(a3)+                        ; single: $8000 0 = zero
	move.l	d1,(a3)+
.l00b36:
	dbra	d0,.l00b32
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00b42
	move.w	d1,(a3)+
.l00b42:
	lsr.l	#1,d0
	bcc.s	.l00b4c
	bra.s	.l00b4a
.l00b48:
	move.l	d1,(a3)+
.l00b4a:
	move.l	d1,(a3)+
.l00b4c:
	dbra	d0,.l00b48
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00b5c
.l00b58:
	move.l	a5,(a3)+                        ; string: address a5 (empty), length 0
	move.w	d1,(a3)+
.l00b5c:
	dbra	d0,.l00b58
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00b68
	move.w	d1,(a3)+
.l00b68:
	lsr.l	#1,d0
	bcc.s	.l00b72
	bra.s	.l00b70
.l00b6e:
	move.l	d1,(a3)+
.l00b70:
	move.l	d1,(a3)+
.l00b72:
	dbra	d0,.l00b6e
	suba.l	a0,a0
	bsr.w	rt_restore

;------------------------------------------------------------------------------
; Enables events and runs pending ones.
;------------------------------------------------------------------------------
clear_enable_events:
	sf	events_disabled(a5)
	bsr.w	check_pending_events

;------------------------------------------------------------------------------
; Pops the return address, sets sp to the stack top $7c(a5), calls the program and then ends it (mod_140_part27).
;------------------------------------------------------------------------------
run_program:
	movea.l	(sp)+,a0
	movea.l	stack_top(a5),sp
	jsr	(a0)
	bra.w	err_return_without_gosub

;------------------------------------------------------------------------------
; Double to long (d0/d1/d4 -> d0): shares the code of rt_single_to_long, d4 gives the rounding.
; jsr $1394(a5): double d0/d1/d4 to long d0 (rounded); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_to_long:
	nop

;------------------------------------------------------------------------------
; Single (d0 mantissa, d1 = exponent*2 + sign bit) to long d0, rounding; overflow raises the overflow error (mod_159).
; jsr $1398(a5): single d0/d1 (d1 = exponent*2 + sign) to long d0 (rounded); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_to_long:
	move.l	d6,-(sp)
	asr.w	#1,d1
	bmi.s	to_long_zero
	bcs.s	.l00bae
	moveq	#32,d6
	sub.w	d1,d6
	beq.s	to_long_overflow
	bcs.s	to_long_overflow
	moveq	#0,d1
	lsr.l	d6,d0
	addx.l	d1,d0
	bmi.s	to_long_overflow
	move.l	(sp)+,d6
	rts
.l00bae:
	subi.w	#$20,d1
	beq.s	.l00bc4
	bcc.s	to_long_overflow
	neg.w	d1
	moveq	#0,d6
	lsr.l	d1,d0
	addx.l	d6,d0
	neg.l	d0
	move.l	(sp)+,d6
	rts
.l00bc4:
	cmpi.l	#$80000000,d0
	bne.s	to_long_overflow
	move.l	a0,-(sp)
	movea.l	8(sp),a0
	move.w	-(a0),d6
	movea.l	(sp)+,a0
	cmpi.w	#$1398,d6                       ; was the caller rt_single_to_long?
	beq.s	to_long_min
	tst.l	d4
	bmi.s	to_long_overflow

;------------------------------------------------------------------------------
; Restores d6 and returns.
; Piece $158 of the library (needs mod_159)
;------------------------------------------------------------------------------
to_long_exit:
	move.l	(sp)+,d6
	rts

;------------------------------------------------------------------------------
; Value below 1: result 0.
;------------------------------------------------------------------------------
to_long_zero:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Result $80000000 accepted (only for the exact single value).
;------------------------------------------------------------------------------
to_long_min:
	movem.l	(sp)+,d6
	rts

;------------------------------------------------------------------------------
; Overflow: goes to mod_159.
;------------------------------------------------------------------------------
to_long_overflow:
	bra.w	err_overflow

;------------------------------------------------------------------------------
; Double to single: rounds the mantissa d0 with the top bit of d4 (overflow -> mod_159).
; jsr $139c(a5): double d0/d1/d4 to single d0/d1, rounding with the top bit of d4; overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_to_single:
	tst.l	d4
	bpl.s	.l00c00
	addq.l	#1,d0
	bmi.s	.l00c00
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l00c00:
	rts

;------------------------------------------------------------------------------
; Long d0 to single (d0 = normalised mantissa, d1 = exponent*2 + sign; zero = d1 $8000).
; jsr $13a0(a5): long d0 to single d0/d1 (normalised mantissa, d1 = exponent*2 + sign; 0 -> d1 = $8000)
;------------------------------------------------------------------------------
rt_long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.s	.l00c2a
	bpl.s	.l00c10
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l00c28
.l00c10:
	cmpi.l	#$8000,d0
	bcc.s	.l00c1e
	subi.w	#$20,d1
	swap	d0
.l00c1e:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l00c1e
	subq.w	#1,d1
.l00c28:
	rts
.l00c2a:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; REPEAT / WHILE: nothing to do (rts).
; jsr $13a4(a5): REPEAT/WHILE marker: does nothing (rts)
;------------------------------------------------------------------------------
rt_repeat:
	rts

;------------------------------------------------------------------------------
; PRINT of a long d0 (STR$ then printed, no separator).
; jsr $13a8(a5): PRINT of a long d0 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_long:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; PRINT of a long d0 followed by a comma (TAB).
; jsr $13ac(a5): PRINT of a long d0 followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_long_comma:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; PRINT of a long d0 followed by a new line.
; jsr $13b0(a5): PRINT of a long d0 followed by a new line
;------------------------------------------------------------------------------
rt_print_long_newline:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_long
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; ASC(a2's string) from position d0: d0 = the code of the character (0 if past the end). Handles strings\nthat live in a
; channel's FIELD buffer (marked by a negative byte at -4).
; jsr $13b4(a5): ASC/MID$ byte of the string variable a2 at position d0 (1-based): d0 = character code, 0 past the end;
; handles FIELD strings
;------------------------------------------------------------------------------
rt_asc:
	move.w	d1,-(sp)
	move.w	4(a2),d1
	sub.w	d0,d1
	bcs.s	.l00c9a
	movea.l	(a2),a2
	tst.b	-$4(a2)
	bmi.s	.l00c7e
	adda.w	d0,a2
	moveq	#0,d0
	move.b	-(a2),d0
	move.w	(sp)+,d1
	rts
.l00c7e:
	move.w	(a2)+,d1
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
.l00c9a:
	moveq	#0,d0
	move.w	(sp)+,d1
	rts

;------------------------------------------------------------------------------
; DATA block: stores the address after the call (the data) as the READ pointer $34a(a5) and returns to the\ncaller of
; the data block (RESTORE calls the block).
; jsr $13b8(a5): DATA block: pops the return address (the data after the jsr) into the READ pointer and returns to the
; caller's caller (RESTORE calls the block)
;------------------------------------------------------------------------------
rt_data:
	move.l	(sp)+,data_pointer(a5)
	rts

;------------------------------------------------------------------------------
; BITBLT screen -> memory: source MFDB $7a0(a5) = screen, destination MFDB $7b4(a5) = a1 (planes from Line-A),\nd0 =
; mode, d2/d3/d4/d5 = positions and size. No clipping.
; jsr $13bc(a5): BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
;------------------------------------------------------------------------------
rt_bitblt_screen_to_mem:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	mfdb_screen(a5),a2
	lea	mfdb_memory(a5),a3
	movea.l	linea_base(a5),a0
	move.w	(a0),$c(a3)
	clr.w	$a(a3)
	st	-(sp)
	suba.l	a0,a0
	bra.s	bitblt_common

;------------------------------------------------------------------------------
; BITBLT memory -> screen: source MFDB = a0, destination = screen; clipped to the CLIP rectangle when on.
; jsr $13c0(a5): BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when
; on
;------------------------------------------------------------------------------
rt_bitblt_mem_to_screen:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	mfdb_memory(a5),a2
	lea	mfdb_screen(a5),a3
	movea.l	linea_base(a5),a1
	move.w	(a1),$c(a2)
	clr.w	$a(a2)
	suba.l	a1,a1
	sf	-(sp)

;------------------------------------------------------------------------------
; Common part of BITBLT: fills the MFDBs, clips the rectangles (and to the CLIP area $31e-$324(a5) if $31d(a5)),\nthen
; calls vro_cpyfm (VDI 109) with the mode d0.
; Piece $15a of the library (needs mod_1f9)
;------------------------------------------------------------------------------
bitblt_common:
	move.l	a0,(a2)
	move.l	a1,(a3)
	move.w	d0,vdi_intin(a5)
	lea	$7ba(a5),a0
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
	bcs.s	.l00d14
	move.w	d6,d2
.l00d14:
	cmp.w	d7,d3
	bcs.s	.l00d1a
	move.w	d7,d3
.l00d1a:
	subq.w	#1,d2
	subq.w	#1,d3
	move.w	d2,d6
	move.w	d3,d7
	add.w	d0,d2
	add.w	d1,d3
	add.w	d4,d6
	add.w	d5,d7
	tst.w	d0
	bpl.s	.l00d32
	sub.w	d0,d4
	clr.w	d0
.l00d32:
	tst.w	d1
	bpl.s	.l00d3a
	sub.w	d1,d5
	clr.w	d1
.l00d3a:
	tst.w	d4
	bpl.s	.l00d42
	sub.w	d4,d0
	clr.w	d4
.l00d42:
	tst.w	d5
	bpl.s	.l00d4a
	sub.w	d5,d1
	clr.w	d5
.l00d4a:
	tst.b	(sp)+
	bne.s	.l00d80
	tst.b	clip_on(a5)
	beq.s	.l00d80
	lea	$324(a5),a1
	cmp.w	(a1),d7
	blt.s	.l00d62
	sub.w	(a1),d7
	sub.w	d7,d3
	move.w	(a1),d7
.l00d62:
	cmp.w	-(a1),d6
	blt.s	.l00d6c
	sub.w	(a1),d6
	sub.w	d6,d2
	move.w	(a1),d6
.l00d6c:
	cmp.w	-(a1),d5
	bgt.s	.l00d76
	sub.w	(a1),d5
	sub.w	d5,d1
	move.w	(a1),d5
.l00d76:
	cmp.w	-(a1),d4
	bgt.s	.l00d80
	sub.w	(a1),d4
	sub.w	d4,d0
	move.w	(a1),d4
.l00d80:
	cmp.w	d0,d2
	blt.s	.l00d86
	cmp.w	d1,d3
.l00d86:
	blt.s	.l00da6
	movem.l	a2-a3,$3de(a5)
	move.l	#$6d0004,vdi_contrl(a5)               ; vro_cpyfm: opcode 109, 4 points, 1 intin
	move.w	#$1,$3d6(a5)
	movem.w	d0-d7,work_buffer(a5)
	bsr.w	vdi_call
.l00da6:
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; Double operation (probably the addition) via sub_06f30 (as used by NEXT of a double), preserving d2-d3/d5-d7.
; jsr $13c4(a5): double + 1: d0/d1/d4 = d0/d1/d4 + 1 (keeps d2-d3/d5-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_inc:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_inc_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; Double operation (probably the subtraction) via sub_06fa6, preserving d2-d3/d5-d7.
; jsr $13c8(a5): double - 1: d0/d1/d4 = d0/d1/d4 - 1 (keeps d2-d3/d5-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_dec:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_dec_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; Single operation via sub_06e94 (the single addition, also used by NEXT), preserving d2-d7.
; jsr $13cc(a5): single + 1: d0/d1 = d0/d1 + 1 (keeps d2-d7)
;------------------------------------------------------------------------------
rt_single_inc:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_inc_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; Single operation via sub_06ee4 (probably the subtraction), preserving d2-d7.
; jsr $13d0(a5): single - 1: d0/d1 = d0/d1 - 1 (keeps d2-d7)
;------------------------------------------------------------------------------
rt_single_dec:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_dec_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; FOR: mod_15f (preserving d4-d7).
; jsr $13d4(a5): single addition d0/d1 = d0/d1 + d2/d3 (keeps d4-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_add:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_add_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; FOR: mod_160 (preserving d6-d7).
; jsr $13d8(a5): double addition d0/d1/d4 = d0/d1/d4 + d2/d3/d5 (keeps d6-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_double_add:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_add_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; String concatenation: new temporary string = string d2 (length d3) + string d0 (length d1); out d0/d1 (a0 used).\nToo
; long -> mod_161.
; jsr $13dc(a5): string concatenation: new temporary = string d2/d3 (left) + string d0/d1; out d0/d1; too long -> ERROR
; 15
;------------------------------------------------------------------------------
rt_string_concat:
	movem.l	d4-d5/a0-a1,-(sp)
	move.w	d1,d5
	move.l	d0,d4
	add.w	d3,d1
	bvs.w	err_string_too_long
	bsr.w	str_alloc
	movea.l	d2,a1
	lsr.w	#1,d3
	bcc.s	.l00e1a
	move.b	(a1)+,(a0)+
.l00e1a:
	lsr.w	#1,d3
	bcc.s	.l00e28
	bra.s	.l00e24
.l00e20:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e24:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e28:
	dbra	d3,.l00e20
	movea.l	d4,a1
	lsr.w	#1,d5
	bcc.s	.l00e34
	move.b	(a1)+,(a0)+
.l00e34:
	lsr.w	#1,d5
	bcc.s	.l00e42
	bra.s	.l00e3e
.l00e3a:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e3e:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e42:
	dbra	d5,.l00e3a
	movem.l	(sp)+,d4-d5/a0-a1
	rts

;------------------------------------------------------------------------------
; PRINT of the string d0 (address), d1 (length) on the current output.
; jsr $13e0(a5): PRINT of the string d0 (address)/d1 (length) on the current output, no separator
;------------------------------------------------------------------------------
rt_print_string:
	move.l	a0,-(sp)
	movea.l	d0,a0
	bsr.s	print_chars
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; Loop of print_chars: outputs the byte (a0)+.
; Piece $163 of the library (needs mod_164)
;------------------------------------------------------------------------------
print_chars_loop:
	move.b	(a0)+,d0
	bsr.s	print_char

;------------------------------------------------------------------------------
; Outputs d1 characters from a0 (via mod_166).
;------------------------------------------------------------------------------
print_chars:
	dbra	d1,print_chars_loop
	rts

;------------------------------------------------------------------------------
; PRINT of the string d0/d1 followed by a comma (TAB character).
; jsr $13e4(a5): PRINT of the string d0/d1 followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_string_comma:
	bsr.s	rt_print_string
	moveq	#9,d0

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output channel (mod_166).
; Piece $164 of the library (needs mod_166)
;------------------------------------------------------------------------------
print_char:
	bra.w	output_char

;------------------------------------------------------------------------------
; PRINT of the string d0/d1 followed by a new line.
; jsr $13e8(a5): PRINT of the string d0/d1 followed by a new line (CR LF)
;------------------------------------------------------------------------------
rt_print_string_newline:
	bsr.s	rt_print_string

;------------------------------------------------------------------------------
; Outputs CR, LF (d0 preserved).
; Piece $165 of the library (needs mod_166)
;------------------------------------------------------------------------------
print_newline:
	move.l	d0,-(sp)
	moveq	#13,d0
	bsr.w	output_char
	moveq	#10,d0
	bsr.w	output_char
	move.l	(sp)+,d0
	rts

;------------------------------------------------------------------------------
; Reads the string constant that follows the call (length byte, text, padded to even): out d0 = address,\nd1 = length;
; returns behind the constant.
; jsr $13ec(a5): string constant after the call (length byte, text, padded to even): out d0 = address, d1 = length;
; returns past it
;------------------------------------------------------------------------------
rt_string_constant:
	move.l	a0,-(sp)
	movea.l	4(sp),a0
	moveq	#0,d1
	move.b	(a0)+,d1
	move.l	a0,d0
	adda.l	d1,a0
	btst	#$0,d1
	bne.s	.l00e92
	addq.l	#1,a0
.l00e92:
	move.l	a0,4(sp)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; DIM: creates (or re-creates) the array whose descriptor is at d0(a6); d1 = number of dimensions, d2 = element
; size\n(high word: type), bounds on the stack. Moves the arrays above it, updates the string back-pointers and
; the\nchannel buffers, then fills the elements with zero / empty strings.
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
	bne.s	.l00eae
	moveq	#2,d5
.l00eae:
	addi.w	#$e,d5
	lea	$c(sp),a1
	addq.l	#1,(a1)
	move.l	(a1)+,d6
	bra.s	.l00ecc
.l00ebc:
	addq.l	#2,a1
	addq.w	#1,(a1)
	move.l	d6,d3
	swap	d3
	mulu.w	(a1),d3
	swap	d3
	mulu.w	(a1)+,d6
	add.l	d3,d6
.l00ecc:
	dbra	d7,.l00ebc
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
	movea.l	string_heap_ptr(a5),a3
	movea.l	a3,a4
	tst.l	(a0)                            ; array already dimensioned: resize
	beq.s	.l00f04
	movea.l	(a0),a3
	suba.l	d5,a3
	movea.l	a3,a4
	movea.l	a3,a1
	move.l	(a1)+,d4
	adda.l	d4,a4
	sub.l	d5,d4
	move.l	d5,d3
.l00f04:
	move.l	d6,d7
	add.l	d5,d7
	sub.l	d4,d7
	sub.l	d3,d7
	move.l	d4,-(sp)
	move.l	d7,d4
	move.l	d4,-(sp)
	movem.l	a0-a1,-(sp)
	movea.l	a4,a0
	bra.s	.l00f24
.l00f1a:
	movea.l	a6,a1
	adda.w	8(a0),a1
	add.l	d4,(a1)
	adda.l	(a0),a0
.l00f24:
	cmpa.l	string_heap_ptr(a5),a0
	bne.s	.l00f1a
	movem.l	(sp)+,a0-a1
	add.l	d4,string_heap_ptr(a5)
	bsr.w	heap_shift
	move.l	(sp)+,d4
	lea	$1da(a5),a1
	moveq	#15,d3
.l00f3e:
	add.l	d4,(a1)
	adda.w	#$10,a1
	dbra	d3,.l00f3e
	move.l	(sp)+,d4
	move.l	d6,(a3)
	add.l	d5,(a3)+
	move.l	d2,(a3)
	swap	d2
	cmpi.w	#$ffff,d2                       ; $ffff: string array
	beq.s	.l00f5c
	bclr	#$7,(a3)
.l00f5c:
	swap	d2
	addq.l	#4,a3
	move.w	d0,(a3)+
	move.w	d1,(a3)+
	lea	$c(sp),a1
	subq.w	#1,d1
	bne.s	.l00f70
	move.l	(a1),(a3)+
	bra.s	.l00f78
.l00f70:
	addq.l	#2,a1
	move.w	(a1)+,(a3)+
	dbra	d1,.l00f70
.l00f78:
	move.l	a3,(a0)
	adda.l	d4,a3
	sub.l	d4,d6
	ble.s	.l00fb8
	moveq	#0,d0
	move.w	#$8000,d1
	moveq	#10,d3
	swap	d2
	subq.b	#1,d2
	beq.s	.l00fbe
	bcs.s	.l00fc8
	bmi.s	.l00fd4
	lsr.l	#2,d6
	bcc.s	.l00f98
	move.w	d0,(a3)+
.l00f98:
	lsr.l	#1,d6
	bcc.s	.l00f9e
	move.l	d0,(a3)+
.l00f9e:
	lsr.l	#1,d6
	bcs.s	.l00faa
	bra.s	.l00fae
.l00fa4:
	swap	d6
.l00fa6:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l00faa:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l00fae:
	dbra	d6,.l00fa6
	swap	d6
	dbra	d6,.l00fa4
.l00fb8:
	movem.l	(sp)+,a3-a4
	rts
.l00fbe:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l00fbe
	bra.s	.l00fb8
.l00fc8:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	sub.l	d3,d6
	bgt.s	.l00fc8
	bra.s	.l00fb8
.l00fd4:
	move.l	a5,(a3)+
	move.w	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l00fd4
	bra.s	.l00fb8

;------------------------------------------------------------------------------
; PRINT of a double (STR$ then printed, no separator).
; jsr $13f4(a5): PRINT of a double d0/d1/d4 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_double:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; PRINT of a double followed by a comma (TAB).
; jsr $13f8(a5): PRINT of a double followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_double_comma:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; PRINT of a double followed by a new line.
; jsr $13fc(a5): PRINT of a double followed by a new line
;------------------------------------------------------------------------------
rt_print_double_newline:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_double
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; PRINT of a single (STR$ then printed, no separator).
; jsr $1400(a5): PRINT of a single d0/d1 (STR$ then printed, no separator)
;------------------------------------------------------------------------------
rt_print_single:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string

;------------------------------------------------------------------------------
; PRINT of a single followed by a comma (TAB).
; jsr $1404(a5): PRINT of a single followed by ',' (TAB)
;------------------------------------------------------------------------------
rt_print_single_comma:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_comma

;------------------------------------------------------------------------------
; PRINT of a single followed by a new line.
; jsr $1408(a5): PRINT of a single followed by a new line
;------------------------------------------------------------------------------
rt_print_single_newline:
	move.l	temp_string_ptr(a5),-(sp)
	bsr.w	rt_str_single
	move.l	(sp)+,temp_string_ptr(a5)
	bra.w	rt_print_string_newline

;------------------------------------------------------------------------------
; Calls mod_167 (preserving d4-d7).
; jsr $140c(a5): single subtraction d0/d1 = d2/d3 (left) - d0/d1 (keeps d4-d7)
;------------------------------------------------------------------------------
rt_single_sub:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_rsub_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; Calls mod_168 (preserving d6-d7).
; jsr $1410(a5): double subtraction d0/d1/d4 = d2/d3/d5 (left) - d0/d1/d4 (keeps d6-d7)
;------------------------------------------------------------------------------
rt_double_sub:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_rsub_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; Double operation via sub_06c16 (preserving d4-d7).
; jsr $1414(a5): single division d0/d1 = d2/d3 (left) / d0/d1 (keeps d4-d7); division by zero -> ERROR 11
;------------------------------------------------------------------------------
rt_single_div:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_div_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; MAT (mod_16a, preserving d6-d7).
; jsr $1418(a5): double division d0/d1/d4 = d2/d3/d5 (left) / d0/d1/d4 (keeps d6-d7); division by zero -> ERROR 11
;------------------------------------------------------------------------------
rt_double_div:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_div_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; PRINT of the character d0 (mod_166).
; jsr $141c(a5): PRINT of the single character d0 on the current output
;------------------------------------------------------------------------------
rt_print_char:
	bra.w	output_char

;------------------------------------------------------------------------------
; STR$ of a long d0: out d0/d1 = temporary string (sign or space, then the digits). If the USING flag $32c(a5) is
; set,\nconverts to a single and formats it like STR$ of a single.
; jsr $1420(a5): STR$ of a long d0: out d0/d1 = temporary string (sign or space, digits); formatted as a single when
; USING is active
;------------------------------------------------------------------------------
rt_str_long:
	tst.b	using_flag(a5)
	beq.s	.l01086
	bsr.w	rt_long_to_single
	bra.s	rt_str_single
.l01086:
	movem.l	d2-d6/a0,-(sp)
	moveq	#10,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc

;------------------------------------------------------------------------------
; Writes the long d2 in base d6 (digits 0-9, A-Z) backwards into the temporary string a0 (d1 = its size),\npreceded by
; '-' or a space. Out: d0 = address, d1 = length.
; Piece $18b of the library
;------------------------------------------------------------------------------
long_to_string_base:
	moveq	#32,d5
	tst.l	d2
	bpl.s	.l0109e
	neg.l	d2
	moveq	#45,d5
.l0109e:
	adda.w	d1,a0
	moveq	#1,d1
.l010a2:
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
	bcs.s	.l010c2
	addq.w	#7,d4
.l010c2:
	move.b	d4,-(a0)
	addq.w	#1,d1
	tst.l	d2
	bne.s	.l010a2
	move.b	d5,-(a0)
	move.l	a0,d0
	movem.l	(sp)+,d2-d6/a0
	rts

;------------------------------------------------------------------------------
; STR$ of a single d0/d1: out d0/d1 = temporary string. With the USING flag $32c(a5) set, the number is formatted\nwith
; the current USING format instead.
; jsr $1424(a5): STR$ of a single d0/d1: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_single:
	movem.l	d0-d7/a0-a4,-(sp)
	moveq	#48,d1
	bsr.w	str_alloc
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
; Part of STR$ of a single: formats with the USING format (sub_04b5e) and copies the result ($524(a5), $522(a5)).
;------------------------------------------------------------------------------
str_single_using:
	tst.b	using_flag(a5)
	beq.s	.l01130
	clr.b	(a3)
	movea.l	d0,a2
	bsr.w	format_using
	move.w	format_length(a5),d1
	bsr.w	str_alloc
	movea.l	using_buffer_ptr(a5),a1
	addq.l	#1,a1
	move.w	d1,d3
	addq.w	#1,d3
	lsr.w	#2,d3
	bcc.s	.l01118
	move.w	(a1)+,(a0)+
.l01118:
	lsr.w	#1,d3
	bcc.s	.l0111e
	move.l	(a1)+,(a0)+
.l0111e:
	lsr.w	#1,d3
	bcc.s	.l0112c
	bra.s	.l01128
.l01124:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01128:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l0112c:
	dbra	d3,.l01124
.l01130:
	movem.l	(sp)+,d2-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; STR$ of a double d0/d1/d4: out d0/d1 = temporary string (USING format applied when $32c(a5) is set).
; jsr $1428(a5): STR$ of a double d0/d1/d4: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_double:
	movem.l	d0-d3/d5-d7/a0-a4,-(sp)
	moveq	#48,d1
	bsr.w	str_alloc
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
; Part of STR$ of a double: formats with the USING format and copies the result.
;------------------------------------------------------------------------------
str_double_using:
	tst.b	using_flag(a5)
	beq.s	.l01192
	clr.b	(a3)
	movea.l	d0,a2
	bsr.w	format_using
	move.w	format_length(a5),d1
	bsr.w	str_alloc
	movea.l	using_buffer_ptr(a5),a1
	addq.l	#1,a1
	move.w	d1,d3
	addq.w	#1,d3
	lsr.w	#2,d3
	bcc.s	.l0117a
	move.w	(a1)+,(a0)+
.l0117a:
	lsr.w	#1,d3
	bcc.s	.l01180
	move.l	(a1)+,(a0)+
.l01180:
	lsr.w	#1,d3
	bcc.s	.l0118e
	bra.s	.l0118a
.l01186:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l0118a:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l0118e:
	dbra	d3,.l01186
.l01192:
	movem.l	(sp)+,d2-d3/d5-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; Single multiplication (mod_16d, preserving d4-d7); WAIT uses it (seconds * 200).
; jsr $142c(a5): single multiplication d0/d1 = d0/d1 * d2/d3 (keeps d4-d7); overflow -> ERROR 6
;------------------------------------------------------------------------------
rt_single_mul:
	movem.l	d4-d7,-(sp)
	bsr.w	fp_mul_single
	movem.l	(sp)+,d4-d7
	rts

;------------------------------------------------------------------------------
; Double multiplication (sub_0717c, as used for DEG/RAD), preserving d6-d7.
; jsr $1430(a5): double multiplication d0/d1/d4 = d0/d1/d4 * d2/d3/d5 (keeps d6-d7)
;------------------------------------------------------------------------------
rt_double_mul:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_mul_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; INT of a single (mod_16f).
; jsr $1434(a5): INT of a single d0/d1 (floor), keeps d6-d7
;------------------------------------------------------------------------------
rt_int_single:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_int_single
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; INT of a double (mod_170).
; jsr $1438(a5): INT of a double d0/d1/d4 (floor), keeps d6-d7
;------------------------------------------------------------------------------
rt_int_double:
	movem.l	d6-d7,-(sp)
	bsr.w	fp_int_double
	movem.l	(sp)+,d6-d7
	rts

;------------------------------------------------------------------------------
; Integer division of longs (\): d0 = d0 \ d1, signed (by shift-and-subtract when d1 >= $10000).
; jsr $143c(a5): integer division of longs (\): d0 = d0 \ d1, truncated, signed
;------------------------------------------------------------------------------
rt_long_intdiv:
	tst.l	d1
	smi	-(sp)
	bpl.s	.l011d8
	neg.l	d1
.l011d8:
	tst.l	d0
	bpl.s	.l011e0
	not.w	(sp)
	neg.l	d0
.l011e0:
	cmpi.l	#$10000,d1
	bcc.s	.l01206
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
	beq.s	.l01204
	neg.l	d0
.l01204:
	rts
.l01206:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	moveq	#0,d4
	bra.s	.l01218
.l01212:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l01218:
	bcc.s	.l01212
.l0121a:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l0122e
	move.l	d4,d0
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l0122c
	neg.l	d0
.l0122c:
	rts
.l0122e:
	cmp.l	d1,d0
	bcs.s	.l0121a
	sub.l	d1,d0
	bset	d3,d4
	bra.s	.l0121a

;------------------------------------------------------------------------------
; Combination of sub_06c16, mod_171, mod_16d and mod_167 (double operation).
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
; Combination of mod_16a, mod_172, sub_0717c and mod_168 (single operation).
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
; MOD of longs: d0 = d0 MOD d1 (sign of the dividend).
; jsr $1448(a5): MOD of longs: d0 = d0 MOD d1 (remainder, sign of the dividend)
;------------------------------------------------------------------------------
rt_long_mod:
	tst.l	d1
	smi	-(sp)
	bpl.s	.l0128c
	neg.l	d1
.l0128c:
	tst.l	d0
	bpl.s	.l01294
	not.w	(sp)
	neg.l	d0
.l01294:
	cmpi.l	#$10000,d1
	bcc.s	.l012b4
	move.w	d0,-(sp)
	clr.w	d0
	swap	d0
	divu.w	d1,d0
	move.w	(sp)+,d0
	divu.w	d1,d0
	clr.w	d0
	swap	d0
	tst.b	(sp)+
	beq.s	.l012b2
	neg.l	d0
.l012b2:
	rts
.l012b4:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	bra.s	.l012c4
.l012be:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l012c4:
	bcc.s	.l012be
.l012c6:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l012d8
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l012d6
	neg.l	d0
.l012d6:
	rts
.l012d8:
	cmp.l	d1,d0
	bcs.s	.l012c6
	sub.l	d1,d0
	bra.s	.l012c6

;------------------------------------------------------------------------------
; String times a count: new temporary string = d2 copies of the string d0/d1 (too long -> mod_161).
; jsr $144c(a5): a string times a count: new temporary = d2 copies of the string d0/d1; out d0/d1; too long -> ERROR 15
;------------------------------------------------------------------------------
rt_string_times:
	movem.l	d3-d5/a0-a1,-(sp)
	move.w	d1,d5
	move.l	d0,d4
	mulu.w	d2,d1
	cmpi.l	#$8000,d1
	bcc.w	err_string_too_long
	bsr.w	str_alloc
	bra.s	.l01316
.l012fa:
	movea.l	d4,a1
	move.w	d5,d3
	lsr.w	#1,d3
	bcc.s	.l01304
	move.b	(a1)+,(a0)+
.l01304:
	lsr.w	#1,d3
	bcc.s	.l01312
	bra.s	.l0130e
.l0130a:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0130e:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l01312:
	dbra	d3,.l0130a
.l01316:
	dbra	d2,.l012fa
	movem.l	(sp)+,d3-d5/a0-a1
	rts

;------------------------------------------------------------------------------
; Assigns the string d0/d1 to the string variable at a2: an empty string points to a5; else a block of the string\nheap
; (word length, back-pointer, text) is allocated (garbage collection via mod_173, out of memory -> mod_174).
; jsr $1450(a5): assigns the string d0/d1 to the string variable at a2 (allocates in the string heap with back pointer;
; GC, ERROR 7 when full)
;------------------------------------------------------------------------------
rt_string_assign:
	tst.w	d1
	bne.s	.l0132a
	move.l	a5,(a2)+
	move.w	d1,(a2)
	rts
.l0132a:
	movem.l	d2/a0-a1,-(sp)
	movea.l	temp_string_ptr(a5),a1
	suba.w	d1,a1
	subq.l	#7,a1
	movea.l	string_heap_top(a5),a0
	cmpa.l	a0,a1
	bcc.s	.l0134c
	bsr.w	str_garbage_collect
	movea.l	string_heap_top(a5),a0
	cmpa.l	a0,a1
	bcs.w	err_out_of_memory
.l0134c:
	move.w	d1,d2
	addq.w	#1,d2
	andi.w	#$fffe,d2
	move.w	d2,(a0)+
	movea.l	a0,a1
	addq.w	#4,d2
	adda.w	d2,a0
	move.l	a0,string_heap_top(a5)
	move.l	a2,(a1)+
	move.l	a1,(a2)+
	move.w	d1,(a2)
	movem.l	(sp)+,d2/a0
	movea.l	d0,a2
	btst	#$0,d0
	beq.s	.l0138c
	lsr.w	#1,d1
	bcc.s	.l01378
	move.b	(a2)+,(a1)+
.l01378:
	lsr.w	#1,d1
	bcc.s	.l01386
	bra.s	.l01382
.l0137e:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l01382:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l01386:
	dbra	d1,.l0137e
	bra.s	.l013ac
.l0138c:
	addq.w	#1,d1
	lsr.w	#2,d1                           ; even source: copy by words/longs
	bcc.s	.l01394
	move.w	(a2)+,(a1)+
.l01394:
	lsr.w	#1,d1
	bcc.s	.l0139a
	move.l	(a2)+,(a1)+
.l0139a:
	lsr.w	#1,d1
	bcc.s	.l013a8
	bra.s	.l013a4
.l013a0:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l013a4:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l013a8:
	dbra	d1,.l013a0
.l013ac:
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Compares two singles: right (d0/d1) with left (d2/d3); sets the flags (sign in bit 0 of the exponent word).\nDifferent
; signs: d0 = 1 / -1.
; jsr $1454(a5): compares two singles: flags as for right (d0/d1) - left (d2/d3)
;------------------------------------------------------------------------------
rt_single_compare:
	bclr	#$0,d1
	bne.s	.l013cc
	bclr	#$0,d3
	bne.s	compare_greater
	cmp.w	d3,d1
	beq.s	.l013c2
	rts
.l013c2:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l013cc:
	bclr	#$0,d3
	beq.s	compare_less
	cmp.w	d1,d3
	beq.s	.l013d8
	rts
.l013d8:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = 1.
; Piece $175 of the library
;------------------------------------------------------------------------------
compare_greater:
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = -1.
;------------------------------------------------------------------------------
compare_less:
	moveq	#-1,d0
	rts

;------------------------------------------------------------------------------
; Compares two doubles (d0/d1/d4 with d2/d3/d5), sets the flags: for FOR, MAX, MIN.
; jsr $1458(a5): compares two doubles: flags as for right (d0/d1/d4) - left (d2/d3/d5)
;------------------------------------------------------------------------------
rt_double_compare:
	bclr	#$0,d1
	bne.s	.l01410
	bclr	#$0,d3
	bne.s	compare_greater
	cmp.w	d3,d1
	beq.s	.l013fc
	rts
.l013fc:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l01408
	rts
.l01408:
	bchg	d1,d4
	bchg	d1,d5
	cmp.l	d5,d4
	rts
.l01410:
	bclr	#$0,d3
	beq.s	compare_less
	cmp.w	d1,d3
	beq.s	.l0141c
	rts
.l0141c:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l01428
	rts
.l01428:
	bchg	d1,d4
	bchg	d1,d5
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; PRINT #channel d0: selects the output channel for the following PRINTs (0 = the screen).
; jsr $145c(a5): PRINT #: selects output channel d0 for the following PRINTs (0 = the screen again)
;------------------------------------------------------------------------------
rt_print_channel:
	lea	print_channel(a5),a1

;------------------------------------------------------------------------------
; Checks that the channel d0 can be written to (O, A, K, P, V, C, M), else mod_14d; stores it at (a1).
; Piece $177 of the library (needs mod_176, mod_14d)
;------------------------------------------------------------------------------
set_output_channel:
	bsr.s	get_channel_mode
	cmpi.w	#$4f,d1
	beq.s	.l01462
	cmpi.w	#$41,d1
	beq.s	.l01462
	cmpi.w	#$4b,d1
	beq.s	.l01462
	cmpi.w	#$50,d1
	beq.s	.l01462
	cmpi.w	#$56,d1
	beq.s	.l01462
	cmpi.w	#$43,d1
	beq.s	.l01462
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l01462:
	move.w	d0,(a1)
	rts

;------------------------------------------------------------------------------
; Channel d0: a0 = its entry in the channel table, d1 = its mode/device letter (closed -> mod_14c; 0 or negative ->
; 'V').
; Piece $176 of the library (needs mod_14c)
;------------------------------------------------------------------------------
get_channel_mode:
	lea	$1d4(a5),a0
	move.w	d0,d1
	bpl.s	.l01472
.l0146e:
	moveq	#86,d1
	rts
.l01472:
	subq.w	#1,d1
	bmi.s	.l0146e
	asl.w	#4,d1
	adda.w	d1,a0
	move.w	(a0),d1
	beq.w	err_file_not_open
	rts

;------------------------------------------------------------------------------
; INPUT #channel d0: selects the input channel (I, V, C or M; 0 = the keyboard).
; jsr $1460(a5): INPUT #: selects input channel d0 for the following INPUT/INPUT$ (0 = the keyboard again); not open ->
; ERROR 56, wrong mode -> ERROR 54
;------------------------------------------------------------------------------
rt_input_channel:
	movem.l	d1/a0,-(sp)
	bsr.s	get_channel_mode
	cmpi.w	#$49,d1
	beq.s	.l014a2
	cmpi.w	#$56,d1
	beq.s	.l014a2
	cmpi.w	#$43,d1
	beq.s	.l014a2
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l014a2:
	move.w	d0,input_channel(a5)
	movem.l	(sp)+,d1/a0
	rts

;------------------------------------------------------------------------------
; CMD channel d0: selects the channel for the CMD output (like PRINT #).
; jsr $1464(a5): CMD: selects channel d0 for the CMD output (checks as PRINT #)
;------------------------------------------------------------------------------
rt_cmd:
	lea	cmd_channel(a5),a1
	bra.s	set_output_channel

; Pairs (BASIC error number, internal code): maps GEMDOS errors ($xx39: $xx = -GEMDOS error) to BASIC errors.
gemdos_error_map:
	dc.w	$0035,$2139,$0041,$2239,$0041,$2e39,$003c,$3139
	dc.w	$003c,$0239,$003c,$0439,$003c,$0639,$003c,$0739
	dc.w	$003c,$0839,$0044,$0a39,$0045,$0b39,$0046,$0d39
	dc.w	$0044,$1039

;------------------------------------------------------------------------------
; ERROR n (d0): maps GEMDOS errors, looks up the message, notes ERR/ERL and the error address, resets output
; and\nchannels, then jumps to the ON ERROR target $362(a5); without one prints the message (and line) and ends the
; program.
; jsr $1468(a5): ERROR n (d0; STOP is error $21): maps TOS errors, sets ERR/ERL/ERR$, resets output; jumps to the ON
; ERROR target or prints the message and ends
;------------------------------------------------------------------------------
rt_error:
	lea	a5_base(pc),a5

;------------------------------------------------------------------------------
; Disables events, maps the error code with gemdos_error_map, stores ERR and finds the message text\n(for disk errors
; inserts the GEMDOS error number).
;------------------------------------------------------------------------------
error_lookup_message:
	subq.b	#1,events_disabled(a5)
	lea	gemdos_error_map(pc),a0
	moveq	#12,d2
.l014f4:
	move.w	(a0)+,d1
	cmp.w	(a0)+,d0
	dbeq	d2,.l014f4
	bne.s	.l01500
	move.w	d1,d0
.l01500:
	sf	keep_common(a5)
	sf	output_paused(a5)
	move.w	d0,error_number(a5)
	moveq	#0,d1
	move.w	d0,d1
	andi.w	#$ff,d0
	cmpi.w	#$39,d0                         ; code $39: disk error, insert the GEMDOS error number
	lea	err_messages(pc),a0
	bne.s	.l01534
	lsr.w	#8,d1
	divu.w	#$a,d1
	ori.l	#$300030,d1
	move.b	d1,$1fa(a0)
	swap	d1
	move.b	d1,$1fb(a0)
.l01534:
	clr.w	d1
.l01536:
	move.b	(a0),d1
	adda.w	d1,a0
	dbra	d0,.l01536
	clr.w	d0
	move.b	(a0)+,d1
	subq.w	#1,d1
	ble.s	.l01534
	move.l	a0,error_message_ptr(a5)
	move.w	d1,error_message_len(a5)
	move.l	statement_pc(a5),d0
	beq.s	error_reset_io
	move.l	statement_sp(a5),error_sp(a5)
	move.l	d0,error_address_2(a5)
	move.l	d0,$2f2(a5)
	bsr.w	find_line_number
	move.w	(a0),error_line(a5)

;------------------------------------------------------------------------------
; Part of rt_error_n: ends the PRINT, resets USING, frees string temporaries, resets the I/O channels, closes\nan open
; load file; jumps to ON ERROR or prints the error and stops.
;------------------------------------------------------------------------------
error_reset_io:
	bsr.w	rt_print_using_end
	clr.w	d1
	bsr.w	rt_using
	move.l	temp_string_base(a5),temp_string_ptr(a5)
	clr.w	input_channel(a5)
	clr.w	print_channel(a5)
	clr.w	cmd_channel(a5)
	move.w	load_file_handle(a5),d7
	beq.s	.l01596
	move.w	d7,-(sp)
	move.w	#$3e,-(sp)
	trap	#1                              ; Fclose
	addq.l	#4,sp
.l01596:
	tas	in_error_handler(a5)                        ; error inside the error handler: stop
	bne.s	.l015ae
	move.l	on_error_target(a5),d0
	beq.s	.l015ae
	movea.l	d0,a0
	addq.b	#1,events_disabled(a5)
	bsr.w	check_pending_events
	jmp	(a0)
.l015ae:
	movea.l	stack_top(a5),sp
	lea	error_prefix_text(pc),a0
	move.l	a0,d0
	moveq	#8,d1
	bsr.w	rt_print_string
	move.l	error_message_ptr(a5),d0
	move.w	error_message_len(a5),d1
	bsr.w	rt_print_string
	tst.w	error_line(a5)                        ; line number known?
	bne.s	.l015de
	lea	trace_on_hint_text(pc),a0
	move.l	a0,d0
	moveq	#35,d1
	bsr.w	rt_print_string
	bra.s	.l015f4
.l015de:
	lea	error_in_text(pc),a0
	move.l	a0,d0
	moveq	#4,d1
	bsr.w	rt_print_string
	moveq	#0,d0
	move.w	error_line(a5),d0
	bsr.w	rt_print_long_newline
.l015f4:
	move.w	#$2300,sr
	movea.l	kbd_iorec_tail(a5),a0
	move.w	(a0),-$2(a0)
	bclr	#$6,$fffffa11.w                 ; MFP ISRB
	bsr.w	input_char
	bra.w	end_program_cleanup

; Text CR LF, ESC l (clear line), '? ' printed before an error message.
error_prefix_text:
	dc.w	$0000,$0d0a,$1b6c,$3f20

; Text ' in ' printed before the line number of an error.
error_in_text:
	dc.w	$2069,$6e20

; Text 'USE "TRACE_ON" TO GET ERRORLINE'.
trace_on_hint_text:
	dc.b	13,10,'USE "TRACE_ON" TO GET ERRORLINE',13,10,0

;------------------------------------------------------------------------------
; Binary search in the line-number table (6-byte entries: address, line) for the address d0.\nOut: a0 = the entry (its
; word +6 = the line number).
; Piece $178 of the library
;------------------------------------------------------------------------------
find_line_number:
	movea.l	program_data_start(a5),a0
	addq.l	#2,a0
	movea.l	program_data(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
	sub.l	program_code(a5),d0
	bgt.s	.l01656
	moveq	#2,d0
.l01656:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l01664
	subq.l	#3,a2
.l01664:
	cmp.l	(a2),d0
	ble.s	.l0166e
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l01672
.l0166e:
	movea.l	a2,a1
	subq.l	#6,a1
.l01672:
	cmpa.l	a0,a1
	bcc.s	.l01656
	subq.l	#8,a0
	rts

;------------------------------------------------------------------------------
; Value of the string variable at a1: copies it into a new temporary string (also from a FIELD buffer).\nOut: d0 =
; address, d1 = length.
; jsr $146c(a5): value of the string variable a1: copies it into a new temporary (also FIELD strings); out d0 = address,
; d1 = length
;------------------------------------------------------------------------------
rt_string_var_value:
	move.l	a0,-(sp)
	move.l	a2,-(sp)
	move.w	4(a1),d1
	bsr.w	str_alloc
	movea.l	(a1)+,a2
	tst.b	-$4(a2)
	bpl.s	.l016b2
	move.l	a3,-(sp)
	move.w	(a2)+,d0
	asl.w	#4,d0
	lea	$1da(a5),a3
	movea.l	(a2),a2
	adda.l	0(a3,d0.w),a2
	movea.l	(sp)+,a3
	move.l	a0,d0
	bra.s	.l016a6
.l016a4:
	move.b	(a2)+,(a0)+
.l016a6:
	dbra	d1,.l016a4
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts
.l016b2:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l016ba
	move.w	(a2)+,(a0)+
.l016ba:
	lsr.w	#1,d1
	bcc.s	.l016c0
	move.l	(a2)+,(a0)+
.l016c0:
	lsr.w	#1,d1
	bcc.s	.l016ce
	bra.s	.l016ca
.l016c6:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l016ca:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l016ce:
	dbra	d1,.l016c6
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts

;------------------------------------------------------------------------------
; DEF SPRITE n (d5): stores the word d0 at +0 of sprite n's entry in the sprite table $112(a5).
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
; DEF SPRITE n (d5): stores the long d0 at +$14 of sprite n's entry.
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
; DEF SPRITE n (d5): stores the word d0 at +$e of sprite n's entry.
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
; DEF USR: stores the machine code address d0 in $f0(a5) (called by USR).
; jsr $147c(a5): DEF USR: stores the machine code address d0 for USR
;------------------------------------------------------------------------------
rt_def_usr:
	move.l	d0,usr_address(a5)
	rts

;------------------------------------------------------------------------------
; USING format d0/d1 as a statement of its own: sets the format for later STR$/PRINT (buffer $551(a5)).
; jsr $1480(a5): USING format d0/d1 as a statement: sets the default format for later STR$/PRINT (d1 = 0: off); format
; too long -> ERROR 15
;------------------------------------------------------------------------------
rt_using:
	lea	using_format_buffer(a5),a0
	move.l	a0,using_buffer_ptr(a5)
	bsr.s	set_using_format
	move.l	using_format_pos(a5),using_format_pos_saved(a5)
	move.b	using_flag(a5),using_flag_saved(a5)
	rts

;------------------------------------------------------------------------------
; PRINT USING format d0/d1 (buffer $679(a5)); the items follow; the old format is restored at the end.
; jsr $1484(a5): PRINT USING format d0/d1: sets the format for the items that follow
;------------------------------------------------------------------------------
rt_print_using:
	lea	$679(a5),a0
	move.l	a0,using_buffer_ptr(a5)

;------------------------------------------------------------------------------
; Sets the USING format d0/d1 (length 0: none, $32c(a5) cleared; too long -> mod_161) and parses it (mod_157_part6).
;------------------------------------------------------------------------------
set_using_format:
	clr.w	using_format_pos(a5)
	tst.w	d1
	sne	using_flag(a5)
	beq.s	.l0175c
	cmpi.w	#$fa,d1
	bcc.w	err_string_too_long
	movem.l	d6-d7/a3-a4,-(sp)
	bsr.w	parse_using_format_stub
	movem.l	(sp)+,d6-d7/a3-a4
.l0175c:
	rts

;------------------------------------------------------------------------------
; End of PRINT USING's items: restores the USING format and flag in force before the PRINT USING.
; jsr $1488(a5): end of PRINT USING's items: restores the USING format and flag in force before
;------------------------------------------------------------------------------
rt_print_using_end:
	lea	using_format_buffer(a5),a0
	move.l	a0,using_buffer_ptr(a5)
	move.l	using_format_pos_saved(a5),using_format_pos(a5)
	move.b	using_flag_saved(a5),using_flag(a5)
	rts

;------------------------------------------------------------------------------
; INPUT of a long: reads an item (rt_input_item), VAL, converts to long.
; jsr $148c(a5): INPUT of a long: reads the next item (rt_input_item), VAL, converts to long d0
;------------------------------------------------------------------------------
rt_input_long:
	bsr.s	rt_input_item
	bsr.w	rt_val
	bra.w	rt_double_to_long

;------------------------------------------------------------------------------
; INPUT of a number: reads an item and converts it with VAL (double).
; jsr $1490(a5): INPUT of a number: reads the next item and converts it with VAL (out double d0/d1/d4)
;------------------------------------------------------------------------------
rt_input_double:
	bsr.s	rt_input_item
	bra.w	rt_val

;------------------------------------------------------------------------------
; Default INPUT edit mask (6 bytes, read as code by the disassembler).
; Piece $17b of the library (needs mod_14a, mod_17c, mod_1e8, mod_1ff, mod_17d, mod_17e, mod_17f, mod_179)
;------------------------------------------------------------------------------
default_input_mask:
	addq.b	#7,-(a5)
	move.w	d5,(a0)
	moveq	#3,d4

;------------------------------------------------------------------------------
; INPUT: reads the next item (d0 = prompt flag to $aa(a5)) with the default mask. Out: d0/d1 = the item's text.
; jsr $1494(a5): INPUT: reads the next comma-separated item (d0 = prompt-shown flag); out d0/d1 = the item text
;------------------------------------------------------------------------------
rt_input_item:
	move.w	d0,input_prompt_flag(a5)
	movem.l	d6-d7/a3-a4,-(sp)
	lea	default_input_mask(pc),a4
	moveq	#6,d2
	clr.w	d3
	clr.w	d4
	move.w	#$ff,d5
	clr.w	d6
	bsr.w	input_item
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; End of an INPUT: clears the LINE INPUT flag, the position in the input line and the input channel.
; jsr $1498(a5): end of an INPUT: clears the LINE INPUT flag, the input line position and the input channel
;------------------------------------------------------------------------------
rt_input_end:
	sf	line_input_flag(a5)
	clr.w	input_line_pos(a5)
	clr.w	input_channel(a5)
	rts

;------------------------------------------------------------------------------
; INPUT USING: edits the string variable a2 with the mask d0/d1 (default mask if empty), d2 = max length,\nd3/d4 =
; cursor/length; stores the result in the variable. Out: d0 = the exit code, d4 = the cursor position.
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
	bne.s	.l017d2
	lea	default_input_mask(pc),a4
	moveq	#6,d2
.l017d2:
	movea.l	(a2)+,a0
	move.w	(a2),d4
	cmp.w	d4,d5
	bcc.s	.l017dc
	move.w	d5,d4
.l017dc:
	cmp.w	d3,d4
	bcc.s	.l017e2
	move.w	d4,d3
.l017e2:
	move.w	d4,d0
	lea	work_buffer(a5),a3
	bra.s	.l017ec
.l017ea:
	move.b	(a0)+,(a3)+
.l017ec:
	dbra	d0,.l017ea
	bsr.w	edit_line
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
; LINE INPUT: sets the LINE INPUT flag $336(a5) for the following input.
; jsr $14a0(a5): LINE INPUT: sets the flag so the next INPUT reads the whole line
;------------------------------------------------------------------------------
rt_line_input:
	st	line_input_flag(a5)
	clr.w	input_line_pos(a5)
	rts

;------------------------------------------------------------------------------
; Reads a line (up to CR) from the input channel into the string temporaries (garbage collection when the space\nruns
; out; too long -> mod_161 / mod_174); skips the LF after a CR in a file. Out: a3 = text, d4 = length.
;------------------------------------------------------------------------------
read_line_from_channel:
	movea.l	string_heap_top(a5),a3
	movea.l	a3,a4
	move.l	temp_string_ptr(a5),d4
.l01822:
	bsr.w	input_char
	cmpa.l	d4,a4
	bcc.s	.l01834
	cmpi.b	#$d,d0
	beq.s	.l01874
	move.b	d0,(a4)+
	bra.s	.l01822
.l01834:
	bsr.w	str_garbage_collect
	movea.l	string_heap_top(a5),a2
	suba.l	a3,a4
	move.l	a4,d5
	move.l	a4,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	a4,d0
	lsr.w	#1,d0
	bra.s	.l01854
.l01852:
	move.w	(a3)+,(a2)+
.l01854:
	dbra	d0,.l01852
	movea.l	string_heap_top(a5),a3
	lea	0(a3,d5.l),a4
.l01860:
	cmpa.l	d4,a4
	bcc.w	err_out_of_memory
	cmpi.b	#$d,d0
	beq.s	.l01874
	move.b	d0,(a4)+
	bsr.w	input_char
	bra.s	.l01860
.l01874:
	clr.b	(a4)+
	move.l	a4,d1
	sub.l	a3,d1
	move.l	d1,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	d1,d2
	btst	#$0,d2
	beq.s	.l01892
	addq.w	#1,d2
	addq.l	#1,a4
.l01892:
	movea.l	d4,a3
	subq.w	#1,d1
	lsr.w	#1,d2
	bra.s	.l0189c
.l0189a:
	move.w	-(a4),-(a3)
.l0189c:
	dbra	d2,.l0189a
	move.l	a3,temp_string_ptr(a5)
	move.l	a3,work_buffer(a5)
	move.l	a3,-(sp)
	move.w	d1,-(sp)
	move.w	input_channel(a5),d0
	subq.w	#1,d0
	bmi.s	.l018d2
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.b	#$49,3(a3)
	bne.s	.l018d2
	bsr.w	file_read_byte
	cmpi.b	#$a,d0
	bne.s	.l018d2
	bsr.w	input_char
.l018d2:
	move.w	(sp)+,d4
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Returns the whole line read (d0 = a3, d1 = d4).
;------------------------------------------------------------------------------
input_line_result:
	move.l	a3,d0
	move.w	d4,d1
	rts

;------------------------------------------------------------------------------
; INPUT from a channel: reads a new line when needed, then returns the whole line (LINE INPUT) or the next item.
;------------------------------------------------------------------------------
input_item_from_channel:
	tst.w	input_line_pos(a5)
	bne.s	.l018ee
	move.l	temp_string_base(a5),temp_string_ptr(a5)
	bsr.w	read_line_from_channel
.l018ee:
	tst.b	line_input_flag(a5)
	bne.s	input_line_result
	movea.l	work_buffer(a5),a3
	bra.s	split_input_item

;------------------------------------------------------------------------------
; Returns the edited line (d0 = a3, d1 = d4 & $ff).
;------------------------------------------------------------------------------
input_item_return_line:
	move.l	a3,d0
	move.w	d4,d1
	andi.w	#$ff,d1
	rts

;------------------------------------------------------------------------------
; Reads one INPUT item: from a channel (input_item_from_channel) or from the keyboard (prints the '?' prompt and edits a
; line\nwith edit_line), then splits off the next comma-separated (or quoted) item at the position $304(a5).
;------------------------------------------------------------------------------
input_item:
	tst.w	input_channel(a5)
	bne.s	input_item_from_channel
	tst.b	line_input_flag(a5)
	bne.s	.l0192a
	tst.w	input_line_pos(a5)
	bne.s	.l01936
	tst.w	input_prompt_flag(a5)
	bne.s	.l0192a
	moveq	#63,d0
	bsr.w	output_char
	bsr.w	print_space
	st	input_prompt_flag(a5)
.l0192a:
	bsr.w	edit_line
	bsr.w	print_newline
	clr.b	0(a3,d4.w)
.l01936:
	tst.b	line_input_flag(a5)
	bne.s	input_item_return_line
	lea	work_buffer(a5),a3

;------------------------------------------------------------------------------
; Splits the next item of the input line a3 from the position $304(a5): up to a comma, or a quoted string.\nOut: d0/d1 =
; the item; $304(a5) = the next position (0 at the end of the line).
;------------------------------------------------------------------------------
split_input_item:
	moveq	#0,d3
	move.w	input_line_pos(a5),d3
	adda.l	d3,a3
	movea.l	a3,a4
	moveq	#34,d1
	cmp.b	(a4)+,d1
	beq.s	.l01976
	subq.l	#1,a4
	moveq	#44,d1
.l01954:
	move.b	(a4)+,d0
	beq.s	.l0195c
	cmp.b	d1,d0
	bne.s	.l01954
.l0195c:
	subq.l	#1,a4
	move.l	a3,d0
	move.w	a4,d1
	sub.w	a3,d1
	add.w	d1,d3
.l01966:
	addq.w	#1,d3
	move.w	d3,input_line_pos(a5)
	tst.b	(a4)
	bne.s	.l01974
	clr.w	input_line_pos(a5)
.l01974:
	rts
.l01976:
	move.b	(a4)+,d0
	beq.s	.l0197e
	cmp.b	d1,d0
	bne.s	.l01976
.l0197e:
	subq.l	#1,a4
	move.l	a3,d0
	addq.l	#1,d0
	move.w	a4,d1
	sub.w	d0,d1
	moveq	#44,d2
.l0198a:
	move.b	(a4)+,d4
	beq.s	.l01992
	cmp.b	d2,d4
	bne.s	.l0198a
.l01992:
	subq.l	#1,a4
	move.w	a4,d2
	sub.w	a3,d2
	add.w	d2,d3
	bra.s	.l01966

;------------------------------------------------------------------------------
; Waits for a key for edit_line (running pending events); returns via input_char; an abort flag (dat_05266) ends the
; edit with -3.
;------------------------------------------------------------------------------
edit_wait_key:
	subq.b	#1,events_disabled(a5)
	bsr.w	key_available
	move.w	sr,-(sp)
	addq.b	#1,events_disabled(a5)
	bsr.w	check_pending_events_sr
	move.w	(sp)+,sr
	bne.w	input_char
	move.b	input_abort_flag(pc),d0
	beq.s	edit_wait_key
	lea	input_abort_flag(pc),a0
	clr.b	(a0)
	addq.l	#4,sp
	moveq	#-3,d0
	bra.w	edit_line_exit

;------------------------------------------------------------------------------
; Line editor of INPUT / INPUT USING in the buffer $418(a5): mask a4 (length on the stack), d5 = maximum length,\nd3 =
; cursor, d4 = length, d6 = fill char. Handles dead keys (accents), the mask characters, Backspace, Delete,\nInsert,
; cursor left/right and exit keys. Out: d0 = exit code (0 = Return, -1/-2/-3, or the exit key).
;------------------------------------------------------------------------------
edit_line:
	move.w	d2,-(sp)
	lea	work_buffer(a5),a3
	moveq	#-1,d0
	moveq	#0,d7
	bsr.w	edit_check_exit_key
	move.w	d3,-(sp)
	clr.w	d3
	bsr.w	edit_redraw
	move.w	(sp)+,d3
	move.w	d3,d7
	bra.s	.l019ea
.l019e4:
	moveq	#67,d0
	bsr.w	print_esc
.l019ea:
	dbra	d7,.l019e4
.l019ee:
	cmp.w	d3,d5
	bne.s	.l019fc
	tst.l	d7
	bpl.s	.l019fc
	moveq	#-1,d0
	bra.w	edit_line_exit
.l019fc:
	bsr.s	edit_wait_key
	move.b	dead_key(a5),d1
	bne.s	.l01a0a
	sf	dead_key_used(a5)
	bra.s	.l01a60
.l01a0a:
	sf	dead_key(a5)
	lea	accent_acute_table(pc),a1       ; dead keys: acute, grave, circumflex, diaeresis, tilde
	cmpi.b	#$ba,d1
	beq.s	.l01a40
	lea	accent_grave_table(pc),a1
	cmpi.b	#$60,d1
	beq.s	.l01a40
	lea	accent_circumflex_table(pc),a1
	cmpi.b	#$5e,d1
	beq.s	.l01a40
	lea	accent_umlaut_table(pc),a1
	cmpi.b	#$b9,d1
	beq.s	.l01a40
	lea	accent_tilde_table(pc),a1
	cmpi.b	#$7e,d1
	bne.s	.l01a60
.l01a40:
	cmpi.b	#$20,d0
	bne.s	.l01a4c
	moveq	#-1,d0
	move.b	d1,d0
	bra.s	.l01a60
.l01a4c:
	move.w	(a1)+,d1
.l01a4e:
	move.w	(a1)+,d7
	cmp.b	d0,d7
	dbeq	d1,.l01a4e
	bne.s	.l01a60
	move.b	-$2(a1),d0
	bset	#$1e,d0
.l01a60:
	cmpi.b	#$d,d0
	beq.w	edit_line_return
	bsr.w	edit_check_exit_key
	cmpi.b	#$1,d0
	bne.s	.l01a78
	bsr.w	edit_wait_key
	bra.s	.l01a88
.l01a78:
	cmpi.b	#$20,d0
	bcs.w	.l01cb6
	cmpi.b	#$7f,d0
	beq.w	.l01cb6
.l01a88:
	andi.w	#$ff,d0
	cmp.w	d3,d5
	beq.w	.l019ee
	movea.l	a4,a0
	moveq	#0,d1
	move.w	(sp),d2
	bra.s	.l01aa2
.l01a9a:
	subq.w	#1,d2
	bmi.w	err_syntax
.l01aa0:
	addq.l	#1,a0
.l01aa2:
	subq.w	#1,d2
	bmi.w	.l01c4e
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l01aa2
	cmpi.b	#$5e,d7
	bne.s	.l01ac0
	cmpi.b	#$20,d0
	bcc.s	.l01aa2
	moveq	#-1,d1
	bra.s	.l01aa2
.l01ac0:
	cmpi.b	#$3c,d7
	beq.s	.l01aa2
	cmpi.b	#$3e,d7
	beq.s	.l01aa2
	cmpi.b	#$2b,d7
	beq.w	.l01c3e
	cmpi.b	#$2d,d7
	beq.w	.l01c30
	cmpi.b	#$b6,d7
	beq.s	.l01aec
	cmpi.b	#$61,d7
	bcs.s	.l01aec
	andi.w	#$df,d7
.l01aec:
	cmpi.b	#$58,d7
	beq.s	.l01a9a
	cmpi.b	#$53,d7
	beq.s	.l01a9a
	cmpi.b	#$4d,d7
	beq.s	.l01aa2
	cmpi.b	#$43,d7
	bne.s	.l01b12
	subq.w	#2,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01aa0
	move.b	(a0)+,d0
	bra.s	.l01aa2
.l01b12:
	cmpi.b	#$20,d0
	bcs.w	.l01bfc
	cmpi.b	#$30,d0
	bcs.s	.l01b6a
	cmpi.b	#$3a,d0
	bcs.s	.l01ba0
	cmpi.b	#$41,d0
	bcs.s	.l01b6a
	cmpi.b	#$5b,d0
	bcs.w	.l01bca
	cmpi.b	#$61,d0
	bcs.s	.l01b6a
	cmpi.b	#$7b,d0
	bcs.w	.l01bca
	lea	upper_case_table(pc),a1
	suba.w	#$80,a1
	adda.w	d0,a1
	cmpi.b	#$9e,d0
	beq.s	.l01bb2
	cmpi.b	#$e1,d0
	beq.s	.l01bb2
	tst.b	d0
	bpl.s	.l01b6a
	move.w	d0,-(sp)
	move.b	(a1),d0
	cmp.b	$b0(a1),d0
	movem.w	(sp)+,d0
	bne.s	.l01bb2
.l01b6a:
	cmpi.b	#$ba,d0
	beq.s	.l01b96
	cmpi.b	#$60,d0
	beq.s	.l01b96
	cmpi.b	#$b9,d0
	beq.s	.l01b96
	cmpi.b	#$7e,d0
	beq.s	.l01b96
	btst	#$1e,d0
	bne.s	.l01b90
	cmpi.w	#$3,country_mode(a5)
	bne.s	.l01ba6
.l01b90:
	cmpi.b	#$5e,d0
	bne.s	.l01ba6
.l01b96:
	tst.l	d0
	bmi.s	.l01bc4
	move.b	d0,dead_key(a5)
	bra.s	.l01bc4
.l01ba0:
	cmpi.b	#$30,d7
	bra.s	.l01baa
.l01ba6:
	cmpi.b	#$25,d7
.l01baa:
	bne.s	.l01bfc
.l01bac:
	moveq	#-1,d1
	bra.w	.l01aa2
.l01bb2:
	cmpi.b	#$55,d7
	bne.s	.l01bba
	move.b	(a1),d0
.l01bba:
	cmpi.b	#$4c,d7
	bne.s	.l01bc4
	move.b	$b0(a1),d0
.l01bc4:
	cmpi.b	#$25,d7
	bra.s	.l01be2
.l01bca:
	cmpi.b	#$55,d7
	bne.s	.l01bd4
	andi.b	#$df,d0
.l01bd4:
	cmpi.b	#$4c,d7
	bne.s	.l01bde
	ori.b	#$20,d0
.l01bde:
	cmpi.b	#$41,d7
.l01be2:
	beq.s	.l01bac
	cmpi.b	#$b6,d7
	beq.s	.l01bac
	cmpi.b	#$85,d7
	beq.s	.l01bac
	tst.w	country_mode(a5)
	beq.s	.l01bfc
	cmpi.b	#$41,d7
	beq.s	.l01bac
.l01bfc:
	cmpi.b	#$25,d7
	beq.s	.l01c4a
	cmpi.b	#$30,d7
	beq.s	.l01c4a
	cmpi.b	#$41,d7
	beq.s	.l01c4a
	cmpi.b	#$85,d7
	beq.s	.l01c4a
	cmpi.b	#$b6,d7
	beq.s	.l01c4a
	cmpi.b	#$4c,d7
	beq.s	.l01c4a
	cmpi.b	#$55,d7
	beq.s	.l01c4a
	cmpi.b	#$4d,d7
	beq.s	.l01c4a
	bra.w	err_syntax
.l01c30:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01c4a
	moveq	#0,d1
	bra.s	.l01c4a
.l01c3e:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01c4a
	moveq	#-1,d1
.l01c4a:
	bra.w	.l01aa2
.l01c4e:
	tst.w	d1
	beq.w	.l019ee
	tst.b	dead_key_used(a5)
	bne.s	.l01c88
	tst.b	insert_mode(a5)
	beq.s	.l01c8e
	cmp.w	d3,d4
	beq.s	.l01c8e
	move.w	d0,-(sp)
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l01c78
	addq.w	#1,d4
.l01c78:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l01c78
	bsr.w	edit_redraw
	move.w	(sp)+,d0
.l01c88:
	move.b	dead_key(a5),dead_key_used(a5)
.l01c8e:
	move.b	d0,0(a3,d3.w)
	bsr.w	print_char_to_cmd_channel
	tst.b	dead_key(a5)
	beq.s	.l01caa
	moveq	#68,d0
	bsr.w	print_esc
	st	dead_key_used(a5)
	bra.w	.l019ee
.l01caa:
	addq.w	#1,d3
	cmp.w	d3,d4
	bcc.w	.l019ee
	addq.w	#1,d4
	bra.s	.l01ce6
.l01cb6:
	swap	d0
	cmpi.b	#$e,d0                          ; Backspace
	bne.s	.l01cea
	tst.w	d3
	beq.s	.l01ce6
	cmp.w	d3,d4
	beq.s	.l01cfa
	tst.b	insert_mode(a5)
	bne.s	.l01cfa
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc
	moveq	#32,d0
	bsr.w	print_char_to_cmd_channel
	moveq	#68,d0
	bsr.w	print_esc
	move.b	#$20,0(a3,d3.w)
.l01ce6:
	bra.w	.l019ee
.l01cea:
	cmpi.b	#$53,d0                         ; Delete
	bne.s	.l01d1a
	tst.w	d3
	beq.s	.l01d02
	tst.b	insert_mode(a5)
	bne.s	.l01d02
.l01cfa:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc
.l01d02:
	move.w	d4,d7
	sub.w	d3,d7
	beq.s	.l01ce6
	subq.w	#1,d4
	lea	0(a3,d3.w),a2
.l01d0e:
	move.b	1(a2),(a2)+
	dbra	d7,.l01d0e
	bsr.s	edit_redraw
	bra.s	.l01ce6
.l01d1a:
	cmpi.b	#$52,d0                         ; Insert (Shift+Insert toggles insert mode)
	bne.s	.l01d52
	btst	#$a,d0
	beq.s	.l01d2e
	not.b	insert_mode(a5)
	bra.w	.l019ee
.l01d2e:
	cmp.w	d3,d4
	beq.s	.l01ce6
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l01d44
	addq.w	#1,d4
.l01d44:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l01d44
	bsr.s	edit_redraw
	bra.s	.l01ce6
.l01d52:
	cmpi.b	#$4d,d0                         ; cursor right
	bne.s	.l01d68
	cmp.w	d3,d4
	beq.s	.l01ce6
	addq.w	#1,d3
	moveq	#67,d0
	bsr.w	print_esc
	bra.w	.l019ee
.l01d68:
	cmpi.b	#$4b,d0                         ; cursor left
	bne.s	.l01d8a
	tst.w	d3
	bne.s	.l01d7e
	btst	#$1e,d7
	beq.w	.l019ee
	moveq	#-2,d0
	bra.s	edit_line_exit
.l01d7e:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc
	bra.w	.l019ee
.l01d8a:
	bra.w	.l019ee

;------------------------------------------------------------------------------
; Redraws the edited line from the cursor to the end (cursor hidden meanwhile), then puts the cursor back.
;------------------------------------------------------------------------------
edit_redraw:
	movea.l	linea_mouse_ptr(a5),a0
	move.w	$100(a0),d0
	move.w	d0,-(sp)
	bne.s	.l01da0
	moveq	#102,d0
	bsr.w	print_esc
.l01da0:
	lea	0(a3,d3.w),a2
	move.w	d4,d7
	sub.w	d3,d7
	bra.s	.l01db6
.l01daa:
	moveq	#1,d0
	bsr.w	print_char_to_cmd_channel
	move.b	(a2)+,d0
	bsr.w	print_char_to_cmd_channel
.l01db6:
	dbra	d7,.l01daa
	move.b	d6,d0
	bne.s	.l01dde
	moveq	#32,d0
	bsr.w	print_char_to_cmd_channel
	move.w	d4,d7
	sub.w	d3,d7
.l01dc8:
	moveq	#68,d0
	bsr.w	print_esc
.l01dce:
	dbra	d7,.l01dc8
	move.w	(sp)+,d0
	bne.s	.l01ddc
	moveq	#101,d0
	bsr.w	print_esc
.l01ddc:
	rts
.l01dde:
	move.w	d5,d7
	sub.w	d4,d7
	bra.s	.l01de8
.l01de4:
	bsr.w	print_char_to_cmd_channel
.l01de8:
	dbra	d7,.l01de4
	move.w	d5,d7
	sub.w	d3,d7
	bra.s	.l01dce

;------------------------------------------------------------------------------
; Return pressed: exit code 0.
;------------------------------------------------------------------------------
edit_line_return:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Ends edit_line with the exit code d0 (redraws with blanks when a fill char was used).
;------------------------------------------------------------------------------
edit_line_exit:
	addq.l	#2,sp
	tst.b	d6
	beq.s	.l01e02
	moveq	#32,d6
	move.l	d0,-(sp)
	bsr.s	edit_redraw
	move.l	(sp)+,d0
.l01e02:
	rts

;------------------------------------------------------------------------------
; Looks in the mask for an exit-key definition ('X' + ASCII, 'S' + scan code) matching the key d0; if found,\nends
; edit_line with that key. Also notes the '<' / '>' flags.
;------------------------------------------------------------------------------
edit_check_exit_key:
	movea.l	a4,a0
	move.w	4(sp),d2
	bra.s	.l01e18
.l01e0c:
	subq.w	#1,d2
	addq.l	#1,a0
.l01e10:
	subq.w	#1,d2
	bmi.w	err_syntax
	addq.l	#1,a0
.l01e18:
	subq.w	#1,d2
	bpl.s	.l01e1e
	rts
.l01e1e:
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l01e18
	cmpi.b	#$5e,d7
	beq.s	.l01e18
	cmpi.b	#$61,d7
	bcs.s	.l01e36
	subi.b	#$20,d7
.l01e36:
	cmpi.b	#$43,d7
	beq.s	.l01e0c
	cmpi.b	#$2b,d7
	beq.s	.l01e10
	cmpi.b	#$2d,d7
	beq.s	.l01e10
	cmpi.b	#$3e,d7
	bne.s	.l01e52
	bset	#$1f,d7
.l01e52:
	cmpi.b	#$3c,d7
	bne.s	.l01e5c
	bset	#$1e,d7
.l01e5c:
	move.l	d0,d1
	cmpi.b	#$58,d7
	beq.s	.l01e6c
	swap	d1
	cmpi.b	#$53,d7
	bne.s	.l01e18
.l01e6c:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d1
	bne.s	.l01e18
	addq.l	#4,sp
	bra.w	edit_line_exit

;------------------------------------------------------------------------------
; Reads the next byte from the buffered file channel a3 (+8 buffer, +$c buffer size, +$e position); refills the\nbuffer
; with Fread (a short read is ended by ^Z). Out: d0 = the byte, d1 = position. Errors -> mod_182.
; Piece $14e of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
file_read_byte:
	moveq	#0,d1
	move.w	$e(a3),d1
	movea.l	8(a3),a4
	cmp.w	$c(a3),d1
	bne.s	.l01eb4
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
	cmp.w	$c(a3),d0
	beq.s	.l01eae
	move.b	#$1a,0(a4,d0.w)
.l01eae:
	clr.w	$e(a3)
	clr.w	d1
.l01eb4:
	moveq	#0,d0
	move.b	0(a4,d1.w),d0
	rts

;------------------------------------------------------------------------------
; INPUT of a single: reads a number (double) and converts it to single.
; jsr $14a4(a5): INPUT of a single: reads a number (rt_input_double) and converts it to single d0/d1
;------------------------------------------------------------------------------
rt_input_single:
	bsr.w	rt_input_double
	bra.w	rt_double_to_single

;------------------------------------------------------------------------------
; CLOSE channel d0 (0: all channels 1-16).
; jsr $14a8(a5): CLOSE channel d0 (0: all channels 1-16)
;------------------------------------------------------------------------------
rt_close:
	subq.w	#1,d0
	bcc.s	close_channel
	moveq	#15,d0
.l01eca:
	move.w	d0,-(sp)
	bsr.s	close_channel
	move.w	(sp)+,d0
	subq.w	#1,d0
	bne.s	.l01eca

;------------------------------------------------------------------------------
; Closes channel d0+1: flushes an output buffer (^Z appended) with Fwrite, Fclose, then frees the channel's
; buffer\n(moves the memory above it down) and empties FIELD strings that pointed into it.
;------------------------------------------------------------------------------
close_channel:
	move.l	a3,-(sp)
	andi.w	#$f,d0
	move.w	d0,d2
	move.w	d0,d3
	addq.w	#1,d3
	cmp.w	cmd_channel(a5),d3
	bne.s	.l01eea
	clr.w	cmd_channel(a5)
.l01eea:
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	move.w	(a3),d4
	beq.s	.l01f58
	move.b	3(a3),d0
	cmpi.b	#$4b,d0                         ; 'K' channel
	bne.s	.l01f04
	subq.b	#1,kbd_channels_open(a5)
.l01f04:
	cmpi.b	#$4f,d0                         ; output file: flush the buffer
	bne.s	.l01f32
	movea.l	8(a3),a0
	moveq	#0,d0
	move.w	$e(a3),d0
	move.b	#$1a,0(a0,d0.w)
	addq.w	#1,d0
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
.l01f32:
	subq.w	#3,d4
	bcs.s	.l01f48
	move.w	(a3),-(sp)
	move.w	#$3e,-(sp)
	clr.l	(a3)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
.l01f48:
	clr.l	(a3)
	moveq	#0,d4
	move.w	$c(a3),d4
	addq.w	#1,d4
	andi.w	#$fffe,d4
	bne.s	.l01f5c
.l01f58:
	movea.l	(sp)+,a3
	rts
.l01f5c:
	movea.l	8(a3),a4
	lea	$1da(a5),a1
	moveq	#15,d0
.l01f66:
	cmpa.l	(a1),a4
	bcc.s	.l01f6c
	sub.l	d4,(a1)
.l01f6c:
	adda.w	#$10,a1
	dbra	d0,.l01f66
	adda.l	d4,a4
	neg.l	d4
	bsr.w	heap_shift
	movea.l	string_heap_ptr_2(a5),a0
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l01fa2
.l01f88:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bpl.s	.l01fa0
	bclr	#$1f,d3
	movea.l	d3,a1
	cmpa.l	(a1),a0
	bne.s	.l01fa0
	cmp.w	(a0),d2
	bne.s	.l01fa0
	move.l	a5,(a1)+
	clr.w	(a1)
.l01fa0:
	adda.l	d0,a0
.l01fa2:
	cmpa.l	d1,a0
	bcs.s	.l01f88
	bra.s	.l01f58

;------------------------------------------------------------------------------
; CHAIN file name d0/d1 (d2 = line to start at): keeps the COMMON variables at the top of the string area,
; CLEARs,\nfrees memory, loads the new program (header, code, relocation), sets up memory again and starts it (GOTO the
; line\nif given). Read errors -> mod_182 / mod_14f.
; jsr $14ac(a5): CHAIN file d0/d1 (d2 = line, 0 = start): keeps COMMON variables, CLEARs, loads and relocates the new
; program and starts it
;------------------------------------------------------------------------------
rt_chain:
	move.w	d2,input_prompt_flag(a5)
	bsr.w	str_garbage_collect
	lea	work_buffer(a5),a1
	bsr.w	make_prg_filename
	bsr.w	fopen_read
	move.w	d0,load_file_handle(a5)
	movea.l	string_area_end(a5),a0
	movea.l	stack_top(a5),a1
	subq.l	#4,a1
	move.l	common_size(a5),d5
	suba.l	d5,a1
	divu.w	#$6,d5
	bra.s	.l02022
.l01fd6:
	move.w	(a1)+,d2
	movea.l	(a1)+,a2
	move.l	a0,-(sp)
	tst.b	d2
	bmi.s	.l02004
	move.l	#$6000a,d0
	subq.b	#2,d2
	bcs.s	.l01ff2
	move.l	#$20004,d0
	subq.b	#2,d2
.l01ff2:
	addq.b	#1,d2
	bmi.s	.l01ff8
	swap	d0
.l01ff8:
	adda.w	d0,a2
	bra.s	.l01ffe
.l01ffc:
	move.b	-(a2),-(a0)
.l01ffe:
	dbra	d0,.l01ffc
	bra.s	.l02020
.l02004:
	move.w	4(a2),d1
	movea.l	(a2),a2
	move.w	d1,d0
	addq.b	#1,d0
	andi.w	#$fffe,d0
	adda.w	d0,a2
	lsr.w	#1,d0
	bra.s	.l0201a
.l02018:
	move.w	-(a2),-(a0)
.l0201a:
	dbra	d0,.l02018
	move.w	d1,-(a0)
.l02020:
	move.l	(sp)+,-(a0)
.l02022:
	dbra	d5,.l01fd6
	move.l	string_area_end(a5),d0
	sub.l	a0,d0
	move.l	d0,temp_string_reserve(a5)
	st	keep_common(a5)
	bsr.w	rt_clear
	bsr.w	free_stack_and_strings
	bsr.w	free_program_block
	pea	work_buffer(a5)
	pea	$1c.w
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	error_62_input_past_end         ; header not read: ERROR 62
	movea.l	basepage(a5),a0
	move.l	$41e(a5),$14(a0)
	move.l	$422(a5),$1c(a0)
	move.w	#$1,(sp)
	move.w	load_file_handle(a5),-(sp)
	move.l	$41a(a5),-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.w	error_62_input_past_end
	lea	work_buffer(a5),a0
	move.l	a0,(sp)
	pea	$30.w
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	error_62_input_past_end
	lea	work_buffer(a5),a0
	move.l	a0,program_data(a5)
	bsr.w	copy_program_header
	movea.l	program_data(a5),a0
	movea.l	basepage(a5),a1
	move.l	a0,$10(a1)
	adda.l	$14(a1),a0
	move.l	a0,$18(a1)
	movea.l	program_data(a5),a0
	lea	$30(a0),a0
	move.l	a0,(sp)
	move.l	d0,-(sp)
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	error_62_input_past_end
	bsr.w	fclose_load_file
	bsr.w	relocate_program
	moveq	#48,d0
	movea.l	program_data(a5),a0
	add.l	(a0),d0
	add.l	4(a0),d0
	add.l	8(a0),d0
	move.l	d0,-(sp)
	move.l	program_data(a5),-(sp)
	move.l	#$4a0000,-(sp)
	trap	#1                              ; Mshrink
	lea	$c(sp),sp
	bsr.w	set_var_base
	bsr.w	alloc_stack_and_strings
	bsr.w	rt_clear
	sf	keep_common(a5)
	moveq	#0,d0
	move.w	input_prompt_flag(a5),d0
	bne.s	.l02136
	movea.l	program_code(a5),a0
	jmp	(a0)
.l02136:
	bsr.s	rt_goto_line
	jmp	(a0)

;------------------------------------------------------------------------------
; GOTO line d0: finds the line in the line-number table (binary search). Out: a0 = address. Not found -> ERROR 8.
; jsr $14b0(a5): line number d0 to code address a0 (binary search of the line table), for GOTO/GOSUB/RESTORE to a
; computed line; not found -> ERROR 8
;------------------------------------------------------------------------------
rt_goto_line:
	movea.l	program_data_start(a5),a0
	movea.l	program_data(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
.l02148:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l02156
	subq.l	#3,a2
.l02156:
	cmp.w	(a2),d0
	bcs.s	.l02160
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l02164
.l02160:
	movea.l	a2,a1
	subq.l	#6,a1
.l02164:
	cmpa.l	a0,a1
	bcc.s	.l02148
	subq.l	#6,a0
	cmp.w	(a0)+,d0
	bne.s	error_8_undefined_label
	movea.l	(a0),a0
	adda.l	program_code(a5),a0
	rts

;------------------------------------------------------------------------------
; Finds the label named by the string d0/d1 (first 8 characters) in the label table. Out: a0 = address.\nNot found ->
; ERROR 8.
; jsr $14b4(a5): the label named by the string d0/d1 (first 8 chars) to code address a0, for RESTORE/GOTO/GOSUB to it;
; not found -> ERROR 8
;------------------------------------------------------------------------------
rt_find_label:
	movea.l	d0,a0
	movea.l	a5,a1
	clr.l	(a5)
	clr.l	4(a5)
	subq.w	#8,d1
	bcs.s	.l02186
	moveq	#0,d1
.l02186:
	addq.w	#8,d1
	bra.s	.l0218c
.l0218a:
	move.b	(a0)+,(a1)+
.l0218c:
	dbra	d1,.l0218a
	movem.l	(a5),d0-d1
	movea.l	program_data(a5),a2
	movea.l	(a2)+,a0
	adda.l	(a2)+,a0
	adda.l	program_code(a5),a0
	movea.l	a0,a1
	adda.l	(a2)+,a1
	bra.s	.l021b0
.l021a6:
	cmp.l	(a0)+,d0
	bne.s	.l021ae
	cmp.l	(a0),d1
	beq.s	label_found
.l021ae:
	addq.l	#8,a0
.l021b0:
	cmpa.l	a1,a0
	bcs.s	.l021a6

;------------------------------------------------------------------------------
; Raises ERROR 8 (line or label not found).
; Piece $184 of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
error_8_undefined_label:
	moveq	#8,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Out: a0 = address of the label found.
;------------------------------------------------------------------------------
label_found:
	movea.l	4(a0),a0
	adda.l	program_code(a5),a0
	rts

;------------------------------------------------------------------------------
; KEY n,s$: stores the string d0/d1 (at most 32 characters) as the function key n (d2, 1-20) in $8f8(a5).
; jsr $14b8(a5): KEY n,s$: sets function key d2 to the string d0/d1 (at most 32 characters)
;------------------------------------------------------------------------------
rt_key:
	subq.w	#1,d2
	moveq	#32,d3
	cmp.w	d3,d2
	bcc.s	.l021e8
	cmp.w	d3,d1
	scc	d4
	bcs.s	.l021d4
	move.w	d3,d1
.l021d4:
	movea.l	d0,a0
	asl.w	#5,d2
	lea	function_key_strings(a5),a1
	adda.w	d2,a1
	bra.s	.l021e2
.l021e0:
	move.b	(a0)+,(a1)+
.l021e2:
	dbra	d1,.l021e0
	and.b	d4,(a1)
.l021e8:
	rts

;------------------------------------------------------------------------------
; DEG (d0 = 1) or RAD (d0 = 0): sets the radian flag $346(a5).
; jsr $14bc(a5): DEG (d0 = 1) or RAD (d0 = 0): sets the angle mode flag
;------------------------------------------------------------------------------
rt_deg_rad:
	tst.w	d0
	seq	rad_mode(a5)
	rts

;------------------------------------------------------------------------------
; Compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of (right - left).
; jsr $14c0(a5): compares the string d2/d3 (left) with d0/d1 (right): flags as for cmp of right - left
;------------------------------------------------------------------------------
rt_string_compare:
	movem.l	d4/a0-a1,-(sp)
	movea.l	d0,a0
	movea.l	d2,a1
	move.w	d1,d4
	cmp.w	d1,d3
	bcc.s	.l02202
	move.w	d3,d4
.l02202:
	cmp.w	d4,d4
	bra.s	.l02208
.l02206:
	cmpm.b	(a1)+,(a0)+
.l02208:
	dbne	d4,.l02206
	bne.s	.l02216
	cmp.w	d3,d1
	movem.l	(sp)+,d4/a0-a1
	rts
.l02216:
	bcc.s	.l02220
	moveq	#-1,d4
	movem.l	(sp)+,d4/a0-a1
	rts
.l02220:
	moveq	#1,d4
	movem.l	(sp)+,d4/a0-a1
	rts

;------------------------------------------------------------------------------
; Calls sub_08906 (preserving d4-d7/a2).
; jsr $14c4(a5): single power d0/d1 = d0/d1 (base) ^ d2/d3 (exponent) (keeps d4-d7/a2); negative base needs an integer
; exponent, else ERROR 5
;------------------------------------------------------------------------------
rt_single_pow:
	movem.l	d4-d7/a2,-(sp)
	bsr.w	fp_pow_single
	movem.l	(sp)+,d4-d7/a2
	rts

;------------------------------------------------------------------------------
; Calls sub_08970 (preserving d6-d7/a2-a3).
; jsr $14c8(a5): double power d0/d1/d4 = d0/d1/d4 (base) ^ d2/d3/d5 (exponent) (keeps d6-d7/a2-a3)
;------------------------------------------------------------------------------
rt_double_pow:
	movem.l	d6-d7/a2-a3,-(sp)
	bsr.w	fp_pow_double
	movem.l	(sp)+,d6-d7/a2-a3

;------------------------------------------------------------------------------
; rts (end of rt_14c8).
;------------------------------------------------------------------------------
rts_0224a:
	rts

;------------------------------------------------------------------------------
; ON ERROR GOTO: stores the handler address a0 in $362(a5) (0 = off).
; jsr $14cc(a5): ON ERROR GOTO: stores the handler address a0 (0 = off)
;------------------------------------------------------------------------------
rt_on_error_goto:
	move.l	a0,on_error_target(a5)
	rts

;------------------------------------------------------------------------------
; @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32.
; jsr $14d0(a5): @(row d0, column d1) in a PRINT: out d0/d1 = temporary string ESC 'Y' row+32 column+32
;------------------------------------------------------------------------------
rt_print_at:
	move.l	a0,-(sp)
	addi.b	#$20,d0
	addi.b	#$20,d1
	move.b	d0,-(sp)
	move.b	d1,1(sp)
	moveq	#4,d1
	bsr.w	str_alloc
	move.w	#$1b59,(a0)+                    ; ESC Y
	move.w	(sp)+,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; DET of the matrix a0 (d0/d1 = upper bounds, d4 = element type, only singles/doubles else mod_187):\ncomputes the
; determinant (mod_188, sub_0957a).
; jsr $14d4(a5): DET of the square matrix a0 (d0/d1 = bounds, d4 = type: single/double, else ERROR 5): returns the
; determinant
;------------------------------------------------------------------------------
rt_det:
	addq.w	#1,d0
	addq.w	#1,d1
	move.b	d4,mat_type(a5)
	subq.b	#2,d4
	bcc.w	err_illegal_function_call
	movem.l	d2-d3/d5-d7/a0-a4,-(sp)
	move.w	d1,d4
	move.w	d4,mat_size(a5)
	movea.l	a0,a3
	bsr.w	mat_elem_offset
	bsr.w	mat_det
	movem.l	(sp)+,d2-d3/d5-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; UPPER$: converts the string d0/d1 in place to upper case (ASCII a-z, and the Atari characters >= $80 via mod_17e).
; jsr $14d8(a5): UPPER$: converts the string d0/d1 to upper case in place (incl. Atari characters >= $80)
;------------------------------------------------------------------------------
rt_upper:
	movem.l	d0-d1/a0,-(sp)
	movea.l	d0,a0
	clr.w	d0
	bra.s	.l022b8
.l0229c:
	move.b	(a0),d0
	bmi.s	.l022b2
	cmpi.b	#$61,d0
	bcs.s	.l022b6
	cmpi.b	#$7b,d0
	bcc.s	.l022b6
	subi.b	#$20,d0
	bra.s	.l022b6
.l022b2:
	move.b	rts_0224a(pc,d0.w),d0
.l022b6:
	move.b	d0,(a0)+
.l022b8:
	dbra	d1,.l0229c
	movem.l	(sp)+,d0-d1/a0
	rts

; Upper-case table for the characters $80-$ff (indexed from loc_0224a + code).
; Piece $17e of the library
upper_case_table:
	dc.w	$809a,$9041,$8eb6,$8f80,$4545,$4549,$4949,$8e8f
	dc.w	$9092,$924f,$994f,$5555,$5999,$9a9b,$9c9d,$9e9f
	dc.w	$4149,$4f55,$a5a5,$414f,$a8a9,$aaab,$acad,$aeaf

; Base of the lower-case table: + code ($80-$ff) gives mod_17f (part of upper_case_table's tail).
lower_table_base:
	dc.w	$b7b8,$b2b2,$b5b5,$b6b7,$b8b9,$babb,$bcbd,$bebf
	dc.w	$c1c1,$c2c3,$c4c5,$c6c7,$c8c9,$cacb,$cccd,$cecf
	dc.w	$d0d1,$d2d3,$d4d5,$d6d7,$d8d9,$dadb,$dcdd,$dedf
	dc.w	$e0e1,$e2e3,$e4e5,$e6e7,$e8e9,$eaeb,$eced,$eeef
	dc.w	$f0f1,$f2f3,$f4f5,$f6f7,$f8f9,$fafb,$fcfd,$feff

;------------------------------------------------------------------------------
; LOWER$: converts the string d0/d1 in place to lower case (ASCII A-Z, and the Atari characters >= $80 via mod_17f).
; jsr $14dc(a5): LOWER$: converts the string d0/d1 to lower case in place
;------------------------------------------------------------------------------
rt_lower:
	movem.l	d0-d1/a0,-(sp)
	movea.l	d0,a0
	clr.w	d0
	bra.s	.l02368
.l0234c:
	move.b	(a0),d0
	bmi.s	.l02362
	cmpi.b	#$41,d0
	bcs.s	.l02366
	cmpi.b	#$5b,d0
	bcc.s	.l02366
	addi.b	#$20,d0
	bra.s	.l02366
.l02362:
	move.b	lower_table_base(pc,d0.w),d0
.l02366:
	move.b	d0,(a0)+
.l02368:
	dbra	d1,.l0234c
	movem.l	(sp)+,d0-d1/a0
	rts

; Lower-case table for the characters $80-$ff.
; Piece $17f of the library
lower_case_table:
	dc.w	$8781,$8283,$8485,$8687,$8889,$8a8b,$8c8d,$8486
	dc.w	$8291,$9193,$9495,$9697,$9894,$819b,$9c9d,$9e9f
	dc.w	$a0a1,$a2a3,$a4a4,$a6a7,$a8a9,$aaab,$acad,$aeaf
	dc.w	$b0b1,$b3b3,$b4b4,$85b0,$b1b9,$babb,$bcbd,$bebf
	dc.w	$c0c0,$c2c3,$c4c5,$c6c7,$c8c9,$cacb,$cccd,$cecf
	dc.w	$d0d1,$d2d3,$d4d5,$d6d7,$d8d9,$dadb,$dcdd,$dedf
	dc.w	$e0e1,$e2e3,$e4e5,$e6e7,$e8e9,$eaeb,$eced,$eeef
	dc.w	$f0f1,$f2f3,$f4f5,$f6f7,$f8f9,$fafb,$fcfd,$feff

;------------------------------------------------------------------------------
; MIRROR$: new temporary string = the string d0/d1 reversed.
; jsr $14e0(a5): MIRROR$: new temporary = the string d0/d1 reversed
;------------------------------------------------------------------------------
rt_mirror:
	movem.l	d1/a0-a1,-(sp)
	movea.l	d0,a1
	adda.w	d1,a1
	bsr.w	str_alloc
	bra.s	.l02402
.l02400:
	move.b	-(a1),(a0)+
.l02402:
	dbra	d1,.l02400
	movem.l	(sp)+,d1/a0-a1
	rts

; Per resolution (sshiftmd): number of planes*2 and bytes per line (8/160, 4/160, 2/80).
resolution_plane_params:
	dc.w	$0008,$00a0,$0004,$00a0,$0002,$0050

;------------------------------------------------------------------------------
; BITBLT conversion: copies a one-plane image (a0: header word 2, width, height, data) into the interleaved\nscreen
; format at a1, writing the plane data into the planes selected by the colour bits d0.
; jsr $14e4(a5): BITBLT conversion: copies a one-plane image a0 (header 2, width, height, data) into screen-format
; planes at a1 using colour bits d0; bad header -> ERROR 5
;------------------------------------------------------------------------------
rt_bitblt_convert:
	movem.l	d6-d7/a4,-(sp)
	moveq	#3,d7
	and.b	$44c.w,d7                       ; sshiftmd, screen resolution
	asl.w	#2,d7
	lea	resolution_plane_params(pc,d7.w),a4
	move.w	(a4)+,d7
	move.w	(a4)+,d6
	move.w	d7,d6
	cmpi.w	#$2,(a0)+
	bne.w	err_illegal_function_call
	move.w	d7,(a1)+
	movem.w	(a0)+,d1-d2
	move.w	d1,(a1)+
	move.w	d2,(a1)+
	addi.w	#$f,d1
	lsr.w	#4,d1
	mulu.w	d2,d1
.l02448:
	movem.l	d1/a0-a1,-(sp)
	lsr.w	#1,d0
	subx.l	d2,d2
	bra.s	.l0245c
.l02452:
	swap	d1
.l02454:
	move.w	(a0)+,d3
	and.w	d2,d3
	move.w	d3,(a1)
	adda.w	d6,a1
.l0245c:
	dbra	d1,.l02454
	swap	d1
	dbra	d1,.l02452
	movem.l	(sp)+,d1/a0-a1
	addq.l	#2,a1
	subq.w	#2,d7
	bne.s	.l02448
	movem.l	(sp)+,d6-d7/a4
	rts

;------------------------------------------------------------------------------
; BITBLT screen -> screen (both MFDBs the screen), via bitblt_common.
; jsr $14e8(a5): BITBLT with both MFDBs the same (screen -> screen in 3.57; the 3.05 header says memory -> memory), via
; bitblt_common; d0 = mode, d2-d5 = rectangles
;------------------------------------------------------------------------------
rt_bitblt_screen_to_screen:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	mfdb_screen(a5),a2
	lea	mfdb_screen(a5),a3
	suba.l	a0,a0
	suba.l	a1,a1
	sf	-(sp)
	bra.w	bitblt_common

;------------------------------------------------------------------------------
; CSRLIN: the cursor's row (vq_curaddress, VDI 5 escape 15).
; jsr $14ec(a5): CSRLIN: d0 = the cursor row
;------------------------------------------------------------------------------
rt_csrlin:
	movem.l	d1-d7/a0-a4,-(sp)
	move.l	#$50000,vdi_contrl(a5)                ; vq_curaddress (VDI 5, escape 15)
	move.w	#$f,$3da(a5)
	bsr.w	vdi_call
	moveq	#0,d0
	move.w	vdi_intout(a5),d0
	movem.l	(sp)+,d1-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; POS(0): the cursor's column (vq_curaddress) - 1.
; jsr $14f0(a5): POS(0): d0 = the cursor column
;------------------------------------------------------------------------------
rt_pos:
	movem.l	d1-d7/a0-a4,-(sp)
	move.l	#$50000,vdi_contrl(a5)
	move.w	#$f,$3da(a5)
	bsr.w	vdi_call
	moveq	#0,d0
	move.w	$3e8(a5),d0
	subq.w	#1,d0
	movem.l	(sp)+,d1-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; ERR: d0 = number of the last error.
; jsr $14f4(a5): ERR: d0 = number of the last error
;------------------------------------------------------------------------------
rt_err:
	moveq	#0,d0
	move.w	error_number(a5),d0
	rts

;------------------------------------------------------------------------------
; ERL: d0 = line number of the last error.
; jsr $14f8(a5): ERL: d0 = line number of the last error
;------------------------------------------------------------------------------
rt_erl:
	moveq	#0,d0
	move.w	error_line(a5),d0
	rts

;------------------------------------------------------------------------------
; ERR$: d0/d1 = message of the last error.
; jsr $14fc(a5): ERR$: d0/d1 = message of the last error
;------------------------------------------------------------------------------
rt_err_str:
	move.l	error_message_ptr(a5),d0
	move.w	error_message_len(a5),d1
	rts

;------------------------------------------------------------------------------
; MEMORY(n): Mallocs n bytes (cleared, linked into the block list $356(a5)); n negative: d0 = free memory\n(Malloc(-1)).
; Out: d0 = address. No memory -> mod_174.
; jsr $1500(a5): MEMORY(n): Mallocs d0 bytes (cleared, freed by CLEAR), out d0 = address; n negative: d0 = largest free
; block; no memory -> ERROR 7
;------------------------------------------------------------------------------
rt_memory:
	movem.l	d0-d2/a0-a2,-(sp)
	tst.l	d0
	bmi.s	.l02528
	bsr.s	malloc_tracked
	moveq	#0,d1
	move.l	(sp)+,d2
	addq.l	#1,d2
	lsr.l	#2,d2
	bcc.s	.l02502
	move.w	d1,(a0)+
.l02502:
	lsr.l	#1,d2
	bcc.s	.l02508
	move.l	d1,(a0)+
.l02508:
	lsr.l	#1,d2
	bcc.s	.l02518
	bra.s	.l02514
.l0250e:
	swap	d2
.l02510:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02514:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02518:
	dbra	d2,.l02510
	swap	d2
	dbra	d2,.l0250e
	movem.l	(sp)+,d1-d2/a0-a2
	rts
.l02528:
	move.w	#$48,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movem.l	(sp)+,d1-d2/a0-a2
	rts

;------------------------------------------------------------------------------
; MEMORY of a string: Mallocs a block and copies the string d0/d1 into it (0-terminated). Out: d0 = address.
; jsr $1504(a5): MEMORY of a string: Mallocs a NUL-terminated copy of the string d0/d1; out d0 = address
;------------------------------------------------------------------------------
rt_memory_string:
	movem.l	d0-d2/a0-a2,-(sp)
	moveq	#1,d0
	add.w	d1,d0
	bsr.s	malloc_tracked
	movea.l	(sp)+,a1
	move.l	(sp)+,d1
	bra.s	.l0254a
.l02548:
	move.b	(a1)+,(a0)+
.l0254a:
	dbra	d1,.l02548
	clr.b	(a0)
	movem.l	(sp)+,d2/a0-a2
	rts

;------------------------------------------------------------------------------
; Mallocs d0+4 bytes (rounded even), links the block into the list $356(a5) (freed by CLEAR).\nOut: d0/a0 = address
; behind the link. No memory -> mod_174.
;------------------------------------------------------------------------------
malloc_tracked:
	addq.l	#5,d0
	andi.w	#$fffe,d0
	move.l	d0,-(sp)
	move.w	#$48,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movea.l	d0,a0
	tst.l	d0
	ble.w	err_out_of_memory
	move.l	malloc_list(a5),(a0)
	move.l	a0,malloc_list(a5)
	addq.l	#4,a0
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; MOUSEX: d0 = mouse x (Line-A GCURX).
; jsr $1508(a5): MOUSEX: d0 = mouse x (Line-A)
;------------------------------------------------------------------------------
rt_mousex:
	move.l	a0,-(sp)
	movea.l	linea_mouse_ptr(a5),a0
	moveq	#0,d0
	move.w	(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MOUSEY: d0 = mouse y (Line-A GCURY).
; jsr $150c(a5): MOUSEY: d0 = mouse y (Line-A)
;------------------------------------------------------------------------------
rt_mousey:
	move.l	a0,-(sp)
	movea.l	linea_mouse_ptr(a5),a0
	moveq	#0,d0
	move.w	2(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MOUSEBUT: d0 = mouse buttons (Line-A MOUSE_BT).
; jsr $1510(a5): MOUSEBUT: d0 = mouse button state (Line-A)
;------------------------------------------------------------------------------
rt_mousebut:
	move.l	a0,-(sp)
	movea.l	linea_mouse_ptr(a5),a0
	moveq	#0,d0
	move.w	6(a0),d0
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; Jumps to check_pending_events (mod_14a).
; Piece $1f7 of the library (needs mod_14a)
;------------------------------------------------------------------------------
check_events_stub:
	bra.w	check_pending_events

;------------------------------------------------------------------------------
; Jumps to mod_1e9.
; Piece $14b of the library (needs mod_1e9)
;------------------------------------------------------------------------------
stub_mod_1e9:
	bra.w	ring_bell

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output (jumps to mod_140_part29).
; Piece $166 of the library (needs mod_179)
;------------------------------------------------------------------------------
output_char:
	bra.w	print_char_to_cmd_channel

;------------------------------------------------------------------------------
; Jumps to key_available.
; Piece $1ea of the library (needs mod_1f6)
;------------------------------------------------------------------------------
key_available_stub:
	bra.w	key_available

;------------------------------------------------------------------------------
; TIME$: d0/d1 = 'hh:mm:ss' (Tgettime).
; jsr $1514(a5): TIME$: d0/d1 = 'hh:mm:ss' (Tgettime)
;------------------------------------------------------------------------------
rt_time:
	movem.l	d2-d4/a0-a2,-(sp)
	move.w	#$2c,-(sp)
	bsr.w	rt_gemdos
	move.w	d0,d2
	addq.l	#2,sp
	moveq	#8,d1
	bsr.w	str_alloc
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
; Writes (d3 AND d4) as two decimal digits at (a0)+.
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
; DATE$: d0/d1 = the date (Tgetdate) as MM/DD/YY, DD.MM.YY or DD/MM/YY depending on the country setting $8f4(a5).
; jsr $1518(a5): DATE$: d0/d1 = the date (Tgetdate) as MM/DD/YY, DD.MM.YY or DD/MM/YY depending on the country mode
;------------------------------------------------------------------------------
rt_date:
	movem.l	d2-d5/a0-a2,-(sp)
	move.w	#$2a,-(sp)
	bsr.w	rt_gemdos
	move.w	d0,d2
	addq.l	#2,sp
	moveq	#8,d1
	bsr.w	str_alloc
	move.w	d2,d3
	moveq	#47,d5
	move.w	country_mode(a5),d4
	bne.s	.l02658
	lsr.w	#5,d3
	moveq	#15,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	moveq	#31,d4
	move.w	d2,d3
.l02638:
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#8,d3
	lsr.w	#1,d3
	addi.w	#$50,d3
	moveq	#100,d4
	cmp.w	d4,d3
	bcs.s	.l0264e
	sub.w	d4,d3
.l0264e:
	moveq	#127,d4
	bsr.s	two_digits
	movem.l	(sp)+,d2-d5/a0-a2
	rts
.l02658:
	subq.w	#2,d4
	bne.s	.l0265e
	moveq	#46,d5
.l0265e:
	moveq	#31,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#5,d3
	moveq	#15,d4
	bra.s	.l02638

;------------------------------------------------------------------------------
; EOF(channel d0): d0 = -1 at the end of the file (next byte ^Z), else 0. Random files: position test.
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
.l02686:
	beq.w	err_bad_file_mode
	cmpi.b	#$52,3(a3)
	beq.s	.l026ae
	cmpi.b	#$4f,3(a3)
	beq.s	.l02686
	bsr.w	file_read_byte
	cmpi.b	#$1a,d0
	seq	d0
.l026a4:
	ext.w	d0
	ext.l	d0
	movem.l	(sp)+,d1-d2/a0-a4
	rts
.l026ae:
	tst.w	$e(a3)
	sne	d0
	bra.s	.l026a4

;------------------------------------------------------------------------------
; LOF(channel d0): length of the file (Fseek to the end and back); for random files in records.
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
.l026d0:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l026d0
	cmpi.b	#$4f,3(a3)
	beq.s	.l026d0
	move.w	#$1,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.s	seek_error_check
	addq.l	#8,sp
	clr.w	(sp)
	move.w	(a3),-(sp)
	move.l	d0,-(sp)
	move.w	#$2,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	move.l	d0,d3
	bmi.s	seek_error_check
	addq.l	#8,sp
	move.w	#$42,(sp)
	bsr.w	rt_gemdos

;------------------------------------------------------------------------------
; GEMDOS error -> mod_182; else drops the Fseek arguments.
; Piece $18a of the library (needs mod_182)
;------------------------------------------------------------------------------
seek_error_check:
	bmi.w	err_tos
	lea	$a(sp),sp

;------------------------------------------------------------------------------
; Returns the byte count d3, divided by the record length for random ('R') files.
;------------------------------------------------------------------------------
lof_loc_result:
	move.l	d3,d0
	cmpi.b	#$52,3(a3)
	bne.s	.l0274a
	tst.w	$c(a3)
	beq.s	.l0274a
	move.l	d3,d1
	clr.w	d1
	swap	d1
	divu.w	$c(a3),d1
	move.w	d1,d0
	move.w	d3,d1
	swap	d0
	divu.w	$c(a3),d1
	move.w	d1,d0
.l0274a:
	movem.l	(sp)+,d1-d3/a0-a4
	rts

;------------------------------------------------------------------------------
; LOC(channel d0): the current file position (Fseek(0,h,1)); for random files in records.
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
.l0276a:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l0276a
	cmpi.b	#$4f,3(a3)
	beq.s	.l0276a
	move.w	#$1,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bmi.s	seek_error_check
	lea	$a(sp),sp
	move.l	d0,d3
	bra.s	lof_loc_result

;------------------------------------------------------------------------------
; HEX$ of the long d0.
; jsr $1528(a5): HEX$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_hex:
	movem.l	d2-d6/a0,-(sp)
	moveq	#16,d6
	move.l	d0,d2
	moveq	#10,d1
	bsr.w	str_alloc
	bra.w	long_to_string_base

;------------------------------------------------------------------------------
; OCT$ of the long d0.
; jsr $152c(a5): OCT$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_oct:
	movem.l	d2-d6/a0,-(sp)
	moveq	#8,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc
	bra.w	long_to_string_base

;------------------------------------------------------------------------------
; BIN$ of the long d0.
; jsr $1530(a5): BIN$ of the long d0: out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_bin:
	movem.l	d2-d6/a0,-(sp)
	moveq	#2,d6
	move.l	d0,d2
	moveq	#34,d1
	bsr.w	str_alloc
	bra.w	long_to_string_base

;------------------------------------------------------------------------------
; FRE: no argument / FRE(0): garbage collection, then the free string space; FRE("x:"): free space on drive x (Dfree).
; jsr $1534(a5): FRE: argument empty or a number: garbage collect, d0 = free string space; FRE("x:"): d0 = free bytes on
; drive x (Dfree)
;------------------------------------------------------------------------------
rt_fre:
	subq.w	#2,d1
	bcs.s	.l02808
	bmi.s	.l0280c
	move.l	a0,-(sp)
	movea.l	d0,a0
	move.b	(a0)+,d0
	cmpi.b	#$3a,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02808
	subi.b	#$40,d0
	andi.w	#$1f,d0
	move.w	d0,-(sp)
	pea	work_buffer(a5)
	move.w	#$36,-(sp)
	bsr.w	rt_gemdos
	addq.l	#8,sp
	move.w	$422(a5),d0
	mulu.w	$426(a5),d0
	mulu.w	$41a(a5),d0
	rts
.l02808:
	bsr.w	str_garbage_collect
.l0280c:
	move.l	temp_string_ptr(a5),d0
	sub.l	string_heap_top(a5),d0
	rts

;------------------------------------------------------------------------------
; LPOS: d0 = the printer column $2e4(a5).
; jsr $1538(a5): LPOS: d0 = the printer column
;------------------------------------------------------------------------------
rt_lpos:
	move.l	#$0,d0
	move.w	printer_column(a5),d0
	rts

;------------------------------------------------------------------------------
; USR: calls the machine code routine at $f0(a5) (DEF USR) with a0 = $40(a5); none set -> ERROR 15.
; jsr $153c(a5): USR: calls the DEF USR machine code routine with a0 = parameter; none set -> ERROR 15
;------------------------------------------------------------------------------
rt_usr:
	movem.l	d1-d7/a0-a6,-(sp)
	tst.l	usr_address(a5)
	beq.s	.l0283c
	movea.l	usr_address(a5),a1
	lea	program_data_start(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d1-d7/a0-a6
	rts
.l0283c:
	moveq	#15,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; INPUT$(n[,channel]): reads d0 characters from the input channel. Out: d0/d1 = temporary string.
; jsr $1540(a5): INPUT$(n[,channel]): reads d0 characters from the input channel (chosen with rt_input_channel); out
; d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_input_chars:
	movem.l	d2-d3/a0-a3,-(sp)
	move.w	d0,d1
	bsr.w	str_alloc
	movem.l	d0-d1,-(sp)
	move.w	d1,d3
	movea.l	a0,a3
	bra.s	.l02864
.l02856:
	movem.l	d3/a3,-(sp)
	bsr.w	input_char
	movem.l	(sp)+,d3/a3
	move.b	d0,(a3)+
.l02864:
	dbra	d3,.l02856
	movem.l	(sp)+,d0-d3/a0-a3
	rts

;------------------------------------------------------------------------------
; INKEY$: d0/d1 = the key pressed (4 bytes: scan code word, ASCII), or an empty string. Runs pending events.
; jsr $1544(a5): INKEY$: d0/d1 = the key pressed (4 bytes: scan code word, ASCII) or empty; runs pending events
;------------------------------------------------------------------------------
rt_inkey:
	movem.l	d2/a0-a2,-(sp)

;------------------------------------------------------------------------------
; Part of INKEY$: tests for a key with events disabled.
;------------------------------------------------------------------------------
inkey_check_key:
	subq.b	#1,events_disabled(a5)
	bsr.w	key_available

;------------------------------------------------------------------------------
; Part of INKEY$: re-enables events and runs pending ones.
;------------------------------------------------------------------------------
inkey_run_events:
	move.w	sr,d0
	addq.b	#1,events_disabled(a5)
	bmi.s	.l02886
	bsr.w	check_pending_events
.l02886:
	move.w	d0,sr
	beq.s	.l0289e
	bsr.w	input_char
	move.l	d0,d2
	moveq	#4,d1
	bsr.w	str_alloc
	move.l	d2,(a0)
	movem.l	(sp)+,d2/a0-a2
	rts
.l0289e:
	moveq	#0,d1
	move.l	a5,d0
	movem.l	(sp)+,d2/a0-a2
	rts

;------------------------------------------------------------------------------
; CHR$(d0): one-character temporary string.
; jsr $1548(a5): CHR$(d0): out d0/d1 = one-character temporary string
;------------------------------------------------------------------------------
rt_chr:
	move.l	a0,-(sp)
	move.b	d0,-(sp)
	moveq	#1,d1
	bsr.w	str_alloc
	move.b	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; VAL of the string d0/d1: d0/d1/d4 = the double (empty string -> mod_1ca).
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
; STRING$(d1, d0): temporary string of d1 times the character d0.
; jsr $1550(a5): STRING$(count d1, character d0): out d0/d1 = temporary string
;------------------------------------------------------------------------------
rt_string_fill:
	movem.l	a0,-(sp)
	move.w	d2,-(sp)
	move.w	d1,-(sp)
	move.w	d0,d2
	bsr.w	str_alloc
	bra.s	.l028e4
.l028e2:
	move.b	d2,(a0)+
.l028e4:
	dbra	d1,.l028e2
	move.w	(sp)+,d1
	move.w	(sp)+,d2
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; INSTR: finds d0/d1 in the string d2/d3 from position d4. Out: d0 = position (1-based) or 0.
; jsr $1554(a5): INSTR: finds d0/d1 in the string d2/d3 from position d4 (1 when left out); out d0 = position or 0
;------------------------------------------------------------------------------
rt_instr:
	movem.l	d5/a0-a1,-(sp)
	move.w	d4,d5
	subq.w	#1,d4
	add.l	d4,d2
	sub.w	d1,d3
	bcs.s	.l0293e
	sub.w	d4,d3
	bcs.s	.l0293e
	add.w	d3,d5
	swap	d5
	subq.w	#1,d1
	bcs.s	.l02934
	subq.w	#1,d1
	movea.l	d0,a0
	move.b	(a0)+,d4
	move.l	a0,d0
.l02912:
	movea.l	d2,a1
.l02914:
	cmp.b	(a1)+,d4
	dbeq	d3,.l02914
	bne.s	.l0293e
	move.w	d1,d5
	bmi.s	.l02934
	move.l	a0,d0
	move.l	a1,d2
.l02924:
	cmpm.b	(a0)+,(a1)+
	dbne	d5,.l02924
	beq.s	.l02934
	movea.l	d0,a0
	dbra	d3,.l02912
	bra.s	.l0293e
.l02934:
	swap	d5
	sub.w	d3,d5
	moveq	#0,d0
	move.w	d5,d0
	bra.s	.l02940
.l0293e:
	moveq	#0,d0
.l02940:
	movem.l	(sp)+,d5/a0-a1
	rts

;------------------------------------------------------------------------------
; POINT(x d0, y d1): d0 = the colour of the pixel (v_get_pixel, VDI 105).
; jsr $1558(a5): POINT(x d0, y d1): d0 = colour index of the pixel
;------------------------------------------------------------------------------
rt_point:
	movem.l	d1-d7/a0-a4,-(sp)
	lea	work_buffer(a5),a0
	move.w	d0,(a0)+
	move.w	d1,(a0)+
	move.w	#$69,vdi_contrl(a5)                   ; v_get_pixel
	move.w	#$1,$3d2(a5)
	clr.w	$3d6(a5)
	bsr.w	vdi_call_ndc
	moveq	#0,d0
	move.w	$3e8(a5),d0
	movem.l	(sp)+,d1-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; SPACE$(d0): string of d0 spaces.
; jsr $155c(a5): SPACE$(d0) (also SPC): out d0/d1 = d0 spaces
;------------------------------------------------------------------------------
rt_space:
	move.w	d0,d1
	moveq	#32,d0
	bra.w	rt_string_fill

;------------------------------------------------------------------------------
; TAB(n) in a PRINT: outputs spaces up to column n of the current output (screen via vq_curaddress, the printer\nby
; $2e4(a5), a channel by its column byte at $2d1(a5)).
; jsr $1560(a5): TAB(n) in a PRINT: moves to / outputs spaces up to column d0 of the current output
;------------------------------------------------------------------------------
rt_tab:
	move.w	d0,d1
	move.w	cmd_channel(a5),d2
	bne.s	.l02986
	move.w	print_channel(a5),d2
.l02986:
	bmi.s	.l029c6
	beq.s	.l029a6
	lea	$2d1(a5),a0
	moveq	#0,d3
	move.b	0(a0,d2.w),d3
	sub.w	d3,d1
.l02996:
	bcc.s	.l029a0
	rts
.l0299a:
	moveq	#32,d0
	bsr.w	print_char_to_cmd_channel
.l029a0:
	dbra	d1,.l0299a
	rts
.l029a6:
	move.l	#$50000,vdi_contrl(a5)
	move.w	#$f,$3da(a5)
	move.l	d1,-(sp)
	bsr.w	vdi_call
	move.l	(sp)+,d1
	move.w	$3e8(a5),d3
	subq.w	#1,d3
	sub.w	d3,d1
	bra.s	.l02996
.l029c6:
	sub.w	printer_column(a5),d1
	bra.s	.l02996

;------------------------------------------------------------------------------
; RUN file name: opens and checks the program file, CLEARs, marks it to be Pexec'd ($339(a5)), frees memory,\nrestores
; the system and ends this program.
; jsr $1564(a5): RUN file name d0/d1: checks the file, CLEARs, frees memory and ends with the flag set so the init
; Pexecs the new program
;------------------------------------------------------------------------------
rt_run_file:
	lea	pexec_filename(a5),a1
	bsr.w	make_prg_filename
	bsr.w	fopen_read
	move.w	d0,load_file_handle(a5)
	bsr.w	fclose_load_file
	bsr.w	rt_clear
	st	pexec_pending(a5)
	bsr.w	free_stack_and_strings
	bsr.w	free_program_block
	bsr.w	restore_system_vectors
	bra.w	end_program_cleanup

;------------------------------------------------------------------------------
; EXP of a double.
; jsr $1568(a5): EXP of a double d0/d1/d4
;------------------------------------------------------------------------------
rt_exp_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_exp_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; EXP of a single.
; jsr $156c(a5): EXP of a single d0/d1
;------------------------------------------------------------------------------
rt_exp_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_exp_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; LN of a double.
; jsr $1570(a5): LN of a double d0/d1/d4; x <= 0 -> ERROR 5
;------------------------------------------------------------------------------
rt_ln_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; LN of a single.
; jsr $1574(a5): LN of a single d0/d1
;------------------------------------------------------------------------------
rt_ln_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_ln_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; LOG(base, x) of doubles.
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
; LOG(base, x) of singles.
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
; SQR of a double.
; jsr $1580(a5): SQR of a double d0/d1/d4; negative -> ERROR 5
;------------------------------------------------------------------------------
rt_sqr_double:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_sqr_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; SQR of a single.
; jsr $1584(a5): SQR of a single d0/d1
;------------------------------------------------------------------------------
rt_sqr_single:
	movem.l	d2-d7,-(sp)
	bsr.w	fp_sqr_single
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; MAT: rt_mat_8 with the flag $33b(a5) set.
; jsr $1588(a5): MAT a = a + x: adds the number d2/d3/d5 to every element of the matrix a0 (rt_mat_scalar_mul with the
; MAT flag set) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_scalar_add:
	st	mat_flag(a5)
	bsr.w	rt_mat_scalar_mul
	sf	mat_flag(a5)
	rts

;------------------------------------------------------------------------------
; MAT copy: copies the array data a0..a1 to d0..a2 (the smaller size, plus d4).
; jsr $158c(a5): MAT copy: copies the array data a0..a1 to d0..a2 (the smaller size, plus d4) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_copy:
	move.l	d2,-(sp)
	move.l	a1,d1
	sub.l	a0,d1
	move.l	a2,d2
	sub.l	d0,d2
	movea.l	d0,a1
	move.l	d1,d0
	cmp.l	d1,d2
	bcc.s	.l02a94
	move.l	d2,d0
.l02a94:
	ext.l	d4
	add.l	d4,d0
	exg	a1,a0
	lsr.l	#1,d0
	bcc.s	.l02aa0
	move.b	(a0)+,(a1)+
.l02aa0:
	lsr.l	#1,d0
	bcc.s	.l02aa6
	move.w	(a0)+,(a1)+
.l02aa6:
	lsr.l	#1,d0
	bcc.s	.l02aac
	move.l	(a0)+,(a1)+
.l02aac:
	lsr.l	#1,d0
	bcc.s	.l02aba
	bra.s	.l02ab6
.l02ab2:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l02ab6:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l02aba:
	dbra	d0,.l02ab2
	move.l	(sp)+,d2
	rts

;------------------------------------------------------------------------------
; Calls mod_195 with d7 = 0 (double).
; jsr $1590(a5): FACT (n!) as a double: d0/d1/d4 = n!; negative or fraction -> ERROR 5
;------------------------------------------------------------------------------
rt_fact_double:
	movem.l	d2-d3/d5-d7,-(sp)
	moveq	#0,d7
	bsr.w	fp_factorial
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; Calls mod_195 with d7 = 1 (single).
; jsr $1594(a5): FACT (n!) as a single: d0/d1 = n!
;------------------------------------------------------------------------------
rt_fact_single:
	movem.l	d2-d7,-(sp)
	moveq	#1,d7
	bsr.w	fp_factorial
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; FIX of a double.
; jsr $1598(a5): FIX of a double d0/d1/d4 (truncated toward 0)
;------------------------------------------------------------------------------
rt_fix_double:
	movem.l	d2-d3/d5-d7,-(sp)
	bsr.w	fp_fix_double
	movem.l	(sp)+,d2-d3/d5-d7
	rts

;------------------------------------------------------------------------------
; FIX of a single.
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
; MKD$: 10-byte string of the double d0/d1/d4.
; jsr $15a8(a5): MKD$: the double d0/d1/d4 as a 10-byte temporary string
;------------------------------------------------------------------------------
rt_mkd:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	moveq	#10,d1
	bsr.w	str_alloc
	move.w	(sp)+,(a0)+
	move.l	(sp)+,(a0)+
	move.l	d4,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVD: double from the first 10 bytes of the string d0/d1 (too short -> mod_187).
; jsr $15ac(a5): CVD: double d0/d1/d4 from the first 10 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvd:
	cmpi.w	#$a,d1
	bcs.s	error_cv_too_short
	move.l	a0,d4
	movea.l	d0,a0
	move.b	(a0)+,(a5)+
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
; String too short for CVD/CVS/CVIL/CVI: goes to mod_187.
; Piece $196 of the library (needs mod_187)
;------------------------------------------------------------------------------
error_cv_too_short:
	bra.w	err_illegal_function_call

;------------------------------------------------------------------------------
; MKS$: 6-byte string of the single d0/d1.
; jsr $15b0(a5): MKS$: the single d0/d1 as a 6-byte temporary string
;------------------------------------------------------------------------------
rt_mks:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	d1,-(sp)
	moveq	#6,d1
	bsr.w	str_alloc
	move.w	(sp)+,(a0)+
	move.l	(sp)+,(a0)+
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVS: single from the first 6 bytes of the string d0/d1.
; jsr $15b4(a5): CVS: single d0/d1 from the first 6 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvs:
	subq.w	#6,d1
	bcs.s	error_cv_too_short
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
; MKIL$: 4-byte string of the long d0.
; jsr $15b8(a5): MKIL$: the long d0 as a 4-byte temporary string
;------------------------------------------------------------------------------
rt_mkil:
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	moveq	#4,d1
	bsr.w	str_alloc
	move.l	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVIL: long from the first 4 bytes of the string d0/d1.
; jsr $15bc(a5): CVIL: long d0 from the first 4 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvil:
	subq.w	#4,d1
	bcs.s	error_cv_too_short
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.l	-(a5),a0
	exg	d0,a0
	rts

;------------------------------------------------------------------------------
; MKI$: 2-byte string of the word d0.
; jsr $15c0(a5): MKI$: the word d0 as a 2-byte temporary string
;------------------------------------------------------------------------------
rt_mki:
	move.l	a0,-(sp)
	move.w	d0,-(sp)
	moveq	#2,d1
	bsr.w	str_alloc
	move.w	(sp)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; CVI: word (sign-extended) from the first 2 bytes of the string d0/d1.
; jsr $15c4(a5): CVI: word d0 (sign-extended) from the first 2 bytes of the string d0/d1; too short -> ERROR 5
;------------------------------------------------------------------------------
rt_cvi:
	subq.w	#2,d1
	bcs.s	error_cv_too_short
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.w	-(a5),a0
	exg	d0,a0
	rts

;------------------------------------------------------------------------------
; RND(d0): random number (mod_197).
; jsr $15c8(a5): RND(d0): random number for the long argument (converted to a single); out d0/d1
;------------------------------------------------------------------------------
rt_rnd:
	movem.l	d2-d7,-(sp)
	bsr.w	rt_long_to_single
	bsr.w	fp_rnd
	movem.l	(sp)+,d2-d7
	rts

;------------------------------------------------------------------------------
; CASE of a string: d0 = its first (up to 4) characters as a long, for comparing.
; jsr $15cc(a5): CASE of a string d0/d1: d0 = its first (up to 4) characters as a long, for comparing (illegal stub in
; 3.05)
;------------------------------------------------------------------------------
rt_case_string:
	movem.l	d1/a0,-(sp)
	movea.l	d0,a0
	moveq	#0,d0
	tst.w	d1
	beq.s	.l02c10
	cmpi.w	#$4,d1
	bcs.s	.l02c06
	moveq	#4,d1
.l02c06:
	subq.w	#1,d1
.l02c08:
	lsl.l	#8,d0
	move.b	(a0)+,d0
	dbra	d1,.l02c08
.l02c10:
	movem.l	(sp)+,d1/a0
	rts

;------------------------------------------------------------------------------
; NEXT of a double FOR: adds the step to the variable a2 (sub_06f30), compares with the limit on the stack.\nOut: flags
; (or d0 = 1/-1 for different signs).
; jsr $15d0(a5): NEXT of a double FOR without STEP: adds 1 to the double variable at a2 and compares it with the limit
; on the stack (4(sp)); out flags (d0 = 1/-1 for different signs)
;------------------------------------------------------------------------------
rt_next_double:
	move.w	(a2)+,d1
	move.l	(a2)+,d0
	move.l	(a2)+,d4
	bsr.w	fp_inc_double
	move.l	d4,-(a2)
	move.l	d0,-(a2)
	move.w	d1,-(a2)
	lea	4(sp),a1
	move.w	(a1)+,d3
	move.l	(a1)+,d2
	move.l	(a1)+,d5
	bclr	#$0,d1
	bne.s	.l02c52
	bclr	#$0,d3
	bne.s	compare_greater_2
	cmp.w	d3,d1
	beq.s	.l02c42
	rts
.l02c42:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l02c4e
	rts
.l02c4e:
	cmp.l	d5,d4
	rts
.l02c52:
	bclr	#$0,d3
	beq.s	compare_less_2
	cmp.w	d1,d3
	beq.s	.l02c5e
	rts
.l02c5e:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l02c6a
	rts
.l02c6a:
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = 1.
; Piece $1fe of the library
;------------------------------------------------------------------------------
compare_greater_2:
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = -1.
;------------------------------------------------------------------------------
compare_less_2:
	moveq	#-1,d0
	rts

;------------------------------------------------------------------------------
; NEXT of a single FOR: adds the step to the variable a2 (sub_06e94), compares with the limit on the stack.
; jsr $15d4(a5): NEXT of a single FOR without STEP: adds 1 to the single variable at a2 and compares it with the limit
; on the stack; out flags
;------------------------------------------------------------------------------
rt_next_single:
	move.w	(a2)+,d1
	move.l	(a2)+,d0
	bsr.w	fp_inc_single
	move.l	d0,-(a2)
	move.w	d1,-(a2)
	lea	4(sp),a1
	move.w	(a1)+,d3
	move.l	(a1)+,d2
	bclr	#$0,d1
	bne.s	.l02ca6
	bclr	#$0,d3
	bne.s	compare_greater_2
	cmp.w	d3,d1
	beq.s	.l02c9c
	rts
.l02c9c:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l02ca6:
	bclr	#$0,d3
	beq.s	compare_less_2
	cmp.w	d1,d3
	beq.s	.l02cb2
	rts
.l02cb2:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; MAT a = b + c (element by element, mod_1cc): checks the dimensions (mismatch -> mod_187).
; jsr $15d8(a5): MAT a = b + c element by element (a0 = a, a1/a2 = b/c, bounds d0-d5, type d6); dimension mismatch ->
; ERROR 5 (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_add:
	sf	mat_flag(a5)

;------------------------------------------------------------------------------
; Element-by-element MAT operation (flag $33b(a5): subtraction sub_096d0, else addition mod_1cc): stores the sizes\nand
; array addresses in $a2-$b6(a5) and loops over rows and columns.
;------------------------------------------------------------------------------
mat_elementwise:
	addq.w	#1,d0
	addq.w	#1,d1
	addq.w	#1,d2
	addq.w	#1,d3
	addq.w	#1,d4
	addq.w	#1,d5
	movem.l	d7/a3-a4,-(sp)
	move.b	d6,mat_type(a5)
	move.w	d2,$a4(a5)
	move.w	d3,$a6(a5)
	move.w	d5,$a8(a5)
	move.l	a1,input_prompt_flag(a5)
	move.l	a2,mat_inverse(a5)
	move.l	a0,$b2(a5)
	cmp.w	d3,d4
	bne.w	err_illegal_function_call
	cmp.w	d5,d1
	bne.w	err_illegal_function_call
	cmp.w	d2,d0
	bne.w	err_illegal_function_call
	move.l	a0,-(sp)
	movem.l	d0/d3-d4/a0,-(sp)
	movea.l	a0,a3
	exg	d0,d4
	move.l	d1,d0
	bsr.w	mat_elem_offset
	move.l	d3,$c(sp)
	bsr.w	mat_copy_to_temp
	move.l	a3,$b2(a5)
	movem.l	(sp)+,d0/d3-d4
	clr.w	mat_row(a5)

;------------------------------------------------------------------------------
; Next row of the element-by-element operation.
;------------------------------------------------------------------------------
mat_elementwise_row:
	clr.w	mat_col(a5)

;------------------------------------------------------------------------------
; Next element: fetches the two elements and combines them.
;------------------------------------------------------------------------------
mat_elementwise_col:
	movea.l	input_prompt_flag(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_elem_offset
	adda.l	d3,a3
	move.w	(a3)+,d1
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	movea.l	input_prompt_flag(a5),a3
	adda.l	a4,a3
	move.w	(a3)+,d3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	pea	mat_elementwise_store(pc)
	tst.b	mat_flag(a5)
	bne.w	mat_rsub_elem
	bra.w	mat_add_elem

;------------------------------------------------------------------------------
; Stores the result element.
;------------------------------------------------------------------------------
mat_elementwise_store:
	movem.l	d0-d1/d4,-(sp)
	movea.l	$b2(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movem.l	(sp)+,d0-d1/d4
	movea.l	d3,a4
	bsr.w	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	$a8(a5),d4
	bcs.s	mat_elementwise_col
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$a4(a5),d0
	bcs.s	mat_elementwise_row
	bra.w	mat_copy_result

;------------------------------------------------------------------------------
; MAT a = b - c (element by element, flag $33b(a5) set).
; jsr $15dc(a5): MAT a = b - c element by element (as rt_mat_add with the MAT flag set) (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_sub:
	st	mat_flag(a5)
	bsr.w	mat_elementwise
	sf	mat_flag(a5)
	rts

;------------------------------------------------------------------------------
; SIN of a double (argument converted from degrees unless RAD).
; jsr $15e0(a5): SIN of a double d0/d1/d4 (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sin_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02dbc
	bsr.s	deg_to_rad_double
.l02dbc:
	bsr.w	fp_sin_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COS of a double (degrees converted unless RAD).
; jsr $15e8(a5): COS of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cos_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02dd2
	bsr.s	deg_to_rad_double
.l02dd2:
	bsr.w	fp_cos_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; TAN of a double (degrees converted unless RAD).
; jsr $15f0(a5): TAN of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_tan_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02de8
	bsr.s	deg_to_rad_double
.l02de8:
	bsr.w	fp_tan_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COT of a double (degrees converted unless RAD).
; jsr $15f8(a5): COT of a double (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cot_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02dfe
	bsr.s	deg_to_rad_double
.l02dfe:
	bsr.w	fp_cot_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by pi/180 (sub_0717c, the double multiplication).
; Piece $19c of the library (needs mod_16e)
;------------------------------------------------------------------------------
deg_to_rad_double:
	move.l	#$8efa3512,d2
	move.l	#$94e9c8af,d5
	moveq	#-10,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Angle function of a double via mod_19d (argument converted from degrees unless RAD).
; jsr $1660(a5): ARCOTH of a double = ARTANH(1/x) (the argument is converted from degrees unless RAD, a quirk of the
; library)
;------------------------------------------------------------------------------
rt_arcoth_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02e26
	bsr.s	deg_to_rad_double
.l02e26:
	bsr.w	fp_arcoth_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SEC of a double (degrees converted unless RAD).
; jsr $1668(a5): SEC of a double = 1/COS (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sec_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02e3c
	bsr.s	deg_to_rad_double
.l02e3c:
	bsr.w	fp_sec_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; Angle function of a double via mod_19f, argument converted from degrees unless RAD (probably COSEC).
; jsr $1670(a5): COSEC of a double = 1/SIN (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cosec_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02e52
	bsr.s	deg_to_rad_double
.l02e52:
	bsr.w	fp_csc_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SIN of a single (degrees converted unless RAD).
; jsr $15e4(a5): SIN of a single d0/d1 (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sin_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02e68
	bsr.s	deg_to_rad_single
.l02e68:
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
	bne.s	.l02e7e
	bsr.s	deg_to_rad_single
.l02e7e:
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
	bne.s	.l02e94
	bsr.s	deg_to_rad_single
.l02e94:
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
	bne.s	.l02eaa
	bsr.s	deg_to_rad_single
.l02eaa:
	bsr.w	fp_cot_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by pi/180 (mod_16d, the single multiplication).
; Piece $1a4 of the library (needs mod_16d)
;------------------------------------------------------------------------------
deg_to_rad_single:
	move.l	#$8efa3513,d2
	moveq	#-10,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; Angle function of a single via mod_1a5 (argument converted from degrees unless RAD).
; jsr $1664(a5): ARCOTH of a single = ARTANH(1/x) (argument converted from degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcoth_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02ecc
	bsr.s	deg_to_rad_single
.l02ecc:
	bsr.w	fp_arcoth_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SEC of a single.
; jsr $166c(a5): SEC of a single = 1/COS (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_sec_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02ee2
	bsr.s	deg_to_rad_single
.l02ee2:
	bsr.w	fp_sec_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Angle function of a single via mod_1a7, argument converted from degrees unless RAD (probably COSEC).
; jsr $1674(a5): COSEC of a single = 1/SIN (argument in degrees unless RAD)
;------------------------------------------------------------------------------
rt_cosec_single:
	movem.l	d2-d7/a2,-(sp)
	tst.b	rad_mode(a5)
	bne.s	.l02ef8
	bsr.s	deg_to_rad_single
.l02ef8:
	bsr.w	fp_csc_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCSIN of a double (result converted to degrees unless RAD).
; jsr $1600(a5): ARCSIN of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcsin_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arcsin_double
	tst.b	rad_mode(a5)
	bne.s	.l02f12
	bsr.s	rad_to_deg_double
.l02f12:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCSIN of a single (result in degrees unless RAD).
; jsr $1604(a5): ARCSIN of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arcsin_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arcsin_single
	tst.b	rad_mode(a5)
	bne.s	.l02f28
	bsr.s	rad_to_deg_single
.l02f28:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCCOS of a double (result in degrees unless RAD).
; jsr $1608(a5): ARCCOS of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccos_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arccos_double
	tst.b	rad_mode(a5)
	bne.s	.l02f3e
	bsr.s	rad_to_deg_double
.l02f3e:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCCOS of a single (result in degrees unless RAD).
; jsr $160c(a5): ARCCOS of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccos_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arccos_single
	tst.b	rad_mode(a5)
	bne.s	.l02f54
	bsr.s	rad_to_deg_single
.l02f54:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by 180/pi.
; Piece $1ac of the library (needs mod_16e)
;------------------------------------------------------------------------------
rad_to_deg_double:
	move.l	#$e52ee0d3,d2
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
; ATN of a double (result in degrees unless RAD).
; jsr $1610(a5): ATN of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_atn_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_atn_double
	tst.b	rad_mode(a5)
	bne.s	.l02f88
	bsr.s	rad_to_deg_double
.l02f88:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ATN of a single.
; jsr $1614(a5): ATN of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_atn_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_atn_single
	tst.b	rad_mode(a5)
	bne.s	.l02f9e
	bsr.s	rad_to_deg_single
.l02f9e:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARCCOT of a double.
; jsr $1618(a5): ARCCOT of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccot_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arccot_double
	tst.b	rad_mode(a5)
	bne.s	.l02fb4
	bsr.s	rad_to_deg_double
.l02fb4:
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARCCOT of a single.
; jsr $161c(a5): ARCCOT of a single (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_arccot_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arccot_single
	tst.b	rad_mode(a5)
	bne.s	.l02fca
	bsr.s	rad_to_deg_single
.l02fca:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SINH of a double.
; jsr $1620(a5): SINH of a double d0/d1/d4
;------------------------------------------------------------------------------
rt_sinh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_sinh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SINH of a single.
; jsr $1624(a5): SINH of a single d0/d1
;------------------------------------------------------------------------------
rt_sinh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_sinh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COSH of a double.
; jsr $1628(a5): COSH of a double
;------------------------------------------------------------------------------
rt_cosh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_cosh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COSH of a single.
; jsr $162c(a5): COSH of a single
;------------------------------------------------------------------------------
rt_cosh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_cosh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; TANH of a double.
; jsr $1630(a5): TANH of a double
;------------------------------------------------------------------------------
rt_tanh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_tanh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; TANH of a single.
; jsr $1634(a5): TANH of a single
;------------------------------------------------------------------------------
rt_tanh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_tanh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COTH of a double.
; jsr $1638(a5): COTH of a double
;------------------------------------------------------------------------------
rt_coth_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_coth_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COTH of a single.
; jsr $163c(a5): COTH of a single
;------------------------------------------------------------------------------
rt_coth_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_coth_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; SECH of a double.
; jsr $1640(a5): SECH of a double
;------------------------------------------------------------------------------
rt_sech_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_sech_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; SECH of a single.
; jsr $1644(a5): SECH of a single
;------------------------------------------------------------------------------
rt_sech_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_sech_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; COSECH of a double.
; jsr $1648(a5): COSECH of a double
;------------------------------------------------------------------------------
rt_cosech_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_csch_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; COSECH of a single.
; jsr $164c(a5): COSECH of a single
;------------------------------------------------------------------------------
rt_cosech_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_csch_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARSINH of a double.
; jsr $1650(a5): ARSINH of a double
;------------------------------------------------------------------------------
rt_arsinh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_arsinh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARSINH of a single.
; jsr $1654(a5): ARSINH of a single
;------------------------------------------------------------------------------
rt_arsinh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_arsinh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; ARTANH of a double.
; jsr $1658(a5): ARTANH of a double
;------------------------------------------------------------------------------
rt_artanh_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_artanh_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; ARTANH of a single.
; jsr $165c(a5): ARTANH of a single
;------------------------------------------------------------------------------
rt_artanh_single:
	movem.l	d2-d7/a2,-(sp)
	bsr.w	fp_artanh_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Calls mod_1c2 with a1 = $8f6(a5).
; jsr $1678(a5): MODE for the printer: looks up the country name d0/d1 and stores its index in the printer translation
; word (national characters sent as ESC R n + ASCII)
;------------------------------------------------------------------------------
rt_mode_lprint:
	lea	printer_translate(a5),a1
	bra.w	set_country_mode

;------------------------------------------------------------------------------
; MAT on square matrices (dimension checks -> mod_187): builds a temporary matrix (mod_188, mod_1ce_part5),\nrt_mat_10
; on it, then continues with rt_mat_9.
; jsr $167c(a5): MAT a = b * INV(c) on square matrices: copies c to a temporary, inverts it (rt_mat_inv) and multiplies
; (rt_mat_mul); mismatch -> ERROR 5 (illegal stub in 3.05)
;------------------------------------------------------------------------------
rt_mat_div:
	movem.l	d7/a3-a4,-(sp)
	move.b	d6,mat_type(a5)
	cmp.w	d3,d4
	bne.w	err_illegal_function_call
	cmp.w	d5,d1
	bne.w	err_illegal_function_call
	cmp.w	d2,d0
	bne.w	err_illegal_function_call
	cmp.w	d4,d5
	bne.w	err_illegal_function_call
	movem.l	d0-d5/a0-a3,-(sp)
	movea.l	a2,a3
	movem.l	d4-d5,-(sp)
	addq.w	#1,d4
	addq.w	#1,d5
	move.l	d5,d0
	bsr.w	mat_elem_offset
	bsr.w	mat_copy_to_temp
	movem.l	(sp),d0-d1
	movem.l	(sp)+,d2-d3
	move.b	mat_type(a5),d4
	movea.l	a3,a0
	movea.l	a3,a1
	move.l	a3,$24(sp)
	bsr.w	rt_mat_inv
	movem.l	(sp)+,d0-d5/a0-a3
	movea.l	a3,a2
	movem.l	(sp)+,d7/a3-a4
	move.b	mat_type(a5),d6
	bra.w	rt_mat_mul

;------------------------------------------------------------------------------
; CLEAR mem, stack: d0 >= 0 sets the memory left to the system $e0(a5), d1 >= 0 the stack size\n($dc(a5) =
; 2*max(d1,$200)+$200); CLEARs, frees and re-allocates stack and string area.
; jsr $1680(a5): CLEAR mem, stack: d0 >= 0 sets the memory left to the system, d1 >= 0 the stack size (-1: left out);
; CLEARs and re-allocates stack and string area
;------------------------------------------------------------------------------
rt_clear_mem:
	move.l	(sp)+,input_prompt_flag(a5)
	tst.l	d0
	bmi.s	.l03126
	move.l	d0,memory_reserve(a5)
.l03126:
	tst.l	d1
	bmi.s	.l0313c
	movea.w	#$200,a0
	cmp.l	a0,d1
	bcc.s	.l03134
	move.l	a0,d1
.l03134:
	add.l	a0,d1
	add.l	a0,d1
	move.l	d1,stack_size(a5)
.l0313c:
	bsr.w	rt_clear
	bsr.w	free_stack_and_strings
	bsr.w	alloc_stack_and_strings
	move.l	input_prompt_flag(a5),-(sp)
	bra.w	rt_clear

;------------------------------------------------------------------------------
; READ: jumps to the DATA pointer $34a(a5) (the DATA code stores the value and advances the pointer).
; jsr $1684(a5): READ: jumps to the DATA pointer (the DATA code stores the next value and advances the pointer)
;------------------------------------------------------------------------------
rt_read:
	movea.l	data_pointer(a5),a0
	jmp	(a0)

;------------------------------------------------------------------------------
; MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0.
; jsr $1688(a5): MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
;------------------------------------------------------------------------------
rt_mouseon:
	movea.l	linea_mouse_ptr(a5),a0
	addq.l	#4,a0
	move.w	(a0),d0
	beq.s	.l03166
	subq.w	#1,d0
	beq.s	.l03168
	move.w	d0,(a0)
.l03166:
	rts
.l03168:
	move.w	sr,d3
	tst.b	$44c.w                          ; sshiftmd
	beq.s	.l03174
	move.w	#$2700,sr
.l03174:
	dc.w	$a009                           ; Line-A Show mouse
	move.w	d3,sr
	rts

;------------------------------------------------------------------------------
; MOUSEOFF: hides the mouse (or increments the hide count).
; jsr $168c(a5): MOUSEOFF: hides the mouse (or increments the hide count)
;------------------------------------------------------------------------------
rt_mouseoff:
	movea.l	linea_mouse_ptr(a5),a0
	addq.l	#4,a0
	tst.w	(a0)
	beq.s	.l03188
	addq.w	#1,(a0)
	rts
.l03188:
	move.w	sr,d3
	tst.b	$44c.w                          ; sshiftmd
	beq.s	.l03194
	move.w	#$2700,sr
.l03194:
	dc.w	$a00a                           ; Line-A Hide mouse
	move.w	d3,sr
	rts

;------------------------------------------------------------------------------
; GEMDOS call with the arguments on the stack (events disabled meanwhile; d1-d2/a0-a2 kept). Out: d0, flags of d0.
; jsr $1690(a5): GEMDOS call (trap #1) with the parameters on the caller's stack; events disabled meanwhile; out d0 with
; flags set
;------------------------------------------------------------------------------
rt_gemdos:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#1                              ; GEMDOS

;------------------------------------------------------------------------------
; Common end of the trap wrappers: restores registers, re-enables (and runs) events, tst.l d0.
; Piece $1c3 of the library
;------------------------------------------------------------------------------
trap_call_return:
	move.l	(a5)+,-(sp)
	movem.l	8(a5),d1-d2/a0-a2
	addq.b	#1,events_disabled(a5)
	bne.s	.l031ba
	bsr.w	check_pending_events
.l031ba:
	tst.l	d0
	rts

;------------------------------------------------------------------------------
; BIOS call with the arguments on the stack (like rt_bios).
; jsr $1694(a5): BIOS call (trap #13) with the parameters on the caller's stack; out d0 with flags set
;------------------------------------------------------------------------------
rt_bios:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#13                             ; BIOS
	bra.s	trap_call_return

;------------------------------------------------------------------------------
; XBIOS call with the arguments on the stack (like rt_bios).
; jsr $1698(a5): XBIOS call (trap #14) with the parameters on the caller's stack; out d0 with flags set
;------------------------------------------------------------------------------
rt_xbios:
	subq.b	#1,events_disabled(a5)
	movem.l	d1-d2/a0-a2,8(a5)
	move.l	(sp)+,-(a5)
	trap	#14                             ; XBIOS
	bra.s	trap_call_return

;------------------------------------------------------------------------------
; Copies the string d0/d1 (< 64 characters, else mod_161) to a3 as a 0-terminated string.
;------------------------------------------------------------------------------
copy_string_to_cstr:
	cmpi.w	#$40,d1
	bcc.w	err_string_too_long
	movea.l	d0,a2
.l031e8:
	move.b	(a2)+,(a3)+
	dbra	d1,.l031e8
	clr.b	-(a3)
	rts

;------------------------------------------------------------------------------
; FILESELECT path (string variable a0), name (a1): fsel_input (AES 90) with the buffers $498(a5)/$4d8(a5);\nstores the
; results back in the variables. Out: d0 = the button (0 = Cancel).
; jsr $169c(a5): FILESELECT: fsel_input with path (string variable a0) and name (a1); writes the results back; out d0 =
; exit button (0 = Cancel)
;------------------------------------------------------------------------------
rt_fileselect:
	movem.l	a0-a1/a3-a4,-(sp)
	lea	pexec_filename(a5),a3
	move.l	(a0)+,d0
	move.w	(a0)+,d1
	beq.w	err_illegal_function_call
	bsr.s	copy_string_to_cstr
	lea	fsel_name_buffer(a5),a3
	move.l	(a1)+,d0
	move.w	(a1)+,d1
	bsr.s	copy_string_to_cstr
	lea	pexec_filename(a5),a4
	move.l	a4,aes_addrin(a5)
	lea	fsel_name_buffer(a5),a4
	move.l	a4,$44e(a5)
	moveq	#2,d0
	move.l	d0,$3c8(a5)
	swap	d0
	move.l	d0,$3cc(a5)
	moveq	#90,d0                          ; fsel_input
	bsr.s	aes_call
	movem.l	(sp)+,a0/a2
	lea	fsel_name_buffer(a5),a3
	bsr.s	store_cstr_to_variable
	movea.l	a0,a2
	lea	pexec_filename(a5),a3
	bsr.s	store_cstr_to_variable
	moveq	#0,d0
	movea.l	$4f2.w,a0                       ; _sysbase
	cmpi.w	#$104,2(a0)
	bcs.s	.l03254
	tst.w	aes_intout(a5)
	beq.s	.l03258
.l03254:
	move.w	$456(a5),d0
.l03258:
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Stores the 0-terminated string at d0 into the string variable a2 (via rt_a_string_variable).
;------------------------------------------------------------------------------
store_cstr_to_variable:
	move.l	a3,d0
.l03260:
	tst.b	(a3)+
	bne.s	.l03260
	move.l	a3,d1
	subq.w	#1,d1
	sub.w	d0,d1
	bra.w	rt_string_assign

;------------------------------------------------------------------------------
; Calls the AES function d0: fills the AES parameter block $3ae(a5) (control $3c6, global $418, intin $436,\nintout
; $454, addrin $44a, addrout $468), control[0] = d0, then trap #2 with d0 = $c8.
; Piece $1c4 of the library (needs mod_150, mod_1eb)
;------------------------------------------------------------------------------
aes_call:
	lea	aes_pb(a5),a1
	move.l	a1,d1
	lea	aes_control(a5),a0
	move.l	a0,(a1)+
	move.w	d0,(a0)
	lea	work_buffer(a5),a0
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
	move.w	#$c8,d0

;------------------------------------------------------------------------------
; Disables events for the trap #2 call.
;------------------------------------------------------------------------------
trap2_disable_events:
	subq.b	#1,events_disabled(a5)

;------------------------------------------------------------------------------
; trap #2 (AES/VDI) with a user stack in the variable area ($8f4(a5)).
; Piece $1eb of the library
;------------------------------------------------------------------------------
aes_vdi_trap:
	lea	country_mode(a5),a0
	move.l	a0,usp                          ; user stack for the trap (the program runs in supervisor mode)
	trap	#2                              ; AES/VDI

;------------------------------------------------------------------------------
; Re-enables events after trap #2 and runs pending ones.
;------------------------------------------------------------------------------
aes_vdi_trap_events:
	addq.b	#1,events_disabled(a5)
	beq.w	check_pending_events

;------------------------------------------------------------------------------
; rts.
;------------------------------------------------------------------------------
aes_vdi_return:
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 (< 120 characters) to a1 as a C string, adding '.PRG' when it has no extension.
; Piece $180 of the library (needs mod_161)
;------------------------------------------------------------------------------
make_prg_filename:
	move.l	a1,-(sp)
	movea.l	d0,a0
	cmpi.w	#$78,d1
	bcc.w	err_string_too_long
	sf	d2
	moveq	#46,d3
	bra.s	.l032e0
.l032ce:
	move.b	(a0)+,d0
	move.b	d0,(a1)+
	cmpi.b	#$5c,d0
	bne.s	.l032da
	sf	d2
.l032da:
	cmp.b	d3,d0
	bne.s	.l032e0
	st	d2
.l032e0:
	dbra	d1,.l032ce
	tst.b	d2
	bne.s	.l032f6
	move.b	d3,(a1)+
	move.b	#$50,(a1)+
	move.b	#$52,(a1)+
	move.b	#$47,(a1)+
.l032f6:
	clr.b	(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 to the buffer $418(a5) as a C string.
; Piece $1ed of the library (needs mod_161)
;------------------------------------------------------------------------------
copy_filename_to_buffer:
	lea	work_buffer(a5),a1

;------------------------------------------------------------------------------
; Copies the file name d0/d1 (< 124 characters, else mod_161) to a1 as a C string.
;------------------------------------------------------------------------------
copy_filename:
	move.l	a1,-(sp)
	movea.l	d0,a0
	cmpi.w	#$7c,d1
	bcc.w	err_string_too_long
.l0330c:
	move.b	(a0)+,(a1)+
	dbra	d1,.l0330c
	clr.b	-(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4: fills the channel\nentry (+0
; handle, +2 mode, +4 record, +8 buffer, +$c buffer/record size, +$e position) and allocates its buffer.\nUnknown mode
; -> ERROR 54.
; jsr $16a0(a5): OPEN mode d1 (I, O, A, U, R, P, V, C, M, K, F), channel d0, name d2/d3, record length d4 (128 if left
; out); unknown mode -> ERROR 54
;------------------------------------------------------------------------------
rt_open:
	bsr.w	str_garbage_collect
	move.l	a3,-(sp)
	andi.w	#$df,d1
	subq.w	#1,d0
	andi.w	#$f,d0
	lea	channel_column_1(a5),a3
	clr.b	0(a3,d0.w)
	lea	channel_table(a5),a3
	asl.w	#4,d0
	adda.w	d0,a3
	lea	work_buffer(a5),a1
	movea.l	d2,a0
	cmpi.w	#$7c,d3
	bcc.w	err_string_too_long
	bra.s	.l0334a
.l03348:
	move.b	(a0)+,(a1)+
.l0334a:
	dbra	d3,.l03348
	clr.b	(a1)
	lea	work_buffer(a5),a1
	cmpi.w	#$49,d1
	beq.w	open_input
	cmpi.w	#$4f,d1
	beq.w	open_output

;------------------------------------------------------------------------------
; OPEN: modes A (append), U (update) and R (random).
; Piece $1c5 of the library (needs rt_mouseon, mod_182, mod_14c, mod_14d, mod_1fb, mod_1f7)
;------------------------------------------------------------------------------
open_mode_files:
	cmpi.w	#$41,d1
	beq.w	open_append
	cmpi.w	#$55,d1
	beq.w	open_update
	cmpi.w	#$52,d1
	beq.w	open_random

;------------------------------------------------------------------------------
; OPEN: devices P, V, C, M, K and F (directory); unknown mode -> ERROR 54.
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
	beq.w	open_keyboard_channel
	cmpi.w	#$46,d1
	beq.w	open_directory
	moveq	#54,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; Allocates the channel's buffer ($c(a3) bytes, even) at the bottom of the string area (mod_1e7); +8(a3) = its address.
;------------------------------------------------------------------------------
alloc_channel_buffer:
	moveq	#0,d4
	move.w	$c(a3),d4
	move.l	string_heap_ptr_2(a5),d0
	movea.l	d0,a4
	addq.w	#1,d4
	andi.w	#$fffe,d4
	bsr.w	heap_shift
	move.l	d0,8(a3)
	rts

;------------------------------------------------------------------------------
; Channel already open -> mod_1ec; empty file name -> ERROR 22.
;------------------------------------------------------------------------------
check_channel_free:
	tst.w	(a3)
	bne.w	err_file_already_open
	tst.b	(a1)
	beq.s	.l033da
	rts
.l033da:
	moveq	#22,d0
	bra.w	rt_error

;------------------------------------------------------------------------------
; OPEN "I": Fopen for reading, buffer of $400 bytes.
;------------------------------------------------------------------------------
open_input:
	bsr.s	check_channel_free
	bsr.w	fopen_read
	move.w	d1,2(a3)
	move.w	d0,(a3)
	moveq	#1,d1
	move.l	d1,4(a3)
	move.l	#$4000400,$c(a3)
	bsr.s	alloc_channel_buffer
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "A": Fopen for writing, buffer, Fseek to the end.
;------------------------------------------------------------------------------
open_append:
	moveq	#79,d1
	bsr.s	check_channel_free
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
; OPEN "O": creates the file (mod_1ee), buffer of $400 bytes.
;------------------------------------------------------------------------------
open_output:
	bsr.s	check_channel_free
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
; OPEN "U": like "R" with record length 0.
;------------------------------------------------------------------------------
open_update:
	moveq	#0,d4
	moveq	#82,d1

;------------------------------------------------------------------------------
; OPEN "R": Fopen read/write (creates the file if not found), record length d4.
;------------------------------------------------------------------------------
open_random:
	bsr.w	check_channel_free
	move.w	#$2,-(sp)
	move.l	a1,-(sp)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	addq.l	#8,sp
	bpl.s	.l034a0
	moveq	#-33,d2                         ; -33 = file not found: create it
	cmp.l	d2,d0
	bne.w	err_tos
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
.l034a0:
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
; OPEN "F": directory channel: Fsetdta($376(a5)), Fsfirst of the name; the DTA (44 bytes) goes into the channel buffer.
;------------------------------------------------------------------------------
open_directory:
	pea	dta(a5)
	move.w	#$1a,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	tst.w	(a3)
	bne.w	err_file_already_open
	move.l	#$46527878,2(a3)                ; 'FRxx' mode of a directory channel
	move.w	#$2,(a3)
	move.l	#$2c0000,$c(a3)
	move.w	d4,-(sp)
	bsr.w	alloc_channel_buffer
	move.l	a1,-(sp)
	move.w	#$4e,-(sp)
	bsr.w	rt_gemdos
	bpl.s	.l03504
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
	not.w	$e(a3)
	moveq	#0,d0
.l03504:
	addq.l	#8,sp

;------------------------------------------------------------------------------
; Copies the DTA $376(a5) into the channel buffer.
;------------------------------------------------------------------------------
copy_dta_to_channel:
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l03510:
	move.l	(a1)+,(a0)+
	dbra	d0,.l03510
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "K": counts the open K channels, then like a device.
;------------------------------------------------------------------------------
open_keyboard_channel:
	addq.b	#1,kbd_channels_open(a5)

;------------------------------------------------------------------------------
; OPEN of a device channel (P, V, C, M, K): type 1, no buffer.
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
; FIELD channel d0: the FIELD items follow (offset $c0(a5) = 0, channel $c2(a5)).
; jsr $16a4(a5): FIELD #channel d0: starts the FIELD items that follow (offset 0)
;------------------------------------------------------------------------------
rt_field_channel:
	subq.w	#1,d0
	moveq	#15,d1
	and.l	d1,d0
	move.l	d0,field_offset(a5)
	rts

;------------------------------------------------------------------------------
; FIELD item: d1 bytes AS the string variable a0: the variable becomes a FIELD string (channel, offset; marked\nby a set
; bit 7 at -4) into the channel's record buffer.
; jsr $16a8(a5): FIELD item: d1 bytes AS the string variable a0 (becomes a FIELD string into the channel's record
; buffer)
;------------------------------------------------------------------------------
rt_field_item:
	move.w	d1,-(sp)
	move.l	a5,d0
	movea.l	a5,a2
	move.w	$c2(a5),(a2)+
	clr.w	(a2)+
	move.w	field_offset(a5),(a2)
	moveq	#6,d1
	movea.l	a0,a2
	bsr.w	rt_string_assign
	movea.l	(a0)+,a1
	tas	-$4(a1)
	move.w	(sp)+,d0
	add.w	d0,field_offset(a5)
	move.w	d0,(a0)
	rts

;------------------------------------------------------------------------------
; FIELD item of a size alone (d1): skips d1 bytes of the record.
; jsr $16ac(a5): FIELD item of a size alone (d1), no variable: skips d1 bytes of the record
;------------------------------------------------------------------------------
rt_field_skip:
	add.w	d1,field_offset(a5)
	rts

;------------------------------------------------------------------------------
; GET channel d0, record d1: reads the record into the channel buffer (directory channel 'F': next entry, Fsnext).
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
	beq.s	.l035b4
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
.l035b4:
	tst.w	$e(a3)
	bne.s	.l035ec
	tst.w	4(a3)
	bne.s	.l035ec
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l035ca:
	move.l	(a0)+,(a1)+
	dbra	d0,.l035ca
	move.w	#$4f,-(sp)
	bsr.w	rt_gemdos
	bpl.s	.l035e6
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	not.w	$e(a3)
.l035e6:
	addq.l	#2,sp
	bra.w	copy_dta_to_channel
.l035ec:
	clr.w	4(a3)
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Random channel (else mod_14d): Fseek to record d1 (1-based; bad number -> mod_187); past the end of file seeks\nto the
; end. Out: d3 = bytes missing up to the record, a0 = the buffer.
;------------------------------------------------------------------------------
seek_record:
	cmpi.w	#$52,2(a3)
	bne.w	err_bad_file_mode
	subq.l	#1,d1
	bmi.w	err_illegal_function_call
	move.l	d1,4(a3)
	move.w	d1,d0
	swap	d1
	mulu.w	$c(a3),d1
	swap	d1
	clr.w	d1
	mulu.w	$c(a3),d0
	add.l	d1,d0
	bmi.w	err_illegal_function_call
	move.l	d0,-(sp)
	clr.w	-(sp)
	move.w	(a3),-(sp)
	move.l	d0,-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
	bpl.s	.l0364a
	moveq	#-64,d1
	cmp.l	d1,d0
	bne.w	err_tos
	addq.l	#8,sp
	move.w	#$2,(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
.l0364a:
	lea	$a(sp),sp
	move.l	(sp)+,d3
	sub.l	d0,d3
	movea.l	8(a3),a0
	rts

;------------------------------------------------------------------------------
; PUT channel d0, record d1: writes the channel buffer as record d1 (filling a gap past the end of file first).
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
.l03670:
	tst.l	d3
	beq.s	.l0369c
	pea	$1000.w
	move.l	d3,d0
	cmpi.l	#$70000,d0
	bcs.s	.l03688
	move.l	#$70000,d0
.l03688:
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	sub.l	d0,d3
	bra.s	.l03670
.l0369c:
	move.l	a0,-(sp)
	move.w	$c(a3),-(sp)
	clr.w	-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	clr.w	$e(a3)
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Fdelete then Fcreate of the C string at a1. Out: d0 = handle. Errors -> mod_182.
; Piece $1ee of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
create_file:
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bpl.s	.l036d0
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
.l036d0:
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fopen of the C string at a1 for reading. Out: d0 = handle. Errors -> mod_182.
; Piece $181 of the library (needs rt_mouseon, mod_182)
;------------------------------------------------------------------------------
fopen_read:
	clr.w	-(sp)

;------------------------------------------------------------------------------
; Fopen of a1 with the mode on the stack.
;------------------------------------------------------------------------------
fopen_mode:
	move.l	a1,-(sp)
	move.w	#$3d,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fclose of the file $2e2(a5) and clears it.
; Piece $183 of the library (needs rt_mouseon)
;------------------------------------------------------------------------------
fclose_load_file:
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3e,-(sp)
	bsr.w	rt_gemdos
	addq.l	#4,sp
	clr.w	load_file_handle(a5)
	rts

;------------------------------------------------------------------------------
; BLOAD name d0/d1, address d2: reads the whole file to the address.
; jsr $16b8(a5): BLOAD name d0/d1, address d2: reads the whole file to the address
;------------------------------------------------------------------------------
rt_bload:
	bsr.w	copy_filename_to_buffer
	bsr.s	fopen_read
	move.w	d0,load_file_handle(a5)
	move.l	d2,-(sp)
	move.l	#$400000,-(sp)
	move.w	d0,-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$c(sp),sp
	bra.s	fclose_load_file

;------------------------------------------------------------------------------
; BSAVE name d0/d1, address d2, length d3 (0: the length $9c(a5)).
; jsr $16bc(a5): BSAVE name d0/d1, address d2, length d3: writes the memory block to the file
;------------------------------------------------------------------------------
rt_bsave:
	bsr.w	copy_filename_to_buffer
	bsr.s	create_file
	move.w	d0,load_file_handle(a5)
	move.l	d2,-(sp)
	tst.l	d3
	bne.s	.l03746
	move.l	bsave_length(a5),d3
.l03746:
	move.l	d3,-(sp)
	move.w	d0,-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	bmi.w	err_tos
	lea	$c(sp),sp
	bra.s	fclose_load_file

;------------------------------------------------------------------------------
; SCREEN a,b,c (d1, d0, d2): calls mod_140_part26 with the flag $79f(a5) set.
; jsr $16c0(a5): SCREEN a,b,c (d1 = screen number, d0 = address, d2 = mode; 0 for those left out): sets up/selects the
; logical or physical screen
;------------------------------------------------------------------------------
rt_screen:
	move.l	d1,d0
	st	screen_cmd_flag(a5)
	bsr.w	screen_switch
	sf	screen_cmd_flag(a5)
	rts

;------------------------------------------------------------------------------
; SORT of a one-dimensional array a0 (n = d4, type d0), ascending.
; jsr $16c4(a5): SORT a(n): sorts the one-dimensional array a0 (element type d0), d4 elements, ascending
;------------------------------------------------------------------------------
rt_sort_asc:
	moveq	#0,d2
	bra.s	sort_plain

;------------------------------------------------------------------------------
; SORT of a one-dimensional array, descending (DESC).
; jsr $16c8(a5): SORT DESC a(n): sorts the array a0 (type d0), d4 elements, descending
;------------------------------------------------------------------------------
rt_sort_desc:
	moveq	#12,d2

;------------------------------------------------------------------------------
; SORT without TO: no index array (dat_03b68 swap routine).
;------------------------------------------------------------------------------
sort_plain:
	movem.l	d6-d7/a3-a4,-(sp)
	moveq	#-1,d3
	lea	sort_swap_routines(pc),a3
	bra.s	sort_common

;------------------------------------------------------------------------------
; SORT array a0 TO the index array a1 (types d0/d1), ascending.
; jsr $16cc(a5): SORT a(n) TO b(0): sorts a0 ascending, moving the index array a1 (type d1) along
;------------------------------------------------------------------------------
rt_sort_asc_to:
	moveq	#0,d2
	bra.s	sort_with_index

;------------------------------------------------------------------------------
; SORT array a0 TO the index array a1, descending.
; jsr $16d0(a5): SORT DESC a(n) TO b(0): sorts a0 descending, moving the index array a1 along
;------------------------------------------------------------------------------
rt_sort_desc_to:
	moveq	#12,d2

;------------------------------------------------------------------------------
; SORT ... TO: the second array a1 is swapped along (its swap routine from dat_038e8).
;------------------------------------------------------------------------------
sort_with_index:
	movem.l	d6-d7/a3-a4,-(sp)
	move.l	-$4(a1),d3
	lea	sort_swap_with_index(pc),a3
	lea	sort_swap_table(pc),a4
	ext.w	d1
	add.w	d1,d1
	adda.w	0(a4,d1.w),a4
	move.l	a4,(a5)

;------------------------------------------------------------------------------
; Picks the compare (dat_038d0) and swap (dat_038e8) routines for the element type, the element count, and\nruns the
; quicksort.
;------------------------------------------------------------------------------
sort_common:
	ext.w	d0
	lea	sort_swap_table(pc),a2
	add.w	d0,d0
	adda.w	0(a2,d0.w),a2
	move.l	-$4(a0),d1
	cmp.l	d1,d3
	bcc.s	.l037b4
	move.l	d3,d1
.l037b4:
	tst.l	d4
	beq.s	.l037be
	cmp.l	d1,d4
	bcc.s	.l037be
	move.l	d4,d1
.l037be:
	subq.l	#1,d1
	exg	a3,a0
	movea.l	a1,a4
	lea	sort_compare_table(pc),a1
	add.w	d2,d0
	adda.w	0(a1,d0.w),a1
	moveq	#0,d0
	movem.l	d0-d1/sp,4(a5)
	bsr.s	quicksort
	bra.s	sort_exit

;------------------------------------------------------------------------------
; Fallback when the stack runs low: a simple exchange sort over the range.
;------------------------------------------------------------------------------
sort_simple:
	movem.l	4(a5),d0-d1/sp
.l037e0:
	move.l	d0,d2
.l037e2:
	move.l	d2,d4
	addq.l	#1,d2
	move.l	d2,d5
	jsr	(a1)
	bcc.s	.l037ee
	jsr	(a0)
.l037ee:
	cmp.l	d1,d2
	bcs.s	.l037e2
	subq.l	#1,d1
	cmp.l	d1,d0
	bcs.s	.l037e0

;------------------------------------------------------------------------------
; Restores registers and returns.
;------------------------------------------------------------------------------
sort_exit:
	movem.l	(sp)+,d6-d7/a3-a4

;------------------------------------------------------------------------------
; rts.
;------------------------------------------------------------------------------
sort_rts:
	rts

;------------------------------------------------------------------------------
; Recursive quicksort of the elements d0..d1 (compare a1, swap a0); falls back to sort_simple when sp gets near the
; stack limit.
;------------------------------------------------------------------------------
quicksort:
	cmp.l	d1,d0
	bcc.s	sort_rts
	cmpa.l	stack_limit(a5),sp
	bcs.s	sort_simple
	move.l	d0,d4
	move.l	d1,d5
	jsr	(a1)
	bcc.s	.l03812
	jsr	(a0)
.l03812:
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
	bcc.s	.l0382e
	jsr	(a0)
	bra.s	.l03846
.l0382e:
	move.l	d4,d5
	move.l	d0,d4
	jsr	(a1)
	bcc.s	.l03838
	jsr	(a0)
.l03838:
	move.l	d5,d4
	bra.s	.l03846
.l0383c:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
	move.l	d5,d4
.l03846:
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l0389e
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l0383c
	cmp.l	d3,d4
	beq.s	.l0383c
	move.l	d4,d5
	move.l	d2,d4
	addq.l	#1,d2
	jsr	(a1)
	bcc.s	.l03876
	move.l	d4,d2
	move.l	d5,-(sp)
	move.l	d3,d5
	jsr	(a0)
	move.l	(sp)+,d5
	subq.l	#1,d3
	bra.s	.l03876
.l0386e:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
.l03876:
	move.l	d5,d4
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l0389e
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l0386e
	cmp.l	d3,d4
	beq.s	.l0386e
	move.l	d3,d5
	subq.l	#1,d3
	jsr	(a1)
	bcc.s	.l03846
	move.l	d5,d3
	move.l	d4,-(sp)
	move.l	d2,d4
	jsr	(a0)
	move.l	(sp)+,d4
	addq.l	#1,d2
	bra.s	.l03846
.l0389e:
	subq.l	#1,d2
	exg	d2,d4
	move.l	d3,d5
	jsr	(a1)
	bcc.s	.l038b0
	jsr	(a0)
	add.l	d4,d5
	sub.l	d2,d5
	move.l	d5,d2
.l038b0:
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

; Word offsets of the SORT compare routines per element type (ascending, then descending).
sort_compare_table:
	dc.w	$00ce,$0068,$0022,$0042,$005e,$0144,$00ce,$0068
	dc.w	$0022,$0042,$005e,$0320

; Word offsets of the SORT swap routines per element type, followed by compare routines (code kept as data).
sort_swap_table:
	dc.w	$02ee,$02c2,$0282,$029a,$02b2,$2c04,$2e05,$e586
	dc.w	$e587,$2c33,$6800,$2e33,$7800,$0686,$8000,$0000
	dc.w	$0687,$8000,$0000,$be86,$4e75,$2c04,$2e05,$dc86
	dc.w	$de87,$3c33,$6800,$3e33,$7800,$0646,$8000,$0647
	dc.w	$8000,$be46,$4e75,$1e33,$5800,$be33,$4800,$4e75
	dc.w	$48e7,$00c0,$2c04,$2e05,$dc86,$de87,$dc84,$de85
	dc.w	$dc86,$de87,$41f3,$6800,$43f3,$7800,$3c18,$3e19
	dc.w	$0646,$8000,$0647,$8000,$0806,$0000
	bne.s	.l0396e
	btst	#$0,d7
	bne.s	.l03982
	cmp.w	d6,d7
	bne.s	.l0397c
	move.l	(a1)+,d7
	cmp.l	(a0)+,d7
	bra.s	.l0397c
.l0396e:
	btst	#$0,d7
	beq.s	.l0398c
	cmp.w	d7,d6
	bne.s	.l0397c
	move.l	(a0)+,d7
	cmp.l	(a1)+,d7
.l0397c:
	movem.l	(sp)+,a0-a1
	rts
.l03982:
	move.w	#$ff,ccr
	movem.l	(sp)+,a0-a1
	rts
.l0398c:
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
	bne.s	.l039dc
	btst	#$0,d7
	bne.s	.l039f8
	cmp.w	d6,d7
	bne.s	.l039f2
	move.l	(a1)+,d7
	cmp.l	(a0)+,d7
	bne.s	.l039f2
	move.l	(a1)+,d7
	move.l	(a0)+,d6
	cmp.l	d6,d7
	bra.s	.l039f2
.l039dc:
	btst	#$0,d7
	beq.s	.l03a02
	cmp.w	d7,d6
	bne.s	.l039f2
	move.l	(a0)+,d7
	cmp.l	(a1)+,d7
	bne.s	.l039f2
	move.l	(a0)+,d7
	move.l	(a1)+,d6
	cmp.l	d6,d7
.l039f2:
	movem.l	(sp)+,a0-a1
	rts
.l039f8:
	move.w	#$ff,ccr
	movem.l	(sp)+,a0-a1
	rts
.l03a02:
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
	bcc.s	.l03a3c
	move.w	d7,d6
.l03a3c:
	cmp.w	d6,d6
	bra.s	.l03a42
.l03a40:
	cmpm.b	(a0)+,(a1)+
.l03a42:
	dbne	d6,.l03a40
	bne.s	.l03a4e
	move.w	d7,d6
	swap	d7
	cmp.w	d7,d6
.l03a4e:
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
; Alphabetic string compare (SORT of strings): next character of the first string.
;------------------------------------------------------------------------------
sortcmp_alpha_next_a:
	dbra	d6,sortcmp_alpha_get_a

;------------------------------------------------------------------------------
; First string exhausted: result "lower or equal".
;------------------------------------------------------------------------------
sortcmp_alpha_end_a:
	move.w	#$0,ccr
	bra.s	sortcmp_alpha_exit

;------------------------------------------------------------------------------
; Fetches the sort key of the next character of the first string.
;------------------------------------------------------------------------------
sortcmp_alpha_get_a:
	move.b	(a0)+,d0
	bsr.s	sort_key_of_char
	beq.s	sortcmp_alpha_next_a

;------------------------------------------------------------------------------
; Next character of the second string (exhausted: result "greater").
;------------------------------------------------------------------------------
sortcmp_alpha_next_b:
	dbra	d7,sortcmp_alpha_get_b
	move.w	#$ff,ccr

;------------------------------------------------------------------------------
; Restores registers and returns the compare flags.
;------------------------------------------------------------------------------
sortcmp_alpha_exit:
	movem.l	(sp)+,d0-d1/a0-a2
	rts

;------------------------------------------------------------------------------
; Fetches the sort key of the next character of the second string and compares.
;------------------------------------------------------------------------------
sortcmp_alpha_get_b:
	exg	d0,d1
	move.b	(a1)+,d0
	bsr.s	sort_key_of_char
	exg	d0,d1
	beq.s	sortcmp_alpha_next_b
.l03aa4:
	cmp.b	d0,d1
	bne.s	sortcmp_alpha_exit
	lsr.w	#8,d1
	bne.s	.l03ab2
	lsr.w	#8,d0
	beq.s	sortcmp_alpha_next_a
	bra.s	sortcmp_alpha_next_b
.l03ab2:
	lsr.w	#8,d0
	bne.s	.l03aa4
.l03ab6:
	dbra	d6,.l03abc
	bra.s	sortcmp_alpha_end_a
.l03abc:
	move.b	(a0)+,d0
	bsr.s	sort_key_of_char
	beq.s	.l03ab6
	bra.s	.l03aa4

;------------------------------------------------------------------------------
; Sort key of the character d0: letters -> 1-26 (case ignored), digits kept, accented letters mapped via the table\nthat
; follows, other characters 0 (ignored); some map to two letters (high byte).
;------------------------------------------------------------------------------
sort_key_of_char:
	cmpi.b	#$20,d0
	beq.s	.l03b0a
	cmpi.b	#$30,d0
	bcs.s	.l03b12
	cmpi.b	#$3a,d0
	bcs.s	.l03b10
	cmpi.b	#$41,d0
	bcs.s	.l03b12
	cmpi.b	#$5b,d0
	bcs.s	.l03b0a
	cmpi.b	#$61,d0
	bcs.s	.l03b12
	cmpi.b	#$7b,d0
	bcs.s	.l03b0a
	cmpi.b	#$39,d0
	bvc.s	.l03b12
	move.b	sortcmp_alpha_exit+2(pc,d0.w),d0
	bpl.s	sort_key_of_char
	addi.w	#$541,d0
	cmpi.b	#$14,d0
	bne.s	.l03b08
	move.w	#$2020,d0
.l03b08:
	rts
.l03b0a:
	andi.w	#$1f,d0
	addq.w	#1,d0
.l03b10:
	rts
.l03b12:
	moveq	#0,d0
	rts
	dc.w	$43d5,$4541
	dc.b	$c1
	dc.b	'AACEEEIII'
	dc.w	$c141,$45c1,$c14f,$cf4f,$5555,$59cf,$d52e,$2e2e
	dc.b	$d3
	dc.b	'.AIOUNNAO........AOOO'
	dc.w	$cfcf,$4141,$4f00

; Swaps two elements and the matching elements of the TO array (code kept as data).
sort_swap_with_index:
	dc.w	$4e92,$2f0a,$c94b,$2455,$4e92,$c94b,$245f,$4e75

; Jump to the swap routine (a2) followed by the swap routines per element type (code kept as data).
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
; KILL name d0/d1: Fdelete. Errors -> mod_182.
; jsr $16d4(a5): KILL name d0/d1: Fdelete; errors -> TOS error
;------------------------------------------------------------------------------
rt_kill:
	bsr.w	copy_filename_to_buffer
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; Copies the name a0 (d3+1 characters) to a1 as a C string; a2 = the position after the last ':' or '\',\nd4 = set when
; it has a '?' or '*'.
; Piece $1c8 of the library
;------------------------------------------------------------------------------
parse_path_wildcards:
	move.b	(a0)+,d2
	move.b	d2,(a1)+
	cmpi.b	#$3a,d2
	beq.s	.l03c5e
	cmpi.b	#$5c,d2
	bne.s	.l03c62
.l03c5e:
	movea.l	a1,a2
	sf	d4
.l03c62:
	cmpi.b	#$3f,d2
	bne.s	.l03c6a
	st	d4
.l03c6a:
	cmpi.b	#$2a,d2
	bne.s	parse_path_loop
	st	d4

;------------------------------------------------------------------------------
; Loop / entry of parse_path_wildcards (d3 = count - 1).
;------------------------------------------------------------------------------
parse_path_loop:
	dbra	d3,parse_path_wildcards
	clr.b	(a1)
	rts

;------------------------------------------------------------------------------
; COPY: builds the source name (path a3 + entry name) and the destination name (a4; d5 > 0: name with '.BAK',\nd5 < 0:
; same name, 0: the given name) for the directory entry a1 (long size, name).
; Piece $1d2 of the library (needs rt_mouseon, mod_174, mod_181, mod_182, mod_183, mod_1ee, mod_1fb)
;------------------------------------------------------------------------------
copy_make_names:
	movem.l	a3-a4,-(sp)
	move.l	(a1)+,d7
	tst.b	d5
	beq.s	.l03cb4
	bpl.s	.l03c90
.l03c86:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	move.b	d0,(a4)+
	bne.s	.l03c86
	bra.s	.l03cb8
.l03c90:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	cmpi.b	#$2e,d0
	beq.s	.l03ca2
	move.b	d0,(a4)+
	bne.s	.l03c90
	subq.l	#1,a0
	subq.l	#1,a4
.l03ca2:
	move.b	#$2e,(a4)+
	move.b	#$42,(a4)+
	move.b	#$41,(a4)+
	move.b	#$4b,(a4)+
	clr.b	(a4)+
.l03cb4:
	move.b	(a1)+,(a3)+
	bne.s	.l03cb4
.l03cb8:
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; COPY source d2 TO destination d0/d1 (wildcards allowed): collects the matching directory entries (Fsfirst/Fsnext)\nin
; the string area, then copies the files through the free string space in chunks. Errors -> mod_182 / mod_187.
; jsr $16d8(a5): COPY source TO destination (wildcards allowed): copies the matching files through the free string space
; (Fsfirst/Fsnext, Fread/Fwrite)
;------------------------------------------------------------------------------
rt_copy:
	bsr.w	str_garbage_collect
	movem.l	d6-d7/a3-a4,-(sp)
	lea	work_buffer(a5),a1
	movea.l	a1,a2
	movea.l	d2,a0
	sf	d4
	bsr.s	parse_path_loop
	move.b	d4,d5
	movea.l	a2,a3
	lea	pexec_filename(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	sf	d4
	bsr.s	parse_path_loop
	movea.l	a2,a4
	cmp.b	d4,d5
	bcs.w	err_illegal_function_call
	tst.b	(a4)
	bne.s	copy_collect_files
	st	d5

;------------------------------------------------------------------------------
; Collects the entries (size + name, 18 bytes each) of the files matching the source.
;------------------------------------------------------------------------------
copy_collect_files:
	pea	dta(a5)
	move.w	#$1a,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	movea.l	string_heap_top(a5),a2
	move.l	temp_string_ptr(a5),d3
	move.l	d3,d4
	moveq	#18,d0
	sub.l	d0,d3
	clr.w	-(sp)
	pea	work_buffer(a5)
	move.w	#$4e,-(sp)
.l03d18:
	bsr.w	rt_gemdos
	bmi.s	.l03d36
	moveq	#8,d0
	lea	$390(a5),a0
	cmp.l	a2,d3
	bcs.w	err_out_of_memory
.l03d2a:
	move.w	(a0)+,(a2)+
	dbra	d0,.l03d2a
	move.w	#$4f,(sp)
	bra.s	.l03d18
.l03d36:
	move.l	a2,d3
	movea.l	string_heap_top(a5),a0
	movea.l	a0,a2
	addq.l	#8,sp
	moveq	#0,d1
	moveq	#0,d2

;------------------------------------------------------------------------------
; Reads source files into the free memory until it is full (or all are read).
;------------------------------------------------------------------------------
copy_next_batch:
	move.l	d3,d6
	cmp.l	a0,d3
	bne.s	.l03d50
	movem.l	(sp)+,d6-d7/a3-a4
	rts
.l03d50:
	movea.l	a0,a1
	bsr.w	copy_make_names
	lea	work_buffer(a5),a1
	bsr.w	fopen_read
	move.w	d0,load_file_handle(a5)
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
	bcs.s	.l03dac
	move.l	d6,-(sp)
	add.l	d7,d6
	move.l	d7,-(sp)
	moveq	#0,d1
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	lea	$c(sp),sp
	bmi.w	err_tos
	bsr.w	fclose_load_file
	lea	$12(a0),a0
	cmp.l	a0,d3
	beq.s	.l03dcc
	bra.s	.l03d50
.l03dac:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d1
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)
	bsr.w	rt_gemdos
	lea	$c(sp),sp
	bmi.w	err_tos
	bsr.w	fclose_load_file
.l03dcc:
	move.l	d3,d6

;------------------------------------------------------------------------------
; Writes the buffered data to the destination files (creating or reopening them).
;------------------------------------------------------------------------------
copy_write_next:
	movea.l	a2,a1
	bsr.w	copy_make_names
	lea	pexec_filename(a5),a1
	pea	copy_write_opened(pc)
	tst.l	d2
	beq.w	create_file
	move.w	#$1,-(sp)
	bra.w	fopen_mode

;------------------------------------------------------------------------------
; Continues writing into the opened destination file.
;------------------------------------------------------------------------------
copy_write_opened:
	move.w	d0,load_file_handle(a5)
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
	bcs.s	.l03e34
	move.l	d6,-(sp)
	add.l	d7,d6
	move.l	d7,-(sp)
	moveq	#0,d2
	move.w	load_file_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	bsr.w	fclose_load_file
	lea	$12(a2),a2
	cmp.l	a2,d3
	beq.s	.l03e50
	bra.s	copy_write_next
.l03e34:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d2
	move.w	load_file_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	bsr.w	fclose_load_file
.l03e50:
	bra.w	copy_next_batch

;------------------------------------------------------------------------------
; LSET var$ = s: copies the string d0/d1 left-justified into the variable a2 (FIELD strings too), padding with spaces.
; jsr $16dc(a5): LSET var$ = s$: copies the string d0/d1 left-justified into the (FIELD) string variable a2, padding
; with spaces
;------------------------------------------------------------------------------
rt_lset:
	movea.l	(a2)+,a0
	move.w	(a2),d2
	tst.b	-$4(a0)
	bpl.s	.l03e6c
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	$1da(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l03e6c:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l03e74
	move.w	d2,d1
.l03e74:
	sub.w	d1,d2
	bra.s	.l03e7a
.l03e78:
	move.b	(a1)+,(a0)+
.l03e7a:
	dbra	d1,.l03e78
	moveq	#32,d0
	bra.s	.l03e84
.l03e82:
	move.b	d0,(a0)+
.l03e84:
	dbra	d2,.l03e82
	rts

;------------------------------------------------------------------------------
; RSET: copies the string d0/d1 right-justified into the variable a2, padding on the left with spaces.
; jsr $16e0(a5): RSET var$ = s$: copies the string d0/d1 right-justified into the (FIELD) string variable a2, padding on
; the left with spaces
;------------------------------------------------------------------------------
rt_rset:
	movea.l	(a2)+,a0
	move.w	(a2),d2
	tst.b	-$4(a0)
	bpl.s	.l03ea2
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	$1da(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l03ea2:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l03eae
	adda.w	d1,a1
	move.w	d2,d1
	suba.w	d1,a1
.l03eae:
	sub.w	d1,d2
	moveq	#32,d0
	bra.s	.l03eb6
.l03eb4:
	move.b	d0,(a0)+
.l03eb6:
	dbra	d2,.l03eb4
	bra.s	.l03ebe
.l03ebc:
	move.b	(a1)+,(a0)+
.l03ebe:
	dbra	d1,.l03ebc
	rts

;------------------------------------------------------------------------------
; LINE COLOR = d0 (vsl_color, VDI 17).
; jsr $16e4(a5): LINE COLOR = d0 (vsl_color, VDI 17)
;------------------------------------------------------------------------------
rt_line_color:
	moveq	#17,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; LINE STYLE = d0 (vsl_type, VDI 15).
; jsr $16e8(a5): LINE STYLE = d0 (vsl_type, VDI 15)
;------------------------------------------------------------------------------
rt_line_style:
	moveq	#15,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; SPRITE n,x,y: sets the screen address of sprite n (d5, entry of 24 bytes in the sprite table $112(a5)) from\nx d0 / y
; d1 (clipped to the screen; the resolution from the sprite entry); -1 leaves it unchanged.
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
	bmi.s	.l03f58
	move.w	#$280,d2
	moveq	#16,d4
	move.w	#$190,d3
	moveq	#16,d5
	moveq	#80,d6
	moveq	#1,d7
	cmpi.w	#$5,(a0)
	bcc.s	.l03f18
	move.w	#$c8,d3
	moveq	#8,d5
	add.w	d6,d6
	moveq	#2,d7
	cmpi.w	#$3,(a0)
	bcc.s	.l03f18
	move.w	#$140,d2
	moveq	#8,d4
	moveq	#3,d7
.l03f18:
	btst	#$0,1(a0)
	bne.s	.l03f24
	add.w	d4,d4
	add.w	d5,d5
.l03f24:
	sub.w	d4,d2
	sub.w	d5,d3
	cmp.w	d2,d0
	bcs.s	.l03f2e
	move.w	d2,d0
.l03f2e:
	cmp.w	d3,d1
	bcs.s	.l03f34
	move.w	d3,d1
.l03f34:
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
.l03f58:
	movem.l	(sp)+,d5-d7
	rts

;------------------------------------------------------------------------------
; SPRITE n: stores the long d0 at +6 of the sprite's entry.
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
; SPRITE n: stores d0 and d1 at +$a of the sprite's entry.
; jsr $16f4(a5): SPRITE n,,,,b,c: stores d0 and d1 (colour/mode words) at +$a/+$c of sprite d5's record
;------------------------------------------------------------------------------
rt_sprite_colors:
	move.w	d5,d4
	add.w	d4,d4
	add.w	d5,d4
	subq.w	#3,d4
	asl.w	#3,d4
	lea	$11c(a5),a0
	adda.w	d4,a0
	move.w	d0,(a0)+
	move.w	d1,(a0)+
	rts

;------------------------------------------------------------------------------
; RESTORE: sets the DATA pointer $34a(a5) to the first DATA block after the address a0 (0: the first one),\nfollowing
; the chain of DATA blocks from the program header (+$28).
; jsr $16f8(a5): RESTORE (also used by ON ... and CLEAR with a0 = 0): sets the READ pointer to the first DATA block at
; or after code address a0
;------------------------------------------------------------------------------
rt_restore:
	movea.l	program_data(a5),a1
	lea	$30(a1),a2
	adda.w	#$28,a1
.l03f94:
	movea.l	(a1),a1
	adda.l	a2,a1
	cmpa.l	a1,a0
	bcc.s	.l03f94
	addq.l	#4,a1
	move.l	a1,data_pointer(a5)
	rts

;------------------------------------------------------------------------------
; The text '*.*' (default mask of FILES), read as code by the disassembler.
;------------------------------------------------------------------------------
files_default_mask:
	move.l	$2a00(a6),d5

;------------------------------------------------------------------------------
; FILES mask d0/d1 ('*.*' if empty): lists the matching files (name, a '\*.*' mark for folders, size) on the output.
; jsr $16fc(a5): FILES mask d0/d1 ('*.*' if empty): lists the matching directory entries (name, folder mark, size) on
; the current output
;------------------------------------------------------------------------------
rt_files:
	movea.l	d0,a0
	move.w	d1,d3
	bne.s	.l03fb4
	lea	files_default_mask(pc),a0
	moveq	#3,d3
.l03fb4:
	lea	work_buffer(a5),a1
	movea.l	a1,a2
	bsr.w	parse_path_loop
	pea	dta(a5)
	move.w	#$1a,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	move.w	#$37,-(sp)
	pea	work_buffer(a5)
	move.w	#$4e,-(sp)
.l03fd8:
	bsr.w	rt_gemdos
	bpl.s	.l03fe8
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	bra.s	.l04050
.l03fe8:
	tst.w	cmd_channel(a5)
	bne.s	.l03ff4
	moveq	#75,d0
	bsr.w	print_esc
.l03ff4:
	lea	files_padding(pc),a0
	moveq	#6,d1
	bsr.w	print_chars
	lea	$394(a5),a0
	movea.l	a2,a1
.l04004:
	move.b	(a0)+,(a1)+
	bne.s	.l04004
	subq.l	#1,a1
	btst	#$4,$38b(a5)
	beq.s	.l04022
	moveq	#42,d2
	move.b	#$5c,(a1)+
	move.b	d2,(a1)+
	move.b	#$2e,(a1)+
	move.b	d2,(a1)+
	clr.b	(a1)
.l04022:
	move.w	a1,d2
	sub.w	a2,d2
	move.w	a1,d1
	lea	work_buffer(a5),a0
	sub.w	a0,d1
	bsr.w	print_chars
	lea	files_padding(pc,d2.w),a0
	moveq	#16,d1
	sub.w	d2,d1
	bsr.w	print_chars
	move.l	$390(a5),d0
	bsr.w	rt_str_long
	bsr.w	rt_print_string_newline
	move.w	#$4f,(sp)
	bra.s	.l03fd8
.l04050:
	addq.l	#8,sp
	rts

; Quote and spaces used to pad the FILES list.
files_padding:
	dc.b	$27,'               '

;------------------------------------------------------------------------------
; ON HELP GOSUB: handler address a0 to $35e(a5).
; jsr $1700(a5): ON HELP GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_help_gosub:
	move.l	a0,on_help_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON KEY GOSUB: handler address a0 to $366(a5).
; jsr $1704(a5): ON KEY GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_key_gosub:
	move.l	a0,on_key_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON MOUSEBUT GOSUB: handler address a0 to $35a(a5).
; jsr $1708(a5): ON MOUSEBUT GOSUB: stores the handler address a0
;------------------------------------------------------------------------------
rt_on_mousebut_gosub:
	move.l	a0,on_mousebut_handler(a5)
	rts

;------------------------------------------------------------------------------
; ON TIMER (seconds d0/d1, single) GOSUB a0: interval = seconds*200 ticks to $372(a5), due time, handler to $36a(a5).
; jsr $170c(a5): ON TIMER t GOSUB: d0/d1 = seconds (single) -> interval in 200 Hz ticks and next due time, handler
; address a0
;------------------------------------------------------------------------------
rt_on_timer_gosub:
	moveq	#16,d3
	move.l	#$c8000000,d2                   ; 200 (ticks per second) as a single
	bsr.w	fp_mul_single
	bsr.w	rt_single_to_long
	move.l	d0,on_timer_interval(a5)
	add.l	$4ba.w,d0                       ; _hz_200
	move.l	d0,on_timer_due(a5)
	move.l	a0,on_timer_handler(a5)
	rts

;------------------------------------------------------------------------------
; MAT a = unit matrix (square, d0/d1 bounds; else mod_187): clears it and sets the diagonal to 1.
; jsr $1710(a5): MAT a = unit matrix: clears the square matrix a0 (bounds d0/d1, type d4) and sets the diagonal to 1;
; not square -> ERROR 5
;------------------------------------------------------------------------------
rt_mat_identity:
	addq.w	#1,d0
	addq.w	#1,d1
	movem.l	d1/d6-d7/a3-a4,-(sp)
	move.b	d4,mat_type(a5)
	cmp.w	d0,d1
	bne.w	err_illegal_function_call
	movea.l	a0,a3
	subq.w	#1,d0
	move.w	d0,d4
	bsr.w	mat_elem_offset
	lea	0(a3,d3.l),a1
	move.b	mat_type(a5),d4
	bsr.w	rt_mat_clear
	move.l	(sp)+,d4
	move.w	#$2,d2
	move.l	#$80000000,d1
	bra.s	.l040dc
.l040ce:
	move.l	d4,d0
	bsr.w	mat_elem_offset
	move.w	d2,0(a3,d3.l)
	move.l	d1,2(a3,d3.l)
.l040dc:
	dbra	d4,.l040ce
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; MAT operation on each row of the matrix a0 (mod_1c9 per row; singles/doubles only).
; jsr $1714(a5): MAT a = a * x: multiplies every element of the matrix a0 (bounds d0/d1, type d4 single/double) by the
; number d2/d3/d5 (adds it when the MAT flag is set)
;------------------------------------------------------------------------------
rt_mat_scalar_mul:
	addq.w	#1,d0
	addq.w	#1,d1
	movem.l	d6-d7/a3-a4,-(sp)
	movem.l	d2-d3/d5,-(sp)
	movea.l	a0,a3
	move.b	d4,mat_type(a5)
	subq.w	#2,d4
	bcc.w	err_illegal_function_call
	move.w	d1,mat_size(a5)
	move.w	d0,d7
	clr.w	mat_row(a5)
.l04108:
	movem.l	(sp),d0-d1/d4
	move.w	d7,-(sp)
	bsr.w	mat_row_op
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d1
	move.w	(sp)+,d7
	cmp.w	d7,d1
	bcs.s	.l04108
	movem.l	(sp)+,d3-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; MAT a = b * c (matrix product): checks the dimensions (mod_187), sums the products into a temporary matrix\nand copies
; it into a.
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
	move.b	d6,mat_type(a5)
	move.w	d2,$a4(a5)
	move.w	d3,$a6(a5)
	move.w	d5,$a8(a5)
	move.l	a1,input_prompt_flag(a5)
	move.l	a2,mat_inverse(a5)
	move.l	a0,$b2(a5)
	cmp.w	d3,d4
	bne.w	err_illegal_function_call
	cmp.w	d5,d1
	bne.w	err_illegal_function_call
	cmp.w	d2,d0
	bne.w	err_illegal_function_call
	move.l	a0,-(sp)
	movem.l	d0/d3-d4/a0,-(sp)
	movea.l	a0,a3
	exg	d0,d4
	move.l	d1,d0
	bsr.w	mat_elem_offset
	move.l	d3,$c(sp)
	bsr.w	mat_copy_to_temp
	move.l	a3,$b2(a5)
	movem.l	(sp)+,d0/d3-d4
	clr.w	mat_row(a5)
.l04188:
	clr.w	mat_col(a5)
.l0418c:
	clr.w	$b8(a5)
	bsr.w	fp_zero_double
	movem.l	d0-d1/d4,-(sp)
.l04198:
	movea.l	input_prompt_flag(a5),a3
	move.w	mat_row(a5),d0
	move.w	$b8(a5),d4
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	movea.l	mat_inverse(a5),a3
	move.w	mat_col(a5),d4
	move.w	$b8(a5),d0
	bsr.w	mat_elem_offset
	adda.l	d3,a3
	move.w	(a3)+,d1
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	movea.l	input_prompt_flag(a5),a3
	adda.l	a4,a3
	move.w	(a3)+,d3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	bsr.w	mat_mul_elem
	movem.l	(sp)+,d2-d3/d5
	bsr.w	mat_add_elem
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,$b8(a5)
	move.w	$b8(a5),d1
	cmp.w	$a6(a5),d1
	bcs.s	.l04198
	movea.l	$b2(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movem.l	(sp)+,d0-d1/d4
	movea.l	d3,a4
	bsr.w	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	$a8(a5),d4
	bcs.w	.l0418c
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$a4(a5),d0
	bcs.w	.l04188

;------------------------------------------------------------------------------
; Copies the temporary result matrix into the destination (sub_0980c) and returns.
;------------------------------------------------------------------------------
mat_copy_result:
	movem.l	(sp)+,d3/a3
	addq.l	#6,d3
	tst.b	mat_type(a5)
	bne.s	.l04234
	addq.l	#4,d3
.l04234:
	move.l	d3,d2
	movea.l	$b2(a5),a2
	bsr.w	mat_copy_data
	movem.l	(sp)+,d7/a3-a4
	rts

;------------------------------------------------------------------------------
; Signals a pending event: copies the patch entry jt_1384 over jt_1388, so the next rt_between_statements call\nruns the
; events (rt_between_statements_events).
; Piece $148 of the library
;------------------------------------------------------------------------------
signal_event:
	move.l	a0,-(sp)
	lea	jt_1384(pc),a0
	move.l	(a0)+,(a0)
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MAT CLEAR: clears the elements a0..a1 of an array of type d4 (numbers to 0, strings to empty).
; jsr $171c(a5): MAT CLEAR: clears the elements a0..a1 of an array of type d4 (numbers to 0, strings to empty)
;------------------------------------------------------------------------------
rt_mat_clear:
	subq.b	#1,d4
	bcs.s	.l042b4
	ble.s	.l0429c
	moveq	#1,d0
	subq.b	#2,d4
	bgt.s	.l04264
	bmi.s	.l04262
	moveq	#2,d0
	bra.s	.l04264
.l04262:
	moveq	#4,d0
.l04264:
	add.l	a1,d0
	sub.l	a0,d0
	moveq	#1,d1
	and.w	d0,d1
	moveq	#0,d2
	lsr.l	#2,d0
	bcc.s	.l04274
	move.w	d2,(a0)+
.l04274:
	lsr.l	#1,d0
	bcc.s	.l0427a
	move.l	d2,(a0)+
.l0427a:
	lsr.l	#1,d0
	bcc.s	.l0428a
	bra.s	.l04286
.l04280:
	swap	d0
.l04282:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l04286:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l0428a:
	dbra	d0,.l04282
	swap	d0
	dbra	d0,.l04280
	tst.w	d1
	beq.s	.l0429a
	move.b	d2,(a0)+
.l0429a:
	rts
.l0429c:
	beq.s	.l042a2
	move.l	a5,d1
	bra.s	.l042a8
.l042a2:
	move.l	#$80000000,d1
.l042a8:
	clr.w	d2
.l042aa:
	move.l	d1,(a0)+
	move.w	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l042aa
	rts
.l042b4:
	move.w	#$8000,d1
	moveq	#0,d2
.l042ba:
	move.w	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l042ba
	rts

;------------------------------------------------------------------------------
; MAT on a square matrix (probably the inverse): makes a unit matrix (rt_mat_7) and runs the elimination mod_1ce_part2.
; jsr $1720(a5): MAT a = INV(b): sets a to the unit matrix and solves by Gauss elimination; not square/mismatch -> ERROR
; 5, singular -> ERROR 47
;------------------------------------------------------------------------------
rt_mat_inv:
	movem.l	d0-d4/a0-a4,-(sp)
	addq.w	#1,d2
	addq.w	#1,d3
	move.w	d2,d0
	move.w	d3,d4
	movea.l	a1,a3
	bsr.w	mat_elem_offset
	bsr.w	mat_copy_to_temp
	move.l	a3,input_prompt_flag(a5)
	movem.l	(sp)+,d0-d4/a0-a4
	movea.l	input_prompt_flag(a5),a1
	movem.l	d0-d3/a0-a3,-(sp)
	bsr.w	rt_mat_identity
	movem.l	(sp)+,d0-d3/a0-a3
	addq.w	#1,d0
	addq.w	#1,d1
	addq.w	#1,d2
	addq.w	#1,d3
	movem.l	d6-d7/a3-a4,-(sp)
	cmp.w	d0,d1
	bne.w	err_illegal_function_call
	cmp.w	d2,d3
	bne.w	err_illegal_function_call
	cmp.w	d0,d2
	bne.w	err_illegal_function_call
	move.w	d0,mat_size(a5)
	move.l	a0,mat_inverse(a5)
	movea.l	a1,a3
	move.w	d1,d4
	bsr.w	mat_elem_offset
	st	mat_invert_flag(a5)
	bsr.w	mat_gauss
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; RESUME (d0 = -2), RESUME NEXT (-1) or RESUME label (address d0): continues after an error (no error -> ERROR 20).
; jsr $1724(a5): RESUME (d0 = -2), RESUME NEXT (d0 = -1) or RESUME label (address d0): continues after an error with the
; stack saved at the error; no error -> ERROR 20
;------------------------------------------------------------------------------
rt_resume:
	move.l	d0,d2
	moveq	#20,d0
	move.l	error_address_2(a5),d1
	beq.w	rt_error
	sf	in_error_handler(a5)
	movea.l	error_sp(a5),sp
	clr.l	error_address_2(a5)
	tst.l	d2
	bmi.s	.l04350
	movea.l	d2,a0
	jmp	(a0)
.l04350:
	addq.w	#1,d2
	beq.s	.l0435a
	movea.l	d1,a0
	jmp	-$4(a0)
.l0435a:
	move.l	d1,d0
	bsr.w	find_line_number
	movea.l	8(a0),a0
	movea.l	program_data(a5),a1
	jmp	$30(a1,a0.l)

;------------------------------------------------------------------------------
; END: ends the program.
; jsr $1390(a5): END: restores the system (events, vectors, screen, VDI/AES), closes files and exits the program
;------------------------------------------------------------------------------
rt_end:
	bra.w	end_program_cleanup

;------------------------------------------------------------------------------
; MODE "D": sets the country (date format) $8f4(a5) from the string (mod_1c2).
; jsr $1728(a5): MODE "x" for DATE$: sets the country (date format) from the string d0/d1
;------------------------------------------------------------------------------
rt_mode_date:
	lea	country_mode(a5),a1

;------------------------------------------------------------------------------
; Looks up the string d0/d1 (upper-cased, up to 4 characters) in dat_043a0 and stores its index at (a1).
; Piece $1c2 of the library (needs rt_print_at)
;------------------------------------------------------------------------------
set_country_mode:
	bsr.w	rt_upper
	movea.l	d0,a0
	moveq	#0,d0
	bra.s	.l04382
.l0437e:
	asl.l	#8,d0
	move.b	(a0)+,d0
.l04382:
	dbra	d1,.l0437e
	lea	country_codes(pc),a0
	moveq	#4,d1
.l0438c:
	cmp.l	(a0)+,d0
	dbeq	d1,.l0438c
	addq.w	#1,d1
	move.w	d1,(a1)
	rts

; Country codes of MODE: 'I', 'F^', 'F', 'D', 'GB' (longs).
country_codes:
	dc.w	$0000,$0049,$0000,$465e,$0000,$0046,$0000,$0044
	dc.w	$0000,$4742

;------------------------------------------------------------------------------
; MODE = d0: the writing mode (vswr_mode, VDI 32).
; jsr $172c(a5): MODE = d0: the VDI writing mode (vswr_mode, VDI 32)
;------------------------------------------------------------------------------
rt_mode_write:
	moveq	#32,d1

;------------------------------------------------------------------------------
; Calls the VDI function d1 with intin[0] = d0 (no points).
; Piece $1ef of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_set_attribute:
	move.w	d1,vdi_contrl(a5)
	clr.w	$3d2(a5)
	move.w	#$1,$3d6(a5)
	move.w	d0,vdi_intin(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; LOCATE row d0, column d1: ESC Y.
; jsr $1730(a5): LOCATE row d0, column d1: positions the text cursor (ESC Y)
;------------------------------------------------------------------------------
rt_locate:
	addi.b	#$20,d0
	addi.b	#$1f,d1
	movem.l	d0-d1,-(sp)
	moveq	#89,d0
	bsr.w	print_esc
	movem.l	(sp)+,d0-d1
	exg	d0,d1
	bsr.w	print_char_to_cmd_channel
	exg	d0,d1
	bra.w	print_char_to_cmd_channel

;------------------------------------------------------------------------------
; IPL d0: sets the interrupt level (negative also disables break, $347(a5)).
; jsr $1734(a5): IPL d0: sets the interrupt mask (0-7); negative also disables break (CTRL-C)
;------------------------------------------------------------------------------
rt_ipl:
	tst.l	d0
	smi	break_disabled(a5)
	asl.w	#8,d0
	andi.w	#$700,d0
	ori.w	#$2000,d0
	move.w	d0,sr
	rts

;------------------------------------------------------------------------------
; VDI call with the arrays of the program (addresses in the variables at d1-d5(a6), counts in the high words);\nwith
; coordinate scaling on ($308(a5)) converts the points to and back from device coordinates.
; jsr $1738(a5): VDI call: control/intin/ptsin/intout/ptsout arrays from the program's variables (offsets d1-d5 from a6,
; counts in the high words); scales coordinates when user coordinates are on
;------------------------------------------------------------------------------
rt_vdi_call:
	lea	aes_pb(a5),a1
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
	tst.w	coord_scaling(a5)
	beq.s	vdi_call_keep_handle
	move.w	d5,-(sp)
	swap	d5
	move.l	0(a6,d5.w),-(sp)
	movem.w	coord_scale(a5),d4-d7
	move.w	d0,-(sp)
	move.b	(sp),d2
	bra.s	.l0446a
.l04446:
	movem.w	(a0),d0-d1
	btst	#$0,d2
	bne.s	.l04452
	not.w	d1
.l04452:
	add.w	d0,d0
	add.w	d1,d1
	mulu.w	d6,d0
	mulu.w	d7,d1
	swap	d0
	swap	d1
	lsr.b	#1,d1
	bcs.s	.l04466
	add.w	d4,d0
	add.w	d5,d1
.l04466:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l0446a:
	dbra	d3,.l04446
	bsr.s	vdi_call_keep_handle
	move.w	(sp)+,d2
	movea.l	(sp)+,a0
	move.w	(sp)+,d3
	movem.w	coord_scale(a5),d4-d7
	bra.s	.l044aa
.l0447e:
	movem.w	(a0),d0-d1
	btst	#$0,d3
	bne.s	.l0448c
	sub.w	d4,d0
	sub.w	d5,d1
.l0448c:
	swap	d0
	swap	d1
	clr.w	d0
	clr.w	d1
	lsr.l	#1,d0
	lsr.l	#1,d1
	divu.w	d6,d0
	divu.w	d7,d1
	lsr.b	#1,d3
	bcs.s	.l044a6
	not.w	d1
	bclr	#$f,d1
.l044a6:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l044aa:
	dbra	d3,.l0447e
	rts

;------------------------------------------------------------------------------
; Calls the VDI (trap #2, d0 = 115); keeps the old contrl[6] unless the call was v_opnvwk/v_opnwk.
;------------------------------------------------------------------------------
vdi_call_keep_handle:
	movea.l	d1,a0
	move.l	(a0),-(sp)
	movea.l	(a0),a0
	move.w	$c(a0),-(sp)
	move.w	(a0),-(sp)
	moveq	#115,d0
	bsr.w	trap2_disable_events
	move.w	(sp)+,d0
	cmpi.w	#$64,d0                         ; v_opnvwk/v_opnwk return a new handle
	beq.s	.l044da
	cmpi.w	#$1,d0
	beq.s	.l044da
	move.w	(sp)+,d0
	movea.l	(sp)+,a0
	move.w	d0,$c(a0)
	rts
.l044da:
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; AES call with the arrays of the program (control, global, intin, intout, addrin, addrout from the variables).
; jsr $173c(a5): AES call: control/global/intin/intout/addrin/addrout arrays from the program's variables; trap #2 with
; d0 = 200
;------------------------------------------------------------------------------
rt_aes_call:
	lea	aes_pb(a5),a1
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
	bra.w	trap2_disable_events

;------------------------------------------------------------------------------
; TIME$ = "hh:mm:ss": sets the time (Tsettime). Too short -> mod_187.
; jsr $1740(a5): TIME$ = "hh:mm:ss" (d0/d1): sets the time (Tsettime); shorter than 8 -> ERROR 5
;------------------------------------------------------------------------------
rt_time_set:
	subq.w	#8,d1
	bcs.w	err_illegal_function_call
	movea.l	d0,a1
	bsr.s	parse_two_digits
	move.w	d1,d0
	bsr.s	parse_two_digits
	asl.w	#6,d0
	or.w	d1,d0
	bsr.s	parse_two_digits
	asl.w	#5,d0
	lsr.w	#1,d1
	or.w	d1,d0
	move.w	d0,-(sp)
	move.w	#$2d,-(sp)
	bsr.w	rt_gemdos
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Parses one or two decimal digits at a1 (a leading space allowed) into d1.
; Piece $1cf of the library
;------------------------------------------------------------------------------
parse_two_digits:
	moveq	#0,d1
	moveq	#0,d2
	moveq	#32,d3
	moveq	#48,d4
	moveq	#10,d5
	bsr.s	parse_digit
	beq.s	.l0455a
	cmp.b	(a1),d5
	beq.s	.l04564
.l0455a:
	bsr.s	parse_digit
	move.b	(a1),d2
	sub.b	d4,d2
	cmp.b	d5,d2
	bcs.s	.l04566
.l04564:
	addq.l	#1,a1
.l04566:
	rts

;------------------------------------------------------------------------------
; Adds the digit at (a1)+ to d1; a non-digit returns from the caller.
;------------------------------------------------------------------------------
parse_digit:
	move.b	(a1)+,d2
	cmp.b	d3,d2
	beq.s	.l0457c
	sub.b	d4,d2
	bcs.s	.l0457e
	cmp.b	d5,d2
	bcc.s	.l0457e
	mulu.w	d5,d1
	add.w	d2,d1
	tst.w	d5
.l0457c:
	rts
.l0457e:
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; DATE$ = date: sets the date (Tsetdate) in the country's format.
; jsr $1744(a5): DATE$ = date (d0/d1, country format): sets the date (Tsetdate); shorter than 8 -> ERROR 5
;------------------------------------------------------------------------------
rt_date_set:
	subq.w	#8,d1
	bcs.w	err_illegal_function_call
	movea.l	d0,a1
	bsr.s	parse_two_digits
	move.w	d1,d0
	bsr.s	parse_two_digits
	tst.w	country_mode(a5)
	bne.s	.l0459a
	asl.w	#5,d0
	bra.s	.l0459c
.l0459a:
	asl.w	#5,d1
.l0459c:
	or.w	d1,d0
	bsr.s	parse_two_digits
	subi.w	#$50,d1
	bcc.s	.l045aa
	addi.w	#$64,d1
.l045aa:
	ror.w	#7,d1
	or.w	d1,d0
	move.w	d0,-(sp)
	move.w	#$2b,-(sp)
	bsr.w	rt_gemdos
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Jumps to mod_157_part7 (parses the USING format).
;------------------------------------------------------------------------------
parse_using_format_stub:
	bra.w	using_parse_format

;------------------------------------------------------------------------------
; MID$(var$, start d2, length d3) = s$ (d0/d1): overwrites part of the variable a2 in place (no change of length).
; jsr $1748(a5): MID$(var$, start d2, length d3 (-1 left out)) = s$ (d0/d1): overwrites part of the string variable a2
; in place
;------------------------------------------------------------------------------
rt_mid_assign:
	movea.l	d0,a1
	movea.l	(a2)+,a0
	move.w	(a2),d0
	tst.b	-$4(a0)
	bpl.s	.l045da
	move.w	(a0)+,d4
	asl.w	#4,d4
	lea	$1da(a5),a2
	movea.l	(a0)+,a0
	adda.l	0(a2,d4.w),a0
.l045da:
	subq.w	#1,d2
	sub.w	d2,d0
	bcs.s	.l045f6
	adda.w	d2,a0
	cmp.w	d0,d3
	bcc.s	.l045e8
	move.w	d3,d0
.l045e8:
	cmp.w	d0,d1
	bcc.s	.l045ee
	move.w	d1,d0
.l045ee:
	bra.s	.l045f2
.l045f0:
	move.b	(a1)+,(a0)+
.l045f2:
	dbra	d0,.l045f0
.l045f6:
	rts

;------------------------------------------------------------------------------
; DRAW x d1, y d0: plots a point (v_pline with 2 equal points) and remembers it as the last position $ba(a5).
; jsr $174c(a5): DRAW x,y: plots one point (v_pline) and remembers it as the last DRAW position
;------------------------------------------------------------------------------
rt_draw:
	move.w	d0,d2
	movem.w	d1-d2,draw_last_xy(a5)
	lea	work_buffer(a5),a0
	move.w	d1,(a0)+
	movem.w	d0-d2,(a0)
	bra.s	vdi_polyline_2

;------------------------------------------------------------------------------
; DRAW ... TO x d0, y d1: line from the last position (v_pline), which becomes x,y.
; jsr $1750(a5): DRAW ... TO x,y: line from the last DRAW position to x,y (v_pline), which becomes the new position
;------------------------------------------------------------------------------
rt_draw_to:
	move.w	d0,d3
	move.w	d1,d2
	movem.w	draw_last_xy(a5),d0-d1
	movem.w	d2-d3,draw_last_xy(a5)
	movem.w	d0-d3,work_buffer(a5)

;------------------------------------------------------------------------------
; v_pline (VDI 6) with the 2 points in ptsin.
; Piece $1d0 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_polyline_2:
	move.l	#$60002,vdi_contrl(a5)
	clr.w	$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; BOX x1 d2, y1 d3, x2 d4, y2 d5: outline with v_pline (5 points).
; jsr $1754(a5): BOX x1 d2, y1 d3, x2 d4, y2 d5: rectangle outline (v_pline, 5 points)
;------------------------------------------------------------------------------
rt_box:
	lea	work_buffer(a5),a0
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
	beq.s	.l04652
	bgt.s	.l04650
	subq.w	#2,d3
.l04650:
	addq.w	#1,d3
.l04652:
	move.w	d3,(a0)+
	move.l	#$60005,vdi_contrl(a5)
	clr.w	$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PBOX: filled rectangle (v_bar, VDI 11 sub 1).
; jsr $1758(a5): PBOX x1,y1,x2,y2 (d2-d5): filled rectangle (v_bar)
;------------------------------------------------------------------------------
rt_pbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	clr.w	$3d6(a5)
	move.w	#$1,$3da(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; RBOX: rounded rectangle (v_rbox, VDI 11 sub 8).
; jsr $175c(a5): RBOX x1,y1,x2,y2 (d2-d5): rounded rectangle (v_rbox)
;------------------------------------------------------------------------------
rt_rbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	clr.w	$3d6(a5)
	move.w	#$8,$3da(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PRBOX: filled rounded rectangle (v_rfbox, VDI 11 sub 9).
; jsr $1760(a5): PRBOX x1,y1,x2,y2 (d2-d5): filled rounded rectangle (v_rfbox)
;------------------------------------------------------------------------------
rt_prbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	clr.w	$3d6(a5)
	move.w	#$9,$3da(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; CLIP x,y,w,h (d2-d5): sets the clipping rectangle (vs_clip, VDI 129) and remembers it at $31e(a5).
; jsr $1764(a5): CLIP x,y,w,h (d2-d5): sets the clipping rectangle (vs_clip on) and remembers it
;------------------------------------------------------------------------------
rt_clip_set:
	moveq	#1,d0

;------------------------------------------------------------------------------
; vs_clip with d0 = on/off; converts the rectangle (sub_06e1c) when $312(a5) is set.
;------------------------------------------------------------------------------
set_clip:
	move.b	d0,clip_on(a5)
	move.w	d0,vdi_intin(a5)
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$810002,vdi_contrl(a5)
	move.w	#$1,$3d6(a5)
	tst.b	coord_transform(a5)
	beq.s	.l046e2
	moveq	#2,d0
	bsr.w	ndc_transform_n
.l046e2:
	movem.w	work_buffer(a5),d2-d5
	movem.w	d2-d5,clip_rect(a5)
	bra.w	vdi_call

;------------------------------------------------------------------------------
; CIRCLE x,y,r: full circle (start 0, end 3600).
; jsr $1768(a5): CIRCLE x,y,r: full circle (start 0, end 3600) via rt_circle_arc
;------------------------------------------------------------------------------
rt_circle:
	clr.w	d4
	move.w	#$e10,d5

;------------------------------------------------------------------------------
; CIRCLE x d1, y d2, r d3, start d4, end d5: v_arc (VDI 11 sub 2).
; jsr $176c(a5): CIRCLE x d1, y d2, r d3, start d4, end d5 (1/10 degree): v_arc
;------------------------------------------------------------------------------
rt_circle_arc:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$424(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0004,vdi_contrl(a5)
	moveq	#2,d0
	move.w	d0,$3d6(a5)
	move.w	d0,$3da(a5)
	bra.w	vdi_call_ndc_size3

;------------------------------------------------------------------------------
; PCIRCLE x,y,r: v_circle (VDI 11 sub 4).
; jsr $1770(a5): PCIRCLE x d1, y d2, r d3: filled circle (v_circle)
;------------------------------------------------------------------------------
rt_pcircle:
	move.w	d3,$420(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0003,vdi_contrl(a5)
	clr.w	$3d6(a5)
	move.w	#$4,$3da(a5)
	bra.w	vdi_call_ndc_size2

;------------------------------------------------------------------------------
; PCIRCLE x,y,r,start,end: v_pieslice (VDI 11 sub 3).
; jsr $1774(a5): PCIRCLE x,y,r,start,end: pie slice (v_pieslice)
;------------------------------------------------------------------------------
rt_pcircle_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$424(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0004,vdi_contrl(a5)
	move.w	#$2,$3d6(a5)
	move.w	#$3,$3da(a5)
	bra.w	vdi_call_ndc_size3

;------------------------------------------------------------------------------
; ELLIPSE x,y,rx,ry: full ellipse.
; jsr $1778(a5): ELLIPSE x,y,rx,ry: full ellipse via rt_ellipse_arc
;------------------------------------------------------------------------------
rt_ellipse:
	clr.w	d4
	move.w	#$e10,d5

;------------------------------------------------------------------------------
; ELLIPSE x,y,rx,ry,start,end: v_ellarc (VDI 11 sub 6).
; jsr $177c(a5): ELLIPSE x d1, y d2, rx d3, ry d0, start d4, end d5: elliptical arc (v_ellarc)
;------------------------------------------------------------------------------
rt_ellipse_arc:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	move.w	#$2,$3d6(a5)
	move.w	#$6,$3da(a5)
	bra.w	vdi_call_ndc_size1

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry: v_ellipse (VDI 11 sub 5).
; jsr $1780(a5): PELLIPSE x,y,rx,ry: filled ellipse (v_ellipse)
;------------------------------------------------------------------------------
rt_pellipse:
	move.l	#$e10,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	move.w	#$0,$3d6(a5)
	move.w	#$5,$3da(a5)
	bra.w	vdi_call_ndc_size1

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry,start,end: v_ellpie (VDI 11 sub 7).
; jsr $1784(a5): PELLIPSE x,y,rx,ry,start,end: elliptical pie (v_ellpie)
;------------------------------------------------------------------------------
rt_pellipse_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	move.w	#$2,$3d6(a5)
	move.w	#$7,$3da(a5)
	bra.w	vdi_call_ndc_size1

;------------------------------------------------------------------------------
; TEXT COLOR = d0 (vst_color, VDI 22).
; jsr $1788(a5): TEXT COLOR = d0 (vst_color, VDI 22)
;------------------------------------------------------------------------------
rt_text_color:
	moveq	#22,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; TEXT HEIGHT = d0: vst_point (VDI 107); a negative value sets the height in pixels (vst_height, VDI 12).
; jsr $178c(a5): TEXT HEIGHT = d0: vst_point (VDI 107); negative: height in pixels (vst_height, VDI 12)
;------------------------------------------------------------------------------
rt_text_height:
	moveq	#107,d1
	move.l	d0,work_buffer(a5)
	neg.l	d0
	bpl.w	vdi_set_attribute
	move.l	#$c0001,vdi_contrl(a5)
	clr.w	$3d6(a5)
	bra.w	vdi_call_ndc_width

;------------------------------------------------------------------------------
; TEXT STYLE = d0 (vst_effects, VDI 106).
; jsr $1790(a5): TEXT STYLE = d0 (vst_effects, VDI 106)
;------------------------------------------------------------------------------
rt_text_style:
	moveq	#106,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; TEXT x d2, y d3, s$ d0/d1: v_gtext (VDI 8).
; jsr $1794(a5): TEXT x d2, y d3, s$ d0/d1: graphic text (v_gtext)
;------------------------------------------------------------------------------
rt_text:
	movem.w	d2-d3,work_buffer(a5)
	lea	vdi_intin(a5),a0
	bsr.s	string_to_intin
	move.l	#$80001,vdi_contrl(a5)
	move.w	#$a,$3da(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; Copies the string d0/d1 (at most 256 characters, else mod_161) as words to a0 (VDI intin); count to contrl[3].
; Piece $1d1 of the library (needs mod_161)
;------------------------------------------------------------------------------
string_to_intin:
	move.w	d1,$3d6(a5)
	cmpi.w	#$101,d1
	bcc.w	err_string_too_long
	movea.l	d0,a1
	clr.w	d0
	bra.s	.l0483c
.l04838:
	move.b	(a1)+,d0
	move.w	d0,(a0)+
.l0483c:
	dbra	d1,.l04838
	rts

;------------------------------------------------------------------------------
; TEXT x,y,s$,w,a,b: v_justified (VDI 11 sub 10).
; jsr $1798(a5): TEXT x,y,s$,w,a,b: justified graphic text (v_justified); d2/d3 = position, d5 = width, d4 = spacing
; flags
;------------------------------------------------------------------------------
rt_text_justified:
	lea	vdi_intin(a5),a0
	move.l	d4,(a0)+
	movem.w	d2-d3/d5,work_buffer(a5)
	bsr.s	string_to_intin
	move.l	#$b0002,vdi_contrl(a5)
	addq.w	#2,$3d6(a5)
	move.w	#$a,$3da(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; FILL COLOR = d0 (vsf_color, VDI 25).
; jsr $179c(a5): FILL COLOR = d0 (vsf_color, VDI 25)
;------------------------------------------------------------------------------
rt_fill_color:
	moveq	#25,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL STYLE = d0, d1: vsf_interior (VDI 23) d1, then vsf_style (VDI 24) d0.
; jsr $17a0(a5): FILL STYLE = d1,d0: vsf_interior (VDI 23) d1, then vsf_style (VDI 24) d0
;------------------------------------------------------------------------------
rt_fill_style:
	move.l	#$170000,vdi_contrl(a5)
	move.w	#$1,$3d6(a5)
	move.w	d1,vdi_intin(a5)
	move.l	d0,-(sp)
	bsr.w	vdi_call_ndc
	move.l	(sp)+,d0
	moveq	#24,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL x d2, y d3, colour d0: v_contourfill (VDI 103).
; jsr $17a4(a5): FILL x d2, y d3, colour d0: seed fill (v_contourfill)
;------------------------------------------------------------------------------
rt_fill:
	move.w	d0,vdi_intin(a5)
	movem.w	d2-d3,work_buffer(a5)
	move.l	#$670001,vdi_contrl(a5)
	move.w	#$1,$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; FRE(address d0) as a statement: unlinks a MEMORY block from the list $356(a5) and Mfrees it.
; jsr $17a8(a5): FRE(address d0) as a statement: unlinks a MEMORY block from the block list and Mfrees it
;------------------------------------------------------------------------------
rt_fre_block:
	subq.l	#4,d0
	lea	malloc_list(a5),a0
	bra.s	.l048b6
.l048b0:
	cmp.l	d1,d0
	beq.s	.l048bc
	movea.l	d1,a0
.l048b6:
	move.l	(a0),d1
	bne.s	.l048b0
	bra.s	.l048c0
.l048bc:
	movea.l	d1,a1
	move.l	(a1),(a0)
.l048c0:
	move.l	d0,-(sp)
	move.w	#$49,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; COMMON variable (a2, type d2): in a CHAINed program takes the kept value from the reserved COMMON area at the top\nof
; the string area; first time: notes the variable for CHAIN. Out of order -> mod_187.
; jsr $17ac(a5): COMMON variable (a2, type d2): takes the value kept by CHAIN for it (first run: notes the variable for
; CHAIN); out of order -> ERROR 5
;------------------------------------------------------------------------------
rt_common:
	movea.l	(sp)+,a0
	cmpa.l	stack_top_minus_4(a5),sp
	bne.s	.l048f4
	move.l	a2,-(sp)
	move.w	d2,-(sp)
	addq.l	#6,common_size(a5)
	subq.l	#6,stack_top_minus_4(a5)
	move.l	a0,-(sp)
	movea.l	string_area_end(a5),a0
	move.l	temp_string_reserve(a5),d0
	beq.s	.l04928
	suba.l	d0,a0
	cmpa.l	temp_string_base(a5),a0
.l048f4:
	bne.w	err_illegal_function_call
	move.l	a0,d1
	move.l	(a0)+,d0
	sub.l	d1,d0
	add.l	d0,temp_string_base(a5)
	sub.l	d0,temp_string_reserve(a5)
	subq.b	#1,d2
	beq.s	.l04920
	bcs.s	.l0491e
	bpl.s	.l04916
	move.w	(a0)+,d1
	move.l	a0,d0
	bra.w	rt_string_assign
.l04916:
	subq.b	#2,d2
	bcs.s	.l04922
	beq.s	.l04924
	bra.s	.l04926
.l0491e:
	move.l	(a0)+,(a2)+
.l04920:
	move.w	(a0)+,(a2)+
.l04922:
	move.w	(a0)+,(a2)+
.l04924:
	move.b	(a0)+,(a2)+
.l04926:
	move.b	(a0)+,(a2)+
.l04928:
	rts

;------------------------------------------------------------------------------
; BACKUP name d0/d1: copies the matching files to '.BAK' files (the COPY code with d5 = 1).
; jsr $17b0(a5): BACKUP name d0/d1: makes .BAK copies of the matching files (via the COPY code)
;------------------------------------------------------------------------------
rt_backup:
	bsr.w	str_garbage_collect
	movem.l	d6-d7/a3-a4,-(sp)
	lea	work_buffer(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	parse_path_loop
	movea.l	a2,a3
	lea	pexec_filename(a5),a1
	movea.l	a1,a2
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	parse_path_loop
	movea.l	a2,a4
	moveq	#1,d5
	bra.w	copy_collect_files

;------------------------------------------------------------------------------
; NAME old$ (d2/d3) AS new$ (d0/d1): Frename (no wildcards, else mod_187). Errors -> mod_182.
; jsr $17b4(a5): NAME old$ (d2/d3) AS new$ (d0/d1): Frename; bad names -> ERROR 5, failure -> TOS error
;------------------------------------------------------------------------------
rt_name_as:
	movem.l	d6-d7/a3-a4,-(sp)
	lea	pexec_filename(a5),a1
	movea.l	d2,a0
	sf	d4
	bsr.w	parse_path_loop
	tst.b	d4
	bne.w	err_illegal_function_call
	lea	work_buffer(a5),a1
	movea.l	d0,a0
	move.w	d1,d3
	bsr.w	parse_path_loop
	tst.b	d4
	bne.w	err_illegal_function_call
	pea	work_buffer(a5)
	pea	pexec_filename(a5)
	move.l	#$560000,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$c(sp),sp
	movem.l	(sp)+,d6-d7/a3-a4
	rts

;------------------------------------------------------------------------------
; CLIP off (vs_clip 0).
; jsr $17b8(a5): CLIP without arguments: switches clipping off (vs_clip 0)
;------------------------------------------------------------------------------
rt_clip_off:
	moveq	#0,d0
	bra.w	set_clip

;------------------------------------------------------------------------------
; CHDIR path d0/d1: Dsetdrv for a drive letter, then Dsetpath.
; jsr $17bc(a5): CHDIR path d0/d1: Dsetdrv for a leading drive letter, then Dsetpath
;------------------------------------------------------------------------------
rt_chdir:
	bsr.w	copy_filename_to_buffer
	moveq	#-33,d0
	and.b	(a1)+,d0                        ; drive letter given? Dsetdrv
	cmpi.b	#$3a,(a1)
	bne.s	.l049ca
	subi.w	#$ff41,d0
	cmpi.w	#$10,d0
	bcc.s	.l049ca
	move.w	d0,-(sp)
	move.w	#$e,-(sp)
	bsr.w	rt_gemdos
	addq.l	#4,sp
.l049ca:
	pea	work_buffer(a5)
	move.w	#$3b,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; MKDIR path: Dcreate. Errors -> mod_182.
; jsr $17c0(a5): MKDIR path d0/d1: Dcreate; failure -> TOS error
;------------------------------------------------------------------------------
rt_mkdir:
	bsr.w	copy_filename_to_buffer
	move.l	a1,-(sp)
	move.w	#$39,-(sp)
	bsr.w	rt_gemdos
	bne.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; RMDIR path: Ddelete. Errors -> mod_182.
; jsr $17c4(a5): RMDIR path d0/d1: Ddelete; failure -> TOS error
;------------------------------------------------------------------------------
rt_rmdir:
	bsr.w	copy_filename_to_buffer
	move.l	a1,-(sp)
	move.w	#$3a,-(sp)
	bsr.w	rt_gemdos
	bne.w	err_tos
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; FORM_ALERT(button d2, text d0/d1): form_alert (AES 52). Out: d0 = the button chosen.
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
	lea	$3c8(a5),a0
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	move.w	d0,(a0)+
	clr.w	(a0)+
	moveq	#52,d0
	bsr.w	aes_call
	move.b	d3,(a3)
	moveq	#0,d0
	move.w	aes_intout(a5),d0
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; HCOPY: nothing (rts).
; jsr $17cc(a5): HCOPY (text form): prints the text screen buffer to the printer in 3.05; does nothing (rts) in 3.57
;------------------------------------------------------------------------------
rt_hcopy_text:
	rts

;------------------------------------------------------------------------------
; HCOPY: Scrdmp (XBIOS 20).
; jsr $17d0(a5): HCOPY: hard copy of the screen (XBIOS Scrdmp, 20)
;------------------------------------------------------------------------------
rt_hcopy:
	move.w	#$14,-(sp)
	bsr.w	rt_xbios
	addq.l	#2,sp
	rts

;------------------------------------------------------------------------------
; WVBL: waits for the next vertical blank by watching the video address counter; with IPL >= 4 calls the VBL handler
; itself.
; jsr $17d4(a5): WVBL: waits for the next vertical blank (calls the VBL handler itself when IPL >= 4)
;------------------------------------------------------------------------------
rt_wvbl:
	lea	$ffff8200.w,a0
	move.l	#$7d00,d1
.l04a50:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	beq.s	.l04a50
.l04a66:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	bne.s	.l04a66
	move.w	sr,d0
	andi.w	#$f00,d0
	cmpi.w	#$400,d0
	bcs.s	.l04a90
	move.w	sr,-(sp)
	movea.l	$70.w,a0                        ; VBL vector, call the VBL handler directly when interrupts are masked
	jmp	(a0)
.l04a90:
	rts

;------------------------------------------------------------------------------
; CLS: ESC E.
; jsr $17d8(a5): CLS: clears the screen (ESC E)
;------------------------------------------------------------------------------
rt_cls:
	moveq	#69,d0
	bra.w	print_esc

;------------------------------------------------------------------------------
; WAIT seconds (single d0/d1): waits seconds*200 ticks of _hz_200, calling rt_between_statements meanwhile.
; jsr $17dc(a5): WAIT seconds (single d0/d1): waits seconds*200 ticks of _hz_200, calling rt_between_statements
; meanwhile
;------------------------------------------------------------------------------
rt_wait:
	move.w	#$10,d3
	move.l	#$c8000000,d2
	bsr.w	rt_single_mul
	bsr.w	rt_single_to_long
	add.l	$4ba.w,d0                       ; _hz_200
	bra.s	.l04ab8
.l04ab0:
	move.l	d0,-(sp)
	bsr.w	rt_between_statements
	move.l	(sp)+,d0
.l04ab8:
	cmp.l	$4ba.w,d0                       ; _hz_200
	bgt.s	.l04ab0
	rts

;------------------------------------------------------------------------------
; TUNE channel d1, period d0: sets the PSG tone period and enables the tone in the mixer (0 = off).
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
	add.b	d1,d1
	move.b	d1,(a0)
	move.b	d0,(a1)
	addq.b	#1,d1
	lsr.w	#8,d0
	move.b	d1,(a0)
	move.b	d0,(a1)

;------------------------------------------------------------------------------
; Sets (d2 = 0) or clears the mixer bit d3 of PSG register 7, rewrites the envelope shape, restores SR.
; Piece $1d3 of the library
;------------------------------------------------------------------------------
psg_set_mixer:
	move.b	#$7,(a0)                        ; PSG register 7: mixer
	move.b	(a0),d0
	tst.w	d2
	bne.s	.l04af0
	bset	d3,d0
	bra.s	.l04af2
.l04af0:
	bclr	d3,d0
.l04af2:
	move.b	d0,(a1)
	move.b	#$d,(a0)
	move.b	(a0),(a1)
	move.w	(sp)+,sr
	rts

;------------------------------------------------------------------------------
; VOLUME channel d1, volume d0: PSG volume register and mixer.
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
	bra.s	psg_set_mixer

;------------------------------------------------------------------------------
; VOLUME channel d1, envelope d0, duration d2: envelope mode, period and shape.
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
; Jumps to loc_093a8 (formats a number with the USING format).
;------------------------------------------------------------------------------
format_using:
	bra.w	using_fill_number

;------------------------------------------------------------------------------
; NOISE period d0, channels d1: PSG noise period and mixer noise bits.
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
; MID$: start past the end: empty string.
;------------------------------------------------------------------------------
mid_empty_result:
	move.l	a5,d0
	moveq	#0,d1
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; MID$(string variable a2, start d0, length d1) (LEFT$ from 1): new temporary string (FIELD strings too).
; jsr $17f0(a5): MID$(string variable a2, start d0, length d1) (LEFT$ from 1, RIGHT$): out d0/d1 = new temporary string
;------------------------------------------------------------------------------
rt_mid:
	move.l	a0,-(sp)
	move.l	a1,-(sp)
	movea.l	(a2)+,a1
	tst.b	-$4(a1)
	bpl.s	.l04bb2
	move.l	a3,-(sp)
	move.w	d3,-(sp)
	move.w	(a1)+,d3
	asl.w	#4,d3
	lea	$1da(a5),a3
	movea.l	(a1),a1
	adda.l	0(a3,d3.w),a1
	move.w	(sp)+,d3
	movea.l	(sp)+,a3
.l04bb2:
	tst.w	d0
	beq.s	.l04bb8
	subq.w	#1,d0
.l04bb8:
	adda.w	d0,a1
	sub.w	(a2),d0
	bcc.s	mid_empty_result
	neg.w	d0
	cmp.w	d1,d0
	bcc.s	.l04bc6
	move.w	d0,d1
.l04bc6:
	bsr.w	str_alloc
	move.w	d1,-(sp)
	bra.s	.l04bd0
.l04bce:
	move.b	(a1)+,(a0)+
.l04bd0:
	dbra	d1,.l04bce
	move.w	(sp)+,d1
	movea.l	(sp)+,a1
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; TEXT ROTATION = d0: VDI vst_rotation (opcode 13) through mod_1ef.
; jsr $17f4(a5): TEXT ROTATION = d0 (vst_rotation, VDI 13)
;------------------------------------------------------------------------------
rt_text_rotation:
	moveq	#13,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; FILL PATTERN = a%(0): copies d0 planes of 16 words from the address in d1 to intin ($652(a5)),
; then calls VDI vsf_udpat (opcode 112) with 16*planes intin words.
; jsr $17f8(a5): FILL PATTERN = a%(0): d1 = address of the pattern words, d0 = planes; vsf_udpat (VDI 112)
;------------------------------------------------------------------------------
rt_fill_pattern:
	lea	vdi_intin(a5),a1
	moveq	#0,d5
	bra.s	.l04bfc
.l04bea:
	movea.l	d1,a0
	moveq	#7,d1
	addq.w	#8,d5
.l04bf0:
	move.l	(a0)+,(a1)+
	dbra	d1,.l04bf0
	move.l	d2,d1
	move.l	d3,d2
	move.l	d4,d3
.l04bfc:
	dbra	d0,.l04bea
	add.w	d5,d5
	move.l	#$700000,vdi_contrl(a5)               ; vsf_udpat (112)
	move.w	d5,$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; LINE PATTERN = d0: VDI vsl_udsty (opcode 113) through mod_1ef.
; jsr $17fc(a5): LINE PATTERN = d0 (vsl_udsty, VDI 113)
;------------------------------------------------------------------------------
rt_line_pattern:
	moveq	#113,d1
	bra.w	vdi_set_attribute

;------------------------------------------------------------------------------
; LINE WIDTH = d0: VDI vsl_width (opcode 16); the width is scaled when NDC mode is on.
; jsr $1800(a5): LINE WIDTH = d0 (vsl_width, VDI 16); scaled when NDC is on
;------------------------------------------------------------------------------
rt_line_width:
	move.w	d0,work_buffer(a5)
	move.l	#$100001,vdi_contrl(a5)
	clr.w	$3d6(a5)
	bra.w	vdi_call_ndc_width

;------------------------------------------------------------------------------
; Sets the NDC (normalized device coordinate) window and switches NDC mode on ($312(a5)).
; In: d2,d3 = x1,y1; d4,d5 = x2,y2. Stores x,y,width,height in $314..$31a(a5).
; jsr $1804(a5): NDC x1,y1,x2,y2 (d2-d5): sets the normalised-coordinate window and switches NDC mode on
;------------------------------------------------------------------------------
rt_ndc_window:
	st	coord_transform(a5)
	sub.w	d2,d4
	sub.w	d3,d5
	addq.w	#1,d4
	addq.w	#1,d5
	movem.w	d2-d5,ndc_window(a5)
	rts

;------------------------------------------------------------------------------
; EXEC: Pexec(0) of the file named by d2/d3 (copied to $498(a5)), command line at $418(a5).
; Clears the program's memory first (rt_clear), restores conterm and the runtime state afterwards.
; jsr $1808(a5): EXEC program, command line: shuts the runtime down, Pexec(0) of the program, then reinitialises and
; returns
;------------------------------------------------------------------------------
rt_exec:
	move.l	(sp)+,input_prompt_flag(a5)
	bsr.w	copy_filename_to_buffer
	move.l	d2,d0
	move.w	d3,d1
	lea	pexec_filename(a5),a1
	bsr.w	copy_filename
	bsr.w	rt_clear
	bsr.w	free_stack_and_strings
	lea	$778(a5),sp
	move.b	saved_conterm(a5),$484.w                 ; conterm
	movea.l	basepage(a5),a0
	move.l	$2c(a0),-(sp)
	pea	pexec_filename(a5)
	pea	work_buffer(a5)
	move.l	#$4b0000,-(sp)
	bsr.w	rt_gemdos                       ; GEMDOS Pexec
	bset	#$3,$484.w                      ; conterm
	bsr.w	alloc_stack_and_strings
	movea.l	program_data(a5),a1
	lea	$30(a1),a1
	tst.l	2(a1)
	beq.s	.l04ca0
	tst.l	6(a1)
	beq.s	.l04ca0
	bra.s	.l04ca4
.l04ca0:
	bsr.w	rt_clear
.l04ca4:
	move.l	input_prompt_flag(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; SEEK channel d0 to position d1, mode d2: GEMDOS Fseek ($42). Errors: File not open (56),
; Bad file mode (54) unless the channel was opened random ('R'), TOS errors.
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
	move.w	#$42,-(sp)                      ; Fseek
	bsr.w	rt_gemdos
	bmi.w	err_tos
	lea	$a(sp),sp
	rts

;------------------------------------------------------------------------------
; GET channel d0: Fread ($3f) of d1 bytes to address d2. Errors 56, 54; Input past end (62)
; when fewer bytes were read.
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
	move.w	#$3f,-(sp)                      ; Fread
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	error_62_input_past_end
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; PUT channel d0: Fwrite ($40) of d1 bytes from address d2. Errors 56, 54; Disk full (61)
; when fewer bytes were written.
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
	move.w	#$40,-(sp)                      ; Fwrite
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	err_disk_full
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; POLYGON: VDI v_pline (opcode 6), d0 points of the array whose address is at (a0); NDC-transformed
; when NDC mode is on.
; jsr $1818(a5): POLYGON: d0 points of the coordinate array whose address is at (a0); v_pline (NDC-transformed when on)
;------------------------------------------------------------------------------
rt_polygon:
	move.w	#$6,vdi_contrl(a5)
	move.w	d0,$3d2(a5)
	clr.w	$3d6(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	coord_transform(a5)
	beq.s	.l04d68
	bsr.w	ndc_transform
.l04d68:
	bra.w	vdi_call_ptsin

;------------------------------------------------------------------------------
; PPOLYGON: VDI v_fillarea (opcode 9), d0 points of the array whose address is at (a0); NDC-transformed
; when NDC mode is on.
; jsr $181c(a5): PPOLYGON: d0 points of the coordinate array at (a0); filled polygon (v_fillarea)
;------------------------------------------------------------------------------
rt_ppolygon:
	move.w	#$9,vdi_contrl(a5)
	move.w	d0,$3d2(a5)
	clr.w	$3d6(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	coord_transform(a5)
	beq.s	.l04d88
	bsr.w	ndc_transform
.l04d88:
	bra.w	vdi_call_ptsin

;------------------------------------------------------------------------------
; OUTLINE ON/OFF: VDI vsf_perimeter (opcode 104) with d0.
; jsr $1820(a5): OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104)
;------------------------------------------------------------------------------
rt_outline:
	move.w	d0,vdi_intin(a5)
	move.l	#$680000,vdi_contrl(a5)               ; vsf_perimeter (104)
	move.w	#$1,$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; Unused jump-table entry (illegal).
; jsr $1824(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1824:
	illegal

;------------------------------------------------------------------------------
; INLINE: converts the hex string d0/d1 (at most 511 chars, else String too long) into code at
; $418(a5), appends an rts and calls it with a0 = $40(a5).
; jsr $1828(a5): INLINE hex$: converts the hex string d0/d1 (at most 511 chars, else ERROR 15) into code, appends rts
; and calls it with a0 = parameter
;------------------------------------------------------------------------------
rt_inline:
	cmpi.w	#$200,d1
	bcc.w	err_string_too_long
	movea.l	d0,a0
	lea	work_buffer(a5),a1
	lsr.w	#1,d1
	moveq	#64,d2
	moveq	#15,d3
	bra.s	.l04dd8
.l04dba:
	moveq	#-33,d0
	and.b	(a0)+,d0
	cmp.b	d2,d0
	bcs.s	.l04dc4
	subq.w	#7,d0
.l04dc4:
	and.w	d3,d0
	asl.w	#4,d0
	moveq	#-33,d4
	and.b	(a0)+,d4
	cmp.b	d2,d4
	bcs.s	.l04dd2
	subq.w	#7,d4
.l04dd2:
	and.w	d3,d4
	add.w	d4,d0
	move.b	d0,(a1)+
.l04dd8:
	dbra	d1,.l04dba
	lea	program_data_start(a5),a0
	move.w	#$4e75,(a1)                     ; rts after the code
	jmp	work_buffer(a5)

;------------------------------------------------------------------------------
; NDC: switches NDC mode off ($312(a5) = 0).
; jsr $182c(a5): NDC without arguments: switches NDC (normalised coordinates) mode off
;------------------------------------------------------------------------------
rt_ndc_off:
	sf	coord_transform(a5)
	rts

;------------------------------------------------------------------------------
; Unused jump-table entry (illegal).
; jsr $1830(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1830:
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal
	illegal

;------------------------------------------------------------------------------
; Allocates d1.l bytes (rounded up to even) of string-temporary space below $68(a5).
; Collects garbage (mod_173) when it would cross $60(a5); Out of memory (7) if still too small.
; Out: d0 = a0 = the block's address; $68(a5) updated.
; Piece $162 of the library (needs mod_173, mod_174)
;------------------------------------------------------------------------------
str_alloc_long:
	movea.l	temp_string_ptr(a5),a0
	suba.l	d1,a0
	bra.s	str_alloc_common

;------------------------------------------------------------------------------
; As str_alloc_long, for a word length in d1.
;------------------------------------------------------------------------------
str_alloc:
	movea.l	temp_string_ptr(a5),a0
	suba.w	d1,a0

;------------------------------------------------------------------------------
; Common part of str_alloc: rounds to even, checks against $60(a5), collects garbage if needed.
;------------------------------------------------------------------------------
str_alloc_common:
	btst	#$0,d1
	beq.s	.l04e30
	subq.l	#1,a0
.l04e30:
	cmpa.l	string_heap_top(a5),a0
	bcc.s	.l04e40
	bsr.s	str_garbage_collect
	cmpa.l	string_heap_top(a5),a0
	bcs.w	err_out_of_memory
.l04e40:
	move.l	a0,temp_string_ptr(a5)
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; String garbage collection: walks the string heap from $8a(a5) to $60(a5) (blocks of
; length.w, back-pointer.l, data) and compacts the live ones (back pointer still points at the block),
; updating their owners. Sets $60(a5) to the new end. Saves all registers.
; Piece $173 of the library
;------------------------------------------------------------------------------
str_garbage_collect:
	movem.l	d0-d3/a0-a2,-(sp)
	move.l	#$7fffffff,d3
	movea.l	string_heap_ptr_2(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l04e9c
.l04e60:
	move.w	(a0)+,d0
	move.l	(a0)+,d2
	and.l	d3,d2                           ; bit 31 of the back pointer is a flag
	movea.l	d2,a2
	cmpa.l	(a2),a0
	bne.s	.l04e9a
	move.w	d0,(a1)+
	move.l	-$4(a0),d2
	move.l	d2,(a1)+
	move.l	a1,(a2)
	lsr.w	#2,d0
	bcc.s	.l04e7c
	move.w	(a0)+,(a1)+
.l04e7c:
	lsr.w	#1,d0
	bcc.s	.l04e82
	move.l	(a0)+,(a1)+
.l04e82:
	lsr.w	#1,d0
	bcs.s	.l04e8c
	bra.s	.l04e90
.l04e88:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l04e8c:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l04e90:
	dbra	d0,.l04e88
	cmpa.l	d1,a0
	bcs.s	.l04e60
	bra.s	.l04ea0
.l04e9a:
	adda.l	d0,a0
.l04e9c:
	cmpa.l	d1,a0
	bcs.s	.l04e60
.l04ea0:
	move.l	a1,string_heap_top(a5)
	movem.l	(sp)+,d0-d3/a0-a2
	rts

;------------------------------------------------------------------------------
; Calls GEMDOS (rt_bios) with the parameters on the stack and checks the count returned
; against the requested one (4(sp)): TOS error -> mod_182, short count -> Disk full (61).
; Piece $1fb of the library (needs rt_mouseon, mod_182, mod_1f3)
;------------------------------------------------------------------------------
gemdos_rw_checked:
	move.l	(sp)+,saved_return(a5)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	cmp.l	4(sp),d0
	bne.w	err_disk_full
	move.l	saved_return(a5),-(sp)
	rts
	rte

;------------------------------------------------------------------------------
; SCREEN switch: d0 = screen number. Saves the visible screen into the buffer of the current
; screen ($79a(a5)) and copies the buffer of screen d0 to the display (VDI vro_cpyfm, opcode 109),
; allocating the buffer with Malloc when $79f(a5) is set. Hides the VT52 cursor and the clipping meanwhile.
;------------------------------------------------------------------------------
screen_switch:
	movem.l	d1-d7/a0-a5,-(sp)
	move.w	vdi_handle(a5),-(sp)
	move.b	clip_on(a5),d1
	tst.b	d1
	beq.s	.l04eec
	movem.w	clip_rect(a5),d2-d5
	movem.w	d2-d5,-(sp)
	movem.l	d0-d1,-(sp)
	bsr.w	rt_clip_off
	movem.l	(sp)+,d0-d1
.l04eec:
	move.b	d1,clip_on(a5)
	tst.b	cursor_on(a5)
	beq.s	.l04f0c
	move.b	cursor_on(a5),d1
	movem.l	d0-d1,-(sp)
	moveq	#102,d0                         ; ESC f: cursor off
	bsr.w	print_esc
	movem.l	(sp)+,d0-d1
	move.b	d1,cursor_on(a5)
.l04f0c:
	sf	d5
	move.l	d0,d4
	lea	screen_buffers(a5),a3
	lsl.w	#2,d0
	adda.w	d0,a3
	tst.l	(a3)
	bne.s	.l04f54
	tst.b	screen_cmd_flag(a5)
	beq.s	.l04f54
	sf	screen_cmd_flag(a5)
	move.l	bsave_length(a5),d3
	move.l	d3,-(sp)
	move.l	d3,-(sp)
	pea	$ffffffff.w
	move.w	#$48,-(sp)                      ; Malloc(-1): largest free block
	bsr.w	rt_gemdos
	addq.l	#6,sp
	cmp.l	(sp),d0
	bmi.w	err_out_of_memory
	move.w	#$48,-(sp)                      ; Malloc screen buffer
	bsr.w	rt_gemdos
	addq.l	#6,sp
	move.l	(sp)+,d3
	movea.l	d0,a0
	move.l	a0,(a3)
	st	d5
.l04f54:
	cmp.w	screen_current(a5),d4
	beq.w	.l0501c
	lea	work_buffer(a5),a0
	clr.l	(a0)+
	move.w	screen_width(a5),d0
	subq.w	#1,d0
	swap	d0
	move.w	screen_height(a5),d0
	subq.w	#1,d0
	move.l	d0,(a0)+
	clr.l	(a0)+
	move.l	d0,(a0)+
	clr.l	mfdb_screen(a5)
	lea	$7ba(a5),a0
	move.w	screen_width(a5),d0
	move.w	d0,(a0)+
	move.w	screen_height(a5),(a0)+
	addi.w	#$f,d0
	lsr.w	#4,d0
	move.w	d0,(a0)+
	clr.w	(a0)+
	move.w	screen_planes(a5),(a0)+
	move.w	screen_current(a5),d0
	lea	screen_buffers(a5),a3
	lsl.w	#2,d0
	adda.w	d0,a3
	tst.l	(a3)
	beq.s	.l04fd8
.l04fa6:
	move.l	(a3),mfdb_memory(a5)
	move.l	#$6d0004,vdi_contrl(a5)               ; vro_cpyfm (109), 4 ptsin, 1 intin (mode 3 = replace)
	move.w	#$1,$3d6(a5)
	move.w	#$3,vdi_intin(a5)
	lea	mfdb_screen(a5),a0
	move.l	a0,$3de(a5)
	lea	mfdb_memory(a5),a0
	move.l	a0,$3e2(a5)
	bsr.w	vdi_call
	cmpi.b	#$1,d5
	beq.s	.l0501c
.l04fd8:
	lea	screen_buffers(a5),a3
	move.w	d4,screen_current(a5)
	lsl.w	#2,d4
	adda.w	d4,a3
	tst.l	(a3)
	beq.s	.l0501c
	tst.b	d5
	beq.s	.l04ff0
	moveq	#1,d5
	bra.s	.l04fa6
.l04ff0:
	move.l	(a3),mfdb_memory(a5)
	move.l	#$6d0004,vdi_contrl(a5)
	move.w	#$1,$3d6(a5)
	move.w	#$3,vdi_intin(a5)
	lea	mfdb_memory(a5),a0
	move.l	a0,$3de(a5)
	lea	mfdb_screen(a5),a0
	move.l	a0,$3e2(a5)
	bsr.w	vdi_call
.l0501c:
	tst.b	cursor_on(a5)
	beq.s	.l05028
	moveq	#101,d0                         ; ESC e: cursor on
	bsr.w	print_esc
.l05028:
	move.b	clip_on(a5),d0
	tst.b	d0
	beq.s	.l0503c
	movem.w	(sp)+,d2-d5
	move.l	d0,-(sp)
	bsr.w	rt_clip_set
	move.l	(sp)+,d0
.l0503c:
	move.b	d0,clip_on(a5)
	move.w	(sp)+,vdi_handle(a5)
	movem.l	(sp)+,d1-d7/a0-a5
	rts

;------------------------------------------------------------------------------
; Moves the string heap ($8a(a5)..$60(a5)) by d4 bytes (d4 may be negative): moves the data from
; a4 up to $60(a5) and corrects back pointers and the owners of blocks at or above a4.
; Used by DIM to make room. Collects garbage / Out of memory (7) when needed.
; Piece $1e7 of the library (needs mod_173, mod_174)
;------------------------------------------------------------------------------
heap_shift:
	tst.l	d4
	bne.s	.l05050
	rts
.l05050:
	movem.l	d0-d3/a0-a2,-(sp)
	movea.l	temp_string_ptr(a5),a0
	suba.l	d4,a0
	cmpa.l	string_heap_top(a5),a0
	bcc.s	.l0506c
	bsr.w	str_garbage_collect
	cmpa.l	string_heap_top(a5),a0
	bcs.w	err_out_of_memory
.l0506c:
	movea.l	string_heap_ptr_2(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l05098
.l0507a:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bclr	#$1f,d3
	movea.l	d3,a2
	cmpa.l	(a2),a0
	bne.s	.l05096
	add.l	d4,(a2)
	cmpa.l	d1,a2
	bcc.s	.l05096
	cmpa.l	a4,a2
	bcs.s	.l05096
	add.l	d4,-$4(a0)
.l05096:
	adda.l	d0,a0
.l05098:
	cmpa.l	d1,a0
	bcs.s	.l0507a
	add.l	d4,string_heap_top(a5)
	add.l	d4,string_heap_ptr_2(a5)
	tst.l	d4
	bmi.s	.l050de
	movea.l	d1,a0
	movea.l	d1,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l050b8
	move.w	-(a0),-(a1)
.l050b8:
	lsr.l	#1,d0
	bcc.s	.l050be
	move.l	-(a0),-(a1)
.l050be:
	lsr.l	#1,d0
	bcs.s	.l050ca
	bra.s	.l050ce
.l050c4:
	swap	d0
.l050c6:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l050ca:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l050ce:
	dbra	d0,.l050c6
	swap	d0
	dbra	d0,.l050c4
	movem.l	(sp)+,d0-d3/a0-a2
	rts
.l050de:
	movea.l	a4,a0
	movea.l	a4,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l050ee
	move.w	(a0)+,(a1)+
.l050ee:
	lsr.l	#1,d0
	bcc.s	.l050f4
	move.l	(a0)+,(a1)+
.l050f4:
	lsr.l	#1,d0
	bcs.s	.l05100
	bra.s	.l05104
.l050fa:
	swap	d0
.l050fc:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l05100:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l05104:
	dbra	d0,.l050fc
	swap	d0
	dbra	d0,.l050fa
	movem.l	(sp)+,d0-d3/a0-a2
	rts

;------------------------------------------------------------------------------
; Raises TOS error #nn (error 57) for the negative GEMDOS/BIOS code in d0.
; Piece $182 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_tos:
	neg.l	d0
	asl.w	#8,d0
	move.b	#$39,d0                         ; high byte = TOS code, low = error 57
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 3: RETURN without GOSUB.
;------------------------------------------------------------------------------
err_return_without_gosub:
	moveq	#3,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 6: Overflow.
; Piece $159 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_overflow:
	moveq	#6,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 44: Out of memory or odd MALLOCation.
; Piece $1e6 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_malloc:
	moveq	#44,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 7: Out of memory (resets sp from $7c(a5) first).
; Piece $174 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_out_of_memory:
	movea.l	stack_top(a5),sp
	moveq	#7,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 56: File not open.
; Piece $14c of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_file_not_open:
	moveq	#56,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 54: Bad file mode.
; Piece $14d of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_bad_file_mode:
	moveq	#54,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 61: Disk full.
; Piece $1f3 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_disk_full:
	moveq	#61,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 5: Illegal function call.
; Piece $187 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_illegal_function_call:
	moveq	#5,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 11: Division by zero.
; Piece $1f0 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_division_by_zero:
	moveq	#11,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 15: String too long.
; Piece $161 of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_string_too_long:
	moveq	#15,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 55: File already open.
; Piece $1ec of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_file_already_open:
	moveq	#55,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 2: Syntax error.
; Piece $17d of the library (needs mod_1fc)
;------------------------------------------------------------------------------
err_syntax:
	moveq	#2,d0

;------------------------------------------------------------------------------
; Raises the error d0 (bra rt_error_n).
; Piece $1fc of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
raise_error:
	bra.w	rt_error

;------------------------------------------------------------------------------
; Exception handlers installed by the start-up (table exception_handler_offsets): FPU exceptions
; ($c0-$d8) raise errors 76-82, then the CPU exceptions: bus error 34, address error 35, illegal 36,
; zero divide 37 (XBRA 'OMBA'), CHK 38, TRAPV 39, privilege violation 40, trace 41, Line-A/Line-F
; (passed to the old handlers), vectors $30-$3c errors 72-75.
;------------------------------------------------------------------------------
exception_handlers:
	moveq	#76,d0
	bra.s	raise_error
	moveq	#77,d0
	bra.s	raise_error
	moveq	#78,d0
	bra.s	raise_error
	moveq	#79,d0
	bra.s	raise_error
	moveq	#80,d0
	bra.s	raise_error
	moveq	#81,d0
	bra.s	raise_error
	moveq	#82,d0
	bra.s	raise_error
	moveq	#34,d0
	bra.s	raise_error
	moveq	#35,d0
	bra.s	raise_error
	moveq	#36,d0
	bra.s	raise_error
	dc.b	'XBRAOMBA'

; XBRA old-vector field of the zero-divide handler: the previous $14 vector.
xbra_old_divzero_vector:
	dc.w	$0000,$0000

; Zero-divide exception handler (XBRA 'OMBA'): raises error 37 (Division by zero, CPU).
divzero_handler:
	dc.w	$7025
	bra.s	raise_error
	moveq	#38,d0
	bra.s	raise_error
	moveq	#39,d0
	bra.s	raise_error
	moveq	#41,d0
	bra.s	raise_error
	move.l	saved_vec_linea(pc),-(sp)
	rts
	move.l	saved_vec_linef(pc),-(sp)
	rts
	moveq	#72,d0
	bra.s	raise_error
	moveq	#73,d0
	bra.s	raise_error
	moveq	#74,d0
	bra.s	raise_error
	moveq	#75,d0
	bra.s	raise_error
	movem.l	d0/a0/sp,-(sp)
	move.w	sr,-(sp)
	move.l	d0,-(sp)
	movea.l	$a(sp),a0
	moveq	#-64,d0
	and.w	(a0),d0
	cmpi.w	#$40c0,d0                       ; move from sr: let the old handler emulate it
	beq.s	.l051ce
	moveq	#40,d0
	bra.s	raise_error
.l051ce:
	move.l	saved_vec_privilege(pc),$a(sp)
	move.w	(sp)+,sr
	movem.l	(sp)+,d0/a0
	rts

; Self-relative word offsets of the exception handlers: 14 for vectors $08-$3c,
; then 7 for the FPU vectors $c0-$d8.
exception_handler_offsets:
	dc.w	$ff94,$ff96,$ff98,$ffa6,$ffa8,$ffaa,$ffcc,$ffaa
	dc.w	$ffac,$ffb0,$ffb4,$ffb6,$ffb8,$ffba,$ff5c,$ff5e
	dc.w	$ff60,$ff62,$ff64,$ff66,$ff68

; The exception vectors $08-$3c (14 longs) and $c0-$d8 (7 longs) saved by the start-up
; and restored at the end.
saved_exception_vectors:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000

; Saved privilege-violation vector ($20): a move from sr ($40c0, privileged on 68010+) is passed to it.
saved_vec_privilege:
	dc.w	$0000,$0000,$0000,$0000

; Saved Line-A vector ($28): Line-A exceptions are passed on to it.
saved_vec_linea:
	dc.w	$0000,$0000

; Saved Line-F vector ($2c), followed by the rest of the saved vectors.
saved_vec_linef:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000

; Empty 10-byte block whose address the start-up stores at $24(a5).
null_block:
	dc.w	$0000,$0000,$0000,$0000,$0000

; Byte flag polled by the keyboard-input loop: when set it is cleared and the input ends with -3.
input_abort_flag:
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

; = $3e(a5): the mouse packet handler (installed in Kbdvbase mousevec) stores the last
; relative mouse movement dx,dy bytes here.
mouse_delta:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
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

;------------------------------------------------------------------------------
; Single: d0/d1 = d2/d3 - d0/d1 (negates d0/d1 and falls into fp_add_single).
; Piece $167 of the library (needs mod_15f)
;------------------------------------------------------------------------------
fp_rsub_single:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Single add: d0/d1 = d0/d1 + d2/d3 (32-bit mantissa, exponent word = 2*exp + sign bit).
; Overflow -> error 6.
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
	ble.s	.l06b2c
	cmpi.w	#$21,d3
	bcc.s	.l06b26
	lsr.l	d3,d0
	move.w	d7,d1
	eor.b	d5,d4
	beq.s	.l06b68
	subx.l	d0,d2
	move.l	d2,d0
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l06b24
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l06b5a
	swap	d0
	moveq	#-17,d4
.l06b18:
	add.l	d0,d0
	dbmi	d4,.l06b18
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l06b24:
	rts
.l06b26:
	move.l	d2,d0
	move.w	d7,d1
	rts
.l06b2c:
	neg.w	d3
	cmpi.w	#$21,d3
	bcc.s	.l06b76
	lsr.l	d3,d2
	move.w	d6,d1
	eor.b	d4,d5
	beq.s	.l06b68
	subx.l	d2,d0
	bcc.s	.l06b46
	neg.l	d0
	eori.w	#$1,d1
.l06b46:
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l06b66
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l06b5a
	swap	d0
	moveq	#-17,d4
.l06b5a:
	add.l	d0,d0
	dbmi	d4,.l06b5a
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l06b66:
	rts
.l06b68:
	addx.l	d2,d0
	bcc.s	.l06b66
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l06b76:
	move.w	d6,d1
	rts

;------------------------------------------------------------------------------
; Returns single 0 (d0 = 0, d1 = $8000).
; Piece $1d5 of the library (needs mod_1d4)
;------------------------------------------------------------------------------
fp_zero_single:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Sets d1 = $8000 (the exponent of zero) and returns.
; Piece $1d4 of the library
;------------------------------------------------------------------------------
fp_set_zero_exp:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Single multiply exponent out of range: overflow (error 6) if d1 negative, else returns 0.
; Piece $1d6 of the library (needs mod_159, mod_1d5)
;------------------------------------------------------------------------------
fp_mul_exp_out_of_range:
	tst.w	d1
	bmi.w	err_overflow
	moveq	#0,d4
	bra.s	fp_zero_single

;------------------------------------------------------------------------------
; Single multiply: d0/d1 = d0/d1 * d2/d3. Overflow -> error 6, underflow -> 0.
; Piece $16d of the library (needs mod_1d6, mod_1d5, mod_159)
;------------------------------------------------------------------------------
fp_mul_single:
	moveq	#0,d7
	bclr	d7,d1
	beq.s	.l06b94
	bchg	d7,d3
.l06b94:
	add.w	d3,d1
	bvs.s	fp_mul_exp_out_of_range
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
	bmi.s	.l06bce
	add.w	d5,d5
	addx.l	d0,d0
	beq.s	.l06be2
	subq.w	#2,d1
	bvs.s	fp_zero_single
.l06bce:
	add.w	d5,d5
	addx.l	d7,d0
	bcs.s	.l06bd6
	rts
.l06bd6:
	bset	#$1f,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l06be2:
	moveq	#0,d0
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Division exponent out of range: divisor 0 -> Division by zero (11), overflow -> 6, else 0.
; Piece $1d7 of the library (needs mod_1f0, mod_159, mod_1ca)
;------------------------------------------------------------------------------
fp_div_exp_out_of_range:
	tst.l	d0
	beq.w	err_division_by_zero
	tst.w	d1
	bmi.w	err_overflow
	bra.w	fp_zero_double

;------------------------------------------------------------------------------
; Single divide when the mantissas are equal: result mantissa $80000000; error 11 if divisor 0.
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
; Single divide: d0/d1 = d2/d3 / d0/d1. Division by zero (11), Overflow (6).
;------------------------------------------------------------------------------
fp_div_single:
	bclr	#$0,d1
	beq.s	.l06c18
	eori.w	#$1,d3
.l06c18:
	sub.w	d1,d3
	bvs.s	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.w	d0
	beq.w	.l06cdc
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l06c30
	moveq	#-1,d3
	sub.l	d0,d2
	beq.s	fp_div_equal_mantissas
.l06c30:
	swap	d0
	divu.w	d0,d2
	bvc.s	.l06c5e
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	moveq	#-1,d4
.l06c42:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l06c42
	sub.l	d5,d2
	swap	d2
	tst.w	d2
	beq.s	.l06c62
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	clr.w	d2
	sub.l	d5,d2
	bra.s	.l06c72
.l06c5e:
	move.w	d2,d4
	clr.w	d2
.l06c62:
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l06c72
.l06c6c:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l06c6c
.l06c72:
	swap	d4
	swap	d0
	divu.w	d0,d2
	bvc.s	.l06c96
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	move.w	#$ffff,d4
.l06c88:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l06c88
	sub.l	d5,d2
	swap	d2
	bra.s	.l06c9a
.l06c96:
	move.w	d2,d4
	clr.w	d2
.l06c9a:
	move.w	d4,d5
	swap	d0
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l06caa
.l06ca4:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l06ca4
.l06caa:
	dbra	d3,.l06cc4
	lsr.l	#1,d0
	cmp.l	d0,d2
	bcs.s	.l06cc0
.l06cb4:
	addq.l	#1,d4
	bcc.s	.l06cc0
	roxr.l	#1,d4
.l06cba:
	addq.w	#2,d1
	bvs.w	err_overflow
.l06cc0:
	move.l	d4,d0
	rts
.l06cc4:
	move.w	#$ff,ccr
	roxr.l	#1,d4
	bcc.s	.l06cba
	addq.l	#1,d4
	bcc.s	.l06cba
	roxr.l	#1,d4
	addq.w	#4,d1
	bvs.w	err_overflow
	move.l	d4,d0
	rts
.l06cdc:
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l06cea
	moveq	#-1,d3
	sub.l	d0,d2
	beq.w	fp_div_equal_mantissas
.l06cea:
	swap	d0
	divu.w	d0,d2
	move.w	d2,d4
	swap	d4
	clr.w	d2
	divu.w	d0,d2
	move.w	d2,d4
	dbra	d3,.l06cc4
	swap	d2
	lsr.w	#1,d0
	cmp.w	d0,d2
	bcc.s	.l06cb4
	move.l	d4,d0
	rts

;------------------------------------------------------------------------------
; Opens the virtual VDI workstation (v_opnvwk, opcode 100) and reads the screen size ($92/$94),
; text cells (vq_chcells: $96/$98), planes (vq_extnd: $9a) and computes the screen size in bytes ($9c).
; Piece $1e5 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_open_workstation:
	move.l	#$640000,vdi_contrl(a5)               ; v_opnvwk
	move.w	#$b,$3d6(a5)
	moveq	#10,d0
	lea	vdi_intin(a5),a0
.l06d1c:
	move.w	#$1,(a0)+
	dbra	d0,.l06d1c
	addq.w	#1,-(a0)
	bsr.w	vdi_call_ndc
	move.l	vdi_intout(a5),d0
	addi.l	#$10001,d0
	move.l	d0,screen_width(a5)
	move.l	#$50000,vdi_contrl(a5)                ; vq_chcells (escape 1)
	move.w	#$0,$3d6(a5)
	move.w	#$1,$3da(a5)
	bsr.w	vdi_call_ndc
	move.w	$3e8(a5),$96(a5)
	move.w	vdi_intout(a5),$98(a5)
	move.l	#$660000,vdi_contrl(a5)               ; vq_extnd
	move.w	#$6,$3d4(a5)
	move.w	#$1,$3d6(a5)
	move.w	#$2d,$3d8(a5)
	move.w	#$1,vdi_intin(a5)
	bsr.w	vdi_call_ndc
	move.w	$3ee(a5),d0
	move.w	d0,screen_planes(a5)                      ; planes
	moveq	#0,d0
	move.w	screen_width(a5),d0
	addi.l	#$f,d0
	lsr.l	#4,d0
	mulu.w	screen_planes(a5),d0
	move.w	screen_height(a5),d2
	moveq	#0,d1
	bra.s	.l06da4
.l06da2:
	add.l	d0,d1
.l06da4:
	dbra	d2,.l06da2
	lsl.l	#1,d1
	move.l	d1,bsave_length(a5)                      ; screen size in bytes
	rts

;------------------------------------------------------------------------------
; Closes the virtual VDI workstation (v_clsvwk, opcode 101).
; Piece $1f8 of the library (needs mod_1f9)
;------------------------------------------------------------------------------
vdi_close_workstation:
	move.l	#$650000,vdi_contrl(a5)               ; v_clsvwk
	clr.w	$3d6(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; NDC: scales the point at (a0) (a size, not a position) by the window width/height ($318/$31a(a5)).
; Piece $1f9 of the library (needs mod_150, mod_151, mod_1eb)
;------------------------------------------------------------------------------
ndc_scale_size:
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$318(a5),d1
	swap	d1
	move.w	d1,(a0)+
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$31a(a5),d1
	swap	d1
	move.w	d1,(a0)
	rts

;------------------------------------------------------------------------------
; VDI call for CIRCLE/PCIRCLE: in NDC mode transforms ptsin[0] and scales ptsin[3] ($424(a5)).
;------------------------------------------------------------------------------
vdi_call_ndc_size3:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_1
	lea	$424(a5),a0
	bra.s	vdi_call_ndc_scaled

;------------------------------------------------------------------------------
; VDI call (PCIRCLE): in NDC mode transforms ptsin[0] and scales ptsin[2] ($420(a5)).
;------------------------------------------------------------------------------
vdi_call_ndc_size2:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_1
	lea	$420(a5),a0
	bra.s	vdi_call_ndc_scaled

;------------------------------------------------------------------------------
; VDI call (ELLIPSE/PELLIPSE): in NDC mode transforms ptsin[0] and scales ptsin[1] ($41c(a5)).
;------------------------------------------------------------------------------
vdi_call_ndc_size1:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_1
	lea	$41c(a5),a0

;------------------------------------------------------------------------------
; Scales the point at (a0) (ndc_scale_size) and calls the VDI.
;------------------------------------------------------------------------------
vdi_call_ndc_scaled:
	bsr.s	ndc_scale_size
	bra.s	vdi_call

;------------------------------------------------------------------------------
; VDI call with ptsin[0] scaled as a size in NDC mode (line width).
;------------------------------------------------------------------------------
vdi_call_ndc_width:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	lea	work_buffer(a5),a0
	bra.s	vdi_call_ndc_scaled

;------------------------------------------------------------------------------
; NDC: transforms ptsin[0] to device coordinates.
;------------------------------------------------------------------------------
ndc_transform_1:
	moveq	#1,d0

;------------------------------------------------------------------------------
; NDC: transforms d0 points of ptsin ($418(a5)) to device coordinates.
;------------------------------------------------------------------------------
ndc_transform_n:
	lea	work_buffer(a5),a0

;------------------------------------------------------------------------------
; NDC: transforms d0 points at (a0): x' = x*w/32768 + x0, y' = (32767-y)*h/32768 + y0
; (window $314..$31a(a5)).
;------------------------------------------------------------------------------
ndc_transform:
	move.w	d7,-(sp)
	move.w	d6,-(sp)
	movem.w	ndc_window(a5),d4-d7
	bra.s	.l06e3e
.l06e24:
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
.l06e3e:
	dbra	d0,.l06e24
	move.w	(sp)+,d6
	move.w	(sp)+,d7
	rts

;------------------------------------------------------------------------------
; VDI call; in NDC mode transforms the contrl[1] ($3d2(a5)) points of ptsin first.
;------------------------------------------------------------------------------
vdi_call_ndc:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	move.w	$3d2(a5),d0
	bsr.s	ndc_transform_n

;------------------------------------------------------------------------------
; VDI call with ptsin = $418(a5).
;------------------------------------------------------------------------------
vdi_call:
	lea	work_buffer(a5),a2

;------------------------------------------------------------------------------
; VDI call with ptsin at a2: fills the parameter block at $3ae(a5) (contrl $3d0, intin $652,
; ptsin a2, intout $3e6, ptsout $468) and traps with d0 = 115.
;------------------------------------------------------------------------------
vdi_call_ptsin:
	lea	aes_pb(a5),a0
	move.l	a0,d1
	lea	vdi_contrl(a5),a1
	move.l	a1,(a0)+
	lea	vdi_intin(a5),a1
	move.l	a1,(a0)+
	move.l	a2,(a0)+
	lea	vdi_intout(a5),a2
	move.l	a2,(a0)+
	lea	aes_addrout(a5),a1
	move.l	a1,(a0)
	moveq	#115,d0                         ; VDI magic 115
	bra.w	trap2_disable_events

;------------------------------------------------------------------------------
; x + 1 for singles below 1 (full add of 1.0).
; Piece $15e of the library (needs mod_15f)
;------------------------------------------------------------------------------
fp_inc_single_slow:
	move.l	#$80000000,d2
	move.w	#$2,d3
	bra.w	fp_add_single

;------------------------------------------------------------------------------
; Single d0/d1 + 1 (fast path adding the 1 bit into the mantissa).
;------------------------------------------------------------------------------
fp_inc_single:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l06eb0
	subq.w	#2,d6
	blt.s	fp_inc_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_inc_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l06ea6
	rts
.l06ea6:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l06eb0:
	subq.w	#2,d6
	blt.s	fp_inc_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_inc_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l06ec4
	rts
.l06ec4:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 1 for singles below 1 (full subtract of 1.0).
; Piece $15d of the library (needs mod_167)
;------------------------------------------------------------------------------
fp_dec_single_slow:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$80000000,d0
	move.w	#$2,d1
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single d0/d1 - 1.
;------------------------------------------------------------------------------
fp_dec_single:
	move.w	d1,d6
	asr.w	#1,d6
	bcc.s	.l06f00
	subq.w	#2,d6
	blt.s	fp_dec_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_dec_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l06ef6
	rts
.l06ef6:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l06f00:
	subq.w	#2,d6
	blt.s	fp_dec_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_dec_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l06f14
	rts
.l06f14:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x + 1 for doubles below 1 (full add of 1.0).
; Piece $15b of the library (needs mod_160)
;------------------------------------------------------------------------------
fp_inc_double_slow:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Double d0/d4/d1 + 1.
;------------------------------------------------------------------------------
fp_inc_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l06f62
	subq.w	#2,d6
	blt.s	fp_inc_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_inc_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l06f4a
	add.l	d6,d4
	bcs.s	.l06f48
	rts
.l06f48:
	moveq	#1,d6
.l06f4a:
	add.l	d6,d0
	bcs.s	.l06f50
	rts
.l06f50:
	addq.l	#1,d4
	bcc.s	.l06f56
	addq.l	#1,d0
.l06f56:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l06f62:
	subq.w	#2,d6
	blt.s	fp_inc_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_inc_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l06f7e
	sub.l	d6,d4
	bcs.s	.l06f7c
	rts
.l06f7c:
	moveq	#1,d6
.l06f7e:
	sub.l	d6,d0
	bpl.s	.l06f84
	rts
.l06f84:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 1 for doubles below 1.
; Piece $15c of the library (needs mod_168)
;------------------------------------------------------------------------------
fp_dec_double_slow:
	move.l	d0,d2
	move.w	d1,d3
	move.l	d4,d5
	move.l	#$80000000,d0
	moveq	#0,d4
	moveq	#2,d1
	bra.s	fp_rsub_double

;------------------------------------------------------------------------------
; Double d0/d4/d1 - 1.
;------------------------------------------------------------------------------
fp_dec_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcc.s	.l06fd8
	subq.w	#2,d6
	blt.s	fp_dec_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_dec_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l06fc0
	add.l	d6,d4
	bcs.s	.l06fbe
	rts
.l06fbe:
	moveq	#1,d6
.l06fc0:
	add.l	d6,d0
	bcs.s	.l06fc6
	rts
.l06fc6:
	addq.l	#1,d4
	bcc.s	.l06fcc
	addq.l	#1,d0
.l06fcc:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l06fd8:
	subq.w	#2,d6
	blt.s	fp_dec_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_dec_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l06ff4
	sub.l	d6,d4
	bcs.s	.l06ff2
	rts
.l06ff2:
	moveq	#1,d6
.l06ff4:
	sub.l	d6,d0
	bpl.s	.l06ffa
	rts
.l06ffa:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; Double: d0/d4/d1 = d2/d5/d3 - d0/d4/d1.
; Piece $168 of the library (needs mod_160)
;------------------------------------------------------------------------------
fp_rsub_double:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Double add: d0/d4/d1 = d0/d4/d1 + d2/d5/d3 (64-bit mantissa d0:d4). Overflow -> error 6.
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
	bge.s	.l07024
	neg.w	d1
	exg	d0,d2
	exg	d4,d5
	exg	d6,d7
.l07024:
	move.w	d1,d3
	move.w	d6,d1
	cmpi.w	#$41,d3
	bcc.s	.l0706a
	cmpi.w	#$20,d3
	bcs.s	.l07040
	move.l	d2,d5
	moveq	#0,d2
	subi.w	#$20,d3
	lsr.l	d3,d5
	bra.s	.l07054
.l07040:
	move.l	d2,d6
	lsr.l	d3,d2
	lsr.l	d3,d5
	move.w	sr,d7
	neg.w	d3
	addi.w	#$20,d3
	asl.l	d3,d6
	or.l	d6,d5
	move.w	d7,ccr
.l07054:
	tst.w	(sp)+
	bne.s	.l0706e
	addx.l	d5,d4
	addx.l	d2,d0
	bcc.s	.l07068
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	bvs.w	err_overflow
.l07068:
	rts
.l0706a:
	addq.l	#2,sp
	rts
.l0706e:
	subx.l	d5,d4
	subx.l	d2,d0
	bcc.s	.l0707c
	neg.l	d4
	negx.l	d0
	eori.w	#$1,d1
.l0707c:
	tst.l	d0
	bmi.s	.l07068
	bne.s	.l07086
	tst.l	d4
	beq.s	fp_zero_double
.l07086:
	clr.w	d6
	tst.l	d0
	bne.s	.l07094
	move.l	d4,d0
	moveq	#0,d4
	subi.w	#$20,d6
.l07094:
	cmpi.l	#$10000,d0
	bcc.s	.l070a8
	swap	d0
	swap	d4
	move.w	d4,d0
	clr.w	d4
	subi.w	#$10,d6
.l070a8:
	tst.l	d0
	bmi.s	.l070b6
	subq.w	#1,d6
.l070ae:
	add.l	d4,d4
	addx.l	d0,d0
	dbmi	d6,.l070ae
.l070b6:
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
; Double divide: d0/d4/d1 = d2/d5/d3 / d0/d4/d1. Division by zero (11), Overflow (6).
; Piece $16a of the library (needs mod_1d7, mod_1f0, mod_159)
;------------------------------------------------------------------------------
fp_div_double:
	bclr	#$0,d1
	beq.s	.l070d2
	eori.w	#$1,d3
.l070d2:
	sub.w	d1,d3
	bvs.w	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.l	d0
	beq.w	err_division_by_zero
	clr.w	-(sp)
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l070ee
	add.l	d4,d5
	addx.l	d0,d2
	subq.w	#1,(sp)
.l070ee:
	moveq	#64,d3
	move.w	#$ff,ccr
	bra.s	.l07100
.l070f6:
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l07100
	add.l	d4,d5
	addx.l	d0,d2
.l07100:
	addx.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcs.s	.l07110
.l0710a:
	dbra	d3,.l070f6
	bra.s	.l07130
.l07110:
	subq.w	#1,d3
	bmi.s	.l07126
.l07114:
	sub.l	d4,d5
	subx.l	d0,d2
	add.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcc.s	.l0710a
	dbra	d3,.l07114
.l07126:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l07146
	bne.s	.l0713e
.l07130:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l07146
	sub.l	d4,d5
	subx.l	d0,d2
	bcs.s	.l07166
.l0713e:
	addq.l	#1,d7
	bcc.s	.l07166
	addq.l	#1,d6
	bcc.s	.l07166
.l07146:
	move.w	#$ff,ccr
	roxr.l	#1,d6
	roxr.l	#1,d7
	bcc.s	.l07160
	addq.l	#1,d7
	bcc.s	.l07160
	addq.l	#1,d6
	bcc.s	.l07160
	roxr.l	#1,d6
	addq.w	#2,d1
	bvs.w	err_overflow
.l07160:
	addq.w	#2,d1
	bvs.w	err_overflow
.l07166:
	move.l	d7,d4
	move.l	d6,d0
	rts

;------------------------------------------------------------------------------
; Double multiply exponent out of range: restores a5 (scratch) and goes to fp_mul_exp_out_of_range.
; Piece $16e of the library (needs mod_1d6, mod_1ca, mod_159)
;------------------------------------------------------------------------------
fp_mul_double_exp_out_of_range:
	suba.w	#$c,a5
	bra.w	fp_mul_exp_out_of_range

;------------------------------------------------------------------------------
; Double multiply: d0/d4/d1 = d0/d4/d1 * d2/d5/d3, using $0-$f(a5) as scratch for the
; 128-bit product. Overflow -> 6, underflow -> 0.
;------------------------------------------------------------------------------
fp_mul_double:
	moveq	#0,d7
	move.l	d7,(a5)+
	move.l	d7,(a5)+
	move.l	d7,(a5)+
	bclr	#$0,d1
	beq.s	.l07186
	eori.w	#$1,d3
.l07186:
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
	bcc.s	.l071a2
	addq.w	#1,-$4(a5)
.l071a2:
	move.l	d5,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l071b2
	addq.w	#1,-$4(a5)
.l071b2:
	move.l	d4,d6
	swap	d6
	move.l	d5,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,-(a5)
	bcc.s	.l071c4
	addq.w	#1,-$2(a5)
.l071c4:
	move.l	d0,d6
	mulu.w	d5,d6
	add.l	d6,(a5)
	bcc.s	.l071d0
	addq.w	#1,-$2(a5)
.l071d0:
	move.w	d4,d6
	mulu.w	d2,d6
	add.l	d6,(a5)
	bcc.s	.l071dc
	addq.w	#1,-$2(a5)
.l071dc:
	move.l	d5,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l071ec
	addq.w	#1,-$4(a5)
.l071ec:
	move.l	d4,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l071fc
	addq.w	#1,-$4(a5)
.l071fc:
	move.l	d0,d6
	swap	d6
	mulu.w	d5,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0720c
	addq.w	#1,-$4(a5)
.l0720c:
	move.l	d2,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0721c
	addq.w	#1,-$4(a5)
.l0721c:
	move.l	d0,d6
	mulu.w	d2,d6
	add.l	d6,-(a5)
	bcc.s	.l07228
	addq.w	#1,-$2(a5)
.l07228:
	move.l	d5,d6
	swap	d6
	move.l	d0,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l0723a
	addq.w	#1,-$2(a5)
.l0723a:
	move.l	d2,d6
	move.l	d4,d7
	swap	d7
	swap	d6
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l0724c
	addq.w	#1,-$2(a5)
.l0724c:
	move.l	d0,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0725c
	addq.w	#1,-$4(a5)
.l0725c:
	move.l	d2,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0726c
	addq.w	#1,-$4(a5)
.l0726c:
	move.l	d0,d6
	move.l	d2,d7
	swap	d6
	swap	d7
	mulu.w	d7,d6
	move.w	4(a5),d3
	move.l	(a5),d4
	move.l	-(a5),d0
	add.l	d6,d0
	bmi.s	.l07290
	beq.s	.l0729a
	add.w	d3,d3
	addx.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	bvs.w	fp_zero_double
.l07290:
	tst.w	d3
	bpl.s	.l07298
	addq.l	#1,d4
	bcs.s	.l072a4
.l07298:
	rts
.l0729a:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l072a4:
	addq.l	#1,d0
	bcc.s	.l07298
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts

;------------------------------------------------------------------------------
; Returns with ccr = 0 (greater / not equal).
; Piece $1d8 of the library
;------------------------------------------------------------------------------
cc_greater:
	move.w	#$0,ccr
	rts

;------------------------------------------------------------------------------
; Returns with Z set (equal).
;------------------------------------------------------------------------------
cc_equal:
	move.w	#$4,ccr
	rts

;------------------------------------------------------------------------------
; Compares d0/d1 with d2/d3 (signs, exponents, high mantissas): ccr as for cmp; the caller
; compares d4/d5 for doubles when equal. At $072f2: the same without the signs.
;------------------------------------------------------------------------------
fp_compare:
	move.w	d3,-(sp)
	eor.w	d1,d3
	andi.w	#$1,d3
	beq.s	.l072d6
	move.w	(sp)+,d3
	btst	#$0,d1
	beq.s	cc_greater
	move.w	#$1,ccr
	rts
.l072d6:
	move.w	(sp)+,d3
	cmp.w	d1,d3
	beq.s	.l072e4
	blt.s	cc_greater
	move.w	#$1,ccr
	rts
.l072e4:
	cmp.l	d2,d0
	beq.s	cc_equal
	rts
	cmp.w	d1,d3                           ; magnitude compare (signs ignored)
	beq.s	.l072f6
	bge.s	cc_greater
	move.w	#$1,ccr
	rts
.l072f6:
	cmp.l	d0,d2
	beq.s	cc_equal
	rts

;------------------------------------------------------------------------------
; Converts the long d0 to a single d0/d1.
; Piece $1d9 of the library (needs mod_1d4)
;------------------------------------------------------------------------------
long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.w	fp_set_zero_exp
	bpl.s	.l0730c
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l07324
.l0730c:
	cmpi.l	#$8000,d0
	bcc.s	.l0731a
	subi.w	#$20,d1
	swap	d0
.l0731a:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l0731a
	subq.w	#1,d1
.l07324:
	rts

;------------------------------------------------------------------------------
; Converts the single d0/d1 to a long d0 (truncated). Overflow (6) when out of range.
; Piece $1da of the library (needs mod_159)
;------------------------------------------------------------------------------
single_to_long:
	tst.w	d1
	bmi.s	.l07364
	lsr.w	#1,d1
	beq.s	.l07364
	bcs.s	.l07342
	cmpi.w	#$20,d1
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	rts
.l07342:
	cmpi.w	#$20,d1
	beq.s	.l07358
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	neg.l	d0
	rts
.l07358:
	cmpi.l	#$80000000,d0
	bne.w	err_overflow
	rts
.l07364:
	moveq	#0,d0
	rts

; Radix descriptors for number input: per entry radix.w and the radix as a double
; (10, 16, 2, 8), 12 bytes each.
; Piece $18c of the library (needs mod_16e, mod_1d9, mod_160, mod_159, mod_1db, mod_16a)
radix_table:
	dc.w	$000a,$a000,$0000,$0000,$0000,$0008,$0010,$8000
	dc.w	$0000,$0000,$0000,$000a,$0002,$8000,$0000,$0000
	dc.w	$0000,$0004,$0008,$8000,$0000,$0000,$0000,$0008

; Doubles 10^1, 10^2, 10^4, ... 10^4096 (binary powers) used by pow10_double.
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

; Last entry of pow10_table (10^4096).
pow10_table_last:
	dc.w	$c460,$5202,$8a20,$9779,$6a4e

;------------------------------------------------------------------------------
; Text to double (VAL, INPUT): a3 = text, a4 = its end. Skips blanks, sign, prefixes $ % &H &D &B &O,
; digits, '.', exponent E/D. Out: d0/d4/d1; $be(a5) = digits read; a3 after the number. Overflow (6).
;------------------------------------------------------------------------------
str_to_double:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	moveq	#0,d2
	move.w	d2,val_digits(a5)                      ; digit counter
.l07428:
	bsr.w	str_next_char
	cmpi.b	#$9,d2
	beq.s	.l07428
	cmpi.b	#$20,d2
	beq.s	.l07428
	lea	radix_table(pc),a2              ; radix 10 by default
	clr.w	-(sp)
	cmpi.b	#$2b,d2
	beq.s	.l0744e
	cmpi.b	#$2d,d2
	bne.s	.l07452
	move.w	#$ffff,(sp)
.l0744e:
	bsr.w	str_next_char
.l07452:
	cmpi.b	#$24,d2
	beq.s	.l074a6
	cmpi.b	#$25,d2
	beq.s	.l074a2
	cmpi.b	#$26,d2
	bne.s	.l074ae
	bsr.w	str_next_char
	cmpi.b	#$48,d2
	beq.s	.l074a6
	cmpi.b	#$44,d2
	beq.s	.l074aa
	cmpi.b	#$42,d2
	beq.s	.l074a2
	cmpi.b	#$4f,d2
	beq.s	.l0749e
	cmpi.b	#$68,d2
	beq.s	.l074a6
	cmpi.b	#$64,d2
	beq.s	.l074aa
	cmpi.b	#$62,d2
	beq.s	.l074a2
	cmpi.b	#$6f,d2
	beq.s	.l0749e
	adda.w	#$24,a2
	bra.s	.l074ae
.l0749e:
	adda.w	#$c,a2
.l074a2:
	adda.w	#$c,a2
.l074a6:
	adda.w	#$c,a2
.l074aa:
	bsr.w	str_next_char
.l074ae:
	cmpi.b	#$2d,d2
	bne.s	.l074c2
	not.w	(sp)
	bne.s	.l074be
	movea.l	a3,a4
	clr.b	d2
	bra.s	.l074c2
.l074be:
	bsr.w	str_next_char
.l074c2:
	clr.w	-(sp)
.l074c4:
	cmpi.b	#$2e,d2
	bne.s	.l074d2
	move.w	#$ffff,(sp)
	bsr.w	str_next_char
.l074d2:
	cmpi.b	#$30,d2
	bcs.s	.l0752e
	addq.w	#1,val_digits(a5)
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l074f8
	subq.b	#7,d2
	cmpi.b	#$a,d2
	bcs.s	.l0752a
	cmpi.b	#$2a,d2
	bcs.s	.l074f8
	subi.b	#$20,d2
.l074f8:
	cmp.w	(a2),d2
	bcc.s	.l0752a
	move.l	d2,-(sp)
	move.l	2(a2),d2
	move.l	6(a2),d5
	move.w	$a(a2),d3
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	move.l	(sp)+,d0
	bsr.w	long_to_single
	bsr.w	fp_add_double
	bsr.w	str_next_char
	tst.w	(sp)
	beq.s	.l074c4
	subq.w	#1,(sp)
	bra.s	.l074d2
.l0752a:
	move.b	-$1(a3),d2
.l0752e:
	moveq	#0,d5
	tst.w	(sp)
	beq.s	.l07536
	addq.w	#1,(sp)
.l07536:
	cmpi.b	#$65,d2
	beq.s	.l0754e
	cmpi.b	#$45,d2
	beq.s	.l0754e
	cmpi.b	#$64,d2
	beq.s	.l0754e
	cmpi.b	#$44,d2
	bne.s	.l075a8
.l0754e:
	bsr.w	str_next_char
	moveq	#0,d7
	cmpi.b	#$2b,d2
	beq.s	.l07562
	cmpi.b	#$2d,d2
	bne.s	.l07566
	moveq	#-1,d7
.l07562:
	bsr.w	str_next_char
.l07566:
	move.w	(a2),d3
.l07568:
	cmpi.b	#$30,d2
	bcs.s	.l075a2
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l0758c
	subi.b	#$7,d2
	cmpi.b	#$a,d2
	bcs.s	.l075a2
	cmpi.b	#$2a,d2
	bcs.s	.l0758c
	subi.b	#$20,d2
.l0758c:
	cmp.b	d3,d2
	bcc.s	.l075a2
	cmpi.l	#$ffff,d5
	bcc.s	.l0759c
	mulu.w	d3,d5
	add.l	d2,d5
.l0759c:
	bsr.w	str_next_char
	bra.s	.l07568
.l075a2:
	tst.w	d7
	bpl.s	.l075a8
	neg.l	d5
.l075a8:
	moveq	#0,d2
	move.w	(sp),d2
	ext.l	d2
	add.l	d5,d2
	beq.s	.l07602
	smi	d7
	bpl.s	.l075b8
	neg.l	d2
.l075b8:
	cmpi.l	#$3fff,d2
	bcs.s	.l075c8
.l075c0:
	tst.b	d7
	bne.s	.l07612
	bra.w	err_overflow
.l075c8:
	move.w	(a2),d3
	cmpi.w	#$a,d3
	beq.s	.l0761e
	cmpi.w	#$2,d3
	bne.s	.l075d8
	clr.w	d3
.l075d8:
	cmpi.w	#$8,d3
	bne.s	.l075e0
	moveq	#2,d3
.l075e0:
	cmpi.w	#$10,d3
	bne.s	.l075e8
	moveq	#3,d3
.l075e8:
	add.w	d2,d2
	tst.b	d7
	bmi.s	.l075fa
.l075ee:
	add.w	d2,d1
	bvs.w	err_overflow
	dbra	d3,.l075ee
	bra.s	.l07602
.l075fa:
	sub.w	d2,d1
	bvs.s	.l07612
	dbra	d3,.l075fa
.l07602:
	tst.w	2(sp)
	beq.s	.l0760e
	tst.l	d0
	beq.s	.l0760e
	addq.w	#1,d1
.l0760e:
	addq.l	#4,sp
	rts
.l07612:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	addq.l	#4,sp
	rts
.l0761e:
	move.w	d2,d3
	cmpi.w	#$1388,d3
	bcc.s	.l075c0
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,-(sp)
	bsr.s	pow10_double
	move.w	(sp)+,d3
	tst.b	d7
	bne.s	.l0763a
	bsr.w	fp_mul_double
	bra.s	.l07602
.l0763a:
	bsr.w	fp_div_double
	bra.s	.l07602

;------------------------------------------------------------------------------
; Returns 10^d3 as a double in d0/d4/d1 (d3 < 8192), multiplying entries of pow10_table.
;------------------------------------------------------------------------------
pow10_double:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$2,d1
	movem.l	d2-d3/d5-d7/a2,-(sp)
	moveq	#12,d6
	lea	pow10_table_last(pc),a2
.l07656:
	move.w	d6,-(sp)
	btst	d6,d3
	beq.s	.l07676
	movem.w	d3/d6,-(sp)
	move.l	(a2),d2
	move.l	4(a2),d5
	move.w	8(a2),d3
	move.l	a2,-(sp)
	bsr.w	fp_mul_double
	movea.l	(sp)+,a2
	movem.w	(sp)+,d3/d6
.l07676:
	subq.l	#8,a2
	subq.l	#2,a2
	move.w	(sp)+,d6
	dbra	d6,.l07656
	movem.l	(sp)+,d2-d3/d5-d7/a2
	rts

;------------------------------------------------------------------------------
; Number input: next character (a3)+ in d2, 0 once a3 has passed the end a4.
;------------------------------------------------------------------------------
str_next_char:
	moveq	#0,d2
	move.b	(a3)+,d2
	cmpa.l	a3,a4
	bcs.s	.l07690
	rts
.l07690:
	clr.b	d2
	rts

;------------------------------------------------------------------------------
; Number to text (STR$, PRINT): writes the sign (' ' or '-') and the digits of d0/d4/d1 at (a3)+;
; d6 <> 0 for single precision (7 digits) else double (up to 16). Exponent form E/D chosen from the size
; and the PRINT USING flags $520/$521(a5).
; Piece $16b of the library (needs mod_1d9, mod_16d, mod_1da, mod_1db, mod_16a, mod_16e, mod_1d8, mod_160, mod_15f)
;------------------------------------------------------------------------------
double_to_str:
	moveq	#45,d2
	bclr	#$0,d1
	bne.s	.l0769e
	moveq	#32,d2
.l0769e:
	move.b	d2,(a3)+
	tst.l	d0
	beq.w	str_put_zero
	movem.l	d0-d1/d4,-(sp)
	move.w	d1,d0
	asr.w	#1,d0
	ext.l	d0
	subi.l	#$15,d0
	tst.w	d6
	bne.s	.l076c0
	subi.l	#$20,d0
.l076c0:
	move.w	d6,-(sp)
	bsr.w	long_to_single
	move.l	#$9a209a7e,d2                   ; log10(2) to estimate the decimal exponent
	move.w	#$fffe,d3
	bsr.w	fp_mul_single
	bsr.w	single_to_long
	move.w	(sp)+,d6
	movem.l	(sp)+,d2-d3/d5
	movem.w	d0/d6,-(sp)
	move.w	d3,d7
	move.w	d0,d3
	bpl.s	.l076f2
	neg.w	d3
	cmpi.w	#$1344,d3
	bcc.w	str_put_zero_pop
.l076f2:
	bsr.w	pow10_double
	move.w	d7,d3
	tst.w	(sp)
	bmi.s	.l07702
	bsr.w	fp_div_double
	bra.s	.l07706
.l07702:
	bsr.w	fp_mul_double
.l07706:
	tst.w	2(sp)
	beq.s	.l07732
.l0770c:
	move.l	#$98967fe6,d2                   ; 10^7 (single)
	move.w	#$30,d3
	bsr.w	fp_compare
	beq.s	.l07720
	bcc.w	single_digits_to_str
.l07720:
	move.l	#$a0000000,d2
	move.w	#$8,d3
	bsr.w	fp_mul_single
	subq.w	#1,(sp)
	bra.s	.l0770c
.l07732:
	move.l	#$8e1bc9bf,d2
	move.l	#$3ffff9d,d5
	move.w	#$6c,d3
	bsr.w	fp_compare
	bne.s	.l0774a
	cmp.l	d5,d4
.l0774a:
	beq.s	.l0774e
	bcc.s	.l07762
.l0774e:
	move.l	#$a0000000,d2
	moveq	#0,d5
	move.w	#$8,d3
	bsr.w	fp_mul_double
	subq.w	#1,(sp)
	bra.s	.l07732
.l07762:
	move.l	#$80000000,d2
	moveq	#0,d5
	clr.w	d3
	bsr.w	fp_add_double
	lsr.w	#1,d1
	neg.w	d1
	addi.w	#$3f,d1
.l07778:
	lsr.l	#1,d0
	roxr.l	#1,d4
	dbra	d1,.l07778
	addi.w	#$10,(sp)
	bmi.s	.l077a6
	tst.b	using_format_pos(a5)
	bne.s	.l077bc
	tst.b	using_fixed_format(a5)
	bne.s	.l07798
	cmpi.w	#$e,(sp)
	bcc.s	.l077bc
.l07798:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l077be
	move.w	#$28,d7
	bra.s	.l077be
.l077a6:
	tst.b	using_format_pos(a5)
	bne.s	.l077bc
	lea	dec_quad_powers(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l077f6
	tst.b	using_fixed_format(a5)
	bne.s	.l077f6
.l077bc:
	clr.w	d7
.l077be:
	lea	dec_quad_powers(pc),a2
.l077c2:
	moveq	#48,d6
	move.l	(a2),d3
.l077c6:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l077c6
	bne.s	.l077d6
	tst.l	d4
	beq.s	.l077de
.l077d6:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l077de:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l077ea
	subq.l	#8,a2
.l077ea:
	dbra	d7,.l077c2
	tst.l	d4
	bne.s	.l077f6
	tst.l	d0
	beq.s	.l07852
.l077f6:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l07822
	tst.b	using_format_pos(a5)
	bne.s	.l07822
	not.w	d6
	beq.s	.l07810
	tst.b	using_fixed_format(a5)
	beq.s	.l07822
.l07810:
	cmpi.w	#$20,d6
	bcs.s	.l0781a
	move.w	#$20,d6
.l0781a:
	move.b	#$30,(a3)+
	dbra	d6,.l0781a
.l07822:
	moveq	#48,d6
	move.l	(a2),d3
.l07826:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l07826
	bne.s	.l07836
	tst.l	d4
	beq.s	.l0783e
.l07836:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l0783e:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l0784a
	subq.l	#8,a2
.l0784a:
	tst.l	d4
	bne.s	.l07822
	tst.l	d0
	bne.s	.l07822
.l07852:
	moveq	#68,d6

;------------------------------------------------------------------------------
; Number to text: appends the exponent (letter in d6: 'E' or 'D', sign, digits) unless not needed.
;------------------------------------------------------------------------------
str_put_exponent:
	tst.b	using_format_pos(a5)
	bne.s	.l0787c
	tst.b	using_fixed_format(a5)
	bne.s	.l0786c
	cmpi.w	#$fffe,(sp)
	blt.s	.l07870
	cmpi.w	#$8,(sp)
	bge.s	.l07870
.l0786c:
	addq.w	#4,sp
	rts
.l07870:
	cmpi.b	#$44,d6
	bne.s	.l0787c
	cmpi.w	#$e,(sp)
	bcs.s	.l0786c
.l0787c:
	move.b	d6,(a3)+
	moveq	#43,d2
	move.w	(sp)+,d6
	bpl.s	.l07888
	neg.w	d6
	moveq	#45,d2
.l07888:
	move.b	d2,(a3)+
	tst.w	d6
	bne.s	.l07896
	move.b	#$30,(a3)+
	addq.l	#2,sp
	rts
.l07896:
	lea	dec_word_powers(pc),a2
.l0789a:
	move.w	(a2)+,d0
	moveq	#47,d7
	addq.w	#1,d7
	cmp.w	d0,d6
	bcs.s	.l0789a
.l078a4:
	moveq	#48,d7
.l078a6:
	addq.w	#1,d7
	sub.w	d0,d6
	bhi.s	.l078a6
	beq.s	.l078b2
	add.w	d0,d6
	subq.w	#1,d7
.l078b2:
	move.b	d7,(a3)+
	move.w	(a2)+,d0
	bne.s	.l078a4
	addq.l	#2,sp
	rts

; 1000, 100, 10, 1, 0: for writing the exponent digits.
dec_word_powers:
	dc.w	$03e8,$0064,$000a,$0001,$0000

;------------------------------------------------------------------------------
; Number to text, single precision: rounds to 7 digits and writes them using dec_long_powers.
;------------------------------------------------------------------------------
single_digits_to_str:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_add_single
	bsr.w	single_to_long
	addq.w	#7,(sp)
	bmi.s	.l078fa
	tst.b	using_format_pos(a5)
	bne.s	.l07910
	tst.b	using_fixed_format(a5)
	bne.s	.l078ec
	cmpi.w	#$8,(sp)
	bcc.s	.l07910
.l078ec:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l07912
	move.w	#$28,d7
	bra.s	.l07912
.l078fa:
	tst.b	using_format_pos(a5)
	bne.s	.l07910
	lea	dec_long_powers(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l07938
	tst.b	using_fixed_format(a5)
	bne.s	.l07938
.l07910:
	clr.w	d7
.l07912:
	lea	dec_long_powers(pc),a2
.l07916:
	moveq	#48,d6
.l07918:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l07918
	beq.s	.l07924
	add.l	(a2),d0
	subq.w	#1,d6
.l07924:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l0792e
	subq.l	#4,a2
.l0792e:
	move.b	d6,(a3)+
	dbra	d7,.l07916
	tst.l	d0
	beq.s	.l07980
.l07938:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l07962
	tst.b	using_format_pos(a5)
	bne.s	.l07962
	not.w	d6
	beq.s	.l07952
	tst.b	using_fixed_format(a5)
	beq.s	.l07962
.l07952:
	cmpi.w	#$20,d6
	bcs.s	.l0795a
	moveq	#32,d6
.l0795a:
	move.b	#$30,(a3)+
	dbra	d6,.l0795a
.l07962:
	moveq	#48,d6
.l07964:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l07964
	beq.s	.l07970
	add.l	(a2),d0
	subq.w	#1,d6
.l07970:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l0797a
	subq.l	#4,a2
.l0797a:
	move.b	d6,(a3)+
	tst.l	d0
	bne.s	.l07962
.l07980:
	move.b	#$45,d6
	bra.w	str_put_exponent

;------------------------------------------------------------------------------
; Pops the exponent word and writes the zero number.
;------------------------------------------------------------------------------
str_put_zero_pop:
	addq.l	#4,sp

;------------------------------------------------------------------------------
; Writes '0' (and 'E0'/'D0' when exponent format $520(a5) is on).
;------------------------------------------------------------------------------
str_put_zero:
	move.b	#$30,(a3)+
	tst.b	using_format_pos(a5)
	beq.s	.l079a2
	moveq	#69,d0
	tst.b	d6
	bne.s	.l0799c
	moveq	#68,d0
.l0799c:
	move.b	d0,(a3)+
	move.b	#$30,(a3)+
.l079a2:
	rts

; Longs 10^7 down to 1, 0-terminated: single-precision digit extraction.
dec_long_powers:
	dc.w	$0098,$9680,$000f,$4240,$0001,$86a0,$0000,$2710
	dc.w	$0000,$03e8,$0000,$0064,$0000,$000a,$0000,$0001

; 64-bit 10^17 down to 1: double-precision digit extraction.
dec_quad_powers:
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
; SQR single: d0/d1 = sqrt(d0/d1) (linear start, two Newton steps, sqrt(2) for odd exponents).
; Negative -> Illegal function call (5).
; Piece $194 of the library (needs mod_187, mod_1d5, mod_15f, mod_16d, mod_169, mod_159)
;------------------------------------------------------------------------------
fp_sqr_single:
	btst	#$0,d1
	bne.w	err_illegal_function_call
	tst.l	d0
	beq.w	fp_zero_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	clr.w	d1
	cmpi.l	#$925119ce,d0
	bcc.s	.l07a72
	move.l	#$be77a2cf,d2
	clr.w	d3
	bra.s	.l07a7a
.l07a72:
	move.l	#$c203c4b1,d2
	clr.w	d3
.l07a7a:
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
	bne.s	.l07ac6
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l07ac6:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l07ada
	add.w	d1,d1
	move.l	#$b504f334,d2
	moveq	#2,d3
	bra.w	fp_mul_single
.l07ada:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; SQR double: d0/d4/d1 = sqrt (Newton iteration until stable). Negative -> error 5.
; Piece $193 of the library (needs mod_187, mod_1ca, mod_16e, mod_160, mod_16a, mod_159)
;------------------------------------------------------------------------------
fp_sqr_double:
	btst	#$0,d1
	bne.w	err_illegal_function_call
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
.l07b10:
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
	bne.s	.l07b10
	cmp.l	d4,d5
	bne.s	.l07b10
	addq.l	#8,sp
	cmpi.l	#$80000000,d0
	bne.s	.l07b52
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l07b52:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l07b6c
	add.w	d1,d1
	move.l	#$b504f333,d2
	move.l	#$f9de6484,d5
	moveq	#2,d3
	bra.w	fp_mul_double
.l07b6c:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; INT single: d0/d1 rounded down to an integer (floor).
; Piece $16f of the library (needs mod_1d5, mod_159)
;------------------------------------------------------------------------------
fp_int_single:
	move.w	d1,d6
	bpl.s	.l07b86
.l07b74:
	btst	#$0,d1
	beq.w	fp_zero_single
	moveq	#3,d1
	move.l	#$80000000,d0
.l07b84:
	rts
.l07b86:
	lsr.w	#1,d6
	beq.s	.l07b74
	cmpi.w	#$20,d6
	bcc.s	.l07b84
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0
	btst	#$0,d1
	beq.s	.l07bb4
	cmp.l	d0,d6
	beq.s	.l07bb4
	not.l	d7
	addq.l	#1,d7
	add.l	d7,d0
	bcc.s	.l07bb4
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l07bb4:
	rts

;------------------------------------------------------------------------------
; EXP single: e^(d0/d1) via x/ln2 split into integer and fraction, polynomial exp_poly_single,
; exponent added. Overflow (6), underflow -> 0.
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
	bsr.w	single_to_long
	move.l	d0,d7
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	move.l	d7,-(sp)
	bsr.w	fp_rsub_single
	lea	exp_poly_single(pc),a2
	move.w	(a2)+,-(sp)
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	(a2)+,d0
	move.w	(a2)+,d1
.l07bee:
	move.l	(sp),d2
	move.w	4(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,6(sp)
	bne.s	.l07bee
	addq.l	#8,sp
	move.l	(sp)+,d3
	bmi.s	.l07c18
	cmpi.l	#$3fff,d3
	bcc.w	err_overflow
	bra.s	.l07c22
.l07c18:
	cmpi.l	#$ffffc001,d3
	bcs.w	fp_zero_single
.l07c22:
	asl.w	#1,d3
	add.w	d3,d1
	bvs.w	fp_mul_exp_out_of_range
	rts

; Coefficients of the 2^x polynomial for fp_exp_single (count, then mantissa.l/exponent.w).
exp_poly_single:
	dc.w	$0007,$b458,$3e56,$ffe2,$967e,$b31b,$ffe8,$afee
	dc.w	$e385,$ffee,$9d84,$1c2a,$fff4,$e359,$580a,$fff8
	dc.w	$f5fd,$e7c6,$fffc,$b172,$1810,$0000,$8000,$0000
	dc.w	$0002

;------------------------------------------------------------------------------
; Single: x * P(x^2) with the polynomial at a2 (count.w, then mantissa.l/exponent.w terms).
; Piece $1f1 of the library (needs mod_16d, mod_15f)
;------------------------------------------------------------------------------
fp_odd_poly_single:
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
.l07c74:
	move.l	2(sp),d2
	move.w	6(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,(sp)
	bne.s	.l07c74
	addq.l	#8,sp
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; ATN single: arctan(d0/d1): 1/x for |x| > 1, reduction by tan(pi/12), polynomial, + pi/6, pi/2 - y.
; Piece $1af of the library (needs mod_169, mod_1d8, mod_15f, mod_16d, mod_167)
;------------------------------------------------------------------------------
fp_atn_single:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	cmpi.w	#$2,d1
	blt.s	.l07cb2
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	subq.w	#1,(sp)
.l07cb2:
	clr.w	-(sp)
	move.l	#$8930a2f5,d2                   ; tan(pi/12)
	move.w	#$fffe,d3
	bsr.w	fp_compare
	bcs.s	.l07cfe
	subq.w	#1,(sp)
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	#$93cd3a2c,d2                   ; sqrt(3)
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
.l07cfe:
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
	beq.s	.l07d8a
	move.l	#$860a91c1,d2                   ; pi/6
	clr.w	d3
	bsr.w	fp_add_single
.l07d8a:
	tst.w	(sp)+
	beq.s	.l07d9a
	move.l	#$c90fdaa2,d2                   ; pi/2
	moveq	#2,d3
	bsr.w	fp_rsub_single
.l07d9a:
	move.w	(sp)+,d3
	andi.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; FACT: n! for the integer value of d0/d1; d6 <> 0 single result, else double. Negative -> error 5.
; Piece $195 of the library (needs mod_187, mod_1da, mod_15f, mod_16d, mod_160, mod_16e)
;------------------------------------------------------------------------------
fp_factorial:
	btst	#$0,d1
	bne.w	err_illegal_function_call
	bsr.w	single_to_long
	move.w	d0,d7
	moveq	#2,d1
	move.w	d1,d3
	moveq	#0,d4
	moveq	#0,d5
	move.l	#$80000000,d0
	move.l	d0,d2
	subq.w	#2,d7
	bcs.s	.l07df2
	tst.w	d6
	beq.s	.l07df4
.l07dca:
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
	dbra	d7,.l07dca
.l07df2:
	rts
.l07df4:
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
	dbra	d7,.l07df4
	rts

;------------------------------------------------------------------------------
; COS single: SIN(x + pi/2).
; Piece $1a1 of the library (needs mod_15f, mod_1a0)
;------------------------------------------------------------------------------
fp_cos_single:
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_add_single

;------------------------------------------------------------------------------
; SIN single: reduces x modulo 2*pi and evaluates sin_poly_single.
; Piece $1a0 of the library (needs mod_169, mod_16f, mod_167, mod_15f, mod_1f1)
;------------------------------------------------------------------------------
fp_sin_single:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c90fdaa2,d0
	moveq	#6,d1
	cmpi.w	#$fffe,d1
	blt.s	.l07e80
	bsr.w	fp_div_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_int_single
	bsr.w	fp_rsub_single
	cmpi.w	#$fffe,d1
	blt.s	.l07e80
	beq.s	.l07e74
	cmpi.l	#$c0000000,d0
	bcs.s	.l07e74
	moveq	#3,d3
	move.l	#$80000000,d2
	bsr.w	fp_add_single
	bra.s	.l07e80
.l07e74:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_rsub_single
.l07e80:
	lea	sin_poly_single(pc),a2
	bra.w	fp_odd_poly_single

; Coefficients of the sine polynomial (single).
sin_poly_single:
	dc.w	$0005,$e61a,$2d1b,$0009,$a807,$fbf8,$000c,$9968
	dc.w	$8901,$000f,$a335,$dfe1,$000e,$a55d,$e728,$000d
	dc.w	$c90f,$daa2,$0006

;------------------------------------------------------------------------------
; COS double: SIN(x + pi/2).
; Piece $199 of the library (needs mod_160, mod_198)
;------------------------------------------------------------------------------
fp_cos_double:
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; SIN double: x/(2*pi), fraction, /9, polynomial sin_poly_double, then triple-angle twice.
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
	blt.s	.l07eee
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	fp_rsub_double
.l07eee:
	addq.w	#6,d1
	move.l	#$e38e38e3,d2
	move.l	#$8e38e38e,d5
	move.w	#$fffa,d3
	bsr.w	fp_mul_double
	lea	sin_poly_double(pc),a2
	bsr.w	fp_odd_poly_double
	bsr.w	sin_triple_angle

;------------------------------------------------------------------------------
; Double: sin(3t) = 3s - 4s^3 from s = d0/d4/d1.
;------------------------------------------------------------------------------
sin_triple_angle:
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

; Coefficients of the sine polynomial (double).
sin_poly_double:
	dc.w	$0007,$b613,$4e57,$5eed,$174c,$ffa7,$f477,$055d
	dc.w	$50fc,$003b,$ffb6,$f183,$a513,$1ebc,$62a9,$ffc7
	dc.w	$a83c,$1a42,$7433,$dff4,$ffd6,$9969,$6673,$1504
	dc.w	$049f,$ffe5,$a335,$e33b,$ad56,$7ada,$fff0,$a55d
	dc.w	$e731,$2df2,$95a2,$fffb,$c90f,$daa2,$2168,$c236
	dc.w	$0000

;------------------------------------------------------------------------------
; INT double: d0/d4/d1 rounded down to an integer (floor).
; Piece $170 of the library
;------------------------------------------------------------------------------
fp_int_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l07fc6
	ble.s	.l07fbc
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l07fac
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	not.l	d6
	cmpi.w	#$20,d7
	bcs.s	.l07faa
	and.l	d6,d0
	moveq	#0,d4
	rts
.l07faa:
	and.l	d6,d4
.l07fac:
	rts
.l07fae:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$3,d1
	rts
.l07fbc:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l07fc6:
	ble.s	.l07fae
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l07fac
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	cmpi.w	#$20,d7
	bcs.s	.l07ff2
	tst.l	d4
	bne.s	.l07fe0
	subq.l	#1,d0
.l07fe0:
	moveq	#0,d4
	or.l	d6,d0
.l07fe4:
	addq.l	#1,d0
	bcs.s	.l07fea
	rts
.l07fea:
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l07ff2:
	subq.l	#1,d4
	or.l	d6,d4
	addq.l	#1,d4
	bcs.s	.l07fe4
	rts

;------------------------------------------------------------------------------
; Double: x * P(x^2) with the polynomial at a2 (count.w, then 64-bit mantissa/exponent.w terms).
; Piece $1f2 of the library (needs mod_16e, mod_160)
;------------------------------------------------------------------------------
fp_odd_poly_double:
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
; Horner loop of fp_odd_poly_double (a3 = coefficients, the count on the stack).
;------------------------------------------------------------------------------
poly_double_loop:
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	move.w	(a3)+,d1
.l0801c:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l0801c
	addq.l	#8,sp
	addq.l	#4,sp
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Double: P(x) by Horner with the polynomial at a2.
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
.l08058:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l08058
	addq.l	#8,sp
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; x * (1 + x^2/3 + x^4/5 + ...): with C clear the polynomial at a2, with C set the 7-term
; tail of atanh_series_coeffs (used by LN double).
; Piece $18f of the library (needs mod_1f2, mod_16e, mod_187, mod_193, mod_160, mod_16a, mod_1d8, mod_1d9)
;------------------------------------------------------------------------------
fp_atanh_series:
	bcc.w	fp_odd_poly_double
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
	lea	atanh_series_tail(pc),a3
	bra.w	poly_double_loop

; Coefficients 1/23 ... 1/3, 1 of the atanh series for LN double (count 11).
atanh_series_coeffs:
	dc.w	$000b,$b216,$42c8,$590b,$2164,$fff8,$c30c,$30c3
	dc.w	$0c30,$c30c,$fff8,$d794,$35e5,$0d79,$435e,$fff8
	dc.w	$f0f0,$f0f0,$f0f0,$f0f1,$fff8

; Last 7 terms of atanh_series_coeffs.
atanh_series_tail:
	dc.w	$8888,$8888,$8888,$8889,$fffa,$9d89,$d89d,$89d8
	dc.w	$9d8a,$fffa,$ba2e,$8ba2,$e8ba,$2e8c,$fffa,$e38e
	dc.w	$38e3,$8e38,$e38e,$fffa,$9249,$2492,$4924,$9249
	dc.w	$fffc,$cccc,$cccc,$cccc,$cccd,$fffc,$aaaa,$aaaa
	dc.w	$aaaa,$aaab,$fffe,$8000,$0000,$0000,$0000,$0002

;------------------------------------------------------------------------------
; EXP double: x*log10(e) split into integer n and fraction, 10^(f/4) by polynomial squared twice,
; times 10^n (pow10_double).
; Piece $18d of the library (needs mod_16e, mod_170, mod_1da, mod_168, mod_1fa, mod_1db, mod_16a)
;------------------------------------------------------------------------------
fp_exp_double:
	move.l	#$de5bd8a9,d2                   ; log10(e)
	move.l	#$37287195,d5
	move.w	#$fffe,d3
	move.w	d1,-(sp)
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	single_to_long
	move.l	d0,-(sp)
	moveq	#0,d4
	moveq	#0,d0
	move.w	#$8000,d1
	move.l	8(a2),d6
	asr.w	#1,d3
	beq.s	.l08194
	bmi.s	.l08194
	cmpi.w	#$40,d3
	bcc.w	.l081fa
	cmpi.w	#$20,d3
	bcs.s	.l0816e
	move.l	d5,d2
	move.l	d6,d5
	subi.w	#$20,d3
	beq.s	.l08180
.l0816e:
	asl.l	d3,d2
	move.l	d5,d7
	asl.l	d3,d5
	neg.w	d3
	addi.w	#$20,d3
	lsr.l	d3,d7
	or.l	d7,d2
	clr.w	d3
.l08180:
	tst.l	d2
	bmi.s	.l08194
	bne.s	.l0818a
	tst.l	d5
	beq.s	.l081fa
.l0818a:
	subq.w	#1,d3
.l0818c:
	add.l	d5,d5
	addx.l	d2,d2
	dbmi	d3,.l0818c
.l08194:
	add.w	d3,d3
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	move.w	4(sp),d2
	andi.w	#$1,d2
	beq.s	.l081b4
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
.l081b4:
	lea	exp_poly_double(pc),a2
	bsr.w	fp_poly_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_mul_double
.l081d0:
	move.l	(sp)+,d3
	addq.l	#2,sp
	movem.l	d0-d1/d4,-(sp)
	tst.l	d3
	bmi.s	.l081ea
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	rts
.l081ea:
	neg.l	d3
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	rts
.l081fa:
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bra.s	.l081d0

; Coefficients of the 10^x polynomial for fp_exp_double (count 14).
exp_poly_double:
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
; ATN double: reduces |x| with the reference points of atn_ref_table, polynomial atn_poly_double,
; adds the reference angle, restores the sign.
; Piece $1ae of the library (needs mod_1d8, mod_16a, mod_160, mod_16e, mod_1f2, mod_168)
;------------------------------------------------------------------------------
fp_atn_double:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	lea	atn_ref_table(pc),a2
.l082aa:
	move.l	(a2)+,d2
	move.l	(a2)+,d5
	move.w	(a2)+,d3
	addq.l	#8,a2
	addq.l	#2,a2
	bsr.w	fp_compare
	bne.s	.l082bc
	cmp.l	d5,d4
.l082bc:
	bcs.s	.l082c6
	addq.w	#1,(sp)
	cmpi.w	#$7,(sp)
	bne.s	.l082aa
.l082c6:
	move.w	(sp),d7
	beq.s	.l08332
	cmpi.w	#$7,d7
	bne.s	.l082e0
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	.l08332
.l082e0:
	asl.w	#2,d7
	move.w	d7,d6
	asl.w	#2,d7
	add.w	d6,d7
	lea	atn_pi_half_minus_2+4(pc),a3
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
.l08332:
	lea	atn_poly_double(pc),a2
	bsr.w	fp_odd_poly_double
	move.w	(sp)+,d7
	beq.s	atn_apply_sign
	cmpi.w	#$7,d7
	beq.s	atn_pi_half_minus
	add.w	d7,d7
	move.w	d7,d6
	asl.w	#2,d6
	add.w	d7,d6
	ext.l	d6
	lea	atn_ref_angles(pc),a3
	adda.l	d6,a3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; ATN double: applies the sign of the argument (on the stack) to the result.
;------------------------------------------------------------------------------
atn_apply_sign:
	move.w	(sp)+,d7
	andi.w	#$1,d7
	eor.w	d7,d1
	rts

;------------------------------------------------------------------------------
; ATN double for huge arguments: pi/2 - y.
;------------------------------------------------------------------------------
atn_pi_half_minus:
	move.l	#$c90fdaa2,d2

;------------------------------------------------------------------------------
; Middle of atn_pi_half_minus (loads the low half of pi/2); also the base for the reference table.
;------------------------------------------------------------------------------
atn_pi_half_minus_2:
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
	bra.s	atn_apply_sign

; ATN double: interval limits and reference tangents (10 bytes each).
atn_ref_table:
	dc.w	$86cf,$e98e,$4c5f,$c5bb,$fffc,$8930,$a2f4,$f66a
	dc.w	$b18a,$fffe,$d413,$cccf,$e779,$9211,$fffe,$93cd
	dc.w	$3a2c,$8198,$e269,$0000,$c46f,$8a9e,$b533,$add3
	dc.w	$0000,$8000,$0000,$0000,$0000,$0002,$a6d0,$16c9
	dc.w	$d5cf,$2faf,$0002,$ddb3,$d742,$c265,$539d,$0002
	dc.w	$9a82,$7999,$fcef,$3242,$0004,$eed9,$eba1,$6132
	dc.w	$a9d0,$0004

; ATN double: arctan of the reference points (pi/6, pi/4, pi/3, ...).
atn_ref_angles:
	dc.w	$f310,$6aed,$d395,$a7fe,$0006,$860a,$91c1,$6b9b
	dc.w	$2c24,$fffe,$860a,$91c1,$6b9b,$2c24,$0000,$c90f
	dc.w	$daa2,$2168,$c236,$0000,$860a,$91c1,$6b9b,$2c24
	dc.w	$0002,$a78d,$3631,$c681,$f72d,$0002

; Coefficients of the arctan polynomial (double).
atn_poly_double:
	dc.w	$0008,$dfef,$da58,$a06d,$2536,$fff8,$883e,$2a97
	dc.w	$3daf,$d579,$fffb,$9d88,$724e,$d815,$e6cb,$fffa
	dc.w	$ba2e,$879d,$fb5c,$61e4,$fffb,$e38e,$38dc,$91d3
	dc.w	$61ee,$fffa,$9249,$2492,$4592,$d8bf,$fffd,$cccc
	dc.w	$cccc,$ccca,$d2d1,$fffc,$aaaa,$aaaa,$aaaa,$aa6b
	dc.w	$ffff,$8000,$0000,$0000,$0000,$0002

;------------------------------------------------------------------------------
; TAN single: SIN/COS.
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
; TAN double: SIN/COS.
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
; COT single: COS/SIN.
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
; COT double: COS/SIN.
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
; 1/COS(x), single.
; Piece $1a6 of the library (needs mod_1a1, mod_1dc)
;------------------------------------------------------------------------------
fp_sec_single:
	bsr.w	fp_cos_single

;------------------------------------------------------------------------------
; Single: d0/d1 = 1 / d0/d1.
; Piece $1dc of the library (needs mod_169)
;------------------------------------------------------------------------------
fp_recip_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SIN(x), single.
; Piece $1a7 of the library (needs mod_1a0, mod_1dc)
;------------------------------------------------------------------------------
fp_csc_single:
	bsr.w	fp_sin_single
	bra.s	fp_recip_single

;------------------------------------------------------------------------------
; 1/COS(x), double.
; Piece $19e of the library (needs mod_199, mod_1dd)
;------------------------------------------------------------------------------
fp_sec_double:
	bsr.w	fp_cos_double

;------------------------------------------------------------------------------
; Double: d0/d4/d1 = 1 / d0/d4/d1.
; Piece $1dd of the library (needs mod_16a)
;------------------------------------------------------------------------------
fp_recip_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/SIN(x), double.
; Piece $19f of the library (needs mod_198, mod_1dd)
;------------------------------------------------------------------------------
fp_csc_double:
	bsr.w	fp_sin_double
	bra.s	fp_recip_double

;------------------------------------------------------------------------------
; ARCSIN single: ATN(x / SQR(1 - x^2)); +-pi/2 when |x| = 1. |x| > 1 -> error 5.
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
	beq.s	fp_pi_half_signed
	bsr.w	fp_div_single
	bra.w	fp_atn_single

;------------------------------------------------------------------------------
; Returns +-pi/2 (double; sign from bit 0 of d3).
; Piece $1de of the library
;------------------------------------------------------------------------------
fp_pi_half_signed:
	move.l	#$c90fdaa2,d0
	move.l	#$2168c236,d4
	moveq	#2,d1
	andi.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; ARCSIN double: ATN(x / SQR(1 - x^2)).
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
	beq.s	fp_pi_half_signed
	bsr.w	fp_div_double
	bra.w	fp_atn_double

;------------------------------------------------------------------------------
; ARCCOT single: pi/2 - ATN(x).
; Piece $1b1 of the library (needs mod_1af, mod_167)
;------------------------------------------------------------------------------
fp_arccot_single:
	bsr.w	fp_atn_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOT double: pi/2 - ATN(x).
; Piece $1b0 of the library (needs mod_1ae, mod_168)
;------------------------------------------------------------------------------
fp_arccot_double:
	bsr.w	fp_atn_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; ARCCOS single: pi/2 - ARCSIN(x).
; Piece $1ab of the library (needs mod_1a9, mod_167)
;------------------------------------------------------------------------------
fp_arccos_single:
	bsr.w	fp_arcsin_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOS double: pi/2 - ARCSIN(x).
; Piece $1aa of the library (needs mod_1a8, mod_168)
;------------------------------------------------------------------------------
fp_arccos_double:
	bsr.s	fp_arcsin_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; SINH single: (e^x - e^-x) / 2.
; Piece $1b3 of the library (needs mod_1e1, mod_167, mod_1df)
;------------------------------------------------------------------------------
fp_sinh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single: halves d0/d1 (exponent - 1); underflow -> 0.
; Piece $1df of the library (needs mod_1d5)
;------------------------------------------------------------------------------
fp_half_single:
	subq.w	#2,d1
	bvs.w	fp_zero_single
	rts

;------------------------------------------------------------------------------
; COSH single: (e^x + e^-x) / 2.
; Piece $1b5 of the library (needs mod_1e1, mod_15f, mod_1df)
;------------------------------------------------------------------------------
fp_cosh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_add_single
	bra.s	fp_half_single

;------------------------------------------------------------------------------
; SINH double: (e^x - e^-x) / 2.
; Piece $1b2 of the library (needs mod_1e2, mod_168, mod_1e0)
;------------------------------------------------------------------------------
fp_sinh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_rsub_double

;------------------------------------------------------------------------------
; Double: halves d0/d4/d1; underflow -> 0.
; Piece $1e0 of the library (needs mod_1ca)
;------------------------------------------------------------------------------
fp_half_double:
	subq.w	#2,d1
	bvs.w	fp_zero_double
	rts

;------------------------------------------------------------------------------
; COSH double: (e^x + e^-x) / 2.
; Piece $1b4 of the library (needs mod_1e2, mod_160, mod_1e0)
;------------------------------------------------------------------------------
fp_cosh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_add_double
	bra.s	fp_half_double

;------------------------------------------------------------------------------
; Single: d2/d3 = e^x, d0/d1 = e^-x.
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
; Double: d2/d5/d3 = e^x, d0/d4/d1 = e^-x.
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
; TANH single: (e^x - e^-x) / (e^x + e^-x).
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
; COTH single: (e^x + e^-x) / (e^x - e^-x).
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
; SECH single: 1/COSH(x).
; Piece $1bb of the library (needs mod_1b5, mod_1e3)
;------------------------------------------------------------------------------
fp_sech_single:
	bsr.w	fp_cosh_single

;------------------------------------------------------------------------------
; Single: d0/d1 = 1 / d0/d1 (copy of fp_recip_single for the hyperbolic functions).
; Piece $1e3 of the library (needs mod_169)
;------------------------------------------------------------------------------
fp_recip_single_2:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; CSCH single: 1/SINH(x).
; Piece $1bd of the library (needs mod_1b3, mod_1e3)
;------------------------------------------------------------------------------
fp_csch_single:
	bsr.w	fp_sinh_single
	bra.s	fp_recip_single_2

;------------------------------------------------------------------------------
; TANH double: (e^x - e^-x) / (e^x + e^-x).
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
; COTH double: 1/TANH(x).
; Piece $1b8 of the library (needs mod_1b6, mod_1e4)
;------------------------------------------------------------------------------
fp_coth_double:
	bsr.s	fp_tanh_double

;------------------------------------------------------------------------------
; Double: 1 / d0/d4/d1 (for the hyperbolic functions).
; Piece $1e4 of the library (needs mod_16a)
;------------------------------------------------------------------------------
fp_recip_double_2:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; SECH double: 1/COSH(x).
; Piece $1ba of the library (needs mod_1b4, mod_1e4)
;------------------------------------------------------------------------------
fp_sech_double:
	bsr.w	fp_cosh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; CSCH double: 1/SINH(x).
; Piece $1bc of the library (needs mod_1b2, mod_1e4)
;------------------------------------------------------------------------------
fp_csch_double:
	bsr.w	fp_sinh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; ARSINH single: LN(x + SQR(x^2 + 1)).
; Piece $1bf of the library (needs mod_16d, mod_15f, mod_194, mod_190)
;------------------------------------------------------------------------------
fp_arsinh_single:
	movem.l	d0-d1,-(sp)
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_mul_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_add_single                   ; +1
	bsr.w	fp_sqr_single
	movem.l	(sp)+,d2-d3
	bsr.w	fp_add_single
	bra.w	fp_ln_single
	nop

;------------------------------------------------------------------------------
; LN single: x <= 0 -> Illegal function call (5). Mantissa scaled by sqrt(2), log2 polynomial
; ln_poly_single, + exponent, times ln 2.
; Piece $190 of the library (needs mod_187, mod_15f, mod_169, mod_167, mod_1f1, mod_1d9, mod_16d)
;------------------------------------------------------------------------------
fp_ln_single:
	tst.l	d0
	beq.w	err_illegal_function_call
	btst	#$0,d1
	bne.w	err_illegal_function_call
	move.w	d1,-(sp)
	clr.w	d1
	move.l	#$b504f334,d2                   ; 1/sqrt(2)
	clr.w	d3
	bsr.w	fp_add_single
	move.l	#$b504f334,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
	lea	ln_poly_single(pc),a2
	bsr.w	fp_odd_poly_single
	move.l	#$80000000,d2
	moveq	#1,d3
	bsr.w	fp_add_single
	move.l	d0,d2
	move.w	d1,d3
	move.w	(sp)+,d0
	ext.l	d0
	asr.w	#1,d0
	bsr.w	long_to_single
	bsr.w	fp_add_single
	move.l	#$b17217f8,d2
	clr.w	d3                              ; ln 2
	bra.w	fp_mul_single

; Coefficients of the log2 polynomial for fp_ln_single.
ln_poly_single:
	dc.w	$0003,$de56,$cb79,$fffe,$939b,$0b64,$0000,$f638
	dc.w	$9316,$0000,$b8aa,$3b20,$0004

;------------------------------------------------------------------------------
; ARSINH double: LN(x + SQR(x^2 + 1)).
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
	nop

;------------------------------------------------------------------------------
; LN double: x <= 0 -> error 5. (m-1)/(m+1) of the mantissa, 2*atanh series, + exponent*ln 2.
;------------------------------------------------------------------------------
fp_ln_double:
	tst.l	d0
	beq.w	err_illegal_function_call
	btst	#$0,d1
	bne.w	err_illegal_function_call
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
	bsr.w	fp_compare
	lea	atanh_series_coeffs(pc),a2
	bsr.w	fp_atanh_series
	addq.w	#4,d1
	move.w	(sp)+,d3
	movem.l	d0-d1/d4,-(sp)
	move.w	d3,d0
	asr.w	#1,d0
	ext.l	d0
	bsr.w	long_to_single
	moveq	#0,d4
	move.l	#$b17217f7,d2                   ; ln 2 (double)
	move.l	#$d1cf79ac,d5
	clr.w	d3
	bsr.w	fp_mul_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_add_double
	rts

;------------------------------------------------------------------------------
; ARTANH single: LN((1+x)/(1-x)) / 2.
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
; ARTANH double: LN((1+x)/(1-x)) / 2.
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
; ARCOTH single: ARTANH(1/x).
; Piece $1a5 of the library (needs mod_169, mod_1c1)
;------------------------------------------------------------------------------
fp_arcoth_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	bra.w	fp_artanh_single

;------------------------------------------------------------------------------
; ARCOTH double: ARTANH(1/x).
; Piece $19d of the library (needs mod_16a, mod_1c0)
;------------------------------------------------------------------------------
fp_arcoth_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	fp_artanh_double

;------------------------------------------------------------------------------
; Returns single 1.0 (x^0).
; Piece $185 of the library (needs mod_1d5, mod_16f, mod_1d8, mod_187, mod_190, mod_16d, mod_18e)
;------------------------------------------------------------------------------
fp_one_single:
	move.l	#$80000000,d0
	move.w	#$2,d1
	rts

;------------------------------------------------------------------------------
; Power single: d0/d1 ^ d2/d3. Exponent 0 -> 1, base 0 -> 0; a negative base needs an integer
; exponent (else error 5), odd exponents negate the result.
;------------------------------------------------------------------------------
fp_pow_single:
	tst.l	d2
	beq.s	fp_one_single
	tst.l	d0
	beq.w	fp_zero_single
	bclr	#$0,d1
	beq.s	fp_pow_single_pos
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.w	d3,d1
	move.l	d2,d0
	bsr.w	fp_int_single
	bsr.w	fp_compare
	bne.w	err_illegal_function_call
	subq.w	#2,d1
	subq.w	#2,d3
	bsr.w	fp_int_single
	bsr.w	fp_compare
	bne.s	.l08938
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bra.s	fp_pow_single_pos
.l08938:
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bsr.s	fp_pow_single_pos
	eori.w	#$1,d1
	rts

;------------------------------------------------------------------------------
; Single: EXP(d2/d3 * LN(d0/d1)).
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
; Returns double 1.0.
; Piece $186 of the library (needs mod_1ca, mod_170, mod_1d8, mod_187, mod_18f, mod_16e, mod_18d)
;------------------------------------------------------------------------------
fp_one_double:
	move.l	#$80000000,d0
	move.w	#$2,d1
	moveq	#0,d4
	rts

;------------------------------------------------------------------------------
; Power double: d0/d4/d1 ^ d2/d5/d3 (rules as fp_pow_single).
;------------------------------------------------------------------------------
fp_pow_double:
	tst.l	d2
	beq.s	fp_one_double
	tst.l	d0
	beq.w	fp_zero_double
	bclr	#$0,d1
	beq.s	fp_pow_double_pos
	movem.l	d0-d1/d4,-(sp)
	move.w	d3,d1
	move.l	d2,d0
	move.l	d5,d4
	bsr.w	fp_int_double
	bsr.w	fp_compare
	bne.w	err_illegal_function_call
	cmp.l	d5,d4
	bne.w	err_illegal_function_call
	subq.w	#2,d1
	subq.w	#2,d3
	bsr.w	fp_int_double
	bsr.w	fp_compare
	bne.s	.l089ae
	cmp.l	d5,d4
	bne.s	.l089ae
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bra.s	fp_pow_double_pos
.l089ae:
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	fp_pow_double_pos
	eori.w	#$1,d1
	rts

;------------------------------------------------------------------------------
; Double: EXP(d2/d5/d3 * LN(d0/d4/d1)).
;------------------------------------------------------------------------------
fp_pow_double_pos:
	movem.l	d2-d3/d5,-(sp)
	bsr.w	fp_ln_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	bra.w	fp_exp_double

;------------------------------------------------------------------------------
; SGN of a float: 0, 1.0 or -1.0 (d4 = 0 for doubles). At $089f4: ABS (clears the sign bit).
;------------------------------------------------------------------------------
fp_sgn:
	moveq	#0,d4
	tst.l	d0
	beq.w	fp_zero_single
	move.l	#$80000000,d0
	andi.w	#$1,d1
	bne.s	.l089e8
	moveq	#2,d1
	rts
.l089e8:
	moveq	#3,d1
	rts
	andi.w	#$fffe,d1                       ; ABS: clear the sign bit
	rts

;------------------------------------------------------------------------------
; RND(x) single: x = 0 -> the last value ($c4/$c8(a5)); x = 1 -> a new random number in [0,1);
; else INT(x * random).
; Piece $197 of the library (needs mod_16d, mod_16f, mod_1d9)
;------------------------------------------------------------------------------
fp_rnd:
	tst.l	d0
	beq.s	.l08a18
	cmpi.l	#$80000000,d0
	bne.s	.l08a04
	cmpi.w	#$2,d1
	beq.s	random_single
.l08a04:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.s	random_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	bsr.w	fp_int_single
	bra.s	rnd_store_last
.l08a18:
	move.l	rnd_last(a5),d0
	move.w	$c8(a5),d1
	rts

;------------------------------------------------------------------------------
; XBIOS Random (24 bits) -> single in [0,1), stored as the last RND value.
;------------------------------------------------------------------------------
random_single:
	movem.l	a0-a2,-(sp)
	move.w	sr,-(sp)
	move.w	#$2700,sr
	move.w	#$11,-(sp)
	trap	#14                             ; Random, XBIOS Random
	addq.l	#2,sp
	move.w	(sp)+,sr
	movem.l	(sp)+,a0-a2
	bsr.w	long_to_single
	tst.l	d1
	bmi.s	rnd_store_last
	subi.w	#$30,d1

;------------------------------------------------------------------------------
; Stores d0/d1 as the last RND value ($c4/$c8(a5)).
;------------------------------------------------------------------------------
rnd_store_last:
	move.l	d0,rnd_last(a5)
	move.w	d1,$c8(a5)
	rts

;------------------------------------------------------------------------------
; FIX double: truncates d0/d4/d1 towards zero (clears the fraction bits).
; Piece $172 of the library (needs mod_1ca, mod_1fd)
;------------------------------------------------------------------------------
fp_fix_double:
	move.w	d1,d6
	bmi.w	fp_zero_double
	lsr.w	#1,d6
	beq.w	fp_zero_double
	cmpi.w	#$40,d6
	bcc.s	fp_fix_double_done
	cmpi.w	#$20,d6
	bcc.s	fp_fix_double_low
	moveq	#0,d4
	bra.s	fp_clear_fraction

;------------------------------------------------------------------------------
; FIX single: truncates d0/d1 towards zero.
; Piece $171 of the library (needs mod_1d5, mod_1fd)
;------------------------------------------------------------------------------
fp_fix_single:
	move.w	d1,d6
	bmi.w	fp_zero_single
	lsr.w	#1,d6
	beq.w	fp_zero_single
	cmpi.w	#$20,d6
	bcc.s	fp_fix_single_done

;------------------------------------------------------------------------------
; Clears the fraction bits of the mantissa d0 for d6 integer bits (d6 = old mantissa).
; Piece $1fd of the library
;------------------------------------------------------------------------------
fp_clear_fraction:
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0

;------------------------------------------------------------------------------
; rts (FIX single: already an integer).
;------------------------------------------------------------------------------
fp_fix_single_done:
	rts

;------------------------------------------------------------------------------
; FIX double: clears the fraction bits in the low mantissa long d4.
;------------------------------------------------------------------------------
fp_fix_double_low:
	moveq	#-1,d7
	subi.w	#$20,d6
	lsr.l	d6,d7
	not.l	d7
	move.l	d4,d6
	and.l	d7,d4

;------------------------------------------------------------------------------
; rts (FIX double: already an integer).
;------------------------------------------------------------------------------
fp_fix_double_done:
	rts

;------------------------------------------------------------------------------
; LOG(b, x) single: LN(d2/d3) / LN(d0/d1).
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
; LOG(b, x) double: LN(d2/d5/d3) / LN(d0/d4/d1).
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
; Character output to a device channel (handle 1): device from the name letter at 3(a3):
; P -> 0 printer, V -> 1 AUX, C -> console, M -> 3 MIDI, other -> 4; BIOS Bconout.
;------------------------------------------------------------------------------
chan_out_device:
	move.b	3(a3),d1
	cmpi.b	#$50,d1
	beq.s	.l08b08
	cmpi.b	#$56,d1
	beq.s	.l08b0c
	cmpi.b	#$43,d1
	beq.w	print_char_screen
	cmpi.b	#$4d,d1
	beq.s	.l08b10
	moveq	#4,d1
	bra.s	.l08b0a
.l08b08:
	moveq	#0,d1
.l08b0a:
	bra.s	.l08b0e
.l08b0c:
	moveq	#1,d1
.l08b0e:
	bra.s	.l08b12
.l08b10:
	moveq	#3,d1
.l08b12:
	andi.w	#$ff,d0
	move.w	d0,-(sp)
	move.l	d1,-(sp)
	bra.w	bconout_dev

;------------------------------------------------------------------------------
; Outputs d0 to the channel $2ea(a5) (negative: printer): keeps the POS column ($2d2(a5)+n),
; buffers file output (Fwrite when the buffer is full). Errors 56, 54.
;------------------------------------------------------------------------------
chan_out_char:
	move.w	print_channel(a5),d1
	bmi.w	.l08bbe
	subq.w	#1,d1
	lea	channel_column_1(a5),a0
	adda.w	d1,a0
	moveq	#-1,d2
	moveq	#1,d3
	cmpi.b	#$20,d0
	bcc.s	.l08b58
	moveq	#-8,d2
	moveq	#8,d3
	cmpi.b	#$9,d0
	beq.s	.l08b58
	moveq	#0,d2
	moveq	#0,d3
	cmpi.b	#$d,d0
	beq.s	.l08b58
	moveq	#-1,d2
	cmpi.b	#$8,d0
	bne.s	.l08b58
	tst.b	(a0)
	sne	d3
.l08b58:
	and.b	d2,(a0)
	add.b	d3,(a0)
	asl.w	#4,d1
	lea	channel_table(a5),a3
	adda.w	d1,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
	beq.w	chan_out_device
	cmpi.b	#$4f,3(a3)
	bne.w	err_bad_file_mode
	movea.l	8(a3),a4
	moveq	#0,d1
	move.w	$e(a3),d1
	move.b	d0,0(a4,d1.w)
	addq.w	#1,d1
	cmp.w	$c(a3),d1
	bne.s	.l08ba4
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)                      ; Fwrite of the full buffer
	bsr.w	gemdos_rw_checked
	adda.w	#$c,sp
	clr.w	d1
.l08ba4:
	move.w	d1,$e(a3)
	movem.l	(sp)+,d0-d7/a0-a6
	rts
.l08bae:
	subq.w	#1,(a0)
	bcc.s	bconout_printer
	clr.w	(a0)
	bra.s	bconout_printer
.l08bb6:
	addq.w	#8,(a0)
	andi.w	#$fff8,(a0)
	bra.s	bconout_printer
.l08bbe:
	andi.w	#$ff,d0
	lea	printer_column(a5),a0
	cmpi.b	#$7f,d0
	beq.s	.l08bae
	addq.w	#1,(a0)
	cmpi.b	#$20,d0
	bcc.s	lprint_translate
	subq.w	#1,(a0)
	cmpi.b	#$8,d0
	beq.s	.l08bae
	cmpi.b	#$9,d0
	beq.s	.l08bb6
	cmpi.b	#$d,d0
	bne.s	bconout_printer
	clr.w	(a0)

;------------------------------------------------------------------------------
; BIOS Bconout(0, d0): to the printer. Restores the registers saved by the caller.
;------------------------------------------------------------------------------
bconout_printer:
	move.w	d0,-(sp)
	clr.l	-(sp)

;------------------------------------------------------------------------------
; BIOS Bconout with the device on the stack; handles a pending break afterwards (mod_1f7).
;------------------------------------------------------------------------------
bconout_dev:
	addq.w	#3,(sp)
	subq.b	#1,events_disabled(a5)
	trap	#13                             ; BIOS, BIOS Bconout
	addq.b	#1,events_disabled(a5)
	bne.s	.l08c00
	bsr.w	check_events_stub
.l08c00:
	addq.l	#6,sp
	movem.l	(sp)+,d0-d7/a0-a6
	rts

;------------------------------------------------------------------------------
; Printer output: when translation is on ($8f6(a5)) prints national characters as
; ESC R n (international set) + the ASCII substitute.
;------------------------------------------------------------------------------
lprint_translate:
	tst.w	printer_translate(a5)
	beq.s	bconout_printer
	lea	printer_char_table(pc),a3
	moveq	#45,d1
.l08c14:
	cmp.b	(a3)+,d0
	dbeq	d1,.l08c14
	bne.s	bconout_printer
	subq.b	#1,events_disabled(a5)
	moveq	#27,d0                          ; ESC R n: printer international set
	bsr.s	bconout_printer_raw
	moveq	#82,d0
	bsr.s	bconout_printer_raw
	move.b	$2d(a3),d0
	moveq	#15,d3
	and.b	d0,d3
	lsr.b	#4,d0
	bsr.s	bconout_printer_raw
	move.b	printer_ascii_subst(pc,d3.w),d0
	addq.b	#1,events_disabled(a5)
	bra.s	bconout_printer

; ASCII characters replaced by national ones in the printer character sets.
printer_ascii_subst:
	dc.b	'#$@[\]^`{|}~'

;------------------------------------------------------------------------------
; BIOS Bconout(0, d0) without register restore.
;------------------------------------------------------------------------------
bconout_printer_raw:
	move.w	d0,-(sp)
	clr.l	-(sp)
	addq.w	#3,(sp)
	trap	#13                             ; BIOS
	addq.l	#6,sp
	rts

; Atari characters printable through printer national sets, followed by their (country, index) bytes.
printer_char_table:
	dc.b	'#$@[\]^`{|}~'
	dc.w	$8182,$8485,$8687,$8a8d,$8e8f,$9091,$9294,$9597
	dc.w	$999a,$9c9d,$9ea0,$a1a2,$a3a4,$a5a8,$adb2,$b3b9
	dc.w	$ddf8,$0001,$0203,$0405,$0607,$0809,$0a0b,$2a18
	dc.w	$2812,$4a14
	dc.b	$1a
	dc.b	'k#ERHC)ig$%0'
	dc.b	$84,$2b,$b2,$b8,$ba,$bb,$79,$74,$75,$73,$44,$49,$1b,$22,$13

;------------------------------------------------------------------------------
; Prints a space (d0 preserved).
; Piece $17a of the library (needs mod_179)
;------------------------------------------------------------------------------
print_space:
	move.l	d0,-(sp)
	moveq	#32,d0
	bsr.s	print_char_to_cmd_channel
	move.l	(sp)+,d0
	rts

; Dead-key compositions for keyboard input: count, then (accented code, base letter) pairs: acute.
; Piece $1ff of the library
accent_acute_table:
	dc.w	$0006,$a061,$8265,$9045,$a169,$a26f,$a375,$5e60

; Dead-key compositions: grave.
accent_grave_table:
	dc.w	$0006,$8561,$b641,$8a65,$8d69,$956f,$9775,$5eba

; Dead-key compositions: circumflex.
accent_circumflex_table:
	dc.w	$0004,$8361,$8865,$8c69,$936f,$9675

; Dead-key compositions: umlaut.
accent_umlaut_table:
	dc.w	$0008,$8461,$8e41,$8965,$8b69,$946f,$994f,$8175
	dc.w	$9a55,$9879

; Dead-key compositions: tilde.
accent_tilde_table:
	dc.w	$0005,$b061,$b741,$a46e,$a54e,$b16f,$b84f

;------------------------------------------------------------------------------
; Prints ESC followed by the character d0 (VT52 sequence).
; Piece $17c of the library
;------------------------------------------------------------------------------
print_esc:
	move.l	d0,-(sp)
	moveq	#27,d0
	bsr.s	print_char_to_cmd_channel
	move.l	(sp)+,d0

;------------------------------------------------------------------------------
; Prints the character d0 to the current output; through the CMD channel when one is set.
;------------------------------------------------------------------------------
print_char_to_cmd_channel:
	tst.w	cmd_channel(a5)
	beq.s	print_char_regs
	move.w	print_channel(a5),-(sp)
	move.w	cmd_channel(a5),print_channel(a5)
	bsr.s	print_char_regs
	move.w	(sp)+,print_channel(a5)
	rts

;------------------------------------------------------------------------------
; Prints d0 saving all registers.
;------------------------------------------------------------------------------
print_char_regs:
	movem.l	d0-d7/a0-a6,-(sp)

;------------------------------------------------------------------------------
; Channel output ($2ea(a5) <> 0) or the screen.
;------------------------------------------------------------------------------
print_char_dispatch:
	tst.w	print_channel(a5)
	bne.w	chan_out_char

;------------------------------------------------------------------------------
; Screen output: waits while output is paused ($342(a5)), polls the keyboard ($32a(a5)),
; follows VT52 escape sequences (vt52_escape_table, $78d(a5)), ^A prints the next char raw (Bconout 5).
;------------------------------------------------------------------------------
print_char_screen:
	tst.b	in_event_handler(a5)
	beq.s	.l08d42
	sf	output_paused(a5)
	bra.s	.l08d5e
.l08d42:
	tst.b	key_event_pending(a5)
	beq.s	.l08d5e
	move.w	d0,-(sp)
	subq.b	#1,events_disabled(a5)
	bsr.w	key_available_stub
	addq.b	#1,events_disabled(a5)
	bmi.s	.l08d5c
	bsr.w	check_events_stub
.l08d5c:
	move.w	(sp)+,d0
.l08d5e:
	tst.b	output_paused(a5)
	bne.s	print_char_screen
	moveq	#0,d1
	move.b	d0,d1
	tst.b	vt52_state(a5)
	beq.s	.l08da4
	cmpi.b	#$ff,vt52_state(a5)
	bne.s	.l08d9e
	lea	vt52_escape_table(pc),a0
	movea.l	a0,a1
.l08d7c:
	move.w	(a0)+,d2
	beq.s	.l08d98
	move.w	(a0)+,d3
	cmp.b	d2,d1
	bne.s	.l08d7c
	lsr.w	#8,d2
	move.b	d2,vt52_state(a5)
	tst.w	d3
	beq.s	.l08d96
	movea.l	a1,a2
	adda.w	d3,a2
	jsr	(a2)
.l08d96:
	bra.s	.l08dce
.l08d98:
	sf	vt52_state(a5)
	bra.s	.l08dce
.l08d9e:
	subq.b	#1,vt52_state(a5)
	bra.s	.l08dce
.l08da4:
	tst.b	raw_next(a5)
	bne.s	.l08dc0
	cmpi.b	#$1,d1
	bne.s	.l08db6
	st	raw_next(a5)
	bra.s	.l08ddc
.l08db6:
	cmpi.b	#$1b,d1
	seq	vt52_state(a5)
	bra.s	.l08dce
.l08dc0:
	sf	raw_next(a5)
	move.w	d1,-(sp)
	move.l	#$30005,-(sp)                   ; Bconout(5): raw character
	bra.s	.l08dd6
.l08dce:
	move.w	d1,-(sp)
	move.l	#$30002,-(sp)                   ; Bconout(2): console
.l08dd6:
	bsr.w	rt_bios
	addq.l	#6,sp
.l08ddc:
	movem.l	(sp)+,d0-d7/a0-a6
	rts

; VT52 escape commands: letter (high byte = parameter count) and handler offset;
; ESC e / ESC f handlers at the end set/clear the cursor flag $79e(a5).
vt52_escape_table:
	dc.w	$0041,$0000,$0042,$0000,$0043,$0000,$0044,$0000
	dc.w	$0045,$0000,$0048,$0000,$0049,$0000,$004a,$0000
	dc.w	$004b,$0000,$004c,$0000,$004d,$0000,$0259,$0000
	dc.w	$0162,$0000,$0163,$0000,$0064,$0000,$0065,$0064
	dc.w	$0066,$006a,$006a,$0000,$006b,$0000,$006c,$0000
	dc.w	$006f,$0000,$0070,$0000,$0071,$0000,$0076,$0000
	dc.w	$0077,$0000,$50ed,$07a0,$4e75,$51ed,$07a0,$4e75

;------------------------------------------------------------------------------
; Bell: BIOS Bconout(2, 7) with interrupts off.
; Piece $1e9 of the library
;------------------------------------------------------------------------------
ring_bell:
	move.w	sr,-(sp)
	move.w	#$2700,sr
	move.w	#$7,-(sp)
	pea	$30002                          ; Bconout(2, 7): bell
	trap	#13                             ; BIOS
	addq.l	#6,sp
	move.w	(sp)+,sr
	rts

; Error messages: length-prefixed (length includes the byte), indexed by the error number
; (1 = empty, 2 = Syntax error, ... 82 = FPU: Sig. NAN).
err_messages:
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
	dc.b	'TOS error #00'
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
	dc.b	'Disk write protected'
	dc.b	$01
	dc.b	10,'RSVD. EX.'
	dc.b	$13
	dc.b	'Protocol violation',13,'Format error'
	dc.b	$18
	dc.b	'Uninitialized interrupt'
	dc.b	$19
	dc.b	'FPU: Unordered condition'
	dc.b	$14
	dc.b	'FPU: Inexact result'
	dc.b	$16
	dc.b	'FPU: Division by zero'
	dc.b	$0f
	dc.b	'FPU: Underflow'
	dc.b	$13
	dc.b	'FPU: Operand error'
	dc.b	$0e
	dc.b	'FPU: Overflow'
	dc.b	$0e
	dc.b	'FPU: Sig. NAN',0
	dc.b	$00

;------------------------------------------------------------------------------
; PRINT USING: parses the format string a1/d1 (d7 = length) into the template at $524(a5) (state
; at negative offsets): #, comma, '.', '*', '+', '-', '^^^^', '_'. Sets $520/$521(a5). Syntax error (2).
;------------------------------------------------------------------------------
using_parse_format:
	movea.l	d0,a1
	move.w	d1,d7
	movea.l	using_buffer_ptr(a5),a3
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
.l09210:
	addq.w	#1,d0
.l09212:
	bsr.w	using_next_char
	bcc.s	.l09240
	cmpi.b	#$5f,d1
	beq.s	.l09210
	cmpi.b	#$23,d1
	bne.s	.l09228
	move.b	d2,-$1e(a3)
.l09228:
	cmpi.b	#$2c,d1
	bne.s	.l09234
	addi.w	#$100,d4
	move.b	d2,d4
.l09234:
	cmp.b	d5,d1
	bne.s	.l09212
	addi.w	#$100,d3
	move.b	d2,d3
	bra.s	.l09212
.l09240:
	subq.w	#1,d2
	move.w	d2,format_length(a5)
	addq.w	#1,d2
	tst.w	d3
	beq.s	.l09268
	tst.w	d4
	beq.s	.l09270
	cmp.b	d3,d4
	bcs.s	.l09258
	move.w	d4,d3
	swap	d5
.l09258:
	move.b	d5,-$1f(a3)
	swap	d5
	move.b	d5,-$24(a3)
	move.b	d3,-$26(a3)
	bra.s	.l09284
.l09268:
	tst.w	d4
	beq.s	.l09284
	move.w	d4,d3
	swap	d5
.l09270:
	cmpi.w	#$200,d3
	bcc.s	.l09280
	move.b	d3,-$26(a3)
	move.b	d5,-$1f(a3)
	bra.s	.l09284
.l09280:
	move.b	d5,-$24(a3)
.l09284:
	moveq	#-2,d0
	moveq	#0,d2
	moveq	#0,d4
.l0928a:
	addq.w	#1,d0
.l0928c:
	bsr.w	using_next_char
	bcc.w	.l09384
.l09294:
	cmpi.b	#$5e,d1
	bne.s	.l092b4
	addq.b	#1,-$20(a3)
	cmpi.b	#$5e,-$1(a1,d0.w)
	beq.s	.l0928c
	tst.b	-$25(a3)
	bne.w	err_syntax
	move.b	d2,-$25(a3)
	bra.s	.l0928c
.l092b4:
	cmpi.b	#$5f,d1
	bne.s	.l092c2
	move.b	1(a1,d0.w),0(a3,d2.w)
	bra.s	.l0928a
.l092c2:
	cmpi.b	#$2a,d1
	bne.s	.l092f4
	tst.b	-$26(a3)
	beq.s	.l092d6
	cmp.b	-$26(a3),d2
	bcc.w	err_syntax
.l092d6:
	addq.b	#2,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	bsr.w	using_next_char
	bcc.w	err_syntax
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	move.b	d1,-$23(a3)
	bra.s	.l0928c
.l092f4:
	cmpi.b	#$2d,d1
	beq.s	.l09306
	cmpi.b	#$2b,d1
	bne.s	.l09346
	move.b	#$1,-$21(a3)
.l09306:
	move.b	d2,-$22(a3)
	tst.b	-$28(a3)
	bne.w	.l0928c
	tst.b	-$27(a3)
	bpl.w	.l0928c
	bsr.s	using_next_char
	bcc.w	err_syntax
	cmpi.b	#$23,d1
	beq.s	.l0932e
	cmpi.b	#$2a,d1
	bne.w	.l09294
.l0932e:
	clr.b	-$22(a3)
	addi.b	#$1,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	subq.b	#1,-$1e(a3,d4.w)
	addq.w	#1,d4
	bra.w	.l09294
.l09346:
	cmpi.b	#$23,d1
	bne.s	.l0936e
.l0934c:
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	tst.b	-$26(a3)
	beq.s	.l09366
	cmp.b	-$26(a3),d2
	bcs.s	.l09366
	addq.b	#1,-$27(a3)
	bra.w	.l0928c
.l09366:
	addq.b	#1,-$28(a3)
	bra.w	.l0928c
.l0936e:
	cmp.b	-$24(a3),d1
	beq.s	.l0934c
	cmp.b	-$1f(a3),d1
	bne.w	.l0928c
	cmp.b	-$26(a3),d2
	beq.w	.l0928c
.l09384:
	tst.b	-$25(a3)
	sne	using_format_pos(a5)                        ; '^' present: exponent format
	seq	using_fixed_format(a5)

;------------------------------------------------------------------------------
; PRINT USING: next format character into d1 and the template; C set while inside the string.
;------------------------------------------------------------------------------
using_next_char:
	addq.w	#1,d0
	addq.w	#1,d2
	move.b	0(a1,d0.w),d1
	move.b	d1,0(a3,d2.w)
	cmp.w	d7,d0
	rts

;------------------------------------------------------------------------------
; PRINT USING: places the number text at a2 into the template (sign, digits, thousands separators,
; fraction, exponent); '%' marks overflow.
;------------------------------------------------------------------------------
using_fill_number:
	moveq	#0,d2
	movea.l	using_buffer_ptr(a5),a3
	move.b	(a2),using_sign(a5)
	moveq	#0,d7
	moveq	#0,d1
	moveq	#-2,d0
.l093b0:
	addq.l	#1,d0
	move.b	1(a2,d0.w),d2
	beq.s	.l093ca
	cmpi.b	#$2e,d2
	beq.s	.l093ca
	cmpi.b	#$45,d2
	beq.s	.l093ca
	cmpi.b	#$44,d2
	bne.s	.l093b0
.l093ca:
	move.b	-$28(a3),d1
	tst.w	d0
	bne.s	.l093da
	move.b	#$30,(a2)
	addq.l	#1,d0
	subq.w	#1,a2
.l093da:
	move.w	d0,d6
	sub.w	d0,d1
	tst.b	-$24(a3)
	beq.s	.l093f2
	subq.l	#1,d0
	divu.w	#$3,d0
	move.w	d0,d5
	swap	d0
	move.w	d0,d6
	sub.w	d5,d1
.l093f2:
	tst.w	d1
	bmi.w	.l094d0
	bne.s	.l09404
	tst.b	-$22(a3)
	beq.w	.l094d0
	bra.s	.l09416
.l09404:
	move.w	d1,d0
	subq.w	#1,d0
.l09408:
	move.b	-$1e(a3,d0.w),d2
	move.b	-$23(a3),0(a3,d2.w)
	dbra	d0,.l09408
.l09416:
	move.w	#$20,d3
	move.b	-$22(a3),d2
	bne.s	.l09428
	move.b	-$1f(a3,d1.w),d2
	move.b	-$23(a3),d3
.l09428:
	move.b	using_sign(a5),0(a3,d2.w)
	addq.w	#1,a2
	cmpi.b	#$2d,using_sign(a5)
	beq.s	.l09448
	move.b	d3,0(a3,d2.w)
	tst.b	-$21(a3)
	beq.s	.l09448
	move.b	#$2b,0(a3,d2.w)
.l09448:
	tst.b	-$24(a3)
	bne.s	.l0945e
	clr.w	d5
	bra.s	.l09468
.l09452:
	move.b	-$1e(a3,d1.w),d2
	move.b	-$24(a3),0(a3,d2.w)
	addq.w	#1,d1
.l0945e:
	move.b	-$1e(a3,d1.w),d2
	move.b	(a2)+,0(a3,d2.w)
	addq.w	#1,d1
.l09468:
	dbra	d6,.l0945e
	moveq	#2,d6
	dbra	d5,.l09452
	tst.b	-$26(a3)
	beq.s	.l094a6
	move.b	-$27(a3),d7
	cmpi.b	#$2e,(a2)+
	bne.s	.l09492
.l09482:
	move.b	(a2)+,d3
	beq.s	.l09492
	cmpi.b	#$45,d3
	beq.s	.l09492
	cmpi.b	#$44,d3
	bne.s	.l09498
.l09492:
	subq.l	#1,a2
	move.b	#$30,d3
.l09498:
	move.b	-$1e(a3,d1.w),d2
	addq.w	#1,d1
	move.b	d3,0(a3,d2.w)
	dbra	d7,.l09482
.l094a6:
	move.b	-$25(a3),d3
	beq.s	.l094f8
.l094ac:
	move.b	(a2)+,d0
	cmpi.b	#$45,d0
	beq.s	.l094ba
	cmpi.b	#$44,d0
	bne.s	.l094ac
.l094ba:
	subq.l	#1,a2
	move.b	(a2)+,0(a3,d3.w)
	move.b	-$20(a3),d2
	subq.w	#1,d2
	move.l	a2,d7
.l094c8:
	tst.b	(a2)+
	dbeq	d2,.l094c8
	beq.s	.l094e6
.l094d0:
	clr.w	d0
	move.b	-$1e(a3),d0
	move.b	#$25,0(a3,d0.w)
	rts
.l094de:
	addq.w	#1,d3
	move.b	#$20,0(a3,d3.w)
.l094e6:
	dbra	d2,.l094de
	movea.l	d7,a2
.l094ec:
	addq.w	#1,d3
	move.b	(a2)+,d0
	beq.s	.l094f8
	move.b	d0,0(a3,d3.w)
	bra.s	.l094ec
.l094f8:
	rts

;------------------------------------------------------------------------------
; Matrix: d3 = byte offset of element (d0, d4) (row length at -4(a3)): 6 bytes per element for
; singles ($33a(a5) set), 10 for doubles.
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
	tst.b	mat_type(a5)
	bne.s	.l09518
	add.l	d3,d3
.l09518:
	add.l	(sp)+,d3
	add.l	d3,d3
	move.l	(sp)+,d2
	rts

;------------------------------------------------------------------------------
; Matrix: swaps rows d0 and d5 (columns 0..$a0(a5)-1) and toggles the determinant sign $33d(a5).
; Piece $1ce of the library (needs mod_188, mod_1f4, mod_1ca, mod_1f5, mod_1cb, mod_169, mod_16a, mod_167, mod_168,
; mod_1cd, mod_1c9)
;------------------------------------------------------------------------------
mat_swap_rows:
	movem.l	d0-d6/a4,-(sp)
	moveq	#0,d4
.l09526:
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
	tst.b	mat_type(a5)
	bne.s	.l09560
	move.l	6(a3,d3.l),d6
	move.l	6(a3,a4.l),6(a3,d3.l)
	move.l	d6,6(a3,a4.l)
.l09560:
	addq.w	#1,d4
	cmp.w	mat_size(a5),d4
	bcs.s	.l09526
	movem.l	(sp)+,d0-d6/a4
	not.b	mat_det_neg(a5)
	rts

;------------------------------------------------------------------------------
; DET: d0 must equal d4 (square) else error 5. Copies the matrix (mat_copy_to_temp) and eliminates.
;------------------------------------------------------------------------------
mat_det:
	sf	mat_invert_flag(a5)
	sf	mat_det_neg(a5)
	cmp.w	d0,d4
	bne.w	err_illegal_function_call
	bsr.w	mat_copy_to_temp
	move.l	a3,input_prompt_flag(a5)

;------------------------------------------------------------------------------
; Gaussian elimination on the matrix at $aa(a5) (and the matrix $ae(a5) when inverting, $33c(a5)).
; Singular: Matrix not regular (47) when inverting, else determinant 0. Returns the determinant d0/d4/d1.
;------------------------------------------------------------------------------
mat_gauss:
	movea.l	input_prompt_flag(a5),a3
	clr.w	mat_col(a5)
	clr.w	mat_row(a5)
.l09594:
	move.w	mat_col(a5),d4
	move.w	d4,d0
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	bne.s	.l095da
.l095a4:
	addq.w	#1,d0
	cmp.w	mat_size(a5),d0
	bcs.s	.l095b8
	tst.b	mat_invert_flag(a5)
	bne.w	err_matrix_not_regular
	bra.w	fp_zero_double
.l095b8:
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	beq.s	.l095a4
	move.w	d4,d5
	bsr.w	mat_swap_rows
	tst.b	mat_invert_flag(a5)
	beq.s	.l095da
	move.l	a3,-(sp)
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_swap_rows
	movea.l	(sp)+,a3
.l095da:
	move.w	mat_row(a5),d0
.l095de:
	move.w	mat_col(a5),d4
	cmp.w	d0,d4
	bne.s	.l095f2
	addq.w	#1,d0
	move.w	d0,mat_row(a5)
	cmp.w	mat_size(a5),d0
	bcc.s	.l09642
.l095f2:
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
	bsr.w	mat_div_elem
	bsr.w	mat_eliminate_row
	tst.b	mat_invert_flag(a5)
	beq.s	.l09634
	move.l	a3,-(sp)
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_eliminate_row
	movea.l	(sp)+,a3
.l09634:
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	mat_size(a5),d0
	bcs.s	.l095de
.l09642:
	addq.w	#1,mat_col(a5)
	clr.w	mat_row(a5)
	move.w	mat_col(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.w	.l09594
	clr.w	mat_col(a5)
	clr.w	mat_row(a5)
	clr.w	d0
	clr.w	d4
	tst.b	mat_invert_flag(a5)
	bne.w	mat_inv_normalize
	bsr.w	mat_load_elem
.l0966e:
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	move.w	d4,d0
	cmp.w	mat_size(a5),d0
	bcc.s	.l0969a
	bsr.w	mat_elem_offset
	move.l	2(a3,d3.l),d2
	move.l	6(a3,d3.l),d5
	move.w	0(a3,d3.l),d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	mat_mul_elem
	bra.s	.l0966e
.l0969a:
	movem.l	(sp)+,d0-d1/d4
	tst.b	mat_det_neg(a5)
	beq.s	.l096a8
	eori.w	#$1,d1
.l096a8:
	clr.w	d6
	move.b	mat_type(a5),d6
	rts

;------------------------------------------------------------------------------
; Matrix: multiply (single or double per $33a(a5)).
; Piece $1cb of the library (needs mod_16d, mod_16e)
;------------------------------------------------------------------------------
mat_mul_elem:
	tst.b	mat_type(a5)
	bne.w	fp_mul_single
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Matrix: divide d2/.. by d0/.. (single or double).
;------------------------------------------------------------------------------
mat_div_elem:
	tst.b	mat_type(a5)
	bne.w	fp_div_single
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; Matrix: subtract d2/.. - d0/.. (single or double).
;------------------------------------------------------------------------------
mat_rsub_elem:
	tst.b	mat_type(a5)
	bne.w	fp_rsub_single
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; Matrix: add (single or double).
; Piece $1cc of the library (needs mod_15f, mod_160)
;------------------------------------------------------------------------------
mat_add_elem:
	tst.b	mat_type(a5)
	bne.w	fp_add_single
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Matrix: loads element (d0, d4) into d0/d4/d1.
; Piece $1f5 of the library (needs mod_188)
;------------------------------------------------------------------------------
mat_load_elem:
	bsr.w	mat_elem_offset
	move.l	a3,-(sp)
	adda.l	d3,a3
	move.w	(a3)+,d1
	move.l	(a3)+,d0
	move.l	(a3)+,d4
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Gaussian elimination: row $a2 -= factor * row $b6 (column index $b8(a5)).
;------------------------------------------------------------------------------
mat_eliminate_row:
	movem.l	d0-d5/a4,-(sp)
	move.w	#$0,$b8(a5)
	movem.l	d0-d1/d4,-(sp)
	move.w	$b8(a5),d4
.l09704:
	move.w	mat_col(a5),d0
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	move.w	mat_row(a5),d0
	bsr.w	mat_elem_offset
	movem.l	(sp),d0-d1/d4
	movem.l	d3/a3,-(sp)
	adda.l	a4,a3
	move.w	(a3)+,d3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	bsr.s	mat_mul_elem
	movem.l	(sp),a3-a4
	exg	a4,a3
	adda.l	a4,a3
	move.w	(a3)+,d3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	bsr.s	mat_rsub_elem
	movem.l	(sp)+,a3-a4
	exg	a4,a3
	bsr.w	mat_store_elem
	addq.w	#1,$b8(a5)
	move.w	$b8(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.s	.l09704
	addq.l	#8,sp
	addq.l	#4,sp
	movem.l	(sp)+,d0-d5/a4
	rts

;------------------------------------------------------------------------------
; Matrix inversion: divides the rows of the result matrix $ae(a5) by their pivots.
;------------------------------------------------------------------------------
mat_inv_normalize:
	move.w	d0,d4
	bsr.s	mat_load_elem
	move.w	#$2,d3
	move.l	#$80000000,d2
	moveq	#0,d5
	bsr.w	mat_div_elem
	move.l	a3,-(sp)
	movea.l	mat_inverse(a5),a3
	bsr.s	mat_row_op
	movea.l	(sp)+,a3
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	mat_size(a5),d0
	bcs.s	mat_inv_normalize
	rts

;------------------------------------------------------------------------------
; Matrix: multiplies (or adds when $33b(a5) is set) d0/d4/d1 into every element of row $a2(a5).
; Piece $1c9 of the library (needs mod_1f5, mod_1cb, mod_1cc, mod_1cd)
;------------------------------------------------------------------------------
mat_row_op:
	movem.l	d0-d1/d4,-(sp)
	clr.w	$b8(a5)
	move.w	$b8(a5),d4

;------------------------------------------------------------------------------
; Loop of mat_row_op over the columns.
;------------------------------------------------------------------------------
mat_row_op_loop:
	move.w	mat_row(a5),d0
	bsr.w	mat_load_elem
	move.l	d3,d7
	movem.l	(sp),d2-d3/d5
	move.l	d7,-(sp)
	pea	mat_row_op_store(pc)
	tst.b	mat_flag(a5)
	beq.w	mat_mul_elem
	bra.w	mat_add_elem

;------------------------------------------------------------------------------
; mat_row_op: stores the result element and goes on.
;------------------------------------------------------------------------------
mat_row_op_store:
	movea.l	(sp)+,a4
	bsr.s	mat_store_elem
	addq.w	#1,$b8(a5)
	move.w	$b8(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.s	mat_row_op_loop
	movem.l	(sp)+,d0-d1/d4
	rts

;------------------------------------------------------------------------------
; Matrix: stores d0/d4/d1 at a3+a4 (no d4 for singles).
; Piece $1cd of the library
;------------------------------------------------------------------------------
mat_store_elem:
	move.l	a3,-(sp)
	adda.l	a4,a3
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	tst.b	mat_type(a5)
	bne.s	.l097dc
	move.l	d4,(a3)+
.l097dc:
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Raises error 47: Matrix not regular.
; Piece $1f4 of the library (needs rt_input_channel)
;------------------------------------------------------------------------------
err_matrix_not_regular:
	moveq	#47,d0                          ; Matrix not regular
	bra.w	jt_1468

;------------------------------------------------------------------------------
; Copies the matrix at a3 (d3 bytes + 6-byte header) into string-temporary space; a3 = the copy.
;------------------------------------------------------------------------------
mat_copy_to_temp:
	move.l	d3,d1
	addi.l	#$e,d1
	bsr.w	str_alloc_long
	movea.l	d0,a0
	subq.l	#6,a3
	lsr.l	#1,d1
.l097f8:
	move.w	(a3)+,(a0)+
	subq.l	#1,d1
	bne.s	.l097f8
	movea.l	d0,a3
	addq.l	#6,a3
	rts

;------------------------------------------------------------------------------
; Copies min(d3, d2) bytes (words) from a2 to a3.
;------------------------------------------------------------------------------
mat_copy_data:
	movea.l	a3,a0
	move.l	d3,d0
	cmp.l	d2,d0
	bcs.s	.l0980e
	move.l	d2,d0
.l0980e:
	lsr.l	#1,d0
.l09810:
	move.w	(a2)+,(a0)+
	subq.l	#1,d0
	bne.s	.l09810
	rts
	dc.w	$0000

text_end:

; The tables CUTLIB cuts the library with (as BASLIB.REQ and BASLIB.REL are for the 2.x and 3.x
; libraries): a header, the pieces each piece needs, and a piece number for each word of the text.
cutlib_tables:
	dc.w	req-cutlib_tables		; the header's length
	dc.l	$350				; (twice the number of pieces)
	dc.l	req_end-req			; the length of the needs lists
	dc.l	rel_end-rel			; the length of the piece numbers (the text's)
req:
	dc.w	$ffff				; rt_between_statements_events
	dc.w	$ffff				; rt_event_hook_template
	dc.w	$ffff				; rt_between_statements
	dc.w	$0158,$ffff			; rt_clear: needs mod_158
	dc.w	$0158,$ffff			; rt_end: needs mod_158
	dc.w	$0159,$ffff			; rt_double_to_long: needs mod_159
	dc.w	$ffff				; rt_single_to_long
	dc.w	$ffff				; rt_double_to_single
	dc.w	$0026,$0016,$ffff		; rt_long_to_single: needs rt_double_div, rt_double_add
	dc.w	$0026,$0017,$ffff		; rt_repeat: needs rt_double_div, rt_string_concat
	dc.w	$0026,$0018,$ffff		; rt_print_long: needs rt_double_div, rt_print_string
	dc.w	$ffff				; rt_print_long_comma
	dc.w	$ffff				; rt_print_long_newline
	dc.w	$015a,$ffff			; rt_asc: needs mod_15a
	dc.w	$015a,$ffff			; rt_data: needs mod_15a
	dc.w	$015b,$ffff			; rt_bitblt_screen_to_mem: needs mod_15b
	dc.w	$015c,$ffff			; rt_bitblt_mem_to_screen: needs mod_15c
	dc.w	$015e,$ffff			; rt_double_inc: needs mod_15e
	dc.w	$015d,$ffff			; rt_double_dec: needs mod_15d
	dc.w	$015f,$ffff			; rt_single_inc: needs mod_15f
	dc.w	$0160,$ffff			; rt_single_dec: needs mod_160
	dc.w	$0161,$0162,$ffff		; rt_single_add: needs mod_161, mod_162
	dc.w	$0163,$ffff			; rt_double_add: needs mod_163
	dc.w	$0016,$0164,$ffff		; rt_string_concat: needs rt_double_add, mod_164
	dc.w	$0016,$0165,$ffff		; rt_print_string: needs rt_double_add, mod_165
	dc.w	$ffff				; rt_print_string_comma
	dc.w	$01e7,$ffff			; rt_print_string_newline: needs mod_1e7
	dc.w	$0028,$0016,$ffff		; rt_string_constant: needs rt_str_long, rt_double_add
	dc.w	$0028,$0017,$ffff		; rt_dim: needs rt_str_long, rt_string_concat
	dc.w	$0028,$0018,$ffff		; rt_print_double: needs rt_str_long, rt_print_string
	dc.w	$0027,$0016,$ffff		; rt_print_double_comma: needs rt_print_char, rt_double_add
	dc.w	$0027,$0017,$ffff		; rt_print_double_newline: needs rt_print_char, rt_string_concat
	dc.w	$0027,$0018,$ffff		; rt_print_single: needs rt_print_char, rt_print_string
	dc.w	$0167,$ffff			; rt_print_single_comma: needs mod_167
	dc.w	$0168,$ffff			; rt_print_single_newline: needs mod_168
	dc.w	$0169,$ffff			; rt_single_sub: needs mod_169
	dc.w	$016a,$ffff			; rt_double_sub: needs mod_16a
	dc.w	$0166,$ffff			; rt_single_div: needs mod_166
	dc.w	$0162,$018b,$ffff		; rt_double_div: needs mod_162, mod_18b
	dc.w	$0162,$016b,$ffff		; rt_print_char: needs mod_162, mod_16b
	dc.w	$0162,$016b,$ffff		; rt_str_long: needs mod_162, mod_16b
	dc.w	$016d,$ffff			; rt_str_single: needs mod_16d
	dc.w	$016e,$ffff			; rt_str_double: needs mod_16e
	dc.w	$016f,$ffff			; rt_single_mul: needs mod_16f
	dc.w	$0170,$ffff			; rt_double_mul: needs mod_170
	dc.w	$ffff				; rt_int_single
	dc.w	$0169,$0171,$016d,$0167,$ffff	; rt_int_double: needs mod_169, mod_171, mod_16d, mod_167
	dc.w	$016a,$0172,$016e,$0168,$ffff	; rt_long_intdiv: needs mod_16a, mod_172, mod_16e, mod_168
	dc.w	$ffff				; rt_single_mod
	dc.w	$0161,$0162,$ffff		; rt_double_mod: needs mod_161, mod_162
	dc.w	$0173,$0174,$ffff		; rt_long_mod: needs mod_173, mod_174
	dc.w	$0175,$ffff			; rt_string_times: needs mod_175
	dc.w	$0175,$ffff			; rt_string_assign: needs mod_175
	dc.w	$0177,$01c5,$01c6,$ffff		; rt_single_compare: needs mod_177, mod_1c5, mod_1c6
	dc.w	$014c,$014d,$014e,$014f,$00c3,$0176,$01c6,$01e8,$0173,$0161,$0174,$ffff ; rt_double_compare: needs mod_14c, mod_14d, mod_14e, mod_14f, rt_mouseoff, mod_176, mod_1c6, mod_1e8, mod_173, mod_161, mod_174
	dc.w	$0177,$01c5,$01c6,$ffff		; rt_print_channel: needs mod_177, mod_1c5, mod_1c6
	dc.w	$0178,$0016,$000a,$01e8,$0002,$ffff ; rt_input_channel: needs mod_178, rt_double_add, rt_print_long, mod_1e8, rt_between_statements
	dc.w	$0162,$ffff			; rt_cmd: needs mod_162
	dc.w	$0144,$ffff			; rt_error: needs mod_144
	dc.w	$0144,$ffff			; rt_string_var_value: needs mod_144
	dc.w	$0144,$ffff			; rt_def_sprite_word0: needs mod_144
	dc.w	$ffff				; rt_def_sprite_buffer
	dc.w	$0157,$ffff			; rt_def_sprite_word_e: needs mod_157
	dc.w	$0157,$ffff			; rt_def_usr: needs mod_157
	dc.w	$ffff				; rt_using
	dc.w	$0043,$0071,$0003,$ffff		; rt_print_using: needs rt_input_long, rt_inkey, rt_clear
	dc.w	$0043,$0071,$ffff		; rt_print_using_end: needs rt_input_long, rt_inkey
	dc.w	$0166,$017a,$017b,$0165,$ffff	; rt_input_long: needs mod_166, mod_17a, mod_17b, mod_165
	dc.w	$ffff				; rt_input_double
	dc.w	$017b,$0032,$0044,$ffff		; rt_input_item: needs mod_17b, rt_long_mod, rt_input_double
	dc.w	$ffff				; rt_input_end
	dc.w	$0042,$0005,$ffff		; rt_input_using: needs rt_print_using_end, rt_double_to_long
	dc.w	$ffff				; rt_line_input
	dc.w	$0173,$0180,$0181,$0001,$0154,$01f8,$00c2,$0182,$014f,$0183,$01e5,$004a,$ffff ; rt_input_single: needs mod_173, mod_180, mod_181, rt_event_hook_template, mod_154, mod_1f8, rt_mouseon, mod_182, mod_14f, mod_183, mod_1e5, rt_close
	dc.w	$0184,$ffff			; rt_close: needs mod_184
	dc.w	$0184,$ffff			; rt_chain: needs mod_184
	dc.w	$0142,$ffff			; rt_goto_line: needs mod_142
	dc.w	$ffff				; rt_find_label
	dc.w	$ffff				; rt_key
	dc.w	$0185,$ffff			; rt_deg_rad: needs mod_185
	dc.w	$0186,$ffff			; rt_string_compare: needs mod_186
	dc.w	$ffff				; rt_single_pow
	dc.w	$0162,$ffff			; rt_double_pow: needs mod_162
	dc.w	$0187,$0188,$01ce,$ffff		; rt_on_error_goto: needs mod_187, mod_188, mod_1ce
	dc.w	$017e,$ffff			; rt_print_at: needs mod_17e
	dc.w	$017f,$ffff			; rt_det: needs mod_17f
	dc.w	$0162,$ffff			; rt_upper: needs mod_162
	dc.w	$015a,$0187,$ffff		; rt_lower: needs mod_15a, mod_187
	dc.w	$015a,$ffff			; rt_mirror: needs mod_15a
	dc.w	$01f9,$ffff			; rt_bitblt_convert: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_bitblt_screen_to_screen: needs mod_1f9
	dc.w	$ffff				; rt_csrlin
	dc.w	$ffff				; rt_pos
	dc.w	$ffff				; rt_err
	dc.w	$0156,$00c2,$ffff		; rt_erl: needs mod_156, rt_mouseon
	dc.w	$0156,$ffff			; rt_err_str: needs mod_156
	dc.w	$0153,$ffff			; rt_memory: needs mod_153
	dc.w	$0153,$ffff			; rt_memory_string: needs mod_153
	dc.w	$0153,$ffff			; rt_mousex: needs mod_153
	dc.w	$00c2,$0162,$0189,$ffff		; rt_mousey: needs rt_mouseon, mod_162, mod_189
	dc.w	$00c2,$0162,$0189,$ffff		; rt_mousebut: needs rt_mouseon, mod_162, mod_189
	dc.w	$014c,$014d,$014e,$ffff		; rt_time: needs mod_14c, mod_14d, mod_14e
	dc.w	$014c,$014d,$00c2,$018a,$ffff	; rt_date: needs mod_14c, mod_14d, rt_mouseon, mod_18a
	dc.w	$014c,$014d,$00c2,$018a,$ffff	; rt_eof: needs mod_14c, mod_14d, rt_mouseon, mod_18a
	dc.w	$0162,$018b,$ffff		; rt_lof: needs mod_162, mod_18b
	dc.w	$0162,$018b,$ffff		; rt_loc: needs mod_162, mod_18b
	dc.w	$0162,$018b,$ffff		; rt_hex: needs mod_162, mod_18b
	dc.w	$00c2,$0173,$ffff		; rt_oct: needs rt_mouseon, mod_173
	dc.w	$ffff				; rt_bin
	dc.w	$0038,$ffff			; rt_fre: needs rt_input_channel
	dc.w	$0162,$01e8,$ffff		; rt_lpos: needs mod_162, mod_1e8
	dc.w	$01f6,$01e8,$0162,$ffff		; rt_usr: needs mod_1f6, mod_1e8, mod_162
	dc.w	$0162,$ffff			; rt_input_chars: needs mod_162
	dc.w	$01ca,$018c,$ffff		; rt_inkey: needs mod_1ca, mod_18c
	dc.w	$0162,$ffff			; rt_chr: needs mod_162
	dc.w	$ffff				; rt_val
	dc.w	$01f9,$ffff			; rt_string_fill: needs mod_1f9
	dc.w	$0072,$ffff			; rt_instr: needs rt_chr
	dc.w	$0179,$01f9,$ffff		; rt_point: needs mod_179, mod_1f9
	dc.w	$0180,$0181,$0183,$0001,$0154,$0002,$ffff ; rt_space: needs mod_180, mod_181, mod_183, rt_event_hook_template, mod_154, rt_between_statements
	dc.w	$018d,$ffff			; rt_tab: needs mod_18d
	dc.w	$018e,$ffff			; rt_run_file: needs mod_18e
	dc.w	$018f,$ffff			; rt_exp_double: needs mod_18f
	dc.w	$0190,$ffff			; rt_exp_single: needs mod_190
	dc.w	$0191,$ffff			; rt_ln_double: needs mod_191
	dc.w	$0192,$ffff			; rt_ln_single: needs mod_192
	dc.w	$0193,$ffff			; rt_log_double: needs mod_193
	dc.w	$0194,$ffff			; rt_log_single: needs mod_194
	dc.w	$00e3,$ffff			; rt_sqr_double: needs rt_on_timer_gosub
	dc.w	$ffff				; rt_sqr_single
	dc.w	$0195,$ffff			; rt_mat_scalar_add: needs mod_195
	dc.w	$0195,$ffff			; rt_mat_copy: needs mod_195
	dc.w	$0172,$ffff			; rt_fact_double: needs mod_172
	dc.w	$0171,$ffff			; rt_fact_single: needs mod_171
	dc.w	$0172,$0168,$ffff		; rt_fix_double: needs mod_172, mod_168
	dc.w	$0171,$0167,$ffff		; rt_fix_single: needs mod_171, mod_167
	dc.w	$0162,$ffff			; rt_frac_double: needs mod_162
	dc.w	$0196,$ffff			; rt_frac_single: needs mod_196
	dc.w	$0162,$ffff			; rt_mkd: needs mod_162
	dc.w	$0196,$ffff			; rt_cvd: needs mod_196
	dc.w	$0162,$ffff			; rt_mks: needs mod_162
	dc.w	$0196,$ffff			; rt_cvs: needs mod_196
	dc.w	$0162,$ffff			; rt_mkil: needs mod_162
	dc.w	$0196,$ffff			; rt_cvil: needs mod_196
	dc.w	$0006,$0197,$ffff		; rt_mki: needs rt_single_to_long, mod_197
	dc.w	$ffff				; rt_cvi
	dc.w	$015b,$01fe,$ffff		; rt_rnd: needs mod_15b, mod_1fe
	dc.w	$015e,$01fe,$ffff		; rt_case_string: needs mod_15e, mod_1fe
	dc.w	$0187,$0188,$01cc,$01cd,$00e4,$ffff ; rt_next_double: needs mod_187, mod_188, mod_1cc, mod_1cd, rt_mat_identity
	dc.w	$0094,$ffff			; rt_next_single: needs rt_next_double
	dc.w	$019c,$0198,$ffff		; rt_mat_add: needs mod_19c, mod_198
	dc.w	$01a4,$01a0,$ffff		; rt_mat_sub: needs mod_1a4, mod_1a0
	dc.w	$019c,$0199,$ffff		; rt_sin_double: needs mod_19c, mod_199
	dc.w	$01a4,$01a1,$ffff		; rt_sin_single: needs mod_1a4, mod_1a1
	dc.w	$019c,$019a,$ffff		; rt_cos_double: needs mod_19c, mod_19a
	dc.w	$01a4,$01a2,$ffff		; rt_cos_single: needs mod_1a4, mod_1a2
	dc.w	$019c,$019b,$ffff		; rt_tan_double: needs mod_19c, mod_19b
	dc.w	$01a4,$01a3,$ffff		; rt_tan_single: needs mod_1a4, mod_1a3
	dc.w	$01a8,$01ac,$ffff		; rt_cot_double: needs mod_1a8, mod_1ac
	dc.w	$01a9,$01ad,$ffff		; rt_cot_single: needs mod_1a9, mod_1ad
	dc.w	$01aa,$01ac,$ffff		; rt_arcsin_double: needs mod_1aa, mod_1ac
	dc.w	$01ab,$01ad,$ffff		; rt_arcsin_single: needs mod_1ab, mod_1ad
	dc.w	$01ae,$01ac,$ffff		; rt_arccos_double: needs mod_1ae, mod_1ac
	dc.w	$01af,$01ad,$ffff		; rt_arccos_single: needs mod_1af, mod_1ad
	dc.w	$01b0,$01ac,$ffff		; rt_atn_double: needs mod_1b0, mod_1ac
	dc.w	$01b1,$01ad,$ffff		; rt_atn_single: needs mod_1b1, mod_1ad
	dc.w	$01b2,$ffff			; rt_arccot_double: needs mod_1b2
	dc.w	$01b3,$ffff			; rt_arccot_single: needs mod_1b3
	dc.w	$01b4,$ffff			; rt_sinh_double: needs mod_1b4
	dc.w	$01b5,$ffff			; rt_sinh_single: needs mod_1b5
	dc.w	$01b6,$ffff			; rt_cosh_double: needs mod_1b6
	dc.w	$01b7,$ffff			; rt_cosh_single: needs mod_1b7
	dc.w	$01b8,$ffff			; rt_tanh_double: needs mod_1b8
	dc.w	$01b9,$ffff			; rt_tanh_single: needs mod_1b9
	dc.w	$01ba,$ffff			; rt_coth_double: needs mod_1ba
	dc.w	$01bb,$ffff			; rt_coth_single: needs mod_1bb
	dc.w	$01bc,$ffff			; rt_sech_double: needs mod_1bc
	dc.w	$01bd,$ffff			; rt_sech_single: needs mod_1bd
	dc.w	$01be,$ffff			; rt_cosech_double: needs mod_1be
	dc.w	$01bf,$ffff			; rt_cosech_single: needs mod_1bf
	dc.w	$01c0,$ffff			; rt_arsinh_double: needs mod_1c0
	dc.w	$01c1,$ffff			; rt_arsinh_single: needs mod_1c1
	dc.w	$019c,$019d,$ffff		; rt_artanh_double: needs mod_19c, mod_19d
	dc.w	$01a4,$01a5,$ffff		; rt_artanh_single: needs mod_1a4, mod_1a5
	dc.w	$019c,$019e,$ffff		; rt_arcoth_double: needs mod_19c, mod_19e
	dc.w	$01a4,$01a6,$ffff		; rt_arcoth_single: needs mod_1a4, mod_1a6
	dc.w	$019c,$019f,$ffff		; rt_sec_double: needs mod_19c, mod_19f
	dc.w	$01a4,$01a7,$ffff		; rt_sec_single: needs mod_1a4, mod_1a7
	dc.w	$01c2,$ffff			; rt_cosec_double: needs mod_1c2
	dc.w	$0187,$0188,$01ce,$00e6,$00e4,$ffff ; rt_cosec_single: needs mod_187, mod_188, mod_1ce, rt_mat_mul, rt_mat_identity
	dc.w	$0154,$ffff			; rt_mode_lprint: needs mod_154
	dc.w	$00dc,$ffff			; rt_mat_div: needs rt_sprite_data
	dc.w	$0153,$0150,$ffff		; rt_clear_mem: needs mod_153, mod_150
	dc.w	$0153,$ffff			; rt_read: needs mod_153
	dc.w	$0153,$0155,$01c3,$ffff		; rt_mouseon: needs mod_153, mod_155, mod_1c3
	dc.w	$01c3,$ffff			; rt_mouseoff: needs mod_1c3
	dc.w	$01c3,$ffff			; rt_gemdos: needs mod_1c3
	dc.w	$0161,$0187,$01c4,$0032,$ffff	; rt_bios: needs mod_161, mod_187, mod_1c4, rt_long_mod
	dc.w	$0048,$00c2,$0182,$01e7,$0173,$0161,$0038,$01ec,$0181,$01ee,$ffff ; rt_xbios: needs rt_line_input, rt_mouseon, mod_182, mod_1e7, mod_173, mod_161, rt_input_channel, mod_1ec, mod_181, mod_1ee
	dc.w	$ffff				; rt_fileselect
	dc.w	$0032,$ffff			; rt_open: needs rt_long_mod
	dc.w	$ffff				; rt_field_channel
	dc.w	$014c,$00c2,$0182,$00c6,$014d,$0187,$ffff ; rt_field_item: needs mod_14c, rt_mouseon, mod_182, rt_xbios, mod_14d, mod_187
	dc.w	$014c,$00ca,$01fb,$ffff		; rt_field_skip: needs mod_14c, rt_field_item, mod_1fb
	dc.w	$01ed,$0181,$00c2,$0182,$0183,$ffff ; rt_get_record: needs mod_1ed, mod_181, rt_mouseon, mod_182, mod_183
	dc.w	$01ed,$01ee,$01fb,$0182,$0183,$ffff ; rt_put_record: needs mod_1ed, mod_1ee, mod_1fb, mod_182, mod_183
	dc.w	$ffff				; rt_bload
	dc.w	$01c7,$ffff			; rt_bsave: needs mod_1c7
	dc.w	$01c7,$ffff			; rt_screen: needs mod_1c7
	dc.w	$01c7,$ffff			; rt_sort_asc: needs mod_1c7
	dc.w	$01c7,$ffff			; rt_sort_desc: needs mod_1c7
	dc.w	$01ed,$00c2,$0182,$ffff		; rt_sort_asc_to: needs mod_1ed, rt_mouseon, mod_182
	dc.w	$0173,$01c8,$0187,$01d2,$ffff	; rt_sort_desc_to: needs mod_173, mod_1c8, mod_187, mod_1d2
	dc.w	$ffff				; rt_kill
	dc.w	$ffff				; rt_copy
	dc.w	$01ef,$ffff			; rt_lset: needs mod_1ef
	dc.w	$01ef,$ffff			; rt_rset: needs mod_1ef
	dc.w	$0144,$ffff			; rt_line_color: needs mod_144
	dc.w	$0144,$ffff			; rt_line_style: needs mod_144
	dc.w	$0144,$ffff			; rt_sprite_pos: needs mod_144
	dc.w	$ffff				; rt_sprite_data
	dc.w	$01c8,$00c2,$0182,$0163,$0026,$0018,$ffff ; rt_sprite_colors: needs mod_1c8, rt_mouseon, mod_182, mod_163, rt_double_div, rt_print_string
	dc.w	$0149,$0142,$ffff		; rt_restore: needs mod_149, mod_142
	dc.w	$0149,$ffff			; rt_files: needs mod_149
	dc.w	$0149,$0153,$0147,$ffff		; rt_on_help_gosub: needs mod_149, mod_153, mod_147
	dc.w	$0147,$016d,$0004,$ffff		; rt_on_key_gosub: needs mod_147, mod_16d, rt_end
	dc.w	$0187,$0188,$00e5,$ffff		; rt_on_mousebut_gosub: needs mod_187, mod_188, rt_mat_scalar_mul
	dc.w	$0187,$01c9,$ffff		; rt_on_timer_gosub: needs mod_187, mod_1c9
	dc.w	$0187,$01ca,$0188,$01cb,$01cc,$01cd,$ffff ; rt_mat_identity: needs mod_187, mod_1ca, mod_188, mod_1cb, mod_1cc, mod_1cd
	dc.w	$ffff				; rt_mat_scalar_mul
	dc.w	$0188,$00e2,$0187,$01ce,$ffff	; rt_mat_mul: needs mod_188, rt_on_mousebut_gosub, mod_187, mod_1ce
	dc.w	$0038,$0178,$ffff		; rt_mat_clear: needs rt_input_channel, mod_178
	dc.w	$01c2,$ffff			; rt_mat_inv: needs mod_1c2
	dc.w	$01ef,$ffff			; rt_resume: needs mod_1ef
	dc.w	$017c,$0179,$ffff		; rt_mode_date: needs mod_17c, mod_179
	dc.w	$ffff				; rt_mode_write
	dc.w	$01eb,$0151,$0150,$ffff		; rt_locate: needs mod_1eb, mod_151, mod_150
	dc.w	$01eb,$0150,$ffff		; rt_ipl: needs mod_1eb, mod_150
	dc.w	$0187,$01cf,$00c2,$ffff		; rt_vdi_call: needs mod_187, mod_1cf, rt_mouseon
	dc.w	$0187,$01cf,$00c2,$ffff		; rt_aes_call: needs mod_187, mod_1cf, rt_mouseon
	dc.w	$ffff				; rt_time_set
	dc.w	$01d0,$ffff			; rt_date_set: needs mod_1d0
	dc.w	$01d0,$ffff			; rt_mid_assign: needs mod_1d0
	dc.w	$01f9,$ffff			; rt_draw: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_draw_to: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_box: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_pbox: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_rbox: needs mod_1f9
	dc.w	$00f9,$ffff			; rt_prbox: needs rt_clip_set
	dc.w	$01f9,$ffff			; rt_clip_set: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_circle: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_circle_arc: needs mod_1f9
	dc.w	$00fd,$ffff			; rt_pcircle: needs rt_pcircle_pie
	dc.w	$01f9,$ffff			; rt_pcircle_pie: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_ellipse: needs mod_1f9
	dc.w	$01f9,$ffff			; rt_ellipse_arc: needs mod_1f9
	dc.w	$01ef,$ffff			; rt_pellipse: needs mod_1ef
	dc.w	$01ef,$01f9,$ffff		; rt_pellipse_pie: needs mod_1ef, mod_1f9
	dc.w	$01ef,$ffff			; rt_text_color: needs mod_1ef
	dc.w	$01d1,$01f9,$ffff		; rt_text_height: needs mod_1d1, mod_1f9
	dc.w	$01d1,$01f9,$ffff		; rt_text_style: needs mod_1d1, mod_1f9
	dc.w	$01ef,$ffff			; rt_text: needs mod_1ef
	dc.w	$01f9,$01ef,$ffff		; rt_text_justified: needs mod_1f9, mod_1ef
	dc.w	$01f9,$ffff			; rt_fill_color: needs mod_1f9
	dc.w	$00c2,$ffff			; rt_fill_style: needs rt_mouseon
	dc.w	$0187,$0032,$ffff		; rt_fill: needs mod_187, rt_long_mod
	dc.w	$0173,$01c8,$01d2,$ffff		; rt_fre_block: needs mod_173, mod_1c8, mod_1d2
	dc.w	$01c8,$0187,$00c2,$0182,$ffff	; rt_common: needs mod_1c8, mod_187, rt_mouseon, mod_182
	dc.w	$00f7,$ffff			; rt_backup: needs rt_rbox
	dc.w	$01ed,$00c2,$ffff		; rt_name_as: needs mod_1ed, rt_mouseon
	dc.w	$01ed,$00c2,$0182,$ffff		; rt_clip_off: needs mod_1ed, rt_mouseon, mod_182
	dc.w	$01ed,$00c2,$0182,$ffff		; rt_chdir: needs mod_1ed, rt_mouseon, mod_182
	dc.w	$01c4,$ffff			; rt_mkdir: needs mod_1c4
	dc.w	$ffff				; rt_rmdir
	dc.w	$00c4,$ffff			; rt_form_alert: needs rt_gemdos
	dc.w	$ffff				; rt_hcopy_text
	dc.w	$017c,$ffff			; rt_hcopy: needs mod_17c
	dc.w	$0029,$0004,$0000,$ffff		; rt_wvbl: needs rt_str_single, rt_end, rt_between_statements_events
	dc.w	$01d3,$ffff			; rt_cls: needs mod_1d3
	dc.w	$01d3,$ffff			; rt_wait: needs mod_1d3
	dc.w	$ffff				; rt_tune
	dc.w	$016c,$ffff			; rt_volume: needs mod_16c
	dc.w	$ffff				; rt_volume_envelope
	dc.w	$01ef,$ffff			; rt_noise: needs mod_1ef
	dc.w	$ffff				; rt_mid
	dc.w	$ffff				; rt_text_rotation
	dc.w	$ffff				; rt_fill_pattern
	dc.w	$ffff				; rt_line_pattern
	dc.w	$01ed,$0154,$00c2,$ffff		; rt_line_width: needs mod_1ed, mod_154, rt_mouseon
	dc.w	$014c,$014d,$0182,$ffff		; rt_ndc_window: needs mod_14c, mod_14d, mod_182
	dc.w	$014c,$014d,$0182,$014f,$ffff	; rt_exec: needs mod_14c, mod_14d, mod_182, mod_14f
	dc.w	$014c,$014d,$0182,$01f3,$ffff	; rt_seek: needs mod_14c, mod_14d, mod_182, mod_1f3
	dc.w	$ffff				; rt_get_block
	dc.w	$ffff				; rt_put_block
	dc.w	$ffff				; rt_polygon
	dc.w	$ffff				; rt_ppolygon
	dc.w	$ffff				; rt_outline
	dc.w	$ffff				; rt_unused_1824
	dc.w	$ffff				; rt_inline
	dc.w	$ffff				; rt_ndc_off
	dc.w	$ffff				; rt_unused_1830
	dc.w	$ffff				; mod_12d
	dc.w	$ffff				; mod_12e
	dc.w	$ffff				; mod_12f
	dc.w	$ffff				; mod_130
	dc.w	$ffff				; mod_131
	dc.w	$ffff				; mod_132
	dc.w	$ffff				; mod_133
	dc.w	$ffff				; mod_134
	dc.w	$ffff				; mod_135
	dc.w	$ffff				; mod_136
	dc.w	$ffff				; mod_137
	dc.w	$ffff				; mod_138
	dc.w	$ffff				; mod_139
	dc.w	$ffff				; mod_13a
	dc.w	$ffff				; mod_13b
	dc.w	$ffff				; mod_13c
	dc.w	$ffff				; mod_13d
	dc.w	$ffff				; mod_13e
	dc.w	$00c2,$ffff			; mod_13f: needs rt_mouseon
	dc.w	$0149,$00c3,$01e6,$010c,$017c,$00c2,$01f9,$00f7,$01fc,$01ea,$01f7,$ffff ; mod_140: needs mod_149, rt_mouseoff, mod_1e6, rt_backup, mod_17c, rt_mouseon, mod_1f9, rt_rbox, mod_1fc, mod_1ea, mod_1f7
	dc.w	$0038,$0148,$ffff		; mod_141: needs rt_input_channel, mod_148
	dc.w	$0155,$ffff			; mod_142: needs mod_155
	dc.w	$0152,$ffff			; mod_143: needs mod_152
	dc.w	$0143,$ffff			; mod_144: needs mod_143
	dc.w	$0155,$ffff			; mod_145: needs mod_155
	dc.w	$01d5,$ffff			; mod_146: needs mod_1d5
	dc.w	$014a,$0148,$0155,$ffff		; mod_147: needs mod_14a, mod_148, mod_155
	dc.w	$ffff				; mod_148
	dc.w	$0148,$0038,$0155,$ffff		; mod_149: needs mod_148, rt_input_channel, mod_155
	dc.w	$ffff				; mod_14a
	dc.w	$01e9,$ffff			; mod_14b: needs mod_1e9
	dc.w	$01fc,$ffff			; mod_14c: needs mod_1fc
	dc.w	$01fc,$ffff			; mod_14d: needs mod_1fc
	dc.w	$00c2,$0182,$ffff		; mod_14e: needs rt_mouseon, mod_182
	dc.w	$0038,$ffff			; mod_14f: needs rt_input_channel
	dc.w	$01c4,$ffff			; mod_150: needs mod_1c4
	dc.w	$01e5,$01f8,$ffff		; mod_151: needs mod_1e5, mod_1f8
	dc.w	$ffff				; mod_152
	dc.w	$0152,$ffff			; mod_153: needs mod_152
	dc.w	$ffff				; mod_154
	dc.w	$ffff				; mod_155
	dc.w	$00c2,$0174,$ffff		; mod_156: needs rt_mouseon, mod_174
	dc.w	$0006,$0027,$0119,$0162,$0040,$003e,$0161,$017d,$ffff ; mod_157: needs rt_single_to_long, rt_print_char, rt_volume, mod_162, rt_using, rt_def_sprite_word_e, mod_161, mod_17d
	dc.w	$0159,$ffff			; mod_158: needs mod_159
	dc.w	$01fc,$ffff			; mod_159: needs mod_1fc
	dc.w	$01f9,$ffff			; mod_15a: needs mod_1f9
	dc.w	$0160,$ffff			; mod_15b: needs mod_160
	dc.w	$0168,$ffff			; mod_15c: needs mod_168
	dc.w	$0167,$ffff			; mod_15d: needs mod_167
	dc.w	$015f,$ffff			; mod_15e: needs mod_15f
	dc.w	$01d4,$01d5,$0159,$ffff		; mod_15f: needs mod_1d4, mod_1d5, mod_159
	dc.w	$0159,$01ca,$ffff		; mod_160: needs mod_159, mod_1ca
	dc.w	$01fc,$ffff			; mod_161: needs mod_1fc
	dc.w	$0173,$0174,$ffff		; mod_162: needs mod_173, mod_174
	dc.w	$0164,$ffff			; mod_163: needs mod_164
	dc.w	$0166,$ffff			; mod_164: needs mod_166
	dc.w	$0166,$ffff			; mod_165: needs mod_166
	dc.w	$0179,$ffff			; mod_166: needs mod_179
	dc.w	$015f,$ffff			; mod_167: needs mod_15f
	dc.w	$0160,$ffff			; mod_168: needs mod_160
	dc.w	$01f0,$0159,$01d7,$ffff		; mod_169: needs mod_1f0, mod_159, mod_1d7
	dc.w	$01d7,$01f0,$0159,$ffff		; mod_16a: needs mod_1d7, mod_1f0, mod_159
	dc.w	$01d9,$016d,$01da,$01db,$016a,$016e,$01d8,$0160,$015f,$ffff ; mod_16b: needs mod_1d9, mod_16d, mod_1da, mod_1db, mod_16a, mod_16e, mod_1d8, mod_160, mod_15f
	dc.w	$ffff				; mod_16c
	dc.w	$01d6,$01d5,$0159,$ffff		; mod_16d: needs mod_1d6, mod_1d5, mod_159
	dc.w	$01d6,$01ca,$0159,$ffff		; mod_16e: needs mod_1d6, mod_1ca, mod_159
	dc.w	$01d5,$0159,$ffff		; mod_16f: needs mod_1d5, mod_159
	dc.w	$ffff				; mod_170
	dc.w	$01d5,$01fd,$ffff		; mod_171: needs mod_1d5, mod_1fd
	dc.w	$01ca,$01fd,$ffff		; mod_172: needs mod_1ca, mod_1fd
	dc.w	$ffff				; mod_173
	dc.w	$01fc,$ffff			; mod_174: needs mod_1fc
	dc.w	$ffff				; mod_175
	dc.w	$014c,$ffff			; mod_176: needs mod_14c
	dc.w	$0176,$014d,$ffff		; mod_177: needs mod_176, mod_14d
	dc.w	$ffff				; mod_178
	dc.w	$ffff				; mod_179
	dc.w	$0179,$ffff			; mod_17a: needs mod_179
	dc.w	$014a,$017c,$01e8,$01ff,$017d,$017e,$017f,$0179,$ffff ; mod_17b: needs mod_14a, mod_17c, mod_1e8, mod_1ff, mod_17d, mod_17e, mod_17f, mod_179
	dc.w	$ffff				; mod_17c
	dc.w	$01fc,$ffff			; mod_17d: needs mod_1fc
	dc.w	$ffff				; mod_17e
	dc.w	$ffff				; mod_17f
	dc.w	$0161,$ffff			; mod_180: needs mod_161
	dc.w	$00c2,$0182,$ffff		; mod_181: needs rt_mouseon, mod_182
	dc.w	$01fc,$ffff			; mod_182: needs mod_1fc
	dc.w	$00c2,$ffff			; mod_183: needs rt_mouseon
	dc.w	$0038,$ffff			; mod_184: needs rt_input_channel
	dc.w	$01d5,$016f,$01d8,$0187,$0190,$016d,$018e,$ffff ; mod_185: needs mod_1d5, mod_16f, mod_1d8, mod_187, mod_190, mod_16d, mod_18e
	dc.w	$01ca,$0170,$01d8,$0187,$018f,$016e,$018d,$ffff ; mod_186: needs mod_1ca, mod_170, mod_1d8, mod_187, mod_18f, mod_16e, mod_18d
	dc.w	$01fc,$ffff			; mod_187: needs mod_1fc
	dc.w	$ffff				; mod_188
	dc.w	$ffff				; mod_189
	dc.w	$0182,$ffff			; mod_18a: needs mod_182
	dc.w	$ffff				; mod_18b
	dc.w	$016e,$01d9,$0160,$0159,$01db,$016a,$ffff ; mod_18c: needs mod_16e, mod_1d9, mod_160, mod_159, mod_1db, mod_16a
	dc.w	$016e,$0170,$01da,$0168,$01fa,$01db,$016a,$ffff ; mod_18d: needs mod_16e, mod_170, mod_1da, mod_168, mod_1fa, mod_1db, mod_16a
	dc.w	$0169,$016f,$01da,$0167,$016d,$015f,$0159,$01d5,$01d6,$ffff ; mod_18e: needs mod_169, mod_16f, mod_1da, mod_167, mod_16d, mod_15f, mod_159, mod_1d5, mod_1d6
	dc.w	$01f2,$016e,$0187,$0193,$0160,$016a,$01d8,$01d9,$ffff ; mod_18f: needs mod_1f2, mod_16e, mod_187, mod_193, mod_160, mod_16a, mod_1d8, mod_1d9
	dc.w	$0187,$015f,$0169,$0167,$01f1,$01d9,$016d,$ffff ; mod_190: needs mod_187, mod_15f, mod_169, mod_167, mod_1f1, mod_1d9, mod_16d
	dc.w	$018f,$016a,$ffff		; mod_191: needs mod_18f, mod_16a
	dc.w	$0190,$0169,$ffff		; mod_192: needs mod_190, mod_169
	dc.w	$0187,$01ca,$016e,$0160,$016a,$0159,$ffff ; mod_193: needs mod_187, mod_1ca, mod_16e, mod_160, mod_16a, mod_159
	dc.w	$0187,$01d5,$015f,$016d,$0169,$0159,$ffff ; mod_194: needs mod_187, mod_1d5, mod_15f, mod_16d, mod_169, mod_159
	dc.w	$0187,$01da,$015f,$016d,$0160,$016e,$ffff ; mod_195: needs mod_187, mod_1da, mod_15f, mod_16d, mod_160, mod_16e
	dc.w	$0187,$ffff			; mod_196: needs mod_187
	dc.w	$016d,$016f,$01d9,$ffff		; mod_197: needs mod_16d, mod_16f, mod_1d9
	dc.w	$016e,$0170,$0168,$01f2,$ffff	; mod_198: needs mod_16e, mod_170, mod_168, mod_1f2
	dc.w	$0160,$0198,$ffff		; mod_199: needs mod_160, mod_198
	dc.w	$0198,$0199,$016a,$ffff		; mod_19a: needs mod_198, mod_199, mod_16a
	dc.w	$0199,$0198,$016a,$ffff		; mod_19b: needs mod_199, mod_198, mod_16a
	dc.w	$016e,$ffff			; mod_19c: needs mod_16e
	dc.w	$016a,$01c0,$ffff		; mod_19d: needs mod_16a, mod_1c0
	dc.w	$0199,$01dd,$ffff		; mod_19e: needs mod_199, mod_1dd
	dc.w	$0198,$01dd,$ffff		; mod_19f: needs mod_198, mod_1dd
	dc.w	$0169,$016f,$0167,$015f,$01f1,$ffff ; mod_1a0: needs mod_169, mod_16f, mod_167, mod_15f, mod_1f1
	dc.w	$015f,$01a0,$ffff		; mod_1a1: needs mod_15f, mod_1a0
	dc.w	$01a0,$01a1,$0169,$ffff		; mod_1a2: needs mod_1a0, mod_1a1, mod_169
	dc.w	$01a1,$01a0,$0169,$ffff		; mod_1a3: needs mod_1a1, mod_1a0, mod_169
	dc.w	$016d,$ffff			; mod_1a4: needs mod_16d
	dc.w	$0169,$01c1,$ffff		; mod_1a5: needs mod_169, mod_1c1
	dc.w	$01a1,$01dc,$ffff		; mod_1a6: needs mod_1a1, mod_1dc
	dc.w	$01a0,$01dc,$ffff		; mod_1a7: needs mod_1a0, mod_1dc
	dc.w	$016e,$0168,$0193,$01de,$016a,$01ae,$ffff ; mod_1a8: needs mod_16e, mod_168, mod_193, mod_1de, mod_16a, mod_1ae
	dc.w	$016d,$0167,$0194,$0169,$01af,$01de,$ffff ; mod_1a9: needs mod_16d, mod_167, mod_194, mod_169, mod_1af, mod_1de
	dc.w	$01a8,$0168,$ffff		; mod_1aa: needs mod_1a8, mod_168
	dc.w	$01a9,$0167,$ffff		; mod_1ab: needs mod_1a9, mod_167
	dc.w	$016e,$ffff			; mod_1ac: needs mod_16e
	dc.w	$016d,$ffff			; mod_1ad: needs mod_16d
	dc.w	$01d8,$016a,$0160,$016e,$01f2,$0168,$ffff ; mod_1ae: needs mod_1d8, mod_16a, mod_160, mod_16e, mod_1f2, mod_168
	dc.w	$0169,$01d8,$015f,$016d,$0167,$ffff ; mod_1af: needs mod_169, mod_1d8, mod_15f, mod_16d, mod_167
	dc.w	$01ae,$0168,$ffff		; mod_1b0: needs mod_1ae, mod_168
	dc.w	$01af,$0167,$ffff		; mod_1b1: needs mod_1af, mod_167
	dc.w	$01e2,$0168,$01e0,$ffff		; mod_1b2: needs mod_1e2, mod_168, mod_1e0
	dc.w	$01e1,$0167,$01df,$ffff		; mod_1b3: needs mod_1e1, mod_167, mod_1df
	dc.w	$01e2,$0160,$01e0,$ffff		; mod_1b4: needs mod_1e2, mod_160, mod_1e0
	dc.w	$01e1,$015f,$01df,$ffff		; mod_1b5: needs mod_1e1, mod_15f, mod_1df
	dc.w	$01e2,$0168,$0160,$016a,$ffff	; mod_1b6: needs mod_1e2, mod_168, mod_160, mod_16a
	dc.w	$01e1,$0167,$015f,$0169,$ffff	; mod_1b7: needs mod_1e1, mod_167, mod_15f, mod_169
	dc.w	$01b6,$01e4,$ffff		; mod_1b8: needs mod_1b6, mod_1e4
	dc.w	$01e1,$015f,$0167,$0169,$ffff	; mod_1b9: needs mod_1e1, mod_15f, mod_167, mod_169
	dc.w	$01b4,$01e4,$ffff		; mod_1ba: needs mod_1b4, mod_1e4
	dc.w	$01b5,$01e3,$ffff		; mod_1bb: needs mod_1b5, mod_1e3
	dc.w	$01b2,$01e4,$ffff		; mod_1bc: needs mod_1b2, mod_1e4
	dc.w	$01b3,$01e3,$ffff		; mod_1bd: needs mod_1b3, mod_1e3
	dc.w	$016e,$0160,$0193,$018f,$ffff	; mod_1be: needs mod_16e, mod_160, mod_193, mod_18f
	dc.w	$016d,$015f,$0194,$0190,$ffff	; mod_1bf: needs mod_16d, mod_15f, mod_194, mod_190
	dc.w	$0160,$0168,$016a,$018f,$01ca,$ffff ; mod_1c0: needs mod_160, mod_168, mod_16a, mod_18f, mod_1ca
	dc.w	$015f,$0167,$0169,$0190,$01d5,$ffff ; mod_1c1: needs mod_15f, mod_167, mod_169, mod_190, mod_1d5
	dc.w	$0054,$ffff			; mod_1c2: needs rt_print_at
	dc.w	$ffff				; mod_1c3
	dc.w	$0150,$01eb,$ffff		; mod_1c4: needs mod_150, mod_1eb
	dc.w	$00c2,$0182,$014c,$014d,$01fb,$01f7,$ffff ; mod_1c5: needs rt_mouseon, mod_182, mod_14c, mod_14d, mod_1fb, mod_1f7
	dc.w	$01ec,$ffff			; mod_1c6: needs mod_1ec
	dc.w	$ffff				; mod_1c7
	dc.w	$ffff				; mod_1c8
	dc.w	$01f5,$01cb,$01cc,$01cd,$ffff	; mod_1c9: needs mod_1f5, mod_1cb, mod_1cc, mod_1cd
	dc.w	$ffff				; mod_1ca
	dc.w	$016d,$016e,$ffff		; mod_1cb: needs mod_16d, mod_16e
	dc.w	$015f,$0160,$ffff		; mod_1cc: needs mod_15f, mod_160
	dc.w	$ffff				; mod_1cd
	dc.w	$0188,$01f4,$01ca,$01f5,$01cb,$0169,$016a,$0167,$0168,$01cd,$01c9,$ffff ; mod_1ce: needs mod_188, mod_1f4, mod_1ca, mod_1f5, mod_1cb, mod_169, mod_16a, mod_167, mod_168, mod_1cd, mod_1c9
	dc.w	$ffff				; mod_1cf
	dc.w	$01f9,$ffff			; mod_1d0: needs mod_1f9
	dc.w	$0161,$ffff			; mod_1d1: needs mod_161
	dc.w	$00c2,$0174,$0181,$0182,$0183,$01ee,$01fb,$ffff ; mod_1d2: needs rt_mouseon, mod_174, mod_181, mod_182, mod_183, mod_1ee, mod_1fb
	dc.w	$ffff				; mod_1d3
	dc.w	$ffff				; mod_1d4
	dc.w	$01d4,$ffff			; mod_1d5: needs mod_1d4
	dc.w	$0159,$01d5,$ffff		; mod_1d6: needs mod_159, mod_1d5
	dc.w	$01f0,$0159,$01ca,$ffff		; mod_1d7: needs mod_1f0, mod_159, mod_1ca
	dc.w	$ffff				; mod_1d8
	dc.w	$01d4,$ffff			; mod_1d9: needs mod_1d4
	dc.w	$0159,$ffff			; mod_1da: needs mod_159
	dc.w	$016e,$ffff			; mod_1db: needs mod_16e
	dc.w	$0169,$ffff			; mod_1dc: needs mod_169
	dc.w	$016a,$ffff			; mod_1dd: needs mod_16a
	dc.w	$ffff				; mod_1de
	dc.w	$01d5,$ffff			; mod_1df: needs mod_1d5
	dc.w	$01ca,$ffff			; mod_1e0: needs mod_1ca
	dc.w	$018e,$0169,$ffff		; mod_1e1: needs mod_18e, mod_169
	dc.w	$018d,$016a,$ffff		; mod_1e2: needs mod_18d, mod_16a
	dc.w	$0169,$ffff			; mod_1e3: needs mod_169
	dc.w	$016a,$ffff			; mod_1e4: needs mod_16a
	dc.w	$01f9,$ffff			; mod_1e5: needs mod_1f9
	dc.w	$01fc,$ffff			; mod_1e6: needs mod_1fc
	dc.w	$0173,$0174,$ffff		; mod_1e7: needs mod_173, mod_174
	dc.w	$0140,$014a,$00c3,$ffff		; mod_1e8: needs mod_140, mod_14a, rt_mouseoff
	dc.w	$ffff				; mod_1e9
	dc.w	$01f6,$ffff			; mod_1ea: needs mod_1f6
	dc.w	$ffff				; mod_1eb
	dc.w	$01fc,$ffff			; mod_1ec: needs mod_1fc
	dc.w	$0161,$ffff			; mod_1ed: needs mod_161
	dc.w	$00c2,$0182,$ffff		; mod_1ee: needs rt_mouseon, mod_182
	dc.w	$01f9,$ffff			; mod_1ef: needs mod_1f9
	dc.w	$01fc,$ffff			; mod_1f0: needs mod_1fc
	dc.w	$016d,$015f,$ffff		; mod_1f1: needs mod_16d, mod_15f
	dc.w	$016e,$0160,$ffff		; mod_1f2: needs mod_16e, mod_160
	dc.w	$01fc,$ffff			; mod_1f3: needs mod_1fc
	dc.w	$0038,$ffff			; mod_1f4: needs rt_input_channel
	dc.w	$0188,$ffff			; mod_1f5: needs mod_188
	dc.w	$ffff				; mod_1f6
	dc.w	$014a,$ffff			; mod_1f7: needs mod_14a
	dc.w	$01f9,$ffff			; mod_1f8: needs mod_1f9
	dc.w	$0150,$0151,$01eb,$ffff		; mod_1f9: needs mod_150, mod_151, mod_1eb
	dc.w	$016e,$0160,$ffff		; mod_1fa: needs mod_16e, mod_160
	dc.w	$00c2,$0182,$01f3,$ffff		; mod_1fb: needs rt_mouseon, mod_182, mod_1f3
	dc.w	$0038,$ffff			; mod_1fc: needs rt_input_channel
	dc.w	$ffff				; mod_1fd
	dc.w	$ffff				; mod_1fe
	dc.w	$ffff				; mod_1ff
req_end:

; The piece number of each word of the text (bit 15: an instruction with a pc-relative operand,
; whose displacement CUTLIB corrects when it moves pieces).
rel:
	dc.w	$8140,$0140			; text $0000-$0004: mod_140
	dc.w	$8146,$0146			; text $0004-$0008: mod_146
	dc.w	$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $0008-$0064: mod_140
	dc.w	$0140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140,$8140,$0140
	dc.w	$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$8140,$0140
	dc.w	$8077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077 ; text $0064-$0098: rt_space
	dc.w	$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077,$0077
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $0098-$00e8: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140
	dc.w	$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140
	dc.w	$8077,$0077,$0077,$0077,$8077,$0077 ; text $00e8-$00f4: rt_space
	dc.w	$0140,$0140,$0140		; text $00f4-$00fa: mod_140
	dc.w	$0149,$0149,$0149,$0149,$0149,$0149,$8149,$0149,$0149,$0149,$0149,$8149,$0149,$0149,$0149,$0149 ; text $00fa-$0146: mod_149
	dc.w	$0149,$0149,$8149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$8149,$0149,$0149,$8149,$0149,$0149
	dc.w	$8149,$0149,$0149,$0149,$0149,$0149
	dc.w	$0147,$0147,$0147,$0147,$0147,$0147,$0147,$0147,$8147,$0147,$0147,$0147,$8147,$8147,$0147,$0147 ; text $0146-$0172: mod_147
	dc.w	$0147,$0147,$8147,$0147,$0147,$8147
	dc.w	$8149,$0149			; text $0172-$0176: mod_149
	dc.w	$80e1,$00e1			; text $0176-$017a: rt_on_key_gosub
	dc.w	$0147,$0147,$8147,$0147,$8147,$0147,$0147,$0147,$0147,$0147,$0147,$0147,$0147,$0147,$8147,$0147 ; text $017a-$01a6: mod_147
	dc.w	$8147,$0147,$0147,$0147,$0147,$0147
	dc.w	$014a,$014a,$014a,$814a,$814a,$014a,$014a,$814a,$014a,$014a,$014a,$014a,$014a ; text $01a6-$01c0: mod_14a
	dc.w	$0149,$0149,$8149,$8149		; text $01c0-$01c8: mod_149
	dc.w	$00e1,$00e1,$80e1,$80e1,$00e1	; text $01c8-$01d2: rt_on_key_gosub
	dc.w	$014a,$014a,$014a,$014a,$014a,$014a,$014a ; text $01d2-$01e0: mod_14a
	dc.w	$0140				; text $01e0-$01e2: mod_140
	dc.w	$0149,$0149,$8149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$8149,$0149,$0149,$0149 ; text $01e2-$0206: mod_149
	dc.w	$8149,$0149
	dc.w	$80df,$00df,$80df,$00df,$00df,$80df,$00df,$00df,$00df,$00df,$00df,$00df,$00df,$00df,$00df,$00df ; text $0206-$0228: rt_files
	dc.w	$00df
	dc.w	$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$80e0,$00e0,$00e0,$80e0,$00e0 ; text $0228-$025c: rt_on_help_gosub
	dc.w	$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0,$00e0
	dc.w	$00de,$00de,$80de,$00de,$00de,$00de,$00de,$80de,$00de,$00de,$00de,$00de,$00de,$00de,$00de,$00de ; text $025c-$0282: rt_restore
	dc.w	$00de,$00de,$00de
	dc.w	$0149,$0149,$0149,$0149,$8149,$0149,$0149,$0149,$0149,$0149,$0149 ; text $0282-$0298: mod_149
	dc.w	$00e1,$00e1,$80e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$80e1,$00e1,$00e1,$00e1 ; text $0298-$02f6: rt_on_key_gosub
	dc.w	$00e1,$00e1,$80e1,$00e1,$00e1,$00e1,$80e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1
	dc.w	$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$80e1,$00e1,$00e1,$00e1,$00e1,$00e1
	dc.w	$0141,$0141,$8141,$0141,$0141,$8141,$0141,$0141,$0141,$8141,$0141,$0141,$8141,$0141,$0141,$0141 ; text $02f6-$0326: mod_141
	dc.w	$8141,$0141,$0141,$0141,$0141,$0141,$8141,$0141
	dc.w	$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140 ; text $0326-$033a: mod_140
	dc.w	$00de,$00de,$00de,$80de,$00de,$00de,$80de,$00de,$00de,$00de,$00de ; text $033a-$0350: rt_restore
	dc.w	$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140 ; text $0350-$03b2: mod_140
	dc.w	$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140
	dc.w	$8140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140
	dc.w	$0140
	dc.w	$0036,$0036,$8036,$0036		; text $03b2-$03ba: rt_double_compare
	dc.w	$01e8,$01e8,$81e8,$01e8,$01e8,$01e8,$81e8,$81e8,$01e8,$01e8,$81e8,$01e8,$01e8,$01e8,$81e8,$01e8 ; text $03ba-$0450: mod_1e8
	dc.w	$01e8,$81e8,$01e8,$01e8,$01e8,$01e8,$01e8,$81e8,$01e8,$01e8,$01e8,$81e8,$01e8,$01e8,$81e8,$01e8
	dc.w	$01e8,$81e8,$01e8,$01e8,$81e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$81e8,$01e8,$01e8
	dc.w	$01e8,$81e8,$81e8,$01e8,$81e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8
	dc.w	$01e8,$81e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8,$01e8
	dc.w	$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$8036,$0036,$8036,$0036,$0036,$0036,$8036 ; text $0450-$0488: rt_double_compare
	dc.w	$0036,$8036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$0036,$0036,$0036
	dc.w	$014f,$814f,$014f		; text $0488-$048e: mod_14f
	dc.w	$0036,$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$0036 ; text $048e-$04ca: rt_double_compare
	dc.w	$8036,$8036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036
	dc.w	$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$0140 ; text $04ca-$04e0: mod_140
	dc.w	$0146,$0146,$8146,$8146,$0146,$0146,$0146,$0146,$0146,$0146,$0146,$0146,$8146,$0146,$0146 ; text $04e0-$04fe: mod_146
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140 ; text $04fe-$0568: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$8140,$0140
	dc.w	$80c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$80c2,$80c2,$00c2,$00c2,$00c2 ; text $0568-$0580: rt_mouseon
	dc.w	$0127,$0127,$0127,$0127,$0127,$0127,$0127,$0127,$0127,$0127,$8127,$0127,$0127 ; text $0580-$059a: rt_ppolygon
	dc.w	$8140,$0140,$0140,$0140,$0140,$8140,$0140 ; text $059a-$05a8: mod_140
	dc.w	$014a,$014a			; text $05a8-$05ac: mod_14a
	dc.w	$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$0149,$8149,$0149,$0149 ; text $05ac-$05d6: mod_149
	dc.w	$0149,$8149,$0149,$0149,$0149
	dc.w	$8147,$0147,$0147,$0147,$0147,$8147,$0147,$0147 ; text $05d6-$05e6: mod_147
	dc.w	$0140,$0140,$0140		; text $05e6-$05ec: mod_140
	dc.w	$0153,$0153,$0153,$0153		; text $05ec-$05f4: mod_153
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140 ; text $05f4-$0664: mod_140
	dc.w	$0140,$8140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140
	dc.w	$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0150,$0150,$0150,$0150,$0150,$0150,$8150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150 ; text $0664-$06b2: mod_150
	dc.w	$0150,$8150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150,$0150
	dc.w	$0150,$0150,$0150,$8150,$0150,$0150,$0150
	dc.w	$8151,$0151			; text $06b2-$06b6: mod_151
	dc.w	$8140,$0140			; text $06b6-$06ba: mod_140
	dc.w	$0145,$0145			; text $06ba-$06be: mod_145
	dc.w	$0140,$0140,$0140,$0140		; text $06be-$06c6: mod_140
	dc.w	$013f,$013f,$013f,$813f,$013f,$013f,$013f,$013f,$813f,$013f,$813f,$013f,$013f,$013f,$813f,$013f ; text $06c6-$0708: mod_13f
	dc.w	$013f,$813f,$013f,$013f,$013f,$013f,$013f,$013f,$013f,$013f,$813f,$013f,$013f,$813f,$013f,$013f
	dc.w	$013f
	dc.w	$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140 ; text $0708-$0720: mod_140
	dc.w	$014a,$014a,$814a,$014a		; text $0720-$0728: mod_14a
	dc.w	$0140,$0140,$0140,$0140		; text $0728-$0730: mod_140
	dc.w	$8127,$0127,$0127,$0127,$0127,$0127 ; text $0730-$073c: rt_ppolygon
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2 ; text $073c-$0796: rt_mouseon
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2,$80c2,$00c2,$00c2,$80c2,$00c2,$00c2,$00c2,$00c2,$00c2
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2,$00c2
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $0796-$0866: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140
	dc.w	$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$8049,$0049 ; text $0866-$089e: rt_input_single
	dc.w	$0049,$0049,$0049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$0049,$0049
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $089e-$08b4: mod_140
	dc.w	$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154 ; text $08b4-$0904: mod_154
	dc.w	$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154
	dc.w	$0154,$0154,$0154,$0154,$0154,$0154,$0154,$0154
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140 ; text $0904-$095c: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$8140,$8140
	dc.w	$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0127,$0127,$0127,$0127		; text $095c-$0964: rt_ppolygon
	dc.w	$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$8140 ; text $0964-$0986: mod_140
	dc.w	$0140
	dc.w	$0155,$0155			; text $0986-$098a: mod_155
	dc.w	$8147,$0147,$0147		; text $098a-$0990: mod_147
	dc.w	$0149,$0149,$0149,$0149,$0149,$8149,$0149,$0149 ; text $0990-$09a0: mod_149
	dc.w	$0140,$0140,$0140		; text $09a0-$09a6: mod_140
	dc.w	$80c2,$00c2,$00c2		; text $09a6-$09ac: rt_mouseon
	dc.w	$0155,$0155,$0155		; text $09ac-$09b2: mod_155
	dc.w	$0140,$0140,$0140		; text $09b2-$09b8: mod_140
	dc.w	$80c6,$00c6			; text $09b8-$09bc: rt_xbios
	dc.w	$0150,$0150,$8150		; text $09bc-$09c2: mod_150
	dc.w	$8151,$0151			; text $09c2-$09c6: mod_151
	dc.w	$0150,$0150,$0150,$0150,$0150,$8150,$0150 ; text $09c6-$09d4: mod_150
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $09d4-$0a1a: mod_140
	dc.w	$8140,$0140,$0140,$0140,$0140,$8140,$0140,$8140,$0140,$0140,$0140,$8140,$8140,$0140,$0140,$0140
	dc.w	$0140,$8140,$0140
	dc.w	$8000,$0000,$0000,$0000,$8000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; text $0a1a-$0a32: rt_between_statements_events
	dc.w	$014a,$014a,$014a,$014a,$014a,$014a ; text $0a32-$0a3e: mod_14a
	dc.w	$00c6,$80c6,$00c6		; text $0a3e-$0a44: rt_xbios
	dc.w	$0156,$0156,$8156,$0156,$0156,$0156,$0156,$0156,$0156,$8156,$0156,$0156,$8156 ; text $0a44-$0a5e: mod_156
	dc.w	$0157,$0157			; text $0a5e-$0a62: mod_157
	dc.w	$0051,$0051,$0051,$0051		; text $0a62-$0a6a: rt_single_pow
	dc.w	$00df,$00df			; text $0a6a-$0a6e: rt_files
	dc.w	$00de,$00de			; text $0a6e-$0a72: rt_restore
	dc.w	$00e1,$00e1			; text $0a72-$0a76: rt_on_key_gosub
	dc.w	$00e0,$00e0			; text $0a76-$0a7a: rt_on_help_gosub
	dc.w	$0109,$0109,$0109,$0109,$8109,$0109,$0109 ; text $0a7a-$0a88: rt_fill
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $0a88-$0ade: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0109,$0109			; text $0ade-$0ae2: rt_fill
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $0ae2-$0b76: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140
	dc.w	$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140
	dc.w	$0140,$8140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140
	dc.w	$0140,$8140,$0140,$0140,$8140,$8140,$0140,$0140,$8140,$0140
	dc.w	$00bf,$80bf,$00bf		; text $0b76-$0b7c: rt_mat_div
	dc.w	$014a,$014a,$814a,$014a		; text $0b7c-$0b84: mod_14a
	dc.w	$0140,$0140,$0140,$0140,$8140,$0140 ; text $0b84-$0b90: mod_140
	dc.w	$0158,$0158,$0158,$8158,$8158,$0158,$0158,$8158,$8158,$0158,$0158,$0158,$8158,$0158,$0158,$0158 ; text $0b90-$0bcc: mod_158
	dc.w	$0158,$8158,$8158,$0158,$0158,$0158,$0158,$0158,$0158,$0158,$0158,$0158,$0158,$8158
	dc.w	$0003,$0003,$0003,$0003,$0003,$0003,$0003,$8003,$0003,$8003 ; text $0bcc-$0be0: rt_clear
	dc.w	$0158,$0158,$0158,$0158,$0158,$0158,$8158,$0158 ; text $0be0-$0bf0: mod_158
	dc.w	$0005,$8005,$0005,$8005,$0005,$0005,$8005,$0005,$0005 ; text $0bf0-$0c02: rt_double_to_long
	dc.w	$0006,$0006,$8006,$8006,$0006,$0006,$8006,$0006,$0006,$0006,$8006,$0006,$0006,$0006,$0006,$0006 ; text $0c02-$0c30: rt_single_to_long
	dc.w	$8006,$0006,$0006,$0006,$0006,$0006,$0006
	dc.w	$0007				; text $0c30-$0c32: rt_double_to_single
	dc.w	$0008,$0008,$8008,$0008,$0008,$0008,$8008,$0008 ; text $0c32-$0c42: rt_long_to_single
	dc.w	$0009,$0009,$8009,$0009,$0009,$0009,$8009,$0009 ; text $0c42-$0c52: rt_repeat
	dc.w	$000a,$000a,$800a,$000a,$000a,$000a,$800a,$000a ; text $0c52-$0c62: rt_print_long
	dc.w	$000b,$000b,$000b,$000b,$800b,$000b,$000b,$000b,$800b,$000b,$000b,$000b,$000b,$000b,$000b,$000b ; text $0c62-$0ca0: rt_print_long_comma
	dc.w	$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b,$000b
	dc.w	$00bf,$00bf,$00bf		; text $0ca0-$0ca6: rt_mat_div
	dc.w	$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$000d,$800d ; text $0ca6-$0cc4: rt_asc
	dc.w	$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e,$000e ; text $0cc4-$0ce0: rt_data
	dc.w	$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a ; text $0ce0-$0dac: mod_15a
	dc.w	$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$815a,$015a,$015a,$815a,$015a,$015a,$015a,$015a
	dc.w	$015a,$015a,$015a,$015a,$015a,$015a,$815a,$015a,$015a,$015a,$815a,$015a,$015a,$015a,$815a,$015a
	dc.w	$015a,$015a,$815a,$015a,$015a,$015a,$815a,$015a,$015a,$815a,$015a,$015a,$015a,$815a,$015a,$015a
	dc.w	$015a,$015a,$815a,$015a,$015a,$015a,$015a,$815a,$015a,$015a,$015a,$015a,$815a,$015a,$015a,$015a
	dc.w	$015a,$815a,$015a,$815a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a,$015a
	dc.w	$015a,$815a,$015a,$015a,$015a,$015a
	dc.w	$000f,$000f,$800f,$000f,$000f,$000f,$000f ; text $0dac-$0dba: rt_bitblt_screen_to_mem
	dc.w	$0010,$0010,$8010,$0010,$0010,$0010,$0010 ; text $0dba-$0dc8: rt_bitblt_mem_to_screen
	dc.w	$0011,$0011,$8011,$0011,$0011,$0011,$0011 ; text $0dc8-$0dd6: rt_double_inc
	dc.w	$0012,$0012,$8012,$0012,$0012,$0012,$0012 ; text $0dd6-$0de4: rt_double_dec
	dc.w	$0013,$0013,$8013,$0013,$0013,$0013,$0013 ; text $0de4-$0df2: rt_single_inc
	dc.w	$0014,$0014,$8014,$0014,$0014,$0014,$0014 ; text $0df2-$0e00: rt_single_dec
	dc.w	$0015,$0015,$0015,$0015,$0015,$8015,$0015,$8015,$0015,$0015,$0015,$8015,$0015,$0015,$8015,$8015 ; text $0e00-$0e4c: rt_single_add
	dc.w	$0015,$0015,$0015,$0015,$8015,$0015,$0015,$0015,$8015,$0015,$0015,$8015,$8015,$0015,$0015,$0015
	dc.w	$0015,$8015,$0015,$0015,$0015,$0015
	dc.w	$0016,$0016,$8016,$0016,$0016	; text $0e4c-$0e56: rt_double_add
	dc.w	$0163,$8163,$8163,$0163,$0163	; text $0e56-$0e60: mod_163
	dc.w	$8017,$0017			; text $0e60-$0e64: rt_string_concat
	dc.w	$8164,$0164			; text $0e64-$0e68: mod_164
	dc.w	$8018				; text $0e68-$0e6a: rt_print_string
	dc.w	$0165,$0165,$8165,$0165,$0165,$8165,$0165,$0165,$0165 ; text $0e6a-$0e7c: mod_165
	dc.w	$0019,$0019,$0019,$0019,$0019,$0019,$0019,$0019,$0019,$8019,$0019,$0019,$0019,$0019,$0019 ; text $0e7c-$0e9a: rt_print_string_comma
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a,$001a,$001a,$001a,$001a ; text $0e9a-$0fde: rt_print_string_newline
	dc.w	$801a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a,$001a,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$801a,$001a,$001a,$801a,$001a,$001a
	dc.w	$001a,$001a,$801a,$001a,$001a,$001a,$001a,$001a,$001a,$801a,$801a,$801a,$001a,$801a,$001a,$001a
	dc.w	$801a,$001a,$001a,$801a,$801a,$001a,$001a,$001a,$001a,$001a,$801a,$001a,$001a,$801a,$001a,$001a
	dc.w	$001a,$001a,$001a,$001a,$001a,$801a,$801a,$001a,$001a,$001a,$001a,$801a,$801a,$001a,$001a,$001a
	dc.w	$801a,$801a
	dc.w	$001b,$001b,$801b,$001b,$001b,$001b,$801b,$001b ; text $0fde-$0fee: rt_string_constant
	dc.w	$001c,$001c,$801c,$001c,$001c,$001c,$801c,$001c ; text $0fee-$0ffe: rt_dim
	dc.w	$001d,$001d,$801d,$001d,$001d,$001d,$801d,$001d ; text $0ffe-$100e: rt_print_double
	dc.w	$001e,$001e,$801e,$001e,$001e,$001e,$801e,$001e ; text $100e-$101e: rt_print_double_comma
	dc.w	$001f,$001f,$801f,$001f,$001f,$001f,$801f,$001f ; text $101e-$102e: rt_print_double_newline
	dc.w	$0020,$0020,$8020,$0020,$0020,$0020,$8020,$0020 ; text $102e-$103e: rt_print_single
	dc.w	$0021,$0021,$8021,$0021,$0021,$0021,$0021 ; text $103e-$104c: rt_print_single_comma
	dc.w	$0022,$0022,$8022,$0022,$0022,$0022,$0022 ; text $104c-$105a: rt_print_single_newline
	dc.w	$0023,$0023,$8023,$0023,$0023,$0023,$0023 ; text $105a-$1068: rt_single_sub
	dc.w	$0024,$0024,$8024,$0024,$0024,$0024,$0024 ; text $1068-$1076: rt_double_sub
	dc.w	$8025,$0025			; text $1076-$107a: rt_single_div
	dc.w	$0157,$0157,$8157,$8157,$0157,$8157 ; text $107a-$1086: mod_157
	dc.w	$0026,$0026,$0026,$0026,$0026,$8026,$0026 ; text $1086-$1094: rt_double_div
	dc.w	$018b,$018b,$818b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b,$018b ; text $1094-$10d4: mod_18b
	dc.w	$018b,$018b,$018b,$018b,$018b,$818b,$018b,$018b,$018b,$018b,$818b,$018b,$018b,$018b,$018b,$018b
	dc.w	$0027,$0027,$0027,$8027,$0027,$0027,$0027,$0027,$0027,$0027,$8027,$0027,$0027,$0027,$0027 ; text $10d4-$10f2: rt_print_char
	dc.w	$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157 ; text $10f2-$1130: mod_157
	dc.w	$0157,$8157,$0157,$0157,$8157,$0157,$0157,$8157,$8157,$0157,$0157,$0157,$0157,$8157,$0157
	dc.w	$0027,$0027,$0027		; text $1130-$1136: rt_print_char
	dc.w	$0028,$0028,$0028,$8028,$0028,$0028,$0028,$0028,$0028,$0028,$8028,$0028,$0028,$0028,$0028 ; text $1136-$1154: rt_str_long
	dc.w	$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157 ; text $1154-$1192: mod_157
	dc.w	$0157,$8157,$0157,$0157,$8157,$0157,$0157,$8157,$8157,$0157,$0157,$0157,$0157,$8157,$0157
	dc.w	$0028,$0028,$0028		; text $1192-$1198: rt_str_long
	dc.w	$0029,$0029,$8029,$0029,$0029,$0029,$0029 ; text $1198-$11a6: rt_str_single
	dc.w	$002a,$002a,$802a,$002a,$002a,$002a,$002a ; text $11a6-$11b4: rt_str_double
	dc.w	$002b,$002b,$802b,$002b,$002b,$002b,$002b ; text $11b4-$11c2: rt_single_mul
	dc.w	$002c,$002c,$802c,$002c,$002c,$002c,$002c ; text $11c2-$11d0: rt_double_mul
	dc.w	$002d,$002d,$802d,$002d,$002d,$802d,$002d,$002d,$002d,$002d,$002d,$802d,$002d,$002d,$002d,$002d ; text $11d0-$1238: rt_int_single
	dc.w	$002d,$002d,$002d,$002d,$002d,$002d,$002d,$002d,$802d,$002d,$002d,$002d,$002d,$002d,$002d,$002d
	dc.w	$802d,$002d,$002d,$002d,$802d,$002d,$002d,$802d,$002d,$002d,$002d,$002d,$802d,$002d,$002d,$002d
	dc.w	$802d,$002d,$002d,$802d
	dc.w	$002e,$002e,$802e,$002e,$802e,$002e,$002e,$002e,$802e,$002e,$002e,$002e,$802e,$002e,$002e,$002e ; text $1238-$125a: rt_int_double
	dc.w	$002e
	dc.w	$002f,$002f,$002f,$002f,$002f,$002f,$802f,$002f,$802f,$002f,$002f,$002f,$802f,$002f,$002f,$002f ; text $125a-$1284: rt_long_intdiv
	dc.w	$802f,$002f,$002f,$002f,$002f
	dc.w	$0030,$0030,$8030,$0030,$0030,$8030,$0030,$0030,$0030,$0030,$0030,$8030,$0030,$0030,$0030,$0030 ; text $1284-$12e0: rt_single_mod
	dc.w	$0030,$0030,$0030,$0030,$0030,$8030,$0030,$0030,$0030,$0030,$0030,$0030,$8030,$0030,$0030,$0030
	dc.w	$8030,$0030,$0030,$8030,$0030,$0030,$0030,$8030,$0030,$0030,$0030,$8030,$0030,$8030
	dc.w	$0031,$0031,$0031,$0031,$0031,$0031,$0031,$0031,$8031,$0031,$8031,$0031,$8031,$0031,$0031,$0031 ; text $12e0-$1320: rt_double_mod
	dc.w	$8031,$0031,$0031,$8031,$8031,$0031,$0031,$0031,$0031,$8031,$0031,$8031,$0031,$0031,$0031,$0031
	dc.w	$0032,$8032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$8032,$8032 ; text $1320-$13b0: rt_long_mod
	dc.w	$0032,$0032,$0032,$0032,$8032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032
	dc.w	$0032,$0032,$0032,$0032,$0032,$0032,$0032,$0032,$8032,$0032,$8032,$0032,$0032,$8032,$8032,$0032
	dc.w	$0032,$0032,$0032,$8032,$0032,$8032,$0032,$0032,$8032,$0032,$0032,$8032,$0032,$0032,$8032,$8032
	dc.w	$0032,$0032,$0032,$0032,$8032,$0032,$0032,$0032
	dc.w	$0033,$0033,$8033,$0033,$0033,$8033,$0033,$8033,$0033,$0033,$0033,$0033,$0033,$0033,$0033,$0033 ; text $13b0-$13e2: rt_string_times
	dc.w	$8033,$0033,$8033,$0033,$0033,$0033,$0033,$0033,$0033
	dc.w	$0175,$0175,$0175,$0175		; text $13e2-$13ea: mod_175
	dc.w	$0034,$0034,$8034,$0034,$0034,$8034,$0034,$8034,$0034,$0034,$0034,$0034,$0034,$8034,$0034,$0034 ; text $13ea-$1430: rt_string_assign
	dc.w	$0034,$0034,$0034,$0034,$0034,$8034,$0034,$8034,$0034,$0034,$0034,$0034,$0034,$8034,$0034,$0034
	dc.w	$0034,$0034,$0034
	dc.w	$0035,$0035			; text $1430-$1434: rt_single_compare
	dc.w	$8177,$0177,$0177,$8177,$0177,$0177,$8177,$0177,$0177,$8177,$0177,$0177,$8177,$0177,$0177,$8177 ; text $1434-$1466: mod_177
	dc.w	$0177,$0177,$8177,$0177,$0177,$8177,$0177,$0177,$0177
	dc.w	$0176,$0176,$0176,$8176,$0176,$0176,$0176,$8176,$0176,$0176,$0176,$8176,$0176,$0176 ; text $1466-$1482: mod_176
	dc.w	$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$8036,$0036 ; text $1482-$14ac: rt_double_compare
	dc.w	$0036,$0036,$0036,$0036,$0036
	dc.w	$0037,$0037,$8037		; text $14ac-$14b2: rt_print_channel
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2 ; text $14b2-$14e6: rt_mouseon
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2
	dc.w	$8038,$0038			; text $14e6-$14ea: rt_input_channel
	dc.w	$014a,$014a			; text $14ea-$14ee: mod_14a
	dc.w	$80c2,$00c2,$00c2,$00c2,$00c2,$80c2,$00c2,$80c2,$00c2 ; text $14ee-$1500: rt_mouseon
	dc.w	$0049,$0049			; text $1500-$1504: rt_input_single
	dc.w	$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$8038,$0038,$8038,$0038,$0038,$0038 ; text $1504-$1554: rt_input_channel
	dc.w	$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$8038,$0038,$0038,$0038,$0038
	dc.w	$8038,$0038,$0038,$0038,$0038,$0038,$0038,$8038
	dc.w	$00e7,$00e7,$00e7,$00e7,$00e7	; text $1554-$155e: rt_mat_clear
	dc.w	$0038,$0038,$8038,$0038,$0038,$0038 ; text $155e-$156a: rt_input_channel
	dc.w	$8157,$0157,$0157,$8157,$0157	; text $156a-$1574: mod_157
	dc.w	$0038,$0038,$0038		; text $1574-$157a: rt_input_channel
	dc.w	$0036,$0036			; text $157a-$157e: rt_double_compare
	dc.w	$0035,$0035			; text $157e-$1582: rt_single_compare
	dc.w	$0037,$0037			; text $1582-$1586: rt_print_channel
	dc.w	$00c2,$00c2,$80c2,$00c2,$00c2,$00c2,$00c2,$00c2 ; text $1586-$1596: rt_mouseon
	dc.w	$0051,$0051,$8051,$0051,$0051,$8051,$0051,$0051,$0051,$8051,$0051,$0051 ; text $1596-$15ae: rt_single_pow
	dc.w	$0038,$0038,$8038,$0038,$0038,$0038,$8038,$0038,$0038,$0038,$0038,$0038,$8038,$0038,$0038,$0038 ; text $15ae-$163e: rt_input_channel
	dc.w	$8038,$8038,$0038,$0038,$0038,$8038,$0038,$8038,$8038,$0038,$0038,$0038,$8038,$0038,$0038,$0038
	dc.w	$0038,$8038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$8038,$0038,$8038,$0038
	dc.w	$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038
	dc.w	$0038,$0038,$0038,$0038,$0038,$0038,$0038,$0038
	dc.w	$0178,$0178,$0178,$0178,$0178,$0178,$0178,$0178,$0178,$0178,$8178,$0178,$0178,$0178,$0178,$0178 ; text $163e-$167a: mod_178
	dc.w	$0178,$8178,$0178,$0178,$8178,$0178,$0178,$8178,$0178,$0178,$0178,$8178,$0178,$0178
	dc.w	$0039,$0039,$0039,$0039,$8039,$0039,$0039,$0039,$0039,$8039,$0039,$0039,$0039,$0039,$0039,$0039 ; text $167a-$16da: rt_cmd
	dc.w	$0039,$0039,$0039,$0039,$8039,$0039,$8039,$0039,$0039,$0039,$0039,$0039,$0039,$0039,$8039,$0039
	dc.w	$0039,$8039,$0039,$0039,$8039,$8039,$0039,$0039,$0039,$0039,$8039,$0039,$0039,$0039,$0039,$0039
	dc.w	$003a,$003a,$003a,$003a,$003a,$003a,$003a,$003a,$003a,$003a ; text $16da-$16ee: rt_error
	dc.w	$003b,$003b,$003b,$003b,$003b,$003b,$003b,$003b,$003b,$003b ; text $16ee-$1702: rt_string_var_value
	dc.w	$003c,$003c,$003c,$003c,$003c,$003c,$003c,$003c,$003c,$003c ; text $1702-$1716: rt_def_sprite_word0
	dc.w	$003d,$003d,$003d		; text $1716-$171c: rt_def_sprite_buffer
	dc.w	$003e,$003e,$003e,$003e,$803e,$003e,$003e,$003e,$003e,$003e,$003e,$003e ; text $171c-$1734: rt_def_sprite_word_e
	dc.w	$003f,$003f,$003f,$003f		; text $1734-$173c: rt_def_usr
	dc.w	$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157 ; text $173c-$175e: mod_157
	dc.w	$0157
	dc.w	$0040,$0040,$0040,$0040,$0040,$0040,$0040,$0040,$0040,$0040,$0040 ; text $175e-$1774: rt_using
	dc.w	$8041,$8041,$0041,$8041,$0041	; text $1774-$177e: rt_print_using
	dc.w	$8042,$8042,$0042		; text $177e-$1784: rt_print_using_end
	dc.w	$017b,$017b,$017b		; text $1784-$178a: mod_17b
	dc.w	$0043,$0043,$0043,$0043,$8043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$8043,$0043,$0043,$0043 ; text $178a-$17ac: rt_input_long
	dc.w	$0043
	dc.w	$0044,$0044,$0044,$0044,$0044,$0044,$0044 ; text $17ac-$17ba: rt_input_double
	dc.w	$0045,$0045,$0045,$0045,$0045,$0045,$0045,$0045,$8045,$8045,$0045,$0045,$0045,$0045,$0045,$8045 ; text $17ba-$180e: rt_input_item
	dc.w	$0045,$0045,$8045,$0045,$0045,$0045,$0045,$8045,$0045,$8045,$0045,$8045,$0045,$0045,$0045,$0045
	dc.w	$0045,$0045,$0045,$8045,$0045,$0045,$0045,$0045,$0045,$8045
	dc.w	$0046,$0046,$0046,$0046,$0046	; text $180e-$1818: rt_input_end
	dc.w	$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$0036,$8036,$0036,$8036,$8036,$0036 ; text $1818-$18fa: rt_double_compare
	dc.w	$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$8036,$0036,$8036,$0036
	dc.w	$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$8036,$0036,$8036,$0036,$8036,$0036,$0036
	dc.w	$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$0036,$0036
	dc.w	$8036,$0036,$8036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036
	dc.w	$0036,$0036,$0036,$0036,$0036,$8036,$8036,$0036,$0036,$0036,$8036,$8036,$0036,$0036,$0036,$0036
	dc.w	$0036,$0036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$8036,$0036,$0036,$0036,$8036,$0036,$0036
	dc.w	$8036
	dc.w	$0043,$0043,$0043,$0043,$0043,$0043,$0043,$8043,$0043,$0043,$8043,$0043,$0043,$8043,$0043,$0043 ; text $18fa-$199c: rt_input_long
	dc.w	$8043,$0043,$8043,$0043,$8043,$0043,$0043,$0043,$8043,$0043,$8043,$0043,$0043,$0043,$0043,$0043
	dc.w	$8043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$8043,$0043,$0043,$0043,$8043,$0043
	dc.w	$8043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$8043,$0043,$0043,$0043,$0043,$8043
	dc.w	$0043,$8043,$0043,$0043,$0043,$0043,$0043,$0043,$0043,$8043,$0043,$8043,$0043,$0043,$0043,$0043
	dc.w	$8043
	dc.w	$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$817b,$817b ; text $199c-$1e7c: mod_17b
	dc.w	$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b
	dc.w	$017b,$017b,$017b,$817b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$817b,$017b
	dc.w	$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$817b,$017b
	dc.w	$017b,$017b,$817b,$817b,$017b,$017b,$017b,$817b,$817b,$017b,$017b,$017b,$817b,$817b,$017b,$017b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b
	dc.w	$017b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$017b,$817b,$817b,$017b,$817b,$017b,$017b
	dc.w	$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b
	dc.w	$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b
	dc.w	$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b
	dc.w	$817b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$017b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$817b
	dc.w	$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b
	dc.w	$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b
	dc.w	$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b
	dc.w	$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b
	dc.w	$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b
	dc.w	$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b
	dc.w	$017b,$817b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b
	dc.w	$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b
	dc.w	$817b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b
	dc.w	$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$817b,$817b,$017b
	dc.w	$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$017b
	dc.w	$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$817b,$817b,$017b,$017b,$817b,$017b,$817b
	dc.w	$017b,$017b,$817b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$017b
	dc.w	$817b,$017b,$017b,$817b,$017b,$817b,$017b,$817b,$017b,$017b,$017b,$017b,$017b,$017b,$817b,$017b
	dc.w	$817b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b,$017b
	dc.w	$817b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b
	dc.w	$017b,$017b,$017b,$817b,$817b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b
	dc.w	$017b,$817b,$017b,$017b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b
	dc.w	$017b,$017b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b
	dc.w	$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$817b,$017b,$017b,$017b,$017b,$817b,$017b,$017b
	dc.w	$017b,$017b,$017b,$817b,$017b,$017b,$017b,$817b,$017b,$817b,$017b,$017b,$817b,$017b,$817b,$017b
	dc.w	$014e,$014e,$014e,$014e,$014e,$014e,$014e,$814e,$014e,$014e,$014e,$014e,$014e,$814e,$014e,$814e ; text $1e7c-$1ebc: mod_14e
	dc.w	$014e,$014e,$014e,$014e,$014e,$814e,$014e,$014e,$014e,$014e,$014e,$014e,$014e,$014e,$014e,$014e
	dc.w	$8047,$0047,$8047,$0047		; text $1ebc-$1ec4: rt_input_using
	dc.w	$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6 ; text $1ec4-$1f5a: rt_xbios
	dc.w	$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6
	dc.w	$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6
	dc.w	$00c6,$80c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$80c6
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6
	dc.w	$0048				; text $1f5a-$1f5c: rt_line_input
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$80c6,$00c6 ; text $1f5c-$1fa8: rt_xbios
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$80c6
	dc.w	$00c6,$00c6,$00c6,$00c6,$80c6,$80c6
	dc.w	$0049,$0049,$8049,$0049,$0049,$0049,$8049,$0049,$8049,$0049,$0049,$0049 ; text $1fa8-$1fc0: rt_input_single
	dc.w	$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$8109,$0109,$0109,$0109,$0109,$8109 ; text $1fc0-$2034: rt_fill
	dc.w	$0109,$0109,$0109,$0109,$8109,$0109,$0109,$0109,$0109,$0109,$8109,$0109,$0109,$8109,$0109,$8109
	dc.w	$0109,$8109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$8109,$0109,$8109,$0109,$0109
	dc.w	$0109,$8109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109
	dc.w	$8049,$0049,$8049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$8049,$0049 ; text $2034-$213a: rt_input_single
	dc.w	$8049,$0049,$0049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049
	dc.w	$0049,$0049,$0049,$0049,$0049,$0049,$8049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$0049,$0049
	dc.w	$0049,$0049,$0049,$8049,$0049,$8049,$0049,$0049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$8049
	dc.w	$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049
	dc.w	$0049,$0049,$0049,$0049,$0049,$8049,$0049,$8049,$0049,$0049,$0049,$8049,$0049,$8049,$0049,$8049
	dc.w	$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049,$0049
	dc.w	$0049,$0049,$8049,$0049,$8049,$0049,$8049,$0049,$0049,$0049,$0049,$0049,$0049,$8049,$0049,$0049
	dc.w	$0049,$8049,$0049
	dc.w	$004a,$004a,$004a,$004a,$004a,$004a,$004a,$004a,$004a,$004a,$004a,$004a,$804a,$004a,$004a,$804a ; text $213a-$2176: rt_close
	dc.w	$004a,$004a,$804a,$004a,$004a,$004a,$804a,$004a,$004a,$804a,$004a,$004a,$004a,$004a
	dc.w	$004b,$004b,$004b,$004b,$004b,$004b,$804b,$004b,$004b,$804b,$004b,$804b,$004b,$004b,$004b,$004b ; text $2176-$21b4: rt_chain
	dc.w	$004b,$004b,$004b,$004b,$004b,$004b,$004b,$804b,$004b,$804b,$004b,$804b,$004b,$004b,$804b
	dc.w	$0184,$8184,$0184		; text $21b4-$21ba: mod_184
	dc.w	$004b,$004b,$004b,$004b,$004b	; text $21ba-$21c4: rt_chain
	dc.w	$004c,$004c,$004c,$804c,$004c,$004c,$804c,$004c,$004c,$004c,$004c,$004c,$004c,$804c,$004c,$804c ; text $21c4-$21ea: rt_goto_line
	dc.w	$004c,$004c,$004c
	dc.w	$004d,$004d,$004d,$004d		; text $21ea-$21f2: rt_find_label
	dc.w	$004e,$004e,$004e,$004e,$004e,$004e,$804e,$004e,$004e,$804e,$004e,$804e,$004e,$804e,$004e,$004e ; text $21f2-$2228: rt_key
	dc.w	$004e,$004e,$804e,$004e,$004e,$004e,$004e,$004e,$004e,$004e,$004e
	dc.w	$004f,$004f,$804f,$004f,$004f,$004f,$004f ; text $2228-$2236: rt_deg_rad
	dc.w	$0050,$0050,$8050,$0050,$0050,$0050,$0050 ; text $2236-$2244: rt_string_compare
	dc.w	$0051,$0051,$0051		; text $2244-$224a: rt_single_pow
	dc.w	$0052,$0052,$0052,$0052,$0052,$0052,$0052,$0052,$0052,$8052,$0052,$0052,$0052,$0052,$0052,$0052 ; text $224a-$226a: rt_double_pow
	dc.w	$0053,$0053,$0053,$0053,$0053,$8053,$0053,$0053,$0053,$0053,$0053,$0053,$0053,$8053,$0053,$8053 ; text $226a-$2292: rt_on_error_goto
	dc.w	$0053,$0053,$0053,$0053
	dc.w	$0054,$0054,$0054,$0054,$8054,$0054,$8054,$0054,$0054,$8054,$0054,$0054,$8054,$0054,$0054,$8054 ; text $2292-$22c2: rt_print_at
	dc.w	$0054,$0054,$0054,$8054,$0054,$0054,$0054,$0054
	dc.w	$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e ; text $22c2-$2342: mod_17e
	dc.w	$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e
	dc.w	$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e
	dc.w	$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e,$017e
	dc.w	$0055,$0055,$0055,$0055,$8055,$0055,$8055,$0055,$0055,$8055,$0055,$0055,$8055,$0055,$0055,$8055 ; text $2342-$2372: rt_det
	dc.w	$0055,$0055,$0055,$8055,$0055,$0055,$0055,$0055
	dc.w	$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f ; text $2372-$23f2: mod_17f
	dc.w	$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f
	dc.w	$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f
	dc.w	$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f,$017f
	dc.w	$0056,$0056,$0056,$0056,$8056,$0056,$8056,$0056,$8056,$0056,$0056,$0056,$0056 ; text $23f2-$240c: rt_upper
	dc.w	$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057 ; text $240c-$2476: rt_lower
	dc.w	$0057,$0057,$0057,$8057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057,$0057
	dc.w	$0057,$0057,$8057,$0057,$0057,$0057,$0057,$0057,$8057,$0057,$0057,$8057,$0057,$0057,$0057,$0057
	dc.w	$0057,$8057,$0057,$0057,$0057
	dc.w	$0058,$0058,$0058,$0058,$0058,$0058,$0058,$0058,$0058,$8058,$0058 ; text $2476-$248c: rt_mirror
	dc.w	$0059,$0059,$0059,$0059,$0059,$0059,$0059,$0059,$0059,$8059,$0059,$0059,$0059,$0059,$0059,$0059 ; text $248c-$24ae: rt_bitblt_convert
	dc.w	$0059
	dc.w	$005a,$005a,$005a,$005a,$005a,$005a,$005a,$005a,$005a,$805a,$005a,$005a,$005a,$005a,$005a,$005a ; text $24ae-$24d2: rt_bitblt_screen_to_screen
	dc.w	$005a,$005a
	dc.w	$005b,$005b,$005b,$005b		; text $24d2-$24da: rt_csrlin
	dc.w	$005c,$005c,$005c,$005c		; text $24da-$24e2: rt_pos
	dc.w	$005d,$005d,$005d,$005d,$005d	; text $24e2-$24ec: rt_err
	dc.w	$005e,$005e,$005e,$805e,$805e,$005e,$005e,$005e,$005e,$805e,$005e,$005e,$805e,$005e,$005e,$805e ; text $24ec-$2538: rt_erl
	dc.w	$805e,$005e,$005e,$005e,$005e,$005e,$805e,$005e,$005e,$805e,$005e,$005e,$005e,$005e,$005e,$005e
	dc.w	$805e,$005e,$005e,$005e,$005e,$005e
	dc.w	$005f,$005f,$005f,$005f,$805f,$005f,$005f,$805f,$005f,$805f,$005f,$005f,$005f,$005f,$005f ; text $2538-$2556: rt_err_str
	dc.w	$0156,$0156,$0156,$0156,$0156,$0156,$8156,$0156,$0156,$0156,$0156,$8156,$0156,$0156,$0156,$0156 ; text $2556-$257e: mod_156
	dc.w	$0156,$0156,$0156,$0156
	dc.w	$0060,$0060,$0060,$0060,$0060,$0060,$0060 ; text $257e-$258c: rt_memory
	dc.w	$0061,$0061,$0061,$0061,$0061,$0061,$0061,$0061 ; text $258c-$259c: rt_memory_string
	dc.w	$0062,$0062,$0062,$0062,$0062,$0062,$0062,$0062 ; text $259c-$25ac: rt_mousex
	dc.w	$81f7,$01f7			; text $25ac-$25b0: mod_1f7
	dc.w	$814b,$014b			; text $25b0-$25b4: mod_14b
	dc.w	$8166,$0166			; text $25b4-$25b8: mod_166
	dc.w	$81ea,$01ea			; text $25b8-$25bc: mod_1ea
	dc.w	$0063,$0063,$0063,$0063,$8063,$0063,$0063,$0063,$0063,$8063,$0063,$0063,$0063,$0063,$8063,$0063 ; text $25bc-$25f8: rt_mousey
	dc.w	$0063,$0063,$0063,$0063,$8063,$0063,$0063,$0063,$0063,$0063,$8063,$0063,$0063,$0063
	dc.w	$0189,$0189,$0189,$0189,$0189,$0189,$0189,$0189,$0189,$0189 ; text $25f8-$260c: mod_189
	dc.w	$0064,$0064,$0064,$0064,$8064,$0064,$0064,$0064,$0064,$8064,$0064,$0064,$0064,$0064,$0064,$8064 ; text $260c-$266c: rt_mousebut
	dc.w	$0064,$0064,$8064,$0064,$0064,$0064,$8064,$0064,$0064,$0064,$0064,$0064,$0064,$0064,$0064,$8064
	dc.w	$0064,$0064,$8064,$0064,$0064,$0064,$0064,$8064,$0064,$0064,$8064,$0064,$0064,$0064,$0064,$8064
	dc.w	$0065,$0065,$0065,$0065,$0065,$0065,$0065,$0065,$0065,$0065,$0065,$8065,$0065,$8065,$0065,$0065 ; text $266c-$26b6: rt_time
	dc.w	$0065,$0065,$8065,$0065,$0065,$0065,$8065,$8065,$0065,$0065,$0065,$0065,$0065,$0065,$0065,$0065
	dc.w	$0065,$0065,$0065,$0065,$8065
	dc.w	$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$8066,$0066,$8066,$0066,$0066 ; text $26b6-$271c: rt_date
	dc.w	$0066,$0066,$8066,$0066,$0066,$0066,$8066,$0066,$0066,$0066,$0066,$0066,$0066,$8066,$0066,$8066
	dc.w	$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$0066,$8066,$0066,$0066,$8066,$0066,$0066
	dc.w	$0066,$8066,$0066
	dc.w	$818a,$018a,$018a,$018a,$018a,$018a,$018a,$018a,$818a,$018a,$018a,$818a,$018a,$018a,$018a,$018a ; text $271c-$2750: mod_18a
	dc.w	$018a,$018a,$018a,$018a,$018a,$018a,$018a,$018a,$018a,$018a
	dc.w	$0067,$0067,$0067,$0067,$0067,$0067,$0067,$0067,$0067,$0067,$0067,$8067,$0067,$8067,$0067,$0067 ; text $2750-$2798: rt_eof
	dc.w	$0067,$0067,$8067,$0067,$0067,$0067,$8067,$0067,$0067,$0067,$0067,$0067,$0067,$8067,$0067,$8067
	dc.w	$0067,$0067,$0067,$8067
	dc.w	$0068,$0068,$0068,$0068,$0068,$8068,$0068,$8068,$0068 ; text $2798-$27aa: rt_lof
	dc.w	$0069,$0069,$0069,$0069,$0069,$8069,$0069,$8069,$0069 ; text $27aa-$27bc: rt_loc
	dc.w	$006a,$006a,$006a,$006a,$006a,$806a,$006a,$806a,$006a ; text $27bc-$27ce: rt_hex
	dc.w	$006b,$806b,$806b,$006b,$006b,$006b,$006b,$006b,$006b,$806b,$006b,$006b,$006b,$006b,$006b,$006b ; text $27ce-$2816: rt_oct
	dc.w	$006b,$006b,$006b,$806b,$006b,$006b,$006b,$006b,$006b,$006b,$006b,$006b,$006b,$806b,$006b,$006b
	dc.w	$006b,$006b,$006b,$006b
	dc.w	$006c,$006c,$006c,$006c,$006c,$006c ; text $2816-$2822: rt_bin
	dc.w	$006d,$006d,$006d,$006d,$806d,$006d,$006d,$006d,$006d,$006d,$006d,$006d,$006d,$006d,$806d,$006d ; text $2822-$2842: rt_fre
	dc.w	$006e,$006e,$006e,$806e,$006e,$006e,$006e,$006e,$006e,$806e,$006e,$006e,$806e,$006e,$006e,$006e ; text $2842-$286e: rt_lpos
	dc.w	$006e,$806e,$006e,$006e,$006e,$006e
	dc.w	$006f,$006f			; text $286e-$2872: rt_usr
	dc.w	$014a,$014a			; text $2872-$2876: mod_14a
	dc.w	$806f,$006f			; text $2876-$287a: rt_usr
	dc.w	$014a,$014a,$014a,$814a,$814a,$014a,$014a ; text $287a-$2888: mod_14a
	dc.w	$806f,$806f,$006f,$006f,$006f,$806f,$006f,$006f,$006f,$006f,$006f,$006f,$006f,$006f,$006f,$006f ; text $2888-$28a8: rt_usr
	dc.w	$0070,$0070,$0070,$8070,$0070,$0070,$0070,$0070 ; text $28a8-$28b8: rt_input_chars
	dc.w	$0071,$8071,$0071,$0071,$0071,$0071,$0071,$0071,$8071,$0071,$0071,$0071,$0071 ; text $28b8-$28d2: rt_inkey
	dc.w	$0072,$0072,$0072,$0072,$0072,$8072,$0072,$8072,$0072,$8072,$0072,$0072,$0072,$0072,$0072 ; text $28d2-$28f0: rt_chr
	dc.w	$0073,$0073,$0073,$0073,$0073,$0073,$8073,$0073,$8073,$0073,$0073,$0073,$8073,$0073,$0073,$0073 ; text $28f0-$2946: rt_val
	dc.w	$0073,$0073,$0073,$8073,$0073,$8073,$0073,$8073,$0073,$0073,$0073,$8073,$0073,$8073,$0073,$8073
	dc.w	$0073,$8073,$0073,$0073,$0073,$0073,$8073,$0073,$0073,$0073,$0073
	dc.w	$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$0074,$8074,$0074 ; text $2946-$2972: rt_string_fill
	dc.w	$0074,$0074,$0074,$0074,$0074,$0074
	dc.w	$0075,$0075,$8075,$0075		; text $2972-$297a: rt_instr
	dc.w	$0076,$0076,$0076,$8076,$0076,$0076,$8076,$8076,$0076,$0076,$0076,$0076,$0076,$0076,$8076,$0076 ; text $297a-$29cc: rt_point
	dc.w	$0076,$8076,$0076,$8076,$0076,$0076,$0076,$0076,$0076,$0076,$0076,$0076,$0076,$0076,$8076,$0076
	dc.w	$0076,$0076,$0076,$0076,$0076,$8076,$0076,$0076,$8076
	dc.w	$0077,$0077,$8077,$0077,$8077,$0077,$0077,$0077,$8077,$0077,$8077,$0077,$0077,$0077,$8077,$0077 ; text $29cc-$29f8: rt_space
	dc.w	$8077,$0077,$8077,$0077,$8077,$0077
	dc.w	$0078,$0078,$8078,$0078,$0078,$0078,$0078 ; text $29f8-$2a06: rt_tab
	dc.w	$0079,$0079,$8079,$0079,$0079,$0079,$0079 ; text $2a06-$2a14: rt_run_file
	dc.w	$007a,$007a,$807a,$007a,$007a,$007a,$007a ; text $2a14-$2a22: rt_exp_double
	dc.w	$007b,$007b,$807b,$007b,$007b,$007b,$007b ; text $2a22-$2a30: rt_exp_single
	dc.w	$007c,$007c,$007c,$007c,$007c,$807c,$007c,$007c,$007c,$007c ; text $2a30-$2a44: rt_ln_double
	dc.w	$007d,$007d,$007d,$007d,$807d,$007d,$007d,$007d,$007d ; text $2a44-$2a56: rt_ln_single
	dc.w	$007e,$007e,$807e,$007e,$007e,$007e,$007e ; text $2a56-$2a64: rt_log_double
	dc.w	$007f,$007f,$807f,$007f,$007f,$007f,$007f ; text $2a64-$2a72: rt_log_single
	dc.w	$0080,$0080,$8080,$0080,$0080,$0080,$0080 ; text $2a72-$2a80: rt_sqr_double
	dc.w	$0081,$0081,$0081,$0081,$0081,$0081,$0081,$0081,$8081,$0081,$0081,$0081,$0081,$0081,$8081,$0081 ; text $2a80-$2ac2: rt_sqr_single
	dc.w	$0081,$8081,$0081,$0081,$8081,$0081,$0081,$8081,$8081,$0081,$0081,$0081,$0081,$8081,$0081,$0081
	dc.w	$0081
	dc.w	$0082,$0082,$0082,$8082,$0082,$0082,$0082,$0082 ; text $2ac2-$2ad2: rt_mat_scalar_add
	dc.w	$0083,$0083,$0083,$8083,$0083,$0083,$0083,$0083 ; text $2ad2-$2ae2: rt_mat_copy
	dc.w	$0084,$0084,$8084,$0084,$0084,$0084,$0084 ; text $2ae2-$2af0: rt_fact_double
	dc.w	$0085,$0085,$8085,$0085,$0085,$0085,$0085 ; text $2af0-$2afe: rt_fact_single
	dc.w	$0086,$0086,$0086,$0086,$0086,$8086,$0086,$8086,$0086,$0086,$0086,$0086 ; text $2afe-$2b16: rt_fix_double
	dc.w	$0087,$0087,$0087,$0087,$8087,$0087,$8087,$0087,$0087,$0087,$0087 ; text $2b16-$2b2c: rt_fix_single
	dc.w	$0088,$0088,$0088,$0088,$8088,$0088,$0088,$0088,$0088,$0088,$0088 ; text $2b2c-$2b42: rt_frac_double
	dc.w	$0089,$0089,$8089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089,$0089 ; text $2b42-$2b6a: rt_frac_single
	dc.w	$0089,$0089,$0089,$0089
	dc.w	$8196,$0196			; text $2b6a-$2b6e: mod_196
	dc.w	$008a,$008a,$008a,$008a,$808a,$008a,$008a,$008a,$008a,$008a ; text $2b6e-$2b82: rt_mkd
	dc.w	$008b,$808b,$008b,$008b,$008b,$008b,$008b,$008b,$008b,$008b,$008b,$008b,$008b ; text $2b82-$2b9c: rt_cvd
	dc.w	$008c,$008c,$008c,$808c,$008c,$008c,$008c,$008c ; text $2b9c-$2bac: rt_mks
	dc.w	$008d,$808d,$008d,$008d,$008d,$008d,$008d,$008d,$008d,$008d ; text $2bac-$2bc0: rt_cvs
	dc.w	$008e,$008e,$008e,$808e,$008e,$008e,$008e,$008e ; text $2bc0-$2bd0: rt_mkil
	dc.w	$008f,$808f,$008f,$008f,$008f,$008f,$008f,$008f ; text $2bd0-$2be0: rt_cvil
	dc.w	$0090,$0090,$8090,$0090,$8090,$0090,$0090,$0090,$0090 ; text $2be0-$2bf2: rt_mki
	dc.w	$0091,$0091,$0091,$0091,$0091,$8091,$0091,$0091,$8091,$0091,$0091,$0091,$0091,$8091,$0091,$0091 ; text $2bf2-$2c16: rt_cvi
	dc.w	$0091,$0091
	dc.w	$0092,$0092,$0092,$8092,$0092,$0092,$0092,$0092,$0092,$0092,$0092,$0092,$0092,$0092,$0092,$8092 ; text $2c16-$2c6e: rt_rnd
	dc.w	$0092,$0092,$8092,$0092,$8092,$0092,$0092,$0092,$0092,$0092,$8092,$0092,$0092,$0092,$0092,$0092
	dc.w	$8092,$0092,$8092,$0092,$0092,$0092,$0092,$0092,$8092,$0092,$0092,$0092
	dc.w	$01fe,$01fe,$01fe,$01fe		; text $2c6e-$2c76: mod_1fe
	dc.w	$0093,$0093,$8093,$0093,$0093,$0093,$0093,$0093,$0093,$0093,$0093,$0093,$8093,$0093,$0093,$8093 ; text $2c76-$2cbc: rt_case_string
	dc.w	$0093,$8093,$0093,$0093,$0093,$0093,$0093,$0093,$0093,$0093,$8093,$0093,$8093,$0093,$0093,$0093
	dc.w	$0093,$0093,$0093
	dc.w	$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094 ; text $2cbc-$2da2: rt_next_double
	dc.w	$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$8094,$0094,$0094,$8094
	dc.w	$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$0094,$8094,$0094,$0094,$0094,$0094
	dc.w	$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$0094,$0094
	dc.w	$8094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$0094
	dc.w	$8094,$0094,$8094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$0094
	dc.w	$0094,$8094,$0094,$0094,$0094,$0094,$0094,$0094,$0094,$8094,$0094,$0094,$0094,$0094,$0094,$0094
	dc.w	$8094,$8094,$0094
	dc.w	$0095,$0095,$8095,$0095,$0095,$0095,$0095 ; text $2da2-$2db0: rt_next_single
	dc.w	$0096,$0096,$0096,$0096,$8096,$8096,$8096,$0096,$0096,$0096,$0096 ; text $2db0-$2dc6: rt_mat_add
	dc.w	$0098,$0098,$0098,$0098,$8098,$8098,$8098,$0098,$0098,$0098,$0098 ; text $2dc6-$2ddc: rt_sin_double
	dc.w	$009a,$009a,$009a,$009a,$809a,$809a,$809a,$009a,$009a,$009a,$009a ; text $2ddc-$2df2: rt_cos_double
	dc.w	$009c,$009c,$009c,$009c,$809c,$809c,$809c,$009c,$009c,$009c,$009c ; text $2df2-$2e08: rt_tan_double
	dc.w	$019c,$019c,$019c,$019c,$019c,$019c,$019c,$819c,$019c ; text $2e08-$2e1a: mod_19c
	dc.w	$00b6,$00b6,$00b6,$00b6,$80b6,$80b6,$80b6,$00b6,$00b6,$00b6,$00b6 ; text $2e1a-$2e30: rt_artanh_double
	dc.w	$00b8,$00b8,$00b8,$00b8,$80b8,$80b8,$80b8,$00b8,$00b8,$00b8,$00b8 ; text $2e30-$2e46: rt_arcoth_double
	dc.w	$00ba,$00ba,$00ba,$00ba,$80ba,$80ba,$80ba,$00ba,$00ba,$00ba,$00ba ; text $2e46-$2e5c: rt_sec_double
	dc.w	$0097,$0097,$0097,$0097,$8097,$8097,$8097,$0097,$0097,$0097,$0097 ; text $2e5c-$2e72: rt_mat_sub
	dc.w	$0099,$0099,$0099,$0099,$8099,$8099,$8099,$0099,$0099,$0099,$0099 ; text $2e72-$2e88: rt_sin_single
	dc.w	$009b,$009b,$009b,$009b,$809b,$809b,$809b,$009b,$009b,$009b,$009b ; text $2e88-$2e9e: rt_cos_single
	dc.w	$009d,$009d,$009d,$009d,$809d,$809d,$809d,$009d,$009d,$009d,$009d ; text $2e9e-$2eb4: rt_tan_single
	dc.w	$01a4,$01a4,$01a4,$01a4,$81a4,$01a4 ; text $2eb4-$2ec0: mod_1a4
	dc.w	$00b7,$00b7,$00b7,$00b7,$80b7,$80b7,$80b7,$00b7,$00b7,$00b7,$00b7 ; text $2ec0-$2ed6: rt_artanh_single
	dc.w	$00b9,$00b9,$00b9,$00b9,$80b9,$80b9,$80b9,$00b9,$00b9,$00b9,$00b9 ; text $2ed6-$2eec: rt_arcoth_single
	dc.w	$00bb,$00bb,$00bb,$00bb,$80bb,$80bb,$80bb,$00bb,$00bb,$00bb,$00bb ; text $2eec-$2f02: rt_sec_single
	dc.w	$009e,$009e,$809e,$009e,$009e,$009e,$809e,$809e,$009e,$009e,$009e ; text $2f02-$2f18: rt_cot_double
	dc.w	$009f,$009f,$809f,$009f,$009f,$009f,$809f,$809f,$009f,$009f,$009f ; text $2f18-$2f2e: rt_cot_single
	dc.w	$00a0,$00a0,$80a0,$00a0,$00a0,$00a0,$80a0,$80a0,$00a0,$00a0,$00a0 ; text $2f2e-$2f44: rt_arcsin_double
	dc.w	$00a1,$00a1,$80a1,$00a1,$00a1,$00a1,$80a1,$80a1,$00a1,$00a1,$00a1 ; text $2f44-$2f5a: rt_arcsin_single
	dc.w	$01ac,$01ac,$01ac,$01ac,$01ac,$01ac,$01ac,$81ac,$01ac ; text $2f5a-$2f6c: mod_1ac
	dc.w	$01ad,$01ad,$01ad,$01ad,$81ad,$01ad ; text $2f6c-$2f78: mod_1ad
	dc.w	$00a2,$00a2,$80a2,$00a2,$00a2,$00a2,$80a2,$80a2,$00a2,$00a2,$00a2 ; text $2f78-$2f8e: rt_arccos_double
	dc.w	$00a3,$00a3,$80a3,$00a3,$00a3,$00a3,$80a3,$80a3,$00a3,$00a3,$00a3 ; text $2f8e-$2fa4: rt_arccos_single
	dc.w	$00a4,$00a4,$80a4,$00a4,$00a4,$00a4,$80a4,$80a4,$00a4,$00a4,$00a4 ; text $2fa4-$2fba: rt_atn_double
	dc.w	$00a5,$00a5,$80a5,$00a5,$00a5,$00a5,$80a5,$80a5,$00a5,$00a5,$00a5 ; text $2fba-$2fd0: rt_atn_single
	dc.w	$00a6,$00a6,$80a6,$00a6,$00a6,$00a6,$00a6 ; text $2fd0-$2fde: rt_arccot_double
	dc.w	$00a7,$00a7,$80a7,$00a7,$00a7,$00a7,$00a7 ; text $2fde-$2fec: rt_arccot_single
	dc.w	$00a8,$00a8,$80a8,$00a8,$00a8,$00a8,$00a8 ; text $2fec-$2ffa: rt_sinh_double
	dc.w	$00a9,$00a9,$80a9,$00a9,$00a9,$00a9,$00a9 ; text $2ffa-$3008: rt_sinh_single
	dc.w	$00aa,$00aa,$80aa,$00aa,$00aa,$00aa,$00aa ; text $3008-$3016: rt_cosh_double
	dc.w	$00ab,$00ab,$80ab,$00ab,$00ab,$00ab,$00ab ; text $3016-$3024: rt_cosh_single
	dc.w	$00ac,$00ac,$80ac,$00ac,$00ac,$00ac,$00ac ; text $3024-$3032: rt_tanh_double
	dc.w	$00ad,$00ad,$80ad,$00ad,$00ad,$00ad,$00ad ; text $3032-$3040: rt_tanh_single
	dc.w	$00ae,$00ae,$80ae,$00ae,$00ae,$00ae,$00ae ; text $3040-$304e: rt_coth_double
	dc.w	$00af,$00af,$80af,$00af,$00af,$00af,$00af ; text $304e-$305c: rt_coth_single
	dc.w	$00b0,$00b0,$80b0,$00b0,$00b0,$00b0,$00b0 ; text $305c-$306a: rt_sech_double
	dc.w	$00b1,$00b1,$80b1,$00b1,$00b1,$00b1,$00b1 ; text $306a-$3078: rt_sech_single
	dc.w	$00b2,$00b2,$80b2,$00b2,$00b2,$00b2,$00b2 ; text $3078-$3086: rt_cosech_double
	dc.w	$00b3,$00b3,$80b3,$00b3,$00b3,$00b3,$00b3 ; text $3086-$3094: rt_cosech_single
	dc.w	$00b4,$00b4,$80b4,$00b4,$00b4,$00b4,$00b4 ; text $3094-$30a2: rt_arsinh_double
	dc.w	$00b5,$00b5,$80b5,$00b5,$00b5,$00b5,$00b5 ; text $30a2-$30b0: rt_arsinh_single
	dc.w	$00bc,$00bc,$80bc,$00bc		; text $30b0-$30b8: rt_cosec_double
	dc.w	$00bd,$00bd,$00bd,$00bd,$00bd,$80bd,$00bd,$00bd,$80bd,$00bd,$00bd,$80bd,$00bd,$00bd,$80bd,$00bd ; text $30b8-$311a: rt_cosec_single
	dc.w	$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$80bd,$00bd,$80bd,$00bd,$00bd,$00bd,$00bd,$00bd
	dc.w	$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$80bd,$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$00bd,$80bd
	dc.w	$00bd
	dc.w	$00be,$00be,$00be,$80be,$00be,$00be,$00be,$80be,$00be,$00be,$00be,$80be,$00be,$00be,$00be,$00be ; text $311a-$3150: rt_mode_lprint
	dc.w	$00be,$80be,$00be,$80be,$00be,$80be,$00be,$00be,$00be,$80be,$00be
	dc.w	$00bf,$00bf,$00bf		; text $3150-$3156: rt_mat_div
	dc.w	$00c0,$00c0,$00c0,$00c0,$80c0,$00c0,$80c0,$00c0,$00c0,$00c0,$00c0,$00c0,$80c0,$00c0,$00c0,$00c0 ; text $3156-$317a: rt_clear_mem
	dc.w	$00c0,$00c0
	dc.w	$00c1,$00c1,$00c1,$00c1,$80c1,$00c1,$00c1,$00c1,$00c1,$00c1,$80c1,$00c1,$00c1,$00c1,$00c1,$00c1 ; text $317a-$319a: rt_read
	dc.w	$00c2,$00c2,$00c2,$00c2,$00c2,$00c2,$00c2 ; text $319a-$31a8: rt_mouseon
	dc.w	$01c3,$01c3,$01c3,$01c3,$01c3,$01c3,$81c3,$81c3,$01c3,$01c3,$01c3 ; text $31a8-$31be: mod_1c3
	dc.w	$00c3,$00c3,$00c3,$00c3,$00c3,$00c3,$00c3,$80c3 ; text $31be-$31ce: rt_mouseoff
	dc.w	$00c4,$00c4,$00c4,$00c4,$00c4,$00c4,$00c4,$80c4 ; text $31ce-$31de: rt_gemdos
	dc.w	$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5 ; text $31de-$326e: rt_bios
	dc.w	$80c5,$00c5,$80c5,$00c5,$00c5,$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5
	dc.w	$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$00c5,$80c5,$00c5,$00c5,$00c5
	dc.w	$80c5,$00c5,$00c5,$00c5,$00c5,$00c5,$00c5,$80c5,$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$00c5,$00c5
	dc.w	$00c5,$00c5,$80c5,$00c5,$00c5,$00c5,$80c5,$00c5
	dc.w	$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4 ; text $326e-$32a6: mod_1c4
	dc.w	$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4,$01c4
	dc.w	$014a,$014a			; text $32a6-$32aa: mod_14a
	dc.w	$01eb,$01eb,$01eb,$01eb		; text $32aa-$32b2: mod_1eb
	dc.w	$014a,$014a,$814a,$014a		; text $32b2-$32ba: mod_14a
	dc.w	$01eb				; text $32ba-$32bc: mod_1eb
	dc.w	$0180,$0180,$0180,$0180,$8180,$0180,$0180,$0180,$8180,$0180,$0180,$0180,$0180,$8180,$0180,$0180 ; text $32bc-$32fc: mod_180
	dc.w	$8180,$0180,$8180,$0180,$0180,$8180,$0180,$0180,$0180,$0180,$0180,$0180,$0180,$0180,$0180,$0180
	dc.w	$01ed,$01ed,$01ed,$01ed,$01ed,$01ed,$81ed,$01ed,$01ed,$81ed,$01ed,$01ed,$01ed,$01ed ; text $32fc-$3318: mod_1ed
	dc.w	$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6 ; text $3318-$3364: rt_xbios
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$80c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6
	dc.w	$80c6,$00c6,$00c6,$00c6,$80c6,$00c6
	dc.w	$01c5,$01c5,$81c5,$01c5		; text $3364-$336c: mod_1c5
	dc.w	$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$80c6,$00c6 ; text $336c-$337c: rt_xbios
	dc.w	$01c6,$01c6,$81c6,$01c6,$01c6,$01c6,$81c6,$01c6,$01c6,$01c6,$81c6,$01c6,$01c6,$01c6,$81c6,$01c6 ; text $337c-$33a4: mod_1c6
	dc.w	$01c6,$01c6,$81c6,$01c6
	dc.w	$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6 ; text $33a4-$3400: rt_xbios
	dc.w	$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$80c6,$80c6
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6
	dc.w	$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5 ; text $3400-$344a: mod_1c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$81c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$80c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6 ; text $344a-$351a: rt_xbios
	dc.w	$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6
	dc.w	$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6
	dc.w	$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6
	dc.w	$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$80c6,$00c6
	dc.w	$00c6,$00c6,$00c6,$80c6,$00c6,$80c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6,$00c6
	dc.w	$00c6,$00c6,$00c6,$00c6,$80c6,$00c6,$00c6,$00c6
	dc.w	$01c6,$01c6,$01c6,$81c6,$01c6,$01c6,$01c6,$01c6,$01c6,$01c6,$01c6,$01c6 ; text $351a-$3532: mod_1c6
	dc.w	$00c7,$00c7,$00c7,$00c7,$00c7,$00c7 ; text $3532-$353e: rt_fileselect
	dc.w	$00c8,$00c8,$00c8,$00c8,$00c8,$00c8,$00c8,$00c8,$00c8,$00c8,$80c8,$00c8,$00c8,$00c8,$00c8,$00c8 ; text $353e-$3566: rt_open
	dc.w	$00c8,$00c8,$00c8,$00c8
	dc.w	$00c9,$00c9,$00c9		; text $3566-$356c: rt_field_channel
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$80ca,$80ca ; text $356c-$3658: rt_field_item
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca
	dc.w	$80ca,$00ca,$00ca,$00ca,$80ca,$00ca,$80ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$00ca
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca
	dc.w	$00ca,$80ca,$00ca,$00ca,$80ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$00ca,$80ca,$00ca,$00ca
	dc.w	$00ca,$00ca,$00ca,$00ca,$00ca,$00ca
	dc.w	$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$80cb,$00cb,$80cb,$00cb,$80cb,$00cb,$00cb ; text $3658-$36ba: rt_field_skip
	dc.w	$00cb,$00cb,$00cb,$00cb,$80cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$80cb,$00cb,$00cb,$00cb
	dc.w	$00cb,$80cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb,$80cb,$00cb,$00cb,$00cb,$00cb,$00cb,$00cb
	dc.w	$00cb
	dc.w	$01ee,$01ee,$01ee,$81ee,$01ee,$01ee,$81ee,$01ee,$01ee,$81ee,$01ee,$01ee,$01ee,$01ee,$01ee,$81ee ; text $36ba-$36e4: mod_1ee
	dc.w	$01ee,$81ee,$01ee,$01ee,$01ee
	dc.w	$0181,$0181,$0181,$0181,$8181,$0181,$8181,$0181,$0181,$0181 ; text $36e4-$36f8: mod_181
	dc.w	$0183,$0183,$0183,$0183,$8183,$0183,$0183,$0183,$0183,$0183 ; text $36f8-$370c: mod_183
	dc.w	$80cc,$00cc,$80cc,$00cc,$00cc,$00cc,$00cc,$00cc,$00cc,$00cc,$00cc,$00cc,$80cc,$00cc,$80cc,$00cc ; text $370c-$3732: rt_get_record
	dc.w	$00cc,$00cc,$80cc
	dc.w	$80cd,$00cd,$80cd,$00cd,$00cd,$00cd,$00cd,$80cd,$00cd,$00cd,$00cd,$00cd,$00cd,$00cd,$80cd,$00cd ; text $3732-$375c: rt_put_record
	dc.w	$80cd,$00cd,$00cd,$00cd,$80cd
	dc.w	$00ce,$00ce,$00ce,$80ce,$00ce,$00ce,$00ce,$00ce ; text $375c-$376c: rt_bload
	dc.w	$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7 ; text $376c-$3c38: mod_1c7
	dc.w	$81c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7
	dc.w	$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7
	dc.w	$81c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7
	dc.w	$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7
	dc.w	$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7,$81c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$81c7,$01c7,$81c7,$81c7
	dc.w	$81c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$81c7,$01c7,$81c7,$01c7,$81c7
	dc.w	$01c7,$81c7,$81c7,$01c7,$81c7,$81c7,$01c7,$81c7,$01c7,$81c7,$81c7,$81c7,$01c7,$01c7,$81c7,$01c7
	dc.w	$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7
	dc.w	$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7,$81c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$01c7,$01c7,$01c7,$01c7,$01c7,$01c7
	dc.w	$80d3,$00d3,$00d3,$00d3,$00d3,$80d3,$00d3,$80d3,$00d3,$00d3,$00d3 ; text $3c38-$3c4e: rt_sort_asc_to
	dc.w	$01c8,$01c8,$01c8,$01c8,$81c8,$01c8,$01c8,$81c8,$01c8,$01c8,$01c8,$01c8,$81c8,$01c8,$01c8,$01c8 ; text $3c4e-$3c7a: mod_1c8
	dc.w	$81c8,$01c8,$81c8,$01c8,$01c8,$01c8
	dc.w	$01d2,$01d2,$01d2,$01d2,$81d2,$81d2,$01d2,$01d2,$01d2,$81d2,$81d2,$01d2,$01d2,$01d2,$01d2,$81d2 ; text $3c7a-$3cbe: mod_1d2
	dc.w	$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2
	dc.w	$01d2,$01d2
	dc.w	$80d4,$00d4,$00d4,$00d4,$00d4,$00d4,$00d4,$00d4,$00d4,$80d4,$00d4,$00d4,$00d4,$00d4,$00d4,$00d4 ; text $3cbe-$3cf2: rt_sort_desc_to
	dc.w	$00d4,$00d4,$80d4,$00d4,$00d4,$80d4,$00d4,$00d4,$80d4,$00d4
	dc.w	$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2 ; text $3cf2-$3e54: mod_1d2
	dc.w	$01d2,$01d2,$01d2,$81d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$81d2,$01d2,$01d2
	dc.w	$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2
	dc.w	$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$81d2
	dc.w	$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2
	dc.w	$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$81d2,$81d2,$01d2,$01d2,$01d2
	dc.w	$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$81d2,$01d2,$01d2,$01d2,$81d2
	dc.w	$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2
	dc.w	$01d2,$01d2,$01d2,$81d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2
	dc.w	$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$01d2,$81d2
	dc.w	$81d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$01d2,$81d2,$01d2,$01d2,$01d2,$81d2,$01d2,$81d2
	dc.w	$01d2
	dc.w	$00d5,$00d5,$00d5,$00d5,$80d5,$00d5,$00d5,$00d5,$00d5,$00d5,$00d5,$00d5,$00d5,$00d5,$80d5,$00d5 ; text $3e54-$3e8a: rt_kill
	dc.w	$00d5,$80d5,$00d5,$80d5,$00d5,$00d5,$80d5,$00d5,$80d5,$00d5,$00d5
	dc.w	$00d6,$00d6,$00d6,$00d6,$80d6,$00d6,$00d6,$00d6,$00d6,$00d6,$00d6,$00d6,$00d6,$00d6,$80d6,$00d6 ; text $3e8a-$3ec4: rt_copy
	dc.w	$00d6,$00d6,$00d6,$00d6,$80d6,$00d6,$80d6,$00d6,$80d6,$00d6,$80d6,$00d6,$00d6
	dc.w	$00d7,$80d7,$00d7		; text $3ec4-$3eca: rt_lset
	dc.w	$00d8,$80d8,$00d8		; text $3eca-$3ed0: rt_rset
	dc.w	$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$80d9,$00d9,$00d9,$00d9 ; text $3ed0-$3f5e: rt_line_color
	dc.w	$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$80d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$80d9
	dc.w	$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$80d9,$00d9,$00d9,$00d9,$00d9,$00d9,$80d9,$00d9,$00d9
	dc.w	$80d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9
	dc.w	$00d9,$00d9,$00d9,$00d9,$00d9,$00d9,$00d9
	dc.w	$00da,$00da,$00da,$00da,$00da,$00da,$00da,$00da,$00da,$00da ; text $3f5e-$3f72: rt_line_style
	dc.w	$00db,$00db,$00db,$00db,$00db,$00db,$00db,$00db,$00db,$00db,$00db ; text $3f72-$3f88: rt_sprite_pos
	dc.w	$00dc,$00dc,$00dc,$00dc,$00dc,$00dc,$00dc,$00dc,$00dc,$80dc,$00dc,$00dc,$00dc,$00dc ; text $3f88-$3fa4: rt_sprite_data
	dc.w	$00dd,$00dd,$00dd,$00dd,$80dd,$80dd,$00dd,$00dd,$00dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$00dd ; text $3fa4-$4064: rt_sprite_colors
	dc.w	$00dd,$80dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$80dd,$00dd,$80dd,$00dd,$00dd,$80dd
	dc.w	$00dd,$80dd,$00dd,$00dd,$80dd,$00dd,$80dd,$00dd,$80dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$00dd
	dc.w	$00dd,$80dd,$00dd,$00dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd
	dc.w	$00dd,$00dd,$00dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$80dd
	dc.w	$00dd,$80dd,$00dd,$00dd,$00dd,$80dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd,$00dd
	dc.w	$00de,$00de,$00de		; text $4064-$406a: rt_restore
	dc.w	$00df,$00df,$00df		; text $406a-$4070: rt_files
	dc.w	$00e0,$00e0,$00e0		; text $4070-$4076: rt_on_help_gosub
	dc.w	$00e1,$00e1,$00e1,$00e1,$80e1,$00e1,$80e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1,$00e1 ; text $4076-$4098: rt_on_key_gosub
	dc.w	$00e1
	dc.w	$00e2,$00e2,$00e2,$00e2,$00e2,$00e2,$00e2,$80e2,$00e2,$00e2,$00e2,$00e2,$80e2,$00e2,$00e2,$00e2 ; text $4098-$40e6: rt_on_mousebut_gosub
	dc.w	$00e2,$00e2,$80e2,$00e2,$00e2,$00e2,$00e2,$00e2,$00e2,$00e2,$80e2,$00e2,$80e2,$00e2,$00e2,$00e2
	dc.w	$00e2,$00e2,$80e2,$00e2,$00e2,$00e2,$00e2
	dc.w	$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$80e3,$00e3,$00e3,$00e3,$00e3,$00e3 ; text $40e6-$4126: rt_on_timer_gosub
	dc.w	$00e3,$00e3,$00e3,$00e3,$80e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$00e3,$80e3,$00e3,$00e3,$00e3
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4 ; text $4126-$4244: rt_mat_identity
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$80e4,$00e4,$00e4,$80e4,$00e4,$00e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4
	dc.w	$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4
	dc.w	$00e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4,$80e4,$00e4,$00e4,$00e4,$00e4
	dc.w	$0148,$8148,$0148,$0148,$0148,$0148 ; text $4244-$4250: mod_148
	dc.w	$00e5,$80e5,$80e5,$00e5,$00e5,$80e5,$80e5,$00e5,$80e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5 ; text $4250-$42c6: rt_mat_scalar_mul
	dc.w	$80e5,$00e5,$00e5,$80e5,$00e5,$00e5,$80e5,$80e5,$00e5,$00e5,$00e5,$00e5,$00e5,$80e5,$00e5,$00e5
	dc.w	$80e5,$00e5,$00e5,$80e5,$00e5,$00e5,$80e5,$00e5,$80e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5
	dc.w	$80e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5,$00e5,$80e5,$00e5
	dc.w	$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$80e6,$00e6,$80e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6 ; text $42c6-$4330: rt_mat_mul
	dc.w	$00e6,$00e6,$00e6,$80e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$80e6,$00e6
	dc.w	$00e6,$80e6,$00e6,$00e6,$80e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$00e6,$80e6,$00e6,$00e6,$00e6
	dc.w	$80e6,$00e6,$00e6,$00e6,$00e6
	dc.w	$00e7,$00e7,$00e7,$00e7,$80e7,$00e7,$00e7,$00e7,$00e7,$00e7,$00e7,$00e7,$00e7,$80e7,$00e7,$00e7 ; text $4330-$436c: rt_mat_clear
	dc.w	$00e7,$80e7,$00e7,$00e7,$00e7,$00e7,$80e7,$00e7,$00e7,$00e7,$00e7,$00e7,$00e7,$00e7
	dc.w	$8140,$0140			; text $436c-$4370: mod_140
	dc.w	$00e8,$00e8			; text $4370-$4374: rt_mat_inv
	dc.w	$81c2,$01c2,$01c2,$01c2,$81c2,$01c2,$01c2,$81c2,$01c2,$81c2,$01c2,$01c2,$01c2,$81c2,$01c2,$01c2 ; text $4374-$43ac: mod_1c2
	dc.w	$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2,$01c2
	dc.w	$00e9				; text $43ac-$43ae: rt_resume
	dc.w	$01ef,$01ef,$01ef,$01ef,$01ef,$01ef,$01ef,$01ef,$01ef,$81ef,$01ef ; text $43ae-$43c4: mod_1ef
	dc.w	$00ea,$00ea,$00ea,$00ea,$00ea,$00ea,$00ea,$80ea,$00ea,$00ea,$00ea,$00ea,$80ea,$00ea,$00ea,$80ea ; text $43c4-$43e6: rt_mode_date
	dc.w	$00ea
	dc.w	$00eb,$00eb,$00eb,$00eb,$00eb,$00eb,$00eb,$00eb,$00eb,$00eb ; text $43e6-$43fa: rt_mode_write
	dc.w	$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec ; text $43fa-$44de: rt_locate
	dc.w	$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$80ec,$00ec,$00ec,$80ec,$00ec,$00ec,$00ec,$00ec,$00ec
	dc.w	$00ec,$00ec
	dc.w	$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed ; text $44de-$4520: rt_ipl
	dc.w	$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$00ed,$80ed
	dc.w	$00ed
	dc.w	$00ee,$80ee,$00ee,$00ee,$80ee,$00ee,$80ee,$00ee,$00ee,$80ee,$00ee,$00ee,$00ee,$00ee,$00ee,$00ee ; text $4520-$4548: rt_vdi_call
	dc.w	$80ee,$00ee,$00ee,$00ee
	dc.w	$01cf,$01cf,$01cf,$01cf,$01cf,$81cf,$81cf,$01cf,$81cf,$81cf,$01cf,$01cf,$01cf,$81cf,$01cf,$01cf ; text $4548-$4582: mod_1cf
	dc.w	$01cf,$01cf,$81cf,$01cf,$81cf,$01cf,$81cf,$01cf,$01cf,$01cf,$01cf,$01cf,$01cf
	dc.w	$00ef,$80ef,$00ef,$00ef,$80ef,$00ef,$80ef,$00ef,$00ef,$80ef,$00ef,$80ef,$00ef,$00ef,$80ef,$00ef ; text $4582-$45bc: rt_aes_call
	dc.w	$00ef,$80ef,$00ef,$00ef,$00ef,$00ef,$00ef,$00ef,$00ef,$80ef,$00ef,$00ef,$00ef
	dc.w	$8157,$0157			; text $45bc-$45c0: mod_157
	dc.w	$00f0,$00f0,$00f0,$00f0,$00f0,$80f0,$00f0,$00f0,$00f0,$00f0,$00f0,$00f0,$00f0,$00f0,$00f0,$80f0 ; text $45c0-$45f8: rt_time_set
	dc.w	$00f0,$00f0,$80f0,$00f0,$00f0,$80f0,$00f0,$80f0,$00f0,$80f0,$00f0,$00f0
	dc.w	$00f1,$00f1,$00f1,$00f1,$00f1,$00f1,$00f1,$00f1,$00f1,$80f1 ; text $45f8-$460c: rt_date_set
	dc.w	$00f2,$00f2,$00f2,$00f2,$00f2,$00f2,$00f2,$00f2,$00f2,$00f2,$00f2 ; text $460c-$4622: rt_mid_assign
	dc.w	$01d0,$01d0,$01d0,$01d0,$01d0,$01d0,$81d0,$01d0 ; text $4622-$4632: mod_1d0
	dc.w	$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$80f3,$80f3,$00f3,$00f3 ; text $4632-$4664: rt_draw
	dc.w	$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$00f3,$80f3,$00f3
	dc.w	$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$00f4,$80f4,$00f4 ; text $4664-$4680: rt_draw_to
	dc.w	$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$00f5,$80f5,$00f5 ; text $4680-$469c: rt_box
	dc.w	$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$00f6,$80f6,$00f6 ; text $469c-$46b8: rt_pbox
	dc.w	$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7 ; text $46b8-$46f2: rt_rbox
	dc.w	$00f7,$80f7,$00f7,$80f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$00f7,$80f7,$00f7
	dc.w	$00f8,$00f8,$00f8		; text $46f2-$46f8: rt_prbox
	dc.w	$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9,$00f9 ; text $46f8-$471e: rt_clip_set
	dc.w	$00f9,$80f9,$00f9
	dc.w	$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$00fa,$80fa,$00fa ; text $471e-$473e: rt_circle
	dc.w	$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb,$00fb ; text $473e-$4766: rt_circle_arc
	dc.w	$00fb,$00fb,$80fb,$00fb
	dc.w	$00fc,$00fc,$00fc		; text $4766-$476c: rt_pcircle
	dc.w	$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd,$00fd ; text $476c-$4792: rt_pcircle_pie
	dc.w	$00fd,$80fd,$00fd
	dc.w	$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe,$00fe ; text $4792-$47ba: rt_ellipse
	dc.w	$00fe,$00fe,$80fe,$00fe
	dc.w	$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff,$00ff ; text $47ba-$47e0: rt_ellipse_arc
	dc.w	$00ff,$80ff,$00ff
	dc.w	$0100,$8100,$0100		; text $47e0-$47e6: rt_pellipse
	dc.w	$0101,$0101,$0101,$0101,$8101,$0101,$0101,$0101,$0101,$0101,$0101,$0101,$8101,$0101 ; text $47e6-$4802: rt_pellipse_pie
	dc.w	$0102,$8102,$0102		; text $4802-$4808: rt_text_color
	dc.w	$0103,$0103,$0103,$0103,$0103,$8103,$0103,$0103,$0103,$0103,$0103,$0103,$0103,$8103,$0103 ; text $4808-$4826: rt_text_height
	dc.w	$01d1,$01d1,$01d1,$01d1,$81d1,$01d1,$01d1,$01d1,$81d1,$01d1,$01d1,$81d1,$01d1,$01d1 ; text $4826-$4842: mod_1d1
	dc.w	$0104,$0104,$0104,$0104,$0104,$0104,$8104,$0104,$0104,$0104,$0104,$0104,$0104,$0104,$0104,$0104 ; text $4842-$4866: rt_text_style
	dc.w	$8104,$0104
	dc.w	$0105,$8105,$0105		; text $4866-$486c: rt_text
	dc.w	$0106,$0106,$0106,$0106,$0106,$0106,$0106,$0106,$0106,$0106,$8106,$0106,$0106,$0106,$8106,$0106 ; text $486c-$488c: rt_text_justified
	dc.w	$0107,$0107,$0107,$0107,$0107,$0107,$0107,$0107,$0107,$0107,$0107,$0107,$8107,$0107 ; text $488c-$48a8: rt_fill_color
	dc.w	$0108,$0108,$0108,$8108,$0108,$8108,$0108,$0108,$8108,$8108,$0108,$0108,$0108,$0108,$0108,$8108 ; text $48a8-$48ce: rt_fill_style
	dc.w	$0108,$0108,$0108
	dc.w	$0109,$0109,$0109,$8109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$8109 ; text $48ce-$492a: rt_fill
	dc.w	$0109,$0109,$0109,$8109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$0109,$8109,$8109,$8109
	dc.w	$0109,$0109,$8109,$0109,$0109,$8109,$8109,$8109,$0109,$0109,$0109,$0109,$0109,$0109
	dc.w	$810a,$010a,$010a,$010a,$010a,$010a,$010a,$010a,$010a,$810a,$010a,$010a,$010a,$010a,$010a,$010a ; text $492a-$4958: rt_fre_block
	dc.w	$010a,$810a,$010a,$010a,$010a,$810a,$010a
	dc.w	$010b,$010b,$010b,$010b,$010b,$010b,$810b,$010b,$010b,$810b,$010b,$010b,$010b,$010b,$010b,$810b ; text $4958-$49a0: rt_common
	dc.w	$010b,$010b,$810b,$010b,$010b,$010b,$010b,$010b,$010b,$010b,$010b,$810b,$010b,$810b,$010b,$010b
	dc.w	$010b,$010b,$010b,$010b
	dc.w	$010c,$810c,$010c		; text $49a0-$49a6: rt_backup
	dc.w	$810d,$010d,$010d,$010d,$010d,$010d,$810d,$010d,$010d,$010d,$010d,$810d,$010d,$010d,$010d,$810d ; text $49a6-$49da: rt_name_as
	dc.w	$010d,$010d,$010d,$010d,$010d,$010d,$810d,$010d,$010d,$010d
	dc.w	$810e,$010e,$010e,$010e,$010e,$810e,$010e,$810e,$010e,$010e,$010e ; text $49da-$49f0: rt_clip_off
	dc.w	$810f,$010f,$010f,$010f,$010f,$810f,$010f,$810f,$010f,$010f,$010f ; text $49f0-$4a06: rt_chdir
	dc.w	$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110,$0110 ; text $4a06-$4a38: rt_mkdir
	dc.w	$0110,$8110,$0110,$0110,$0110,$0110,$0110,$0110,$0110
	dc.w	$0111				; text $4a38-$4a3a: rt_rmdir
	dc.w	$0112,$0112,$8112,$0112,$0112,$0112 ; text $4a3a-$4a46: rt_form_alert
	dc.w	$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$8113 ; text $4a46-$4a92: rt_hcopy_text
	dc.w	$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$0113,$8113,$0113,$0113,$0113,$0113,$0113
	dc.w	$8113,$0113,$0113,$0113,$0113,$0113
	dc.w	$0114,$8114,$0114		; text $4a92-$4a98: rt_hcopy
	dc.w	$0115,$0115,$0115,$0115,$0115,$8115,$0115,$8115,$0115,$0115,$0115,$8115,$0115,$8115,$0115,$0115 ; text $4a98-$4ac0: rt_wvbl
	dc.w	$0115,$0115,$8115,$0115
	dc.w	$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116,$0116 ; text $4ac0-$4ae2: rt_cls
	dc.w	$0116
	dc.w	$01d3,$01d3,$01d3,$01d3,$81d3,$01d3,$81d3,$01d3,$01d3,$01d3,$01d3,$01d3,$01d3,$01d3 ; text $4ae2-$4afe: mod_1d3
	dc.w	$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$0117,$8117 ; text $4afe-$4b1a: rt_wait
	dc.w	$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118 ; text $4b1a-$4b56: rt_tune
	dc.w	$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118,$0118
	dc.w	$8119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119 ; text $4b56-$4b86: rt_volume
	dc.w	$0119,$0119,$0119,$0119,$0119,$0119,$0119,$0119
	dc.w	$011a,$011a,$011a,$011a,$011a,$011a,$011a,$011a,$011a,$011a,$811a,$011a,$011a,$011a,$011a,$011a ; text $4b86-$4bdc: rt_volume_envelope
	dc.w	$011a,$011a,$011a,$011a,$011a,$011a,$011a,$811a,$011a,$011a,$011a,$811a,$011a,$011a,$811a,$011a
	dc.w	$811a,$011a,$011a,$811a,$011a,$811a,$011a,$011a,$011a,$011a,$011a
	dc.w	$011b,$811b,$011b		; text $4bdc-$4be2: rt_noise
	dc.w	$011c,$011c,$011c,$811c,$011c,$011c,$011c,$011c,$811c,$011c,$011c,$011c,$011c,$811c,$011c,$011c ; text $4be2-$4c12: rt_mid
	dc.w	$011c,$011c,$011c,$011c,$011c,$011c,$811c,$011c
	dc.w	$011d,$811d,$011d		; text $4c12-$4c18: rt_text_rotation
	dc.w	$011e,$011e,$011e,$011e,$011e,$011e,$011e,$011e,$811e,$011e ; text $4c18-$4c2c: rt_fill_pattern
	dc.w	$011f,$011f,$011f,$011f,$011f,$011f,$011f,$011f,$011f,$011f ; text $4c2c-$4c40: rt_line_pattern
	dc.w	$0120,$0120,$8120,$0120,$0120,$0120,$0120,$0120,$8120,$0120,$8120,$0120,$8120,$0120,$0120,$0120 ; text $4c40-$4caa: rt_line_width
	dc.w	$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$8120,$0120
	dc.w	$0120,$0120,$0120,$8120,$0120,$0120,$0120,$0120,$0120,$0120,$0120,$8120,$0120,$0120,$8120,$8120
	dc.w	$8120,$0120,$0120,$0120,$0120
	dc.w	$0121,$0121,$0121,$0121,$0121,$0121,$0121,$0121,$0121,$8121,$0121,$0121,$0121,$0121,$8121,$0121 ; text $4caa-$4cdc: rt_ndc_window
	dc.w	$0121,$0121,$8121,$0121,$8121,$0121,$0121,$0121,$0121
	dc.w	$0122,$0122,$0122,$0122,$0122,$0122,$0122,$0122,$0122,$0122,$8122,$0122,$0122,$0122,$8122,$0122 ; text $4cdc-$4d14: rt_exec
	dc.w	$0122,$0122,$8122,$0122,$8122,$0122,$0122,$0122,$8122,$0122,$0122,$0122
	dc.w	$0123,$0123,$0123,$0123,$0123,$0123,$0123,$0123,$0123,$0123,$8123,$0123,$0123,$0123,$8123,$0123 ; text $4d14-$4d4c: rt_seek
	dc.w	$0123,$0123,$8123,$0123,$8123,$0123,$0123,$0123,$8123,$0123,$0123,$0123
	dc.w	$0124,$0124,$0124,$0124,$0124,$0124,$0124,$0124,$0124,$0124,$0124,$8124,$8124,$0124,$8124,$0124 ; text $4d4c-$4d6c: rt_get_block
	dc.w	$0125,$0125,$0125,$0125,$0125,$0125,$0125,$0125,$0125,$0125,$0125,$8125,$8125,$0125,$8125,$0125 ; text $4d6c-$4d8c: rt_put_block
	dc.w	$0126,$0126,$0126,$0126,$0126,$0126,$0126,$0126,$0126,$8126,$0126 ; text $4d8c-$4da2: rt_polygon
	dc.w	$0127				; text $4da2-$4da4: rt_ppolygon
	dc.w	$0128,$0128,$8128,$0128,$0128,$0128,$0128,$0128,$0128,$0128,$8128,$0128,$0128,$0128,$8128,$0128 ; text $4da4-$4de8: rt_outline
	dc.w	$0128,$0128,$0128,$0128,$0128,$8128,$0128,$0128,$0128,$0128,$8128,$0128,$0128,$0128,$0128,$0128
	dc.w	$0128,$0128
	dc.w	$0129,$0129,$0129		; text $4de8-$4dee: rt_unused_1824
	dc.w	$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a,$012a ; text $4dee-$4e1a: rt_inline
	dc.w	$012a,$012a,$012a,$012a,$012a,$012a
	dc.w	$0162,$0162,$0162,$8162,$0162,$0162,$0162,$0162,$0162,$8162,$0162,$0162,$0162,$8162,$8162,$0162 ; text $4e1a-$4e48: mod_162
	dc.w	$0162,$8162,$0162,$0162,$0162,$0162,$0162
	dc.w	$0173,$0173,$0173,$0173,$0173,$0173,$0173,$0173,$0173,$0173,$0173,$8173,$0173,$0173,$0173,$0173 ; text $4e48-$4eaa: mod_173
	dc.w	$0173,$8173,$0173,$0173,$0173,$0173,$0173,$0173,$8173,$0173,$0173,$8173,$0173,$0173,$8173,$8173
	dc.w	$0173,$0173,$0173,$0173,$8173,$0173,$0173,$8173,$8173,$0173,$0173,$8173,$0173,$0173,$0173,$0173
	dc.w	$0173
	dc.w	$01fb,$01fb,$81fb,$01fb,$81fb,$01fb,$01fb,$01fb,$81fb,$01fb,$01fb,$01fb,$01fb,$01fb ; text $4eaa-$4ec6: mod_1fb
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140 ; text $4ec6-$504a: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140
	dc.w	$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$8140,$0140,$8140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$8140
	dc.w	$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140
	dc.w	$01e7,$81e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$81e7,$01e7,$01e7,$01e7,$81e7 ; text $504a-$5114: mod_1e7
	dc.w	$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7
	dc.w	$01e7,$81e7,$01e7,$81e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7
	dc.w	$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7,$01e7,$81e7,$01e7,$01e7,$81e7,$81e7,$01e7,$01e7,$01e7
	dc.w	$01e7,$01e7,$81e7,$01e7,$01e7,$81e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7,$01e7
	dc.w	$81e7,$01e7,$01e7,$81e7,$01e7,$01e7,$81e7,$81e7,$01e7,$01e7,$01e7,$01e7,$01e7,$81e7,$01e7,$01e7
	dc.w	$81e7,$01e7,$01e7,$01e7,$01e7
	dc.w	$0182,$0182,$0182,$0182,$8182	; text $5114-$511e: mod_182
	dc.w	$0140,$8140			; text $511e-$5122: mod_140
	dc.w	$0159,$8159			; text $5122-$5126: mod_159
	dc.w	$01e6,$81e6			; text $5126-$512a: mod_1e6
	dc.w	$0174,$0174,$0174,$8174		; text $512a-$5132: mod_174
	dc.w	$014c,$814c			; text $5132-$5136: mod_14c
	dc.w	$014d,$814d			; text $5136-$513a: mod_14d
	dc.w	$01f3,$81f3			; text $513a-$513e: mod_1f3
	dc.w	$0187,$8187			; text $513e-$5142: mod_187
	dc.w	$01f0,$81f0			; text $5142-$5146: mod_1f0
	dc.w	$0161,$8161			; text $5146-$514a: mod_161
	dc.w	$01ec,$81ec			; text $514a-$514e: mod_1ec
	dc.w	$017d				; text $514e-$5150: mod_17d
	dc.w	$81fc,$01fc			; text $5150-$5154: mod_1fc
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140 ; text $5154-$6ade: mod_140
	dc.w	$0140,$8140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$8140,$8140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140,$0140,$8140
	dc.w	$0140,$8140,$0140,$8140,$0140
	dc.w	$0167,$0167			; text $6ade-$6ae2: mod_167
	dc.w	$015f,$015f,$015f,$015f,$015f,$015f,$015f,$815f,$015f,$015f,$815f,$015f,$015f,$015f,$815f,$015f ; text $6ae2-$6b7a: mod_15f
	dc.w	$015f,$015f,$815f,$815f,$015f,$015f,$015f,$015f,$815f,$015f,$015f,$015f,$815f,$015f,$015f,$015f
	dc.w	$815f,$015f,$015f,$015f,$015f,$015f,$015f,$015f,$815f,$015f,$015f,$015f,$815f,$015f,$815f,$015f
	dc.w	$015f,$015f,$015f,$815f,$815f,$015f,$015f,$015f,$015f,$815f,$015f,$015f,$015f,$815f,$015f,$015f
	dc.w	$015f,$815f,$015f,$015f,$815f,$015f,$015f,$815f,$015f,$015f,$015f,$015f
	dc.w	$01d5				; text $6b7a-$6b7c: mod_1d5
	dc.w	$01d4,$01d4,$01d4		; text $6b7c-$6b82: mod_1d4
	dc.w	$01d6,$81d6,$01d6,$01d6,$81d6	; text $6b82-$6b8c: mod_1d6
	dc.w	$016d,$016d,$816d,$016d,$016d,$816d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d ; text $6b8c-$6bea: mod_16d
	dc.w	$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$016d,$816d,$016d,$016d,$816d,$016d
	dc.w	$816d,$016d,$016d,$816d,$016d,$016d,$016d,$016d,$816d,$016d,$016d,$016d,$016d,$016d,$016d
	dc.w	$01d7,$81d7,$01d7,$01d7,$81d7,$01d7,$81d7,$01d7 ; text $6bea-$6bfa: mod_1d7
	dc.w	$0169,$8169,$0169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$0169 ; text $6bfa-$6d08: mod_169
	dc.w	$8169,$0169,$0169,$8169,$0169,$0169,$0169,$8169,$0169,$0169,$8169,$0169,$0169,$8169,$0169,$0169
	dc.w	$0169,$0169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$0169,$0169
	dc.w	$0169,$8169,$0169,$0169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$8169,$0169,$0169,$0169,$8169
	dc.w	$0169,$0169,$0169,$0169,$0169,$0169,$0169,$0169,$0169,$8169,$0169,$0169,$0169,$8169,$0169,$0169
	dc.w	$0169,$0169,$0169,$0169,$8169,$0169,$0169,$8169,$8169,$0169,$0169,$0169,$8169,$0169,$8169,$0169
	dc.w	$0169,$8169,$0169,$0169,$0169,$0169,$0169,$0169,$8169,$0169,$8169,$0169,$0169,$8169,$0169,$0169
	dc.w	$0169,$0169,$0169,$8169,$0169,$0169,$8169,$0169,$0169,$0169,$0169,$0169,$0169,$0169,$0169,$8169
	dc.w	$0169,$0169,$0169,$0169,$8169,$0169,$0169
	dc.w	$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$81e5,$01e5,$01e5,$81e5 ; text $6d08-$6db0: mod_1e5
	dc.w	$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5
	dc.w	$01e5,$01e5,$81e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5
	dc.w	$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$81e5,$01e5,$01e5,$01e5,$01e5,$01e5
	dc.w	$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$01e5,$81e5,$01e5,$81e5,$01e5
	dc.w	$01e5,$01e5,$01e5,$01e5
	dc.w	$01f8,$01f8,$01f8,$01f8,$01f8,$01f8,$81f8,$01f8 ; text $6db0-$6dc0: mod_1f8
	dc.w	$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$81f9 ; text $6dc0-$6e7e: mod_1f9
	dc.w	$81f9,$01f9,$01f9,$81f9,$01f9,$01f9,$81f9,$81f9,$01f9,$01f9,$81f9,$01f9,$01f9,$81f9,$81f9,$01f9
	dc.w	$01f9,$81f9,$81f9,$01f9,$01f9,$81f9,$01f9,$01f9,$81f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9
	dc.w	$01f9,$81f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$81f9
	dc.w	$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$81f9,$01f9,$01f9,$81f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9
	dc.w	$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$01f9,$81f9,$01f9
	dc.w	$015e,$015e,$015e,$015e,$015e,$815e,$015e,$015e,$015e,$815e,$015e,$815e,$015e,$015e,$815e,$015e ; text $6e7e-$6eca: mod_15e
	dc.w	$015e,$015e,$815e,$015e,$015e,$015e,$015e,$015e,$015e,$015e,$815e,$015e,$015e,$815e,$015e,$015e
	dc.w	$015e,$815e,$015e,$015e,$015e,$015e
	dc.w	$015d,$015d,$015d,$015d,$015d,$015d,$015d,$815d,$015d,$015d,$015d,$815d,$015d,$815d,$015d,$015d ; text $6eca-$6f1a: mod_15d
	dc.w	$815d,$015d,$015d,$015d,$815d,$015d,$015d,$015d,$015d,$015d,$015d,$015d,$815d,$015d,$015d,$815d
	dc.w	$015d,$015d,$015d,$815d,$015d,$015d,$015d,$015d
	dc.w	$015b,$015b,$015b,$015b,$015b,$815b,$015b,$015b,$015b,$815b,$015b,$815b,$015b,$015b,$815b,$015b ; text $6f1a-$6f8c: mod_15b
	dc.w	$015b,$015b,$015b,$815b,$015b,$815b,$015b,$015b,$015b,$815b,$015b,$015b,$815b,$015b,$015b,$015b
	dc.w	$015b,$015b,$015b,$015b,$015b,$815b,$015b,$015b,$815b,$015b,$015b,$015b,$015b,$815b,$015b,$815b
	dc.w	$015b,$015b,$015b,$815b,$015b,$015b,$015b,$015b,$015b
	dc.w	$015c,$015c,$015c,$015c,$015c,$015c,$015c,$015c,$815c,$015c,$015c,$815c,$015c,$815c,$015c,$015c ; text $6f8c-$7002: mod_15c
	dc.w	$815c,$015c,$015c,$015c,$015c,$815c,$015c,$815c,$015c,$015c,$015c,$815c,$015c,$015c,$815c,$015c
	dc.w	$015c,$015c,$015c,$015c,$015c,$015c,$015c,$815c,$015c,$015c,$815c,$015c,$015c,$015c,$015c,$815c
	dc.w	$015c,$815c,$015c,$015c,$015c,$815c,$015c,$015c,$015c,$015c,$015c
	dc.w	$0168,$0168			; text $7002-$7006: mod_168
	dc.w	$0160,$0160,$0160,$0160,$0160,$0160,$0160,$0160,$0160,$0160,$8160,$0160,$0160,$0160,$0160,$0160 ; text $7006-$70be: mod_160
	dc.w	$0160,$0160,$0160,$8160,$0160,$0160,$8160,$0160,$0160,$0160,$0160,$0160,$8160,$0160,$0160,$0160
	dc.w	$0160,$0160,$0160,$0160,$0160,$0160,$0160,$0160,$8160,$0160,$0160,$8160,$0160,$0160,$0160,$8160
	dc.w	$0160,$0160,$0160,$0160,$0160,$0160,$8160,$0160,$0160,$0160,$0160,$0160,$8160,$8160,$0160,$8160
	dc.w	$0160,$0160,$8160,$0160,$0160,$0160,$0160,$0160,$0160,$0160,$8160,$0160,$0160,$0160,$0160,$0160
	dc.w	$0160,$0160,$8160,$0160,$0160,$0160,$8160,$0160,$0160,$0160,$8160,$0160
	dc.w	$01ca,$01ca,$01ca,$01ca,$01ca	; text $70be-$70c8: mod_1ca
	dc.w	$016a,$016a,$816a,$016a,$016a,$016a,$816a,$016a,$016a,$016a,$816a,$016a,$016a,$016a,$016a,$816a ; text $70c8-$716c: mod_16a
	dc.w	$016a,$016a,$016a,$016a,$016a,$016a,$816a,$016a,$016a,$816a,$016a,$016a,$016a,$016a,$016a,$016a
	dc.w	$816a,$816a,$016a,$816a,$016a,$816a,$016a,$016a,$016a,$016a,$016a,$016a,$816a,$816a,$016a,$016a
	dc.w	$016a,$016a,$816a,$816a,$016a,$016a,$016a,$816a,$016a,$016a,$816a,$016a,$816a,$016a,$816a,$016a
	dc.w	$016a,$016a,$016a,$816a,$016a,$816a,$016a,$816a,$016a,$016a,$816a,$016a,$016a,$816a,$016a,$016a
	dc.w	$016a,$016a
	dc.w	$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$816e,$016e ; text $716c-$72b2: mod_16e
	dc.w	$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e
	dc.w	$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$816e
	dc.w	$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e
	dc.w	$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e
	dc.w	$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e
	dc.w	$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e
	dc.w	$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e
	dc.w	$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$816e,$016e,$016e,$016e,$016e
	dc.w	$816e,$016e,$016e,$816e,$016e,$816e,$016e,$016e,$016e,$016e,$016e,$016e,$016e,$816e,$016e,$016e
	dc.w	$816e,$016e,$016e
	dc.w	$01d8,$01d8,$01d8,$01d8,$01d8,$01d8,$01d8,$01d8,$01d8,$01d8,$81d8,$01d8,$01d8,$01d8,$81d8,$01d8 ; text $72b2-$72fc: mod_1d8
	dc.w	$01d8,$01d8,$01d8,$01d8,$81d8,$81d8,$01d8,$01d8,$01d8,$01d8,$81d8,$01d8,$01d8,$81d8,$81d8,$01d8
	dc.w	$01d8,$01d8,$01d8,$81d8,$01d8
	dc.w	$01d9,$01d9,$81d9,$01d9,$81d9,$01d9,$01d9,$81d9,$01d9,$01d9,$01d9,$81d9,$01d9,$01d9,$01d9,$01d9 ; text $72fc-$7326: mod_1d9
	dc.w	$01d9,$81d9,$01d9,$01d9,$01d9
	dc.w	$01da,$81da,$01da,$81da,$81da,$01da,$01da,$81da,$01da,$01da,$01da,$01da,$01da,$01da,$01da,$01da ; text $7326-$7368: mod_1da
	dc.w	$81da,$81da,$01da,$01da,$01da,$01da,$01da,$01da,$01da,$01da,$01da,$01da,$81da,$01da,$01da,$01da
	dc.w	$01da
	dc.w	$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c ; text $7368-$7398: mod_18c
	dc.w	$018c,$018c,$018c,$018c,$018c,$018c,$018c,$018c
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db ; text $7398-$741a: mod_1db
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db
	dc.w	$01db
	dc.w	$018c,$018c,$018c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$818c ; text $741a-$7640: mod_18c
	dc.w	$018c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c
	dc.w	$018c,$818c,$018c,$018c,$818c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c
	dc.w	$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c,$018c
	dc.w	$018c,$818c,$018c,$018c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$818c,$018c
	dc.w	$018c,$818c,$818c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c
	dc.w	$018c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$018c
	dc.w	$818c,$018c,$018c,$018c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$018c,$018c,$818c,$018c
	dc.w	$818c,$018c,$818c,$018c,$018c,$818c,$018c,$818c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c
	dc.w	$818c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$818c,$818c,$018c,$018c,$018c,$018c,$818c
	dc.w	$018c,$018c,$818c,$018c,$818c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$018c,$818c,$018c
	dc.w	$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c
	dc.w	$018c,$818c,$018c,$818c,$018c,$818c,$018c,$018c,$018c,$018c,$018c,$818c,$018c,$818c,$018c,$018c
	dc.w	$018c,$018c,$818c,$018c,$818c,$818c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$018c,$018c
	dc.w	$018c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$818c,$018c,$818c,$018c,$818c
	dc.w	$018c,$818c,$818c,$018c,$018c,$018c,$818c,$018c,$818c,$018c,$018c,$018c,$018c,$018c,$018c,$018c
	dc.w	$018c,$018c,$018c,$018c,$018c,$818c,$018c,$018c,$018c,$818c,$018c,$018c,$818c,$818c,$018c,$818c
	dc.w	$818c,$018c,$818c
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$81db,$01db,$01db,$01db,$81db,$01db,$01db ; text $7640-$7686: mod_1db
	dc.w	$01db,$01db,$01db,$01db,$01db,$01db,$81db,$01db,$01db,$01db,$01db,$01db,$01db,$01db,$81db,$01db
	dc.w	$01db,$01db,$01db
	dc.w	$018c,$018c,$018c,$818c,$018c,$018c,$018c ; text $7686-$7694: mod_18c
	dc.w	$016b,$016b,$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b ; text $7694-$7a4c: mod_16b
	dc.w	$016b,$016b,$816b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b
	dc.w	$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$816b,$016b,$816b
	dc.w	$016b,$016b,$016b,$816b,$816b,$016b,$816b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b
	dc.w	$016b,$816b,$016b,$816b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$816b,$016b,$816b,$816b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$816b,$016b,$016b,$016b
	dc.w	$816b,$016b,$016b,$816b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$816b,$016b
	dc.w	$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$816b,$016b,$016b,$816b,$016b
	dc.w	$816b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$816b,$016b,$016b,$816b,$016b,$016b
	dc.w	$816b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$816b,$016b
	dc.w	$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$816b,$016b
	dc.w	$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$016b,$016b
	dc.w	$816b,$016b,$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$816b,$816b,$016b,$016b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$816b
	dc.w	$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$016b,$816b
	dc.w	$016b,$016b,$816b,$016b,$016b,$816b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$816b
	dc.w	$016b,$016b,$016b,$016b,$816b,$816b,$016b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$816b,$016b,$016b,$816b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$816b,$816b,$016b,$016b,$016b,$016b
	dc.w	$016b,$816b,$016b,$016b,$016b,$816b,$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$816b
	dc.w	$016b,$016b,$816b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b,$016b
	dc.w	$0194,$0194,$8194,$0194,$0194,$8194,$0194,$0194,$0194,$0194,$0194,$0194,$0194,$8194,$0194,$0194 ; text $7a4c-$7ade: mod_194
	dc.w	$0194,$0194,$8194,$0194,$0194,$0194,$0194,$8194,$0194,$0194,$0194,$0194,$0194,$0194,$0194,$8194
	dc.w	$0194,$0194,$0194,$0194,$0194,$8194,$0194,$0194,$0194,$8194,$0194,$0194,$0194,$0194,$0194,$8194
	dc.w	$0194,$0194,$0194,$0194,$8194,$0194,$0194,$0194,$0194,$8194,$0194,$8194,$0194,$0194,$0194,$8194
	dc.w	$0194,$0194,$0194,$0194,$0194,$8194,$0194,$0194,$0194
	dc.w	$0193,$0193,$8193,$0193,$0193,$8193,$0193,$0193,$0193,$0193,$0193,$0193,$0193,$0193,$0193,$0193 ; text $7ade-$7b70: mod_193
	dc.w	$8193,$0193,$0193,$0193,$0193,$0193,$0193,$8193,$0193,$0193,$0193,$0193,$0193,$0193,$0193,$0193
	dc.w	$0193,$8193,$0193,$0193,$0193,$0193,$0193,$0193,$8193,$0193,$0193,$0193,$0193,$0193,$0193,$8193
	dc.w	$0193,$8193,$0193,$0193,$0193,$0193,$8193,$0193,$8193,$0193,$0193,$0193,$8193,$0193,$0193,$0193
	dc.w	$0193,$0193,$0193,$0193,$0193,$8193,$0193,$0193,$0193
	dc.w	$016f,$816f,$016f,$016f,$816f,$016f,$016f,$016f,$016f,$016f,$016f,$016f,$816f,$016f,$016f,$816f ; text $7b70-$7bb6: mod_16f
	dc.w	$016f,$016f,$016f,$016f,$016f,$016f,$016f,$816f,$016f,$816f,$016f,$016f,$016f,$816f,$016f,$016f
	dc.w	$816f,$016f,$016f
	dc.w	$018e,$018e,$018e,$018e,$018e,$018e,$818e,$018e,$018e,$018e,$818e,$018e,$018e,$818e,$018e,$018e ; text $7bb6-$7c5e: mod_18e
	dc.w	$018e,$018e,$018e,$818e,$018e,$818e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$818e
	dc.w	$018e,$018e,$018e,$818e,$018e,$018e,$018e,$818e,$018e,$018e,$818e,$018e,$018e,$018e,$818e,$018e
	dc.w	$818e,$018e,$018e,$018e,$818e,$018e,$018e,$018e,$818e,$018e,$018e,$018e,$018e,$018e,$018e,$018e
	dc.w	$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e,$018e
	dc.w	$018e,$018e,$018e,$018e
	dc.w	$01f1,$01f1,$01f1,$01f1,$81f1,$01f1,$01f1,$01f1,$01f1,$01f1,$01f1,$01f1,$01f1,$01f1,$01f1,$81f1 ; text $7c5e-$7c96: mod_1f1
	dc.w	$01f1,$01f1,$01f1,$81f1,$01f1,$01f1,$81f1,$01f1,$01f1,$01f1,$81f1,$01f1
	dc.w	$01af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af ; text $7c96-$7da4: mod_1af
	dc.w	$01af,$01af,$01af,$01af,$81af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$01af,$01af,$81af,$01af
	dc.w	$01af,$01af,$01af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$81af,$01af
	dc.w	$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$01af,$01af
	dc.w	$81af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af
	dc.w	$81af,$01af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$01af,$01af,$01af
	dc.w	$01af,$01af,$81af,$01af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$01af
	dc.w	$81af,$01af,$01af,$81af,$01af,$01af,$01af,$01af,$81af,$01af,$01af,$81af,$01af,$01af,$01af,$01af
	dc.w	$81af,$01af,$01af,$01af,$01af,$01af,$01af
	dc.w	$0195,$0195,$8195,$0195,$8195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195 ; text $7da4-$7e28: mod_195
	dc.w	$8195,$0195,$8195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$8195,$0195,$0195,$0195,$0195,$0195
	dc.w	$8195,$0195,$0195,$0195,$0195,$8195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$0195
	dc.w	$0195,$8195,$0195,$0195,$0195,$0195,$0195,$0195,$0195,$8195,$0195,$0195,$0195,$0195,$0195,$8195
	dc.w	$0195,$0195
	dc.w	$01a1,$01a1,$01a1,$01a1,$81a1,$01a1 ; text $7e28-$7e34: mod_1a1
	dc.w	$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$81a0,$81a0,$01a0,$01a0,$01a0,$81a0,$01a0,$81a0 ; text $7e34-$7eae: mod_1a0
	dc.w	$01a0,$01a0,$01a0,$81a0,$81a0,$01a0,$01a0,$01a0,$81a0,$01a0,$01a0,$01a0,$01a0,$81a0,$01a0,$81a0
	dc.w	$01a0,$01a0,$01a0,$01a0,$81a0,$01a0,$81a0,$01a0,$81a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0
	dc.w	$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0,$01a0
	dc.w	$0199,$0199,$0199,$0199,$0199,$0199,$0199,$8199,$0199 ; text $7eae-$7ec0: mod_199
	dc.w	$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$8198,$0198,$0198,$0198,$8198 ; text $7ec0-$7f88: mod_198
	dc.w	$0198,$0198,$0198,$8198,$0198,$8198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198
	dc.w	$8198,$0198,$8198,$0198,$8198,$0198,$8198,$0198,$0198,$0198,$0198,$0198,$0198,$8198,$0198,$0198
	dc.w	$0198,$0198,$0198,$0198,$0198,$8198,$0198,$0198,$0198,$8198,$0198,$0198,$0198,$0198,$0198,$0198
	dc.w	$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198
	dc.w	$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198,$0198
	dc.w	$0198,$0198,$0198,$0198
	dc.w	$0170,$0170,$8170,$8170,$0170,$0170,$8170,$0170,$0170,$0170,$0170,$0170,$0170,$8170,$0170,$0170 ; text $7f88-$7ffc: mod_170
	dc.w	$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$8170
	dc.w	$0170,$0170,$8170,$0170,$0170,$0170,$0170,$0170,$8170,$0170,$8170,$0170,$0170,$0170,$0170,$8170
	dc.w	$0170,$0170,$0170,$0170,$0170,$0170,$0170,$0170,$8170,$0170
	dc.w	$01f2,$01f2,$01f2,$01f2,$01f2,$01f2,$01f2,$81f2,$01f2,$01f2,$01f2,$01f2,$01f2,$01f2,$01f2,$01f2 ; text $7ffc-$8048: mod_1f2
	dc.w	$01f2,$01f2,$01f2,$01f2,$01f2,$01f2,$81f2,$01f2,$01f2,$01f2,$01f2,$81f2,$01f2,$01f2,$81f2,$01f2
	dc.w	$01f2,$01f2,$01f2,$01f2,$81f2,$01f2
	dc.w	$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$01fa,$81fa,$01fa ; text $8048-$807c: mod_1fa
	dc.w	$01fa,$01fa,$01fa,$81fa,$01fa,$01fa,$81fa,$01fa,$01fa,$01fa
	dc.w	$818f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f ; text $807c-$811e: mod_18f
	dc.w	$818f,$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f
	dc.w	$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f
	dc.w	$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f
	dc.w	$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f
	dc.w	$018f
	dc.w	$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$818d,$018d ; text $811e-$829e: mod_18d
	dc.w	$818d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$818d,$818d,$018d,$018d,$818d,$018d
	dc.w	$018d,$018d,$818d,$018d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$818d,$818d,$018d,$818d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$018d,$818d,$018d,$818d,$018d,$818d,$018d,$018d
	dc.w	$018d,$018d,$818d,$018d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$018d,$018d,$818d,$818d
	dc.w	$018d,$018d,$018d,$818d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$818d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d,$018d
	dc.w	$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$81ae,$01ae,$81ae ; text $829e-$8478: mod_1ae
	dc.w	$01ae,$01ae,$01ae,$81ae,$01ae,$81ae,$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae
	dc.w	$81ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$81ae,$01ae,$81ae,$01ae,$81ae,$01ae,$01ae,$81ae
	dc.w	$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$81ae,$01ae,$81ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae,$01ae
	dc.w	$01a2,$01a2,$81a2,$01a2,$01a2,$01a2,$01a2,$01a2,$01a2,$01a2,$81a2,$01a2,$01a2,$01a2,$01a2,$81a2 ; text $8478-$849a: mod_1a2
	dc.w	$01a2
	dc.w	$019a,$019a,$819a,$019a,$019a,$019a,$019a,$019a,$019a,$019a,$019a,$819a,$019a,$019a,$019a,$819a ; text $849a-$84bc: mod_19a
	dc.w	$019a
	dc.w	$01a3,$01a3,$81a3,$01a3,$01a3,$01a3,$01a3,$01a3,$01a3,$01a3,$81a3,$01a3,$01a3,$01a3,$01a3,$81a3 ; text $84bc-$84de: mod_1a3
	dc.w	$01a3
	dc.w	$019b,$019b,$819b,$019b,$019b,$019b,$019b,$019b,$019b,$019b,$019b,$819b,$019b,$019b,$019b,$819b ; text $84de-$8500: mod_19b
	dc.w	$019b
	dc.w	$81a6,$01a6			; text $8500-$8504: mod_1a6
	dc.w	$01dc,$01dc,$01dc,$01dc,$81dc,$01dc ; text $8504-$8510: mod_1dc
	dc.w	$81a7,$01a7,$81a7		; text $8510-$8516: mod_1a7
	dc.w	$819e,$019e			; text $8516-$851a: mod_19e
	dc.w	$01dd,$01dd,$01dd,$01dd,$01dd,$81dd,$01dd ; text $851a-$8528: mod_1dd
	dc.w	$819f,$019f,$819f		; text $8528-$852e: mod_19f
	dc.w	$01a9,$01a9,$01a9,$01a9,$81a9,$01a9,$01a9,$01a9,$01a9,$01a9,$81a9,$01a9,$81a9,$01a9,$01a9,$01a9 ; text $852e-$855a: mod_1a9
	dc.w	$01a9,$81a9,$81a9,$01a9,$81a9,$01a9
	dc.w	$01de,$01de,$01de,$01de,$01de,$01de,$01de,$01de,$01de,$01de,$01de ; text $855a-$8570: mod_1de
	dc.w	$01a8,$01a8,$01a8,$01a8,$01a8,$01a8,$81a8,$01a8,$01a8,$01a8,$01a8,$01a8,$01a8,$81a8,$01a8,$81a8 ; text $8570-$85a4: mod_1a8
	dc.w	$01a8,$01a8,$01a8,$01a8,$01a8,$81a8,$81a8,$01a8,$81a8,$01a8
	dc.w	$81b1,$01b1,$01b1,$01b1,$01b1,$01b1,$81b1,$01b1 ; text $85a4-$85b4: mod_1b1
	dc.w	$81b0,$01b0,$01b0,$01b0,$01b0,$01b0,$01b0,$01b0,$01b0,$81b0,$01b0 ; text $85b4-$85ca: mod_1b0
	dc.w	$81ab,$01ab,$01ab,$01ab,$01ab,$01ab,$81ab,$01ab ; text $85ca-$85da: mod_1ab
	dc.w	$81aa,$01aa,$01aa,$01aa,$01aa,$01aa,$01aa,$01aa,$81aa,$01aa ; text $85da-$85ee: mod_1aa
	dc.w	$81b3,$81b3,$01b3		; text $85ee-$85f4: mod_1b3
	dc.w	$01df,$81df,$01df,$01df		; text $85f4-$85fc: mod_1df
	dc.w	$81b5,$81b5,$01b5,$81b5		; text $85fc-$8604: mod_1b5
	dc.w	$81b2,$81b2,$01b2		; text $8604-$860a: mod_1b2
	dc.w	$01e0,$81e0,$01e0,$01e0		; text $860a-$8612: mod_1e0
	dc.w	$81b4,$81b4,$01b4,$81b4		; text $8612-$861a: mod_1b4
	dc.w	$81e1,$01e1,$01e1,$01e1,$01e1,$01e1,$01e1,$01e1,$81e1,$01e1,$01e1,$01e1,$01e1 ; text $861a-$8634: mod_1e1
	dc.w	$81e2,$01e2,$01e2,$01e2,$01e2,$01e2,$01e2,$01e2,$01e2,$81e2,$01e2,$01e2,$01e2,$01e2 ; text $8634-$8650: mod_1e2
	dc.w	$81b7,$01b7,$01b7,$81b7,$01b7,$01b7,$01b7,$01b7,$01b7,$01b7,$01b7,$81b7,$01b7,$01b7,$01b7,$81b7 ; text $8650-$8672: mod_1b7
	dc.w	$01b7
	dc.w	$81b9,$01b9,$01b9,$81b9,$01b9,$01b9,$01b9,$01b9,$01b9,$01b9,$01b9,$81b9,$01b9,$01b9,$01b9,$81b9 ; text $8672-$8694: mod_1b9
	dc.w	$01b9
	dc.w	$81bb,$01bb			; text $8694-$8698: mod_1bb
	dc.w	$01e3,$01e3,$01e3,$01e3,$81e3,$01e3 ; text $8698-$86a4: mod_1e3
	dc.w	$81bd,$01bd,$81bd		; text $86a4-$86aa: mod_1bd
	dc.w	$81b6,$01b6,$01b6,$81b6,$01b6,$01b6,$01b6,$01b6,$01b6,$01b6,$01b6,$01b6,$01b6,$81b6,$01b6,$01b6 ; text $86aa-$86d2: mod_1b6
	dc.w	$01b6,$01b6,$81b6,$01b6
	dc.w	$81b8				; text $86d2-$86d4: mod_1b8
	dc.w	$01e4,$01e4,$01e4,$01e4,$01e4,$81e4,$01e4 ; text $86d4-$86e2: mod_1e4
	dc.w	$81ba,$01ba,$81ba		; text $86e2-$86e8: mod_1ba
	dc.w	$81bc,$01bc,$81bc		; text $86e8-$86ee: mod_1bc
	dc.w	$01bf,$01bf,$01bf,$01bf,$81bf,$01bf,$01bf,$01bf,$01bf,$01bf,$81bf,$01bf,$81bf,$01bf,$01bf,$01bf ; text $86ee-$8718: mod_1bf
	dc.w	$81bf,$01bf,$81bf,$01bf,$01bf
	dc.w	$0190,$8190,$0190,$0190,$0190,$8190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$8190,$0190,$0190 ; text $8718-$879a: mod_190
	dc.w	$0190,$0190,$0190,$8190,$0190,$0190,$0190,$0190,$0190,$8190,$0190,$8190,$0190,$8190,$0190,$0190
	dc.w	$0190,$0190,$0190,$8190,$0190,$0190,$0190,$0190,$0190,$0190,$8190,$0190,$8190,$0190,$0190,$0190
	dc.w	$0190,$0190,$8190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190,$0190
	dc.w	$0190
	dc.w	$01be,$01be,$01be,$01be,$01be,$81be,$01be,$01be,$01be,$01be,$01be,$01be,$81be,$01be,$81be,$01be ; text $879a-$87c8: mod_1be
	dc.w	$01be,$01be,$81be,$01be,$81be,$01be,$01be
	dc.w	$018f,$818f,$018f,$018f,$018f,$818f,$018f,$018f,$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f ; text $87c8-$8854: mod_18f
	dc.w	$018f,$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$818f,$018f,$018f
	dc.w	$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f,$818f,$018f,$818f,$018f,$818f,$018f,$018f,$018f
	dc.w	$018f,$018f,$018f,$018f,$018f,$818f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$018f,$818f
	dc.w	$018f,$018f,$018f,$818f,$018f,$018f
	dc.w	$01c1,$01c1,$01c1,$01c1,$01c1,$01c1,$81c1,$01c1,$01c1,$01c1,$01c1,$01c1,$01c1,$01c1,$01c1,$01c1 ; text $8854-$8890: mod_1c1
	dc.w	$01c1,$01c1,$81c1,$01c1,$01c1,$01c1,$81c1,$01c1,$81c1,$01c1,$01c1,$81c1,$01c1,$01c1
	dc.w	$01c0,$01c0,$01c0,$01c0,$01c0,$01c0,$01c0,$81c0,$01c0,$01c0,$01c0,$01c0,$01c0,$01c0,$01c0,$01c0 ; text $8890-$88d2: mod_1c0
	dc.w	$01c0,$01c0,$01c0,$01c0,$01c0,$81c0,$01c0,$01c0,$01c0,$81c0,$01c0,$81c0,$01c0,$01c0,$81c0,$01c0
	dc.w	$01c0
	dc.w	$01a5,$01a5,$01a5,$01a5,$81a5,$01a5,$81a5,$01a5 ; text $88d2-$88e2: mod_1a5
	dc.w	$019d,$019d,$019d,$019d,$019d,$819d,$019d,$819d ; text $88e2-$88f2: mod_19d
	dc.w	$0185,$0185,$0185,$0185,$0185,$0185,$0185,$8185,$0185,$8185,$0185,$0185,$0185,$8185,$0185,$0185 ; text $88f2-$895a: mod_185
	dc.w	$0185,$0185,$8185,$0185,$8185,$0185,$8185,$0185,$0185,$0185,$8185,$0185,$8185,$0185,$8185,$0185
	dc.w	$0185,$0185,$8185,$0185,$0185,$0185,$8185,$0185,$0185,$0185,$0185,$0185,$8185,$0185,$0185,$0185
	dc.w	$8185,$0185,$8185,$0185
	dc.w	$0186,$0186,$0186,$0186,$0186,$0186,$0186,$0186,$8186,$0186,$8186,$0186,$0186,$0186,$8186,$0186 ; text $895a-$89d0: mod_186
	dc.w	$0186,$0186,$0186,$0186,$8186,$0186,$8186,$0186,$8186,$0186,$0186,$8186,$0186,$0186,$0186,$8186
	dc.w	$0186,$8186,$0186,$8186,$0186,$8186,$0186,$0186,$0186,$8186,$0186,$0186,$0186,$8186,$0186,$0186
	dc.w	$0186,$0186,$0186,$8186,$0186,$0186,$0186,$8186,$0186,$8186,$0186
	dc.w	$0146,$0146,$8146,$0146,$0146,$0146,$0146,$0146,$0146,$8146,$0146,$0146,$0146,$0146,$0146,$0146 ; text $89d0-$89f2: mod_146
	dc.w	$0146
	dc.w	$0197,$8197,$0197,$0197,$0197,$8197,$0197,$0197,$8197,$0197,$0197,$8197,$0197,$0197,$8197,$0197 ; text $89f2-$8a50: mod_197
	dc.w	$8197,$0197,$8197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197,$0197
	dc.w	$0197,$0197,$0197,$0197,$8197,$0197,$0197,$8197,$0197,$0197,$0197,$0197,$0197,$0197,$0197
	dc.w	$0172,$8172,$0172,$0172,$8172,$0172,$0172,$0172,$8172,$0172,$0172,$8172,$0172,$8172 ; text $8a50-$8a6c: mod_172
	dc.w	$0171,$8171,$0171,$0171,$8171,$0171,$0171,$0171,$8171 ; text $8a6c-$8a7e: mod_171
	dc.w	$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd,$01fd ; text $8a7e-$8a9a: mod_1fd
	dc.w	$0192,$0192,$0192,$0192,$8192,$0192,$0192,$0192,$0192,$0192,$0192,$0192,$8192,$0192,$0192,$0192 ; text $8a9a-$8abe: mod_192
	dc.w	$8192,$0192
	dc.w	$0191,$0191,$0191,$0191,$0191,$8191,$0191,$0191,$0191,$0191,$0191,$0191,$0191,$0191,$8191,$0191 ; text $8abe-$8ae6: mod_191
	dc.w	$0191,$0191,$8191,$0191
	dc.w	$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$81c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5 ; text $8ae6-$8cb2: mod_1c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$81c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$81c5,$01c5,$01c5
	dc.w	$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$81c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$81c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5,$81c5,$01c5,$01c5,$01c5,$81c5,$01c5
	dc.w	$81c5,$01c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5,$81c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$01c5,$01c5,$01c5,$01c5,$01c5,$01c5
	dc.w	$017a,$017a,$817a,$017a,$017a	; text $8cb2-$8cbc: mod_17a
	dc.w	$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff ; text $8cbc-$8d0a: mod_1ff
	dc.w	$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff
	dc.w	$01ff,$01ff,$01ff,$01ff,$01ff,$01ff,$01ff
	dc.w	$017c,$017c,$817c,$017c		; text $8d0a-$8d12: mod_17c
	dc.w	$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140 ; text $8d12-$8d2e: mod_140
	dc.w	$01c5,$01c5,$81c5,$01c5		; text $8d2e-$8d36: mod_1c5
	dc.w	$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$8140,$0140,$0140,$0140 ; text $8d36-$8e52: mod_140
	dc.w	$8140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$8140
	dc.w	$8140,$0140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140
	dc.w	$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140,$0140,$0140,$8140
	dc.w	$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140,$0140,$0140,$8140,$0140,$0140,$0140,$0140
	dc.w	$8140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9,$01e9 ; text $8e52-$8e6a: mod_1e9
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140 ; text $8e6a-$91e0: mod_140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140,$0140
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157 ; text $91e0-$94fa: mod_157
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$8157,$0157
	dc.w	$0157,$8157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$8157
	dc.w	$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$8157
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157
	dc.w	$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157
	dc.w	$8157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$8157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$8157
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$8157,$8157,$0157
	dc.w	$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157
	dc.w	$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157
	dc.w	$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157
	dc.w	$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$8157
	dc.w	$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$8157
	dc.w	$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157
	dc.w	$8157,$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157
	dc.w	$8157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157,$0157,$0157
	dc.w	$0157,$0157,$0157,$0157,$0157,$8157,$0157,$8157,$0157,$0157,$0157,$0157,$0157,$0157,$0157,$0157
	dc.w	$0157,$0157,$0157,$8157,$0157,$0157,$0157,$0157,$8157,$0157,$0157,$8157,$0157
	dc.w	$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$0188,$8188,$0188,$0188 ; text $94fa-$9520: mod_188
	dc.w	$0188,$0188,$0188
	dc.w	$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce ; text $9520-$9572: mod_1ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce
	dc.w	$0053,$0053,$0053,$0053,$0053,$8053,$0053,$8053,$0053,$0053,$0053 ; text $9572-$9588: rt_on_error_goto
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce ; text $9588-$96b0: mod_1ce
	dc.w	$01ce,$81ce,$01ce,$01ce,$81ce,$01ce,$81ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce,$01ce,$81ce,$01ce
	dc.w	$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce
	dc.w	$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce
	dc.w	$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$81ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$81ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce
	dc.w	$01cb,$01cb,$81cb,$01cb,$81cb,$01cb ; text $96b0-$96bc: mod_1cb
	dc.w	$01ce,$01ce,$81ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce,$01ce,$81ce,$01ce ; text $96bc-$96d4: mod_1ce
	dc.w	$01cc,$01cc,$81cc,$01cc,$81cc,$01cc ; text $96d4-$96e0: mod_1cc
	dc.w	$81f5,$01f5,$01f5,$01f5,$01f5,$01f5,$01f5,$01f5,$01f5 ; text $96e0-$96f2: mod_1f5
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce ; text $96f2-$9788: mod_1ce
	dc.w	$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce
	dc.w	$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce
	dc.w	$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce
	dc.w	$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce
	dc.w	$01c9,$01c9,$01c9,$01c9,$01c9,$01c9,$01c9,$01c9,$81c9,$01c9,$01c9,$01c9,$01c9,$01c9,$81c9,$01c9 ; text $9788-$97cc: mod_1c9
	dc.w	$01c9,$01c9,$81c9,$01c9,$81c9,$01c9,$01c9,$81c9,$01c9,$01c9,$01c9,$01c9,$01c9,$01c9,$81c9,$01c9
	dc.w	$01c9,$01c9
	dc.w	$01cd,$01cd,$01cd,$01cd,$01cd,$01cd,$81cd,$01cd,$01cd,$01cd ; text $97cc-$97e0: mod_1cd
	dc.w	$01f4,$81f4,$01f4		; text $97e0-$97e6: mod_1f4
	dc.w	$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce ; text $97e6-$9818: mod_1ce
	dc.w	$01ce,$01ce,$81ce,$01ce,$01ce,$01ce,$01ce,$81ce,$01ce
	dc.w	$0000				; text $9818-$981a: rt_between_statements_events
rel_end:
data_end:

	end
