; BASLIB_5  -  Omikron BASIC runtime library (OMIKRON.BASLIB 5.08 Release 17.8.96 (C) 1996 OMI/UB)
;
; Devpac source, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives BASLIB_5 byte for byte:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o BASLIB_5 BASLIB_5.S
;
; The runtime library that the 5.x interpreter's compiled programs load at start-up (OMIKRON.BASLIB 5.08 Release 17.8.96 (C) 1996 OMI/UB).
;
; (-Fbin: the program header is written in the source, the file having no relocation
; table, not even the zero long, which -Ftos does not write.)
;
; From OMIKRON BASIC 5.08 (BASLIB_5 of 30 September 1996, version text "Release 17.8.96"): the library
; the 5.x interpreter's compiled programs load.  RUN_KERN.PRG beside it is the interpreter's run kernel
; (the editor hands it the program to run), not a library of compiled programs, so it is not here.
;
; Names and descriptions of internal routines carried from the routines whose code matches in: 4.08E BASLIB_4 (484), 4.08E BASLIB35 (13), 3.05 (1).
;
; The library starts with lea -2(pc),a6 and a bra.w over the code that moves everything from a5_base on up by
; $1380, clearing the room it leaves: that is the runtime's variable area, which a compiled program reaches
; through a5.  After it, at $1380(a5), is the jump table: a bra.w to each routine.  A program calls routine n
; as jsr $1388+4*n(a5); rt_xxx names the routine entry n+2 jumps to, after what its code does (the same
; numbering in every library).  The other routines are named after what they do too; a header that says
; "piece $xxx" gives the part of the library CUTLIB keeps or leaves out as a whole (from the CUTLIB tables).

; The runtime's variables, as offsets from a5 (a5_base, once the start-up has moved the library up).
sort_state	equ	$4			; SORT: saved d0/d1/sp (scratch longs at 4(a5))
trap_save_regs	equ	$8			; d1-d2/a0-a2 saved by the trap wrappers (the return address is pushed at -4(a5))
saved_return	equ	$1c			; return address saved by gemdos_rw_checked
joystick_state	equ	$3e			; the two joystick bytes of the last IKBD joystick packet (joystick_hook)
program_data_start	equ	$40		; start of the program's data segment
program_code	equ	$44			; start of the program code (header + $30)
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
mat_size	equ	$c0			; matrix dimension N (Gaussian elimination)
mat_row	equ	$c2				; row counter of the matrix product
input_prompt_flag	equ	$ca		; INPUT: set after the '?' prompt was shown; CHAIN: the line to start at
mat_inverse	equ	$ce			; result matrix when inverting
mat_col	equ	$d6				; column counter of the matrix product
draw_last_xy	equ	$da			; last position of DRAW (x, y)
field_offset	equ	$e0			; FIELD: offset of the next item in the record
rnd_last	equ	$e4			; last RND value (single mantissa/exponent at $c8; extended in FPU mode)
saved_ssp	equ	$f0			; supervisor stack pointer returned by Super(0), restored when leaving supervisor mode
program_data	equ	$f8			; address of the compiled program's header
stack_block	equ	$fc			; address of the Malloc'ed stack block
stack_size	equ	$100			; size of the stack block (default $1000)
memory_reserve	equ	$104			; memory left free for the system when allocating the string area (default $10000)
string_area	equ	$108			; start of the string area (Malloc'ed)
string_area_size	equ	$10c		; size of the string area
init_return_address	equ	$110		; return address of init_runtime (used to end the program)
usr_address	equ	$114			; address of the USR machine code routine (DEF USR)
super_saved_return	equ	$120		; return address saved by super_enter/super_leave
super_saved_regs	equ	$124		; d0-d2/a0-a2 (24 bytes) saved by super_enter/super_leave
mouse_buttons_old	equ	$154		; last mouse button state (for ON MOUSEBUT)
sprite_table	equ	$156			; sprite table, 24 bytes per sprite (DEF SPRITE / SPRITE)
fpu_mode	equ	$216			; set by rt_fpu_on: the BASLIB_4 routines use the 68881 paths
channel_table	equ	$218			; table of open channels, 16 bytes each (+0 type word, +3 mode char, +$e counter)
channel_buffers	equ	$220			; channel buffer pointers (channel_table + 8), used by FIELD strings
channel_column_1	equ	$318		; column byte of channel 1 (one byte per channel, cleared by OPEN)
load_file_handle	equ	$328		; GEMDOS handle of a file being read/written by a statement (closed on error)
printer_column	equ	$32a			; printer column (LPOS)
input_channel	equ	$32e			; current input channel number (0 = keyboard)
print_channel	equ	$330			; current PRINT # output channel (0 = screen)
cmd_channel	equ	$332			; current CMD output channel
error_number	equ	$334			; ERR: number of the last error
error_line	equ	$336			; line number of the last error (0 = unknown)
error_message_ptr	equ	$33c		; address of the message of the last error (ERR$)
error_message_len	equ	$340		; length of the message of the last error
error_address_2	equ	$342			; address of the error statement (for RESUME)
error_sp	equ	$346			; stack pointer of the error statement (for RESUME)
input_line_pos	equ	$34a			; position of the next item in the INPUT line (0 = read a new line)
coord_scaling	equ	$34e			; set: the VDI calls of the program use scaled coordinates
coord_scale	equ	$350			; coordinate origin x/y and scale factors x/y (words $30a-$310)
coord_transform	equ	$358			; set: CLIP rectangles are converted by sub_06e1c (scaled coordinates)
ndc_window	equ	$35a			; NDC window x, y, width, height (words, $314-$31a)
clip_on	equ	$363				; set when a CLIP rectangle is active
clip_rect	equ	$364			; CLIP rectangle x1,y1,x2,y2 (words $31e-$324)
key_event_pending	equ	$36c		; set when a key event (ON KEY/MOUSE/HELP/break) waits to be handled
timer_event_pending	equ	$36d		; set when the ON TIMER event waits to be handled
using_flag	equ	$36e			; set while a USING format applies to STR$ / PRINT
using_flag_saved	equ	$36f		; USING flag saved during a PRINT USING
joyvec_save	equ	$370			; address of the Kbdvbase joyvec slot and its previous value (2 longs), restored at the end
line_input_flag	equ	$378			; set for LINE INPUT (whole line, no splitting at commas)
dead_key	equ	$379			; accent dead key pressed in edit_line (waiting for the next letter)
dead_key_used	equ	$37a			; dead key handling state in edit_line
pexec_pending	equ	$37b			; set when another program ($498(a5)) is to be Pexec'd at exit
mat_type	equ	$37c			; element type of the matrices of the current MAT/DET
mat_flag	equ	$37d			; selects the variant of the MAT operation
mat_invert_flag	equ	$37e			; flag set by rt_mat_10 for the elimination
mat_det_neg	equ	$37f			; determinant sign (toggled by row swaps)
using_sign	equ	$380			; sign character of the number being formatted by PRINT USING
help_key_pressed	equ	$382		; set by the keyboard hook when the Help key is pressed and an ON HELP handler exists
output_paused	equ	$384			; set by Ctrl-S, cleared by Ctrl-Q (screen output waits)
in_error_handler	equ	$386		; set while an ON ERROR handler runs (an error in it stops the program)
keep_common	equ	$387			; set during CHAIN: CLEAR keeps the reserved COMMON area ($352)
rad_mode	equ	$388			; set: angles in radians (RAD), clear: DEG
break_disabled	equ	$389			; set: Ctrl-C does not stop the program
in_event_handler	equ	$38a		; set while run_key_events / run_timer_event run
data_pointer	equ	$38c			; READ pointer into the DATA
common_size	equ	$390			; size of the COMMON variable list (6 bytes per entry) kept over CHAIN
temp_string_reserve	equ	$394		; space reserved for string temporaries at the end of the string area (kept by CLEAR if $345 set)
malloc_list	equ	$398			; head of the list of blocks Malloced by MEMORY (malloc_tracked), freed by CLEAR
on_mousebut_handler	equ	$39c		; address of the ON MOUSEBUT handler (called when the mouse buttons change)
on_help_handler	equ	$3a0			; address of the ON HELP handler
on_error_target	equ	$3a4			; address of the ON ERROR handler (0 = none); cleared before a break raises ERROR 33
on_key_handler	equ	$3a8			; address of the ON KEY handler (0 = none)
on_timer_handler	equ	$3ac		; address of the ON TIMER handler
on_timer_due	equ	$3b0			; _hz_200 value when the ON TIMER handler runs next
on_timer_interval	equ	$3b4		; ON TIMER interval in 200 Hz ticks
dta	equ	$3b8				; DTA used by OPEN "F" / GET of a directory channel (Fsetdta)
dta_size	equ	$3d2			; file size in the DTA at $374 (name at $392, attribute at $389)
kbd_iorec_tail	equ	$3e8			; pointer to the tail index of the keyboard Iorec (Iorec(1)+8)
break_pending	equ	$3ec			; set when Ctrl-C was pressed while events were disabled; raises ERROR 33
ap_id	equ	$3ee				; AES application id (appl_init)
aes_pb	equ	$3f0				; AES parameter block (pointers to control, global, intin, intout, addrin, addrout)
aes_control	equ	$408			; AES control array (opcode, intin/intout/addrin/addrout counts)
aes_control_counts	equ	$40a		; AES control[1..4] (intin/intout/addrin/addrout counts)
vdi_contrl	equ	$412			; VDI contrl array (handle at $3dc, MFDB pointers at $3de)
vdi_handle	equ	$41e			; VDI workstation handle (from graf_handle)
vdi_intout	equ	$428			; VDI intout
work_buffer	equ	$45a			; general buffer (input line, file header in CHAIN; also the VDI ptsin)
chain_hdr	equ	$45c			; program header read by CHAIN (in the $4de buffer)
pexec_filename	equ	$55a			; name of the program to Pexec at exit
fsel_name_buffer	equ	$5da		; file name buffer of FILESELECT
aes_intin	equ	$65a			; AES intin[0]
aes_addrin	equ	$66e			; AES addrin array
aes_intout	equ	$678			; AES intout array
aes_addrout	equ	$68c			; AES addrout array
using_format_pos_saved	equ	$740		; USING state saved during a PRINT USING
using_format_pos	equ	$744		; state of the USING format
using_fixed_format	equ	$745		; PRINT USING without exponent: fixed-point output
format_length	equ	$746			; length of the number formatted by the USING formatter
using_buffer_ptr	equ	$748		; pointer to the active USING format buffer ($555 or $67d)
saved_conterm	equ	$74c			; conterm ($484) at start-up, restored at the end
using_format_buffer	equ	$777		; USING format buffer of the USING statement (default)
vdi_intin	equ	$87a			; VDI intin array
print_using_buffer	equ	$8a2		; USING format buffer of PRINT USING
aes_initialised	equ	$9a2			; set after appl_init at start-up (appl_exit at the end)
super_nest_count	equ	$9a3		; nesting count of super_enter (Super called only on the first level)
raw_next	equ	$9b2			; ^A seen: the next character goes out raw
vt52_esc_state	equ	$9b3			; VT52 escape tracking in print_char_screen: $ff = command char expected, n = parameter bytes still to skip
screen_buffers	equ	$9b8			; screen buffer addresses per screen number (longs)
screen_current	equ	$9c4			; current screen number
cursor_on	equ	$9c8			; VT52 cursor visible (ESC e / ESC f)
screen_cmd_flag	equ	$9c9			; set during SCREEN a,b,c
mfdb_screen	equ	$9ca			; MFDB for BITBLT (source or destination)
mfdb_memory	equ	$9de			; second MFDB for BITBLT
country_mode	equ	$b1e			; country/format setting (MODE "D"; 0 = US date format; read from OM-BASIC.INF)
printer_translate	equ	$b20		; translate national characters for the printer
function_key_strings	equ	$b22		; KEY strings of F1-F10 and Shift+F1-F10, 32 bytes each
insert_mode	equ	$da2			; edit_line insert mode (toggled by Shift+Insert)
option_flags	equ	$da4			; option flags from the program header (bit 0: no exception handlers, bit 7: skip OM-BASIC.INF)

; The program header, written here: the file has no relocation table at all (not even its zero long),
; which -Ftos does not write.
	dc.w	$601a
	dc.l	text_end-start,0,$1000,0,0,$0
	dc.w	$0000


;------------------------------------------------------------------------------
; Runtime entry: a6 = start of the code (the basepage is at a6-$100).
;------------------------------------------------------------------------------
start:
	lea	start(pc),a6

;------------------------------------------------------------------------------
; Program entry of the runtime (after the `lea start(pc),a6`): jumps to the runtime start-up.
;------------------------------------------------------------------------------
startup_entry:
	bra.w	startup_main

;------------------------------------------------------------------------------
; Start-up variant that moves the program's data/BSS up by $1380 bytes and clears the freed space,\nmaking room for the
; runtime variable area (a5). Patches the basepage data/BSS pointers and lengths. Then joins the start-up.
;------------------------------------------------------------------------------
startup_make_a5_area:
	lea	a5_base(pc),a0                  ; relocate the library image up by $1380 bytes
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
	movea.l	d1,a0
	movea.l	d1,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#1,d0
	bcc.s	.l0003e
	move.b	-(a0),-(a1)
.l0003e:
	lsr.l	#1,d0
	bcc.s	.l00044
	move.w	-(a0),-(a1)
.l00044:
	lsr.l	#1,d0
	bcc.s	.l0004a
	move.l	-(a0),-(a1)
.l0004a:
	lsr.l	#1,d0
	bcs.s	.l00056
	bra.s	.l0005a
.l00050:
	swap	d0
.l00052:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l00056:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l0005a:
	dbra	d0,.l00052
	swap	d0
	dbra	d0,.l00050
	move.l	#$1385,d1
	moveq	#0,d0
.l0006c:
	move.l	d0,-(a1)
	dbra	d1,.l0006c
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
	trap	#1                              ; Pexec, Pexec(0, $55e(a5) name, cmdline)
	clr.l	(sp)
	trap	#1                              ; GEMDOS, Pterm0
	illegal

; File name 'OM-BASIC.INF' (opened by load_om_basic_inf), followed by the text
; 'OMIKRON.BASLIB 5.08 Release 17.8.96 (C) 1996 OMI/UB' (CR/LF framed).
om_basic_inf_name:
	dc.b	'OM-BASIC.INF',0
	dc.b	13,10,13,10,'OMIKRON.BASLIB 5.08 Release 17.8.96 (C) 1996 OMI/UB',13,10
	dc.b	0
	dc.b	$00

;------------------------------------------------------------------------------
; Disabled (starts with rts; target of rt_unused_18cc). The code after the rts would enter supervisor mode:
; saves the return address ($120(a5)) and d0-d2/a0-a2 ($124(a5)), calls Super(0) on the first nesting level
; (SSP to $f0(a5)) and increments the nesting count $9a3(a5).
;------------------------------------------------------------------------------
super_enter:
	rts                                     ; disabled: the routine below is never reached
	move.l	(sp)+,super_saved_return(a5)
	movem.l	d0-d2/a0-a2,super_saved_regs(a5)
	tst.b	super_nest_count(a5)
	bne.s	.l00114
	pea	$0.w
	move.w	#$20,-(sp)
	trap	#1                              ; Super
	addq.l	#6,sp
	move.l	d0,saved_ssp(a5)
.l00114:
	addq.b	#1,super_nest_count(a5)

;------------------------------------------------------------------------------
; Common exit of super_enter/super_leave: restores d0-d2/a0-a2 from $124(a5) and returns to the address saved in
; $120(a5).
;------------------------------------------------------------------------------
super_restore_return:
	movem.l	super_saved_regs(a5),d0-d2/a0-a2
	move.l	super_saved_return(a5),-(sp)
	rts

;------------------------------------------------------------------------------
; Disabled (starts with rts; target of rt_unused_18d0). The code after the rts would leave supervisor mode:
; decrements the nesting count $9a3(a5) and at zero calls Super($f0(a5)) to return to user mode.
;------------------------------------------------------------------------------
super_leave:
	rts                                     ; disabled: the routine below is never reached
	move.l	(sp)+,super_saved_return(a5)
	movem.l	d0-d2/a0-a2,super_saved_regs(a5)
	subq.b	#1,super_nest_count(a5)
	bne.s	super_restore_return
	move.l	saved_ssp(a5),-(sp)
	move.w	#$20,-(sp)
	trap	#1                              ; Super
	addq.l	#6,sp
	bra.s	super_restore_return

;------------------------------------------------------------------------------
; Runtime start-up: a6 = basepage, a5 = variable area, stack in the variable area; enters supervisor mode
; (Super(0), SSP to $f0(a5)), calls init_runtime (which runs the program), returns to user mode, then either Pexecs
; a pending program ($37b(a5) -> exit_and_pexec) or ends with Pterm0.
;------------------------------------------------------------------------------
startup_main:
	suba.w	#$100,a6
	lea	a5_base(pc),a5
	lea	$aba(a5),sp
	clr.b	super_nest_count(a5)                        ; supervisor nesting count = 0
	pea	$0.w
	move.w	#$20,-(sp)
	trap	#1                              ; Super, Super(0): enter supervisor mode
	addq.l	#6,sp
	move.l	d0,saved_ssp(a5)
	bsr.w	init_runtime
	move.l	saved_ssp(a5),-(sp)
	move.w	#$20,-(sp)
	trap	#1                              ; Super
	addq.l	#6,sp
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
	dc.b	'XBRAOMBA'

; The previous ikbdsys vector (Kbdvbase+$20), after the XBRA 'OMBA' header; called by ikbdsys_hook and restored by
; restore_ikbdsys.
old_ikbdsys_vector:
	dc.w	$0000,$0000

; ikbdsys interrupt hook (code kept as data): calls the old handler, then if a new key arrived in the keyboard Iorec
; buffer marks a key event ($36c(a5)), signals it and lets the key handler look at it (Ctrl-C, Ctrl-S/Q, Help).
ikbdsys_hook:
	dc.w	$45fa,$60f4,$246a,$03e8,$3f12,$247a,$fff0,$4e92
	dc.w	$48e7,$c0e4,$322f,$0018,$4bfa,$60dc,$206d,$03e8
	dc.w	$2268,$fff8,$d2d0,$b250,$670e,$50ed,$036c,$6100
	dc.w	$44d0,$2011,$6100,$01c2,$4cdf,$2703,$548f
	dc.b	'NuXBRAOMBA'

; The previous Timer C ($114) vector, after the XBRA 'OMBA' header; restored by restore_timer_c_vector.
old_timer_c_vector:
	dc.w	$0000,$0000

; 200 Hz Timer C hook (code kept as data): when events are enabled ($84(a5)) and the interrupted PC lies in the
; program code, runs the pending key and timer events at once, else flags them ($36c/$36d) for later; then chains to
; old_timer_c_vector.
timer_c_hook:
	dc.w	$48e7,$8006,$4bfa,$60a4,$4a2d,$0084,$6b2c,$487a
	dc.w	$fecb,$202f,$0012,$b09f,$6520,$b0ad,$0048,$641a
	dc.w	$2b78,$04ba,$011c,$6100,$0066,$6100,$0122,$2f7a
	dc.w	$ffcc,$0008,$4cdf,$2001,$4e75,$50ed,$036c,$50ed
	dc.w	$036d,$6100,$4470,$2f7a,$ffb4,$0008,$4cdf,$2001
	dc.w	$4e75

;------------------------------------------------------------------------------
; Runs pending event handlers (ON KEY / MOUSE / HELP / TIMER) if events are enabled ($84(a5) = 0).\nPreserves the string
; temporaries and the SR flags.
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
	beq.s	.l00252
	bsr.s	run_key_events
.l00252:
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
	beq.s	.l00290
	clr.l	on_error_target(a5)
	moveq	#33,d0
	bra.w	rt_error                        ; ERROR 33 (break)
.l00290:
	bsr.w	key_available
	beq.s	.l002b2
	move.l	on_key_handler(a5),d0
	beq.s	.l002b2
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l002b2:
	move.l	on_mousebut_handler(a5),d0
	beq.s	.l002f0
	move.l	$150(a5),d0
	beq.s	.l002f0
	movea.l	d0,a0
	move.w	mouse_buttons_old(a5),d0
	moveq	#3,d1
	and.w	6(a0),d1
	move.w	d1,mouse_buttons_old(a5)
	or.w	d0,d1
	eor.w	d0,d1
	beq.s	.l002f0
	move.l	on_mousebut_handler(a5),d0
	beq.s	.l002f0
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l002f0:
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
.l00338:
	subq.b	#1,events_disabled(a5)
	sf	timer_event_pending(a5)
	move.l	on_timer_handler(a5),d0
	beq.s	.l00376
	move.l	on_timer_due(a5),d1
	move.l	$4ba.w,d2                       ; _hz_200, due time of ON TIMER reached?
	cmp.l	d2,d1
	bgt.s	.l00376
	add.l	on_timer_interval(a5),d1
	cmp.l	d2,d1
	bgt.s	.l0035c
	move.l	d2,d1
.l0035c:
	move.l	d1,on_timer_due(a5)
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l00376:
	addq.b	#1,events_disabled(a5)
	tst.b	timer_event_pending(a5)
	bne.s	.l00338
	sf	in_event_handler(a5)
	movem.l	(sp)+,d0-d2/a0-a2/a5
	rts

;------------------------------------------------------------------------------
; Inspects a key just typed (d0 = scan code<<16 | ASCII): Ctrl-C raises ERROR 33 (or flags a break while inside\nan
; event), unless break is disabled ($347(a5) / option bit 1 of $b7e(a5)); Ctrl-Q/Ctrl-S clear/set the output pause\nflag
; $342(a5); the Help key (scan code $62) flags the ON HELP event when a handler is set.
;------------------------------------------------------------------------------
handle_key_event:
	dc.w	$b03c,$0003                     ; cmp.b	#$3,d0, Ctrl-C?
	bne.s	handle_key_xon_xoff
	tst.b	break_disabled(a5)
	bne.s	handle_key_xon_xoff
	btst	#$1,option_flags(a5)
	bne.s	handle_key_xon_xoff
	tst.b	events_disabled(a5)
	bmi.s	.l003ae
	clr.l	on_error_target(a5)
	moveq	#33,d0
	bra.w	rt_error
.l003ae:
	st	break_pending(a5)
	st	key_event_pending(a5)
	bsr.w	signal_event

;------------------------------------------------------------------------------
; Part of handle_key_event: Ctrl-Q / Ctrl-S (XON/XOFF) and Help key test.
;------------------------------------------------------------------------------
handle_key_xon_xoff:
	dc.w	$b03c,$0011                     ; cmp.b	#$11,d0
	bne.s	.l003c4
	clr.b	output_paused(a5)
.l003c4:
	dc.w	$b03c,$0013                     ; cmp.b	#$13,d0
	bne.s	.l003ce
	st	output_paused(a5)
.l003ce:
	swap	d0
	dc.w	$b03c,$0062                     ; cmp.b	#$62,d0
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
	bne.s	.l0042c
	clr.b	output_paused(a5)
.l0040e:
	move.l	#$10002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
	tst.w	d0
	beq.s	.l00430
	move.l	#$20002,-(sp)                   ; Bconin(CON)
	bsr.w	rt_bios
	addq.l	#4,sp
	bra.s	.l0040e
.l0042c:
	move.l	(sp)+,d0
	rts
.l00430:
	move.l	(sp)+,d0
	moveq	#0,d0
	rts
	dc.w	$2f3c,$0001,$0002,$6100,$3192,$588f,$4a40,$4e75

;------------------------------------------------------------------------------
; Reads one character from the current input channel $2ec(a5) (0 = keyboard via the following
; wait_key_buffer, else input_char_from_channel). Out: d0.
;------------------------------------------------------------------------------
input_char:
	move.w	input_channel(a5),d0                     ; input channel
	bne.w	input_char_from_channel

;------------------------------------------------------------------------------
; Waits until the key buffer holds a key (polling and running events), then removes it. Out: d0 = key long.
;------------------------------------------------------------------------------
wait_key_buffer:
	subq.b	#1,events_disabled(a5)
	bsr.w	key_available
	sne	d0
	move.w	d0,-(sp)
	addq.b	#1,events_disabled(a5)
	bmi.s	.l00464
	bsr.w	check_pending_events
.l00464:
	move.w	(sp)+,d0
	beq.s	wait_key_buffer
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
	bne.s	expand_function_key_exit
	swap	d1
	subi.b	#$3b,d1                         ; F1 = scan code $3b; Shift+F1..F10 = $54..$5d
	bcs.s	expand_function_key_exit
	dc.w	$b23c,$000a                     ; cmp.b	#$a,d1
	bcs.s	fkey_string_to_buffer
	dc.w	$b23c,$0019                     ; cmp.b	#$19,d1
	bcs.s	expand_function_key_exit
	dc.w	$b23c,$0023                     ; cmp.b	#$23,d1

;------------------------------------------------------------------------------
; Part of poll_keyboard: tests the SHIFT-function-key scancode range.
;------------------------------------------------------------------------------
poll_keyboard_fkey_test:
	bcc.s	expand_function_key_exit
	subi.b	#$f,d1

;------------------------------------------------------------------------------
; Part of expand_function_key: d1 = function key index (0-19); of its 32-byte KEY string at $b22(a5)+32*d1
; the first character replaces the returned key (d0 on the stack) and the rest is pushed into the key buffer.
;------------------------------------------------------------------------------
fkey_string_to_buffer:
	asl.w	#8,d1
	lsr.w	#3,d1
	lea	function_key_strings(a5),a1
	adda.w	d1,a1
	move.b	(a1)+,d0
	beq.s	.l004b2
	move.b	d0,3(sp)
.l004b2:
	moveq	#31,d2
	bra.s	.l004b8
.l004b6:
	bsr.s	push_key_to_buffer
.l004b8:
	move.b	(a1)+,d0
	dbeq	d2,.l004b6

;------------------------------------------------------------------------------
; Exit of expand_function_key: restores d0-d1/a1 (d0 = the possibly replaced key) and returns.
;------------------------------------------------------------------------------
expand_function_key_exit:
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
	bne.s	.l004d8
	moveq	#0,d1
.l004d8:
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
	dc.w	$b03c,$001a                     ; cmp.b	#$1a,d0
	beq.s	error_62_input_past_end
	addq.w	#1,d1
	move.w	d1,$e(a3)
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Raises ERROR 62 (input past end of file).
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
	dc.w	$b03c,$0050                     ; cmp.b	#$50,d0
	beq.s	.l0054c
	dc.w	$b03c,$0056                     ; cmp.b	#$56,d0
	beq.s	.l00550
	dc.w	$b03c,$0043                     ; cmp.b	#$43,d0
	beq.w	wait_key_buffer
	dc.w	$b03c,$004d                     ; cmp.b	#$4d,d0
	beq.s	.l00554
	bra.w	err_bad_file_mode
.l0054c:
	moveq	#0,d0
	bra.s	.l00552
.l00550:
	moveq	#1,d0
.l00552:
	bra.s	.l00556
.l00554:
	moveq	#3,d0
.l00556:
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

;------------------------------------------------------------------------------
; Saves the return address and the data address of the basepage, sets the pointers $1c-$28(a5), reads the option
; flags\n$b7e(a5) from the program header, Mshrinks the program, installs the critical-error handler (unless option bit
; 2)\nand the joystick vector hook.
;------------------------------------------------------------------------------
init_runtime_main:
	move.l	(sp)+,init_return_address(a5)
	move.l	$10(a6),program_data(a5)
	lea	$9a4(a5),a0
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
	beq.s	.l005b8
	lea	$30(a3),a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	adda.l	(a3)+,a0
	move.b	$27(a0),d1
.l005b8:
	move.b	d1,option_flags(a5)
	bsr.w	relocate_program
	move.l	$18(a6),d0
	add.l	$1c(a6),d0
	sub.l	a6,d0
	move.l	d0,-(sp)
	move.l	a6,-(sp)
	move.l	#$4a0000,-(sp)                  ; Mshrink to the program size
	trap	#1                              ; Mshrink
	addq.l	#8,sp
	bsr.w	set_var_base
	lea	old_etv_critic(pc),a0
	move.l	$404.w,(a0)                     ; etv_critic
	move.w	#$22,-(sp)                      ; Kbdvbase
	trap	#14                             ; Kbdvbase
	movea.l	d0,a0
	lea	$18(a0),a0                      ; joyvec
	movea.l	(a0),a1
	movem.l	a0-a1,joyvec_save(a5)
	lea	joystick_hook(pc),a1
	move.l	a1,(a0)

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
	move.l	a6,basepage(a5)
	move.b	$484.w,saved_conterm(a5)                 ; conterm
	bset	#$3,$484.w                      ; conterm, conterm bit 3: Bconin returns the shift state
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#13,d0
.l00656:
	move.l	(a0)+,(a1)+
	dbra	d0,.l00656
	lea	xbra_old_divzero_vector(pc),a0
	move.l	$14.w,(a0)
	lea	$c0.w,a0
	moveq	#6,d0
.l0066a:
	move.l	(a0)+,(a1)+
	dbra	d0,.l0066a
	btst	#$0,option_flags(a5)
	bne.s	.l00686
	lea	$8.w,a0                         ; bus error vector
	lea	exception_handler_offsets(pc),a2
	moveq	#13,d0
	bsr.w	offsets_to_addresses
.l00686:
	lea	exception_handlers_2(pc),a0
	move.l	a0,$14.w
	lea	$c0.w,a0
	lea	fpu_exception_handler_offsets(pc),a2
	moveq	#6,d0
	bsr.w	offsets_to_addresses
	movea.l	program_data(a5),a3
	move.l	$1000.w,stack_size(a5)
	move.l	#$40000,memory_reserve(a5)
	move.w	#$2000,sr
	move.l	$4f2.w,$118(a5)                 ; _sysbase

;------------------------------------------------------------------------------
; appl_init (ap_id to $3ac(a5)), graf_handle (handle to $3dc(a5)), graf_mouse(ARROW).
;------------------------------------------------------------------------------
init_aes:
	moveq	#1,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$40e(a5)
	moveq	#10,d0                          ; appl_init
	bsr.w	aes_call                        ; appl_init
	move.w	aes_intout(a5),ap_id(a5)
	lea	work_buffer(a5),a0
	lea	$a0(a5),a1
	moveq	#15,d0
.l006d8:
	move.w	(a0)+,(a1)+
	dbra	d0,.l006d8
	moveq	#5,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$40e(a5)
	moveq	#77,d0                          ; graf_handle
	bsr.w	aes_call                        ; graf_handle
	move.w	aes_intout(a5),vdi_handle(a5)
	moveq	#1,d0
	lea	aes_control_counts(a5),a0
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
;------------------------------------------------------------------------------
init_screen_state:
	bsr.w	vdi_open_workstation

;------------------------------------------------------------------------------
; Continues the start-up (calls mod_140_part16).
;------------------------------------------------------------------------------
init_runtime_3:
	bsr.w	alloc_stack_and_strings

;------------------------------------------------------------------------------
; Unless option bit 7 or the program header says otherwise, opens OM-BASIC.INF and reads $286 bytes of
; settings\n(function key strings etc.) to $8f4(a5).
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
	lea	old_etv_term(pc),a0
	move.l	$408.w,(a0)                     ; etv_term
	lea	etv_term_hook(pc),a0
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

; Joystick packet hook installed in Kbdvbase joyvec (code kept as data: lea x(pc),a1; addq.l #1,a0;
; move.b (a0)+,(a1)+; move.b (a0),(a1); rts): stores the two joystick bytes of the IKBD packet at $3e/$3f(a5).
joystick_hook:
	dc.w	$43fa,$5b42,$5288,$12d8,$1290,$4e75

; The previous etv_critic ($404) vector saved at start-up and restored by restore_conterm_critic
; (5.08 installs no critical-error hook of its own).
old_etv_critic:
	dc.w	$0000,$0000

;------------------------------------------------------------------------------
; Start-up: allocates the stack ($dc(a5) bytes, or the size from the header's BRA block) and the string area\n(the size
; from the header, or all free memory minus $e0(a5), at least $1000 bytes); sp = new stack. Out of memory -> mod_1e6.
;------------------------------------------------------------------------------
alloc_stack_and_strings:
	movea.l	(sp)+,a4
	movea.l	program_data(a5),a3
	lea	$30(a3),a1
	move.l	a1,d4
	move.l	6(a1),d0
	addq.l	#1,d0
	dc.w	$c07c,$fffe                     ; and.w	#$fffe,d0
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
	move.l	d0,stack_size(a5)
	move.l	a1,stack_block(a5)
	adda.l	d0,a1
	movea.l	a1,a3
	sf	$9b4(a5)
	movea.l	d4,a1
	move.l	2(a1),d0
	tst.l	d0
	beq.s	.l007e4
	addq.l	#1,d0
	dc.w	$c07c,$fffe                     ; and.w	#$fffe,d0
	st	$9b4(a5)
	bra.s	.l0080c
.l007e4:
	clr.l	(sp)
	subq.l	#1,(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc, Malloc(-1): free memory
	tst.l	d0
	ble.s	out_of_memory_at_start
	move.l	memory_reserve(a5),d1
	addq.l	#1,d1
	dc.w	$c27c,$fffe                     ; and.w	#$fffe,d1
	move.l	d1,memory_reserve(a5)
	sub.l	d1,d0
	move.l	#$10000,d1
	cmp.l	d1,d0
	bmi.s	out_of_memory_at_start
.l0080c:
	move.l	d0,(sp)
	move.l	d0,string_area_size(a5)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc, Malloc string area
	tst.l	d0
	ble.s	out_of_memory_at_start
	move.l	d0,string_area(a5)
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
.l0084e:
	move.l	(a0)+,(a1)+
	dbra	d2,.l0084e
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
	lea	$aba(a5),sp
	move.l	string_area(a5),-(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	move.l	stack_block(a5),(sp)
	move.w	#$49,-(sp)
	trap	#1                              ; Mfree
	addq.l	#8,sp
	jmp	(a3)
	dc.b	'XBRAOMBA'

; The previous etv_term ($408) vector, after the XBRA 'OMBA' header; restored by restore_system_vectors and
; chained to by etv_term_hook.
old_etv_term:
	dc.w	$0000,$0000

; etv_term hook (code kept as data): when the terminating process is this program, restores the system vectors
; (restore_system_vectors), then chains to old_etv_term.
etv_term_hook:
	dc.w	$48e7,$f8fc,$2078,$04f2,$2268,$0028,$0c68,$0102
	dc.w	$0002,$6412,$43f8
	dc.b	'`,0)',0
	dc.b	$1c,$e2,$48,$59,$40,$66,$04,$d2,$fc,$27,$10,$4b,$fa,$59,$8e,$20
	dc.b	$6d,$00,$80,$b1,$d1,$66,$02,$61,$0a,$4c,$df,$3f,$1f,$2f,$3a,$ff
	dc.b	$c2,$4e,$75

;------------------------------------------------------------------------------
; Restores etv_term, MFP, the screen address, the joystick vector, the exception vectors, Timer C, ikbdsys,\nconterm and
; etv_critic.
;------------------------------------------------------------------------------
restore_system_vectors:
	move.l	old_etv_term(pc),$408.w         ; etv_term
	movem.l	joyvec_save(a5),a0-a1
	move.l	a1,(a0)

;------------------------------------------------------------------------------
; Restores the exception vectors $8-$3c, $14 and $c0-$d8 saved at start-up.
;------------------------------------------------------------------------------
restore_exception_vectors:
	lea	$8.w,a0                         ; bus error vector
	lea	saved_exception_vectors(pc),a1
	moveq	#13,d0
.l00928:
	move.l	(a1)+,(a0)+
	dbra	d0,.l00928
	move.l	xbra_old_divzero_vector(pc),$14.w
	lea	$c0.w,a0
	moveq	#6,d0
.l0093a:
	move.l	(a1)+,(a0)+
	dbra	d0,.l0093a

;------------------------------------------------------------------------------
; Disables interrupts and restores Timer C, ikbdsys, conterm and etv_critic.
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
	move.w	#$2000,sr
	rts
	movem.l	d0-d7/a0-a6,-(sp)
	btst	#$3,option_flags(a5)
	beq.s	.l00992
	movea.l	$40(sp),a0
.l0097c:
	move.b	(a0)+,d0
	beq.s	.l00986
	bsr.w	output_char
	bra.s	.l0097c
.l00986:
	move.l	#$20002,-(sp)
	bsr.w	rt_bios
	addq.l	#4,sp
.l00992:
	move.l	$3c(sp),$40(sp)
	movem.l	(sp)+,d0-d7/a0-a6
	addq.l	#4,sp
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
	beq.s	return_to_startup

;------------------------------------------------------------------------------
; Calls mod_1f8 (screen restore).
;------------------------------------------------------------------------------
exit_restore_screen:
	bsr.w	vdi_close_workstation

;------------------------------------------------------------------------------
; appl_exit.
;------------------------------------------------------------------------------
exit_appl_exit:
	clr.l	aes_control_counts(a5)
	clr.l	$40e(a5)
	moveq	#19,d0
	bsr.w	aes_call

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
	bne.s	.l009f6
	adda.w	#$1fe,a1
	subq.w	#1,d0
	bne.s	relocate_loop
	bra.s	relocate_done
.l009f6:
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
;------------------------------------------------------------------------------
clear_free_blocks:
	move.l	malloc_list(a5),d0
	beq.s	.l00a46
	movea.l	d0,a0
	move.l	(a0),malloc_list(a5)
	move.l	d0,-(sp)
	move.w	#$49,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bra.s	clear_free_blocks
.l00a46:
	clr.l	malloc_list(a5)

;------------------------------------------------------------------------------
; Resets ON KEY/TIMER/HELP/MOUSE/break handlers, sets the memory pointers (program, variables, string heap,\nstack
; limits) from the program header, clears all variables (doubles, singles, integers, strings) and\nthe ON ERROR target,
; enables events.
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
	move.l	a2,$48(a5)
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
	bra.s	.l00b12
.l00b0c:
	move.w	d3,(a3)+                        ; double: $8000 0 0 = zero
	move.l	d1,(a3)+
	move.l	d1,(a3)+
.l00b12:
	dbra	d0,.l00b0c
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00b22
.l00b1e:
	move.w	d3,(a3)+                        ; single: $8000 0 = zero
	move.l	d1,(a3)+
.l00b22:
	dbra	d0,.l00b1e
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00b2e
	move.w	d1,(a3)+
.l00b2e:
	lsr.l	#1,d0
	bcc.s	.l00b38
	bra.s	.l00b36
.l00b34:
	move.l	d1,(a3)+
.l00b36:
	move.l	d1,(a3)+
.l00b38:
	dbra	d0,.l00b34
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00b48
.l00b44:
	move.l	a5,(a3)+                        ; string: address a5 (empty), length 0
	move.w	d1,(a3)+
.l00b48:
	dbra	d0,.l00b44
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00b54
	move.w	d1,(a3)+
.l00b54:
	lsr.l	#1,d0
	bcc.s	.l00b5e
	bra.s	.l00b5c
.l00b5a:
	move.l	d1,(a3)+
.l00b5c:
	move.l	d1,(a3)+
.l00b5e:
	dbra	d0,.l00b5a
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
	bcs.s	.l00b9a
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
.l00b9a:
	dc.w	$927c,$0020                     ; sub.w	#$20,d1
	beq.s	.l00bb0
	bcc.s	to_long_overflow
	neg.w	d1
	moveq	#0,d6
	lsr.l	d1,d0
	addx.l	d6,d0
	neg.l	d0
	move.l	(sp)+,d6
	rts
.l00bb0:
	dc.w	$b0bc,$8000,$0000               ; cmp.l	#$80000000,d0
	bne.s	to_long_overflow
	move.l	a0,-(sp)
	movea.l	8(sp),a0
	move.w	-(a0),d6
	movea.l	(sp)+,a0
	dc.w	$bc7c,$1398                     ; cmp.w	#$1398,d6
	beq.s	to_long_min
	tst.l	d4
	bmi.s	to_long_overflow

;------------------------------------------------------------------------------
; Restores d6 and returns.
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
	bpl.s	.l00bec
	addq.l	#1,d0
	bmi.s	.l00bec
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l00bec:
	rts

;------------------------------------------------------------------------------
; Long d0 to single (d0 = normalised mantissa, d1 = exponent*2 + sign; zero = d1 $8000).
; jsr $13a0(a5): long d0 to single d0/d1 (normalised mantissa, d1 = exponent*2 + sign; 0 -> d1 = $8000)
;------------------------------------------------------------------------------
rt_long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.s	.l00c16
	bpl.s	.l00bfc
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l00c14
.l00bfc:
	dc.w	$b0bc,$0000,$8000               ; cmp.l	#$8000,d0
	bcc.s	.l00c0a
	dc.w	$927c,$0020                     ; sub.w	#$20,d1
	swap	d0
.l00c0a:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l00c0a
	subq.w	#1,d1
.l00c14:
	rts
.l00c16:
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
	bcs.s	.l00c86
	movea.l	(a2),a2
	tst.b	-$4(a2)
	bmi.s	.l00c6a
	adda.w	d0,a2
	moveq	#0,d0
	move.b	-(a2),d0
	move.w	(sp)+,d1                        ; byte at position d0
	rts
.l00c6a:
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
.l00c86:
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
	move.w	screen_planes(a5),$c(a3)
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
	move.w	screen_planes(a5),$c(a2)
	clr.w	$a(a2)
	suba.l	a1,a1
	sf	-(sp)

;------------------------------------------------------------------------------
; Common part of BITBLT: fills the MFDBs, clips the rectangles (and to the CLIP area $31e-$324(a5) if $31d(a5)),\nthen
; calls vro_cpyfm (VDI 109) with the mode d0.
;------------------------------------------------------------------------------
bitblt_common:
	move.l	a0,(a2)
	move.l	a1,(a3)
	move.w	d0,vdi_intin(a5)
	lea	$9e2(a5),a0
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
	bcs.s	.l00cfc
	move.w	d6,d2
.l00cfc:
	cmp.w	d7,d3
	bcs.s	.l00d02
	move.w	d7,d3
.l00d02:
	subq.w	#1,d2
	subq.w	#1,d3
	move.w	d2,d6
	move.w	d3,d7
	add.w	d0,d2
	add.w	d1,d3
	add.w	d4,d6
	add.w	d5,d7
	tst.w	d0
	bpl.s	.l00d1a
	sub.w	d0,d4
	clr.w	d0
.l00d1a:
	tst.w	d1
	bpl.s	.l00d22
	sub.w	d1,d5
	clr.w	d1
.l00d22:
	tst.w	d4
	bpl.s	.l00d2a
	sub.w	d4,d0
	clr.w	d4
.l00d2a:
	tst.w	d5
	bpl.s	.l00d32
	sub.w	d5,d1
	clr.w	d5
.l00d32:
	tst.b	(sp)+
	bne.s	.l00d68
	tst.b	clip_on(a5)
	beq.s	.l00d68
	lea	$36a(a5),a1
	cmp.w	(a1),d7
	blt.s	.l00d4a
	sub.w	(a1),d7
	sub.w	d7,d3
	move.w	(a1),d7
.l00d4a:
	cmp.w	-(a1),d6
	blt.s	.l00d54
	sub.w	(a1),d6
	sub.w	d6,d2
	move.w	(a1),d6
.l00d54:
	cmp.w	-(a1),d5
	bgt.s	.l00d5e
	sub.w	(a1),d5
	sub.w	d5,d1
	move.w	(a1),d5
.l00d5e:
	cmp.w	-(a1),d4
	bgt.s	.l00d68
	sub.w	(a1),d4
	sub.w	d4,d0
	move.w	(a1),d4
.l00d68:
	cmp.w	d0,d2
	blt.s	.l00d6e
	cmp.w	d1,d3                           ; empty rectangle: nothing to do
.l00d6e:
	blt.s	.l00d8e
	movem.l	a2-a3,$420(a5)
	move.l	#$6d0004,vdi_contrl(a5)               ; vro_cpyfm: opcode 109, 4 points, 1 intin
	move.w	#$1,$418(a5)
	movem.w	d0-d7,work_buffer(a5)
	bsr.w	vdi_call
.l00d8e:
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
	bcc.s	.l00e02
	move.b	(a1)+,(a0)+
.l00e02:
	lsr.w	#1,d3
	bcc.s	.l00e10
	bra.s	.l00e0c
.l00e08:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e0c:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e10:
	dbra	d3,.l00e08
	movea.l	d4,a1
	lsr.w	#1,d5
	bcc.s	.l00e1c
	move.b	(a1)+,(a0)+
.l00e1c:
	lsr.w	#1,d5
	bcc.s	.l00e2a
	bra.s	.l00e26
.l00e22:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e26:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l00e2a:
	dbra	d5,.l00e22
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
	moveq	#9,d0                           ; ',' in PRINT: TAB

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output channel (mod_166).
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
;------------------------------------------------------------------------------
print_newline:
	move.l	d0,-(sp)

;------------------------------------------------------------------------------
; Prints CR and LF (mod_166), restores d0.
;------------------------------------------------------------------------------
print_crlf:
	moveq	#13,d0                          ; CR
	bsr.w	output_char
	moveq	#10,d0                          ; LF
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
	adda.l	d1,a0                           ; skip the text
	btst	#$0,d1
	bne.s	.l00e7a                         ; pad to an even address
	addq.l	#1,a0
.l00e7a:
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
	bne.s	.l00e96
	moveq	#2,d5
.l00e96:
	dc.w	$da7c,$000e                     ; add.w	#$e,d5
	lea	$c(sp),a1
	addq.l	#1,(a1)
	move.l	(a1)+,d6
	bra.s	.l00eb4
.l00ea4:
	addq.l	#2,a1
	addq.w	#1,(a1)
	move.l	d6,d3
	swap	d3
	mulu.w	(a1),d3
	swap	d3
	mulu.w	(a1)+,d6
	add.l	d3,d6
.l00eb4:
	dbra	d7,.l00ea4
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
	beq.s	.l00eec
	movea.l	(a0),a3
	suba.l	d5,a3
	movea.l	a3,a4
	movea.l	a3,a1
	move.l	(a1)+,d4
	adda.l	d4,a4
	sub.l	d5,d4
	move.l	d5,d3
.l00eec:
	move.l	d6,d7
	add.l	d5,d7
	sub.l	d4,d7
	sub.l	d3,d7
	move.l	d4,-(sp)
	move.l	d7,d4
	move.l	d4,-(sp)
	movem.l	a0-a1,-(sp)
	movea.l	a4,a0
	bra.s	.l00f0c
.l00f02:
	movea.l	a6,a1
	adda.w	8(a0),a1
	add.l	d4,(a1)
	adda.l	(a0),a0
.l00f0c:
	cmpa.l	string_heap_ptr(a5),a0
	bne.s	.l00f02
	movem.l	(sp)+,a0-a1
	add.l	d4,string_heap_ptr(a5)
	bsr.w	heap_shift
	move.l	(sp)+,d4
	lea	channel_buffers(a5),a1                     ; move the FIELD buffer pointers of the 16 channels too
	moveq	#15,d3
.l00f26:
	add.l	d4,(a1)
	adda.w	#$10,a1
	dbra	d3,.l00f26
	move.l	(sp)+,d4
	move.l	d6,(a3)
	add.l	d5,(a3)+
	move.l	d2,(a3)
	swap	d2
	dc.w	$b47c,$ffff                     ; cmp.w	#$ffff,d2
	beq.s	.l00f44
	bclr	#$7,(a3)
.l00f44:
	swap	d2
	addq.l	#4,a3
	move.w	d0,(a3)+
	move.w	d1,(a3)+
	lea	$c(sp),a1
	subq.w	#1,d1
	bne.s	.l00f58
	move.l	(a1),(a3)+
	bra.s	.l00f60
.l00f58:
	addq.l	#2,a1
	move.w	(a1)+,(a3)+
	dbra	d1,.l00f58
.l00f60:
	move.l	a3,(a0)
	adda.l	d4,a3
	sub.l	d4,d6
	ble.s	.l00fac
	moveq	#0,d0                           ; fill the new elements: 0 / 0.0 / empty string per type
	move.w	#$8000,d1
	moveq	#10,d3
	swap	d2
	dc.w	$b47c,$ffff                     ; cmp.w	#$ffff,d2
	beq.s	.l00fc8
	bclr	#$f,d2
	bne.s	.l00fd2
	subq.b	#1,d2
	beq.s	.l00fb2
	bcs.s	.l00fbc
	bmi.s	.l00fc8
	lsr.l	#2,d6
	bcc.s	.l00f8c
	move.w	d0,(a3)+
.l00f8c:
	lsr.l	#1,d6
	bcc.s	.l00f92
	move.l	d0,(a3)+
.l00f92:
	lsr.l	#1,d6
	bcs.s	.l00f9e
	bra.s	.l00fa2
.l00f98:
	swap	d6
.l00f9a:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l00f9e:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l00fa2:
	dbra	d6,.l00f9a
	swap	d6
	dbra	d6,.l00f98
.l00fac:
	movem.l	(sp)+,a3-a4
	rts
.l00fb2:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l00fb2
	bra.s	.l00fac
.l00fbc:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	sub.l	d3,d6
	bgt.s	.l00fbc
	bra.s	.l00fac
.l00fc8:
	move.l	a5,(a3)+
	move.w	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l00fc8
	bra.s	.l00fac
.l00fd2:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	dc.w	$9cbc,$0000,$000c               ; sub.l	#$c,d6
	bgt.s	.l00fd2
	bra.s	.l00fac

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
	tst.b	fpu_mode(a5)
	beq.s	.l0109a
	move.l	a0,-(sp)
	movea.l	using_buffer_ptr(a5),a0
	tst.b	-$28(a0)
	movem.l	(sp)+,a0
	beq.s	rt_str_long_decimal
	dc.w	$f200,$4000,$6060
.l0109a:
	tst.b	using_flag(a5)
	beq.s	rt_str_long_decimal
	bsr.w	rt_long_to_single
	bra.s	rt_str_single

;------------------------------------------------------------------------------
; jsr $1908(a5): STR$ of a long d0 in decimal (no USING), FPU library (BASLIB_4): out d0/d1 = temporary string; used by
; rt_str_long in FPU mode
;------------------------------------------------------------------------------
rt_str_long_decimal:
	movem.l	d2-d6/a0,-(sp)
	moveq	#10,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc

;------------------------------------------------------------------------------
; Writes the long d2 in base d6 (digits 0-9, A-Z) backwards into the temporary string a0 (d1 = its size),\npreceded by
; '-' or a space. Out: d0 = address, d1 = length.
;------------------------------------------------------------------------------
long_to_string_base:
	moveq	#32,d5
	tst.l	d2
	bpl.s	.l010be
	neg.l	d2
	moveq	#45,d5
.l010be:
	adda.w	d1,a0
	moveq	#1,d1
.l010c2:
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
	dc.w	$d83c,$0030                     ; add.b	#$30,d4
	dc.w	$b83c,$003a                     ; cmp.b	#$3a,d4
	bcs.s	.l010e2
	addq.w	#7,d4
.l010e2:
	move.b	d4,-(a0)
	addq.w	#1,d1
	tst.l	d2
	bne.s	.l010c2
	move.b	d5,-(a0)
	move.l	a0,d0
	movem.l	(sp)+,d2-d6/a0
	rts

;------------------------------------------------------------------------------
; jsr $1424(a5): STR$ of a single d0/d1: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_single:
	tst.b	fpu_mode(a5)
	beq.s	.l01108
	movem.l	d2-d7/a0-a4,-(sp)
	moveq	#8,d7
	moveq	#10,d6
	moveq	#69,d5
	bra.w	using_format_fpu_number

;------------------------------------------------------------------------------
; STR$ of a single d0/d1: out d0/d1 = temporary string. With the USING flag $32c(a5) set, the number is formatted\nwith
; the current USING format instead.
;------------------------------------------------------------------------------
.l01108:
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
	beq.s	.l01164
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
	bcc.s	.l0114c
	move.w	(a1)+,(a0)+
.l0114c:
	lsr.w	#1,d3
	bcc.s	.l01152
	move.l	(a1)+,(a0)+
.l01152:
	lsr.w	#1,d3
	bcc.s	.l01160
	bra.s	.l0115c
.l01158:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l0115c:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01160:
	dbra	d3,.l01158
.l01164:
	movem.l	(sp)+,d2-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; jsr $1428(a5): STR$ of a double d0/d1/d4: out d0/d1 = temporary string (USING format applied when active)
;------------------------------------------------------------------------------
rt_str_double:
	tst.b	fpu_mode(a5)
	beq.s	.l0117e
	movem.l	d2-d7/a0-a4,-(sp)
	moveq	#17,d7
	moveq	#16,d6
	moveq	#68,d5
	bra.w	using_format_fpu_number

;------------------------------------------------------------------------------
; STR$ of a double d0/d1/d4: out d0/d1 = temporary string (USING format applied when $32c(a5) is set).
;------------------------------------------------------------------------------
.l0117e:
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
	beq.s	.l011da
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
	bcc.s	.l011c2
	move.w	(a1)+,(a0)+
.l011c2:
	lsr.w	#1,d3
	bcc.s	.l011c8
	move.l	(a1)+,(a0)+
.l011c8:
	lsr.w	#1,d3
	bcc.s	.l011d6
	bra.s	.l011d2
.l011ce:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l011d2:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l011d6:
	dbra	d3,.l011ce
.l011da:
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
	bpl.s	.l01220
	neg.l	d1
.l01220:
	tst.l	d0
	bpl.s	.l01228
	not.w	(sp)
	neg.l	d0
.l01228:
	dc.w	$b2bc,$0001,$0000               ; cmp.l	#$10000,d1
	bcc.s	.l0124e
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
	beq.s	.l0124c
	neg.l	d0
.l0124c:
	rts
.l0124e:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	moveq	#0,d4
	bra.s	.l01260
.l0125a:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l01260:
	bcc.s	.l0125a
.l01262:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l01276
	move.l	d4,d0
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l01274
	neg.l	d0
.l01274:
	rts
.l01276:
	cmp.l	d1,d0
	bcs.s	.l01262
	sub.l	d1,d0
	bset	d3,d4
	bra.s	.l01262

;------------------------------------------------------------------------------
; MOD of longs: d0 = d0 MOD d1 (sign of the dividend).
; jsr $1448(a5): MOD of longs: d0 = d0 MOD d1 (remainder, sign of the dividend)
;------------------------------------------------------------------------------
rt_long_mod:
	tst.l	d1
	smi	-(sp)
	bpl.s	.l01288
	neg.l	d1
.l01288:
	tst.l	d0
	bpl.s	.l01290
	not.w	(sp)
	neg.l	d0
.l01290:
	dc.w	$b2bc,$0001,$0000               ; cmp.l	#$10000,d1
	bcc.s	.l012b0
	move.w	d0,-(sp)
	clr.w	d0
	swap	d0
	divu.w	d1,d0
	move.w	(sp)+,d0
	divu.w	d1,d0
	clr.w	d0
	swap	d0
	tst.b	(sp)+
	beq.s	.l012ae
	neg.l	d0
.l012ae:
	rts
.l012b0:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	bra.s	.l012c0
.l012ba:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l012c0:
	bcc.s	.l012ba
.l012c2:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l012d4
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l012d2
	neg.l	d0
.l012d2:
	rts
.l012d4:
	cmp.l	d1,d0
	bcs.s	.l012c2
	sub.l	d1,d0
	bra.s	.l012c2

;------------------------------------------------------------------------------
; String times a count: new temporary string = d2 copies of the string d0/d1 (too long -> mod_161).
; jsr $144c(a5): a string times a count: new temporary = d2 copies of the string d0/d1; out d0/d1; too long -> ERROR 15
;------------------------------------------------------------------------------
rt_string_times:
	movem.l	d3-d5/a0-a1,-(sp)
	move.w	d1,d5
	move.l	d0,d4
	mulu.w	d2,d1
	dc.w	$b2bc,$0000,$8000               ; cmp.l	#$8000,d1
	bcc.w	err_string_too_long
	bsr.w	str_alloc
	bra.s	.l01312
.l012f6:
	movea.l	d4,a1
	move.w	d5,d3
	lsr.w	#1,d3
	bcc.s	.l01300
	move.b	(a1)+,(a0)+
.l01300:
	lsr.w	#1,d3
	bcc.s	.l0130e
	bra.s	.l0130a
.l01306:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0130a:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0130e:
	dbra	d3,.l01306
.l01312:
	dbra	d2,.l012f6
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
	bne.s	.l01326
	move.l	a5,(a2)+
	move.w	d1,(a2)
	rts
.l01326:
	movem.l	d2/a0-a1,-(sp)
	movea.l	temp_string_ptr(a5),a1
	suba.w	d1,a1
	subq.l	#7,a1
	movea.l	string_heap_top(a5),a0
	cmpa.l	a0,a1
	bcc.s	.l01348
	bsr.w	str_garbage_collect
	movea.l	string_heap_top(a5),a0
	cmpa.l	a0,a1
	bcs.w	err_out_of_memory
.l01348:
	move.w	d1,d2
	addq.w	#1,d2
	dc.w	$c47c,$fffe                     ; and.w	#$fffe,d2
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
	beq.s	.l01388
	lsr.w	#1,d1
	bcc.s	.l01374
	move.b	(a2)+,(a1)+
.l01374:
	lsr.w	#1,d1
	bcc.s	.l01382
	bra.s	.l0137e
.l0137a:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l0137e:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l01382:
	dbra	d1,.l0137a
	bra.s	.l013a8
.l01388:
	addq.w	#1,d1
	lsr.w	#2,d1                           ; even source: copy by words/longs
	bcc.s	.l01390
	move.w	(a2)+,(a1)+
.l01390:
	lsr.w	#1,d1
	bcc.s	.l01396
	move.l	(a2)+,(a1)+
.l01396:
	lsr.w	#1,d1
	bcc.s	.l013a4
	bra.s	.l013a0
.l0139c:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l013a0:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l013a4:
	dbra	d1,.l0139c
.l013a8:
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Compares two singles: right (d0/d1) with left (d2/d3); sets the flags (sign in bit 0 of the exponent word).\nDifferent
; signs: d0 = 1 / -1.
; jsr $1454(a5): compares two singles: flags as for right (d0/d1) - left (d2/d3)
;------------------------------------------------------------------------------
rt_single_compare:
	bclr	#$0,d1
	bne.s	.l013c8
	bclr	#$0,d3
	bne.s	compare_greater
	cmp.w	d3,d1
	beq.s	.l013be
	rts
.l013be:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l013c8:
	bclr	#$0,d3
	beq.s	compare_less
	cmp.w	d1,d3
	beq.s	.l013d4
	rts
.l013d4:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = 1.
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
	bne.s	.l0140c
	bclr	#$0,d3
	bne.s	compare_greater
	cmp.w	d3,d1
	beq.s	.l013f8
	rts
.l013f8:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l01404
	rts
.l01404:
	bchg	d1,d4
	bchg	d1,d5
	cmp.l	d5,d4
	rts
.l0140c:
	bclr	#$0,d3
	beq.s	compare_less
	cmp.w	d1,d3
	beq.s	.l01418
	rts
.l01418:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l01424
	rts
.l01424:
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
;------------------------------------------------------------------------------
set_output_channel:
	bsr.s	get_channel_mode
	dc.w	$b27c,$004f                     ; cmp.w	#$4f,d1
	beq.s	.l0145e
	dc.w	$b27c,$0041                     ; cmp.w	#$41,d1
	beq.s	.l0145e
	dc.w	$b27c,$004b                     ; cmp.w	#$4b,d1
	beq.s	.l0145e
	dc.w	$b27c,$0050                     ; cmp.w	#$50,d1
	beq.s	.l0145e
	dc.w	$b27c,$0056                     ; cmp.w	#$56,d1
	beq.s	.l0145e
	dc.w	$b27c,$0043                     ; cmp.w	#$43,d1
	beq.s	.l0145e
	dc.w	$b27c,$004d                     ; cmp.w	#$4d,d1
	bne.w	err_bad_file_mode
.l0145e:
	move.w	d0,(a1)
	rts

;------------------------------------------------------------------------------
; Channel d0: a0 = its entry in the channel table, d1 = its mode/device letter (closed -> mod_14c; 0 or negative ->
; 'V').
;------------------------------------------------------------------------------
get_channel_mode:
	lea	$21a(a5),a0
	move.w	d0,d1
	bpl.s	.l0146e
.l0146a:
	moveq	#86,d1
	rts
.l0146e:
	subq.w	#1,d1
	bmi.s	.l0146a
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
	dc.w	$b27c,$0049                     ; cmp.w	#$49,d1
	beq.s	.l0149e
	dc.w	$b27c,$0056                     ; cmp.w	#$56,d1
	beq.s	.l0149e
	dc.w	$b27c,$0043                     ; cmp.w	#$43,d1
	beq.s	.l0149e
	dc.w	$b27c,$004d                     ; cmp.w	#$4d,d1
	bne.w	err_bad_file_mode
.l0149e:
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
.l014f0:
	move.w	(a0)+,d1
	cmp.w	(a0)+,d0
	dbeq	d2,.l014f0
	bne.s	.l014fc
	move.w	d1,d0
.l014fc:
	sf	keep_common(a5)
	sf	output_paused(a5)
	move.w	d0,error_number(a5)
	moveq	#0,d1
	move.w	d0,d1
	dc.w	$c07c,$00ff                     ; and.w	#$ff,d0
	dc.w	$b07c,$0039                     ; cmp.w	#$39,d0
	lea	err_messages(pc),a0
	bne.s	.l01530
	lsr.w	#8,d1
	divu.w	#$a,d1
	dc.w	$82bc,$0030,$0030               ; or.l	#$300030,d1
	move.b	d1,$1fa(a0)
	swap	d1
	move.b	d1,$1fb(a0)
.l01530:
	clr.w	d1
.l01532:
	move.b	(a0),d1
	adda.w	d1,a0
	dbra	d0,.l01532
	clr.w	d0
	move.b	(a0)+,d1
	subq.w	#1,d1
	ble.s	.l01530
	move.l	a0,error_message_ptr(a5)
	move.w	d1,error_message_len(a5)
	move.l	statement_pc(a5),d0
	beq.s	error_reset_io
	move.l	statement_sp(a5),error_sp(a5)
	move.l	d0,error_address_2(a5)
	move.l	d0,$338(a5)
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
	beq.s	.l01592
	move.w	d7,-(sp)
	move.w	#$3e,-(sp)
	trap	#1                              ; Fclose
	addq.l	#4,sp
.l01592:
	tas	in_error_handler(a5)                        ; error inside the error handler: stop
	bne.s	.l015aa
	move.l	on_error_target(a5),d0
	beq.s	.l015aa
	movea.l	d0,a0
	addq.b	#1,events_disabled(a5)
	bsr.w	check_pending_events
	jmp	(a0)
.l015aa:
	movea.l	stack_top(a5),sp
	lea	error_prefix_text(pc),a0
	move.l	a0,d0
	moveq	#8,d1
	bsr.w	rt_print_string
	move.l	error_message_ptr(a5),d0
	move.w	error_message_len(a5),d1
	bsr.w	rt_print_string
	tst.w	error_line(a5)                        ; line number known?
	bne.s	.l015da
	lea	trace_on_hint_text(pc),a0
	move.l	a0,d0
	moveq	#125,d1
	bsr.w	rt_print_string
	bra.s	.l015f0
.l015da:
	lea	error_in_text(pc),a0
	move.l	a0,d0
	moveq	#4,d1
	bsr.w	rt_print_string
	moveq	#0,d0
	move.w	error_line(a5),d0
	bsr.w	rt_print_long_newline
.l015f0:
	movea.l	kbd_iorec_tail(a5),a0
	move.w	(a0),2(a0)
	bsr.w	input_char
	bra.w	end_program_cleanup

; Text: CR LF, ESC l (clear line), '? ', printed (8 bytes) before an error message.
error_prefix_text:
	dc.w	$0000,$0d0a,$1b6c,$3f20

; Text ' in ' printed before the line number of an error.
error_in_text:
	dc.w	$2069,$6e20

; Text printed when an error has no line number: 'OMIKRON.Basic is terminating.' / 'Line number information is not
; available.' / 'To get errorline use compiler option "trace on"' (125 bytes).
trace_on_hint_text:
	dc.b	13,10,'OMIKRON.Basic is terminating.',13,10
	dc.b	'Line number information is not available.',13,10
	dc.b	'To get errorline use compiler option "trace on"',13,10,0

;------------------------------------------------------------------------------
; Binary search in the line-number table (6-byte entries: address, line) for the address d0.\nOut: a0 = the entry (its
; word +6 = the line number).
;------------------------------------------------------------------------------
find_line_number:
	movea.l	program_data_start(a5),a0
	addq.l	#2,a0
	movea.l	program_data(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
	sub.l	program_code(a5),d0
	bgt.s	.l016a2
	moveq	#2,d0
.l016a2:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l016b0
	subq.l	#3,a2
.l016b0:
	cmp.l	(a2),d0
	ble.s	.l016ba
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l016be
.l016ba:
	movea.l	a2,a1
	subq.l	#6,a1
.l016be:
	cmpa.l	a0,a1
	bcc.s	.l016a2
	subq.l	#8,a0
	rts

; Error message table: length-prefixed texts by error number ($01 = no text), including the CPU
; exception and 'FPU: ...' exception messages.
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
	bpl.s	.l01ac0
	move.l	a3,-(sp)
	move.w	(a2)+,d0
	asl.w	#4,d0
	lea	channel_buffers(a5),a3
	movea.l	(a2),a2
	adda.l	0(a3,d0.w),a2
	movea.l	(sp)+,a3
	move.l	a0,d0
	bra.s	.l01ab4
.l01ab2:
	move.b	(a2)+,(a0)+
.l01ab4:
	dbra	d1,.l01ab2
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts
.l01ac0:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l01ac8
	move.w	(a2)+,(a0)+
.l01ac8:
	lsr.w	#1,d1
	bcc.s	.l01ace
	move.l	(a2)+,(a0)+
.l01ace:
	lsr.w	#1,d1
	bcc.s	.l01adc
	bra.s	.l01ad8
.l01ad4:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01ad8:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01adc:
	dbra	d1,.l01ad4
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
	lea	print_using_buffer(a5),a0
	move.l	a0,using_buffer_ptr(a5)

;------------------------------------------------------------------------------
; Sets the USING format d0/d1 (length 0: none, $32c(a5) cleared; too long -> mod_161) and parses it (mod_157_part6).
;------------------------------------------------------------------------------
set_using_format:
	clr.w	using_format_pos(a5)
	tst.w	d1
	sne	using_flag(a5)
	beq.s	.l01b6a
	dc.w	$b27c,$00fa                     ; cmp.w	#$fa,d1
	bcc.w	err_string_too_long
	movem.l	d6-d7/a3-a4,-(sp)
	bsr.w	parse_using_format_stub
	movem.l	(sp)+,d6-d7/a3-a4
.l01b6a:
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
	tst.b	fpu_mode(a5)
	beq.w	rt_val
	bra.w	rt_val_fpu

;------------------------------------------------------------------------------
; Default INPUT edit mask (6 bytes, read as code by the disassembler).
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
	bne.s	.l01be8
	lea	default_input_mask(pc),a4
	moveq	#6,d2
.l01be8:
	movea.l	(a2)+,a0
	move.w	(a2),d4
	cmp.w	d4,d5
	bcc.s	.l01bf2
	move.w	d5,d4
.l01bf2:
	cmp.w	d3,d4
	bcc.s	.l01bf8
	move.w	d4,d3
.l01bf8:
	move.w	d4,d0
	lea	work_buffer(a5),a3
	bra.s	.l01c02
.l01c00:
	move.b	(a0)+,(a3)+
.l01c02:
	dbra	d0,.l01c00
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
.l01c38:
	bsr.w	input_char
	cmpa.l	d4,a4
	bcc.s	.l01c4a
	dc.w	$b03c,$000d                     ; cmp.b	#$d,d0
	beq.s	.l01c8a
	move.b	d0,(a4)+
	bra.s	.l01c38
.l01c4a:
	bsr.w	str_garbage_collect
	movea.l	string_heap_top(a5),a2
	suba.l	a3,a4
	move.l	a4,d5
	move.l	a4,d0
	dc.w	$c0bc,$ffff,$8000               ; and.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	a4,d0
	lsr.w	#1,d0
	bra.s	.l01c6a
.l01c68:
	move.w	(a3)+,(a2)+
.l01c6a:
	dbra	d0,.l01c68
	movea.l	string_heap_top(a5),a3
	lea	0(a3,d5.l),a4
.l01c76:
	cmpa.l	d4,a4
	bcc.w	err_out_of_memory
	dc.w	$b03c,$000d                     ; cmp.b	#$d,d0
	beq.s	.l01c8a
	move.b	d0,(a4)+
	bsr.w	input_char
	bra.s	.l01c76
.l01c8a:
	clr.b	(a4)+
	move.l	a4,d1
	sub.l	a3,d1
	move.l	d1,d0
	dc.w	$c0bc,$ffff,$8000               ; and.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	d1,d2
	btst	#$0,d2
	beq.s	.l01ca8
	addq.w	#1,d2
	addq.l	#1,a4
.l01ca8:
	movea.l	d4,a3
	subq.w	#1,d1
	lsr.w	#1,d2
	bra.s	.l01cb2
.l01cb0:
	move.w	-(a4),-(a3)
.l01cb2:
	dbra	d2,.l01cb0
	move.l	a3,temp_string_ptr(a5)
	move.l	a3,work_buffer(a5)
	move.l	a3,-(sp)
	move.w	d1,-(sp)
	move.w	input_channel(a5),d0
	subq.w	#1,d0
	bmi.s	.l01ce8
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.b	#$49,3(a3)
	bne.s	.l01ce8
	bsr.w	file_read_byte
	dc.w	$b03c,$000a                     ; cmp.b	#$a,d0
	bne.s	.l01ce8
	bsr.w	input_char
.l01ce8:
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
	bne.s	.l01d04
	move.l	temp_string_base(a5),temp_string_ptr(a5)
	bsr.w	read_line_from_channel
.l01d04:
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
	dc.w	$c27c,$00ff                     ; and.w	#$ff,d1
	rts

;------------------------------------------------------------------------------
; Reads one INPUT item: from a channel (input_item_from_channel) or from the keyboard (prints the '?' prompt and edits a
; line\nwith edit_line), then splits off the next comma-separated (or quoted) item at the position $304(a5).
;------------------------------------------------------------------------------
input_item:
	tst.w	input_channel(a5)
	bne.s	input_item_from_channel
	tst.b	line_input_flag(a5)
	bne.s	.l01d40
	tst.w	input_line_pos(a5)
	bne.s	.l01d4c
	tst.w	input_prompt_flag(a5)
	bne.s	.l01d40
	moveq	#63,d0
	bsr.w	output_char
	bsr.w	key_available_stub
	st	input_prompt_flag(a5)
.l01d40:
	bsr.w	edit_line
	bsr.w	print_newline
	clr.b	0(a3,d4.w)
.l01d4c:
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
	beq.s	.l01d8c
	subq.l	#1,a4
	moveq	#44,d1
.l01d6a:
	move.b	(a4)+,d0
	beq.s	.l01d72
	cmp.b	d1,d0
	bne.s	.l01d6a
.l01d72:
	subq.l	#1,a4
	move.l	a3,d0
	move.w	a4,d1
	sub.w	a3,d1
	add.w	d1,d3
.l01d7c:
	addq.w	#1,d3
	move.w	d3,input_line_pos(a5)
	tst.b	(a4)
	bne.s	.l01d8a
	clr.w	input_line_pos(a5)
.l01d8a:
	rts
.l01d8c:
	move.b	(a4)+,d0
	beq.s	.l01d94
	cmp.b	d1,d0
	bne.s	.l01d8c
.l01d94:
	subq.l	#1,a4
	move.l	a3,d0
	addq.l	#1,d0
	move.w	a4,d1
	sub.w	d0,d1
	moveq	#44,d2
.l01da0:
	move.b	(a4)+,d4
	beq.s	.l01da8
	cmp.b	d2,d4
	bne.s	.l01da0
.l01da8:
	subq.l	#1,a4
	move.w	a4,d2
	sub.w	a3,d2
	add.w	d2,d3
	bra.s	.l01d7c

;------------------------------------------------------------------------------
; Waits for a key for edit_line (running pending events); returns via input_char; an abort flag (dat_05266) ends the
; edit with -3.
;------------------------------------------------------------------------------
edit_wait_key:
	subq.b	#1,events_disabled(a5)
	bsr.w	key_available
	sne	d0
	move.w	d0,-(sp)
	addq.b	#1,events_disabled(a5)
	bsr.w	check_pending_events_sr
	move.w	(sp)+,d0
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
	bra.s	.l01e02
.l01dfc:
	moveq	#67,d0
	bsr.w	print_esc_far
.l01e02:
	dbra	d7,.l01dfc

;------------------------------------------------------------------------------
; Line editor main loop: reads a key, applies dead-key accents and the character format checks.
;------------------------------------------------------------------------------
line_editor_loop:
	cmp.w	d3,d5
	bne.s	.l01e14
	tst.l	d7
	bpl.s	.l01e14
	moveq	#-1,d0                          ; length reached and no exit allowed: -1
	bra.w	edit_line_exit
.l01e14:
	bsr.s	edit_wait_key
	move.b	dead_key(a5),d1
	bne.s	.l01e22
	sf	dead_key_used(a5)
	bra.s	.l01e78
.l01e22:
	sf	dead_key(a5)
	lea	accent_acute_table(pc),a1       ; dead keys: acute, grave, circumflex, diaeresis, tilde
	dc.w	$b23c,$00ba                     ; cmp.b	#$ba,d1
	beq.s	.l01e58
	lea	accent_grave_table(pc),a1
	dc.w	$b23c,$0060                     ; cmp.b	#$60,d1
	beq.s	.l01e58
	lea	accent_circumflex_table(pc),a1
	dc.w	$b23c,$005e                     ; cmp.b	#$5e,d1
	beq.s	.l01e58
	lea	accent_umlaut_table(pc),a1
	dc.w	$b23c,$00b9                     ; cmp.b	#$b9,d1
	beq.s	.l01e58
	lea	accent_tilde_table(pc),a1
	dc.w	$b23c,$007e                     ; cmp.b	#$7e,d1
	bne.s	.l01e78
.l01e58:
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0
	bne.s	.l01e64
	moveq	#-1,d0
	move.b	d1,d0
	bra.s	.l01e78
.l01e64:
	move.w	(a1)+,d1
.l01e66:
	move.w	(a1)+,d7
	cmp.b	d0,d7
	dbeq	d1,.l01e66
	bne.s	.l01e78
	move.b	-$2(a1),d0
	bset	#$1e,d0
.l01e78:
	dc.w	$b03c,$000d                     ; cmp.b	#$d,d0, Return ends the input
	beq.w	edit_line_return
	bsr.w	edit_check_exit_key
	dc.w	$b03c,$0001                     ; cmp.b	#$1,d0
	bne.s	.l01e90
	bsr.w	edit_wait_key
	bra.s	.l01ea0
.l01e90:
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0, control key: scancode handling
	bcs.w	line_editor_ctrl_key
	dc.w	$b03c,$007f                     ; cmp.b	#$7f,d0
	beq.w	line_editor_ctrl_key
.l01ea0:
	dc.w	$c07c,$00ff                     ; and.w	#$ff,d0
	cmp.w	d3,d5
	beq.w	line_editor_loop
	movea.l	a4,a0
	moveq	#0,d1
	move.w	(sp),d2
	bra.s	.l01eba
.l01eb2:
	subq.w	#1,d2
	bmi.w	err_syntax
.l01eb8:
	addq.l	#1,a0
.l01eba:
	subq.w	#1,d2
	bmi.w	.l02066
	move.b	(a0)+,d7
	dc.w	$be3c,$0020                     ; cmp.b	#$20,d7
	beq.s	.l01eba
	dc.w	$be3c,$005e                     ; cmp.b	#$5e,d7
	bne.s	.l01ed8
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0
	bcc.s	.l01eba
	moveq	#-1,d1
	bra.s	.l01eba
.l01ed8:
	dc.w	$be3c,$003c                     ; cmp.b	#$3c,d7
	beq.s	.l01eba
	dc.w	$be3c,$003e                     ; cmp.b	#$3e,d7
	beq.s	.l01eba
	dc.w	$be3c,$002b                     ; cmp.b	#$2b,d7
	beq.w	.l02056
	dc.w	$be3c,$002d                     ; cmp.b	#$2d,d7
	beq.w	.l02048
	dc.w	$be3c,$00b6                     ; cmp.b	#$b6,d7
	beq.s	.l01f04
	dc.w	$be3c,$0061                     ; cmp.b	#$61,d7
	bcs.s	.l01f04
	dc.w	$ce7c,$00df                     ; and.w	#$df,d7
.l01f04:
	dc.w	$be3c,$0058                     ; cmp.b	#$58,d7
	beq.s	.l01eb2
	dc.w	$be3c,$0053                     ; cmp.b	#$53,d7
	beq.s	.l01eb2
	dc.w	$be3c,$004d                     ; cmp.b	#$4d,d7
	beq.s	.l01eba
	dc.w	$be3c,$0043                     ; cmp.b	#$43,d7
	bne.s	.l01f2a
	subq.w	#2,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01eb8
	move.b	(a0)+,d0
	bra.s	.l01eba
.l01f2a:
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0
	bcs.w	.l02014
	dc.w	$b03c,$0030                     ; cmp.b	#$30,d0
	bcs.s	.l01f82
	dc.w	$b03c,$003a                     ; cmp.b	#$3a,d0
	bcs.s	.l01fb8
	dc.w	$b03c,$0041                     ; cmp.b	#$41,d0
	bcs.s	.l01f82
	dc.w	$b03c,$005b                     ; cmp.b	#$5b,d0
	bcs.w	.l01fe2
	dc.w	$b03c,$0061                     ; cmp.b	#$61,d0
	bcs.s	.l01f82
	dc.w	$b03c,$007b                     ; cmp.b	#$7b,d0
	bcs.w	.l01fe2
	lea	upper_case_table(pc),a1
	suba.w	#$80,a1
	adda.w	d0,a1
	dc.w	$b03c,$009e                     ; cmp.b	#$9e,d0
	beq.s	.l01fca
	dc.w	$b03c,$00e1                     ; cmp.b	#$e1,d0
	beq.s	.l01fca
	tst.b	d0
	bpl.s	.l01f82
	move.w	d0,-(sp)
	move.b	(a1),d0
	cmp.b	$b0(a1),d0
	movem.w	(sp)+,d0
	bne.s	.l01fca
.l01f82:
	dc.w	$b03c,$00ba                     ; cmp.b	#$ba,d0
	beq.s	.l01fae
	dc.w	$b03c,$0060                     ; cmp.b	#$60,d0
	beq.s	.l01fae
	dc.w	$b03c,$00b9                     ; cmp.b	#$b9,d0
	beq.s	.l01fae
	dc.w	$b03c,$007e                     ; cmp.b	#$7e,d0
	beq.s	.l01fae
	btst	#$1e,d0
	bne.s	.l01fa8
	cmpi.w	#$3,country_mode(a5)
	bne.s	.l01fbe
.l01fa8:
	dc.w	$b03c,$005e                     ; cmp.b	#$5e,d0
	bne.s	.l01fbe
.l01fae:
	tst.l	d0
	bmi.s	.l01fdc
	move.b	d0,dead_key(a5)
	bra.s	.l01fdc
.l01fb8:
	dc.w	$be3c,$0030                     ; cmp.b	#$30,d7
	bra.s	.l01fc2
.l01fbe:
	dc.w	$be3c,$0025                     ; cmp.b	#$25,d7
.l01fc2:
	bne.s	.l02014
.l01fc4:
	moveq	#-1,d1
	bra.w	.l01eba
.l01fca:
	dc.w	$be3c,$0055                     ; cmp.b	#$55,d7
	bne.s	.l01fd2
	move.b	(a1),d0
.l01fd2:
	dc.w	$be3c,$004c                     ; cmp.b	#$4c,d7
	bne.s	.l01fdc
	move.b	$b0(a1),d0
.l01fdc:
	dc.w	$be3c,$0025                     ; cmp.b	#$25,d7
	bra.s	.l01ffa
.l01fe2:
	dc.w	$be3c,$0055                     ; cmp.b	#$55,d7
	bne.s	.l01fec
	dc.w	$c03c,$00df                     ; and.b	#$df,d0
.l01fec:
	dc.w	$be3c,$004c                     ; cmp.b	#$4c,d7
	bne.s	.l01ff6
	dc.w	$803c,$0020                     ; or.b	#$20,d0
.l01ff6:
	dc.w	$be3c,$0041                     ; cmp.b	#$41,d7
.l01ffa:
	beq.s	.l01fc4
	dc.w	$be3c,$00b6                     ; cmp.b	#$b6,d7
	beq.s	.l01fc4
	dc.w	$be3c,$0085                     ; cmp.b	#$85,d7
	beq.s	.l01fc4
	tst.w	country_mode(a5)
	beq.s	.l02014
	dc.w	$be3c,$0041                     ; cmp.b	#$41,d7
	beq.s	.l01fc4
.l02014:
	dc.w	$be3c,$0025                     ; cmp.b	#$25,d7
	beq.s	.l02062
	dc.w	$be3c,$0030                     ; cmp.b	#$30,d7
	beq.s	.l02062
	dc.w	$be3c,$0041                     ; cmp.b	#$41,d7
	beq.s	.l02062
	dc.w	$be3c,$0085                     ; cmp.b	#$85,d7
	beq.s	.l02062
	dc.w	$be3c,$00b6                     ; cmp.b	#$b6,d7
	beq.s	.l02062
	dc.w	$be3c,$004c                     ; cmp.b	#$4c,d7
	beq.s	.l02062
	dc.w	$be3c,$0055                     ; cmp.b	#$55,d7
	beq.s	.l02062
	dc.w	$be3c,$004d                     ; cmp.b	#$4d,d7
	beq.s	.l02062
	bra.w	err_syntax
.l02048:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l02062
	moveq	#0,d1
	bra.s	.l02062
.l02056:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l02062
	moveq	#-1,d1
.l02062:
	bra.w	.l01eba
.l02066:
	tst.w	d1
	beq.w	line_editor_loop
	tst.b	dead_key_used(a5)
	bne.s	.l020a0
	tst.b	insert_mode(a5)
	beq.s	.l020a6
	cmp.w	d3,d4
	beq.s	.l020a6
	move.w	d0,-(sp)
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l02090
	addq.w	#1,d4
.l02090:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l02090
	bsr.w	edit_redraw
	move.w	(sp)+,d0
.l020a0:
	move.b	dead_key(a5),dead_key_used(a5)
.l020a6:
	move.b	d0,0(a3,d3.w)

;------------------------------------------------------------------------------
; Line editor: prints the character; after a dead key steps back (ESC D); advances the cursor/length.
;------------------------------------------------------------------------------
line_editor_echo:
	bsr.w	print_char_2
	tst.b	dead_key(a5)
	beq.s	.l020c2
	moveq	#68,d0                          ; ESC D: cursor left (after a dead key)
	bsr.w	print_esc
	st	dead_key_used(a5)
	bra.w	line_editor_loop
.l020c2:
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
	dc.w	$b03c,$000e                     ; cmp.b	#$e,d0
	bne.s	line_editor_delete
	tst.w	d3
	beq.s	line_editor_next
	cmp.w	d3,d4
	beq.s	line_editor_back_delete
	tst.b	insert_mode(a5)
	bne.s	line_editor_back_delete
	subq.w	#1,d3
	moveq	#68,d0                          ; ESC D
	bsr.w	print_esc
	moveq	#32,d0
	bsr.w	print_char_2
	moveq	#68,d0
	bsr.w	print_esc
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
	dc.w	$b03c,$0053                     ; cmp.b	#$53,d0, Delete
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
	bsr.w	print_esc

;------------------------------------------------------------------------------
; Line editor: removes the character at the cursor and redraws the rest of the line.
;------------------------------------------------------------------------------
line_editor_remove_char:
	move.w	d4,d7
	sub.w	d3,d7
	beq.s	line_editor_next
	subq.w	#1,d4
	lea	0(a3,d3.w),a2
.l02126:
	move.b	1(a2),(a2)+
	dbra	d7,.l02126
	bsr.s	edit_redraw
	bra.s	line_editor_next

;------------------------------------------------------------------------------
; Line editor: Insert ($52; SHIFT toggles insert mode) inserts a space, right ($4d) and left ($4b) move
; the cursor (left at position 0 exits with -2 when the format allows).
;------------------------------------------------------------------------------
line_editor_cursor_keys:
	dc.w	$b03c,$0052                     ; cmp.b	#$52,d0, Insert (Shift+Insert toggles insert mode)
	bne.s	.l0216a
	btst	#$a,d0
	beq.s	.l02146
	not.b	insert_mode(a5)                        ; SHIFT Insert: toggle insert mode
	bra.w	line_editor_loop
.l02146:
	cmp.w	d3,d4
	beq.s	line_editor_next
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l0215c
	addq.w	#1,d4
.l0215c:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l0215c
	bsr.s	edit_redraw
	bra.s	line_editor_next
.l0216a:
	dc.w	$b03c,$004d                     ; cmp.b	#$4d,d0, cursor right
	bne.s	.l02180
	cmp.w	d3,d4
	beq.s	line_editor_next
	addq.w	#1,d3
	moveq	#67,d0                          ; ESC C: cursor right
	bsr.w	print_esc
	bra.w	line_editor_loop
.l02180:
	dc.w	$b03c,$004b                     ; cmp.b	#$4b,d0, cursor left
	bne.s	.l021a2
	tst.w	d3
	bne.s	.l02196
	btst	#$1e,d7
	beq.w	line_editor_loop
	moveq	#-2,d0
	bra.s	edit_line_exit
.l02196:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc
	bra.w	line_editor_loop
.l021a2:
	bra.w	line_editor_loop

;------------------------------------------------------------------------------
; Line editor: redraws the edited line from the cursor d3 to the end; hides the VT52 cursor meanwhile (ESC f) when it
; is on ($9c8(a5)) and switches it back on (ESC e) afterwards. In: a3 = buffer, d3 = cursor, d4 = length,
; d5 = maximum length, d6 = fill char.
;------------------------------------------------------------------------------
edit_redraw:
	moveq	#0,d0
	move.b	cursor_on(a5),d0
	move.w	d0,-(sp)
	beq.s	line_editor_redraw              ; cursor off: no need to hide it
	moveq	#102,d0                         ; ESC f: hide cursor
	bsr.w	print_esc

;------------------------------------------------------------------------------
; Line editor: redraws the line from the cursor to the end (raw characters via ESC-less output), pads
; with the fill char d6 or a space and moves the cursor back (ESC D).
;------------------------------------------------------------------------------
line_editor_redraw:
	lea	0(a3,d3.w),a2
	move.w	d4,d7
	sub.w	d3,d7
	bra.s	.l021cc
.l021c0:
	moveq	#1,d0
	bsr.w	print_char_2
	move.b	(a2)+,d0
	bsr.w	print_char_2
.l021cc:
	dbra	d7,.l021c0
	move.b	d6,d0
	bne.s	.l021f4
	moveq	#32,d0
	bsr.w	print_char_2
	move.w	d4,d7
	sub.w	d3,d7
.l021de:
	moveq	#68,d0
	bsr.w	print_esc
.l021e4:
	dbra	d7,.l021de
	move.w	(sp)+,d0
	beq.s	.l021f2
	moveq	#101,d0                         ; ESC e: show cursor again
	bsr.w	print_esc
.l021f2:
	rts
.l021f4:
	move.w	d5,d7
	sub.w	d4,d7
	bra.s	.l021fe
.l021fa:
	bsr.w	print_char_2
.l021fe:
	dbra	d7,.l021fa
	move.w	d5,d7
	sub.w	d3,d7
	bra.s	.l021e4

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
	beq.s	.l02218
	moveq	#32,d6
	move.l	d0,-(sp)
	bsr.s	edit_redraw
	move.l	(sp)+,d0
.l02218:
	rts

;------------------------------------------------------------------------------
; Looks in the mask for an exit-key definition ('X' + ASCII, 'S' + scan code) matching the key d0; if found,\nends
; edit_line with that key. Also notes the '<' / '>' flags.
;------------------------------------------------------------------------------
edit_check_exit_key:
	movea.l	a4,a0
	move.w	4(sp),d2
	bra.s	.l0222e
.l02222:
	subq.w	#1,d2
	addq.l	#1,a0
.l02226:
	subq.w	#1,d2
	bmi.w	err_syntax
	addq.l	#1,a0
.l0222e:
	subq.w	#1,d2
	bpl.s	.l02234
	rts
.l02234:
	move.b	(a0)+,d7
	dc.w	$be3c,$0020                     ; cmp.b	#$20,d7
	beq.s	.l0222e
	dc.w	$be3c,$005e                     ; cmp.b	#$5e,d7
	beq.s	.l0222e
	dc.w	$be3c,$0061                     ; cmp.b	#$61,d7
	bcs.s	.l0224c
	dc.w	$9e3c,$0020                     ; sub.b	#$20,d7
.l0224c:
	dc.w	$be3c,$0043                     ; cmp.b	#$43,d7
	beq.s	.l02222
	dc.w	$be3c,$002b                     ; cmp.b	#$2b,d7
	beq.s	.l02226
	dc.w	$be3c,$002d                     ; cmp.b	#$2d,d7
	beq.s	.l02226
	dc.w	$be3c,$003e                     ; cmp.b	#$3e,d7
	bne.s	.l02268
	bset	#$1f,d7
.l02268:
	dc.w	$be3c,$003c                     ; cmp.b	#$3c,d7
	bne.s	.l02272
	bset	#$1e,d7
.l02272:
	move.l	d0,d1
	dc.w	$be3c,$0058                     ; cmp.b	#$58,d7
	beq.s	.l02282
	swap	d1
	dc.w	$be3c,$0053                     ; cmp.b	#$53,d7
	bne.s	.l0222e
.l02282:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d1
	bne.s	.l0222e
	addq.l	#4,sp
	bra.w	edit_line_exit

;------------------------------------------------------------------------------
; Reads the next byte from the buffered file channel a3 (+8 buffer, +$c buffer size, +$e position); refills the\nbuffer
; with Fread (a short read is ended by ^Z). Out: d0 = the byte, d1 = position. Errors -> mod_182.
;------------------------------------------------------------------------------
file_read_byte:
	moveq	#0,d1
	move.w	$e(a3),d1
	movea.l	8(a3),a4
	cmp.w	$c(a3),d1
	bne.s	.l022ca
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$3f,-(sp)                      ; Fread
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
	cmp.w	$c(a3),d0
	beq.s	.l022c4
	move.b	#$1a,0(a4,d0.w)                 ; end of file marker CHR$(26)
.l022c4:
	clr.w	$e(a3)
	clr.w	d1
.l022ca:
	moveq	#0,d0
	move.b	0(a4,d1.w),d0
	rts

;------------------------------------------------------------------------------
; INPUT of a single: reads a number (double) and converts it to single.
; jsr $14a4(a5): INPUT of a single: reads a number (rt_input_double) and converts it to single d0/d1
;------------------------------------------------------------------------------
rt_input_single:
	bsr.w	rt_input_double
	tst.b	fpu_mode(a5)
	beq.w	rt_double_to_single
	rts

;------------------------------------------------------------------------------
; CLOSE channel d0 (0: all channels 1-16).
; jsr $14a8(a5): CLOSE channel d0 (0: all channels 1-16)
;------------------------------------------------------------------------------
rt_close:
	subq.w	#1,d0
	bcc.s	close_channel
	moveq	#15,d0
.l022e6:
	move.w	d0,-(sp)
	bsr.s	close_channel
	move.w	(sp)+,d0
	subq.w	#1,d0
	bne.s	.l022e6

;------------------------------------------------------------------------------
; Closes channel d0+1: flushes an output buffer (^Z appended) with Fwrite, Fclose, then frees the channel's
; buffer\n(moves the memory above it down) and empties FIELD strings that pointed into it.
;------------------------------------------------------------------------------
close_channel:
	move.l	a3,-(sp)
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	move.w	d0,d2
	move.w	d0,d3
	addq.w	#1,d3
	cmp.w	cmd_channel(a5),d3
	bne.s	.l02306
	clr.w	cmd_channel(a5)
.l02306:
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	move.w	(a3),d4
	beq.s	.l02374
	move.b	3(a3),d0
	dc.w	$b03c,$004b                     ; cmp.b	#$4b,d0
	bne.s	.l02320
	subq.b	#1,$381(a5)
.l02320:
	dc.w	$b03c,$004f                     ; cmp.b	#$4f,d0, output file: flush the buffer
	bne.s	.l0234e
	movea.l	8(a3),a0
	moveq	#0,d0
	move.w	$e(a3),d0
	move.b	#$1a,0(a0,d0.w)
	addq.w	#1,d0
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)                      ; Fwrite
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
.l0234e:
	subq.w	#3,d4
	bcs.s	.l02364
	move.w	(a3),-(sp)
	move.w	#$3e,-(sp)                      ; Fclose
	clr.l	(a3)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
.l02364:
	clr.l	(a3)
	moveq	#0,d4
	move.w	$c(a3),d4
	addq.w	#1,d4
	dc.w	$c87c,$fffe                     ; and.w	#$fffe,d4
	bne.s	.l02378
.l02374:
	movea.l	(sp)+,a3
	rts
.l02378:
	movea.l	8(a3),a4
	lea	channel_buffers(a5),a1
	moveq	#15,d0
.l02382:
	cmpa.l	(a1),a4
	bcc.s	.l02388
	sub.l	d4,(a1)
.l02388:
	adda.w	#$10,a1
	dbra	d0,.l02382
	adda.l	d4,a4
	neg.l	d4
	bsr.w	heap_shift
	movea.l	string_heap_ptr_2(a5),a0
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l023be
.l023a4:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bpl.s	.l023bc
	bclr	#$1f,d3
	movea.l	d3,a1
	cmpa.l	(a1),a0
	bne.s	.l023bc
	cmp.w	(a0),d2
	bne.s	.l023bc
	move.l	a5,(a1)+
	clr.w	(a1)
.l023bc:
	adda.l	d0,a0
.l023be:
	cmpa.l	d1,a0
	bcs.s	.l023a4
	bra.s	.l02374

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
	bra.s	.l0243e
.l023f2:
	move.w	(a1)+,d2
	movea.l	(a1)+,a2
	move.l	a0,-(sp)
	tst.b	d2
	bmi.s	.l02420
	move.l	#$6000a,d0
	subq.b	#2,d2
	bcs.s	.l0240e
	move.l	#$20004,d0
	subq.b	#2,d2
.l0240e:
	addq.b	#1,d2
	bmi.s	.l02414
	swap	d0
.l02414:
	adda.w	d0,a2
	bra.s	.l0241a
.l02418:
	move.b	-(a2),-(a0)
.l0241a:
	dbra	d0,.l02418
	bra.s	.l0243c
.l02420:
	move.w	4(a2),d1
	movea.l	(a2),a2
	move.w	d1,d0
	addq.b	#1,d0
	dc.w	$c07c,$fffe                     ; and.w	#$fffe,d0
	adda.w	d0,a2
	lsr.w	#1,d0
	bra.s	.l02436
.l02434:
	move.w	-(a2),-(a0)
.l02436:
	dbra	d0,.l02434
	move.w	d1,-(a0)
.l0243c:
	move.l	(sp)+,-(a0)
.l0243e:
	dbra	d5,.l023f2
	move.l	string_area_end(a5),d0
	sub.l	a0,d0
	move.l	d0,temp_string_reserve(a5)
	st	keep_common(a5)
	bsr.w	rt_clear
	bsr.w	free_stack_and_strings

;------------------------------------------------------------------------------
; CHAIN part: closes the workstation, frees the variable block, reads the program header and code
; (Fread/Fseek on $2e0(a5)), closes the file, re-Mallocs and relocates the program.
;------------------------------------------------------------------------------
chain_load_program:
	bsr.w	free_program_block
	pea	work_buffer(a5)
	pea	$1c.w
	move.w	load_file_handle(a5),-(sp)
	move.w	#$3f,-(sp)                      ; Fread the $1c-byte header
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
	cmp.l	(sp)+,d0
	bne.w	error_62_input_past_end         ; header not read: ERROR 62
	movea.l	basepage(a5),a0
	move.l	$460(a5),$14(a0)
	move.l	$464(a5),$1c(a0)
	move.w	#$1,(sp)
	move.w	load_file_handle(a5),-(sp)
	move.l	chain_hdr(a5),-(sp)
	move.w	#$42,-(sp)                      ; Fseek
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
	move.w	#$3f,-(sp)                      ; Fread text + data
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

;------------------------------------------------------------------------------
; CHAIN part: reopens the workstation, allocates memory, CLEAR, then jumps to the start or to the line
; $9c(a5) (rt_goto).
;------------------------------------------------------------------------------
chain_start_program:
	bsr.w	set_var_base
	bsr.w	alloc_stack_and_strings
	bsr.w	rt_clear
	sf	keep_common(a5)
	moveq	#0,d0
	move.w	input_prompt_flag(a5),d0
	bne.s	.l02552
	movea.l	program_code(a5),a0
	jmp	(a0)
.l02552:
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
.l02564:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l02572
	subq.l	#3,a2
.l02572:
	cmp.w	(a2),d0
	bcs.s	.l0257c
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l02580
.l0257c:
	movea.l	a2,a1
	subq.l	#6,a1
.l02580:
	cmpa.l	a0,a1
	bcc.s	.l02564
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
	bcs.s	.l025a2
	moveq	#0,d1
.l025a2:
	addq.w	#8,d1
	bra.s	.l025a8
.l025a6:
	move.b	(a0)+,(a1)+
.l025a8:
	dbra	d1,.l025a6
	movem.l	(a5),d0-d1
	movea.l	program_data(a5),a2
	movea.l	(a2)+,a0
	adda.l	(a2)+,a0
	adda.l	program_code(a5),a0
	movea.l	a0,a1
	adda.l	(a2)+,a1
	bra.s	.l025cc
.l025c2:
	cmp.l	(a0)+,d0
	bne.s	.l025ca
	cmp.l	(a0),d1
	beq.s	label_found
.l025ca:
	addq.l	#8,a0
.l025cc:
	cmpa.l	a1,a0
	bcs.s	.l025c2

;------------------------------------------------------------------------------
; Raises ERROR 8 (line or label not found).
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
	bcc.s	.l02604
	cmp.w	d3,d1
	scc	d4
	bcs.s	.l025f0
	move.w	d3,d1
.l025f0:
	movea.l	d0,a0
	asl.w	#5,d2
	lea	function_key_strings(a5),a1
	adda.w	d2,a1
	bra.s	.l025fe
.l025fc:
	move.b	(a0)+,(a1)+
.l025fe:
	dbra	d1,.l025fc
	and.b	d4,(a1)
.l02604:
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
	bcc.s	.l0261e
	move.w	d3,d4
.l0261e:
	cmp.w	d4,d4
	bra.s	.l02624
.l02622:
	cmpm.b	(a1)+,(a0)+
.l02624:
	dbne	d4,.l02622
	bne.s	.l02632
	cmp.w	d3,d1
	movem.l	(sp)+,d4/a0-a1
	rts
.l02632:
	bcc.s	.l0263c
	moveq	#-1,d4
	movem.l	(sp)+,d4/a0-a1
	rts
.l0263c:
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
	dc.w	$d03c,$0020                     ; add.b	#$20,d0
	dc.w	$d23c,$0020                     ; add.b	#$20,d1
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
	bra.s	.l026d4
.l026b8:
	move.b	(a0),d0
	bmi.s	.l026ce
	dc.w	$b03c,$0061                     ; cmp.b	#$61,d0
	bcs.s	.l026d2
	dc.w	$b03c,$007b                     ; cmp.b	#$7b,d0
	bcc.s	.l026d2
	dc.w	$903c,$0020                     ; sub.b	#$20,d0
	bra.s	.l026d2
.l026ce:
	move.b	rts_0224a(pc,d0.w),d0
.l026d2:
	move.b	d0,(a0)+
.l026d4:
	dbra	d1,.l026b8
	movem.l	(sp)+,d0-d1/a0
	rts

; Upper-case table for the characters $80-$ff (indexed from loc_0224a + code).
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
	bra.s	.l02784
.l02768:
	move.b	(a0),d0
	bmi.s	.l0277e
	dc.w	$b03c,$0041                     ; cmp.b	#$41,d0
	bcs.s	.l02782
	dc.w	$b03c,$005b                     ; cmp.b	#$5b,d0
	bcc.s	.l02782
	dc.w	$d03c,$0020                     ; add.b	#$20,d0
	bra.s	.l02782
.l0277e:
	move.b	lower_table_base(pc,d0.w),d0
.l02782:
	move.b	d0,(a0)+
.l02784:
	dbra	d1,.l02768
	movem.l	(sp)+,d0-d1/a0
	rts

; Lower-case table for the characters $80-$ff.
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
	bra.s	.l0281e
.l0281c:
	move.b	-(a1),(a0)+
.l0281e:
	dbra	d1,.l0281c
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
	dc.w	$d27c,$000f                     ; add.w	#$f,d1
	lsr.w	#4,d1
	mulu.w	d2,d1
.l02864:
	movem.l	d1/a0-a1,-(sp)
	lsr.w	#1,d0
	subx.l	d2,d2
	bra.s	.l02878
.l0286e:
	swap	d1
.l02870:
	move.w	(a0)+,d3
	and.w	d2,d3
	move.w	d3,(a1)
	adda.w	d6,a1
.l02878:
	dbra	d1,.l02870
	swap	d1
	dbra	d1,.l0286e
	movem.l	(sp)+,d1/a0-a1
	addq.l	#2,a1
	subq.w	#2,d7
	bne.s	.l02864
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
	move.w	#$f,$41c(a5)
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
	move.w	#$f,$41c(a5)
	bsr.w	vdi_call
	moveq	#0,d0
	move.w	$42a(a5),d0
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
	bmi.s	.l02944
	bsr.s	malloc_tracked
	moveq	#0,d1
	move.l	(sp)+,d2
	addq.l	#1,d2
	lsr.l	#2,d2
	bcc.s	.l0291e
	move.w	d1,(a0)+
.l0291e:
	lsr.l	#1,d2
	bcc.s	.l02924
	move.l	d1,(a0)+
.l02924:
	lsr.l	#1,d2
	bcc.s	.l02934
	bra.s	.l02930
.l0292a:
	swap	d2
.l0292c:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02930:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02934:
	dbra	d2,.l0292c
	swap	d2
	dbra	d2,.l0292a
	movem.l	(sp)+,d1-d2/a0-a2
	rts
.l02944:
	move.w	#$48,-(sp)                      ; MEMORY(-1): Malloc(-1)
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
	bra.s	.l02966
.l02964:
	move.b	(a1)+,(a0)+
.l02966:
	dbra	d1,.l02964
	clr.b	(a0)
	movem.l	(sp)+,d2/a0-a2
	rts

;------------------------------------------------------------------------------
; Mallocs d0+4 bytes (rounded even), links the block into the list $398(a5) (freed by CLEAR).
; Out: d0/a0 = address behind the link. No memory -> err_out_of_memory.
;------------------------------------------------------------------------------
malloc_tracked:
	addq.l	#4,d0
	addq.l	#1,d0
	dc.w	$c07c,$fffe                     ; and.w	#$fffe,d0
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
; VDI vq_mouse (opcode 124): reads the mouse buttons (intout, $428(a5)) and position (ptsout, $68c/$68e(a5)).
; Preserves d1-d7/a0-a4.
;------------------------------------------------------------------------------
vdi_vq_mouse:
	movem.l	d1-d7/a0-a4,-(sp)
	move.l	#$7c0000,vdi_contrl(a5)               ; contrl: opcode 124 vq_mouse
	move.w	#$1,$416(a5)
	move.w	#$1,$41a(a5)
	bsr.w	vdi_call
	movem.l	(sp)+,d1-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; jsr $1508(a5): MOUSEX: d0 = mouse x (Line-A)
;------------------------------------------------------------------------------
rt_mousex:
	bsr.s	vdi_vq_mouse
	moveq	#0,d0
	move.w	aes_addrout(a5),d0
	rts

;------------------------------------------------------------------------------
; jsr $150c(a5): MOUSEY: d0 = mouse y (Line-A)
;------------------------------------------------------------------------------
rt_mousey:
	bsr.s	vdi_vq_mouse
	moveq	#0,d0
	move.w	$68e(a5),d0
	rts

;------------------------------------------------------------------------------
; jsr $1510(a5): MOUSEBUT: d0 = mouse button state (Line-A)
;------------------------------------------------------------------------------
rt_mousebut:
	bsr.s	vdi_vq_mouse
	moveq	#0,d0
	move.w	vdi_intout(a5),d0
	rts

;------------------------------------------------------------------------------
; Jumps to check_pending_events (mod_14a).
;------------------------------------------------------------------------------
check_events_stub:
	bra.w	check_pending_events

;------------------------------------------------------------------------------
; Jumps to mod_1e9.
;------------------------------------------------------------------------------
stub_mod_1e9:
	bra.w	ring_bell

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output (jumps to mod_140_part29).
;------------------------------------------------------------------------------
output_char:
	bra.w	print_char_2

;------------------------------------------------------------------------------
; Jumps to key_available.
;------------------------------------------------------------------------------
key_available_stub:
	bra.w	print_space

;------------------------------------------------------------------------------
; Jumps to poll_keyboard.
;------------------------------------------------------------------------------
poll_keyboard_stub:
	bra.w	key_available

;------------------------------------------------------------------------------
; TIME$: d0/d1 = 'hh:mm:ss' (Tgettime).
; jsr $1514(a5): TIME$: d0/d1 = 'hh:mm:ss' (Tgettime)
;------------------------------------------------------------------------------
rt_time:
	movem.l	d2-d4/a0-a2,-(sp)
	move.w	#$2c,-(sp)                      ; Tgettime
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
;------------------------------------------------------------------------------
two_digits:
	and.l	d4,d3
	divu.w	#$a,d3
	dc.w	$86bc,$0030,$0030               ; or.l	#$300030,d3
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
	move.w	#$2a,-(sp)                      ; Tgetdate
	bsr.w	rt_gemdos
	move.w	d0,d2
	addq.l	#2,sp
	moveq	#8,d1
	bsr.w	str_alloc
	move.w	d2,d3
	moveq	#47,d5
	move.w	country_mode(a5),d4
	bne.s	.l02a8c
	lsr.w	#5,d3
	moveq	#15,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	moveq	#31,d4
	move.w	d2,d3
.l02a6c:
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#8,d3
	lsr.w	#1,d3
	dc.w	$d67c,$0050                     ; add.w	#$50,d3
	moveq	#100,d4
	cmp.w	d4,d3
	bcs.s	.l02a82
	sub.w	d4,d3
.l02a82:
	moveq	#127,d4
	bsr.s	two_digits
	movem.l	(sp)+,d2-d5/a0-a2
	rts
.l02a8c:
	subq.w	#2,d4
	bne.s	.l02a92
	moveq	#46,d5
.l02a92:
	moveq	#31,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#5,d3
	moveq	#15,d4
	bra.s	.l02a6c

;------------------------------------------------------------------------------
; EOF(channel d0): d0 = -1 at the end of the file (next byte ^Z), else 0. Random files: position test.
; jsr $151c(a5): EOF(channel d0): d0 = -1 at the end of file, else 0; not open -> ERROR 56
;------------------------------------------------------------------------------
rt_eof:
	movem.l	d1-d2/a0-a4,-(sp)
	subq.w	#1,d0
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bcs.w	err_file_not_open
.l02aba:
	beq.w	err_bad_file_mode
	cmpi.b	#$52,3(a3)
	beq.s	.l02ae2
	cmpi.b	#$4f,3(a3)
	beq.s	.l02aba
	bsr.w	file_read_byte
	dc.w	$b03c,$001a                     ; cmp.b	#$1a,d0
	seq	d0
.l02ad8:
	ext.w	d0
	ext.l	d0
	movem.l	(sp)+,d1-d2/a0-a4
	rts
.l02ae2:
	tst.w	$e(a3)
	sne	d0
	bra.s	.l02ad8

;------------------------------------------------------------------------------
; LOF(channel d0): length of the file (Fseek to the end and back); for random files in records.
; jsr $1520(a5): LOF(channel d0): length of the file (records for random files)
;------------------------------------------------------------------------------
rt_lof:
	movem.l	d1-d3/a0-a4,-(sp)
	subq.w	#1,d0
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
.l02b04:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02b04
	cmpi.b	#$4f,3(a3)
	beq.s	.l02b04
	move.w	#$1,-(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)                      ; Fseek(0,h,1): current position
	bsr.w	rt_gemdos
	bmi.s	seek_error_check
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
	bmi.s	seek_error_check
	addq.l	#8,sp
	move.w	#$42,(sp)
	bsr.w	rt_gemdos                       ; Fseek(pos,h,0): back

;------------------------------------------------------------------------------
; GEMDOS error -> mod_182; else drops the Fseek arguments.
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
	bne.s	.l02b7e
	tst.w	$c(a3)
	beq.s	.l02b7e
	move.l	d3,d1
	clr.w	d1
	swap	d1
	divu.w	$c(a3),d1
	move.w	d1,d0
	move.w	d3,d1
	swap	d0
	divu.w	$c(a3),d1
	move.w	d1,d0
.l02b7e:
	movem.l	(sp)+,d1-d3/a0-a4
	rts

;------------------------------------------------------------------------------
; LOC(channel d0): the current file position (Fseek(0,h,1)); for random files in records.
; jsr $1524(a5): LOC(channel d0): current file position (record number for random files)
;------------------------------------------------------------------------------
rt_loc:
	movem.l	d1-d3/a0-a4,-(sp)
	subq.w	#1,d0
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.w	#$1,(a3)
	bmi.w	err_file_not_open
.l02b9e:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02b9e
	cmpi.b	#$4f,3(a3)
	beq.s	.l02b9e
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
	bcs.s	.l02c3c
	bmi.s	.l02c40
	move.l	a0,-(sp)
	movea.l	d0,a0
	move.b	(a0)+,d0
	cmpi.b	#$3a,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02c3c
	dc.w	$903c,$0040                     ; sub.b	#$40,d0
	dc.w	$c07c,$001f                     ; and.w	#$1f,d0
	move.w	d0,-(sp)
	pea	work_buffer(a5)
	move.w	#$36,-(sp)                      ; Dfree
	bsr.w	rt_gemdos
	addq.l	#8,sp
	move.w	$464(a5),d0
	mulu.w	$468(a5),d0
	mulu.w	chain_hdr(a5),d0
	rts
.l02c3c:
	bsr.w	str_garbage_collect
.l02c40:
	move.l	temp_string_ptr(a5),d0
	sub.l	string_heap_top(a5),d0
	rts

;------------------------------------------------------------------------------
; jsr $1538(a5): LPOS: d0 = the printer column
;------------------------------------------------------------------------------
rt_lpos:
	moveq	#0,d0
	move.w	printer_column(a5),d0
	rts

;------------------------------------------------------------------------------
; USR: calls the machine code routine at $f0(a5) (DEF USR) with a0 = $40(a5); none set -> ERROR 15.
; jsr $153c(a5): USR: calls the DEF USR machine code routine with a0 = parameter; none set -> ERROR 15
;------------------------------------------------------------------------------
rt_usr:
	movem.l	d1-d7/a0-a6,-(sp)
	tst.l	usr_address(a5)
	beq.s	.l02c6c
	movea.l	usr_address(a5),a1
	lea	program_data_start(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d1-d7/a0-a6
	rts
.l02c6c:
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
	bra.s	.l02c94
.l02c86:
	movem.l	d3/a3,-(sp)
	bsr.w	input_char
	movem.l	(sp)+,d3/a3
	move.b	d0,(a3)+
.l02c94:
	dbra	d3,.l02c86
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
	sne	d0
	move.w	d0,-(sp)
	addq.b	#1,events_disabled(a5)
	bmi.s	.l02cb8
	bsr.w	check_pending_events
.l02cb8:
	move.w	(sp)+,d0
	beq.s	.l02cd0
	bsr.w	input_char
	move.l	d0,d2
	moveq	#4,d1
	bsr.w	str_alloc
	move.l	d2,(a0)
	movem.l	(sp)+,d2/a0-a2
	rts
.l02cd0:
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
	bra.s	.l02d16
.l02d14:
	move.b	d2,(a0)+
.l02d16:
	dbra	d1,.l02d14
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
	bcs.s	.l02d70
	sub.w	d4,d3
	bcs.s	.l02d70
	add.w	d3,d5
	swap	d5
	subq.w	#1,d1
	bcs.s	.l02d66
	subq.w	#1,d1
	movea.l	d0,a0
	move.b	(a0)+,d4
	move.l	a0,d0
.l02d44:
	movea.l	d2,a1
.l02d46:
	cmp.b	(a1)+,d4
	dbeq	d3,.l02d46
	bne.s	.l02d70
	move.w	d1,d5
	bmi.s	.l02d66
	move.l	a0,d0
	move.l	a1,d2
.l02d56:
	cmpm.b	(a0)+,(a1)+
	dbne	d5,.l02d56
	beq.s	.l02d66
	movea.l	d0,a0
	dbra	d3,.l02d44
	bra.s	.l02d70
.l02d66:
	swap	d5
	sub.w	d3,d5
	moveq	#0,d0
	move.w	d5,d0
	bra.s	.l02d72
.l02d70:
	moveq	#0,d0
.l02d72:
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
	move.w	#$1,$414(a5)
	clr.w	$418(a5)
	bsr.w	vdi_call_ndc
	moveq	#0,d0
	move.w	$42a(a5),d0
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
	bne.s	.l02db8
	move.w	print_channel(a5),d2
.l02db8:
	bmi.s	.l02df8
	beq.s	.l02dd8
	lea	$317(a5),a0
	moveq	#0,d3
	move.b	0(a0,d2.w),d3
	sub.w	d3,d1
.l02dc8:
	bcc.s	.l02dd2
	rts
.l02dcc:
	moveq	#32,d0
	bsr.w	print_char_2
.l02dd2:
	dbra	d1,.l02dcc
	rts
.l02dd8:
	move.l	#$50000,vdi_contrl(a5)
	move.w	#$f,$41c(a5)
	move.l	d1,-(sp)
	bsr.w	vdi_call
	move.l	(sp)+,d1
	move.w	$42a(a5),d3
	subq.w	#1,d3
	sub.w	d3,d1
	bra.s	.l02dc8
.l02df8:
	sub.w	printer_column(a5),d1
	bra.s	.l02dc8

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
	bcc.s	.l02ec6
	move.l	d2,d0
.l02ec6:
	ext.l	d4
	add.l	d4,d0
	exg	a0,a1
	lsr.l	#1,d0
	bcc.s	.l02ed2
	move.b	(a0)+,(a1)+
.l02ed2:
	lsr.l	#1,d0
	bcc.s	.l02ed8
	move.w	(a0)+,(a1)+
.l02ed8:
	lsr.l	#1,d0
	bcc.s	.l02ede
	move.l	(a0)+,(a1)+
.l02ede:
	lsr.l	#1,d0
	bcc.s	.l02eec
	bra.s	.l02ee8
.l02ee4:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l02ee8:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l02eec:
	dbra	d0,.l02ee4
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
	dc.w	$b27c,$000a                     ; cmp.w	#$a,d1
	bcs.s	error_cv_too_short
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
; String too short for CVD/CVS/CVIL/CVI: goes to mod_187.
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
	beq.s	.l03042
	dc.w	$b27c,$0004                     ; cmp.w	#$4,d1
	bcs.s	.l03038
	moveq	#4,d1
.l03038:
	subq.w	#1,d1
.l0303a:
	lsl.l	#8,d0
	move.b	(a0)+,d0
	dbra	d1,.l0303a
.l03042:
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
	bne.s	.l03084
	bclr	#$0,d3
	bne.s	compare_greater_2
	cmp.w	d3,d1
	beq.s	.l03074
	rts
.l03074:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l03080
	rts
.l03080:
	cmp.l	d5,d4
	rts
.l03084:
	bclr	#$0,d3
	beq.s	compare_less_2
	cmp.w	d1,d3
	beq.s	.l03090
	rts
.l03090:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l0309c
	rts
.l0309c:
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; Comparison result: d0 = 1.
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
	bne.s	.l030d8
	bclr	#$0,d3
	bne.s	compare_greater_2
	cmp.w	d3,d1
	beq.s	.l030ce
	rts
.l030ce:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l030d8:
	bclr	#$0,d3
	beq.s	compare_less_2
	cmp.w	d1,d3
	beq.s	.l030e4
	rts
.l030e4:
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
	move.w	d2,$c4(a5)
	move.w	d3,$c6(a5)
	move.w	d5,$c8(a5)
	move.l	a1,input_prompt_flag(a5)
	move.l	a2,mat_inverse(a5)
	move.l	a0,$d2(a5)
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
	move.l	a3,$d2(a5)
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
	movea.l	$d2(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movem.l	(sp)+,d0-d1/d4
	movea.l	d3,a4
	bsr.w	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	$c8(a5),d4
	bcs.s	mat_elementwise_col
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$c4(a5),d0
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
	bne.s	.l031ee
	bsr.s	deg_to_rad_double
.l031ee:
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
	bne.s	.l03204
	bsr.s	deg_to_rad_double
.l03204:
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
	bne.s	.l0321a
	bsr.s	deg_to_rad_double
.l0321a:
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
	bne.s	.l03230
	bsr.s	deg_to_rad_double
.l03230:
	bsr.w	fp_cot_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by pi/180 (sub_0717c, the double multiplication).
;------------------------------------------------------------------------------
deg_to_rad_double:
	move.l	#$8efa3512,d2                   ; pi/180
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
	bne.s	.l03258
	bsr.s	deg_to_rad_double
.l03258:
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
	bne.s	.l0326e
	bsr.s	deg_to_rad_double
.l0326e:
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
	bne.s	.l03284
	bsr.s	deg_to_rad_double
.l03284:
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
	bne.s	.l0329a
	bsr.s	deg_to_rad_single
.l0329a:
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
	bne.s	.l032b0
	bsr.s	deg_to_rad_single
.l032b0:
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
	bne.s	.l032c6
	bsr.s	deg_to_rad_single
.l032c6:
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
	bne.s	.l032dc
	bsr.s	deg_to_rad_single
.l032dc:
	bsr.w	fp_cot_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by pi/180 (mod_16d, the single multiplication).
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
	bne.s	.l032fe
	bsr.s	deg_to_rad_single
.l032fe:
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
	bne.s	.l03314
	bsr.s	deg_to_rad_single
.l03314:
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
	bne.s	.l0332a
	bsr.s	deg_to_rad_single
.l0332a:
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
	bne.s	.l03344
	bsr.s	rad_to_deg_double
.l03344:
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
	bne.s	.l0335a
	bsr.s	rad_to_deg_single
.l0335a:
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
	bne.s	.l03370
	bsr.s	rad_to_deg_double
.l03370:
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
	bne.s	.l03386
	bsr.s	rad_to_deg_single
.l03386:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by 180/pi.
;------------------------------------------------------------------------------
rad_to_deg_double:
	move.l	#$e52ee0d3,d2                   ; 180/pi
	move.l	#$1e0fbdc2,d5
	moveq	#12,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by 180/pi.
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
	bne.s	.l033ba
	bsr.s	rad_to_deg_double
.l033ba:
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
	bne.s	.l033d0
	bsr.s	rad_to_deg_single
.l033d0:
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
	bne.s	.l033e6
	bsr.s	rad_to_deg_double
.l033e6:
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
	bne.s	.l033fc
	bsr.s	rad_to_deg_single
.l033fc:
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
	bmi.s	.l03558
	move.l	d0,memory_reserve(a5)
.l03558:
	tst.l	d1
	bmi.s	.l0356e
	movea.w	#$200,a0
	cmp.l	a0,d1
	bcc.s	.l03566
	move.l	a0,d1
.l03566:
	add.l	a0,d1
	add.l	a0,d1
	move.l	d1,stack_size(a5)
.l0356e:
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
; jsr $1688(a5): MOUSEON: decrements the Line-A hide count, shows the mouse when it reaches 0
;------------------------------------------------------------------------------
rt_mouseon:
	move.l	#$7a0000,vdi_contrl(a5)
	move.w	#$1,$418(a5)
	move.w	#$1,vdi_intin(a5)
	bra.w	vdi_call

;------------------------------------------------------------------------------
; jsr $168c(a5): MOUSEOFF: hides the mouse (or increments the hide count)
;------------------------------------------------------------------------------
rt_mouseoff:
	move.l	#$7b0000,vdi_contrl(a5)
	bra.w	vdi_call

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
;------------------------------------------------------------------------------
trap_call_return:
	move.l	(a5)+,-(sp)
	movem.l	8(a5),d1-d2/a0-a2
	addq.b	#1,events_disabled(a5)
	bne.s	.l035cc
	bsr.w	check_pending_events
.l035cc:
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
	dc.w	$b27c,$0040                     ; cmp.w	#$40,d1
	bcc.w	err_string_too_long
	movea.l	d0,a2
.l035fa:
	move.b	(a2)+,(a3)+
	dbra	d1,.l035fa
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
	moveq	#1,d0
	bsr.s	aes_wind_update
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
	move.l	a4,$672(a5)
	moveq	#2,d0
	move.l	d0,aes_control_counts(a5)
	swap	d0
	move.l	d0,$40e(a5)
	moveq	#90,d0                          ; fsel_input
	bsr.s	aes_call
	movem.l	(sp)+,a0/a2
	lea	fsel_name_buffer(a5),a3
	bsr.s	store_cstr_to_variable
	movea.l	a0,a2
	lea	pexec_filename(a5),a3
	bsr.s	store_cstr_to_variable
	moveq	#0,d0
	movea.l	$118(a5),a0
	cmpi.w	#$104,2(a0)
	bcs.s	.l0366a
	tst.w	aes_intout(a5)
	beq.s	.l0366e
.l0366a:
	move.w	$67a(a5),d0
.l0366e:
	move.l	d0,-(sp)
	moveq	#0,d0
	bsr.s	aes_wind_update
	move.l	(sp)+,d0
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; AES wind_update (107) with d0 = mode (1 = BEG_UPDATE, 0 = END_UPDATE); used around fsel_input.
; Preserves d1-d7/a0-a4.
;------------------------------------------------------------------------------
aes_wind_update:
	movem.l	d1-d7/a0-a4,-(sp)
	move.w	d0,aes_intin(a5)
	move.l	#$10001,aes_control_counts(a5)
	clr.l	$40e(a5)
	moveq	#107,d0                         ; wind_update
	bsr.s	aes_call
	movem.l	(sp)+,d1-d7/a0-a4
	rts

;------------------------------------------------------------------------------
; Stores the 0-terminated string at d0 into the string variable a2 (via rt_a_string_variable).
;------------------------------------------------------------------------------
store_cstr_to_variable:
	move.l	a3,d0
.l0369c:
	tst.b	(a3)+
	bne.s	.l0369c
	move.l	a3,d1
	subq.w	#1,d1
	sub.w	d0,d1
	bra.w	rt_string_assign

;------------------------------------------------------------------------------
; Calls the AES function d0: fills the AES parameter block $3ae(a5) (control $3c6, global $418, intin $436,\nintout
; $454, addrin $44a, addrout $468), control[0] = d0, then trap #2 with d0 = $c8.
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
	move.w	#$c8,d0                         ; AES magic $c8

;------------------------------------------------------------------------------
; Disables events for the trap #2 call.
;------------------------------------------------------------------------------
trap2_disable_events:
	subq.b	#1,events_disabled(a5)

;------------------------------------------------------------------------------
; trap #2 (AES/VDI) with a user stack in the variable area ($8f4(a5)).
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
;------------------------------------------------------------------------------
make_prg_filename:
	move.l	a1,-(sp)
	movea.l	d0,a0
	dc.w	$b27c,$0078                     ; cmp.w	#$78,d1
	bcc.w	err_string_too_long
	sf	d2
	moveq	#46,d3
	bra.s	.l0371c
.l0370a:
	move.b	(a0)+,d0
	move.b	d0,(a1)+
	dc.w	$b03c,$005c                     ; cmp.b	#$5c,d0
	bne.s	.l03716
	sf	d2
.l03716:
	cmp.b	d3,d0
	bne.s	.l0371c
	st	d2
.l0371c:
	dbra	d1,.l0370a
	tst.b	d2
	bne.s	.l03732
	move.b	d3,(a1)+
	move.b	#$50,(a1)+
	move.b	#$52,(a1)+
	move.b	#$47,(a1)+
.l03732:
	clr.b	(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 to the buffer $418(a5) as a C string.
;------------------------------------------------------------------------------
copy_filename_to_buffer:
	lea	work_buffer(a5),a1

;------------------------------------------------------------------------------
; Copies the file name d0/d1 (< 124 characters, else mod_161) to a1 as a C string.
;------------------------------------------------------------------------------
copy_filename:
	move.l	a1,-(sp)
	movea.l	d0,a0
	dc.w	$b27c,$007c                     ; cmp.w	#$7c,d1
	bcc.w	err_string_too_long
.l03748:
	move.b	(a0)+,(a1)+
	dbra	d1,.l03748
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
	dc.w	$c27c,$00df                     ; and.w	#$df,d1
	subq.w	#1,d0
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	lea	channel_column_1(a5),a3
	clr.b	0(a3,d0.w)
	lea	channel_table(a5),a3
	asl.w	#4,d0
	adda.w	d0,a3
	lea	work_buffer(a5),a1
	movea.l	d2,a0
	dc.w	$b67c,$007c                     ; cmp.w	#$7c,d3
	bcc.w	err_string_too_long
	bra.s	.l03786
.l03784:
	move.b	(a0)+,(a1)+
.l03786:
	dbra	d3,.l03784
	clr.b	(a1)
	lea	work_buffer(a5),a1
	dc.w	$b27c,$0049                     ; cmp.w	#$49,d1
	beq.w	open_input
	dc.w	$b27c,$004f                     ; cmp.w	#$4f,d1
	beq.w	open_output

;------------------------------------------------------------------------------
; OPEN: modes A (append), U (update) and R (random).
;------------------------------------------------------------------------------
open_mode_files:
	dc.w	$b27c,$0041                     ; cmp.w	#$41,d1
	beq.w	open_append
	dc.w	$b27c,$0055                     ; cmp.w	#$55,d1
	beq.w	open_update
	dc.w	$b27c,$0052                     ; cmp.w	#$52,d1
	beq.w	open_random

;------------------------------------------------------------------------------
; OPEN: devices P, V, C, M, K and F (directory); unknown mode -> ERROR 54.
;------------------------------------------------------------------------------
open_mode_devices:
	dc.w	$b27c,$0050                     ; cmp.w	#$50,d1
	beq.w	open_device
	dc.w	$b27c,$0056                     ; cmp.w	#$56,d1
	beq.w	open_device
	dc.w	$b27c,$0043                     ; cmp.w	#$43,d1
	beq.w	open_device
	dc.w	$b27c,$004d                     ; cmp.w	#$4d,d1
	beq.w	open_device
	dc.w	$b27c,$004b                     ; cmp.w	#$4b,d1
	beq.w	open_keyboard_channel
	dc.w	$b27c,$0046                     ; cmp.w	#$46,d1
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
	dc.w	$c87c,$fffe                     ; and.w	#$fffe,d4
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
	beq.s	.l03816
	rts
.l03816:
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
	bpl.s	.l038dc
	moveq	#-33,d2                         ; -33 = file not found: create it
	cmp.l	d2,d0
	bne.w	err_tos
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
.l038dc:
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
	move.w	#$1a,-(sp)                      ; Fsetdta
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
	move.w	#$4e,-(sp)                      ; Fsfirst
	bsr.w	rt_gemdos
	bpl.s	.l03940
	dc.w	$b07c,$ffdf                     ; cmp.w	#$ffdf,d0
	bne.w	err_tos
	not.w	$e(a3)
	moveq	#0,d0
.l03940:
	addq.l	#8,sp

;------------------------------------------------------------------------------
; Copies the DTA $376(a5) into the channel buffer.
;------------------------------------------------------------------------------
copy_dta_to_channel:
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l0394c:
	move.l	(a1)+,(a0)+
	dbra	d0,.l0394c
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; OPEN "K": counts the open K channels, then like a device.
;------------------------------------------------------------------------------
open_keyboard_channel:
	addq.b	#1,$381(a5)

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
	move.w	$e2(a5),(a2)+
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
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	tst.w	(a3)
	beq.w	err_file_not_open
	cmpi.w	#$4652,2(a3)
	beq.s	.l039f0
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
.l039f0:
	tst.w	$e(a3)
	bne.s	.l03a28
	tst.w	4(a3)
	bne.s	.l03a28
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l03a06:
	move.l	(a0)+,(a1)+
	dbra	d0,.l03a06
	move.w	#$4f,-(sp)                      ; Fsnext
	bsr.w	rt_gemdos
	bpl.s	.l03a22
	dc.w	$b07c,$ffcf                     ; cmp.w	#$ffcf,d0
	bne.w	err_tos
	not.w	$e(a3)
.l03a22:
	addq.l	#2,sp
	bra.w	copy_dta_to_channel
.l03a28:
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
	bpl.s	.l03a86
	moveq	#-64,d1
	cmp.l	d1,d0
	bne.w	err_tos
	addq.l	#8,sp
	move.w	#$2,(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
.l03a86:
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
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	tst.w	(a3)
	beq.w	err_file_not_open
	bsr.s	seek_record
.l03aac:
	tst.l	d3
	beq.s	.l03ad8
	pea	$1000.w                         ; fill from address $1000 (any data)
	move.l	d3,d0
	dc.w	$b0bc,$0007,$0000               ; cmp.l	#$70000,d0
	bcs.s	.l03ac4
	move.l	#$70000,d0
.l03ac4:
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	sub.l	d0,d3
	bra.s	.l03aac
.l03ad8:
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
;------------------------------------------------------------------------------
create_file:
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bpl.s	.l03b0c
	dc.w	$b07c,$ffdf                     ; cmp.w	#$ffdf,d0
	bne.w	err_tos
.l03b0c:
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fopen of the C string at a1 for reading. Out: d0 = handle. Errors -> mod_182.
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
	move.l	#$400000,-(sp)                  ; read at most 4 MB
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
	bne.s	.l03b82
	move.l	bsave_length(a5),d3
.l03b82:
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
	moveq	#14,d2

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
	moveq	#14,d2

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
	bmi.s	.l03bec
	dc.w	$b07c,$0002                     ; cmp.w	#$2,d0
	bcc.s	.l03bec
	tst.b	fpu_mode(a5)
	beq.s	.l03bec
	moveq	#5,d0
.l03bec:
	lea	sort_swap_table(pc),a2
	add.w	d0,d0
	adda.w	0(a2,d0.w),a2
	move.l	-$4(a0),d1
	cmp.l	d1,d3
	bcc.s	.l03c00
	move.l	d3,d1
.l03c00:
	tst.l	d4
	beq.s	.l03c0a
	cmp.l	d1,d4
	bcc.s	.l03c0a
	move.l	d4,d1
.l03c0a:
	subq.l	#1,d1
	exg	a0,a3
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
.l03c2c:
	move.l	d0,d2
.l03c2e:
	move.l	d2,d4
	addq.l	#1,d2
	move.l	d2,d5
	jsr	(a1)
	bcc.s	.l03c3a
	jsr	(a0)
.l03c3a:
	cmp.l	d1,d2
	bcs.s	.l03c2e
	subq.l	#1,d1
	cmp.l	d1,d0
	bcs.s	.l03c2c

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
	bcc.s	.l03c5e
	jsr	(a0)
.l03c5e:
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
	bcc.s	.l03c7a
	jsr	(a0)
	bra.s	.l03c92
.l03c7a:
	move.l	d4,d5
	move.l	d0,d4
	jsr	(a1)
	bcc.s	.l03c84
	jsr	(a0)
.l03c84:
	move.l	d5,d4
	bra.s	.l03c92
.l03c88:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
	move.l	d5,d4
.l03c92:
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03cea
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03c88
	cmp.l	d3,d4
	beq.s	.l03c88
	move.l	d4,d5
	move.l	d2,d4
	addq.l	#1,d2
	jsr	(a1)
	bcc.s	.l03cc2
	move.l	d4,d2
	move.l	d5,-(sp)
	move.l	d3,d5
	jsr	(a0)
	move.l	(sp)+,d5
	subq.l	#1,d3
	bra.s	.l03cc2
.l03cba:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
.l03cc2:
	move.l	d5,d4
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03cea
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03cba
	cmp.l	d3,d4
	beq.s	.l03cba
	move.l	d3,d5
	subq.l	#1,d3
	jsr	(a1)
	bcc.s	.l03c92
	move.l	d5,d3
	move.l	d4,-(sp)
	move.l	d2,d4
	jsr	(a0)
	move.l	(sp)+,d4
	addq.l	#1,d2
	bra.s	.l03c92
.l03cea:
	subq.l	#1,d2
	exg	d2,d4
	move.l	d3,d5
	jsr	(a1)
	bcc.s	.l03cfc
	jsr	(a0)
	add.l	d4,d5
	sub.l	d2,d5
	move.l	d5,d2
.l03cfc:
	move.l	d1,-(sp)
	move.l	d2,-(sp)
	move.l	d2,d1
	subq.l	#1,d2
	bsr.w	quicksort
	move.l	(sp)+,d0
	move.l	(sp)+,d1
	addq.l	#1,d0
	bra.w	quicksort
	dc.w	$01f6

; Word offsets of the SORT compare routines per element type (ascending, then descending), FPU type included.
sort_compare_table:
	dc.w	$0138,$00d2,$008c,$00ac,$00c8,$0028,$01ae,$0138
	dc.w	$00d2,$008c,$00ac,$00c8,$0028,$0386

; Word offsets of the SORT swap routines per element type, followed by the compare routines
; (code kept as data; FPU elements compared with fmove.x/fcmp).
sort_swap_table:
	dc.w	$0354,$0328,$02e8,$0300,$0318,$003e,$2c04,$2e05
	dc.w	$e786,$e787,$dc84,$dc84,$dc84,$dc84,$de85,$de85
	dc.w	$de85,$de85,$f233,$4800,$6800,$f233,$4880,$7800
	dc.w	$f200,$00b8,$f247,$0014,$4887,$44c7,$4e75,$2c04
	dc.w	$2e05,$e786,$e787,$dc84,$dc84,$dc84,$dc84,$de85
	dc.w	$de85,$de85,$de85,$f233,$4800,$6800,$f233,$4880
	dc.w	$7800,$f233,$6800,$7800,$f233,$6880,$6800,$4e75
	dc.w	$2c04,$2e05,$e586,$e587,$2c33,$6800,$2e33,$7800
	dc.w	$dcbc,$8000,$0000,$debc,$8000,$0000,$be86,$4e75
	dc.w	$2c04,$2e05,$dc86,$de87,$3c33,$6800,$3e33,$7800
	dc.w	$dc7c,$8000,$de7c,$8000,$be46,$4e75,$1e33,$5800
	dc.w	$be33,$4800,$4e75,$48e7,$00c0,$2c04,$2e05,$dc86
	dc.w	$de87,$dc84,$de85,$dc86,$de87,$41f3,$6800,$43f3
	dc.w	$7800,$3c18,$3e19,$dc7c,$8000,$de7c,$8000,$0806
	dc.w	$0000,$6610,$0807,$0000,$661e,$be46,$6614,$2e19
	dc.w	$be98,$600e,$0807,$0000,$6718,$bc47,$6604,$2e18
	dc.w	$be99,$4cdf,$0300,$4e75,$44fc,$00ff,$4cdf,$0300
	dc.w	$4e75,$44fc,$0000,$4cdf,$0300,$4e75,$48e7,$00c0
	dc.w	$2c04,$2e05,$e586,$e587,$dc84,$de85,$dc86,$de87
	dc.w	$41f3,$6800,$43f3,$7800,$3c18,$3e19,$dc7c,$8000
	dc.w	$de7c,$8000,$0806,$0000,$6618,$0807,$0000,$662e
	dc.w	$be46,$6624,$2e19,$be98,$661e,$2e19,$2c18,$be86
	dc.w	$6016,$0807,$0000,$6720,$bc47,$660c,$2e18,$be99
	dc.w	$6606,$2e18,$2c19,$be86,$4cdf,$0300,$4e75,$44fc
	dc.w	$00ff,$4cdf,$0300,$4e75,$44fc,$0000,$4cdf,$0300
	dc.w	$4e75,$48e7,$00c0,$2c04,$2e05,$dc86,$de87,$dc84
	dc.w	$de85,$dc86,$de87,$2073,$6800,$3c33,$6804,$2273
	dc.w	$7800,$3f33,$7804,$3e06,$4847,$3e1f,$be46,$6402
	dc.w	$3c07,$bc46,$6002,$b308,$56ce,$fffc,$6606,$3c07
	dc.w	$4847,$bc47,$4cdf,$0300,$4e75,$48e7,$c0e0,$2c04
	dc.w	$2e05,$dc86,$de87,$dc84,$de85,$dc86,$de87,$2073
	dc.w	$6800,$3c33,$6804,$2273,$7800,$3e33,$7804,$7000
	dc.w	$7200,$51ce,$0008,$44fc,$0000,$600e,$1018,$613a
	dc.w	$67f0,$51cf,$000c,$44fc,$00ff,$4cdf,$0703,$4e75
	dc.w	$c141,$1019,$6124,$c141,$67e8,$b200,$66ec,$e049
	dc.w	$6606,$e048,$67cc,$60da,$e048,$66ee,$51ce,$0004
	dc.w	$60c4,$1018,$6104,$67f4,$60e0,$b03c,$0020,$6740
	dc.w	$b03c,$0030,$6542,$b03c,$003a,$653a,$b03c,$0041
	dc.w	$6536,$b03c,$005b,$6528,$b03c,$0061,$652a,$b03c
	dc.w	$007b,$651c,$b03c,$0039,$681e,$103b,$00a0,$6aca
	dc.w	$d07c,$0541,$b03c,$0014,$6604,$303c,$2020,$4e75
	dc.w	$c07c,$001f
	dc.b	'R@Nup',0
	dc.w	$4e75,$43d5,$4541
	dc.b	$c1
	dc.b	'AACEEEIII'
	dc.w	$c141,$45c1,$c14f,$cf4f,$5555,$59cf,$d52e,$2e2e
	dc.b	$d3
	dc.b	'.AIOUNNAO........AOOO'
	dc.w	$cfcf,$4141,$4f00

; Swaps two elements and the matching elements of the TO array (code kept as data).
sort_swap_with_index:
	dc.w	$4e92,$2f0a,$c74c,$2455,$4e92,$c74c,$245f,$4e75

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
;------------------------------------------------------------------------------
parse_path_wildcards:
	move.b	(a0)+,d2
	move.b	d2,(a1)+
	dc.w	$b43c,$003a                     ; cmp.b	#$3a,d2
	beq.s	.l04114
	dc.w	$b43c,$005c                     ; cmp.b	#$5c,d2
	bne.s	.l04118
.l04114:
	movea.l	a1,a2
	sf	d4
.l04118:
	dc.w	$b43c,$003f                     ; cmp.b	#$3f,d2
	bne.s	.l04120
	st	d4
.l04120:
	dc.w	$b43c,$002a                     ; cmp.b	#$2a,d2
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
;------------------------------------------------------------------------------
copy_make_names:
	movem.l	a3-a4,-(sp)
	move.l	(a1)+,d7
	tst.b	d5
	beq.s	.l0416a
	bpl.s	.l04146
.l0413c:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	move.b	d0,(a4)+
	bne.s	.l0413c
	bra.s	.l0416e
.l04146:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	dc.w	$b03c,$002e                     ; cmp.b	#$2e,d0
	beq.s	.l04158
	move.b	d0,(a4)+
	bne.s	.l04146
	subq.l	#1,a0
	subq.l	#1,a4
.l04158:
	move.b	#$2e,(a4)+                      ; no extension: '.BAK'
	move.b	#$42,(a4)+
	move.b	#$41,(a4)+
	move.b	#$4b,(a4)+
	clr.b	(a4)+
.l0416a:
	move.b	(a1)+,(a3)+
	bne.s	.l0416a
.l0416e:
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
	seq	d5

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
	move.w	#$4e,-(sp)                      ; Fsfirst
.l041cc:
	bsr.w	rt_gemdos
	bmi.s	.l041ea
	moveq	#8,d0
	lea	dta_size(a5),a0
	cmp.l	a2,d3
	bcs.w	err_out_of_memory
.l041de:
	move.w	(a0)+,(a2)+
	dbra	d0,.l041de
	move.w	#$4f,(sp)                       ; Fsnext
	bra.s	.l041cc
.l041ea:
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
	bne.s	.l04204
	movem.l	(sp)+,d6-d7/a3-a4
	rts
.l04204:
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
	bcs.s	.l04260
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
	beq.s	.l04280
	bra.s	.l04204
.l04260:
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
.l04280:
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
	bcs.s	.l042e8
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
	beq.s	.l04304
	bra.s	copy_write_next
.l042e8:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d2
	move.w	load_file_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_rw_checked
	lea	$c(sp),sp
	bsr.w	fclose_load_file
.l04304:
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
	bpl.s	.l04320
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l04320:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l04328
	move.w	d2,d1
.l04328:
	sub.w	d1,d2
	bra.s	.l0432e
.l0432c:
	move.b	(a1)+,(a0)+
.l0432e:
	dbra	d1,.l0432c
	moveq	#32,d0
	bra.s	.l04338
.l04336:
	move.b	d0,(a0)+
.l04338:
	dbra	d2,.l04336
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
	bpl.s	.l04356
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l04356:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l04362
	adda.w	d1,a1
	move.w	d2,d1
	suba.w	d1,a1
.l04362:
	sub.w	d1,d2
	moveq	#32,d0
	bra.s	.l0436a
.l04368:
	move.b	d0,(a0)+
.l0436a:
	dbra	d2,.l04368
	bra.s	.l04372
.l04370:
	move.b	(a1)+,(a0)+
.l04372:
	dbra	d1,.l04370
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
; jsr $16ec(a5): SPRITE n,x,y: sets the screen position of sprite d5 from x d0 / y d1 (clipped; -1 = unchanged)
;------------------------------------------------------------------------------
rt_sprite_pos:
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
	lea	$160(a5),a0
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
.l043bc:
	movea.l	(a1),a1
	adda.l	a2,a1
	cmpa.l	a1,a0
	bcc.s	.l043bc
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
	bne.s	.l043dc
	lea	files_default_mask(pc),a0
	moveq	#3,d3
.l043dc:
	lea	work_buffer(a5),a1
	movea.l	a1,a2
	bsr.w	parse_path_loop
	pea	dta(a5)
	move.w	#$1a,-(sp)                      ; Fsetdta
	bsr.w	rt_gemdos
	addq.l	#6,sp
	move.w	#$37,-(sp)                      ; attribute $37: all entries
	pea	work_buffer(a5)
	move.w	#$4e,-(sp)
.l04400:
	bsr.w	rt_gemdos
	bpl.s	.l04410
	dc.w	$b07c,$ffcf                     ; cmp.w	#$ffcf,d0
	bne.w	err_tos
	bra.s	.l04478
.l04410:
	tst.w	cmd_channel(a5)
	bne.s	.l0441c
	moveq	#75,d0                          ; ESC K: clear to end of line
	bsr.w	print_esc
.l0441c:
	lea	files_padding(pc),a0
	moveq	#6,d1
	bsr.w	print_chars
	lea	$3d6(a5),a0
	movea.l	a2,a1
.l0442c:
	move.b	(a0)+,(a1)+
	bne.s	.l0442c
	subq.l	#1,a1
	btst	#$4,$3cd(a5)                    ; directory: show '\*.*'
	beq.s	.l0444a
	moveq	#42,d2
	move.b	#$5c,(a1)+
	move.b	d2,(a1)+
	move.b	#$2e,(a1)+
	move.b	d2,(a1)+
	clr.b	(a1)
.l0444a:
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
	move.l	dta_size(a5),d0
	bsr.w	rt_str_long
	bsr.w	rt_print_string_newline
	move.w	#$4f,(sp)
	bra.s	.l04400
.l04478:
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
	dc.w	$a000                           ; Line-A Initialise
	lea	-$25a(a0),a2
	move.l	a2,$150(a5)
	rts

;------------------------------------------------------------------------------
; jsr $170c(a5): ON TIMER t GOSUB: d0/d1 = seconds (single) -> interval in 200 Hz ticks and next due time, handler
; address a0
;------------------------------------------------------------------------------
rt_on_timer_gosub:
	tst.b	fpu_mode(a5)
	beq.s	.l044c4
	dc.w	$f23c,$4823,$4006,$0000,$c800,$0000,$0000,$0000
	dc.w	$f200,$6000,$6010

;------------------------------------------------------------------------------
; ON TIMER (seconds d0/d1, single) GOSUB a0: interval = seconds*200 ticks to $372(a5), due time, handler to $36a(a5).
;------------------------------------------------------------------------------
.l044c4:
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
	bra.s	.l0452a
.l0451c:
	move.l	d4,d0
	bsr.w	mat_elem_offset
	move.w	d2,0(a3,d3.l)
	move.l	d1,2(a3,d3.l)
.l0452a:
	dbra	d4,.l0451c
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
.l04556:
	movem.l	(sp),d0-d1/d4
	move.w	d7,-(sp)
	bsr.w	mat_row_op
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d1
	move.w	(sp)+,d7
	cmp.w	d7,d1
	bcs.s	.l04556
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
	move.w	d2,$c4(a5)
	move.w	d3,$c6(a5)
	move.w	d5,$c8(a5)
	move.l	a1,input_prompt_flag(a5)
	move.l	a2,mat_inverse(a5)
	move.l	a0,$d2(a5)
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
	move.l	a3,$d2(a5)
	movem.l	(sp)+,d0/d3-d4
	clr.w	mat_row(a5)
.l045d6:
	clr.w	mat_col(a5)
.l045da:
	clr.w	$d8(a5)
	bsr.w	fp_zero_double
	movem.l	d0-d1/d4,-(sp)
.l045e6:
	movea.l	input_prompt_flag(a5),a3
	move.w	mat_row(a5),d0
	move.w	$d8(a5),d4
	bsr.w	mat_elem_offset
	movea.l	d3,a4
	movea.l	mat_inverse(a5),a3
	move.w	mat_col(a5),d4
	move.w	$d8(a5),d0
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
	addq.w	#1,$d8(a5)
	move.w	$d8(a5),d1
	cmp.w	$c6(a5),d1
	bcs.s	.l045e6
	movea.l	$d2(a5),a3
	move.w	mat_row(a5),d0
	move.w	mat_col(a5),d4
	bsr.w	mat_elem_offset
	movem.l	(sp)+,d0-d1/d4
	movea.l	d3,a4
	bsr.w	mat_store_elem
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	cmp.w	$c8(a5),d4
	bcs.w	.l045da
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$c4(a5),d0
	bcs.w	.l045d6

;------------------------------------------------------------------------------
; Copies the temporary result matrix into the destination (sub_0980c) and returns.
;------------------------------------------------------------------------------
mat_copy_result:
	movem.l	(sp)+,d3/a3
	addq.l	#6,d3
	tst.b	mat_type(a5)
	bne.s	.l04682
	addq.l	#4,d3
.l04682:
	move.l	d3,d2
	movea.l	$d2(a5),a2
	bsr.w	mat_copy_data
	movem.l	(sp)+,d7/a3-a4
	rts

;------------------------------------------------------------------------------
; Signals a pending event: copies the patch entry jt_1384 over jt_1388, so the next rt_between_statements call\nruns the
; events (rt_between_statements_events).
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
	bcs.s	.l04702
	ble.s	.l046ea
	moveq	#1,d0
	subq.b	#2,d4
	bgt.s	.l046b2
	bmi.s	.l046b0
	moveq	#2,d0
	bra.s	.l046b2
.l046b0:
	moveq	#4,d0
.l046b2:
	add.l	a1,d0
	sub.l	a0,d0
	moveq	#1,d1
	and.w	d0,d1
	moveq	#0,d2
	lsr.l	#2,d0
	bcc.s	.l046c2
	move.w	d2,(a0)+
.l046c2:
	lsr.l	#1,d0
	bcc.s	.l046c8
	move.l	d2,(a0)+
.l046c8:
	lsr.l	#1,d0
	bcc.s	.l046d8
	bra.s	.l046d4
.l046ce:
	swap	d0
.l046d0:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l046d4:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l046d8:
	dbra	d0,.l046d0
	swap	d0
	dbra	d0,.l046ce
	tst.w	d1
	beq.s	.l046e8
	move.b	d2,(a0)+
.l046e8:
	rts
.l046ea:
	beq.s	.l046f0
	move.l	a5,d1
	bra.s	.l046f6
.l046f0:
	move.l	#$80000000,d1
.l046f6:
	clr.w	d2
.l046f8:
	move.l	d1,(a0)+
	move.w	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l046f8
	rts
.l04702:
	move.w	#$8000,d1
	moveq	#0,d2
.l04708:
	move.w	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l04708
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
	bmi.s	.l0479e
	movea.l	d2,a0
	jmp	(a0)
.l0479e:
	addq.w	#1,d2
	beq.s	.l047a8
	movea.l	d1,a0
	jmp	-$4(a0)
.l047a8:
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
;------------------------------------------------------------------------------
set_country_mode:
	bsr.w	rt_upper
	movea.l	d0,a0
	moveq	#0,d0
	bra.s	.l047d0
.l047cc:
	asl.l	#8,d0
	move.b	(a0)+,d0
.l047d0:
	dbra	d1,.l047cc
	lea	country_codes(pc),a0
	moveq	#4,d1
.l047da:
	cmp.l	(a0)+,d0
	dbeq	d1,.l047da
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
;------------------------------------------------------------------------------
vdi_set_attribute:
	move.w	d1,vdi_contrl(a5)
	clr.w	$414(a5)
	move.w	#$1,$418(a5)
	move.w	d0,vdi_intin(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; LOCATE row d0, column d1: ESC Y.
; jsr $1730(a5): LOCATE row d0, column d1: positions the text cursor (ESC Y)
;------------------------------------------------------------------------------
rt_locate:
	dc.w	$d03c,$0020                     ; add.b	#$20,d0
	dc.w	$d23c,$001f                     ; add.b	#$1f,d1
	movem.l	d0-d1,-(sp)
	moveq	#89,d0
	bsr.w	print_esc
	movem.l	(sp)+,d0-d1
	exg	d0,d1
	bsr.w	print_char_2
	exg	d0,d1
	bra.w	print_char_2

;------------------------------------------------------------------------------
; IPL d0: sets the interrupt level (negative also disables break, $347(a5)).
; jsr $1734(a5): IPL d0: sets the interrupt mask (0-7); negative also disables break (CTRL-C)
;------------------------------------------------------------------------------
rt_ipl:
	tst.l	d0
	smi	break_disabled(a5)
	asl.w	#8,d0
	dc.w	$c07c,$0700                     ; and.w	#$700,d0
	dc.w	$807c,$2000                     ; or.w	#$2000,d0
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
	bra.s	.l048b8
.l04894:
	movem.w	(a0),d0-d1
	btst	#$0,d2
	bne.s	.l048a0
	not.w	d1
.l048a0:
	add.w	d0,d0
	add.w	d1,d1
	mulu.w	d6,d0
	mulu.w	d7,d1
	swap	d0
	swap	d1
	lsr.b	#1,d1
	bcs.s	.l048b4
	add.w	d4,d0
	add.w	d5,d1
.l048b4:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l048b8:
	dbra	d3,.l04894
	bsr.s	vdi_call_keep_handle
	move.w	(sp)+,d2
	movea.l	(sp)+,a0
	move.w	(sp)+,d3
	movem.w	coord_scale(a5),d4-d7
	bra.s	.l048f8
.l048cc:
	movem.w	(a0),d0-d1
	btst	#$0,d3
	bne.s	.l048da
	sub.w	d4,d0
	sub.w	d5,d1
.l048da:
	swap	d0
	swap	d1
	clr.w	d0
	clr.w	d1
	lsr.l	#1,d0
	lsr.l	#1,d1
	divu.w	d6,d0
	divu.w	d7,d1
	lsr.b	#1,d3
	bcs.s	.l048f4
	not.w	d1
	bclr	#$f,d1
.l048f4:
	move.w	d0,(a0)+
	move.w	d1,(a0)+
.l048f8:
	dbra	d3,.l048cc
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
	dc.w	$b07c,$0064                     ; cmp.w	#$64,d0
	beq.s	.l04928
	dc.w	$b07c,$0001                     ; cmp.w	#$1,d0
	beq.s	.l04928
	move.w	(sp)+,d0
	movea.l	(sp)+,a0
	move.w	d0,$c(a0)
	rts
.l04928:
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
	move.w	#$2d,-(sp)                      ; GEMDOS Tsettime
	bsr.w	rt_gemdos
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Parses one or two decimal digits at a1 (a leading space allowed) into d1.
;------------------------------------------------------------------------------
parse_two_digits:
	moveq	#0,d1
	moveq	#0,d2
	moveq	#32,d3
	moveq	#48,d4
	moveq	#10,d5
	bsr.s	parse_digit
	beq.s	.l049a8
	cmp.b	(a1),d5
	beq.s	.l049b2
.l049a8:
	bsr.s	parse_digit
	move.b	(a1),d2
	sub.b	d4,d2
	cmp.b	d5,d2
	bcs.s	.l049b4
.l049b2:
	addq.l	#1,a1
.l049b4:
	rts

;------------------------------------------------------------------------------
; Adds the digit at (a1)+ to d1; a non-digit returns from the caller.
;------------------------------------------------------------------------------
parse_digit:
	move.b	(a1)+,d2
	cmp.b	d3,d2
	beq.s	.l049ca
	sub.b	d4,d2
	bcs.s	.l049cc
	cmp.b	d5,d2
	bcc.s	.l049cc
	mulu.w	d5,d1
	add.w	d2,d1
	tst.w	d5
.l049ca:
	rts
.l049cc:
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
	bne.s	.l049e8
	asl.w	#5,d0
	bra.s	.l049ea
.l049e8:
	asl.w	#5,d1
.l049ea:
	or.w	d1,d0
	bsr.s	parse_two_digits
	dc.w	$927c,$0050                     ; sub.w	#$50,d1
	bcc.s	.l049f8
	dc.w	$d27c,$0064                     ; add.w	#$64,d1
.l049f8:
	ror.w	#7,d1
	or.w	d1,d0
	move.w	d0,-(sp)
	move.w	#$2b,-(sp)                      ; GEMDOS Tsetdate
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
	bpl.s	.l04a28
	move.w	(a0)+,d4
	asl.w	#4,d4
	lea	channel_buffers(a5),a2
	movea.l	(a0)+,a0
	adda.l	0(a2,d4.w),a0
.l04a28:
	subq.w	#1,d2
	sub.w	d2,d0
	bcs.s	.l04a44
	adda.w	d2,a0
	cmp.w	d0,d3
	bcc.s	.l04a36
	move.w	d3,d0
.l04a36:
	cmp.w	d0,d1
	bcc.s	.l04a3c
	move.w	d1,d0
.l04a3c:
	bra.s	.l04a40
.l04a3e:
	move.b	(a1)+,(a0)+
.l04a40:
	dbra	d0,.l04a3e
.l04a44:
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
;------------------------------------------------------------------------------
vdi_polyline_2:
	move.l	#$60002,vdi_contrl(a5)                ; VDI v_pline (6), 2 points
	clr.w	$418(a5)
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
	beq.s	.l04aa0
	bgt.s	.l04a9e
	subq.w	#2,d3
.l04a9e:
	addq.w	#1,d3
.l04aa0:
	move.w	d3,(a0)+
	move.l	#$60005,vdi_contrl(a5)                ; v_pline, 5 points
	clr.w	$418(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PBOX: filled rectangle (v_bar, VDI 11 sub 1).
; jsr $1758(a5): PBOX x1,y1,x2,y2 (d2-d5): filled rectangle (v_bar)
;------------------------------------------------------------------------------
rt_pbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)                ; GDP (11), sub-opcode in $4d2(a5)
	clr.w	$418(a5)
	move.w	#$1,$41c(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; RBOX: rounded rectangle (v_rbox, VDI 11 sub 8).
; jsr $175c(a5): RBOX x1,y1,x2,y2 (d2-d5): rounded rectangle (v_rbox)
;------------------------------------------------------------------------------
rt_rbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	clr.w	$418(a5)
	move.w	#$8,$41c(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; PRBOX: filled rounded rectangle (v_rfbox, VDI 11 sub 9).
; jsr $1760(a5): PRBOX x1,y1,x2,y2 (d2-d5): filled rounded rectangle (v_rfbox)
;------------------------------------------------------------------------------
rt_prbox:
	movem.w	d2-d5,work_buffer(a5)
	move.l	#$b0002,vdi_contrl(a5)
	clr.w	$418(a5)
	move.w	#$9,$41c(a5)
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
	move.l	#$810002,vdi_contrl(a5)               ; vs_clip (129)
	move.w	#$1,$418(a5)
	tst.b	coord_transform(a5)
	beq.s	.l04b30
	moveq	#2,d0
	bsr.w	ndc_transform_n
.l04b30:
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
	move.w	d3,$466(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0004,vdi_contrl(a5)                ; GDP (11) with 4 points
	moveq	#2,d0
	move.w	d0,$418(a5)
	move.w	d0,$41c(a5)
	bra.w	vdi_call_ndc_size3

;------------------------------------------------------------------------------
; PCIRCLE x,y,r: v_circle (VDI 11 sub 4).
; jsr $1770(a5): PCIRCLE x d1, y d2, r d3: filled circle (v_circle)
;------------------------------------------------------------------------------
rt_pcircle:
	move.w	d3,$462(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0003,vdi_contrl(a5)
	clr.w	$418(a5)
	move.w	#$4,$41c(a5)
	bra.w	vdi_call_ndc_size2

;------------------------------------------------------------------------------
; PCIRCLE x,y,r,start,end: v_pieslice (VDI 11 sub 3).
; jsr $1774(a5): PCIRCLE x,y,r,start,end: pie slice (v_pieslice)
;------------------------------------------------------------------------------
rt_pcircle_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$466(a5)
	movem.w	d1-d2,work_buffer(a5)
	move.l	#$b0004,vdi_contrl(a5)
	move.w	#$2,$418(a5)
	move.w	#$3,$41c(a5)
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
	move.w	#$2,$418(a5)
	move.w	#$6,$41c(a5)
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
	move.w	#$0,$418(a5)
	move.w	#$5,$41c(a5)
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
	move.w	#$2,$418(a5)
	move.w	#$7,$41c(a5)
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
	move.l	#$c0001,vdi_contrl(a5)                ; vst_height (12)
	clr.w	$418(a5)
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
	move.l	#$80001,vdi_contrl(a5)                ; v_gtext (8)
	move.w	#$a,$41c(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; Copies the string d0/d1 (at most 256 characters, else mod_161) as words to a0 (VDI intin); count to contrl[3].
;------------------------------------------------------------------------------
string_to_intin:
	move.w	d1,$418(a5)
	dc.w	$b27c,$0101                     ; cmp.w	#$101,d1
	bcc.w	err_string_too_long
	movea.l	d0,a1
	clr.w	d0
	bra.s	.l04c8a
.l04c86:
	move.b	(a1)+,d0
	move.w	d0,(a0)+
.l04c8a:
	dbra	d1,.l04c86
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
	addq.w	#2,$418(a5)
	move.w	#$a,$41c(a5)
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
	move.w	#$1,$418(a5)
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
	move.l	#$670001,vdi_contrl(a5)               ; v_contourfill (103)
	move.w	#$1,$418(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; jsr $17a8(a5): FRE(address d0) as a statement: unlinks a MEMORY block from the block list and Mfrees it
;------------------------------------------------------------------------------
rt_fre_block:
	tst.l	d0
	beq.s	.l04d1e

;------------------------------------------------------------------------------
; FRE(address d0) as a statement: unlinks a MEMORY block from the list $356(a5) and Mfrees it.
;------------------------------------------------------------------------------
	subq.l	#4,d0
	lea	malloc_list(a5),a0
	bra.s	.l04d08
.l04d02:
	cmp.l	d1,d0
	beq.s	.l04d0e
	movea.l	d1,a0
.l04d08:
	move.l	(a0),d1
	bne.s	.l04d02
	bra.s	.l04d12
.l04d0e:
	movea.l	d1,a1
	move.l	(a1),(a0)
.l04d12:
	move.l	d0,-(sp)
	move.w	#$49,-(sp)                      ; GEMDOS Mfree
	bsr.w	rt_gemdos
	addq.l	#6,sp
.l04d1e:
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
	bne.s	.l04d46
	move.l	a2,-(sp)
	move.w	d2,-(sp)
	addq.l	#6,common_size(a5)
	subq.l	#6,stack_top_minus_4(a5)
	move.l	a0,-(sp)
	movea.l	string_area_end(a5),a0
	move.l	temp_string_reserve(a5),d0
	beq.s	.l04d7a
	suba.l	d0,a0
	cmpa.l	temp_string_base(a5),a0
.l04d46:
	bne.w	err_illegal_function_call
	move.l	a0,d1
	move.l	(a0)+,d0
	sub.l	d1,d0
	add.l	d0,temp_string_base(a5)
	sub.l	d0,temp_string_reserve(a5)
	subq.b	#1,d2
	beq.s	.l04d72
	bcs.s	.l04d70
	bpl.s	.l04d68
	move.w	(a0)+,d1
	move.l	a0,d0
	bra.w	rt_string_assign
.l04d68:
	subq.b	#2,d2
	bcs.s	.l04d74
	beq.s	.l04d76
	bra.s	.l04d78
.l04d70:
	move.l	(a0)+,(a2)+
.l04d72:
	move.w	(a0)+,(a2)+
.l04d74:
	move.w	(a0)+,(a2)+
.l04d76:
	move.b	(a0)+,(a2)+
.l04d78:
	move.b	(a0)+,(a2)+
.l04d7a:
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
	move.l	#$560000,-(sp)                  ; GEMDOS Frename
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
	bne.s	.l04e1c
	dc.w	$907c,$ff41                     ; sub.w	#$ff41,d0
	dc.w	$b07c,$0010                     ; cmp.w	#$10,d0
	bcc.s	.l04e1c
	move.w	d0,-(sp)
	move.w	#$e,-(sp)                       ; GEMDOS Dsetdrv
	bsr.w	rt_gemdos
	addq.l	#4,sp
.l04e1c:
	pea	work_buffer(a5)
	move.w	#$3b,-(sp)                      ; GEMDOS Dsetpath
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
	move.w	#$39,-(sp)                      ; GEMDOS Dcreate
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
	move.w	#$3a,-(sp)                      ; GEMDOS Ddelete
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
	move.w	#$14,-(sp)                      ; XBIOS Scrdmp
	bsr.w	rt_xbios
	addq.l	#2,sp
	rts

;------------------------------------------------------------------------------
; jsr $17d4(a5): WVBL: waits for the next vertical blank (calls the VBL handler itself when IPL >= 4)
;------------------------------------------------------------------------------
rt_wvbl:
	rts
	rts

;------------------------------------------------------------------------------
; CLS: ESC E.
; jsr $17d8(a5): CLS: clears the screen (ESC E)
;------------------------------------------------------------------------------
rt_cls:
	moveq	#69,d0
	bra.w	print_esc

;------------------------------------------------------------------------------
; jsr $17dc(a5): WAIT seconds (single d0/d1): waits seconds*200 ticks of _hz_200, calling rt_between_statements
; meanwhile
;------------------------------------------------------------------------------
rt_wait:
	tst.b	fpu_mode(a5)
	beq.s	.l04ebe
	dc.w	$f23c,$4823,$4006,$0000,$c800,$0000,$0000,$0000
	dc.w	$f200,$6000,$6010

;------------------------------------------------------------------------------
; WAIT seconds: d0/d1 = single seconds; * 200 -> ticks, then waits on _hz_200 calling rt_between_statements.
;------------------------------------------------------------------------------
.l04ebe:
	moveq	#16,d3
	move.l	#$c8000000,d2                   ; 200.0 (ticks per second)
	bsr.w	rt_single_mul
	bsr.w	rt_single_to_long
	add.l	$4ba.w,d0                       ; _hz_200
.l04ed2:
	cmp.l	$4ba.w,d0                       ; _hz_200
	bgt.s	.l04ed2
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
	add.b	d1,d1                           ; PSG period register (fine/coarse)
	move.b	d1,(a0)
	move.b	d0,(a1)
	addq.b	#1,d1
	lsr.w	#8,d0
	move.b	d1,(a0)
	move.b	d0,(a1)

;------------------------------------------------------------------------------
; Sets (d2 = 0) or clears the mixer bit d3 of PSG register 7, rewrites the envelope shape, restores SR.
;------------------------------------------------------------------------------
psg_set_mixer:
	move.b	#$7,(a0)                        ; PSG register 7: mixer
	move.b	(a0),d0
	tst.w	d2
	bne.s	.l04f0a
	bset	d3,d0
	bra.s	.l04f0c
.l04f0a:
	bclr	d3,d0
.l04f0c:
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
	dc.w	$c27c,$0038                     ; and.w	#$38,d1
	dc.w	$807c,$0038                     ; or.w	#$38,d0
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
	bpl.s	.l04fcc
	move.l	a3,-(sp)
	move.w	d3,-(sp)
	move.w	(a1)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a3
	movea.l	(a1),a1
	adda.l	0(a3,d3.w),a1
	move.w	(sp)+,d3
	movea.l	(sp)+,a3
.l04fcc:
	tst.w	d0
	beq.s	.l04fd2
	subq.w	#1,d0
.l04fd2:
	adda.w	d0,a1
	sub.w	(a2),d0
	bcc.s	mid_empty_result
	neg.w	d0
	cmp.w	d1,d0
	bcc.s	.l04fe0
	move.w	d0,d1
.l04fe0:
	bsr.w	str_alloc
	move.w	d1,-(sp)
	bra.s	.l04fea
.l04fe8:
	move.b	(a1)+,(a0)+
.l04fea:
	dbra	d1,.l04fe8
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
	bra.s	.l05016
.l05004:
	movea.l	d1,a0
	moveq	#7,d1
	addq.w	#8,d5
.l0500a:
	move.l	(a0)+,(a1)+
	dbra	d1,.l0500a
	move.l	d2,d1
	move.l	d3,d2
	move.l	d4,d3
.l05016:
	dbra	d0,.l05004
	add.w	d5,d5
	move.l	#$700000,vdi_contrl(a5)               ; vsf_udpat (112)
	move.w	d5,$418(a5)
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
	move.l	#$100001,vdi_contrl(a5)               ; vsl_width (16)
	clr.w	$418(a5)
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
	tst.b	$9b4(a5)
	bne.s	.l0507c
	bsr.w	rt_clear
	bsr.w	free_stack_and_strings
.l0507c:
	lea	$9a1(a5),sp
	move.b	saved_conterm(a5),$484.w                 ; conterm
	movea.l	basepage(a5),a0
	move.l	$2c(a0),-(sp)
	pea	pexec_filename(a5)
	pea	work_buffer(a5)
	move.l	#$4b0000,-(sp)                  ; GEMDOS Pexec mode 0
	bsr.w	rt_gemdos                       ; GEMDOS Pexec
	bset	#$3,$484.w                      ; conterm
	bsr.w	alloc_stack_and_strings
	movea.l	program_data(a5),a1
	lea	$30(a1),a1
	tst.l	2(a1)
	beq.s	.l050c0
	tst.l	6(a1)
	beq.s	.l050c0
	bra.s	.l050c4
.l050c0:
	bsr.w	rt_clear
.l050c4:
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
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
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
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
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
	dc.w	$c07c,$000f                     ; and.w	#$f,d0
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
	move.w	d0,$414(a5)
	clr.w	$418(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	coord_transform(a5)
	beq.s	.l05188
	bsr.w	ndc_transform
.l05188:
	bra.w	vdi_call_ptsin

;------------------------------------------------------------------------------
; PPOLYGON: VDI v_fillarea (opcode 9), d0 points of the array whose address is at (a0); NDC-transformed
; when NDC mode is on.
; jsr $181c(a5): PPOLYGON: d0 points of the coordinate array at (a0); filled polygon (v_fillarea)
;------------------------------------------------------------------------------
rt_ppolygon:
	move.w	#$9,vdi_contrl(a5)
	move.w	d0,$414(a5)
	clr.w	$418(a5)
	movea.l	(a0),a0
	movea.l	a0,a2
	tst.b	coord_transform(a5)
	beq.s	.l051a8
	bsr.w	ndc_transform
.l051a8:
	bra.w	vdi_call_ptsin

;------------------------------------------------------------------------------
; OUTLINE ON/OFF: VDI vsf_perimeter (opcode 104) with d0.
; jsr $1820(a5): OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104)
;------------------------------------------------------------------------------
rt_outline:
	move.w	d0,vdi_intin(a5)
	move.l	#$680000,vdi_contrl(a5)               ; vsf_perimeter (104)
	move.w	#$1,$418(a5)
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
	dc.w	$b27c,$0200                     ; cmp.w	#$200,d1
	bcc.w	err_string_too_long
	movea.l	d0,a0
	lea	work_buffer(a5),a1
	lsr.w	#1,d1
	moveq	#64,d2
	moveq	#15,d3
	bra.s	.l051f8
.l051da:
	moveq	#-33,d0
	and.b	(a0)+,d0
	cmp.b	d2,d0
	bcs.s	.l051e4
	subq.w	#7,d0
.l051e4:
	and.w	d3,d0
	asl.w	#4,d0
	moveq	#-33,d4
	and.b	(a0)+,d4
	cmp.b	d2,d4
	bcs.s	.l051f2
	subq.w	#7,d4
.l051f2:
	and.w	d3,d4
	add.w	d4,d0
	move.b	d0,(a1)+
.l051f8:
	dbra	d1,.l051da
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
; STR$/PRINT of a number in FPU mode ($792(a5)): d7 = significant digits (8 single, 17 double),
; d5 = exponent letter. When the USING buffer $528(a5) holds a format (-$28(a0) set) its digit count is used,
; at most 17. Continues in using_format_fpu_body.
;------------------------------------------------------------------------------
using_format_fpu_number:
	movea.l	using_buffer_ptr(a5),a0                     ; active USING buffer
	tst.b	-$28(a0)
	beq.s	.l0523a
	moveq	#1,d7
	add.b	-$22(a0),d7
	tst.b	-$27(a0)
	bne.s	.l0523a
	subq.b	#1,d7
	neg.l	d7
.l0523a:
	moveq	#17,d0                          ; at most 17 digits
	cmp.w	d7,d0
	bgt.s	using_format_fpu_body
	move.w	d0,d7

; Body of using_format_fpu_number (68881 code kept as data): converts the FPU number to d7 significant digits
; (fmove.p to packed decimal on the stack) and formats it (fixed point or with exponent letter d5, PRINT USING
; fields, 'NAN').
using_format_fpu_body:
	dc.w	$f204,$a800,$f200,$b000,$7200,$1200,$f201,$9000
	dc.w	$f227,$7c70,$47ef,$0003,$7600,$f204,$8800,$f200
	dc.w	$9000,$4a28,$ffd8,$6600,$0140,$5288,$2248,$7420
	dc.w	$4ad7,$6a02,$742d,$12c2,$3017,$b07c,$ffff,$6700
	dc.w	$00b0,$6100,$00f8,$5440,$b046,$6422,$6168,$4fef
	dc.w	$000c,$2209,$9288,$2248,$6100,$0b50,$3401,$5342
	dc.w	$e24a,$30d9,$51ca,$fffc,$4cdf,$1ffc,$4e75,$7002
	dc.w	$6144,$6114,$487a,$ffd8,$12c5,$12c2,$6100,$007e
	dc.w	$12c2,$51c8,$fff8,$4e75,$47ef,$0004,$2013,$742b
	dc.w	$d080,$6a02,$742d,$e780,$4840,$e858,$3680,$7003
	dc.w	$7604,$4a13,$6604,$528b,$5540,$72f0,$c213,$6604
	dc.w	$5340,$7600,$4e75,$7211,$5340,$6b10,$9240,$6006
	dc.w	$6100,$003a,$12c2,$51c8,$fff8,$7000,$2449,$12fc
	dc.w	$002e,$12bc,$0030,$92c0,$600e,$6100,$0020,$12c2
	dc.w	$b43c,$0030,$6702,$2449,$51c9,$fff0,$224a,$4e75
	dc.w	$6120,$12da,$66fc,$5389,$6000,$ff54,$1413,$e62a
	dc.w	$c47c,$000f,$d43c,$0030,$5943,$6704,$5043,$528b
	dc.b	'Nu /',0
	dc.b	$08,$c0,$af,$00,$0c,$66,$08,$70,$01,$45,$fa,$01,$aa,$60,$16,$70
	dc.b	$03,$45,$fa,$01,$a5,$4a,$6f,$00,$08,$6b,$0a,$95,$fc,$00,$00,$00
	dc.b	$01,$d0,$7c,$00,$01
	dc.b	'NuJ/',0
	dc.b	$06,$66,$22,$c0,$7c,$0f,$ff,$b0,$7c,$00,$40,$64,$18,$32,$00,$e8
	dc.b	$49,$d2,$41,$90,$41,$d2,$41,$90,$41,$08,$2f,$00,$06,$00,$04,$67
	dc.b	$02
	dc.b	'D@Nup(Nu~-C'
	dc.b	$e8,$ff,$db,$78,$01,$4a,$d7,$6b,$04,$1e,$11,$78,$00,$1c,$19,$67
	dc.b	$0c,$78,$01,$1c,$11,$6b,$06,$11,$87,$60,$00,$78,$00,$30,$17,$b0
	dc.b	$7c,$ff,$ff,$67,$00,$00,$c8,$74,$30,$61,$00,$00,$f6,$1c,$28,$ff
	dc.b	$d9,$67,$18,$61,$00,$fe,$e8,$43,$f0,$60,$00,$b0,$28,$ff,$da,$64
	dc.b	$00,$00,$c4,$61,$00,$fe,$c8,$70,$00,$60,$04,$61,$00,$ff,$84,$7a
	dc.b	$00,$48,$c0,$22,$00,$52,$80,$6e,$18,$22,$4a,$94,$c0,$b8,$28,$ff
	dc.b	$dd,$62,$00,$00,$a2,$67,$28,$1c,$21,$11,$bc,$00,$30,$60,$00,$60
	dc.b	$1e,$34,$00,$1e,$a8,$ff,$df,$67,$0a,$82,$fc,$00,$03,$2a,$01,$48
	dc.b	$45,$d4,$41,$94,$c2,$d4,$44,$b4,$28,$ff,$dd,$62,$78,$22,$4a,$38
	dc.b	$04,$67,$06,$1c,$21,$11,$87,$60,$00,$7e,$11,$be,$80,$6c,$02,$2e
	dc.b	$00,$76,$00,$47,$ef,$00,$03,$72,$11,$18,$28,$ff,$de,$d0,$84,$6f
	dc.b	$2c,$be,$80,$6f,$24,$2e,$00,$60,$20,$74,$30,$53,$41,$6b,$04,$61
	dc.b	$00,$fe,$d0,$1c,$1a,$11,$82,$60,$00,$53,$85,$6b,$0c,$4a,$45,$6a
	dc.b	$08,$1c,$1a,$11,$97,$60,$00,$56,$45,$51,$cf,$ff,$de,$4f,$ef,$00
	dc.b	$0c,$72,$00,$12,$28,$ff,$d8,$52,$88,$60,$00,$fe,$00,$14,$28,$ff
	dc.b	$e1
	dc.b	'a."Ja',0
	dc.w	$feb0,$d4c0,$1c28,$ffdd,$9c00,$9c04,$6a0c,$7225
	dc.w	$7425,$611a,$60d0,$11a2,$6000,$1c21,$51c8,$fff8
	dc.w	$3804,$67c2,$1187,$6000,$60bc,$1228,$ffe1,$1c28
	dc.w	$ffd9,$6712,$43f0,$6000,$7600,$1628,$ffda,$12c1
	dc.w	$12c1,$51cb,$fffc,$43e8,$ffe2,$1628,$ffdd,$6108
	dc.w	$1202,$2449,$1628,$ffde,$4883,$6006,$1c19,$1181
	dc.w	$6000,$51cb,$fff8,$4e75,$df00
	dc.b	'SNAN',0
	dc.b	$00

;------------------------------------------------------------------------------
; jsr $1854(a5): USING format d0/d1 as a statement, FPU library (BASLIB_4): parses the format into the default USING
; buffer (illegal in 3.05)
;------------------------------------------------------------------------------
rt_using_fpu:
	bsr.s	rt_print_using_end_fpu
	bra.s	using_parse_format_fpu

;------------------------------------------------------------------------------
; jsr $1858(a5): PRINT USING format d0/d1, FPU library (BASLIB_4): parses the format into the PRINT USING buffer for the
; items that follow (illegal in 3.05)
;------------------------------------------------------------------------------
rt_print_using_fpu:
	lea	print_using_buffer(a5),a0
	bsr.s	using_set_buffer
	bra.s	using_parse_format_fpu

;------------------------------------------------------------------------------
; jsr $185c(a5): end of PRINT USING's items, FPU library (BASLIB_4): points the USING buffer back to the default format
; buffer (illegal in 3.05)
;------------------------------------------------------------------------------
rt_print_using_end_fpu:
	lea	using_format_buffer(a5),a0

;------------------------------------------------------------------------------
; Makes a0 the active USING format buffer ($528(a5)).
;------------------------------------------------------------------------------
using_set_buffer:
	move.l	a0,using_buffer_ptr(a5)                     ; active USING buffer
	rts

;------------------------------------------------------------------------------
; End of the format string: stores the sign info d3 (-$24/-$25(a0)) and the digit counts d6/d4
; (-$23(a0)); no '#' at all -> Syntax error; marks the format valid (-$28(a0) = length).
;------------------------------------------------------------------------------
using_parse_end_fpu:
	move.b	d3,-$24(a0)
	swap	d3
	move.b	d3,-$25(a0)
	asl.l	#8,d6
	or.l	d4,d6
	move.l	d6,-$23(a0)
	swap	d6
	tst.w	d6
	beq.w	using_syntax_error
	move.b	d2,-$28(a0)

;------------------------------------------------------------------------------
; Restores d6/a3-a4 and returns from using_parse_format_fpu.
;------------------------------------------------------------------------------
using_parse_exit:
	movem.l	(sp)+,d6/a3-a4
	rts

;------------------------------------------------------------------------------
; Parses the USING format d0/d1 into the buffer a0 (FPU library): text copied to the buffer, layout
; info at negative offsets: '#', ',' '.', '*' fill, '+'/'-' sign, '^^^^' exponent, '_' literal. Empty -> no format.
;------------------------------------------------------------------------------
using_parse_format_fpu:
	movem.l	d6/a3-a4,-(sp)
	sf	-$28(a0)
	tst.w	d1
	beq.s	using_parse_exit
	clr.w	-$27(a0)
	move.b	#$20,-$1f(a0)
	movea.l	d0,a1
	lea	-$1e(a0),a2
	moveq	#0,d2
	moveq	#0,d3
	moveq	#0,d5
	moveq	#0,d6
	moveq	#0,d4

;------------------------------------------------------------------------------
; Format parser loop: next character of the format; at the end -> using_parse_end_fpu.
;------------------------------------------------------------------------------
using_parse_loop:
	subq.w	#1,d1
	bcs.s	using_parse_end_fpu
	move.b	(a1)+,d0
	bsr.s	using_store_char
	dc.w	$b03c,$005f                     ; cmp.b	#$5f,d0
	bne.s	.l0558a
	bsr.s	using_get_char
	subq.b	#1,d2
	bsr.s	using_store_char
	bra.s	using_parse_loop
.l0558a:
	dc.w	$b03c,$002b                     ; cmp.b	#$2b,d0
	beq.s	using_sign_plus
	dc.w	$b03c,$002d                     ; cmp.b	#$2d,d0
	beq.s	using_sign_minus
	dc.w	$b03c,$002a                     ; cmp.b	#$2a,d0
	beq.w	using_fill_star
	dc.w	$b03c,$005e                     ; cmp.b	#$5e,d0
	beq.w	using_exponent_carets
	dc.w	$b03c,$002c                     ; cmp.b	#$2c,d0
	beq.w	using_point_or_comma
	dc.w	$b03c,$002e                     ; cmp.b	#$2e,d0
	beq.w	using_point_or_comma
	dc.w	$b03c,$0023                     ; cmp.b	#$23,d0
	bne.s	using_parse_loop

;------------------------------------------------------------------------------
; '#': counts a digit position (using_count_digit) and continues.
;------------------------------------------------------------------------------
using_parse_digit:
	bsr.s	using_count_digit

;------------------------------------------------------------------------------
; Continues with the next format character.
;------------------------------------------------------------------------------
using_parse_next:
	bra.s	using_parse_loop

;------------------------------------------------------------------------------
; Appends d0 to the format buffer a0 (index d2); more than 255 -> String too long (15).
;------------------------------------------------------------------------------
using_store_char:
	addq.b	#1,d2
	bcs.w	err_string_too_long             ; more than 255 characters
	move.b	d0,0(a0,d2.w)
	rts

;------------------------------------------------------------------------------
; Next format character into d0 (after '_' or '*'); none left -> Syntax error.
;------------------------------------------------------------------------------
using_get_char:
	subq.w	#1,d1
	bcs.s	using_syntax_error
	move.b	(a1)+,d0
	rts

;------------------------------------------------------------------------------
; Records a digit position: stores the buffer index d2 in the position list (a2; full -> Syntax error)
; and counts it in d4/d6.
;------------------------------------------------------------------------------
using_count_digit:
	cmpa.l	a0,a2
	beq.s	using_syntax_error
	move.b	d2,(a2)+
	add.l	d5,d4
	dc.w	$dcbc,$0001,$0000               ; add.l	#$10000,d6
	sub.l	d5,d6
	rts

;------------------------------------------------------------------------------
; Bad USING format: Syntax error (2).
;------------------------------------------------------------------------------
using_syntax_error:
	bra.w	err_syntax

;------------------------------------------------------------------------------
; '-': sign placeholder that shows a blank for positive numbers (d0 = ' ').
;------------------------------------------------------------------------------
using_sign_minus:
	moveq	#32,d0

;------------------------------------------------------------------------------
; '+' (or '-' via using_sign_minus): records the sign character and position in d3 (only one sign,
; else Syntax error); a leading sign before #.,* counts as a digit position.
;------------------------------------------------------------------------------
using_sign_plus:
	move.l	d3,d3
	bne.s	using_syntax_error
	swap	d0
	move.l	d0,d3
	move.l	d6,d6
	bne.s	.l05614
	tst.w	d1
	beq.s	.l05614
	cmpi.b	#$23,(a1)
	beq.s	.l05618
	cmpi.b	#$2e,(a1)
	beq.s	.l05618
	cmpi.b	#$2c,(a1)
	beq.s	.l05618
	cmpi.b	#$2a,(a1)
	beq.s	.l05618
.l05614:
	move.w	d2,d3
	bra.s	using_parse_next
.l05618:
	bsr.s	using_count_digit
	subq.b	#1,d3
	bra.s	using_parse_next

;------------------------------------------------------------------------------
; '*': fill character (only one, else Syntax error); counts a digit position and stores the next
; character as the fill character (-$1f(a0)).
;------------------------------------------------------------------------------
using_fill_star:
	tst.b	-$1f(a0)
	bsr.s	using_count_digit
	bsr.s	using_get_char
	bsr.s	using_store_char
	move.b	d0,-$1f(a0)
	bra.s	using_parse_digit

;------------------------------------------------------------------------------
; '^': counts the run of '^' (exponent places) into -$27(a0); a second exponent or fewer than three -> Syntax error.
;------------------------------------------------------------------------------
using_exponent_carets:
	lea	-$27(a0),a4
	tst.b	(a4)
	bne.s	using_syntax_error
	move.b	d2,(a4)+
	bra.s	.l0563e
.l0563a:
	move.b	(a1)+,d0
	bsr.s	using_store_char
.l0563e:
	addq.b	#1,(a4)
	cmp.b	(a1),d0
	dbne	d1,.l0563a
	beq.w	using_parse_end_fpu
	subq.b	#2,(a4)
	bls.s	using_syntax_error

;------------------------------------------------------------------------------
; Continues with the next format character (long branch).
;------------------------------------------------------------------------------
using_parse_next_2:
	bra.w	using_parse_next

;------------------------------------------------------------------------------
; '.' or ',': decimal point / thousands separator; moves the digits counted so far before it
; (only one point, else Syntax error).
;------------------------------------------------------------------------------
using_point_or_comma:
	tst.w	d4
	beq.s	.l05672
	tst.w	d6
	bne.s	using_syntax_error
	add.l	d5,d6
	cmpa.l	a0,a2
	beq.s	using_syntax_error
	addq.l	#1,a2
.l05662:
	move.b	(a3),d5
	move.b	(a0),(a3)+
	move.b	d5,(a0)
	cmpa.l	a2,a3
	bne.s	.l05662
	add.l	d4,d6
	moveq	#0,d4
	moveq	#0,d5
.l05672:
	cmp.b	d6,d0
	beq.w	using_parse_digit
	moveq	#1,d5
	swap	d5
	move.b	d0,d4
	movea.l	a2,a3
	move.b	d2,(a0)
	bra.s	using_parse_next_2

;------------------------------------------------------------------------------
; jsr $1860(a5): MAT CLEAR, FPU library (BASLIB_4): FPU-number elements a0..a1 set to 0.0 (types >= 2 via rt_mat_clear)
; (illegal in 3.05)
;------------------------------------------------------------------------------
rt_mat_clear_fpu:
	dc.w	$b83c,$0002                     ; cmp.b	#$2,d4
	bcc.w	rt_mat_clear
	dc.w	$f200,$5c0f,$6004,$f218,$6800,$b3c8,$64f8,$4e75

;------------------------------------------------------------------------------
; jsr $1864(a5): MAT a = unit matrix, FPU library (BASLIB_4) (types >= 2 via rt_mat_identity); not square -> ERROR 5
; (illegal in 3.05)
;------------------------------------------------------------------------------
rt_mat_identity_fpu:
	dc.w	$b83c,$0002                     ; cmp.b	#$2,d4
	bcc.w	rt_mat_identity
	movea.l	a0,a3
	addq.w	#1,d0
	addq.w	#1,d1
	cmp.w	d0,d1
	bne.w	err_illegal_function_call
	subq.w	#1,d0
	move.l	d4,-(sp)
	move.w	d0,d4
	move.w	d1,d5
	bsr.w	mat_elem_offset_fpu
	lea	0(a3,d3.l),a1
	move.l	(sp)+,d4
	movem.l	d0-d7/a0-a3,-(sp)
	bsr.w	rt_mat_clear_fpu
	movem.l	(sp)+,d0-d7/a0-a3
	moveq	#1,d4
	move.l	d4,d5
	bsr.w	mat_elem_offset_fpu
	dc.w	$f200,$5c32,$f210,$6800,$d1c3,$51c8,$fff8,$4e75

;------------------------------------------------------------------------------
; jsr $1868(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1868:
	illegal

;------------------------------------------------------------------------------
; jsr $186c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_186c:
	illegal

;------------------------------------------------------------------------------
; jsr $1870(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1870:
	illegal

;------------------------------------------------------------------------------
; jsr $1874(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1874:
	illegal

;------------------------------------------------------------------------------
; jsr $1878(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1878:
	illegal

;------------------------------------------------------------------------------
; jsr $187c(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_187c:
	illegal

;------------------------------------------------------------------------------
; jsr $1880(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1880:
	illegal

;------------------------------------------------------------------------------
; jsr $1884(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1884:
	illegal

;------------------------------------------------------------------------------
; jsr $1888(a5): MAT a = INV(b), FPU library (BASLIB_4): square matrices, Gauss elimination with 68881 numbers; mismatch
; -> ERROR 5
;------------------------------------------------------------------------------
rt_mat_inv_fpu:
	exg	a0,a1
	cmp.l	d0,d1
	bne.w	err_illegal_function_call
	cmp.l	d2,d0
	bne.w	err_illegal_function_call
	cmp.l	d3,d0
	bne.w	err_illegal_function_call
	moveq	#0,d1
	bsr.w	mat_gauss_fpu
	rts

;------------------------------------------------------------------------------
; jsr $188c(a5): DET of a square matrix, FPU library (BASLIB_4); not square -> ERROR 5
;------------------------------------------------------------------------------
rt_det_fpu:
	cmp.l	d0,d1
	bne.w	err_illegal_function_call
	moveq	#1,d1
	dc.w	$f227,$e0fe,$6100,$0008,$f21f,$d07f,$4e75

;------------------------------------------------------------------------------
; DET / MAT INV on the FPU (68881 code kept as data): copies the matrix (mat_copy_to_temp_fpu); d1 = 0
; for the inverse (identity into a1 by rt_mat_identity_fpu); Gaussian elimination with row swaps ($341(a5) sign).
; Not regular -> error.
;------------------------------------------------------------------------------
mat_gauss_fpu:
	sf	mat_det_neg(a5)                        ; determinant sign
	bsr.w	mat_copy_to_temp_fpu
	movem.l	a5-a6,-(sp)
	tst.b	d1
	bne.s	.l0574a
	movem.l	d0-d7/a0-a4,-(sp)
	move.l	d0,d1
	movea.l	a1,a0
	moveq	#0,d4
	bsr.w	rt_mat_identity_fpu
	movem.l	(sp)+,d0-d7/a0-a4
.l0574a:
	movea.l	a3,a5
	movea.l	a1,a3
	moveq	#1,d4
	moveq	#1,d5
	bsr.w	mat_elem_offset_fpu
	dc.w	$96bc,$0000,$000c               ; sub.l	#$c,d3
	move.l	d3,-(sp)
	movea.l	a5,a3
	move.l	a1,-(sp)
	moveq	#0,d7
	movea.l	a3,a4
	movea.l	a3,a2
	moveq	#1,d4
	move.l	d4,d5
	bsr.w	mat_elem_offset_fpu
	move.l	d3,d2
	dc.w	$94bc,$0000,$000c               ; sub.l	#$c,d2
	tst.l	d1
	bne.s	.l057ea
	dc.w	$f214,$4880,$f23c,$48b8,$3fff,$0000,$8000,$0000
	dc.w	$0000,$0000,$f281,$0058,$f200,$043a,$f28e,$003c
	dc.w	$48e7,$0108,$5287,$b087,$6b00,$0118,$d9c2,$f214
	dc.w	$4880,$f200,$043a,$f28e,$0004,$60e8,$2807,$4cdf
	dc.w	$1080,$6100,$479c,$4a81,$6610,$48e7,$2010,$266f
	dc.w	$0008,$6100,$478c,$4cdf,$0804,$2f0b,$264a,$6100
	dc.w	$4748,$4a81,$6606,$2649,$6100,$473e,$265f
.l057ea:
	moveq	#0,d6
	movea.l	(sp),a5
	dc.w	$f214,$4980,$f200,$0c3a,$f28e,$003c,$48e7,$0108
	dc.w	$5287,$b087,$6b00,$00ba,$d9c2,$f214,$4980,$f200
	dc.w	$0c3a,$f28e,$0004,$60e8,$2807,$4cdf,$1080,$6100
	dc.w	$473e,$4a81,$6610,$48e7,$2010,$266f,$0008,$6100
	dc.w	$472e,$4cdf,$0804,$204b,$2807,$e58c,$2f04,$d897
	dc.w	$d89f,$d1c4,$be86,$6732,$4a81,$6704,$be86,$6a2a
	dc.w	$f210,$4800,$f200,$0c20,$f200,$0100,$48e7,$0018
	dc.w	$264a,$2848,$99c4,$6100,$006c,$4a81,$6608
	dc.b	'(M&Ia',0
	dc.w	$0060,$4cdf,$1800,$dbef,$0004,$d1c2,$5286,$b086
	dc.w	$6abe,$d3ef,$0004,$d5c2,$d9c3,$5287,$b087,$6a00
	dc.w	$fee6,$4a81,$671e,$284b,$f200,$5c32,$f214,$4823
	dc.w	$d9c3,$51c8,$fff8,$4bfa,$09de,$4a2d,$037f,$6704
	dc.w	$f200,$001a,$508f,$4cdf,$6000,$4e75,$defc,$0010
	dc.w	$4cdf,$6000,$4a81,$6700,$4d0a,$f200,$5c0f,$4e75
	dc.w	$48e7,$8018,$f21b,$4800,$f200,$0823,$f214,$4880
	dc.w	$f200,$00a8,$f21c,$6880,$51c8,$ffea,$4cdf,$1801
	dc.w	$4e75

;------------------------------------------------------------------------------
; jsr $1890(a5): VAL of the string d0/d1, FPU library (BASLIB_4): result as a 68881 number
;------------------------------------------------------------------------------
rt_val_fpu:
	movem.l	d2-d7/a0-a1,-(sp)
	movea.l	d0,a0
	lea	0(a0,d1.w),a1
.l058fe:
	move.b	(a0)+,d2
	dc.w	$b43c,$0020                     ; cmp.b	#$20,d2
	beq.s	.l058fe
	dc.w	$b43c,$0009                     ; cmp.b	#$9,d2
	beq.s	.l058fe
	subq.l	#1,a0
	bsr.w	val_parse_number_fpu
	movem.l	(sp)+,d2-d7/a0-a1
	rts

;------------------------------------------------------------------------------
; VAL (FPU): d0 = character at a0 (0 at the end a1), upper-cased; d1 = d0 - '0'; compares d1 with the radix d2.
;------------------------------------------------------------------------------
val_peek_digit:
	moveq	#0,d0
	cmpa.l	a1,a0
	bcc.s	.l0592e
	move.b	(a0),d0
	moveq	#-97,d1
	add.b	d0,d1
	dc.w	$b23c,$001a                     ; cmp.b	#$1a,d1
	bcc.s	.l0592e
	dc.w	$903c,$0020                     ; sub.b	#$20,d0
.l0592e:
	moveq	#0,d1
	move.b	d0,d1
	dc.w	$923c,$0030                     ; sub.b	#$30,d1
	cmp.b	d2,d1
	rts

;------------------------------------------------------------------------------
; VAL (FPU): when d6 = 0 reads an optional sign: '+' -> d6 = 1, '-' -> d6 = -1 (skipped), else d6 = 0.
;------------------------------------------------------------------------------
val_parse_sign:
	tst.w	d6
	bne.s	.l05952
	moveq	#1,d6
	bsr.s	val_peek_digit
	dc.w	$903c,$002b                     ; sub.b	#$2b,d0
	beq.s	.l05950
	moveq	#0,d6
	subq.b	#2,d0
	bne.s	.l05952
	moveq	#-1,d6
.l05950:
	addq.l	#1,a0
.l05952:
	rts

;------------------------------------------------------------------------------
; VAL (FPU): number at a0: prefixes $ (hex), % (binary), &H &O &B &D; integers accumulate into d4
; (overflow -> error 6) and go to fp0; decimal numbers go to val_parse_decimal_fpu.
;------------------------------------------------------------------------------
val_parse_number_fpu:
	moveq	#10,d2
	moveq	#0,d6
	bsr.w	val_parse_sign
	bsr.w	val_peek_digit
	moveq	#4,d5
	moveq	#16,d7
	dc.w	$903c,$0024                     ; sub.b	#$24,d0
	beq.s	.l05996
	moveq	#1,d5
	moveq	#2,d7
	subq.b	#1,d0
	beq.s	.l05996
	subq.b	#1,d0
	bne.s	val_parse_decimal_fpu
	addq.l	#1,a0
	bsr.w	val_peek_digit
	dc.w	$903c,$0042                     ; sub.b	#$42,d0
	beq.s	.l05996
	subq.b	#2,d0
	beq.s	val_skip_prefix_decimal
	moveq	#4,d5
	moveq	#16,d7
	subq.b	#4,d0
	beq.s	.l05996
	moveq	#3,d5
	moveq	#8,d7
	subq.b	#7,d0
	bne.s	.l05998
.l05996:
	addq.l	#1,a0
.l05998:
	bsr.w	val_parse_sign
	moveq	#0,d4
	moveq	#-1,d3
	lsr.l	d5,d3
	not.l	d3
	bra.s	.l059b4
.l059a6:
	addq.l	#1,a0
	move.l	d4,d0
	and.l	d3,d0
	bne.w	err_overflow
	asl.l	d5,d4
	or.b	d1,d4
.l059b4:
	bsr.w	val_peek_digit
	bcs.s	.l059c0
	subq.b	#7,d1
	cmp.b	d2,d1
	bcs.s	.l059c4
.l059c0:
	cmp.b	d7,d1
	bcs.s	.l059a6
.l059c4:
	tst.w	d6
	bpl.s	val_int_to_fp0
	neg.l	d4
	tst.l	d4
	bgt.w	err_overflow

; fmove.l d4,fp0 and return (code kept as data).
val_int_to_fp0:
	dc.w	$f204,$4000,$4e75               ; fmove.l d4,fp0

;------------------------------------------------------------------------------
; &D: skips the prefix letter and parses a decimal number.
;------------------------------------------------------------------------------
val_skip_prefix_decimal:
	addq.l	#1,a0

;------------------------------------------------------------------------------
; VAL (FPU): decimal mantissa, point and exponent E/D accumulated in fp0/fp1 (68881 code kept as
; data), scaled by powers of ten from the FPU constant ROM.
;------------------------------------------------------------------------------
val_parse_decimal_fpu:
	bsr.w	val_parse_sign
	dc.w	$f227,$6880,$f200,$5c0f,$f200,$5cb3,$782e,$7a00
	dc.w	$7e00,$600c,$5288,$f200,$0423,$f201,$4022,$9e85
	dc.w	$6100,$ff1a,$65ee,$b004,$6608,$7830,$7a01,$5288
	dc.w	$60ee,$4a46,$6a04,$f200,$001a,$7a00,$903c,$0044
	dc.w	$5500,$6430,$5288,$7c00,$6100,$ff14,$7800,$5344
	dc.w	$6010,$5288,$cac2,$7200,$1200,$da81,$ba84,$6302
	dc.w	$2a04,$6100,$fed8,$903c,$0030,$b002,$65e4,$4a46
	dc.w	$6a02,$4485,$de85,$43fa,$0072,$6a08,$4487,$d3fc
	dc.w	$0000,$0006,$283c,$0000,$1000,$f200,$5cbf,$6152
	dc.w	$f200,$5cbe,$614c,$f200,$5cbd,$6146,$f200,$5cbc
	dc.w	$6140,$f200,$5cbb,$613a,$f200,$5cba,$6134,$f200
	dc.w	$5cb9,$612e,$f200,$5cb8,$6128,$f200,$5cb7,$6122
	dc.w	$f200,$5cb6,$611c,$f200,$5cb5,$6116,$f200,$5cb4
	dc.w	$6110,$f200,$5cb3,$610a,$f21f,$4880,$4e75,$9e84
	dc.w	$4e91,$be84,$64f8,$e28c,$4e75,$f200,$0423,$4e75
	dc.w	$f200,$0420,$4e75

;------------------------------------------------------------------------------
; jsr $1894(a5): RND(d0), FPU library (BASLIB_4)
;------------------------------------------------------------------------------
rt_rnd_fpu:
	move.l	d0,d0
	beq.s	rnd_fpu_last
	subq.l	#1,d0
	beq.s	random_fpu
	addq.l	#1,d0
	move.l	d0,-(sp)
	bsr.s	random_fpu
	dc.w	$f21f,$4023,$f200,$0003,$6024

; RND(0) on the FPU: fmove.x $c4(a5),fp0 (the last random number) and return (code kept as data).
rnd_fpu_last:
	dc.w	$f22d,$4800,$00e4,$4e75         ; fmove.x $c4(a5),fp0

;------------------------------------------------------------------------------
; XBIOS Random -> fp0 = random / 2^24 in [0,1), stored as the last RND value ($c4(a5), extended).
;------------------------------------------------------------------------------
random_fpu:
	movem.l	d1-d2/a0-a2,-(sp)
	move.w	#$11,-(sp)
	trap	#14                             ; Random
	addq.l	#2,sp
	dc.w	$f200,$4000,$f23c,$4020,$0100,$0000,$4cdf,$0706
	dc.w	$f22d,$6800,$00e4,$4e75

;------------------------------------------------------------------------------
; jsr $1898(a5): MKD$ of an FPU number, FPU library (BASLIB_4): 10-byte temporary string
;------------------------------------------------------------------------------
rt_mkd_fpu:
	move.l	a0,-(sp)
	dc.w	$f227,$6800,$301f,$e358,$907c,$7ffc,$3e80,$720a
	dc.w	$6100,$02c2,$30df,$20df,$20df,$205f,$4e75

;------------------------------------------------------------------------------
; jsr $189c(a5): MKS$ of an FPU number, FPU library (BASLIB_4): 6-byte temporary string
;------------------------------------------------------------------------------
rt_mks_fpu:
	move.l	a0,-(sp)
	dc.w	$f227,$6800,$301f,$e358,$907c,$7ffc,$3e80,$7206
	dc.w	$6100,$02a2,$30df,$20df,$588f,$205f,$4e75

;------------------------------------------------------------------------------
; jsr $18a0(a5): CVD, FPU library (BASLIB_4): FPU number from the first 10 bytes of the string d0/d1; too short -> ERROR
; 5
;------------------------------------------------------------------------------
rt_cvd_fpu:
	dc.w	$b27c,$000a                     ; cmp.w	#$a,d1
	bcs.s	error_cv_too_short_fpu
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.w	-(a5),d1
	dc.w	$d27c,$7ffc                     ; add.w	#$7ffc,d1
	ror.w	#1,d1
	move.w	d1,(a5)+
	clr.w	(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	movea.l	d0,a0
	dc.w	$f225,$4800,$4e75

;------------------------------------------------------------------------------
; CVD/CVS (FPU): the string is too short -> Illegal function call (5).
;------------------------------------------------------------------------------
error_cv_too_short_fpu:
	bra.w	err_illegal_function_call

;------------------------------------------------------------------------------
; jsr $18a4(a5): CVS, FPU library (BASLIB_4): FPU number from the first 6 bytes of the string d0/d1; too short -> ERROR
; 5
;------------------------------------------------------------------------------
rt_cvs_fpu:
	subq.w	#6,d1
	bcs.s	error_cv_too_short_fpu
	exg	d0,a0
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.w	-(a5),d1
	dc.w	$d27c,$7ffc                     ; add.w	#$7ffc,d1
	ror.w	#1,d1
	move.w	d1,(a5)+
	clr.w	(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	move.b	(a0)+,(a5)+
	clr.l	(a5)+
	movea.l	d0,a0
	dc.w	$f225,$4800,$4e75

;------------------------------------------------------------------------------
; jsr $18a8(a5): FACT (n!) of d0, FPU library (BASLIB_4); negative -> ERROR 5
;------------------------------------------------------------------------------
rt_fact_fpu:
	move.l	d0,-(sp)
	dc.w	$f227,$e006,$f200,$6000,$2000,$6b00,$0548,$f200
	dc.w	$5c32,$f200,$5cb2,$f200,$5d32,$b0bc,$0000,$06dc
	dc.w	$650e,$303c,$06dc,$6008,$f200,$0423,$f200,$08a2
	dc.w	$51c8,$fff6,$f21f,$d060,$201f,$4e75

; jsr $18ac(a5): MAT a = a * x, FPU library (BASLIB_4): multiplies every element by the number in fp0
rt_mat_scalar_mul_fpu:
	dc.w	$f227,$6880,$f200,$0080,$2648,$7a00,$7801,$6100
	dc.w	$433e,$48e7,$8010,$f213,$4800,$f200,$0423,$f21b
	dc.w	$6800,$51c8,$fff2,$4cdf,$0801,$d7c3,$51c9,$ffe4
	dc.w	$f21f,$4880,$4e75

;------------------------------------------------------------------------------
; jsr $18b0(a5): MAT a = b * c (matrix product), FPU library (BASLIB_4); mismatched dimensions -> ERROR 5
;------------------------------------------------------------------------------
rt_mat_mul_fpu:
	cmp.w	d3,d4
	bne.w	err_illegal_function_call
	cmp.w	d5,d1
	bne.w	err_illegal_function_call
	cmp.w	d2,d0
	bne.w	err_illegal_function_call
	move.l	a0,input_prompt_flag(a5)
	move.l	a1,mat_inverse(a5)
	move.l	a2,$d2(a5)
	movem.l	d3-d5,-(sp)
	moveq	#0,d5
	moveq	#1,d4
	movea.l	input_prompt_flag(a5),a3
	bsr.w	mat_elem_offset_fpu
	move.l	d3,d2
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_elem_offset_fpu
	move.l	d3,4(sp)
	movea.l	$d2(a5),a3
	bsr.w	mat_elem_offset_fpu
	move.l	d3,8(sp)
	movem.l	(sp)+,d3-d5
	movem.l	d1/a0-a2,-(sp)
	dc.w	$f200,$5c0f,$48e7,$1060,$f211,$4880,$f21a,$48a3
	dc.w	$f200,$0422,$d3c4,$51cb,$fff0,$4cdf,$0608,$f210
	dc.w	$6800,$d1c2,$d5c5,$51c9,$ffd8,$4cdf,$0702,$d0fc
	dc.w	$000c,$d2fc,$000c,$51c8,$ffc4,$4e75

; jsr $18b4(a5): MAT a = a + x, FPU library (BASLIB_4): adds the number in fp0 to every element
rt_mat_scalar_add_fpu:
	dc.w	$f227,$6880,$f200,$0080,$2648,$7a00,$7801,$6100
	dc.w	$427c,$48e7,$8010,$f213,$4800,$f200,$0422,$f21b
	dc.w	$6800,$51c8,$fff2,$4cdf,$0801,$d7c3,$51c9,$ffe4
	dc.w	$f21f,$4880,$4e75

;------------------------------------------------------------------------------
; jsr $18b8(a5): MAT entry not implemented in the FPU library (illegal)
;------------------------------------------------------------------------------
rt_unused_18b8:
	illegal

;------------------------------------------------------------------------------
; jsr $18bc(a5): MAT entry not implemented in the FPU library (illegal)
;------------------------------------------------------------------------------
rt_unused_18bc:
	illegal

;------------------------------------------------------------------------------
; jsr $18c0(a5): MAT a = b * INV(c), FPU library (BASLIB_4): inverts a copy of c (rt_mat_inv_fpu), then the product
; (rt_mat_mul_fpu)
;------------------------------------------------------------------------------
rt_mat_div_fpu:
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
	movea.l	a2,a0
	move.l	d4,d0
	bsr.w	mat_copy_to_temp_fpu
	move.l	mat_type(a5),d4
	move.l	a3,$24(sp)
	movea.l	a3,a0
	movea.l	a3,a1
	movem.l	$10(sp),d0-d1
	movem.l	$10(sp),d2-d3
	bsr.w	rt_mat_inv_fpu
	movem.l	(sp)+,d0-d5/a0-a3
	movea.l	a3,a2
	movem.l	(sp)+,d7/a3-a4
	bra.w	rt_mat_mul_fpu

;------------------------------------------------------------------------------
; jsr $18c4(a5): power (^), FPU library (BASLIB_4), with the 68881
;------------------------------------------------------------------------------
rt_pow_fpu:
	move.l	d0,-(sp)
	moveq	#0,d0
	dc.w	$f23c,$4838,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$f281,$004e,$f240,$0012,$4a00,$6704,$614a,$6044
	dc.w	$f227,$6880,$f200,$0481,$f217,$48b8,$f28e,$0394
	dc.w	$f23c,$58a6,$00ff,$f217,$6880,$f200,$0481,$f217
	dc.w	$48b8,$f240,$000e,$f21f,$4880,$f23c,$58a6,$0001
	dc.w	$f200,$001a,$6112,$4a00,$670a,$f200,$001a,$6004
	dc.w	$f200,$5c0f,$201f,$4e75,$f200,$0014,$f200,$0423
	dc.w	$f200,$0010,$4e75

;------------------------------------------------------------------------------
; jsr $18c8(a5): sets the FPU flag $792(a5) so the BASLIB_4 routines use the 68881 paths
;------------------------------------------------------------------------------
rt_fpu_on:
	st	fpu_mode(a5)
	rts

;------------------------------------------------------------------------------
; jsr $18cc(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18cc:
	bra.w	super_enter

;------------------------------------------------------------------------------
; jsr $18d0(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18d0:
	bra.w	super_leave

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $18d4(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18d4:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $18d8(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18d8:
	illegal

;------------------------------------------------------------------------------
; jsr $185c(a5): not implemented in this library (ILLEGAL).
; jsr $18dc(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18dc:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $18e0(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18e0:
	illegal

;------------------------------------------------------------------------------
; Not present in this library (ILLEGAL).
; jsr $18e4(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18e4:
	illegal

;------------------------------------------------------------------------------
; jsr $1868(a5): not implemented in this library (ILLEGAL).
; jsr $18e8(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18e8:
	illegal

;------------------------------------------------------------------------------
; jsr $186c(a5): not implemented in this library (ILLEGAL).
; jsr $18ec(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18ec:
	illegal

;------------------------------------------------------------------------------
; jsr $1870(a5): not implemented in this library (ILLEGAL).
; jsr $18f0(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18f0:
	illegal

;------------------------------------------------------------------------------
; jsr $1874(a5): not implemented in this library (ILLEGAL).
; jsr $18f4(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18f4:
	illegal

;------------------------------------------------------------------------------
; jsr $1878(a5): not implemented in this library (ILLEGAL).
; jsr $18f8(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18f8:
	illegal

;------------------------------------------------------------------------------
; jsr $187c(a5): not implemented in this library (ILLEGAL).
; jsr $18fc(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_18fc:
	illegal

;------------------------------------------------------------------------------
; jsr $1880(a5): not implemented in this library (ILLEGAL).
; jsr $1900(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1900:
	illegal

;------------------------------------------------------------------------------
; jsr $1884(a5): not implemented in this library (ILLEGAL).
; jsr $1904(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1904:
	illegal

;------------------------------------------------------------------------------
; Allocates d1.l bytes (rounded up to even) of string-temporary space below $68(a5).
; Collects garbage (mod_173) when it would cross $60(a5); Out of memory (7) if still too small.
; Out: d0 = a0 = the block's address; $68(a5) updated.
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
	beq.s	.l05dfa
	subq.l	#1,a0
.l05dfa:
	cmpa.l	string_heap_top(a5),a0
	bcc.s	.l05e0a
	bsr.s	str_garbage_collect
	cmpa.l	string_heap_top(a5),a0
	bcs.w	err_out_of_memory
.l05e0a:
	move.l	a0,temp_string_ptr(a5)
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; String garbage collection: walks the string heap from $8a(a5) to $60(a5) (blocks of
; length.w, back-pointer.l, data) and compacts the live ones (back pointer still points at the block),
; updating their owners. Sets $60(a5) to the new end. Saves all registers.
;------------------------------------------------------------------------------
str_garbage_collect:
	movem.l	d0-d3/a0-a2,-(sp)
	move.l	#$7fffffff,d3
	movea.l	string_heap_ptr_2(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l05e66
.l05e2a:
	move.w	(a0)+,d0
	move.l	(a0)+,d2
	and.l	d3,d2                           ; bit 31 of the back pointer is a flag
	movea.l	d2,a2
	cmpa.l	(a2),a0
	bne.s	.l05e64
	move.w	d0,(a1)+
	move.l	-$4(a0),d2
	move.l	d2,(a1)+
	move.l	a1,(a2)
	lsr.w	#2,d0
	bcc.s	.l05e46
	move.w	(a0)+,(a1)+
.l05e46:
	lsr.w	#1,d0
	bcc.s	.l05e4c
	move.l	(a0)+,(a1)+
.l05e4c:
	lsr.w	#1,d0
	bcs.s	.l05e56
	bra.s	.l05e5a
.l05e52:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l05e56:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l05e5a:
	dbra	d0,.l05e52
	cmpa.l	d1,a0
	bcs.s	.l05e2a
	bra.s	.l05e6a
.l05e64:
	adda.l	d0,a0
.l05e66:
	cmpa.l	d1,a0
	bcs.s	.l05e2a
.l05e6a:
	move.l	a1,string_heap_top(a5)
	movem.l	(sp)+,d0-d3/a0-a2
	rts

;------------------------------------------------------------------------------
; Calls GEMDOS (rt_bios) with the parameters on the stack and checks the count returned
; against the requested one (4(sp)): TOS error -> mod_182, short count -> Disk full (61).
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
	beq.s	.l05eb6
	movem.w	clip_rect(a5),d2-d5
	movem.w	d2-d5,-(sp)
	movem.l	d0-d1,-(sp)
	bsr.w	rt_clip_off
	movem.l	(sp)+,d0-d1
.l05eb6:
	move.b	d1,clip_on(a5)
	tst.b	cursor_on(a5)
	beq.s	.l05ed6
	move.b	cursor_on(a5),d1
	movem.l	d0-d1,-(sp)
	moveq	#102,d0                         ; ESC f: cursor off
	bsr.w	print_esc
	movem.l	(sp)+,d0-d1
	move.b	d1,cursor_on(a5)
.l05ed6:
	sf	d5
	move.l	d0,d4
	lea	screen_buffers(a5),a3
	lsl.w	#2,d0
	adda.w	d0,a3
	tst.l	(a3)
	bne.s	.l05f1e
	tst.b	screen_cmd_flag(a5)
	beq.s	.l05f1e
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
.l05f1e:
	cmp.w	screen_current(a5),d4
	beq.w	.l05fe6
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
	lea	$9e2(a5),a0
	move.w	screen_width(a5),d0
	move.w	d0,(a0)+
	move.w	screen_height(a5),(a0)+
	dc.w	$d07c,$000f                     ; add.w	#$f,d0
	lsr.w	#4,d0
	move.w	d0,(a0)+
	clr.w	(a0)+
	move.w	screen_planes(a5),(a0)+
	move.w	screen_current(a5),d0
	lea	screen_buffers(a5),a3
	lsl.w	#2,d0
	adda.w	d0,a3
	tst.l	(a3)
	beq.s	.l05fa2
.l05f70:
	move.l	(a3),mfdb_memory(a5)
	move.l	#$6d0004,vdi_contrl(a5)               ; vro_cpyfm (109), 4 ptsin, 1 intin (mode 3 = replace)
	move.w	#$1,$418(a5)
	move.w	#$3,vdi_intin(a5)
	lea	mfdb_screen(a5),a0
	move.l	a0,$420(a5)
	lea	mfdb_memory(a5),a0
	move.l	a0,$424(a5)
	bsr.w	vdi_call
	dc.w	$ba3c,$0001                     ; cmp.b	#$1,d5
	beq.s	.l05fe6
.l05fa2:
	lea	screen_buffers(a5),a3
	move.w	d4,screen_current(a5)
	lsl.w	#2,d4
	adda.w	d4,a3
	tst.l	(a3)
	beq.s	.l05fe6
	tst.b	d5
	beq.s	.l05fba
	moveq	#1,d5
	bra.s	.l05f70
.l05fba:
	move.l	(a3),mfdb_memory(a5)
	move.l	#$6d0004,vdi_contrl(a5)
	move.w	#$1,$418(a5)
	move.w	#$3,vdi_intin(a5)
	lea	mfdb_memory(a5),a0
	move.l	a0,$420(a5)
	lea	mfdb_screen(a5),a0
	move.l	a0,$424(a5)
	bsr.w	vdi_call
.l05fe6:
	tst.b	cursor_on(a5)
	beq.s	.l05ff2
	moveq	#101,d0                         ; ESC e: cursor on
	bsr.w	print_esc
.l05ff2:
	move.b	clip_on(a5),d0
	tst.b	d0
	beq.s	.l06006
	movem.w	(sp)+,d2-d5
	move.l	d0,-(sp)
	bsr.w	rt_clip_set
	move.l	(sp)+,d0
.l06006:
	move.b	d0,clip_on(a5)
	move.w	(sp)+,vdi_handle(a5)
	movem.l	(sp)+,d1-d7/a0-a5
	rts

;------------------------------------------------------------------------------
; Moves the string heap ($8a(a5)..$60(a5)) by d4 bytes (d4 may be negative): moves the data from
; a4 up to $60(a5) and corrects back pointers and the owners of blocks at or above a4.
; Used by DIM to make room. Collects garbage / Out of memory (7) when needed.
;------------------------------------------------------------------------------
heap_shift:
	tst.l	d4
	bne.s	.l0601a
	rts
.l0601a:
	movem.l	d0-d3/a0-a2,-(sp)
	movea.l	temp_string_ptr(a5),a0
	suba.l	d4,a0
	cmpa.l	string_heap_top(a5),a0
	bcc.s	.l06036
	bsr.w	str_garbage_collect
	cmpa.l	string_heap_top(a5),a0
	bcs.w	err_out_of_memory
.l06036:
	movea.l	string_heap_ptr_2(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	string_heap_top(a5),d1
	bra.s	.l06062
.l06044:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bclr	#$1f,d3
	movea.l	d3,a2
	cmpa.l	(a2),a0
	bne.s	.l06060
	add.l	d4,(a2)
	cmpa.l	d1,a2
	bcc.s	.l06060
	cmpa.l	a4,a2
	bcs.s	.l06060
	add.l	d4,-$4(a0)
.l06060:
	adda.l	d0,a0
.l06062:
	cmpa.l	d1,a0
	bcs.s	.l06044
	add.l	d4,string_heap_top(a5)
	add.l	d4,string_heap_ptr_2(a5)
	tst.l	d4
	bmi.s	.l060a8
	movea.l	d1,a0
	movea.l	d1,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l06082
	move.w	-(a0),-(a1)
.l06082:
	lsr.l	#1,d0
	bcc.s	.l06088
	move.l	-(a0),-(a1)
.l06088:
	lsr.l	#1,d0
	bcs.s	.l06094
	bra.s	.l06098
.l0608e:
	swap	d0
.l06090:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l06094:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l06098:
	dbra	d0,.l06090
	swap	d0
	dbra	d0,.l0608e
	movem.l	(sp)+,d0-d3/a0-a2
	rts
.l060a8:
	movea.l	a4,a0
	movea.l	a4,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l060b8
	move.w	(a0)+,(a1)+
.l060b8:
	lsr.l	#1,d0
	bcc.s	.l060be
	move.l	(a0)+,(a1)+
.l060be:
	lsr.l	#1,d0
	bcs.s	.l060ca
	bra.s	.l060ce
.l060c4:
	swap	d0
.l060c6:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l060ca:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l060ce:
	dbra	d0,.l060c6
	swap	d0
	dbra	d0,.l060c4
	movem.l	(sp)+,d0-d3/a0-a2
	rts

;------------------------------------------------------------------------------
; Raises TOS error #nn (error 57) for the negative GEMDOS/BIOS code in d0.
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
;------------------------------------------------------------------------------
err_overflow:
	moveq	#6,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 44: Out of memory or odd MALLOCation.
;------------------------------------------------------------------------------
err_malloc:
	moveq	#44,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 7: Out of memory (resets sp from $7c(a5) first).
;------------------------------------------------------------------------------
err_out_of_memory:
	movea.l	stack_top(a5),sp
	moveq	#7,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 56: File not open.
;------------------------------------------------------------------------------
err_file_not_open:
	moveq	#56,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 54: Bad file mode.
;------------------------------------------------------------------------------
err_bad_file_mode:
	moveq	#54,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 61: Disk full.
;------------------------------------------------------------------------------
err_disk_full:
	moveq	#61,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 5: Illegal function call.
;------------------------------------------------------------------------------
err_illegal_function_call:
	moveq	#5,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 11: Division by zero.
;------------------------------------------------------------------------------
err_division_by_zero:
	moveq	#11,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 15: String too long.
;------------------------------------------------------------------------------
err_string_too_long:
	moveq	#15,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 55: File already open.
;------------------------------------------------------------------------------
err_file_already_open:
	moveq	#55,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; Raises error 2: Syntax error.
;------------------------------------------------------------------------------
err_syntax:
	moveq	#2,d0
	move.w	sr,d1
	movea.l	sp,a0
	ori.w	#$700,sr
	dc.w	$f327,$2e48,$46c1

;------------------------------------------------------------------------------
; Raises the error d0 (bra rt_error); target of the err_xxx routines and the exception handlers.
;------------------------------------------------------------------------------
raise_error:
	bra.w	rt_error

;------------------------------------------------------------------------------
; Long branch to print_esc (used by edit_line to send ESC sequences), followed by the exception
; handlers (moveq #n,d0; bra) kept as data.
;------------------------------------------------------------------------------
print_esc_far:
	bra.w	print_esc
	dc.w	$704c,$60e6,$704d,$60e2,$704e,$60de,$704f,$60da
	dc.w	$7050,$60d6,$7051,$60d2,$7052,$60ce,$7022,$60d8
	dc.w	$7023,$60d4,$7024,$60d0
	dc.b	'XBRAOMBA'

; XBRA old-vector field of the zero-divide handler (the previous $14 vector, after 'XBRAOMBA'); restored by
; restore_exception_vectors.
xbra_old_divzero_vector:
	dc.w	$0000,$0000

; The zero-divide handler and further exception handlers (moveq #n,d0; bra raise_error) plus the FPU exception
; handler, kept as data.
exception_handlers_2:
	dc.w	$7025,$60c0,$7026,$60bc,$7027,$60b8,$7029,$60b4
	dc.w	$2f3a,$008e
	dc.b	'Nu/:',0
	dc.b	$8c,$4e,$75,$70,$48,$60,$a4,$70,$49,$60,$a0,$70,$4a,$60,$9c,$70
	dc.b	$4b,$60,$98,$48,$e7,$80,$81,$40,$e7,$2f,$00,$20,$6f,$00,$0a,$70
	dc.b	$c0,$c0,$50,$b0,$7c,$40,$c0,$67,$06,$70,$28,$60,$00,$ff,$7e,$2f
	dc.b	$7a,$00,$4e,$00,$0a,$46,$df,$4c,$df,$01,$01,$4e,$75

; 14 word offsets of the exception handlers for the vectors $08-$3c, turned into addresses by
; offsets_to_addresses at start-up (skipped with option bit 0 of $da4(a5)).
exception_handler_offsets:
	dc.w	$ff92,$ff94,$ff96,$ffa4,$ffa6,$ffa8,$ffca,$ffa8
	dc.w	$ffaa,$ffae,$ffb2,$ffb4,$ffb6,$ffb8

; 7 word offsets of the FPU exception handlers for the vectors $c0-$d8 (offsets_to_addresses).
fpu_exception_handler_offsets:
	dc.w	$ff5a,$ff5c,$ff5e,$ff60,$ff62,$ff64,$ff66

; The exception vectors $08-$3c (14 longs) and the FPU vectors $c0-$d8 (7 longs) saved by the start-up and
; restored by restore_exception_vectors.
saved_exception_vectors:
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000

; Empty 10-byte block whose address the start-up stores at $24(a5) (null_block of BASLIB35). Note: in 5.08 it lies
; inside saved_exception_vectors, so the saved FPU vectors $d4/$d8 overwrite part of it.
null_block:
	dc.w	$0000,$0000,$0000,$0000,$0000

; Byte flag polled by edit_wait_key: when set it is cleared and the input ends with -3.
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
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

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

jt_1888:
	bra.w	rt_mat_inv_fpu                  ; $1888(a5): MAT a = INV(b), FPU library (BASLIB_4): square matrices,
                                                ;   Gauss elimination with 68881 numbers; mismatch -> ERROR 5

jt_188c:
	bra.w	rt_det_fpu                      ; $188c(a5): DET of a square matrix, FPU library (BASLIB_4); not square
                                                ;   -> ERROR 5

jt_1890:
	bra.w	rt_val_fpu                      ; $1890(a5): VAL of the string d0/d1, FPU library (BASLIB_4): result as
                                                ;   a 68881 number

jt_1894:
	bra.w	rt_rnd_fpu                      ; $1894(a5): RND(d0), FPU library (BASLIB_4)

jt_1898:
	bra.w	rt_mkd_fpu                      ; $1898(a5): MKD$ of an FPU number, FPU library (BASLIB_4): 10-byte
                                                ;   temporary string

jt_189c:
	bra.w	rt_mks_fpu                      ; $189c(a5): MKS$ of an FPU number, FPU library (BASLIB_4): 6-byte
                                                ;   temporary string

jt_18a0:
	bra.w	rt_cvd_fpu                      ; $18a0(a5): CVD, FPU library (BASLIB_4): FPU number from the first 10
                                                ;   bytes of the string d0/d1; too short -> ERROR 5

jt_18a4:
	bra.w	rt_cvs_fpu                      ; $18a4(a5): CVS, FPU library (BASLIB_4): FPU number from the first 6
                                                ;   bytes of the string d0/d1; too short -> ERROR 5

jt_18a8:
	bra.w	rt_fact_fpu                     ; $18a8(a5): FACT (n!) of d0, FPU library (BASLIB_4); negative -> ERROR
                                                ;   5

jt_18ac:
	bra.w	rt_mat_scalar_mul_fpu           ; $18ac(a5): MAT a = a * x, FPU library (BASLIB_4): multiplies every
                                                ;   element by the number in fp0

jt_18b0:
	bra.w	rt_mat_mul_fpu                  ; $18b0(a5): MAT a = b * c (matrix product), FPU library (BASLIB_4);
                                                ;   mismatched dimensions -> ERROR 5

jt_18b4:
	bra.w	rt_mat_scalar_add_fpu           ; $18b4(a5): MAT a = a + x, FPU library (BASLIB_4): adds the number in
                                                ;   fp0 to every element

jt_18b8:
	bra.w	rt_unused_18b8                  ; $18b8(a5): MAT entry not implemented in the FPU library (illegal)

jt_18bc:
	bra.w	rt_unused_18bc                  ; $18bc(a5): MAT entry not implemented in the FPU library (illegal)

jt_18c0:
	bra.w	rt_mat_div_fpu                  ; $18c0(a5): MAT a = b * INV(c), FPU library (BASLIB_4): inverts a copy
                                                ;   of c (rt_mat_inv_fpu), then the product (rt_mat_mul_fpu)

jt_18c4:
	bra.w	rt_pow_fpu                      ; $18c4(a5): power (^), FPU library (BASLIB_4), with the 68881

jt_18c8:
	bra.w	rt_fpu_on                       ; $18c8(a5): sets the FPU flag $792(a5) so the BASLIB_4 routines use the
                                                ;   68881 paths

jt_18cc:
	bra.w	rt_unused_18cc                  ; $18cc(a5): unused jump-table entry (illegal)

jt_18d0:
	bra.w	rt_unused_18d0                  ; $18d0(a5): unused jump-table entry (illegal)

jt_18d4:
	bra.w	rt_unused_18d4                  ; $18d4(a5): unused jump-table entry (illegal)

jt_18d8:
	bra.w	rt_unused_18d8                  ; $18d8(a5): unused jump-table entry (illegal)

jt_18dc:
	bra.w	rt_unused_18dc                  ; $18dc(a5): unused jump-table entry (illegal)

jt_18e0:
	bra.w	rt_unused_18e0                  ; $18e0(a5): unused jump-table entry (illegal)

jt_18e4:
	bra.w	rt_unused_18e4                  ; $18e4(a5): unused jump-table entry (illegal)

jt_18e8:
	bra.w	rt_unused_18e8                  ; $18e8(a5): unused jump-table entry (illegal)

jt_18ec:
	bra.w	rt_unused_18ec                  ; $18ec(a5): unused jump-table entry (illegal)

jt_18f0:
	bra.w	rt_unused_18f0                  ; $18f0(a5): unused jump-table entry (illegal)

jt_18f4:
	bra.w	rt_unused_18f4                  ; $18f4(a5): unused jump-table entry (illegal)

jt_18f8:
	bra.w	rt_unused_18f8                  ; $18f8(a5): unused jump-table entry (illegal)

jt_18fc:
	bra.w	rt_unused_18fc                  ; $18fc(a5): unused jump-table entry (illegal)

jt_1900:
	bra.w	rt_unused_1900                  ; $1900(a5): unused jump-table entry (illegal)

jt_1904:
	bra.w	rt_unused_1904                  ; $1904(a5): unused jump-table entry (illegal)

jt_1908:
	bra.w	rt_str_long_decimal             ; $1908(a5): STR$ of a long d0 in decimal (no USING), FPU library
                                                ;   (BASLIB_4): out d0/d1 = temporary string; used by rt_str_long in FPU
                                                ;   mode

;------------------------------------------------------------------------------
; Single: d0/d1 = d2/d3 - d0/d1 (negates d0/d1 and falls into fp_add_single).
;------------------------------------------------------------------------------
fp_rsub_single:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Single add: d0/d1 = d0/d1 + d2/d3 (32-bit mantissa, exponent word = 2*exp + sign bit).
; Overflow -> error 6.
;------------------------------------------------------------------------------
fp_add_single:
	move.w	d1,d6
	move.w	d3,d7
	asr.w	#1,d1
	scs	d5
	asr.w	#1,d3
	scs	d4
	sub.w	d1,d3
	ble.s	.l07be2
	dc.w	$b67c,$0021                     ; cmp.w	#$21,d3
	bcc.s	.l07bdc
	lsr.l	d3,d0
	move.w	d7,d1
	eor.b	d5,d4
	beq.s	.l07c1e
	subx.l	d0,d2
	move.l	d2,d0
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l07bda
	moveq	#-1,d4
	dc.w	$b0bc,$0000,$8000               ; cmp.l	#$8000,d0
	bcc.s	.l07c10
	swap	d0
	moveq	#-17,d4
.l07bce:
	add.l	d0,d0
	dbmi	d4,.l07bce
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l07bda:
	rts
.l07bdc:
	move.l	d2,d0
	move.w	d7,d1
	rts
.l07be2:
	neg.w	d3
	dc.w	$b67c,$0021                     ; cmp.w	#$21,d3
	bcc.s	.l07c2c
	lsr.l	d3,d2
	move.w	d6,d1
	eor.b	d4,d5
	beq.s	.l07c1e
	subx.l	d2,d0
	bcc.s	.l07bfc
	neg.l	d0
	eori.w	#$1,d1
.l07bfc:
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l07c1c
	moveq	#-1,d4
	dc.w	$b0bc,$0000,$8000               ; cmp.l	#$8000,d0
	bcc.s	.l07c10
	swap	d0
	moveq	#-17,d4
.l07c10:
	add.l	d0,d0
	dbmi	d4,.l07c10
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l07c1c:
	rts
.l07c1e:
	addx.l	d2,d0
	bcc.s	.l07c1c
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l07c2c:
	move.w	d6,d1
	rts

;------------------------------------------------------------------------------
; Returns single 0 (d0 = 0, d1 = $8000).
;------------------------------------------------------------------------------
fp_zero_single:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Sets d1 = $8000 (the exponent of zero) and returns.
;------------------------------------------------------------------------------
fp_set_zero_exp:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Single multiply exponent out of range: overflow (error 6) if d1 negative, else returns 0.
;------------------------------------------------------------------------------
fp_mul_exp_out_of_range:
	tst.w	d1
	bmi.w	err_overflow
	moveq	#0,d4
	bra.s	fp_zero_single

;------------------------------------------------------------------------------
; Single multiply: d0/d1 = d0/d1 * d2/d3. Overflow -> error 6, underflow -> 0.
;------------------------------------------------------------------------------
fp_mul_single:
	moveq	#0,d7
	bclr	d7,d1
	beq.s	.l07c4a
	bchg	d7,d3
.l07c4a:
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
	bmi.s	.l07c84
	add.w	d5,d5
	addx.l	d0,d0
	beq.s	.l07c98
	subq.w	#2,d1
	bvs.s	fp_zero_single
.l07c84:
	add.w	d5,d5
	addx.l	d7,d0
	bcs.s	.l07c8c
	rts
.l07c8c:
	bset	#$1f,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l07c98:
	moveq	#0,d0
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Division exponent out of range: divisor 0 -> Division by zero (11), overflow -> 6, else 0.
;------------------------------------------------------------------------------
fp_div_exp_out_of_range:
	tst.l	d0
	beq.w	err_division_by_zero
	tst.w	d1
	bmi.w	err_overflow
	bra.w	fp_zero_double

;------------------------------------------------------------------------------
; Single divide when the mantissas are equal: result mantissa $80000000; error 11 if divisor 0.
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
	beq.s	.l07cce
	eori.w	#$1,d3
.l07cce:
	sub.w	d1,d3
	bvs.s	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.l	d2
	bne.s	.l07ce6
	tst.l	d0
	beq.w	err_division_by_zero
	moveq	#0,d0
	move.w	#$8000,d1
	rts
.l07ce6:
	tst.w	d0
	beq.w	.l07da4
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l07cf8
	moveq	#-1,d3
	sub.l	d0,d2
	beq.s	fp_div_equal_mantissas
.l07cf8:
	swap	d0
	divu.w	d0,d2
	bvc.s	.l07d26
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	moveq	#-1,d4
.l07d0a:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l07d0a
	sub.l	d5,d2
	swap	d2
	tst.w	d2
	beq.s	.l07d2a
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	clr.w	d2
	sub.l	d5,d2
	bra.s	.l07d3a
.l07d26:
	move.w	d2,d4
	clr.w	d2
.l07d2a:
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l07d3a
.l07d34:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l07d34
.l07d3a:
	swap	d4
	swap	d0
	divu.w	d0,d2
	bvc.s	.l07d5e
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	move.w	#$ffff,d4
.l07d50:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l07d50
	sub.l	d5,d2
	swap	d2
	bra.s	.l07d62
.l07d5e:
	move.w	d2,d4
	clr.w	d2
.l07d62:
	move.w	d4,d5
	swap	d0
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l07d72
.l07d6c:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l07d6c
.l07d72:
	dbra	d3,.l07d8c
	lsr.l	#1,d0
	cmp.l	d0,d2
	bcs.s	.l07d88
.l07d7c:
	addq.l	#1,d4
	bcc.s	.l07d88
	roxr.l	#1,d4
.l07d82:
	addq.w	#2,d1
	bvs.w	err_overflow
.l07d88:
	move.l	d4,d0
	rts
.l07d8c:
	move.w	#$ff,ccr
	roxr.l	#1,d4
	bcc.s	.l07d82
	addq.l	#1,d4
	bcc.s	.l07d82
	roxr.l	#1,d4
	addq.w	#4,d1
	bvs.w	err_overflow
	move.l	d4,d0
	rts
.l07da4:
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l07db2
	moveq	#-1,d3
	sub.l	d0,d2
	beq.w	fp_div_equal_mantissas
.l07db2:
	swap	d0
	divu.w	d0,d2
	move.w	d2,d4
	swap	d4
	clr.w	d2
	divu.w	d0,d2
	move.w	d2,d4
	dbra	d3,.l07d8c
	swap	d2
	lsr.w	#1,d0
	cmp.w	d0,d2
	bcc.s	.l07d7c
	move.l	d4,d0
	rts

;------------------------------------------------------------------------------
; Opens the virtual VDI workstation (v_opnvwk, opcode 100) and reads the screen size ($92/$94),
; text cells (vq_chcells: $96/$98), planes (vq_extnd: $9a) and computes the screen size in bytes ($9c).
;------------------------------------------------------------------------------
vdi_open_workstation:
	move.l	#$640000,vdi_contrl(a5)               ; v_opnvwk
	move.w	#$b,$418(a5)
	moveq	#10,d0
	lea	vdi_intin(a5),a0
.l07de4:
	move.w	#$1,(a0)+
	dbra	d0,.l07de4
	addq.w	#1,-(a0)
	bsr.w	vdi_call_ndc
	move.l	vdi_intout(a5),d0
	dc.w	$d0bc,$0001,$0001               ; add.l	#$10001,d0
	move.l	d0,screen_width(a5)
	move.l	#$50000,vdi_contrl(a5)                ; vq_chcells (escape 1)
	move.w	#$0,$418(a5)
	move.w	#$1,$41c(a5)
	bsr.w	vdi_call_ndc
	move.w	$42a(a5),$96(a5)
	move.w	vdi_intout(a5),$98(a5)
	move.l	#$660000,vdi_contrl(a5)               ; vq_extnd
	move.w	#$6,$416(a5)
	move.w	#$1,$418(a5)
	move.w	#$2d,$41a(a5)
	move.w	#$1,vdi_intin(a5)
	bsr.w	vdi_call_ndc
	move.w	$430(a5),d0
	move.w	d0,screen_planes(a5)                      ; planes
	moveq	#0,d0
	move.w	screen_width(a5),d0
	dc.w	$d0bc,$0000,$000f               ; add.l	#$f,d0
	lsr.l	#4,d0
	mulu.w	screen_planes(a5),d0
	move.w	screen_height(a5),d2
	moveq	#0,d1
	bra.s	.l07e6c
.l07e6a:
	add.l	d0,d1
.l07e6c:
	dbra	d2,.l07e6a
	lsl.l	#1,d1
	move.l	d1,bsave_length(a5)                      ; screen size in bytes
	rts

;------------------------------------------------------------------------------
; Closes the virtual VDI workstation (v_clsvwk, opcode 101).
;------------------------------------------------------------------------------
vdi_close_workstation:
	move.l	#$650000,vdi_contrl(a5)               ; v_clsvwk
	clr.w	$418(a5)
	bra.w	vdi_call_ndc

;------------------------------------------------------------------------------
; NDC: scales the point at (a0) (a size, not a position) by the window width/height ($318/$31a(a5)).
;------------------------------------------------------------------------------
ndc_scale_size:
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$35e(a5),d1
	swap	d1
	move.w	d1,(a0)+
	move.w	(a0),d1
	add.w	d1,d1
	mulu.w	$360(a5),d1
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
	lea	$466(a5),a0
	bra.s	vdi_call_ndc_scaled

;------------------------------------------------------------------------------
; VDI call (PCIRCLE): in NDC mode transforms ptsin[0] and scales ptsin[2] ($420(a5)).
;------------------------------------------------------------------------------
vdi_call_ndc_size2:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_1
	lea	$462(a5),a0
	bra.s	vdi_call_ndc_scaled

;------------------------------------------------------------------------------
; VDI call (ELLIPSE/PELLIPSE): in NDC mode transforms ptsin[0] and scales ptsin[1] ($41c(a5)).
;------------------------------------------------------------------------------
vdi_call_ndc_size1:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	bsr.s	ndc_transform_1
	lea	$45e(a5),a0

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
	bra.s	.l07f06
.l07eec:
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
.l07f06:
	dbra	d0,.l07eec
	move.w	(sp)+,d6
	move.w	(sp)+,d7
	rts

;------------------------------------------------------------------------------
; VDI call; in NDC mode transforms the contrl[1] ($3d2(a5)) points of ptsin first.
;------------------------------------------------------------------------------
vdi_call_ndc:
	tst.b	coord_transform(a5)
	beq.s	vdi_call
	move.w	$414(a5),d0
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
	bcs.s	.l07f78
	subq.w	#2,d6
	blt.s	fp_inc_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_inc_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l07f6e
	rts
.l07f6e:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l07f78:
	subq.w	#2,d6
	blt.s	fp_inc_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_inc_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l07f8c
	rts
.l07f8c:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 1 for singles below 1 (full subtract of 1.0).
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
	bcc.s	.l07fc8
	subq.w	#2,d6
	blt.s	fp_dec_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_dec_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l07fbe
	rts
.l07fbe:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l07fc8:
	subq.w	#2,d6
	blt.s	fp_dec_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_dec_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l07fdc
	rts
.l07fdc:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x + 1 for doubles below 1 (full add of 1.0).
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
	bcs.s	.l0802a
	subq.w	#2,d6
	blt.s	fp_inc_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_inc_double_slow
	moveq	#0,d6
	bset	d7,d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcc.s	.l08012
	add.l	d6,d4
	bcs.s	.l08010
	rts
.l08010:
	moveq	#1,d6
.l08012:
	add.l	d6,d0
	bcs.s	.l08018
	rts
.l08018:
	addq.l	#1,d4
	bcc.s	.l0801e
	addq.l	#1,d0
.l0801e:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l0802a:
	subq.w	#2,d6
	blt.s	fp_inc_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_inc_double_slow
	moveq	#0,d6
	bset	d7,d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcc.s	.l08046
	sub.l	d6,d4
	bcs.s	.l08044
	rts
.l08044:
	moveq	#1,d6
.l08046:
	sub.l	d6,d0
	bpl.s	.l0804c
	rts
.l0804c:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 1 for doubles below 1.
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
	bcc.s	.l080a0
	subq.w	#2,d6
	blt.s	fp_dec_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_dec_double_slow
	moveq	#0,d6
	bset	d7,d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcc.s	.l08088
	add.l	d6,d4
	bcs.s	.l08086
	rts
.l08086:
	moveq	#1,d6
.l08088:
	add.l	d6,d0
	bcs.s	.l0808e
	rts
.l0808e:
	addq.l	#1,d4
	bcc.s	.l08094
	addq.l	#1,d0
.l08094:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l080a0:
	subq.w	#2,d6
	blt.s	fp_dec_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_dec_double_slow
	moveq	#0,d6
	bset	d7,d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcc.s	.l080bc
	sub.l	d6,d4
	bcs.s	.l080ba
	rts
.l080ba:
	moveq	#1,d6
.l080bc:
	sub.l	d6,d0
	bpl.s	.l080c2
	rts
.l080c2:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; Double: d0/d4/d1 = d2/d5/d3 - d0/d4/d1.
;------------------------------------------------------------------------------
fp_rsub_double:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Double add: d0/d4/d1 = d0/d4/d1 + d2/d5/d3 (64-bit mantissa d0:d4). Overflow -> error 6.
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
	bge.s	.l080ec
	neg.w	d1
	exg	d0,d2
	exg	d4,d5
	exg	d6,d7
.l080ec:
	move.w	d1,d3
	move.w	d6,d1
	dc.w	$b67c,$0041                     ; cmp.w	#$41,d3
	bcc.s	.l08132
	dc.w	$b67c,$0020                     ; cmp.w	#$20,d3
	bcs.s	.l08108
	move.l	d2,d5
	moveq	#0,d2
	dc.w	$967c,$0020                     ; sub.w	#$20,d3
	lsr.l	d3,d5
	bra.s	.l0811c
.l08108:
	move.l	d2,d6
	lsr.l	d3,d2
	lsr.l	d3,d5
	move.w	sr,d7
	neg.w	d3
	dc.w	$d67c,$0020                     ; add.w	#$20,d3
	asl.l	d3,d6
	or.l	d6,d5
	move.w	d7,ccr
.l0811c:
	tst.w	(sp)+
	bne.s	.l08136
	addx.l	d5,d4
	addx.l	d2,d0
	bcc.s	.l08130
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	bvs.w	err_overflow
.l08130:
	rts
.l08132:
	addq.l	#2,sp
	rts
.l08136:
	subx.l	d5,d4
	subx.l	d2,d0
	bcc.s	.l08144
	neg.l	d4
	negx.l	d0
	eori.w	#$1,d1
.l08144:
	tst.l	d0
	bmi.s	.l08130
	bne.s	.l0814e
	tst.l	d4
	beq.s	fp_zero_double
.l0814e:
	clr.w	d6
	tst.l	d0
	bne.s	.l0815c
	move.l	d4,d0
	moveq	#0,d4
	dc.w	$9c7c,$0020                     ; sub.w	#$20,d6
.l0815c:
	dc.w	$b0bc,$0001,$0000               ; cmp.l	#$10000,d0
	bcc.s	.l08170
	swap	d0
	swap	d4
	move.w	d4,d0
	clr.w	d4
	dc.w	$9c7c,$0010                     ; sub.w	#$10,d6
.l08170:
	tst.l	d0
	bmi.s	.l0817e
	subq.w	#1,d6
.l08176:
	add.l	d4,d4
	addx.l	d0,d0
	dbmi	d6,.l08176
.l0817e:
	add.w	d6,d6
	add.w	d6,d1
	bvs.s	fp_zero_double
	rts

;------------------------------------------------------------------------------
; Returns double 0 (d0 = d4 = 0, d1 = $8000).
;------------------------------------------------------------------------------
fp_zero_double:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Double divide: d0/d4/d1 = d2/d5/d3 / d0/d4/d1. Division by zero (11), Overflow (6).
;------------------------------------------------------------------------------
fp_div_double:
	bclr	#$0,d1
	beq.s	.l0819a
	eori.w	#$1,d3
.l0819a:
	sub.w	d1,d3
	bvs.w	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.l	d0
	beq.w	err_division_by_zero
	tst.l	d2
	bne.s	.l081b0
	tst.l	d5
	beq.s	fp_zero_double
.l081b0:
	clr.w	-(sp)
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l081be
	add.l	d4,d5
	addx.l	d0,d2
	subq.w	#1,(sp)
.l081be:
	moveq	#64,d3
	move.w	#$ff,ccr
	bra.s	.l081d0
.l081c6:
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l081d0
	add.l	d4,d5
	addx.l	d0,d2
.l081d0:
	addx.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcs.s	.l081e0
.l081da:
	dbra	d3,.l081c6
	bra.s	.l08200
.l081e0:
	subq.w	#1,d3
	bmi.s	.l081f6
.l081e4:
	sub.l	d4,d5
	subx.l	d0,d2
	add.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcc.s	.l081da
	dbra	d3,.l081e4
.l081f6:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l08216
	bne.s	.l0820e
.l08200:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l08216
	sub.l	d4,d5
	subx.l	d0,d2
	bcs.s	.l08236
.l0820e:
	addq.l	#1,d7
	bcc.s	.l08236
	addq.l	#1,d6
	bcc.s	.l08236
.l08216:
	move.w	#$ff,ccr
	roxr.l	#1,d6
	roxr.l	#1,d7
	bcc.s	.l08230
	addq.l	#1,d7
	bcc.s	.l08230
	addq.l	#1,d6
	bcc.s	.l08230
	roxr.l	#1,d6
	addq.w	#2,d1
	bvs.w	err_overflow
.l08230:
	addq.w	#2,d1
	bvs.w	err_overflow
.l08236:
	move.l	d7,d4
	move.l	d6,d0
	rts

;------------------------------------------------------------------------------
; Double multiply exponent out of range: restores a5 (scratch) and goes to fp_mul_exp_out_of_range.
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
	beq.s	.l08256
	eori.w	#$1,d3
.l08256:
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
	bcc.s	.l08272
	addq.w	#1,-sort_state(a5)
.l08272:
	move.l	d5,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l08282
	addq.w	#1,-sort_state(a5)
.l08282:
	move.l	d4,d6
	swap	d6
	move.l	d5,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,-(a5)
	bcc.s	.l08294
	addq.w	#1,-$2(a5)
.l08294:
	move.l	d0,d6
	mulu.w	d5,d6
	add.l	d6,(a5)
	bcc.s	.l082a0
	addq.w	#1,-$2(a5)
.l082a0:
	move.w	d4,d6
	mulu.w	d2,d6
	add.l	d6,(a5)
	bcc.s	.l082ac
	addq.w	#1,-$2(a5)
.l082ac:
	move.l	d5,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l082bc
	addq.w	#1,-sort_state(a5)
.l082bc:
	move.l	d4,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l082cc
	addq.w	#1,-sort_state(a5)
.l082cc:
	move.l	d0,d6
	swap	d6
	mulu.w	d5,d6
	add.l	d6,-$2(a5)
	bcc.s	.l082dc
	addq.w	#1,-sort_state(a5)
.l082dc:
	move.l	d2,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l082ec
	addq.w	#1,-sort_state(a5)
.l082ec:
	move.l	d0,d6
	mulu.w	d2,d6
	add.l	d6,-(a5)
	bcc.s	.l082f8
	addq.w	#1,-$2(a5)
.l082f8:
	move.l	d5,d6
	swap	d6
	move.l	d0,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l0830a
	addq.w	#1,-$2(a5)
.l0830a:
	move.l	d2,d6
	move.l	d4,d7
	swap	d7
	swap	d6
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l0831c
	addq.w	#1,-$2(a5)
.l0831c:
	move.l	d0,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0832c
	addq.w	#1,-sort_state(a5)
.l0832c:
	move.l	d2,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0833c
	addq.w	#1,-sort_state(a5)
.l0833c:
	move.l	d0,d6
	move.l	d2,d7
	swap	d6
	swap	d7
	mulu.w	d7,d6
	move.w	4(a5),d3
	move.l	(a5),d4
	move.l	-(a5),d0
	add.l	d6,d0
	bmi.s	.l08360
	beq.s	.l0836a
	add.w	d3,d3
	addx.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	bvs.w	fp_zero_double
.l08360:
	tst.w	d3
	bpl.s	.l08368
	addq.l	#1,d4
	bcs.s	.l08374
.l08368:
	rts
.l0836a:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l08374:
	addq.l	#1,d0
	bcc.s	.l08368
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts

;------------------------------------------------------------------------------
; Returns with ccr = 0 (greater / not equal).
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
	dc.w	$c67c,$0001                     ; and.w	#$1,d3
	beq.s	.l083a6
	move.w	(sp)+,d3
	btst	#$0,d1
	beq.s	cc_greater
	move.w	#$1,ccr
	rts
.l083a6:
	move.w	(sp)+,d3
	cmp.w	d1,d3
	beq.s	.l083b4
	blt.s	cc_greater
	move.w	#$1,ccr
	rts
.l083b4:
	cmp.l	d2,d0
	beq.s	cc_equal
	rts
	cmp.w	d1,d3                           ; magnitude compare (signs ignored)
	beq.s	.l083c6
	bge.s	cc_greater
	move.w	#$1,ccr
	rts
.l083c6:
	cmp.l	d0,d2
	beq.s	cc_equal
	rts

;------------------------------------------------------------------------------
; Converts the long d0 to a single d0/d1.
;------------------------------------------------------------------------------
long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.w	fp_set_zero_exp
	bpl.s	.l083dc
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l083f4
.l083dc:
	dc.w	$b0bc,$0000,$8000               ; cmp.l	#$8000,d0
	bcc.s	.l083ea
	dc.w	$927c,$0020                     ; sub.w	#$20,d1
	swap	d0
.l083ea:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l083ea
	subq.w	#1,d1
.l083f4:
	rts

;------------------------------------------------------------------------------
; Converts the single d0/d1 to a long d0 (truncated). Overflow (6) when out of range.
;------------------------------------------------------------------------------
single_to_long:
	tst.w	d1
	bmi.s	.l08434
	lsr.w	#1,d1
	beq.s	.l08434
	bcs.s	.l08412
	dc.w	$b27c,$0020                     ; cmp.w	#$20,d1
	bcc.w	err_overflow
	neg.w	d1
	dc.w	$d27c,$0020                     ; add.w	#$20,d1
	lsr.l	d1,d0
	rts
.l08412:
	dc.w	$b27c,$0020                     ; cmp.w	#$20,d1
	beq.s	.l08428
	bcc.w	err_overflow
	neg.w	d1
	dc.w	$d27c,$0020                     ; add.w	#$20,d1
	lsr.l	d1,d0
	neg.l	d0
	rts
.l08428:
	dc.w	$b0bc,$8000,$0000               ; cmp.l	#$80000000,d0
	bne.w	err_overflow
	rts
.l08434:
	moveq	#0,d0
	rts

; Radix descriptors for number input: per entry radix.w and the radix as a double
; (10, 16, 2, 8), 12 bytes each.
radix_table:
	dc.w	$000a,$a000,$0000,$0000,$0000,$0008,$0010,$8000
	dc.w	$0000,$0000,$0000,$000a,$0002,$8000,$0000,$0000
	dc.w	$0000,$0004,$0008,$8000,$0000,$0000,$0000,$0008

; Doubles 10^1, 10^2, 10^4, ... 10^4096 (binary powers) used by pow10_double.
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
	move.w	d2,$de(a5)                      ; digit counter
.l084f8:
	bsr.w	str_next_char
	dc.w	$b43c,$0009                     ; cmp.b	#$9,d2
	beq.s	.l084f8
	dc.w	$b43c,$0020                     ; cmp.b	#$20,d2
	beq.s	.l084f8
	lea	radix_table(pc),a2
	clr.w	-(sp)
	dc.w	$b43c,$002b                     ; cmp.b	#$2b,d2
	beq.s	.l0851e
	dc.w	$b43c,$002d                     ; cmp.b	#$2d,d2
	bne.s	.l08522
	move.w	#$ffff,(sp)
.l0851e:
	bsr.w	str_next_char
.l08522:
	dc.w	$b43c,$0024                     ; cmp.b	#$24,d2
	beq.s	.l08576
	dc.w	$b43c,$0025                     ; cmp.b	#$25,d2
	beq.s	.l08572
	dc.w	$b43c,$0026                     ; cmp.b	#$26,d2
	bne.s	.l0857e
	bsr.w	str_next_char
	dc.w	$b43c,$0048                     ; cmp.b	#$48,d2
	beq.s	.l08576
	dc.w	$b43c,$0044                     ; cmp.b	#$44,d2
	beq.s	.l0857a
	dc.w	$b43c,$0042                     ; cmp.b	#$42,d2
	beq.s	.l08572
	dc.w	$b43c,$004f                     ; cmp.b	#$4f,d2
	beq.s	.l0856e
	dc.w	$b43c,$0068                     ; cmp.b	#$68,d2
	beq.s	.l08576
	dc.w	$b43c,$0064                     ; cmp.b	#$64,d2
	beq.s	.l0857a
	dc.w	$b43c,$0062                     ; cmp.b	#$62,d2
	beq.s	.l08572
	dc.w	$b43c,$006f                     ; cmp.b	#$6f,d2
	beq.s	.l0856e
	adda.w	#$24,a2
	bra.s	.l0857e
.l0856e:
	adda.w	#$c,a2
.l08572:
	adda.w	#$c,a2
.l08576:
	adda.w	#$c,a2
.l0857a:
	bsr.w	str_next_char
.l0857e:
	dc.w	$b43c,$002d                     ; cmp.b	#$2d,d2
	bne.s	.l08592
	not.w	(sp)
	bne.s	.l0858e
	movea.l	a3,a4
	clr.b	d2
	bra.s	.l08592
.l0858e:
	bsr.w	str_next_char
.l08592:
	clr.w	-(sp)
.l08594:
	dc.w	$b43c,$002e                     ; cmp.b	#$2e,d2
	bne.s	.l085a2
	move.w	#$ffff,(sp)
	bsr.w	str_next_char
.l085a2:
	dc.w	$b43c,$0030                     ; cmp.b	#$30,d2
	bcs.s	.l085fe
	addq.w	#1,$de(a5)
	dc.w	$943c,$0030                     ; sub.b	#$30,d2
	dc.w	$b43c,$000a                     ; cmp.b	#$a,d2
	bcs.s	.l085c8
	subq.b	#7,d2
	dc.w	$b43c,$000a                     ; cmp.b	#$a,d2
	bcs.s	.l085fa
	dc.w	$b43c,$002a                     ; cmp.b	#$2a,d2
	bcs.s	.l085c8
	dc.w	$943c,$0020                     ; sub.b	#$20,d2
.l085c8:
	cmp.w	(a2),d2
	bcc.s	.l085fa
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
	beq.s	.l08594
	subq.w	#1,(sp)
	bra.s	.l085a2
.l085fa:
	move.b	-$1(a3),d2
.l085fe:
	moveq	#0,d5
	tst.w	(sp)
	beq.s	.l08606
	addq.w	#1,(sp)
.l08606:
	dc.w	$b43c,$0065                     ; cmp.b	#$65,d2
	beq.s	.l0861e
	dc.w	$b43c,$0045                     ; cmp.b	#$45,d2
	beq.s	.l0861e
	dc.w	$b43c,$0064                     ; cmp.b	#$64,d2
	beq.s	.l0861e
	dc.w	$b43c,$0044                     ; cmp.b	#$44,d2
	bne.s	.l08676
.l0861e:
	bsr.w	str_next_char
	moveq	#0,d7
	dc.w	$b43c,$002b                     ; cmp.b	#$2b,d2
	beq.s	.l08632
	dc.w	$b43c,$002d                     ; cmp.b	#$2d,d2
	bne.s	.l08636
	moveq	#-1,d7
.l08632:
	bsr.w	str_next_char
.l08636:
	move.w	(a2),d3
.l08638:
	dc.w	$b43c,$0030                     ; cmp.b	#$30,d2
	bcs.s	.l08670
	dc.w	$943c,$0030                     ; sub.b	#$30,d2
	dc.w	$b43c,$000a                     ; cmp.b	#$a,d2
	bcs.s	.l0865a
	subq.b	#7,d2
	dc.w	$b43c,$000a                     ; cmp.b	#$a,d2
	bcs.s	.l08670
	dc.w	$b43c,$002a                     ; cmp.b	#$2a,d2
	bcs.s	.l0865a
	dc.w	$943c,$0020                     ; sub.b	#$20,d2
.l0865a:
	cmp.b	d3,d2
	bcc.s	.l08670
	dc.w	$babc,$0000,$ffff               ; cmp.l	#$ffff,d5
	bcc.s	.l0866a
	mulu.w	d3,d5
	add.l	d2,d5
.l0866a:
	bsr.w	str_next_char
	bra.s	.l08638
.l08670:
	tst.w	d7
	bpl.s	.l08676
	neg.l	d5
.l08676:
	moveq	#0,d2
	move.w	(sp),d2
	ext.l	d2
	add.l	d5,d2
	beq.s	.l086d0
	smi	d7
	bpl.s	.l08686
	neg.l	d2
.l08686:
	dc.w	$b4bc,$0000,$3fff               ; cmp.l	#$3fff,d2
	bcs.s	.l08696
.l0868e:
	tst.b	d7
	bne.s	.l086e0
	bra.w	err_overflow
.l08696:
	move.w	(a2),d3
	dc.w	$b67c,$000a                     ; cmp.w	#$a,d3
	beq.s	.l086ec
	dc.w	$b67c,$0002                     ; cmp.w	#$2,d3
	bne.s	.l086a6
	clr.w	d3
.l086a6:
	dc.w	$b67c,$0008                     ; cmp.w	#$8,d3
	bne.s	.l086ae
	moveq	#2,d3
.l086ae:
	dc.w	$b67c,$0010                     ; cmp.w	#$10,d3
	bne.s	.l086b6
	moveq	#3,d3
.l086b6:
	add.w	d2,d2
	tst.b	d7
	bmi.s	.l086c8
.l086bc:
	add.w	d2,d1
	bvs.w	err_overflow
	dbra	d3,.l086bc
	bra.s	.l086d0
.l086c8:
	sub.w	d2,d1
	bvs.s	.l086e0
	dbra	d3,.l086c8
.l086d0:
	tst.w	2(sp)
	beq.s	.l086dc
	tst.l	d0
	beq.s	.l086dc
	addq.w	#1,d1
.l086dc:
	addq.l	#4,sp
	rts
.l086e0:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	addq.l	#4,sp
	rts
.l086ec:
	move.w	d2,d3
	dc.w	$b67c,$1388                     ; cmp.w	#$1388,d3
	bcc.s	.l0868e
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,-(sp)
	bsr.s	pow10_double
	move.w	(sp)+,d3
	tst.b	d7
	bne.s	.l08708
	bsr.w	fp_mul_double
	bra.s	.l086d0
.l08708:
	bsr.w	fp_div_double
	bra.s	.l086d0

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
.l08724:
	move.w	d6,-(sp)
	btst	d6,d3
	beq.s	.l08744
	movem.w	d3/d6,-(sp)
	move.l	(a2),d2
	move.l	4(a2),d5
	move.w	8(a2),d3
	move.l	a2,-(sp)
	bsr.w	fp_mul_double
	movea.l	(sp)+,a2
	movem.w	(sp)+,d3/d6
.l08744:
	subq.l	#8,a2
	subq.l	#2,a2
	move.w	(sp)+,d6
	dbra	d6,.l08724
	movem.l	(sp)+,d2-d3/d5-d7/a2
	rts

;------------------------------------------------------------------------------
; Number input: next character (a3)+ in d2, 0 once a3 has passed the end a4.
;------------------------------------------------------------------------------
str_next_char:
	moveq	#0,d2
	move.b	(a3)+,d2
	cmpa.l	a3,a4
	bcs.s	.l0875e
	rts
.l0875e:
	clr.b	d2
	rts

;------------------------------------------------------------------------------
; Number to text (STR$, PRINT): writes the sign (' ' or '-') and the digits of d0/d4/d1 at (a3)+;
; d6 <> 0 for single precision (7 digits) else double (up to 16). Exponent form E/D chosen from the size
; and the PRINT USING flags $520/$521(a5).
;------------------------------------------------------------------------------
double_to_str:
	moveq	#45,d2
	bclr	#$0,d1
	bne.s	.l0876c
	moveq	#32,d2
.l0876c:
	move.b	d2,(a3)+
	tst.l	d0
	beq.w	str_put_zero
	movem.l	d0-d1/d4,-(sp)
	move.w	d1,d0
	asr.w	#1,d0
	ext.l	d0
	dc.w	$90bc,$0000,$0015               ; sub.l	#$15,d0
	tst.w	d6
	bne.s	.l0878e
	dc.w	$90bc,$0000,$0020               ; sub.l	#$20,d0
.l0878e:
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
	bpl.s	.l087c0
	neg.w	d3
	dc.w	$b67c,$1344                     ; cmp.w	#$1344,d3
	bcc.w	str_put_zero_pop
.l087c0:
	bsr.w	pow10_double
	move.w	d7,d3
	tst.w	(sp)
	bmi.s	.l087d0
	bsr.w	fp_div_double
	bra.s	.l087d4
.l087d0:
	bsr.w	fp_mul_double
.l087d4:
	tst.w	2(sp)
	beq.s	.l08800
.l087da:
	move.l	#$98967fe6,d2                   ; 10^7 (single)
	move.w	#$30,d3
	bsr.w	fp_compare
	beq.s	.l087ee
	bcc.w	single_digits_to_str
.l087ee:
	move.l	#$a0000000,d2
	move.w	#$8,d3
	bsr.w	fp_mul_single
	subq.w	#1,(sp)
	bra.s	.l087da
.l08800:
	move.l	#$8e1bc9bf,d2
	move.l	#$3ffff9d,d5
	move.w	#$6c,d3
	bsr.w	fp_compare
	bne.s	.l08818
	cmp.l	d5,d4
.l08818:
	beq.s	.l0881c
	bcc.s	.l08830
.l0881c:
	move.l	#$a0000000,d2
	moveq	#0,d5
	move.w	#$8,d3
	bsr.w	fp_mul_double
	subq.w	#1,(sp)
	bra.s	.l08800
.l08830:
	move.l	#$80000000,d2
	moveq	#0,d5
	clr.w	d3
	bsr.w	fp_add_double
	lsr.w	#1,d1
	neg.w	d1
	dc.w	$d27c,$003f                     ; add.w	#$3f,d1
.l08846:
	lsr.l	#1,d0
	roxr.l	#1,d4
	dbra	d1,.l08846
	addi.w	#$10,(sp)
	bmi.s	.l08874
	tst.b	using_format_pos(a5)
	bne.s	.l0888a
	tst.b	using_fixed_format(a5)
	bne.s	.l08866
	cmpi.w	#$e,(sp)
	bcc.s	.l0888a
.l08866:
	move.w	(sp),d7
	dc.w	$be7c,$0028                     ; cmp.w	#$28,d7
	bcs.s	.l0888c
	move.w	#$28,d7
	bra.s	.l0888c
.l08874:
	tst.b	using_format_pos(a5)
	bne.s	.l0888a
	lea	dec_quad_powers(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l088c4
	tst.b	using_fixed_format(a5)
	bne.s	.l088c4
.l0888a:
	clr.w	d7
.l0888c:
	lea	dec_quad_powers(pc),a2
.l08890:
	moveq	#48,d6
	move.l	(a2),d3
.l08894:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l08894
	bne.s	.l088a4
	tst.l	d4
	beq.s	.l088ac
.l088a4:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l088ac:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l088b8
	subq.l	#8,a2
.l088b8:
	dbra	d7,.l08890
	tst.l	d4
	bne.s	.l088c4
	tst.l	d0
	beq.s	.l08920
.l088c4:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l088f0
	tst.b	using_format_pos(a5)
	bne.s	.l088f0
	not.w	d6
	beq.s	.l088de
	tst.b	using_fixed_format(a5)
	beq.s	.l088f0
.l088de:
	dc.w	$bc7c,$0020                     ; cmp.w	#$20,d6
	bcs.s	.l088e8
	move.w	#$20,d6
.l088e8:
	move.b	#$30,(a3)+
	dbra	d6,.l088e8
.l088f0:
	moveq	#48,d6
	move.l	(a2),d3
.l088f4:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l088f4
	bne.s	.l08904
	tst.l	d4
	beq.s	.l0890c
.l08904:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l0890c:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l08918
	subq.l	#8,a2
.l08918:
	tst.l	d4
	bne.s	.l088f0
	tst.l	d0
	bne.s	.l088f0
.l08920:
	moveq	#68,d6

;------------------------------------------------------------------------------
; Number to text: appends the exponent (letter in d6: 'E' or 'D', sign, digits) unless not needed.
;------------------------------------------------------------------------------
str_put_exponent:
	tst.b	using_format_pos(a5)
	bne.s	.l0894a
	tst.b	using_fixed_format(a5)
	bne.s	.l0893a
	cmpi.w	#$fffe,(sp)
	blt.s	.l0893e
	cmpi.w	#$8,(sp)
	bge.s	.l0893e
.l0893a:
	addq.w	#4,sp
	rts
.l0893e:
	dc.w	$bc3c,$0044                     ; cmp.b	#$44,d6
	bne.s	.l0894a
	cmpi.w	#$e,(sp)
	bcs.s	.l0893a
.l0894a:
	move.b	d6,(a3)+
	moveq	#43,d2
	move.w	(sp)+,d6
	bpl.s	.l08956
	neg.w	d6
	moveq	#45,d2
.l08956:
	move.b	d2,(a3)+
	tst.w	d6
	bne.s	.l08964
	move.b	#$30,(a3)+
	addq.l	#2,sp
	rts
.l08964:
	lea	dec_word_powers(pc),a2
.l08968:
	move.w	(a2)+,d0
	moveq	#47,d7
	addq.w	#1,d7
	cmp.w	d0,d6
	bcs.s	.l08968
.l08972:
	moveq	#48,d7
.l08974:
	addq.w	#1,d7
	sub.w	d0,d6
	bhi.s	.l08974
	beq.s	.l08980
	add.w	d0,d6
	subq.w	#1,d7
.l08980:
	move.b	d7,(a3)+
	move.w	(a2)+,d0
	bne.s	.l08972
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
	bmi.s	.l089c8
	tst.b	using_format_pos(a5)
	bne.s	.l089de
	tst.b	using_fixed_format(a5)
	bne.s	.l089ba
	cmpi.w	#$8,(sp)
	bcc.s	.l089de
.l089ba:
	move.w	(sp),d7
	dc.w	$be7c,$0028                     ; cmp.w	#$28,d7
	bcs.s	.l089e0
	move.w	#$28,d7
	bra.s	.l089e0
.l089c8:
	tst.b	using_format_pos(a5)
	bne.s	.l089de
	lea	dec_long_powers(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l08a06
	tst.b	using_fixed_format(a5)
	bne.s	.l08a06
.l089de:
	clr.w	d7
.l089e0:
	lea	dec_long_powers(pc),a2
.l089e4:
	moveq	#48,d6
.l089e6:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l089e6
	beq.s	.l089f2
	add.l	(a2),d0
	subq.w	#1,d6
.l089f2:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l089fc
	subq.l	#4,a2
.l089fc:
	move.b	d6,(a3)+
	dbra	d7,.l089e4
	tst.l	d0
	beq.s	.l08a4e
.l08a06:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l08a30
	tst.b	using_format_pos(a5)
	bne.s	.l08a30
	not.w	d6
	beq.s	.l08a20
	tst.b	using_fixed_format(a5)
	beq.s	.l08a30
.l08a20:
	dc.w	$bc7c,$0020                     ; cmp.w	#$20,d6
	bcs.s	.l08a28
	moveq	#32,d6
.l08a28:
	move.b	#$30,(a3)+
	dbra	d6,.l08a28
.l08a30:
	moveq	#48,d6
.l08a32:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l08a32
	beq.s	.l08a3e
	add.l	(a2),d0
	subq.w	#1,d6
.l08a3e:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l08a48
	subq.l	#4,a2
.l08a48:
	move.b	d6,(a3)+
	tst.l	d0
	bne.s	.l08a30
.l08a4e:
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
	beq.s	.l08a70
	moveq	#69,d0
	tst.b	d6
	bne.s	.l08a6a
	moveq	#68,d0
.l08a6a:
	move.b	d0,(a3)+
	move.b	#$30,(a3)+
.l08a70:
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
;------------------------------------------------------------------------------
fp_sqr_single:
	btst	#$0,d1
	bne.w	err_illegal_function_call
	tst.l	d0
	beq.w	fp_zero_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	clr.w	d1
	dc.w	$b0bc,$9251,$19ce               ; cmp.l	#$925119ce,d0
	bcc.s	.l08b40
	move.l	#$be77a2cf,d2
	clr.w	d3
	bra.s	.l08b48
.l08b40:
	move.l	#$c203c4b1,d2
	clr.w	d3
.l08b48:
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
	dc.w	$b0bc,$8000,$0000               ; cmp.l	#$80000000,d0
	bne.s	.l08b94
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l08b94:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l08ba8
	add.w	d1,d1
	move.l	#$b504f334,d2
	moveq	#2,d3
	bra.w	fp_mul_single
.l08ba8:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; SQR double: d0/d4/d1 = sqrt (Newton iteration until stable). Negative -> error 5.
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
.l08bde:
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
	bne.s	.l08bde
	cmp.l	d4,d5
	bne.s	.l08bde
	addq.l	#8,sp
	dc.w	$b0bc,$8000,$0000               ; cmp.l	#$80000000,d0
	bne.s	.l08c20
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l08c20:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l08c3a
	add.w	d1,d1
	move.l	#$b504f333,d2
	move.l	#$f9de6484,d5
	moveq	#2,d3
	bra.w	fp_mul_double
.l08c3a:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; INT single: d0/d1 rounded down to an integer (floor).
;------------------------------------------------------------------------------
fp_int_single:
	move.w	d1,d6
	bpl.s	.l08c54
.l08c42:
	btst	#$0,d1
	beq.w	fp_zero_single
	moveq	#3,d1
	move.l	#$80000000,d0
.l08c52:
	rts
.l08c54:
	lsr.w	#1,d6
	beq.s	.l08c42
	dc.w	$bc7c,$0020                     ; cmp.w	#$20,d6
	bcc.s	.l08c52
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0
	btst	#$0,d1
	beq.s	.l08c82
	cmp.l	d0,d6
	beq.s	.l08c82
	not.l	d7
	addq.l	#1,d7
	add.l	d7,d0
	bcc.s	.l08c82
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l08c82:
	rts

;------------------------------------------------------------------------------
; EXP single: e^(d0/d1) via x/ln2 split into integer and fraction, polynomial exp_poly_single,
; exponent added. Overflow (6), underflow -> 0.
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
.l08cbc:
	move.l	(sp),d2
	move.w	4(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,6(sp)
	bne.s	.l08cbc
	addq.l	#8,sp
	move.l	(sp)+,d3
	bmi.s	.l08ce6
	dc.w	$b6bc,$0000,$3fff               ; cmp.l	#$3fff,d3
	bcc.w	err_overflow
	bra.s	.l08cf0
.l08ce6:
	dc.w	$b6bc,$ffff,$c001               ; cmp.l	#$ffffc001,d3
	bcs.w	fp_zero_single
.l08cf0:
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
.l08d42:
	move.l	2(sp),d2
	move.w	6(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,(sp)
	bne.s	.l08d42
	addq.l	#8,sp
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; ATN single: arctan(d0/d1): 1/x for |x| > 1, reduction by tan(pi/12), polynomial, + pi/6, pi/2 - y.
;------------------------------------------------------------------------------
fp_atn_single:
	move.w	d1,-(sp)
	dc.w	$c27c,$fffe                     ; and.w	#$fffe,d1
	clr.w	-(sp)
	dc.w	$b27c,$0002                     ; cmp.w	#$2,d1
	blt.s	.l08d80
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	subq.w	#1,(sp)
.l08d80:
	clr.w	-(sp)
	move.l	#$8930a2f5,d2                   ; tan(pi/12)
	move.w	#$fffe,d3
	bsr.w	fp_compare
	bcs.s	.l08dcc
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
.l08dcc:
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
	beq.s	.l08e58
	move.l	#$860a91c1,d2                   ; pi/6
	clr.w	d3
	bsr.w	fp_add_single
.l08e58:
	tst.w	(sp)+
	beq.s	.l08e68
	move.l	#$c90fdaa2,d2                   ; pi/2
	moveq	#2,d3
	bsr.w	fp_rsub_single
.l08e68:
	move.w	(sp)+,d3
	dc.w	$c67c,$0001                     ; and.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; FACT: n! for the integer value of d0/d1; d6 <> 0 single result, else double. Negative -> error 5.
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
	bcs.s	.l08ec0
	tst.w	d6
	beq.s	.l08ec2
.l08e98:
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
	dbra	d7,.l08e98
.l08ec0:
	rts
.l08ec2:
	movem.w	d1/d7,-(sp)
	movem.l	d0/d4,-(sp)
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bsr.w	fp_add_double
	movem.l	(sp)+,d2/d5
	move.w	(sp)+,d3
	move.w	d1,-(sp)
	movem.l	d0/d7,-(sp)
	bsr.w	fp_mul_double
	movem.l	(sp)+,d2/d5
	movem.w	(sp)+,d3/d7
	dbra	d7,.l08ec2
	rts

;------------------------------------------------------------------------------
; COS single: SIN(x + pi/2).
;------------------------------------------------------------------------------
fp_cos_single:
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_add_single

;------------------------------------------------------------------------------
; SIN single: reduces x modulo 2*pi and evaluates sin_poly_single.
;------------------------------------------------------------------------------
fp_sin_single:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c90fdaa2,d0
	moveq	#6,d1
	dc.w	$b27c,$fffe                     ; cmp.w	#$fffe,d1
	blt.s	.l08f4e
	bsr.w	fp_div_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_int_single
	bsr.w	fp_rsub_single
	dc.w	$b27c,$fffe                     ; cmp.w	#$fffe,d1
	blt.s	.l08f4e
	beq.s	.l08f42
	dc.w	$b0bc,$c000,$0000               ; cmp.l	#$c0000000,d0
	bcs.s	.l08f42
	moveq	#3,d3
	move.l	#$80000000,d2
	bsr.w	fp_add_single
	bra.s	.l08f4e
.l08f42:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_rsub_single
.l08f4e:
	lea	sin_poly_single(pc),a2
	bra.w	fp_odd_poly_single

; Coefficients of the sine polynomial (single).
sin_poly_single:
	dc.w	$0005,$e61a,$2d1b,$0009,$a807,$fbf8,$000c,$9968
	dc.w	$8901,$000f,$a335,$dfe1,$000e,$a55d,$e728,$000d
	dc.w	$c90f,$daa2,$0006

;------------------------------------------------------------------------------
; COS double: SIN(x + pi/2).
;------------------------------------------------------------------------------
fp_cos_double:
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; SIN double: x/(2*pi), fraction, /9, polynomial sin_poly_double, then triple-angle twice.
;------------------------------------------------------------------------------
fp_sin_double:
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	move.l	#$a2f9836e,d2
	move.l	#$4e441529,d5
	move.w	#$fffc,d3
	bsr.w	fp_mul_double
	dc.w	$b27c,$0002                     ; cmp.w	#$2,d1
	blt.s	.l08fbc
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	fp_rsub_double
.l08fbc:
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
;------------------------------------------------------------------------------
fp_int_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l09094
	ble.s	.l0908a
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l0907a
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	not.l	d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcs.s	.l09078
	and.l	d6,d0
	moveq	#0,d4
	rts
.l09078:
	and.l	d6,d4
.l0907a:
	rts
.l0907c:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$3,d1
	rts
.l0908a:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l09094:
	ble.s	.l0907c
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l0907a
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	dc.w	$be7c,$0020                     ; cmp.w	#$20,d7
	bcs.s	.l090c0
	tst.l	d4
	bne.s	.l090ae
	subq.l	#1,d0
.l090ae:
	moveq	#0,d4
	or.l	d6,d0
.l090b2:
	addq.l	#1,d0
	bcs.s	.l090b8
	rts
.l090b8:
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l090c0:
	subq.l	#1,d4
	or.l	d6,d4
	addq.l	#1,d4
	bcs.s	.l090b2
	rts

;------------------------------------------------------------------------------
; Double: x * P(x^2) with the polynomial at a2 (count.w, then 64-bit mantissa/exponent.w terms).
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
.l090ea:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l090ea
	addq.l	#8,sp
	addq.l	#4,sp
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Double: P(x) by Horner with the polynomial at a2.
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
.l09126:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l09126
	addq.l	#8,sp
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; x * (1 + x^2/3 + x^4/5 + ...): with C clear the polynomial at a2, with C set the 7-term
; tail of atanh_series_coeffs (used by LN double).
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
	beq.s	.l09262
	bmi.s	.l09262
	dc.w	$b67c,$0040                     ; cmp.w	#$40,d3
	bcc.w	.l092c8
	dc.w	$b67c,$0020                     ; cmp.w	#$20,d3
	bcs.s	.l0923c
	move.l	d5,d2
	move.l	d6,d5
	dc.w	$967c,$0020                     ; sub.w	#$20,d3
	beq.s	.l0924e
.l0923c:
	asl.l	d3,d2
	move.l	d5,d7
	asl.l	d3,d5
	neg.w	d3
	dc.w	$d67c,$0020                     ; add.w	#$20,d3
	lsr.l	d3,d7
	or.l	d7,d2
	clr.w	d3
.l0924e:
	tst.l	d2
	bmi.s	.l09262
	bne.s	.l09258
	tst.l	d5
	beq.s	.l092c8
.l09258:
	subq.w	#1,d3
.l0925a:
	add.l	d5,d5
	addx.l	d2,d2
	dbmi	d3,.l0925a
.l09262:
	add.w	d3,d3
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	move.w	4(sp),d2
	dc.w	$c47c,$0001                     ; and.w	#$1,d2
	beq.s	.l09282
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
.l09282:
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
.l0929e:
	move.l	(sp)+,d3
	addq.l	#2,sp
	movem.l	d0-d1/d4,-(sp)
	tst.l	d3
	bmi.s	.l092b8
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	rts
.l092b8:
	neg.l	d3
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	rts
.l092c8:
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bra.s	.l0929e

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
;------------------------------------------------------------------------------
fp_atn_double:
	move.w	d1,-(sp)
	dc.w	$c27c,$fffe                     ; and.w	#$fffe,d1
	clr.w	-(sp)
	lea	atn_ref_table(pc),a2
.l09378:
	move.l	(a2)+,d2
	move.l	(a2)+,d5
	move.w	(a2)+,d3
	addq.l	#8,a2
	addq.l	#2,a2
	bsr.w	fp_compare
	bne.s	.l0938a
	cmp.l	d5,d4
.l0938a:
	bcs.s	.l09394
	addq.w	#1,(sp)
	cmpi.w	#$7,(sp)
	bne.s	.l09378
.l09394:
	move.w	(sp),d7
	beq.s	.l09400
	dc.w	$be7c,$0007                     ; cmp.w	#$7,d7
	bne.s	.l093ae
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	.l09400
.l093ae:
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
.l09400:
	lea	atn_poly_double(pc),a2
	bsr.w	fp_odd_poly_double
	move.w	(sp)+,d7
	beq.s	atn_apply_sign
	dc.w	$be7c,$0007                     ; cmp.w	#$7,d7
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
	dc.w	$ce7c,$0001                     ; and.w	#$1,d7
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
;------------------------------------------------------------------------------
fp_sec_single:
	bsr.w	fp_cos_single

;------------------------------------------------------------------------------
; Single: d0/d1 = 1 / d0/d1.
;------------------------------------------------------------------------------
fp_recip_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SIN(x), single.
;------------------------------------------------------------------------------
fp_csc_single:
	bsr.w	fp_sin_single
	bra.s	fp_recip_single

;------------------------------------------------------------------------------
; 1/COS(x), double.
;------------------------------------------------------------------------------
fp_sec_double:
	bsr.w	fp_cos_double

;------------------------------------------------------------------------------
; Double: d0/d4/d1 = 1 / d0/d4/d1.
;------------------------------------------------------------------------------
fp_recip_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/SIN(x), double.
;------------------------------------------------------------------------------
fp_csc_double:
	bsr.w	fp_sin_double
	bra.s	fp_recip_double

;------------------------------------------------------------------------------
; ARCSIN single: ATN(x / SQR(1 - x^2)); +-pi/2 when |x| = 1. |x| > 1 -> error 5.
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
;------------------------------------------------------------------------------
fp_pi_half_signed:
	move.l	#$c90fdaa2,d0
	move.l	#$2168c236,d4
	moveq	#2,d1
	dc.w	$c67c,$0001                     ; and.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; ARCSIN double: ATN(x / SQR(1 - x^2)).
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
;------------------------------------------------------------------------------
fp_arccot_single:
	bsr.w	fp_atn_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOT double: pi/2 - ATN(x).
;------------------------------------------------------------------------------
fp_arccot_double:
	bsr.w	fp_atn_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; ARCCOS single: pi/2 - ARCSIN(x).
;------------------------------------------------------------------------------
fp_arccos_single:
	bsr.w	fp_arcsin_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOS double: pi/2 - ARCSIN(x).
;------------------------------------------------------------------------------
fp_arccos_double:
	bsr.s	fp_arcsin_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; SINH single: (e^x - e^-x) / 2.
;------------------------------------------------------------------------------
fp_sinh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single: halves d0/d1 (exponent - 1); underflow -> 0.
;------------------------------------------------------------------------------
fp_half_single:
	subq.w	#2,d1
	bvs.w	fp_zero_single
	rts

;------------------------------------------------------------------------------
; COSH single: (e^x + e^-x) / 2.
;------------------------------------------------------------------------------
fp_cosh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_add_single
	bra.s	fp_half_single

;------------------------------------------------------------------------------
; SINH double: (e^x - e^-x) / 2.
;------------------------------------------------------------------------------
fp_sinh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_rsub_double

;------------------------------------------------------------------------------
; Double: halves d0/d4/d1; underflow -> 0.
;------------------------------------------------------------------------------
fp_half_double:
	subq.w	#2,d1
	bvs.w	fp_zero_double
	rts

;------------------------------------------------------------------------------
; COSH double: (e^x + e^-x) / 2.
;------------------------------------------------------------------------------
fp_cosh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_add_double
	bra.s	fp_half_double

;------------------------------------------------------------------------------
; Single: d2/d3 = e^x, d0/d1 = e^-x.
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
;------------------------------------------------------------------------------
fp_sech_single:
	bsr.w	fp_cosh_single

;------------------------------------------------------------------------------
; Single: d0/d1 = 1 / d0/d1 (copy of fp_recip_single for the hyperbolic functions).
;------------------------------------------------------------------------------
fp_recip_single_2:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; CSCH single: 1/SINH(x).
;------------------------------------------------------------------------------
fp_csch_single:
	bsr.w	fp_sinh_single
	bra.s	fp_recip_single_2

;------------------------------------------------------------------------------
; TANH double: (e^x - e^-x) / (e^x + e^-x).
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
;------------------------------------------------------------------------------
fp_coth_double:
	bsr.s	fp_tanh_double

;------------------------------------------------------------------------------
; Double: 1 / d0/d4/d1 (for the hyperbolic functions).
;------------------------------------------------------------------------------
fp_recip_double_2:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; SECH double: 1/COSH(x).
;------------------------------------------------------------------------------
fp_sech_double:
	bsr.w	fp_cosh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; CSCH double: 1/SINH(x).
;------------------------------------------------------------------------------
fp_csch_double:
	bsr.w	fp_sinh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; ARSINH single: LN(x + SQR(x^2 + 1)).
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
	bra.s	fp_ln_single
	nop

;------------------------------------------------------------------------------
; LN single: x <= 0 -> Illegal function call (5). Mantissa scaled by sqrt(2), log2 polynomial
; ln_poly_single, + exponent, times ln 2.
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
; FIX double: truncates d0/d4/d1 towards zero (clears the fraction bits; |x| < 1 -> 0).
;------------------------------------------------------------------------------
fp_fix_double:
	move.w	d1,d6
	bmi.w	fp_zero_double
	lsr.w	#1,d6
	beq.w	fp_zero_double
	dc.w	$bc7c,$0040                     ; cmp.w	#$40,d6
	bcc.s	fp_fix_double_ret
	dc.w	$bc7c,$0020                     ; cmp.w	#$20,d6
	bcc.s	fp_fix_double_low
	moveq	#0,d4
	bra.s	fp_clear_fraction

;------------------------------------------------------------------------------
; FIX single: truncates d0/d1 towards zero (|x| < 1 -> 0).
;------------------------------------------------------------------------------
fp_fix_single:
	move.w	d1,d6
	bmi.w	fp_zero_single
	lsr.w	#1,d6
	beq.w	fp_zero_single
	dc.w	$bc7c,$0020                     ; cmp.w	#$20,d6
	bcc.s	fp_fix_single_done

;------------------------------------------------------------------------------
; Clears the fraction bits of the mantissa d0 for d6 integer bits (d6 = old mantissa).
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
	dc.w	$9c7c,$0020                     ; sub.w	#$20,d6
	lsr.l	d6,d7
	not.l	d7
	move.l	d4,d6
	and.l	d7,d4

;------------------------------------------------------------------------------
; rts (FIX double done).
;------------------------------------------------------------------------------
fp_fix_double_ret:
	rts

;------------------------------------------------------------------------------
; ARSINH double: LN(x + SQR(x^2 + 1)).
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
	bra.s	fp_ln_double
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
;------------------------------------------------------------------------------
fp_arcoth_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	bra.w	fp_artanh_single

;------------------------------------------------------------------------------
; ARCOTH double: ARTANH(1/x).
;------------------------------------------------------------------------------
fp_arcoth_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	fp_artanh_double

;------------------------------------------------------------------------------
; Returns single 1.0 (x^0).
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
	bne.s	.l09a4c
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bra.s	fp_pow_single_pos
.l09a4c:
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
	bne.s	.l09ac2
	cmp.l	d5,d4
	bne.s	.l09ac2
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bra.s	fp_pow_double_pos
.l09ac2:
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
	dc.w	$c27c,$0001                     ; and.w	#$1,d1
	bne.s	.l09afc
	moveq	#2,d1
	rts
.l09afc:
	moveq	#3,d1
	rts
	dc.w	$c27c,$fffe                     ; and.w	#$fffe,d1
	rts

;------------------------------------------------------------------------------
; RND(x) single: x = 0 -> the last value ($c4/$c8(a5)); x = 1 -> a new random number in [0,1);
; else INT(x * random).
;------------------------------------------------------------------------------
fp_rnd:
	tst.l	d0
	beq.s	.l09b2c
	dc.w	$b0bc,$8000,$0000               ; cmp.l	#$80000000,d0
	bne.s	.l09b18
	dc.w	$b27c,$0002                     ; cmp.w	#$2,d1
	beq.s	random_single
.l09b18:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.s	random_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	bsr.w	fp_int_single
	bra.s	rnd_store_last
.l09b2c:
	move.l	rnd_last(a5),d0
	move.w	$e8(a5),d1
	rts

;------------------------------------------------------------------------------
; XBIOS Random (24 bits) -> single in [0,1), stored as the last RND value.
;------------------------------------------------------------------------------
random_single:
	movem.l	a0-a2,-(sp)
	move.w	#$11,-(sp)
	trap	#14                             ; Random
	addq.l	#2,sp
	movem.l	(sp)+,a0-a2
	bsr.w	long_to_single
	tst.l	d1
	bmi.s	rnd_store_last
	dc.w	$927c,$0030                     ; sub.w	#$30,d1

;------------------------------------------------------------------------------
; Stores d0/d1 as the last RND value ($c4/$c8(a5)).
;------------------------------------------------------------------------------
rnd_store_last:
	move.l	d0,rnd_last(a5)
	move.w	d1,$e8(a5)

;------------------------------------------------------------------------------
; rts (FIX double: already an integer).
;------------------------------------------------------------------------------
fp_fix_double_done:
	rts

;------------------------------------------------------------------------------
; LOG(b, x) single: LN(d2/d3) / LN(d0/d1).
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

; Dead-key compositions for keyboard input: count, then (accented code, base letter) pairs: acute.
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
; Character output to a device channel (handle 1): device from the name letter at 3(a3):
; P -> 0 printer, V -> 1 AUX, C -> console, M -> 3 MIDI, other -> 4; BIOS Bconout.
;------------------------------------------------------------------------------
chan_out_device:
	move.b	3(a3),d1
	dc.w	$b23c,$0050                     ; cmp.b	#$50,d1
	beq.s	.l09c18
	dc.w	$b23c,$0056                     ; cmp.b	#$56,d1
	beq.s	.l09c1c
	dc.w	$b23c,$0043                     ; cmp.b	#$43,d1
	beq.w	print_char_screen
	dc.w	$b23c,$004d                     ; cmp.b	#$4d,d1
	beq.s	.l09c20
	moveq	#4,d1
	bra.s	.l09c1a
.l09c18:
	moveq	#0,d1
.l09c1a:
	bra.s	.l09c1e
.l09c1c:
	moveq	#1,d1
.l09c1e:
	bra.s	.l09c22
.l09c20:
	moveq	#3,d1
.l09c22:
	dc.w	$c07c,$00ff                     ; and.w	#$ff,d0
	move.w	d0,-(sp)
	move.l	d1,-(sp)
	bra.w	bconout_dev

;------------------------------------------------------------------------------
; Outputs d0 to the channel $2ea(a5) (negative: printer): keeps the POS column ($2d2(a5)+n),
; buffers file output (Fwrite when the buffer is full). Errors 56, 54.
;------------------------------------------------------------------------------
chan_out_char:
	move.w	print_channel(a5),d1
	bmi.w	.l09cce
	subq.w	#1,d1
	lea	channel_column_1(a5),a0
	adda.w	d1,a0
	moveq	#-1,d2
	moveq	#1,d3
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0
	bcc.s	.l09c68
	moveq	#-8,d2
	moveq	#8,d3
	dc.w	$b03c,$0009                     ; cmp.b	#$9,d0
	beq.s	.l09c68
	moveq	#0,d2
	moveq	#0,d3
	dc.w	$b03c,$000d                     ; cmp.b	#$d,d0
	beq.s	.l09c68
	moveq	#-1,d2
	dc.w	$b03c,$0008                     ; cmp.b	#$8,d0
	bne.s	.l09c68
	tst.b	(a0)
	sne	d3
.l09c68:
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
	bne.s	.l09cb4
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)                      ; Fwrite of the full buffer
	bsr.w	gemdos_rw_checked
	adda.w	#$c,sp
	clr.w	d1
.l09cb4:
	move.w	d1,$e(a3)
	movem.l	(sp)+,d0-d7/a0-a6
	rts
.l09cbe:
	subq.w	#1,(a0)
	bcc.s	bconout_printer
	clr.w	(a0)
	bra.s	bconout_printer
.l09cc6:
	addq.w	#8,(a0)
	andi.w	#$fff8,(a0)
	bra.s	bconout_printer
.l09cce:
	dc.w	$c07c,$00ff                     ; and.w	#$ff,d0
	lea	printer_column(a5),a0
	dc.w	$b03c,$007f                     ; cmp.b	#$7f,d0
	beq.s	.l09cbe
	addq.w	#1,(a0)
	dc.w	$b03c,$0020                     ; cmp.b	#$20,d0
	bcc.s	lprint_translate
	subq.w	#1,(a0)
	dc.w	$b03c,$0008                     ; cmp.b	#$8,d0
	beq.s	.l09cbe
	dc.w	$b03c,$0009                     ; cmp.b	#$9,d0
	beq.s	.l09cc6
	dc.w	$b03c,$000d                     ; cmp.b	#$d,d0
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
	bne.s	.l09d10
	bsr.w	check_events_stub
.l09d10:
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
.l09d24:
	cmp.b	(a3)+,d0
	dbeq	d1,.l09d24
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
;------------------------------------------------------------------------------
print_space:
	move.l	d0,-(sp)

;------------------------------------------------------------------------------
; Outputs a space, restores d0.
;------------------------------------------------------------------------------
print_space_tail:
	moveq	#32,d0
	bsr.s	print_char_2
	move.l	(sp)+,d0
	rts

;------------------------------------------------------------------------------
; Prints ESC followed by the character d0 (VT52 sequence).
;------------------------------------------------------------------------------
print_esc:
	move.l	d0,-(sp)
	moveq	#27,d0
	bsr.s	print_char_2
	move.l	(sp)+,d0

;------------------------------------------------------------------------------
; Prints the character d0 to the current output; uses the CMD channel $2f0(a5) when set
; (as the PRINT # channel $2ee(a5)).
;------------------------------------------------------------------------------
print_char_2:
	tst.w	cmd_channel(a5)                        ; CMD channel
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
	beq.s	.l09e04
	sf	output_paused(a5)
	bra.s	.l09e20
.l09e04:
	tst.b	key_event_pending(a5)
	beq.s	.l09e20
	move.w	d0,-(sp)
	subq.b	#1,events_disabled(a5)
	bsr.w	poll_keyboard_stub
	addq.b	#1,events_disabled(a5)
	bmi.s	.l09e1e
	bsr.w	check_events_stub
.l09e1e:
	move.w	(sp)+,d0
.l09e20:
	tst.b	output_paused(a5)
	bne.s	print_char_screen
	moveq	#0,d1
	move.b	d0,d1
	tst.b	vt52_esc_state(a5)
	beq.s	.l09e66
	cmpi.b	#$ff,vt52_esc_state(a5)
	bne.s	.l09e60
	lea	vt52_escape_table(pc),a0
	movea.l	a0,a1
.l09e3e:
	move.w	(a0)+,d2
	beq.s	.l09e5a
	move.w	(a0)+,d3
	cmp.b	d2,d1
	bne.s	.l09e3e
	lsr.w	#8,d2
	move.b	d2,vt52_esc_state(a5)
	tst.w	d3
	beq.s	.l09e58
	movea.l	a1,a2
	adda.w	d3,a2
	jsr	(a2)
.l09e58:
	bra.s	.l09e90
.l09e5a:
	sf	vt52_esc_state(a5)
	bra.s	.l09e90
.l09e60:
	subq.b	#1,vt52_esc_state(a5)
	bra.s	.l09e90
.l09e66:
	tst.b	raw_next(a5)
	bne.s	.l09e82
	dc.w	$b23c,$0001                     ; cmp.b	#$1,d1
	bne.s	.l09e78
	st	raw_next(a5)
	bra.s	.l09e9e
.l09e78:
	dc.w	$b23c,$001b                     ; cmp.b	#$1b,d1
	seq	vt52_esc_state(a5)
	bra.s	.l09e90
.l09e82:
	sf	raw_next(a5)
	move.w	d1,-(sp)
	move.l	#$30005,-(sp)                   ; Bconout(5): raw character
	bra.s	.l09e98
.l09e90:
	move.w	d1,-(sp)
	move.l	#$30002,-(sp)                   ; Bconout(2): console
.l09e98:
	bsr.w	rt_bios
	addq.l	#6,sp
.l09e9e:
	movem.l	(sp)+,d0-d7/a0-a6
	rts

; VT52 escape table of print_char_screen: entries (word: parameter count << 8 | command char, word: handler
; offset from the table or 0), 0-terminated. Tracks ESC Y (2 parameters) and ESC b/c (1); the ESC e/f handlers
; (at the end of the table) set/clear the cursor-on flag $9c8(a5).
vt52_escape_table:
	dc.w	$0041,$0000,$0042,$0000,$0043,$0000,$0044,$0000
	dc.w	$0045,$0000,$0048,$0000,$0049,$0000,$004a,$0000
	dc.w	$004b,$0000,$004c,$0000,$004d,$0000,$0259,$0000
	dc.w	$0162,$0000,$0163,$0000,$0064,$0000,$0065,$0064
	dc.w	$0066,$006a,$006a,$0000,$006b,$0000,$006c,$0000
	dc.w	$006f,$0000,$0070,$0000,$0071,$0000,$0076,$0000
	dc.w	$0077,$0000,$50ed,$09c8,$4e75,$51ed,$09c8,$4e75 ; ESC e handler (st cursor_on(a5); rts) and ESC f handler (sf
                                                ;   cursor_on(a5); rts), table+$64 / +$6a

;------------------------------------------------------------------------------
; Bell: BIOS Bconout(2, 7).
;------------------------------------------------------------------------------
ring_bell:
	move.w	#$7,-(sp)
	pea	$30002                          ; Bconout(2, 7): bell
	trap	#13                             ; BIOS, BIOS Bconout(2, 7)
	addq.l	#6,sp
	rts
	dc.w	$48e7,$8010,$f213,$4800,$f200,$0420,$f21b,$6800
	dc.w	$51c8,$fff2,$4cdf,$0801,$4e75

;------------------------------------------------------------------------------
; Offset of the FPU matrix element (d4, d5) in the matrix a3: d3 = (d4 * dim + d5) * 12
; (dim = the word at -2(a3)).
;------------------------------------------------------------------------------
mat_elem_offset_fpu:
	moveq	#0,d3
	move.w	-$2(a3),d3
	dc.w	$cabc,$0000,$ffff               ; and.l	#$ffff,d5
	mulu.w	d4,d3
	add.l	d5,d3
	lsl.l	#2,d3
	move.l	d6,-(sp)
	move.l	d3,d6
	add.l	d6,d3
	add.l	d6,d3
	move.l	(sp)+,d6
	rts
	move.l	a5,-(sp)
	lea	a5_base(pc),a5
	not.b	mat_det_neg(a5)
	movea.l	(sp)+,a5
	movem.l	d0-d7/a0-a3,-(sp)
	movea.l	a3,a0
	movea.l	a3,a1
	move.l	d4,d6
	move.l	d7,d4
	moveq	#0,d5
	bsr.w	mat_elem_offset_fpu
	adda.l	d3,a0
	move.l	d6,d4
	moveq	#0,d5
	bsr.w	mat_elem_offset_fpu
	adda.l	d3,a1
	move.l	d0,d6
.l09f88:
	movem.l	(a0),d0-d2
	movem.l	(a1),d3-d5
	movem.l	d0-d2,(a1)
	movem.l	d3-d5,(a0)
	lea	$c(a0),a0
	lea	$c(a1),a1
	dbra	d6,.l09f88
	movem.l	(sp)+,d0-d7/a0-a3
	rts

;------------------------------------------------------------------------------
; Copies the FPU matrix a0 (dimension d0, 12-byte elements plus its 4-byte header) to a temporary block
; (str_alloc_long); a3 = the copy's data.
;------------------------------------------------------------------------------
mat_copy_to_temp_fpu:
	movem.l	d0-d7/a0-a2,-(sp)
	move.w	d0,d4
	move.w	d0,d5
	movea.l	a0,a3
	bsr.w	mat_elem_offset_fpu
	move.l	d3,d1
	dc.w	$d2bc,$0000,$0010               ; add.l	#$10,d1
	bsr.w	str_alloc_long
	subq.l	#4,a3
	lsr.l	#1,d1
.l09fc8:
	move.w	(a3)+,(a0)+
	subq.l	#1,d1
	bne.s	.l09fc8
	movea.l	d0,a3
	addq.l	#4,a3
	movem.l	(sp)+,d0-d7/a0-a2
	rts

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
.l0a008:
	addq.w	#1,d0
.l0a00a:
	bsr.w	using_next_char
	bcc.s	.l0a038
	dc.w	$b23c,$005f                     ; cmp.b	#$5f,d1
	beq.s	.l0a008
	dc.w	$b23c,$0023                     ; cmp.b	#$23,d1
	bne.s	.l0a020
	move.b	d2,-$1e(a3)
.l0a020:
	dc.w	$b23c,$002c                     ; cmp.b	#$2c,d1
	bne.s	.l0a02c
	dc.w	$d87c,$0100                     ; add.w	#$100,d4
	move.b	d2,d4
.l0a02c:
	cmp.b	d5,d1
	bne.s	.l0a00a
	dc.w	$d67c,$0100                     ; add.w	#$100,d3
	move.b	d2,d3
	bra.s	.l0a00a
.l0a038:
	subq.w	#1,d2
	move.w	d2,format_length(a5)
	addq.w	#1,d2
	tst.w	d3
	beq.s	.l0a060
	tst.w	d4
	beq.s	.l0a068
	cmp.b	d3,d4
	bcs.s	.l0a050
	move.w	d4,d3
	swap	d5
.l0a050:
	move.b	d5,-$1f(a3)
	swap	d5
	move.b	d5,-$24(a3)
	move.b	d3,-$26(a3)
	bra.s	.l0a07c
.l0a060:
	tst.w	d4
	beq.s	.l0a07c
	move.w	d4,d3
	swap	d5
.l0a068:
	dc.w	$b67c,$0200                     ; cmp.w	#$200,d3
	bcc.s	.l0a078
	move.b	d3,-$26(a3)
	move.b	d5,-$1f(a3)
	bra.s	.l0a07c
.l0a078:
	move.b	d5,-$24(a3)
.l0a07c:
	moveq	#-2,d0
	moveq	#0,d2
	moveq	#0,d4
.l0a082:
	addq.w	#1,d0
.l0a084:
	bsr.w	using_next_char
	bcc.w	.l0a17a
.l0a08c:
	dc.w	$b23c,$005e                     ; cmp.b	#$5e,d1
	bne.s	.l0a0ac
	addq.b	#1,-$20(a3)
	cmpi.b	#$5e,-$1(a1,d0.w)
	beq.s	.l0a084
	tst.b	-$25(a3)
	bne.w	err_syntax
	move.b	d2,-$25(a3)
	bra.s	.l0a084
.l0a0ac:
	dc.w	$b23c,$005f                     ; cmp.b	#$5f,d1
	bne.s	.l0a0ba
	move.b	1(a1,d0.w),0(a3,d2.w)
	bra.s	.l0a082
.l0a0ba:
	dc.w	$b23c,$002a                     ; cmp.b	#$2a,d1
	bne.s	.l0a0ec
	tst.b	-$26(a3)
	beq.s	.l0a0ce
	cmp.b	-$26(a3),d2
	bcc.w	err_syntax
.l0a0ce:
	addq.b	#2,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	bsr.w	using_next_char
	bcc.w	err_syntax
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	move.b	d1,-$23(a3)
	bra.s	.l0a084
.l0a0ec:
	dc.w	$b23c,$002d                     ; cmp.b	#$2d,d1
	beq.s	.l0a0fe
	dc.w	$b23c,$002b                     ; cmp.b	#$2b,d1
	bne.s	.l0a13c
	move.b	#$1,-$21(a3)
.l0a0fe:
	move.b	d2,-$22(a3)
	tst.b	-$28(a3)
	bne.w	.l0a084
	tst.b	-$27(a3)
	bpl.w	.l0a084
	bsr.s	using_next_char
	bcc.w	err_syntax
	dc.w	$b23c,$0023                     ; cmp.b	#$23,d1
	beq.s	.l0a126
	dc.w	$b23c,$002a                     ; cmp.b	#$2a,d1
	bne.w	.l0a08c
.l0a126:
	clr.b	-$22(a3)
	addq.b	#1,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	subq.b	#1,-$1e(a3,d4.w)
	addq.w	#1,d4
	bra.w	.l0a08c
.l0a13c:
	dc.w	$b23c,$0023                     ; cmp.b	#$23,d1
	bne.s	.l0a164
.l0a142:
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	tst.b	-$26(a3)
	beq.s	.l0a15c
	cmp.b	-$26(a3),d2
	bcs.s	.l0a15c
	addq.b	#1,-$27(a3)
	bra.w	.l0a084
.l0a15c:
	addq.b	#1,-$28(a3)
	bra.w	.l0a084
.l0a164:
	cmp.b	-$24(a3),d1
	beq.s	.l0a142
	cmp.b	-$1f(a3),d1
	bne.w	.l0a084
	cmp.b	-$26(a3),d2
	beq.w	.l0a084
.l0a17a:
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
.l0a1a6:
	addq.l	#1,d0
	move.b	1(a2,d0.w),d2
	beq.s	.l0a1c0
	dc.w	$b43c,$002e                     ; cmp.b	#$2e,d2
	beq.s	.l0a1c0
	dc.w	$b43c,$0045                     ; cmp.b	#$45,d2
	beq.s	.l0a1c0
	dc.w	$b43c,$0044                     ; cmp.b	#$44,d2
	bne.s	.l0a1a6
.l0a1c0:
	move.b	-$28(a3),d1
	tst.w	d0
	bne.s	.l0a1d0
	move.b	#$30,(a2)
	addq.l	#1,d0
	subq.w	#1,a2
.l0a1d0:
	move.w	d0,d6
	sub.w	d0,d1
	tst.b	-$24(a3)
	beq.s	.l0a1e8
	subq.l	#1,d0
	divu.w	#$3,d0
	move.w	d0,d5
	swap	d0
	move.w	d0,d6
	sub.w	d5,d1
.l0a1e8:
	tst.w	d1
	bmi.w	.l0a2c6
	bne.s	.l0a1fa
	tst.b	-$22(a3)
	beq.w	.l0a2c6
	bra.s	.l0a20c
.l0a1fa:
	move.w	d1,d0
	subq.w	#1,d0
.l0a1fe:
	move.b	-$1e(a3,d0.w),d2
	move.b	-$23(a3),0(a3,d2.w)
	dbra	d0,.l0a1fe
.l0a20c:
	move.w	#$20,d3
	move.b	-$22(a3),d2
	bne.s	.l0a21e
	move.b	-$1f(a3,d1.w),d2
	move.b	-$23(a3),d3
.l0a21e:
	move.b	using_sign(a5),0(a3,d2.w)
	addq.w	#1,a2
	cmpi.b	#$2d,using_sign(a5)
	beq.s	.l0a23e
	move.b	d3,0(a3,d2.w)
	tst.b	-$21(a3)
	beq.s	.l0a23e
	move.b	#$2b,0(a3,d2.w)
.l0a23e:
	tst.b	-$24(a3)
	bne.s	.l0a254
	clr.w	d5
	bra.s	.l0a25e
.l0a248:
	move.b	-$1e(a3,d1.w),d2
	move.b	-$24(a3),0(a3,d2.w)
	addq.w	#1,d1
.l0a254:
	move.b	-$1e(a3,d1.w),d2
	move.b	(a2)+,0(a3,d2.w)
	addq.w	#1,d1
.l0a25e:
	dbra	d6,.l0a254
	moveq	#2,d6
	dbra	d5,.l0a248
	tst.b	-$26(a3)
	beq.s	.l0a29c
	move.b	-$27(a3),d7
	cmpi.b	#$2e,(a2)+
	bne.s	.l0a288
.l0a278:
	move.b	(a2)+,d3
	beq.s	.l0a288
	dc.w	$b63c,$0045                     ; cmp.b	#$45,d3
	beq.s	.l0a288
	dc.w	$b63c,$0044                     ; cmp.b	#$44,d3
	bne.s	.l0a28e
.l0a288:
	subq.l	#1,a2
	move.b	#$30,d3
.l0a28e:
	move.b	-$1e(a3,d1.w),d2
	addq.w	#1,d1
	move.b	d3,0(a3,d2.w)
	dbra	d7,.l0a278
.l0a29c:
	move.b	-$25(a3),d3
	beq.s	.l0a2ee
.l0a2a2:
	move.b	(a2)+,d0
	dc.w	$b03c,$0045                     ; cmp.b	#$45,d0
	beq.s	.l0a2b0
	dc.w	$b03c,$0044                     ; cmp.b	#$44,d0
	bne.s	.l0a2a2
.l0a2b0:
	subq.l	#1,a2
	move.b	(a2)+,0(a3,d3.w)
	move.b	-$20(a3),d2
	subq.w	#1,d2
	move.l	a2,d7
.l0a2be:
	tst.b	(a2)+
	dbeq	d2,.l0a2be
	beq.s	.l0a2dc
.l0a2c6:
	clr.w	d0
	move.b	-$1e(a3),d0
	move.b	#$25,0(a3,d0.w)
	rts
.l0a2d4:
	addq.w	#1,d3
	move.b	#$20,0(a3,d3.w)
.l0a2dc:
	dbra	d2,.l0a2d4
	movea.l	d7,a2
.l0a2e2:
	addq.w	#1,d3
	move.b	(a2)+,d0
	beq.s	.l0a2ee
	move.b	d0,0(a3,d3.w)
	bra.s	.l0a2e2
.l0a2ee:
	rts

;------------------------------------------------------------------------------
; Matrix: d3 = byte offset of element (d0, d4) (row length at -4(a3)): 6 bytes per element for
; singles ($33a(a5) set), 10 for doubles.
;------------------------------------------------------------------------------
mat_elem_offset:
	move.l	d2,-(sp)
	moveq	#0,d3
	move.l	-$4(a3),d3
	dc.w	$c0bc,$0000,$ffff               ; and.l	#$ffff,d0
	mulu.w	d4,d3
	add.l	d0,d3
	move.l	d3,-(sp)
	add.l	d3,d3
	tst.b	mat_type(a5)
	bne.s	.l0a30e
	add.l	d3,d3
.l0a30e:
	add.l	(sp)+,d3
	add.l	d3,d3
	move.l	(sp)+,d2
	rts

;------------------------------------------------------------------------------
; Matrix: swaps rows d0 and d5 (columns 0..$a0(a5)-1) and toggles the determinant sign $33d(a5).
;------------------------------------------------------------------------------
mat_swap_rows:
	movem.l	d0-d6/a4,-(sp)
	moveq	#0,d4
.l0a31c:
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
	bne.s	.l0a356
	move.l	6(a3,d3.l),d6
	move.l	6(a3,a4.l),6(a3,d3.l)
	move.l	d6,6(a3,a4.l)
.l0a356:
	addq.w	#1,d4
	cmp.w	mat_size(a5),d4
	bcs.s	.l0a31c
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
.l0a38a:
	move.w	mat_col(a5),d4
	move.w	d4,d0
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	bne.s	.l0a3d0
.l0a39a:
	addq.w	#1,d0
	cmp.w	mat_size(a5),d0
	bcs.s	.l0a3ae
	tst.b	mat_invert_flag(a5)
	bne.w	err_matrix_not_regular
	bra.w	fp_zero_double
.l0a3ae:
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	beq.s	.l0a39a
	move.w	d4,d5
	bsr.w	mat_swap_rows
	tst.b	mat_invert_flag(a5)
	beq.s	.l0a3d0
	move.l	a3,-(sp)
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_swap_rows
	movea.l	(sp)+,a3
.l0a3d0:
	move.w	mat_row(a5),d0
.l0a3d4:
	move.w	mat_col(a5),d4
	cmp.w	d0,d4
	bne.s	.l0a3e8
	addq.w	#1,d0
	move.w	d0,mat_row(a5)
	cmp.w	mat_size(a5),d0
	bcc.s	.l0a438
.l0a3e8:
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
	beq.s	.l0a42a
	move.l	a3,-(sp)
	movea.l	mat_inverse(a5),a3
	bsr.w	mat_eliminate_row
	movea.l	(sp)+,a3
.l0a42a:
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	mat_size(a5),d0
	bcs.s	.l0a3d4
.l0a438:
	addq.w	#1,mat_col(a5)
	clr.w	mat_row(a5)
	move.w	mat_col(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.w	.l0a38a
	clr.w	mat_col(a5)
	clr.w	mat_row(a5)
	clr.w	d0
	clr.w	d4
	tst.b	mat_invert_flag(a5)
	bne.w	mat_inv_normalize
	bsr.s	mat_load_elem
.l0a462:
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,mat_col(a5)
	move.w	mat_col(a5),d4
	move.w	d4,d0
	cmp.w	mat_size(a5),d0
	bcc.s	.l0a48e
	bsr.w	mat_elem_offset
	move.l	2(a3,d3.l),d2
	move.l	6(a3,d3.l),d5
	move.w	0(a3,d3.l),d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	mat_mul_elem
	bra.s	.l0a462
.l0a48e:
	movem.l	(sp)+,d0-d1/d4
	tst.b	mat_det_neg(a5)
	beq.s	.l0a49c
	eori.w	#$1,d1
.l0a49c:
	clr.w	d6
	move.b	mat_type(a5),d6
	rts

;------------------------------------------------------------------------------
; Matrix: multiply (single or double per $33a(a5)).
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
;------------------------------------------------------------------------------
mat_add_elem:
	tst.b	mat_type(a5)
	bne.w	fp_add_single
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Matrix: loads element (d0, d4) into d0/d4/d1.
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
	move.w	#$0,$d8(a5)
	movem.l	d0-d1/d4,-(sp)
	move.w	$d8(a5),d4
.l0a4f8:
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
	exg	a3,a4
	adda.l	a4,a3
	move.w	(a3)+,d3
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	bsr.s	mat_rsub_elem
	movem.l	(sp)+,a3-a4
	exg	a3,a4
	bsr.w	mat_store_elem
	addq.w	#1,$d8(a5)
	move.w	$d8(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.s	.l0a4f8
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
;------------------------------------------------------------------------------
mat_row_op:
	movem.l	d0-d1/d4,-(sp)
	clr.w	$d8(a5)
	move.w	$d8(a5),d4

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
	addq.w	#1,$d8(a5)
	move.w	$d8(a5),d4
	cmp.w	mat_size(a5),d4
	bcs.s	mat_row_op_loop
	movem.l	(sp)+,d0-d1/d4
	rts

;------------------------------------------------------------------------------
; Matrix: stores d0/d4/d1 at a3+a4 (no d4 for singles).
;------------------------------------------------------------------------------
mat_store_elem:
	move.l	a3,-(sp)
	adda.l	a4,a3
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	tst.b	mat_type(a5)
	bne.s	.l0a5d0
	move.l	d4,(a3)+
.l0a5d0:
	movea.l	(sp)+,a3
	rts

;------------------------------------------------------------------------------
; Raises error 47: Matrix not regular.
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
.l0a5ec:
	move.w	(a3)+,(a0)+
	subq.l	#1,d1
	bne.s	.l0a5ec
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
	bcs.s	.l0a602
	move.l	d2,d0
.l0a602:
	lsr.l	#1,d0
.l0a604:
	move.w	(a2)+,(a0)+
	subq.l	#1,d0
	bne.s	.l0a604
	rts
	dc.w	$0000

text_end:

	end
