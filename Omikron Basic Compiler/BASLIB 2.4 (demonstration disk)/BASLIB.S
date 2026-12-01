; BASLIB  -  Omikron BASIC runtime library (OMIKRON.BASLIB 2.4 (C) 1988 ASY)
;
; Devpac source, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives BASLIB byte for byte:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o BASLIB BASLIB.S
;
; The runtime library that the programs of the compiler load at start-up (OMIKRON.BASLIB 2.4 (C) 1988 ASY).
;
; (-Fbin: the program header is written in the source, the library being marked as needing
; no relocation by GEMDOS (the word $ffff ending its header), which -Ftos does not write.)
;
; Found on the OMIKRON demonstration disk (DEMONSTR.ATY, from The Beginners Guide to STOS Basic), beside
; the OMIKRON BASIC V2.2 interpreter and demo programs compiled to load it.  It names itself 2.4, as the
; library of the 2.4E compiler does, but it is another build: its code before the jump table is longer
; ($8a24 bytes to $8a1a) and its data after it shorter (text $a01e to $a1d4).  Nothing in it dates it
; against that build.
;
; Names and descriptions of internal routines carried from the routines whose code matches in: 2.4E (576), 3.00 (2).
;
; The library starts with lea -2(pc),a6 and a bra.w over the code that moves everything from a5_base on up by
; $1380, clearing the room it leaves: that is the runtime's variable area, which a compiled program reaches
; through a5.  After it, at $1380(a5), is the jump table: a bra.w to each routine.  A program calls routine n
; as jsr $1388+4*n(a5); rt_xxx names the routine entry n+2 jumps to, after what its code does (the same
; numbering in every library).  The other routines are named after what they do too; a header that says
; "piece $xxx" gives the part of the library CUTLIB keeps or leaves out as a whole (from the CUTLIB tables).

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
wplatch_ptr	equ	$f6			; pointer to the floppy write-protect/media-change table
mouse_buttons_ptr	equ	$fa		; address (-4) of the Line-A mouse state; word +4 = mouse hide count
mouse_buttons_last	equ	$fe		; last mouse button state (for ON MOUSEBUT)
sprite_table	equ	$100			; 8 software sprite records of $18 bytes ($110..$1d0), drawn in the VBL
channel_table	equ	$1c0			; file/device channel records, 16 bytes per channel number (n-1)
channel_buffers	equ	$1c8			; channel buffer pointers (channel_table + 8), used by FIELD strings
chan_column	equ	$2c0			; per-channel output column (cleared by OPEN)
load_handle	equ	$2d0			; GEMDOS handle of the file being loaded/saved/copied (closed on errors)
lpos	equ	$2d2				; printer column (LPOS)
char_country	equ	$2d4			; country code set by MODE "x" (character set/keyboard)
input_channel	equ	$2d8			; current input channel number (0 = keyboard)
output_channel	equ	$2da			; PRINT # output channel (0 = screen)
cmd_channel	equ	$2dc			; CMD output channel
err_number	equ	$2de			; number of the last error (ERR)
erl	equ	$2e0				; line number of the last error (ERL)
err_msg_ptr	equ	$2e6			; address of the error message text
err_msg_len	equ	$2ea			; length of the error message
resume_pc	equ	$2ec			; statement address for RESUME
resume_sp	equ	$2f0			; stack pointer for RESUME
input_pos	equ	$2f4			; position of the next item in the INPUT line (0 = read a new line)
date_mode	equ	$2f6			; DATE$ country code (0 US, 1 GB, 2 D, 3 F ...), first word of the OM-BASIC.INF data; the usp for AES/VDI traps is set just below
key_event_pending	equ	$2fc		; set when key/mouse/HELP events must be dispatched
timer_event_pending	equ	$2fd		; set when the ON TIMER handler must be checked
defsng_flag	equ	$2fe			; when set STR$/PRINT of an integer treat it as a single
using_saved_flag	equ	$2ff		; saved $32a(a5) of the USING statement
line_input_flag	equ	$300			; set for LINE INPUT
dead_key	equ	$301			; pending dead (accent) key in the line editor
dead_key_shown	equ	$302			; set when the dead key was echoed
insert_mode	equ	$303			; line editor insert mode flag
chain_pending	equ	$304			; set when a CHAIN program must be Pexec'd at exit
det_type	equ	$305			; DET matrix element type
mat_inv_flag	equ	$306			; set for MAT INV
mat_det_negate	equ	$307			; MAT: row swaps made the determinant negative
using_sign_char	equ	$308			; PRINT USING: sign character of the number
ikbd_peek_flag	equ	$309			; when set the ACIA hook stores raw IKBD bytes in the key buffer
help_pressed	equ	$30a			; HELP was pressed (for ON HELP)
output_paused	equ	$30c			; CTRL-S pause flag (CTRL-Q clears)
in_on_error	equ	$30e			; set while the ON ERROR handler runs
keep_strtemp_size	equ	$30f		; when set CLEAR keeps $350(a5)
rad_mode	equ	$310			; set for RAD (angles in radians), clear for DEG
break_off	equ	$311			; set when CTRL-C must not raise Break
in_event_handler	equ	$312		; set while an event handler runs
data_ptr	equ	$314			; current READ pointer into the DATA lines
common_list_size	equ	$318		; size of the COMMON variable list kept by CHAIN
strtemp_size	equ	$31c			; size reserved for string temporaries at the top of the string area
malloc_chain	equ	$320			; chain of blocks Malloc'ed by the program (Mfree'd by CLEAR)
on_mousebut_handler	equ	$344		; address of the ON MOUSEBUT handler (0 = none)
on_help_handler	equ	$348			; address of the ON HELP handler (0 = none)
on_error_handler	equ	$34c		; address of the ON ERROR GOTO handler (0 = none)
on_key_handler	equ	$350			; address of the ON KEY handler (0 = none)
on_timer_handler	equ	$354		; address of the ON TIMER handler (0 = none)
on_timer_due	equ	$358			; _hz_200 time when the ON TIMER handler runs next
on_timer_interval	equ	$35c		; ON TIMER interval in 200 Hz ticks
dta	equ	$360				; DTA used by OPEN "F" / directory searches (44 bytes)
dta_size	equ	$37a			; file size in the DTA at $374 (name at $392, attribute at $389)
fkey_strings	equ	$38c			; function key strings, 32 bytes each (F1-F10, SHIFT F1-F10)
keybuf_head	equ	$60c			; write index into the key buffer
keybuf_tail	equ	$60e			; read index into the key buffer
keybuf	equ	$610				; key ring buffer (longs: scancode<<16 | ascii)
ap_id	equ	$710				; AES application id
gem_pb	equ	$712				; AES/VDI parameter block (pointers to the arrays)
aes_control	equ	$72a			; AES control array (opcode at $4be, counts at $4c0..)
aes_control_counts	equ	$72c		; control[1..4] of the AES call (intin/intout/addrin/addrout counts)
vdi_control	equ	$734			; VDI control array (opcode, n ptsin at +2, n intin at +6)
input_line	equ	$742			; VDI ptsin area, also the INPUT line / file name buffer
chain_hdr	equ	$744			; program header read by CHAIN (in the $4de buffer)
aes_intin	equ	$760			; AES intin array
aes_addrin	equ	$774			; AES addrin array
aes_intout	equ	$77e			; AES intout array (intout[0] at $51a, intout[1] at $51c)
path_buffer	equ	$7c2			; file name buffer: CHAIN/RUN program name, FILESELECT path
fsel_name	equ	$802			; file name buffer for FILESELECT
using_saved_state	equ	$846		; USING state saved by the USING statement
using_state	equ	$84a			; current USING format position/state
num_fixed_form	equ	$84b			; number output: fixed form (USING without ^^^^)
fmt_len	equ	$84c				; PRINT USING: length of the format / reformatted number text
fmt_buf	equ	$84e				; PRINT USING: address of the format descriptor / reformatted number text
saved_conterm	equ	$852			; conterm value at start
using_fmt_buf	equ	$87b			; parsed USING format of the USING statement
vdi_intin	equ	$97c			; VDI intin array
aes_used	equ	$aa3			; set when the AES was initialised (appl_exit at END)
screen_base	equ	$aa4			; screen address (_v_bas_ad at start)
text_screen_buf	equ	$aa8			; the 80x25 text screen buffer
font_8x16	equ	$1278			; address of the 8x16 system font data (the init stack top before that)
cursor_ptr	equ	$1284			; console cursor pointer in the text buffer
cur_window	equ	$1288			; pointer to the current screen/window record (cursor-on flag at +$b)
window_records	equ	$128e			; three screen records of $1e bytes (SCREEN 0-2): cursor, colours, resolution, screen base (+$12), columns, rows
screen0_base	equ	$12a0			; screen address of screen record 0 (the logical screen used by sprites/graphics)
linea_base	equ	$12be			; Line-A variable base - 6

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
	trap	#1                              ; Pexec, Pexec(0, $55e(a5) name, cmdline)
	clr.l	(sp)
	trap	#1                              ; GEMDOS, Pterm0
	illegal

; Replacement VBL interrupt handler (installed at $70): bumps _frclock, honours vblsem, saves all registers
; and sets a5; falls into the sprite draw, cursor blink, floppy check, VBL queue and screen dump parts.
vbl_handler:
	dc.w	$52b8,$0466,$5378,$0452,$6b00,$0598,$48e7,$fffe
	dc.w	$4bfa,$7606

; VBL part: redraws the 8 software sprites (SPRITE) held in the table $110..$1d0(a5) ($18 bytes each):
; first restores the saved background of the sprites to move, then saves the background and draws each
; sprite (16x16 or 32x32, per resolution) with its mask and colour planes.
vbl_draw_sprites:
	dc.w	$4ded,$01c0,$7a07,$2266,$2066,$3e26,$660e,$9cfc
	dc.w	$000e,$51cd,$fff2,$7a07,$6000
	dc.b	$01
	dc.b	'(BVUGn<g'
	dc.b	$04,$78,$01,$60,$02,$78,$03,$7c,$48,$dc,$46,$20,$d9,$20,$d9,$20
	dc.b	$d9,$20,$d9,$d1,$c6,$20,$d9,$20,$d9,$20,$d9,$20,$d9,$d1,$c6,$20
	dc.b	$d9,$20,$d9,$20,$d9,$20,$d9,$d1,$c6,$20,$d9,$20,$d9,$20,$d9,$20
	dc.b	$d9,$d1,$c6,$51,$cc,$ff,$d6,$60,$00,$00,$d6,$55,$47,$6e,$54,$67
	dc.b	$26,$78,$01,$7c,$4c,$dc,$46,$20,$d9,$20,$d9,$d1,$c6,$20,$d9,$20
	dc.b	$d9,$d1,$c6,$20,$d9,$20,$d9,$d1,$c6,$20,$d9,$20,$d9,$d1,$c6,$51
	dc.b	$cc,$ff,$e6,$60,$00,$00,$aa,$78,$03,$7c,$4a,$dc,$46,$20,$d9,$20
	dc.b	$d9,$20,$d9,$d1,$c6,$20,$d9,$20,$d9,$20,$d9,$d1,$c6,$20,$d9,$20
	dc.b	$d9,$20,$d9,$d1,$c6,$20,$d9,$20,$d9,$20,$d9,$d1,$c6,$51,$cc,$ff
	dc.b	$de,$60,$7c,$55,$47,$67,$40,$20,$99,$21,$59,$00,$50,$21,$59,$00
	dc.b	$a0,$21,$59,$00,$f0,$21,$59,$01,$40,$21,$59,$01,$90,$21,$59,$01
	dc.b	$e0,$21,$59,$02,$30,$21,$59,$02,$80,$21,$59,$02,$d0,$21,$59,$03
	dc.b	$20,$21,$59,$03,$70,$21,$59,$03,$c0,$21,$59,$04,$10,$21,$59,$04
	dc.b	$60,$21,$59,$04,$b0,$60,$38,$78,$03,$7c,$4a,$20,$d9,$30,$d9,$d1
	dc.b	$c6,$20,$d9,$30,$d9,$d1,$c6,$20,$d9,$30,$d9,$d1,$c6,$20,$d9,$30
	dc.b	$d9,$d1,$c6,$20,$d9,$30,$d9,$d1,$c6,$20,$d9,$30,$d9,$d1,$c6,$20
	dc.b	$d9,$30,$d9,$d1,$c6,$20,$d9,$30,$d9,$d1,$c6,$51,$cc,$ff,$ce,$9c
	dc.b	$fc,$00,$0e,$51,$cd,$fe,$ce,$7a,$07,$60,$04,$dc,$fc,$00,$16,$3e
	dc.b	$1e,$56,$cd,$ff,$f8,$67,$00,$03,$42,$1c,$16,$20,$5e,$24,$5e,$34
	dc.b	$1e,$36,$1e,$b5,$43,$46,$42,$3c,$c7,$2c,$c8
	dc.b	'"^UGn',0
	dc.w	$0180,$3f05,$e24b,$9944,$4844,$e24b,$9944,$e24b
	dc.w	$9140,$4840,$e24b,$9140,$2840,$e24a,$9743,$4843
	dc.w	$e24a,$9743,$e24a,$9140,$4840,$e24a
	dc.b	$91
	dc.b	'@&@JGg',0
	dc.w	$00a8,$4406,$0606,$0018,$7e07,$7200,$121a,$eda1
	dc.w	$7400,$141a,$eda2,$2010,$22c0,$2a01,$4841,$3a01
	dc.w	$8085,$ca83,$bb80,$2a02,$4842,$3a02,$ca84,$bb80
	dc.w	$20c0,$c78b,$c98c,$2010,$22c0,$2a01,$4845,$3a01
	dc.w	$8085,$ca83,$bb80,$2a02,$4845,$3a02,$ca84,$bb80
	dc.w	$20c0,$c78b,$c98c,$2010,$22c0,$2a01,$4841,$3a01
	dc.w	$8085,$ca83,$bb80,$2a02,$4842,$3a02,$ca84,$bb80
	dc.w	$20c0,$c78b,$c98c,$2010,$22c0,$2a01,$4845,$3a01
	dc.w	$8085,$ca83,$bb80,$2a02,$4845,$3a02,$ca84,$bb80
	dc.w	$20c0,$c78b,$c98c,$d0fc,$0090,$51cf,$ff6e,$3a1f
	dc.w	$51cd,$ff08,$6000,$024e,$7e0f,$7200,$321a,$4841
	dc.w	$eca9,$7400,$341a,$4842,$ecaa,$2010,$22c0,$2a01
	dc.w	$4841,$3a01,$8085,$ca83,$bb80,$2a02,$4842,$3a02
	dc.w	$ca84,$bb80,$20c0,$c78b,$c98c,$2010,$22c0,$2a01
	dc.w	$4845,$3a01,$8085,$ca83,$bb80,$2a02,$4845,$3a02
	dc.w	$ca84,$bb80,$20c0,$c78b,$c98c,$2010,$22c0,$2a01
	dc.w	$4841,$3a01,$8085,$ca83,$bb80,$2a02,$4842,$3a02
	dc.w	$ca84,$bb80,$20c0,$c78b,$c98c,$2010,$22c0,$2a01
	dc.w	$4845,$3a01,$8085,$ca83,$bb80,$2a02,$4845,$3a02
	dc.w	$ca84,$bb80,$20c0,$c78b,$c98c,$d0fc,$0090,$51cf
	dc.w	$ff6a,$3a1f,$51cd,$fe64,$6000,$01aa,$5547,$6e00
	dc.w	$00fc,$3f05,$e24b,$9944,$4844,$e24b,$9944,$e24a
	dc.w	$9743,$4843,$e24a,$9743,$4a47,$675c,$7e07,$7200
	dc.w	$321a,$4841,$eca9,$7400,$341a,$4842,$ecaa,$2010
	dc.w	$22c0,$2a01,$4841,$3a01,$8085,$ca83,$bb80,$2a02
	dc.w	$4842,$3a02,$ca84,$bb80,$20c0,$2010,$22c0,$2a01
	dc.w	$4841,$3a01,$8085,$ca83,$bb80,$2a02,$4842,$3a02
	dc.w	$ca84,$bb80,$20c0,$d0fc,$0098,$51cf,$ffb2,$3a1f
	dc.w	$51cd,$fde8,$6000,$012e,$7e0f,$221a,$eca9,$241a
	dc.w	$ecaa,$2010,$22c0,$2a01,$4841,$3a01,$8085,$ca83
	dc.w	$bb80,$2a02,$4842,$3a02,$ca84,$bb80,$20c0,$2010
	dc.w	$22c0,$2a01,$4841,$3a01,$8085,$ca83,$bb80,$2a02
	dc.w	$4842,$3a02,$ca84,$bb80,$20c0,$7200,$322a,$fffa
	dc.w	$4841,$eca9,$7400,$342a,$fffe,$4842,$ecaa,$2010
	dc.w	$22c0,$2a01,$4845,$3a01,$8085,$ca83,$bb80,$2a02
	dc.w	$4845,$3a02,$ca84,$bb80,$20c0,$d0fc,$0094,$51cf
	dc.w	$ff8a,$3a1f,$51cd,$fd64,$6000,$00aa,$e24b,$9984
	dc.w	$e24a,$9783,$5547,$6752,$4406,$0606,$0010,$7e07
	dc.w	$7200,$321a,$eda1,$7400,$341a,$eda2,$2010,$22c0
	dc.w	$8081,$c283,$b380,$c484,$b580,$2080,$7200,$321a
	dc.w	$eda1,$7400,$341a,$eda2,$2028,$0050,$22c0,$8081
	dc.w	$c283,$b380,$c484,$b580,$2140,$0050,$d0fc,$00a0
	dc.w	$51cf,$ffbe,$51cd,$fd04,$604a,$7e1f,$221a,$eca9
	dc.w	$241a,$ecaa,$2010,$22c0,$8081,$c283,$b380,$c484
	dc.w	$b580,$20c0,$7200,$322a,$fffa,$4841,$eca9,$7400
	dc.w	$342a,$fffe,$4842,$ecaa,$3010,$32c0,$8041,$c243
	dc.w	$b340,$c444,$b540,$30c0,$d0fc,$004a,$51cf,$ffbe
	dc.w	$51cd,$fcb8

; VBL part: increments _vbclock.
vbl_bump_vbclock:
	dc.w	$52b8,$0462

; VBL part: text cursor blink; counts down the blink counter in the current window record ($1024(a5)) and
; toggles the cursor (mod_143_part12) when it expires.
vbl_cursor_blink:
	dc.w	$41ed,$1288,$2658,$1210,$5310,$5201,$6710,$0c01
	dc.w	$00d3,$670a,$0c01,$00bc,$660e,$4210,$600a,$3a13
	dc.w	$3c2b,$0002,$6100,$259a

; VBL part (as the TOS VBL): every 8th frame samples the write-protect state of the floppy drives via the PSG
; and FDC (table at $f6(a5)), deselects the drives when the motor is off; then runs the _vblqueue routines,
; does the ALT-HELP screen dump (_dumpflg) and restores the registers.
vbl_floppy_check:
	dc.w	$266d,$00f6,$50eb,$000c,$4a78,$043e,$6600,$0092
	dc.w	$3038,$0468,$0240,$0007,$664a,$3038,$0468,$e648
	dc.w	$0240,$0001,$43f3,$0000,$b078,$04a6,$6502,$4240
	dc.w	$5240,$d040,$0a40,$0007,$40e7,$007c,$0700,$11fc
	dc.w	$000e,$8800,$1238,$8800,$3401,$0242,$00f8,$8440
	dc.w	$11c2,$8802,$3038,$8604,$0800,$0006,$56d1,$11c1
	dc.w	$8802,$46df,$4a6b,$000e,$662c,$7414,$51ca,$fffe
	dc.w	$3038,$8604,$7414,$51ca,$fffe,$7407,$0500,$6616
	dc.w	$11fc,$000e,$8800,$1238,$8800,$8242,$11c1,$8802
	dc.w	$377c,$0001,$000e,$3013,$816b,$0002,$426b,$000c
	dc.w	$3038,$0454,$2078,$0456,$6010,$2218,$670c,$2241 ; run the _vblqueue
	dc.w	$48e7,$8080,$4e91,$4cdf,$0101,$51c8,$ffee,$4a78
	dc.w	$04ee,$660e,$2078,$00b8,$d0e8,$0002,$2068,$0054
	dc.w	$4e90,$4cdf,$7fff

; VBL exit: releases vblsem and returns from the interrupt.
vbl_exit:
	dc.w	$5278,$0452

; An empty exception handler (rte).
null_rte:
	dc.w	$4e73

; Copyright banner 'OMIKRON.BASLIB 2.4 (C) 1988 ASY' CR LF (printed by Cconws when the library is run on
; its own; its address is also the lower bound of the program code for the Timer C event check).
copyright_text:
	dc.b	'OMIKRON.BASLIB 2.4 (C) 1988 ASY',13,10,0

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
	bne.s	.l006f4
	tst.l	on_help_handler(a5)
	beq.s	.l006f4
	st	help_pressed(a5)
.l006f4:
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
	bmi.s	.l0073a
	pea	copyright_text(pc)
	move.l	$16(sp),d0
	cmp.l	(sp)+,d0
	bcs.s	.l0073a
	cmpi.l	#$fa0000,d0
	bcc.s	.l0073a
	bsr.s	dispatch_key_events
	movem.l	(sp)+,d0-d1/a0/a5
	rte
.l0073a:
	st	key_event_pending(a5)
	bsr.w	arm_statement_hook
	movem.l	(sp)+,d0-d1/a0/a5
	rte

;------------------------------------------------------------------------------
; Deferred event check (reached via a trace exception frame): if events are enabled and not traced, saves
; the string-temporary pointer, runs the pending event handlers, restores it; returns with rte.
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
	beq.s	.l0076a
	bsr.s	dispatch_key_events
.l0076a:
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
	beq.s	.l007b4
	move.l	on_key_handler(a5),d0
	beq.s	.l007b4
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l007b4:
	movea.l	mouse_buttons_ptr(a5),a0
	move.w	mouse_buttons_last(a5),d0
	moveq	#3,d1
	and.w	6(a0),d1
	move.w	d1,mouse_buttons_last(a5)
	or.w	d0,d1
	eor.w	d0,d1
	beq.s	.l007e8
	move.l	on_mousebut_handler(a5),d0
	beq.s	.l007e8
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l007e8:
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
.l0082c:
	subq.b	#1,events_disabled(a5)
	sf	timer_event_pending(a5)
	move.l	on_timer_handler(a5),d0
	beq.s	.l0086a
	move.l	on_timer_due(a5),d1
	move.l	$4ba.w,d2                       ; _hz_200
	cmp.l	d2,d1
	bgt.s	.l0086a
	add.l	on_timer_interval(a5),d1
	cmp.l	d2,d1
	bgt.s	.l00850
	move.l	d2,d1
.l00850:
	move.l	d1,on_timer_due(a5)
	movea.l	d0,a0
	movem.l	d3-d7/a3-a4/a6,-(sp)
	movea.l	var_base(a5),a6
	adda.l	#$8000,a6
	jsr	(a0)
	movem.l	(sp)+,d3-d7/a3-a4/a6
.l0086a:
	addq.b	#1,events_disabled(a5)
	tst.b	timer_event_pending(a5)
	bne.s	.l0082c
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
;------------------------------------------------------------------------------
key_to_buffer:
	cmpi.b	#$11,d0                         ; CTRL-Q: resume output
	bne.s	.l0089e
	clr.b	output_paused(a5)
.l0089e:
	cmpi.b	#$13,d0                         ; CTRL-S: pause output
	bne.s	.l008a8
	st	output_paused(a5)
.l008a8:
	swap	d0
	cmpi.b	#$62,d0
	bne.s	.l008bc
	tst.l	on_help_handler(a5)
	beq.s	.l008bc
	st	help_pressed(a5)
	rts
.l008bc:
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
	bra.s	.l00926
.l00922:
	bsr.w	key_check_break
.l00926:
	move.b	(a1)+,d0
	dbeq	d2,.l00922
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
	bne.s	.l0094a
	move.w	keybuf_tail(a5),keybuf_head(a5)
	clr.b	output_paused(a5)
.l0094a:
	move.w	keybuf_head(a5),d0
	sub.w	keybuf_tail(a5),d0
	rts
	dc.w	$2f3c,$0001,$0002,$6100,$2c30,$588f,$4a40,$4e75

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
	bmi.s	.l0097e
	bsr.w	event_check_trace
.l0097e:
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
	beq.s	.l00a04
	cmpi.b	#$56,d0                         ; 'V' serial (V24)
	beq.s	.l00a08
	cmpi.b	#$43,d0                         ; 'C' console
	beq.w	wait_key_buffer
	cmpi.b	#$4d,d0                         ; 'M' MIDI
	beq.s	.l00a0c
	bra.w	err_bad_file_mode
.l00a04:
	moveq	#0,d0
	bra.s	.l00a0a
.l00a08:
	moveq	#1,d0
.l00a0a:
	bra.s	.l00a0e
.l00a0c:
	moveq	#3,d0
.l00a0e:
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
	bne.s	.l00a42
	pea	copyright_text(pc)
	move.w	#$9,-(sp)
	trap	#1                              ; Cconws
	addq.l	#6,sp
	moveq	#-1,d0
.l00a38:
	movem.l	(sp),d1-d7/a0-a6
	dbra	d0,.l00a38
	rts
.l00a42:
	move.l	(sp)+,init_return(a5)
	move.l	$10(a6),prog_header(a5)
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

;------------------------------------------------------------------------------
; Init: probes drive A: Mediach(0); if changed (>= 2), Getbpb(0) and retries until it answers. Then writes $ffff
; at (a0) and sets the write-protect table pointer $f6(a5) = a0-2. Interrupts off at the end.
;------------------------------------------------------------------------------
init_floppy_probe:
	move.l	#$90000,(sp)                    ; Mediach(0) (BIOS 9)
	trap	#13                             ; BIOS
	subq.w	#2,d0
	bcs.s	.l00a96
	clr.l	(sp)
	addq.w	#7,(sp)                         ; Getbpb(0) (BIOS 7)
	trap	#13                             ; BIOS
	tst.l	d0
	beq.s	init_floppy_probe
.l00a96:
	move.w	#$ffff,(a0)
	subq.l	#2,a0
	move.l	a0,wplatch_ptr(a5)
	move.w	#$2700,sr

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
;------------------------------------------------------------------------------
init_find_mouse_buttons:
	movea.l	$28(a2),a0
	tst.w	2(a0)
	bne.s	.l00ae6
	addq.l	#4,a0
.l00ae6:
	movea.w	6(a0),a2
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
	move.l	$4c(a0),$127c(a5)
	movea.l	(a1)+,a0
	move.l	$4c(a0),font_8x16(a5)
	lea	window_records(a5),a0
	move.l	a0,cur_window(a5)
	moveq	#-1,d4
	clr.w	d4
	moveq	#2,d3
.l00b10:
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
	bgt.s	.l00b32
	moveq	#39,d1
.l00b32:
	move.l	d1,(a0)+
	move.l	d2,(a0)+
	move.l	#$ff00,d4
	dbra	d3,.l00b10
	lea	text_screen_buf(a5),a0
	move.l	a0,cursor_ptr(a5)
	move.l	a0,$1280(a5)
	move.l	a6,basepage(a5)
	move.l	$44e.w,screen_base(a5)                 ; _v_bas_ad
	move.b	$484.w,saved_conterm(a5)                 ; conterm
	bset	#$3,$484.w                      ; conterm, conterm: return Kbshift state in Bconin
	lea	$8.w,a0                         ; bus error vector
	lea	$324(a5),a1
	moveq	#7,d0
.l00b6c:
	move.l	(a0)+,(a1)+
	dbra	d0,.l00b6c
	lea	$8.w,a0                         ; bus error vector
	tst.b	(a0)
	beq.s	.l00b8c
	lea	exception_error_stubs(pc),a2
	movea.l	a2,a1
	moveq	#7,d0
.l00b82:
	movea.l	a1,a3
	adda.w	(a2)+,a3
	move.l	a3,(a0)+
	dbra	d0,.l00b82
.l00b8c:
	movea.l	prog_header(a5),a3
	move.l	#$1000,stack_size(a5)
	move.l	#$10000,mem_reserve(a5)
	move.w	#$2300,sr

;------------------------------------------------------------------------------
; Init: AES appl_init (ap_id -> $4a4(a5)) and graf_handle (VDI handle -> $4d4(a5)) via mod_1c4.
;------------------------------------------------------------------------------
init_aes:
	moveq	#1,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$730(a5)
	moveq	#10,d0                          ; appl_init
	bsr.w	aes_call
	move.w	aes_intout(a5),ap_id(a5)
	moveq	#5,d0
	move.l	d0,aes_control_counts(a5)
	clr.l	$730(a5)
	moveq	#77,d0                          ; graf_handle
	bsr.w	aes_call
	move.w	aes_intout(a5),$740(a5)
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
;------------------------------------------------------------------------------
init_memory:
	bsr.w	vdi_open_virtual_workstation
	bsr.s	init_alloc_memory

;------------------------------------------------------------------------------
; Init: releases vblsem (VBL on), counts $2fa(a5) up, then Line-A show + hide mouse (leaves the mouse
; hidden with a defined hide count).
;------------------------------------------------------------------------------
init_vbl_mouse_on:
	addq.w	#1,$452.w                       ; vblsem
	addq.w	#1,$2fa(a5)
	dc.w	$a009                           ; Line-A Show mouse
	dc.w	$a00a                           ; Line-A Hide mouse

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
; Critical error handler (etv_critic): if the mouse is hidden (word +4 at $fa(a5) non-zero) shows it and
; removes the text cursor around the call of the old handler (the TOS alert box), then restores both;
; else calls the old handler directly.
;------------------------------------------------------------------------------
critic_handler:
	lea	a5_base(pc),a0
	movea.l	$fa(a0),a1
	addq.l	#4,a1
	move.w	(a1),d0
	beq.s	call_old_critic                 ; mouse not hidden: old handler only
	move.l	d0,-(sp)
	move.w	#$1,(a1)

;------------------------------------------------------------------------------
; Critical error handler: saves and clears the cursor-on flag $b of the current window ($1288(a5)), shows the
; mouse, calls the old handler with the original argument, hides the mouse again.
;------------------------------------------------------------------------------
critic_hide_cursor:
	movea.l	$1288(a0),a1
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
; Critical error handler: restores the cursor-on flag of the current window and the mouse hide count; rts
; with the old handler's d0.
;------------------------------------------------------------------------------
critic_restore_cursor:
	movea.l	$1288(a0),a1
	move.b	(sp),$b(a1)
	addq.l	#2,sp
	movea.l	$fa(a0),a1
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
	ble.s	alloc_check_failed
	move.l	d0,stack_block(a5)
	adda.l	d0,a3
	clr.l	(sp)
	subq.l	#1,(sp)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	tst.l	d0
	ble.s	alloc_check_failed
	move.l	mem_reserve(a5),d1
	addq.l	#1,d1
	andi.w	#$fffe,d1
	move.l	d1,mem_reserve(a5)
	sub.l	d1,d0
	move.l	#$1000,d1
	cmp.l	d1,d0
	bmi.s	alloc_check_failed
	move.l	d0,(sp)
	move.l	d0,heap_size(a5)
	move.w	#$48,-(sp)
	trap	#1                              ; Malloc
	tst.l	d0
	ble.s	alloc_check_failed
	move.l	d0,heap_block(a5)
	movea.l	a3,sp
	jmp	(a4)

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

;------------------------------------------------------------------------------
; Malloc failure exit shared by init_alloc_memory / alloc_program_block / alloc_variables: bne (or a
; branch here on N) -> err_malloc.
;------------------------------------------------------------------------------
alloc_check_failed:
	bne.w	err_malloc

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
	ble.s	alloc_check_failed
	move.l	d0,var_base(a5)
	rts

;------------------------------------------------------------------------------
; Mfree's the variable area and the program block, and (once, guarded by $346(a5)) Mshrinks the
; TPA back to the basepage length.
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
	tas	$313(a5)
	bmi.s	.l00d32
	trap	#1                              ; GEMDOS
.l00d32:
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
	clr.l	$730(a5)
	moveq	#19,d0
	bsr.w	aes_call

;------------------------------------------------------------------------------
; END: restores the exception vectors 2-9 saved in dat_07902.
;------------------------------------------------------------------------------
end_restore_exceptions:
	lea	$8.w,a0                         ; bus error vector
	lea	$324(a5),a1
	moveq	#7,d0
.l00d94:
	move.l	(a1)+,(a0)+
	dbra	d0,.l00d94

;------------------------------------------------------------------------------
; Restores the system state: interrupts off, puts back the Timer C, ACIA and VBL vectors, conterm and
; etv_critic; then usp and returns to the address saved at init ($de(a5)).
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
	bne.s	.l00dfa
	adda.w	#$1fe,a1
	subq.w	#1,d0
	bne.s	relocate_loop
	bra.s	relocate_done
.l00dfa:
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
.l00e30:
	clr.w	(a0)+
	move.l	a1,(a0)+
	move.l	a1,(a0)+
	move.l	#$ffff,(a0)+
	clr.w	(a0)+
	clr.l	(a0)+
	move.l	a1,(a0)+
	dbra	d0,.l00e30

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
	move.l	screen0_base(a5),$12dc(a5)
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
	bra.s	.l00f3c
.l00f36:
	move.w	d3,(a3)+
	move.l	d1,(a3)+
	move.l	d1,(a3)+
.l00f3c:
	dbra	d0,.l00f36
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00f4c
.l00f48:
	move.w	d3,(a3)+
	move.l	d1,(a3)+
.l00f4c:
	dbra	d0,.l00f48
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00f58
	move.w	d1,(a3)+
.l00f58:
	lsr.l	#1,d0
	bcc.s	.l00f62
	bra.s	.l00f60
.l00f5e:
	move.l	d1,(a3)+
.l00f60:
	move.l	d1,(a3)+
.l00f62:
	dbra	d0,.l00f5e
	move.l	(a0)+,d0
	divu.w	#$6,d0
	bra.s	.l00f72
.l00f6e:
	move.l	a5,(a3)+
	move.w	d1,(a3)+
.l00f72:
	dbra	d0,.l00f6e
	move.l	(a0)+,d0
	lsr.l	#2,d0
	bcc.s	.l00f7e
	move.w	d1,(a3)+
.l00f7e:
	lsr.l	#1,d0
	bcc.s	.l00f88
	bra.s	.l00f86
.l00f84:
	move.l	d1,(a3)+
.l00f86:
	move.l	d1,(a3)+
.l00f88:
	dbra	d0,.l00f84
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
	bcs.s	.l00fc4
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
.l00fc4:
	subi.w	#$20,d1
	beq.s	.l00fda
	bcc.s	single_to_long_overflow
	neg.w	d1
	moveq	#0,d6
	lsr.l	d1,d0
	addx.l	d6,d0
	neg.l	d0
	move.l	(sp)+,d6
	rts
.l00fda:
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
	bpl.s	.l01016
	addq.l	#1,d0
	bmi.s	.l01016
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l01016:
	rts

;------------------------------------------------------------------------------
; Long d0 to single d0/d1 (normalised mantissa, exponent word with the sign in bit 0; 0 -> d1 = $8000).
; jsr $13a0(a5): long d0 to single d0/d1 (normalised mantissa, d1 = exponent*2 + sign; 0 -> d1 = $8000)
;------------------------------------------------------------------------------
rt_long_to_single:
	moveq	#64,d1
	tst.l	d0
	beq.s	.l01040
	bpl.s	.l01026
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l0103e
.l01026:
	cmpi.l	#$8000,d0
	bcc.s	.l01034
	subi.w	#$20,d1
	swap	d0
.l01034:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l01034
	subq.w	#1,d1
.l0103e:
	rts
.l01040:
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
	bcs.s	.l010b0
	movea.l	(a2),a2
	tst.b	-$4(a2)
	bne.s	.l01094
	adda.w	d0,a2
	moveq	#0,d0
	move.b	-(a2),d0
	move.w	(sp)+,d1                        ; byte at position d0
	rts
.l01094:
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
.l010b0:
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
; jsr $13bc(a5): BITBLT screen -> memory: a1 = destination form, d0 = mode, d2-d5 = positions and size; no clipping
;------------------------------------------------------------------------------
rt_bitblt_screen_to_mem:
	movem.l	d6-d7/a3-a5,-(sp)
	lea	bitblt_mode_table(pc),a5
	andi.w	#$f,d0
	add.w	d0,d0
	adda.w	0(a5,d0.w),a5
	bsr.w	bitblt_res_params
	moveq	#0,d4
	move.l	d3,d5
	bsr.w	bitblt_clip_negative
	exg	d2,d4
	bsr.w	bitblt_clip_screen
	exg	d2,d4
	movea.l	a1,a0
	move.w	d7,(a0)+
	move.l	d4,d5
	add.l	d3,d4
	move.l	d4,(a0)+
	swap	d4
	addi.w	#$f,d4
	lsr.w	#4,d4
	mulu.w	d7,d4
	move.w	d5,d0
	mulu.w	d4,d0
	adda.l	d0,a0
	swap	d5
	move.w	d5,-(sp)
	lsr.w	#4,d5
	mulu.w	d7,d5
	adda.l	d5,a0
	movea.l	$44e.w,a1                       ; _v_bas_ad
	move.w	d6,d1
	mulu.w	d2,d1
	adda.l	d1,a1
	move.w	d3,d2
	swap	d3
	swap	d2
	move.w	d2,d1
	lsr.w	#4,d1
	mulu.w	d7,d1
	adda.l	d1,a1
	move.w	d3,d0
	move.w	(sp)+,d3
	move.w	d6,d5
	bra.w	bitblt_copy_lines

;------------------------------------------------------------------------------
; jsr $13c0(a5): BITBLT memory -> screen: a0 = source form, d0 = mode, d2-d5 = positions and size; clipped to CLIP when
; on
;------------------------------------------------------------------------------
rt_bitblt_mem_to_screen:
	movem.l	d6-d7/a3-a5,-(sp)
	lea	bitblt_mode_table(pc),a5
	andi.w	#$f,d0
	add.w	d0,d0
	adda.w	0(a5,d0.w),a5
	bsr.w	bitblt_res_params
	movea.l	a0,a1
	cmp.w	(a1)+,d7
	bne.w	err_illegal_function_call_2
	move.w	(a1),-(sp)
	move.l	(a1)+,d3
	moveq	#0,d2
	bsr.w	bitblt_clip_negative
	bsr.w	bitblt_clip_screen
	movea.l	$44e.w,a0                       ; _v_bas_ad
	move.w	(sp)+,d1
	addi.w	#$f,d1
	lsr.w	#4,d1
	mulu.w	d7,d1
	move.w	d1,d5
	mulu.w	d2,d1
	adda.l	d1,a1
	move.w	d3,d2
	swap	d3
	swap	d2
	move.w	d6,d1
	mulu.w	d4,d1
	adda.l	d1,a0
	swap	d4
	move.w	d2,d1
	lsr.w	#4,d1
	mulu.w	d7,d1
	adda.l	d1,a1
	andi.w	#$f,d2
	move.w	d3,d0
	move.w	d4,d3
	lsr.w	#4,d4
	mulu.w	d7,d4
	adda.l	d4,a0
	move.w	d6,d4
	bra.w	bitblt_copy_lines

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
	bcc.s	.l01200
	move.b	(a1)+,(a0)+
.l01200:
	lsr.w	#1,d3
	bcc.s	.l0120e
	bra.s	.l0120a
.l01206:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0120a:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l0120e:
	dbra	d3,.l01206
	movea.l	d4,a1
	lsr.w	#1,d5
	bcc.s	.l0121a
	move.b	(a1)+,(a0)+
.l0121a:
	lsr.w	#1,d5
	bcc.s	.l01228
	bra.s	.l01224
.l01220:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l01224:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l01228:
	dbra	d5,.l01220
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
	bne.s	.l01284                         ; pad to an even address
	addq.l	#1,a0
.l01284:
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
	bne.s	.l012a0
	moveq	#2,d5
.l012a0:
	addi.w	#$e,d5
	lea	$c(sp),a1
	addq.l	#1,(a1)
	move.l	(a1)+,d6
	bra.s	.l012b4
.l012ae:
	addq.l	#2,a1
	addq.w	#1,(a1)
	mulu.w	(a1)+,d6
.l012b4:
	dbra	d7,.l012ae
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
	beq.s	.l012ec
	movea.l	(a0),a3
	suba.l	d5,a3
	movea.l	a3,a4
	movea.l	a3,a1
	move.l	(a1)+,d4
	adda.l	d4,a4
	sub.l	d5,d4
	move.l	d5,d3
.l012ec:
	move.l	d6,d7
	add.l	d5,d7
	sub.l	d4,d7
	sub.l	d3,d7
	move.l	d4,-(sp)
	move.l	d7,d4
	move.l	d4,-(sp)
	movem.l	a0-a1,-(sp)
	movea.l	a4,a0
	bra.s	.l0130c
.l01302:
	movea.l	a6,a1
	adda.w	8(a0),a1
	add.l	d4,(a1)
	adda.l	(a0),a0
.l0130c:
	cmpa.l	heap_bottom(a5),a0
	bne.s	.l01302
	movem.l	(sp)+,a0-a1
	add.l	d4,heap_bottom(a5)
	bsr.w	str_heap_shift
	move.l	(sp)+,d4
	lea	channel_buffers(a5),a1                     ; move the FIELD buffer pointers of the 16 channels too
	moveq	#15,d3
.l01326:
	add.l	d4,(a1)
	adda.w	#$10,a1
	dbra	d3,.l01326
	move.l	(sp)+,d4
	move.l	d6,(a3)
	add.l	d5,(a3)+
	move.l	d2,(a3)+
	move.w	d0,(a3)+
	move.w	d1,(a3)+
	lea	$c(sp),a1
	subq.w	#1,d1
	bne.s	.l01348
	move.l	(a1),(a3)+
	bra.s	.l01350
.l01348:
	addq.l	#2,a1
	move.w	(a1)+,(a3)+
	dbra	d1,.l01348
.l01350:
	move.l	a3,(a0)
	adda.l	d4,a3
	sub.l	d4,d6
	ble.s	.l01390
	moveq	#0,d0                           ; fill the new elements: 0 / 0.0 / empty string per type
	move.w	#$8000,d1
	moveq	#10,d3
	swap	d2
	subq.b	#1,d2
	beq.s	.l01396
	bcs.s	.l013a0
	bmi.s	.l013ac
	lsr.l	#2,d6
	bcc.s	.l01370
	move.w	d0,(a3)+
.l01370:
	lsr.l	#1,d6
	bcc.s	.l01376
	move.l	d0,(a3)+
.l01376:
	lsr.l	#1,d6
	bcs.s	.l01382
	bra.s	.l01386
.l0137c:
	swap	d6
.l0137e:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l01382:
	move.l	d0,(a3)+
	move.l	d0,(a3)+
.l01386:
	dbra	d6,.l0137e
	swap	d6
	dbra	d6,.l0137c
.l01390:
	movem.l	(sp)+,a3-a4
	rts
.l01396:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l01396
	bra.s	.l01390
.l013a0:
	move.w	d1,(a3)+
	move.l	d0,(a3)+
	move.l	d0,(a3)+
	sub.l	d3,d6
	bgt.s	.l013a0
	bra.s	.l01390
.l013ac:
	move.l	a5,(a3)+
	move.w	d0,(a3)+
	subq.l	#6,d6
	bgt.s	.l013ac
	bra.s	.l01390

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
	beq.s	.l0145e
	bsr.w	rt_long_to_single
	bra.s	rt_str_single
.l0145e:
	movem.l	d2-d6/a0,-(sp)
	moveq	#10,d6
	move.l	d0,d2
	moveq	#12,d1
	bsr.w	str_alloc_temp

;------------------------------------------------------------------------------
; Writes the long d2 as decimal (base d6) right-aligned into the new temporary a0 (length d1), with a
; leading space or '-'.
;------------------------------------------------------------------------------
long_to_decimal:
	moveq	#32,d5
	tst.l	d2
	bpl.s	.l01476
	neg.l	d2
	moveq	#45,d5
.l01476:
	adda.w	d1,a0
	moveq	#1,d1
.l0147a:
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
	bcs.s	.l0149a
	addq.w	#7,d4
.l0149a:
	move.b	d4,-(a0)
	addq.w	#1,d1
	tst.l	d2
	bne.s	.l0147a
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
	beq.s	.l01508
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
	bcc.s	.l014f0
	move.w	(a1)+,(a0)+
.l014f0:
	lsr.w	#1,d3
	bcc.s	.l014f6
	move.l	(a1)+,(a0)+
.l014f6:
	lsr.w	#1,d3
	bcc.s	.l01504
	bra.s	.l01500
.l014fc:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01500:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01504:
	dbra	d3,.l014fc
.l01508:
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
	beq.s	.l0156a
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
	bcc.s	.l01552
	move.w	(a1)+,(a0)+
.l01552:
	lsr.w	#1,d3
	bcc.s	.l01558
	move.l	(a1)+,(a0)+
.l01558:
	lsr.w	#1,d3
	bcc.s	.l01566
	bra.s	.l01562
.l0155e:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01562:
	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
.l01566:
	dbra	d3,.l0155e
.l0156a:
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
	bpl.s	.l015b0
	neg.l	d1
.l015b0:
	tst.l	d0
	bpl.s	.l015b8
	not.w	(sp)
	neg.l	d0
.l015b8:
	cmpi.l	#$10000,d1
	bcc.s	.l015de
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
	beq.s	.l015dc
	neg.l	d0
.l015dc:
	rts
.l015de:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	moveq	#0,d4
	bra.s	.l015f0
.l015ea:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l015f0:
	bcc.s	.l015ea
.l015f2:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l01606
	move.l	d4,d0
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l01604
	neg.l	d0
.l01604:
	rts
.l01606:
	cmp.l	d1,d0
	bcs.s	.l015f2
	sub.l	d1,d0
	bset	d3,d4
	bra.s	.l015f2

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
	bpl.s	.l01664
	neg.l	d1
.l01664:
	tst.l	d0
	bpl.s	.l0166c
	not.w	(sp)
	neg.l	d0
.l0166c:
	cmpi.l	#$10000,d1
	bcc.s	.l0168c
	move.w	d0,-(sp)
	clr.w	d0
	swap	d0
	divu.w	d1,d0
	move.w	(sp)+,d0
	divu.w	d1,d0
	clr.w	d0
	swap	d0
	tst.b	(sp)+
	beq.s	.l0168a
	neg.l	d0
.l0168a:
	rts
.l0168c:
	movem.l	d2-d4,-(sp)
	moveq	#-1,d2
	moveq	#0,d3
	bra.s	.l0169c
.l01696:
	add.l	d1,d1
	addq.w	#1,d3
	cmp.l	d1,d0
.l0169c:
	bcc.s	.l01696
.l0169e:
	lsr.l	#1,d1
	subq.w	#1,d3
	bpl.s	.l016b0
	movem.l	(sp)+,d2-d4
	tst.b	(sp)+
	beq.s	.l016ae
	neg.l	d0
.l016ae:
	rts
.l016b0:
	cmp.l	d1,d0
	bcs.s	.l0169e
	sub.l	d1,d0
	bra.s	.l0169e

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
	bra.s	.l016ee
.l016d2:
	movea.l	d4,a1
	move.w	d5,d3
	lsr.w	#1,d3
	bcc.s	.l016dc
	move.b	(a1)+,(a0)+
.l016dc:
	lsr.w	#1,d3
	bcc.s	.l016ea
	bra.s	.l016e6
.l016e2:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l016e6:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
.l016ea:
	dbra	d3,.l016e2
.l016ee:
	dbra	d2,.l016d2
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
	bne.s	.l01702
	move.l	a5,(a2)+
	move.w	d1,(a2)
	rts
.l01702:
	movem.l	d2/a0-a1,-(sp)
	movea.l	strtemp_free(a5),a1
	suba.w	d1,a1
	subq.l	#7,a1
	movea.l	str_heap_ptr(a5),a0
	cmpa.l	a0,a1
	bcc.s	.l01724
	bsr.w	str_garbage_collect
	movea.l	str_heap_ptr(a5),a0
	cmpa.l	a0,a1
	bcs.w	err_out_of_memory
.l01724:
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
	beq.s	.l01764
	lsr.w	#1,d1
	bcc.s	.l01750
	move.b	(a2)+,(a1)+
.l01750:
	lsr.w	#1,d1
	bcc.s	.l0175e
	bra.s	.l0175a
.l01756:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l0175a:
	move.b	(a2)+,(a1)+
	move.b	(a2)+,(a1)+
.l0175e:
	dbra	d1,.l01756
	bra.s	.l01784
.l01764:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l0176c
	move.w	(a2)+,(a1)+
.l0176c:
	lsr.w	#1,d1
	bcc.s	.l01772
	move.l	(a2)+,(a1)+
.l01772:
	lsr.w	#1,d1
	bcc.s	.l01780
	bra.s	.l0177c
.l01778:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l0177c:
	move.l	(a2)+,(a1)+
	move.l	(a2)+,(a1)+
.l01780:
	dbra	d1,.l01778
.l01784:
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Compares two singles: sets the flags as for right (d0/d1) - left (d2/d3) (sign in bit 0 of the exponent
; word); different signs return d0 = 1 or -1.
; jsr $1454(a5): compares two singles: flags as for right (d0/d1) - left (d2/d3)
;------------------------------------------------------------------------------
rt_single_compare:
	bclr	#$0,d1
	bne.s	.l017a4
	bclr	#$0,d3
	bne.s	cmp_result_greater
	cmp.w	d3,d1
	beq.s	.l0179a
	rts
.l0179a:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l017a4:
	bclr	#$0,d3
	beq.s	cmp_result_less
	cmp.w	d1,d3
	beq.s	.l017b0
	rts
.l017b0:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = 1 (flags: greater).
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
	bne.s	.l017e4
	bclr	#$0,d3
	bne.s	cmp_result_greater
	cmp.w	d3,d1
	beq.s	.l017d4
	rts
.l017d4:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l017e0
	rts
.l017e0:
	cmp.l	d5,d4
	rts
.l017e4:
	bclr	#$0,d3
	beq.s	cmp_result_less
	cmp.w	d1,d3
	beq.s	.l017f0
	rts
.l017f0:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l017fc
	rts
.l017fc:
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
;------------------------------------------------------------------------------
set_output_channel:
	bsr.s	get_channel_mode
	cmpi.w	#$4f,d1
	beq.s	.l01832
	cmpi.w	#$41,d1
	beq.s	.l01832
	cmpi.w	#$4b,d1
	beq.s	.l01832
	cmpi.w	#$50,d1
	beq.s	.l01832
	cmpi.w	#$56,d1
	beq.s	.l01832
	cmpi.w	#$43,d1
	beq.s	.l01832
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l01832:
	move.w	d0,(a1)
	rts

;------------------------------------------------------------------------------
; Returns d1 = the mode letter of channel d0 (record at $1d0+16*(n-1)(a5)), 'V' for channel <= 0.
; a0 -> the record's mode word. Not open -> ERROR 56.
;------------------------------------------------------------------------------
get_channel_mode:
	lea	$1c2(a5),a0
	move.w	d0,d1
	bpl.s	.l01842
.l0183e:
	moveq	#86,d1
	rts
.l01842:
	subq.w	#1,d1
	bmi.s	.l0183e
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
	beq.s	.l01872
	cmpi.w	#$56,d1
	beq.s	.l01872
	cmpi.w	#$43,d1
	beq.s	.l01872
	cmpi.w	#$4d,d1
	bne.w	err_bad_file_mode
.l01872:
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
.l018c4:
	move.w	(a0)+,d1
	cmp.w	(a0)+,d0
	dbeq	d2,.l018c4
	bne.s	.l018d0
	move.w	d1,d0
.l018d0:
	sf	keep_strtemp_size(a5)
	move.w	d0,err_number(a5)
	moveq	#0,d1
	move.w	d0,d1
	andi.w	#$ff,d0
	cmpi.w	#$39,d0
	bne.s	.l018fc
	lsr.w	#8,d1
	divu.w	#$a,d1
	ori.l	#$300030,d1
	lea	tos_error_digits(pc),a0
	move.b	d1,(a0)+
	swap	d1
	move.b	d1,(a0)+
.l018fc:
	lea	error_messages(pc),a0
	clr.w	d1
.l01902:
	move.b	(a0),d1
	adda.w	d1,a0
	dbra	d0,.l01902
	clr.w	d0
	move.b	(a0)+,d1
	subq.w	#1,d1
	ble.s	.l018fc
	move.l	a0,err_msg_ptr(a5)
	move.w	d1,err_msg_len(a5)
	move.l	stmt_pc(a5),d0
	beq.s	error_reset_io
	move.l	stmt_sp(a5),resume_sp(a5)
	move.l	d0,resume_pc(a5)
	move.l	d0,$2e2(a5)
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
	beq.s	.l01962
	move.w	d7,-(sp)
	move.w	#$3e,-(sp)
	trap	#1                              ; Fclose
	addq.l	#4,sp
.l01962:
	tas	in_on_error(a5)
	bne.s	.l0197a
	move.l	on_error_handler(a5),d0
	beq.s	.l0197a
	movea.l	d0,a0
	addq.b	#1,events_disabled(a5)
	bsr.w	event_check_trace
	jmp	(a0)
.l0197a:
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
;------------------------------------------------------------------------------
find_line_number:
	movea.l	prog_data(a5),a0
	addq.l	#2,a0
	movea.l	prog_header(a5),a1
	movea.l	4(a1),a1
	adda.l	a0,a1
	sub.l	prog_text(a5),d0
	bgt.s	.l019ee
	moveq	#2,d0
.l019ee:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l019fc
	subq.l	#3,a2
.l019fc:
	cmp.l	(a2),d0
	ble.s	.l01a06
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l01a0a
.l01a06:
	movea.l	a2,a1
	subq.l	#6,a1
.l01a0a:
	cmpa.l	a0,a1
	bcc.s	.l019ee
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
	beq.s	.l01a4a
	move.l	a3,-(sp)
	move.w	(a2)+,d0
	asl.w	#4,d0
	lea	channel_buffers(a5),a3
	movea.l	(a2),a2
	adda.l	0(a3,d0.w),a2
	movea.l	(sp)+,a3
	move.l	a0,d0
	bra.s	.l01a3e
.l01a3c:
	move.b	(a2)+,(a0)+
.l01a3e:
	dbra	d1,.l01a3c
	movea.l	(sp)+,a2
	movea.l	(sp)+,a0
	move.w	(a1),d1
	rts
.l01a4a:
	addq.w	#1,d1
	lsr.w	#2,d1
	bcc.s	.l01a52
	move.w	(a2)+,(a0)+
.l01a52:
	lsr.w	#1,d1
	bcc.s	.l01a58
	move.l	(a2)+,(a0)+
.l01a58:
	lsr.w	#1,d1
	bcc.s	.l01a66
	bra.s	.l01a62
.l01a5e:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01a62:
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
.l01a66:
	dbra	d1,.l01a5e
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
	lea	$9a3(a5),a0
	move.l	a0,fmt_buf(a5)

;------------------------------------------------------------------------------
; Parses the USING format d0/d1 (sub_0739c) into the buffer at $5ea(a5); sets $32a(a5) when a format is
; given. Length >= 250 -> ERROR 15.
;------------------------------------------------------------------------------
using_parse_format:
	clr.w	using_state(a5)
	tst.w	d1
	sne	defsng_flag(a5)
	beq.s	.l01af4
	cmpi.w	#$fa,d1
	bcc.w	err_string_too_long
	movem.l	d6-d7/a3-a4,-(sp)
	bsr.w	using_parse_format_2
	movem.l	(sp)+,d6-d7/a3-a4
.l01af4:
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
	bsr.w	rt_val
	bra.w	rt_double_to_single

;------------------------------------------------------------------------------
; Data (6 bytes): the default set of allowed characters/ranges for INPUT items (used as a4/d2).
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
	bne.s	.l01b6e
	lea	input_default_charset(pc),a4
	moveq	#6,d2
.l01b6e:
	movea.l	(a2)+,a0
	move.w	(a2),d4
	cmp.w	d4,d5
	bcc.s	.l01b78
	move.w	d5,d4
.l01b78:
	cmp.w	d3,d4
	bcc.s	.l01b7e
	move.w	d4,d3
.l01b7e:
	move.w	d4,d0
	lea	input_line(a5),a3
	bra.s	.l01b88
.l01b86:
	move.b	(a0)+,(a3)+
.l01b88:
	dbra	d0,.l01b86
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
.l01bbe:
	bsr.w	get_char_channel
	cmpa.l	d4,a4
	bcc.s	.l01bd0
	cmpi.b	#$d,d0
	beq.s	.l01c10
	move.b	d0,(a4)+
	bra.s	.l01bbe
.l01bd0:
	bsr.w	str_garbage_collect
	movea.l	str_heap_ptr(a5),a2
	suba.l	a3,a4
	move.l	a4,d5
	move.l	a4,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	a4,d0
	lsr.w	#1,d0
	bra.s	.l01bf0
.l01bee:
	move.w	(a3)+,(a2)+
.l01bf0:
	dbra	d0,.l01bee
	movea.l	str_heap_ptr(a5),a3
	lea	0(a3,d5.l),a4
.l01bfc:
	cmpa.l	d4,a4
	bcc.w	err_out_of_memory
	cmpi.b	#$d,d0
	beq.s	.l01c10
	move.b	d0,(a4)+
	bsr.w	get_char_channel
	bra.s	.l01bfc
.l01c10:
	clr.b	(a4)+
	move.l	a4,d1
	sub.l	a3,d1
	move.l	d1,d0
	andi.l	#$ffff8000,d0
	bne.w	err_string_too_long
	move.l	d1,d2
	btst	#$0,d2
	beq.s	.l01c2e
	addq.w	#1,d2
	addq.l	#1,a4
.l01c2e:
	movea.l	d4,a3
	subq.w	#1,d1
	lsr.w	#1,d2
	bra.s	.l01c38
.l01c36:
	move.w	-(a4),-(a3)
.l01c38:
	dbra	d2,.l01c36
	move.l	a3,strtemp_free(a5)
	move.l	a3,input_line(a5)
	move.l	a3,-(sp)
	move.w	d1,-(sp)
	move.w	input_channel(a5),d0
	subq.w	#1,d0
	bmi.s	.l01c6e
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	cmpi.b	#$49,3(a3)
	bne.s	.l01c6e
	bsr.w	file_read_byte
	cmpi.b	#$a,d0
	bne.s	.l01c6e
	bsr.w	get_char_channel
.l01c6e:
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
	bne.s	.l01c8a
	move.l	strtemp_base(a5),strtemp_free(a5)
	bsr.w	read_line_channel
.l01c8a:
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
	bne.s	.l01cc6
	tst.w	input_pos(a5)
	bne.s	.l01cd0
	tst.w	prompt_shown(a5)
	bne.s	.l01cc6
	moveq	#63,d0
	bsr.w	output_char
	bsr.w	print_space
	st	prompt_shown(a5)
.l01cc6:
	bsr.s	line_editor
	bsr.w	print_newline
	clr.b	0(a3,d4.w)
.l01cd0:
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
	beq.s	.l01d10
	subq.l	#1,a4
	moveq	#44,d1
.l01cee:
	move.b	(a4)+,d0
	beq.s	.l01cf6
	cmp.b	d1,d0
	bne.s	.l01cee
.l01cf6:
	subq.l	#1,a4
	move.l	a3,d0
	move.w	a4,d1
	sub.w	a3,d1
	add.w	d1,d3
.l01d00:
	addq.w	#1,d3
	move.w	d3,input_pos(a5)
	tst.b	(a4)
	bne.s	.l01d0e
	clr.w	input_pos(a5)
.l01d0e:
	rts
.l01d10:
	move.b	(a4)+,d0
	beq.s	.l01d18
	cmp.b	d1,d0
	bne.s	.l01d10
.l01d18:
	subq.l	#1,a4
	move.l	a3,d0
	addq.l	#1,d0
	move.w	a4,d1
	sub.w	d0,d1
	moveq	#44,d2
.l01d24:
	move.b	(a4)+,d4
	beq.s	.l01d2c
	cmp.b	d2,d4
	bne.s	.l01d24
.l01d2c:
	subq.l	#1,a4
	move.w	a4,d2
	sub.w	a3,d2
	add.w	d2,d3
	bra.s	.l01d00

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
	bra.s	.l01d58
.l01d52:
	moveq	#67,d0
	bsr.w	print_esc_sequence
.l01d58:
	dbra	d7,.l01d52

;------------------------------------------------------------------------------
; Line editor main loop: reads a key, applies dead-key accents and the character format checks.
;------------------------------------------------------------------------------
line_editor_loop:
	cmp.w	d3,d5
	bne.s	.l01d6a
	tst.l	d7
	bpl.s	.l01d6a
	moveq	#-1,d0                          ; length reached and no exit allowed: -1
	bra.w	line_editor_exit
.l01d6a:
	bsr.w	get_char_channel
	move.b	dead_key(a5),d1
	bne.s	.l01d7a
	sf	dead_key_shown(a5)
	bra.s	.l01dd0
.l01d7a:
	sf	dead_key(a5)
	lea	accent_acute_table(pc),a1       ; dead key accents: tables per accent
	cmpi.b	#$ba,d1
	beq.s	.l01db0
	lea	accent_grave_table(pc),a1
	cmpi.b	#$60,d1
	beq.s	.l01db0
	lea	accent_circumflex_table(pc),a1
	cmpi.b	#$5e,d1
	beq.s	.l01db0
	lea	accent_umlaut_table(pc),a1
	cmpi.b	#$b9,d1
	beq.s	.l01db0
	lea	accent_tilde_table(pc),a1
	cmpi.b	#$7e,d1
	bne.s	.l01dd0
.l01db0:
	cmpi.b	#$20,d0
	bne.s	.l01dbc
	moveq	#-1,d0
	move.b	d1,d0
	bra.s	.l01dd0
.l01dbc:
	move.w	(a1)+,d1
.l01dbe:
	move.w	(a1)+,d7
	cmp.b	d0,d7
	dbeq	d1,.l01dbe
	bne.s	.l01dd0
	move.b	-$2(a1),d0
	bset	#$1e,d0
.l01dd0:
	cmpi.b	#$d,d0                          ; Return ends the input
	beq.w	line_editor_return
	bsr.w	line_editor_check_exit_key
	cmpi.b	#$1,d0
	bne.s	.l01de8
	bsr.w	get_char_channel
	bra.s	.l01df8
.l01de8:
	cmpi.b	#$20,d0                         ; control key: scancode handling
	bcs.w	line_editor_ctrl_key
	cmpi.b	#$7f,d0
	beq.w	line_editor_ctrl_key
.l01df8:
	andi.w	#$ff,d0
	cmp.w	d3,d5
	beq.w	line_editor_loop
	movea.l	a4,a0
	moveq	#0,d1
	move.w	(sp),d2
	bra.s	.l01e12
.l01e0a:
	subq.w	#1,d2
	bmi.w	err_syntax
.l01e10:
	addq.l	#1,a0
.l01e12:
	subq.w	#1,d2
	bmi.w	.l01fc0
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l01e12
	cmpi.b	#$5e,d7
	bne.s	.l01e30
	cmpi.b	#$20,d0
	bcc.s	.l01e12
	moveq	#-1,d1
	bra.s	.l01e12
.l01e30:
	cmpi.b	#$3c,d7
	beq.s	.l01e12
	cmpi.b	#$3e,d7
	beq.s	.l01e12
	cmpi.b	#$2b,d7
	beq.w	.l01fb0
	cmpi.b	#$2d,d7
	beq.w	.l01fa2
	cmpi.b	#$b6,d7
	beq.s	.l01e5c
	cmpi.b	#$61,d7
	bcs.s	.l01e5c
	andi.w	#$df,d7
.l01e5c:
	cmpi.b	#$58,d7
	beq.s	.l01e0a
	cmpi.b	#$53,d7
	beq.s	.l01e0a
	cmpi.b	#$4d,d7
	beq.s	.l01e12
	cmpi.b	#$43,d7
	bne.s	.l01e82
	subq.w	#2,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01e10
	move.b	(a0)+,d0
	bra.s	.l01e12
.l01e82:
	cmpi.b	#$20,d0
	bcs.w	.l01f6e
	cmpi.b	#$30,d0
	bcs.s	.l01edc
	cmpi.b	#$3a,d0
	bcs.s	.l01f12
	cmpi.b	#$41,d0
	bcs.s	.l01edc
	cmpi.b	#$5b,d0
	bcs.w	.l01f3c
	cmpi.b	#$61,d0
	bcs.s	.l01edc
	cmpi.b	#$7b,d0
	bcs.w	.l01f3c
	cmpi.b	#$9e,d0
	beq.s	.l01f24
	cmpi.b	#$e1,d0
	beq.s	.l01f24
	cmpi.b	#$39,d0
	bvc.s	.l01edc
	lea	upper_table(pc),a1
	suba.w	#$80,a1
	adda.w	d0,a1
	move.w	d0,-(sp)
	move.b	(a1),d0
	cmp.b	$74(a1),d0
	movem.w	(sp)+,d0
	bne.s	.l01f24
.l01edc:
	cmpi.b	#$ba,d0
	beq.s	.l01f08
	cmpi.b	#$60,d0
	beq.s	.l01f08
	cmpi.b	#$b9,d0
	beq.s	.l01f08
	cmpi.b	#$7e,d0
	beq.s	.l01f08
	btst	#$1e,d0
	bne.s	.l01f02
	cmpi.w	#$3,date_mode(a5)
	bne.s	.l01f18
.l01f02:
	cmpi.b	#$5e,d0
	bne.s	.l01f18
.l01f08:
	tst.l	d0
	bmi.s	.l01f36
	move.b	d0,dead_key(a5)
	bra.s	.l01f36
.l01f12:
	cmpi.b	#$30,d7
	bra.s	.l01f1c
.l01f18:
	cmpi.b	#$25,d7
.l01f1c:
	bne.s	.l01f6e
.l01f1e:
	moveq	#-1,d1
	bra.w	.l01e12
.l01f24:
	cmpi.b	#$55,d7
	bne.s	.l01f2c
	move.b	(a1),d0
.l01f2c:
	cmpi.b	#$4c,d7
	bne.s	.l01f36
	move.b	$74(a1),d0
.l01f36:
	cmpi.b	#$25,d7
	bra.s	.l01f54
.l01f3c:
	cmpi.b	#$55,d7
	bne.s	.l01f46
	andi.b	#$df,d0
.l01f46:
	cmpi.b	#$4c,d7
	bne.s	.l01f50
	ori.b	#$20,d0
.l01f50:
	cmpi.b	#$41,d7
.l01f54:
	beq.s	.l01f1e
	cmpi.b	#$b6,d7
	beq.s	.l01f1e
	cmpi.b	#$85,d7
	beq.s	.l01f1e
	tst.w	date_mode(a5)
	beq.s	.l01f6e
	cmpi.b	#$41,d7
	beq.s	.l01f1e
.l01f6e:
	cmpi.b	#$25,d7
	beq.s	.l01fbc
	cmpi.b	#$30,d7
	beq.s	.l01fbc
	cmpi.b	#$41,d7
	beq.s	.l01fbc
	cmpi.b	#$85,d7
	beq.s	.l01fbc
	cmpi.b	#$b6,d7
	beq.s	.l01fbc
	cmpi.b	#$4c,d7
	beq.s	.l01fbc
	cmpi.b	#$55,d7
	beq.s	.l01fbc
	cmpi.b	#$4d,d7
	beq.s	.l01fbc
	bra.w	err_syntax
.l01fa2:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01fbc
	moveq	#0,d1
	bra.s	.l01fbc
.l01fb0:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d0
	bne.s	.l01fbc
	moveq	#-1,d1
.l01fbc:
	bra.w	.l01e12
.l01fc0:
	tst.w	d1
	beq.w	line_editor_loop
	tst.b	dead_key_shown(a5)
	bne.s	.l01ffa
	tst.b	insert_mode(a5)
	beq.s	.l02000
	cmp.w	d3,d4
	beq.s	.l02000
	move.w	d0,-(sp)
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l01fea
	addq.w	#1,d4
.l01fea:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l01fea
	bsr.w	line_editor_redraw
	move.w	(sp)+,d0
.l01ffa:
	move.b	dead_key(a5),dead_key_shown(a5)
.l02000:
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
	beq.s	.l02026
	moveq	#68,d0                          ; ESC D: cursor left (after a dead key)
	bsr.w	print_esc_sequence
	st	dead_key_shown(a5)
	bra.w	line_editor_loop
.l02026:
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
.l0208a:
	move.b	1(a2),(a2)+
	dbra	d7,.l0208a
	bsr.s	line_editor_redraw
	bra.s	line_editor_next

;------------------------------------------------------------------------------
; Line editor: Insert ($52; SHIFT toggles insert mode) inserts a space, right ($4d) and left ($4b) move
; the cursor (left at position 0 exits with -2 when the format allows).
;------------------------------------------------------------------------------
line_editor_cursor_keys:
	cmpi.b	#$52,d0
	bne.s	.l020ce
	btst	#$a,d0
	beq.s	.l020aa
	not.b	insert_mode(a5)                        ; SHIFT Insert: toggle insert mode
	bra.w	line_editor_loop
.l020aa:
	cmp.w	d3,d4
	beq.s	line_editor_next
	move.w	d4,d7
	sub.w	d3,d7
	moveq	#32,d0
	swap	d0
	lea	0(a3,d3.w),a2
	cmp.w	d4,d5
	beq.s	.l020c0
	addq.w	#1,d4
.l020c0:
	move.b	(a2),d0
	swap	d0
	move.b	d0,(a2)+
	dbra	d7,.l020c0
	bsr.s	line_editor_redraw
	bra.s	line_editor_next
.l020ce:
	cmpi.b	#$4d,d0
	bne.s	.l020e4
	cmp.w	d3,d4
	beq.s	line_editor_next
	addq.w	#1,d3
	moveq	#67,d0                          ; ESC C: cursor right
	bsr.w	print_esc_sequence
	bra.w	line_editor_loop
.l020e4:
	cmpi.b	#$4b,d0
	bne.s	.l02106
	tst.w	d3
	bne.s	.l020fa
	btst	#$1e,d7
	beq.w	line_editor_loop
	moveq	#-2,d0
	bra.s	line_editor_exit
.l020fa:
	subq.w	#1,d3
	moveq	#68,d0
	bsr.w	print_esc_sequence
	bra.w	line_editor_loop
.l02106:
	bra.w	line_editor_loop

;------------------------------------------------------------------------------
; Line editor: redraws the line from the cursor to the end (raw characters via ESC-less output), pads
; with the fill char d6 or a space and moves the cursor back (ESC D).
;------------------------------------------------------------------------------
line_editor_redraw:
	lea	0(a3,d3.w),a2
	move.w	d4,d7
	sub.w	d3,d7
	bra.s	.l02120
.l02114:
	moveq	#1,d0
	bsr.w	output_char
	move.b	(a2)+,d0
	bsr.w	output_char
.l02120:
	dbra	d7,.l02114
	move.b	d6,d0
	bne.s	.l0213e
	moveq	#32,d0
	bsr.w	output_char
	move.w	d4,d7
	sub.w	d3,d7
.l02132:
	moveq	#68,d0
	bsr.w	print_esc_sequence
.l02138:
	dbra	d7,.l02132
	rts
.l0213e:
	move.w	d5,d7
	sub.w	d4,d7
	bra.s	.l02148
.l02144:
	bsr.w	output_char
.l02148:
	dbra	d7,.l02144
	move.w	d5,d7
	sub.w	d3,d7
	bra.s	.l02138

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
	beq.s	.l02162
	moveq	#32,d6
	move.l	d0,-(sp)
	bsr.s	line_editor_redraw
	move.l	(sp)+,d0
.l02162:
	rts

;------------------------------------------------------------------------------
; Checks the key d0 against the exit keys of the format (X<char> for an ASCII code, S<char> for a
; scancode, '<' / '>' flags); a match leaves the editor with that key. Bad format -> ERROR 2.
;------------------------------------------------------------------------------
line_editor_check_exit_key:
	movea.l	a4,a0
	move.w	4(sp),d2
	bra.s	.l02178
.l0216c:
	subq.w	#1,d2
	addq.l	#1,a0
.l02170:
	subq.w	#1,d2
	bmi.w	err_syntax
	addq.l	#1,a0
.l02178:
	subq.w	#1,d2
	bpl.s	.l0217e
	rts
.l0217e:
	move.b	(a0)+,d7
	cmpi.b	#$20,d7
	beq.s	.l02178
	cmpi.b	#$5e,d7
	beq.s	.l02178
	cmpi.b	#$61,d7
	bcs.s	.l02196
	subi.b	#$20,d7
.l02196:
	cmpi.b	#$43,d7
	beq.s	.l0216c
	cmpi.b	#$2b,d7
	beq.s	.l02170
	cmpi.b	#$2d,d7
	beq.s	.l02170
	cmpi.b	#$3e,d7
	bne.s	.l021b2
	bset	#$1f,d7
.l021b2:
	cmpi.b	#$3c,d7
	bne.s	.l021bc
	bset	#$1e,d7
.l021bc:
	move.l	d0,d1
	cmpi.b	#$58,d7
	beq.s	.l021cc
	swap	d1
	cmpi.b	#$53,d7
	bne.s	.l02178
.l021cc:
	subq.w	#1,d2
	bmi.w	err_syntax
	cmp.b	(a0)+,d1
	bne.s	.l02178
	addq.l	#4,sp
	bra.w	line_editor_exit

;------------------------------------------------------------------------------
; Reads the next byte of the buffered input file a3 (channel record: handle, buffer at 8, size at $c,
; position at $e); refills the buffer with Fread, putting CHR$(26) after the end of file.
; Out: d0 = byte, d1 = position. Fread error -> mod_182.
;------------------------------------------------------------------------------
file_read_byte:
	moveq	#0,d1
	move.w	$e(a3),d1
	movea.l	8(a3),a4
	cmp.w	$c(a3),d1
	bne.s	.l02214
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$3f,-(sp)                      ; Fread
	bsr.w	rt_gemdos
	bmi.w	err_tos
	adda.w	#$c,sp
	cmp.w	$c(a3),d0
	beq.s	.l0220e
	move.b	#$1a,0(a4,d0.w)                 ; end of file marker CHR$(26)
.l0220e:
	clr.w	$e(a3)
	clr.w	d1
.l02214:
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
.l0222a:
	move.w	d0,-(sp)
	bsr.s	close_channel
	move.w	(sp)+,d0
	subq.w	#1,d0
	bne.s	.l0222a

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
	bne.s	.l02248
	clr.w	cmd_channel(a5)
.l02248:
	asl.w	#4,d0
	lea	channel_table(a5),a3
	adda.w	d0,a3
	move.w	(a3),d4
	beq.s	.l022b6
	move.b	3(a3),d0
	cmpi.b	#$4b,d0
	bne.s	.l02262
	subq.b	#1,ikbd_peek_flag(a5)                     ; 'K' channel: one keyboard peek user less
.l02262:
	cmpi.b	#$4f,d0                         ; 'O' file: write the buffer
	bne.s	.l02290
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
.l02290:
	subq.w	#3,d4
	bcs.s	.l022a6
	move.w	(a3),-(sp)
	move.w	#$3e,-(sp)                      ; Fclose
	clr.l	(a3)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#4,sp
.l022a6:
	clr.l	(a3)
	moveq	#0,d4
	move.w	$c(a3),d4
	addq.w	#1,d4
	andi.w	#$fffe,d4
	bne.s	.l022ba
.l022b6:
	movea.l	(sp)+,a3
	rts
.l022ba:
	movea.l	8(a3),a4
	lea	channel_buffers(a5),a1
	moveq	#15,d0
.l022c4:
	cmpa.l	(a1),a4
	bcc.s	.l022ca
	sub.l	d4,(a1)
.l022ca:
	adda.w	#$10,a1
	dbra	d0,.l022c4
	adda.l	d4,a4
	neg.l	d4
	bsr.w	str_heap_shift
	movea.l	heap_ptr4(a5),a0
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l022fc
.l022e6:
	move.w	(a0)+,d0
	move.l	(a0)+,d3
	bpl.s	.l022fa
	movea.l	d3,a1
	cmpa.l	(a1),a0
	bne.s	.l022fa
	cmp.w	(a0),d2
	bne.s	.l022fa
	move.l	a5,(a1)+
	clr.w	(a1)
.l022fa:
	adda.l	d0,a0
.l022fc:
	cmpa.l	d1,a0
	bcs.s	.l022e6
	bra.s	.l022b6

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
	bra.s	.l0237c
.l02330:
	move.w	(a1)+,d2
	movea.l	(a1)+,a2
	move.l	a0,-(sp)
	tst.b	d2
	bmi.s	.l0235e
	move.l	#$6000a,d0
	subq.b	#2,d2
	bcs.s	.l0234c
	move.l	#$20004,d0
	subq.b	#2,d2
.l0234c:
	addq.b	#1,d2
	bmi.s	.l02352
	swap	d0
.l02352:
	adda.w	d0,a2
	bra.s	.l02358
.l02356:
	move.b	-(a2),-(a0)
.l02358:
	dbra	d0,.l02356
	bra.s	.l0237a
.l0235e:
	move.w	4(a2),d1
	movea.l	(a2),a2
	move.w	d1,d0
	addq.b	#1,d0
	andi.w	#$fffe,d0
	adda.w	d0,a2
	lsr.w	#1,d0
	bra.s	.l02374
.l02372:
	move.w	-(a2),-(a0)
.l02374:
	dbra	d0,.l02372
	move.w	d1,-(a0)
.l0237a:
	move.l	(sp)+,-(a0)
.l0237c:
	dbra	d5,.l02330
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
	move.l	$748(a5),-(sp)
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
	bne.s	.l02420
	movea.l	prog_text(a5),a0
	jmp	(a0)
.l02420:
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
.l02432:
	move.l	a1,d1
	add.l	a0,d1
	lsr.l	#1,d1
	movea.l	d1,a2
	lsr.w	#1,d1
	bcc.s	.l02440
	subq.l	#3,a2
.l02440:
	cmp.w	(a2),d0
	bcs.s	.l0244a
	movea.l	a2,a0
	addq.l	#6,a0
	bra.s	.l0244e
.l0244a:
	movea.l	a2,a1
	subq.l	#6,a1
.l0244e:
	cmpa.l	a0,a1
	bcc.s	.l02432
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
	bcs.s	.l02470
	moveq	#0,d1
.l02470:
	addq.w	#8,d1
	bra.s	.l02476
.l02474:
	move.b	(a0)+,(a1)+
.l02476:
	dbra	d1,.l02474
	movem.l	(a5),d0-d1
	movea.l	prog_header(a5),a2
	movea.l	(a2)+,a0
	adda.l	(a2)+,a0
	adda.l	prog_text(a5),a0
	movea.l	a0,a1
	adda.l	(a2)+,a1
	bra.s	.l0249a
.l02490:
	cmp.l	(a0)+,d0
	bne.s	.l02498
	cmp.l	(a0),d1
	beq.s	label_found
.l02498:
	addq.l	#8,a0
.l0249a:
	cmpa.l	a1,a0
	bcs.s	.l02490

;------------------------------------------------------------------------------
; Raises ERROR 8 (Undefined statement).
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
	bcc.s	.l024d2
	cmp.w	d3,d1
	scc	d4
	bcs.s	.l024be
	move.w	d3,d1
.l024be:
	movea.l	d0,a0
	asl.w	#5,d2
	lea	fkey_strings(a5),a1
	adda.w	d2,a1
	bra.s	.l024cc
.l024ca:
	move.b	(a0)+,(a1)+
.l024cc:
	dbra	d1,.l024ca
	and.b	d4,(a1)
.l024d2:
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
	bcc.s	.l024ec
	move.w	d3,d4
.l024ec:
	cmp.w	d4,d4
	bra.s	.l024f2
.l024f0:
	cmpm.b	(a1)+,(a0)+
.l024f2:
	dbne	d4,.l024f0
	bne.s	.l02500
	cmp.w	d3,d1
	movem.l	(sp)+,d4/a0-a1
	rts
.l02500:
	bcc.s	.l0250a
	moveq	#-1,d4
	movem.l	(sp)+,d4/a0-a1
	rts
.l0250a:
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
	bsr.w	fp_pow_single
	movem.l	(sp)+,d4-d7/a2
	rts

;------------------------------------------------------------------------------
; jsr $14c8(a5): double power (mod_186), keeping d6/d7/a2/a3.
; jsr $14c8(a5): double power d0/d1/d4 = d0/d1/d4 (base) ^ d2/d3/d5 (exponent) (keeps d6-d7/a2-a3)
;------------------------------------------------------------------------------
rt_double_pow:
	movem.l	d6-d7/a2-a3,-(sp)
	bsr.w	fp_pow_double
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

;------------------------------------------------------------------------------
; @(row,column) body: builds ESC 'Y' row+32 column+32 in a 4-byte temporary (d0/d1 out).
; Also the base of the UPPER$ table: label+$80 = upper_table (indexed by characters $80-$b4).
;------------------------------------------------------------------------------
print_at_body:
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
	bra.s	upper_loop_count

;------------------------------------------------------------------------------
; UPPER$ loop: a-z -> A-Z, characters $80-$b4 through upper_table, others unchanged.
;------------------------------------------------------------------------------
upper_next_char:
	move.b	(a0),d0
	cmpi.b	#$61,d0
	bcs.s	upper_store_char
	cmpi.b	#$7b,d0
	bcs.s	.l025a6
	cmpi.b	#$80,d0
	bcs.s	upper_store_char
	cmpi.b	#$b5,d0
	bcc.s	upper_store_char
	move.b	print_at_body(pc,d0.w),d0       ; $80-$b4: table at print_at_body+$80 = upper_table
	bra.s	upper_store_char
.l025a6:
	subi.b	#$20,d0

;------------------------------------------------------------------------------
; UPPER$ loop: stores the converted character. Also the base of the LOWER$ table: label+$80 = lower_table
; (indexed by characters $80-$b8).
;------------------------------------------------------------------------------
upper_store_char:
	move.b	d0,(a0)+

;------------------------------------------------------------------------------
; UPPER$ loop counter (d1 characters); restores d0-d1/a0 and returns.
;------------------------------------------------------------------------------
upper_loop_count:
	dbra	d1,upper_next_char
	movem.l	(sp)+,d0-d1/a0
	rts

; UPPER$ conversion table for the Atari characters $80-$b4 (umlauts and accented letters -> capitals).
; Also used by the string comparison (via -$80).
upper_table:
	dc.w	$809a,$9041,$8eb6,$8f80,$4545,$4549,$4949,$8e8f
	dc.w	$9092,$924f,$994f,$5555,$5999,$9a9b,$9c9d,$9e9f
	dc.w	$4149,$4f55,$a5a5,$414f,$a8a9,$aaab,$acad,$aeaf
	dc.w	$b7b8,$b2b2,$b5b5,$b6b7,$b81e

;------------------------------------------------------------------------------
; LOWER$: converts the string d0/d1 to lower case in place.
; jsr $14dc(a5): LOWER$: converts the string d0/d1 to lower case in place
;------------------------------------------------------------------------------
rt_lower:
	movem.l	d0-d1/a0,-(sp)
	movea.l	d0,a0
	clr.w	d0
	bra.s	.l02620
.l025fa:
	move.b	(a0),d0
	cmpi.b	#$41,d0
	bcs.s	.l0261e
	cmpi.b	#$5b,d0
	bcs.s	.l0261a
	cmpi.b	#$80,d0
	bcs.s	.l0261e
	cmpi.b	#$b9,d0
	bcc.s	.l0261e
	move.b	upper_store_char(pc,d0.w),d0
	bra.s	.l0261e
.l0261a:
	addi.b	#$20,d0
.l0261e:
	move.b	d0,(a0)+
.l02620:
	dbra	d1,.l025fa
	movem.l	(sp)+,d0-d1/a0
	rts

; LOWER$ conversion table for the Atari characters $80-$b8 (capital umlauts/accents -> lower case).
lower_table:
	dc.w	$8781,$8283,$8485,$8687,$8889,$8a8b,$8c8d,$8486
	dc.w	$8291,$9193,$9495,$9697,$9894,$819b,$9c9d,$9e9f
	dc.w	$a0a1,$a2a3,$a4a4,$a6a7,$a8a9,$aaab,$acad,$aeaf
	dc.w	$b0b1,$b3b3,$b4b4,$85b0,$b11e

;------------------------------------------------------------------------------
; MIRROR$: returns a new temporary with the characters of d0/d1 in reverse order.
; jsr $14e0(a5): MIRROR$: new temporary = the string d0/d1 reversed
;------------------------------------------------------------------------------
rt_mirror:
	movem.l	d1/a0-a1,-(sp)
	movea.l	d0,a1
	adda.w	d1,a1
	bsr.w	str_alloc_temp
	bra.s	.l02674
.l02672:
	move.b	-(a1),(a0)+
.l02674:
	dbra	d1,.l02672
	movem.l	(sp)+,d1/a0-a1
	rts

;------------------------------------------------------------------------------
; BITBLT form conversion: a0 = monochrome block (word 2, width, height, data), a1 = destination;
; writes per plane of the current resolution the source words masked with the colour bit of d0.
; Wrong block format -> ERROR 5.
; jsr $14e4(a5): BITBLT conversion: copies a one-plane image a0 (header 2, width, height, data) into screen-format
; planes at a1 using colour bits d0; bad header -> ERROR 5
;------------------------------------------------------------------------------
rt_bitblt_convert:
	movem.l	d6-d7/a4,-(sp)
	bsr.w	bitblt_res_params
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
.l026a2:
	movem.l	d1/a0-a1,-(sp)
	lsr.w	#1,d0
	subx.l	d2,d2
	bra.s	.l026b6
.l026ac:
	swap	d1
.l026ae:
	move.w	(a0)+,d3
	and.w	d2,d3
	move.w	d3,(a1)
	adda.w	d6,a0
.l026b6:
	dbra	d1,.l026ae
	swap	d1
	dbra	d1,.l026ac
	movem.l	(sp)+,d1/a0-a1
	addq.l	#2,a1
	subq.w	#2,d7
	bne.s	.l026a2
	movem.l	(sp)+,d6-d7/a4
	rts

;------------------------------------------------------------------------------
; jsr $14e8(a5): BITBLT with both MFDBs the same (screen -> screen in 3.57; the 3.05 header says memory -> memory), via
; bitblt_common; d0 = mode, d2-d5 = rectangles
;------------------------------------------------------------------------------
rt_bitblt_screen_to_screen:
	movem.l	d6-d7/a3-a5,-(sp)
	lea	bitblt_mode_table(pc),a5
	andi.w	#$f,d0
	add.w	d0,d0
	adda.w	0(a5,d0.w),a5
	bsr.w	bitblt_res_params
	bsr.w	bitblt_clip_negative
	bsr.w	bitblt_clip_screen
	exg	d2,d4
	bsr.w	bitblt_clip_screen
	exg	d2,d4
	movea.l	$44e.w,a0                       ; _v_bas_ad
	movea.l	a0,a1
	move.w	d6,d1
	mulu.w	d2,d1
	adda.l	d1,a1
	move.w	d3,d2
	swap	d3
	swap	d2
	move.w	d6,d1
	mulu.w	d4,d1
	adda.l	d1,a0
	swap	d4
	move.w	d2,d1
	lsr.w	#4,d1
	mulu.w	d7,d1
	adda.l	d1,a1
	move.w	d3,d0
	move.w	d4,d1
	lsr.w	#4,d1
	mulu.w	d7,d1
	adda.l	d1,a0
	move.w	d4,d3
	move.w	d6,d4
	move.w	d6,d5
	bra.w	bitblt_copy_lines

; BITBLT resolution table, 8 bytes per sshiftmd (low, medium, high): bytes per 16-pixel group (all planes),
; bytes per screen line, offset (from the long itself) of the line routine for that number of planes.
bitblt_res_table:
	dc.w	$0008,$00a0,$0000,$01d2,$0004,$00a0,$0000,$0172
	dc.w	$0002,$0050,$0000,$00ec

;------------------------------------------------------------------------------
; BITBLT: reads the resolution parameters for the current sshiftmd: d7 = bytes per 16-pixel group,
; d6 = bytes per line, a4 = line routine (4, 2 or 1 planes).
;------------------------------------------------------------------------------
bitblt_res_params:
	move.b	$44c.w,d7                       ; sshiftmd, sshiftmd 0/1/2
	andi.w	#$3,d7
	asl.w	#3,d7
	lea	bitblt_res_table(pc,d7.w),a4
	move.w	(a4)+,d7
	move.w	(a4)+,d6
	adda.l	(a4),a4
	rts

; BITBLT: 16 word offsets (from this table) of the logic-operation snippets for the modes 0-15 (VDI
; logic ops: d0 = source, d2 = destination, d3 = mask of the bits to change; return through jmp (a0)).
bitblt_mode_table:
	dc.w	$0226,$022c,$0236,$0240,$024a,$0250,$0252,$0258
	dc.w	$025e,$0266,$026e,$0272,$027a,$0282,$028a,$0294

;------------------------------------------------------------------------------
; BITBLT: clips negative source/destination coordinates on both axes (calls bitblt_clip_negative_axis
; twice; the words of d2-d5 are swapped between the calls).
;------------------------------------------------------------------------------
bitblt_clip_negative:
	bsr.w	bitblt_clip_negative_axis

;------------------------------------------------------------------------------
; BITBLT clip one axis: d2 = source, d4 = destination, d3 = size, d5 = source size: size = min(d3,d5); a
; negative d2 or d4 is moved to 0 and the size reduced accordingly. Swaps d2-d5.
;------------------------------------------------------------------------------
bitblt_clip_negative_axis:
	swap	d2
	swap	d3
	swap	d4
	swap	d5
	cmp.w	d3,d5
	bge.s	.l0278c
	move.w	d5,d3
.l0278c:
	tst.w	d4
	bpl.s	.l02796
	sub.w	d4,d2
	add.w	d4,d3
	clr.w	d4
.l02796:
	tst.w	d2
	bpl.s	.l027a0
	sub.w	d2,d4
	add.w	d2,d3
	clr.w	d2
.l027a0:
	rts

;------------------------------------------------------------------------------
; BITBLT: clips the size d3 so that the rectangle at d4 stays on the screen (640 or 320 wide, 400 or 200
; high, from sshiftmd), on both axes.
;------------------------------------------------------------------------------
bitblt_clip_screen:
	move.w	#$280,d1                        ; 640 pixels wide (320 in low resolution)
	tst.b	$44c.w                          ; sshiftmd
	bne.s	.l027ae
	lsr.w	#1,d1
.l027ae:
	bsr.s	bitblt_clip_screen_axis
	move.w	#$190,d1                        ; 400 lines high (200 below high resolution)
	cmpi.b	#$2,$44c.w                      ; sshiftmd
	beq.s	bitblt_clip_screen_axis
	lsr.w	#1,d1

;------------------------------------------------------------------------------
; BITBLT clip one axis to d1 = screen size: d3 = min(d3, d1-d4). Swaps d2-d4.
;------------------------------------------------------------------------------
bitblt_clip_screen_axis:
	swap	d2
	swap	d3
	swap	d4
	sub.w	d4,d1
	cmp.w	d3,d1
	bge.s	.l027cc
	move.w	d1,d3
.l027cc:
	rts

;------------------------------------------------------------------------------
; BITBLT main loop: from the bit offsets of source/destination computes shift and edge masks, then per line
; calls the line routine (a4) with a2 = destination, a3 = source, a5 = logic op; a0/a1 advance by d4/d5.
; Restores d6-d7/a3-a5 and returns from the rt_bitblt_* routine.
;------------------------------------------------------------------------------
bitblt_copy_lines:
	moveq	#15,d6
	and.w	d6,d2
	and.w	d6,d3
	cmp.w	d2,d3
	bcc.s	.l027de
	suba.w	d7,a0
	addi.w	#$10,d3
.l027de:
	move.w	d3,d1
	sub.w	d2,d1
	move.w	d3,d2
	moveq	#-1,d3
	lsr.l	d2,d3
	swap	d1
	add.w	d2,d0
	move.w	d0,d1
	ble.s	.l02826
	swap	d2
	tst.w	d2
	ble.s	.l02826
	swap	d2
	lsr.w	#4,d1
	bra.s	.l02820
.l027fc:
	swap	d2
	movem.l	d1-d3/a0-a1,-(sp)
	movem.w	d0/d4-d5,-(sp)
	movea.l	a0,a2
	movea.l	a1,a3
	moveq	#0,d4
	moveq	#0,d5
	moveq	#0,d6
	moveq	#0,d7
	jsr	(a4)
	movem.w	(sp)+,d0/d4-d5
	movem.l	(sp)+,d1-d3/a0-a1
	adda.w	d4,a0
	adda.w	d5,a1
.l02820:
	swap	d2
	dbra	d2,.l027fc
.l02826:
	movem.l	(sp)+,d6-d7/a3-a5
	rts
	move.w	d0,-(sp)                        ; 1-plane (high resolution) line routine
	lea	blit_mono_store_long(pc),a0
	lsr.w	#1,d1
	bcc.s	blit_mono_next
	swap	d3
	swap	d1
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	move.w	(a2),d2
	lea	blit_mono_first_stored(pc),a0
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 1-plane line: stores the first (partial) destination word, then continues with full masks.
;------------------------------------------------------------------------------
blit_mono_first_stored:
	move.w	d2,(a2)+
	move.w	#$ffff,d3
	swap	d1
	lea	blit_mono_store_long(pc),a0
	bra.s	blit_mono_next

;------------------------------------------------------------------------------
; BITBLT 1-plane line loop: fetches two source words shifted into d0 (32 pixels), loads the destination long
; and jumps to the logic op (a5).
;------------------------------------------------------------------------------
blit_mono_loop:
	swap	d1
	swap	d4
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	move.w	d0,d2
	swap	d4
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	swap	d0
	move.w	d2,d0
	swap	d0
	move.l	(a2),d2
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 1-plane line: stores the combined long (32 pixels), full mask for the next.
;------------------------------------------------------------------------------
blit_mono_store_long:
	move.l	d2,(a2)+
	moveq	#-1,d3
	swap	d1

;------------------------------------------------------------------------------
; BITBLT 1-plane line: loop counter; then the right edge word with its mask.
;------------------------------------------------------------------------------
blit_mono_next:
	dbra	d1,blit_mono_loop
	move.w	(sp)+,d2
	andi.w	#$f,d2
	beq.s	blit_mono_done
	moveq	#-1,d0
	lsr.w	d2,d0
	not.w	d0
	clr.w	d3
	swap	d3
	and.w	d0,d3
	swap	d1
	swap	d4
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	move.w	(a2),d2
	lea	blit_mono_last_stored(pc),a0
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 1-plane line: stores the last (partial) destination word.
;------------------------------------------------------------------------------
blit_mono_last_stored:
	move.w	d2,(a2)+
	swap	d1

;------------------------------------------------------------------------------
; BITBLT 1-plane line: end (rts).
;------------------------------------------------------------------------------
blit_mono_done:
	rts
	move.w	d0,-(sp)                        ; 2-plane (medium resolution) line routine
	swap	d3
	lea	blit_med_store(pc),a0
	bra.s	blit_med_next

;------------------------------------------------------------------------------
; BITBLT 2-plane line loop: one 16-pixel group of both planes: shifts two source words into d0 and combines
; them with the destination long through the logic op (a5).
;------------------------------------------------------------------------------
blit_med_loop:
	swap	d1
	move.w	d3,d2
	swap	d3
	move.w	d3,-(sp)
	move.w	d2,d3
	swap	d4
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	swap	d5
	move.w	(a3)+,d5
	move.w	d0,d2
	move.l	d5,d0
	lsr.l	d1,d0
	swap	d0
	move.w	d2,d0
	swap	d0
	move.l	(a2),d2
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 2-plane line: stores the combined long, restores the mask.
;------------------------------------------------------------------------------
blit_med_store:
	move.l	d2,(a2)+
	moveq	#-1,d3
	move.w	(sp)+,d3
	swap	d1

;------------------------------------------------------------------------------
; BITBLT 2-plane line: group counter; the last group with the right edge mask.
;------------------------------------------------------------------------------
blit_med_next:
	dbra	d1,blit_med_loop
	move.w	(sp),d2
	bmi.s	.l028fe
	andi.w	#$f,d2
	beq.s	.l028fe
	moveq	#-1,d0
	lsr.w	d2,d0
	not.w	d0
	and.w	d0,d3
	move.w	d1,(sp)
	clr.w	d1
	bra.s	blit_med_loop
.l028fe:
	addq.l	#2,sp
	rts
	move.w	d0,-(sp)                        ; 4-plane (low resolution) line routine
	swap	d3
	lea	blit_low_store_planes01(pc),a0
	lea	blit_low_store_planes23(pc),a1
	bra.s	blit_low_next

;------------------------------------------------------------------------------
; BITBLT 4-plane line loop: planes 0-1 of one 16-pixel group, through the logic op (a5).
;------------------------------------------------------------------------------
blit_low_loop:
	swap	d1
	move.w	d3,d2
	swap	d3
	move.w	d3,-(sp)
	move.w	d2,d3
	swap	d4
	move.w	(a3)+,d4
	move.l	d4,d0
	lsr.l	d1,d0
	swap	d5
	move.w	(a3)+,d5
	move.w	d0,d2
	move.l	d5,d0
	lsr.l	d1,d0
	swap	d0
	move.w	d2,d0
	swap	d0
	move.l	(a2),d2
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 4-plane line: stores planes 0-1, prepares planes 2-3 (a0/a1 exchanged for the return).
;------------------------------------------------------------------------------
blit_low_store_planes01:
	move.l	d2,(a2)+
	swap	d6
	move.w	(a3)+,d6
	move.l	d6,d0
	lsr.l	d1,d0
	swap	d7
	move.w	(a3)+,d7
	move.w	d0,d2
	move.l	d7,d0
	lsr.l	d1,d0
	swap	d0
	move.w	d2,d0
	swap	d0
	move.l	(a2),d2
	exg	a1,a0
	jmp	(a5)

;------------------------------------------------------------------------------
; BITBLT 4-plane line: stores planes 2-3, restores the mask.
;------------------------------------------------------------------------------
blit_low_store_planes23:
	move.l	d2,(a2)+
	exg	a0,a1
	moveq	#-1,d3
	move.w	(sp)+,d3
	swap	d1

;------------------------------------------------------------------------------
; BITBLT 4-plane line: group counter; the last group with the right edge mask.
;------------------------------------------------------------------------------
blit_low_next:
	dbra	d1,blit_low_loop
	move.w	(sp),d2
	bmi.s	.l0297c
	andi.w	#$f,d2
	beq.s	.l0297c
	moveq	#-1,d0
	lsr.w	d2,d0
	not.w	d0
	and.w	d0,d3
	move.w	d1,(sp)
	clr.w	d1
	bra.s	blit_low_loop
.l0297c:
	addq.l	#2,sp
	rts
	or.l	d3,d2                           ; logic op snippets for the modes 0-15 (via bitblt_mode_table)
	eor.l	d3,d2
	jmp	(a0)
	not.l	d3
	or.l	d3,d0
	not.l	d3
	and.l	d0,d2
	jmp	(a0)
	not.l	d0
	and.l	d3,d0
	or.l	d0,d2
	eor.l	d3,d2
	jmp	(a0)
	and.l	d3,d0
	or.l	d3,d2
	eor.l	d3,d2
	or.l	d0,d2
	jmp	(a0)
	and.l	d3,d0
	not.l	d0
	and.l	d0,d2
	jmp	(a0)
	and.l	d3,d0
	eor.l	d0,d2
	jmp	(a0)
	and.l	d3,d0
	or.l	d0,d2
	jmp	(a0)
	and.l	d3,d0
	or.l	d0,d2
	eor.l	d3,d2
	jmp	(a0)
	and.l	d3,d0
	eor.l	d0,d2
	eor.l	d3,d2
	jmp	(a0)
	eor.l	d3,d2
	jmp	(a0)
	eor.l	d3,d2
	and.l	d3,d0
	or.l	d0,d2
	jmp	(a0)
	or.l	d3,d2
	and.l	d3,d0
	eor.l	d0,d2
	jmp	(a0)
	not.l	d0
	and.l	d3,d0
	or.l	d0,d2
	jmp	(a0)
	eor.l	d3,d2
	not.l	d0
	and.l	d3,d0
	or.l	d0,d2
	jmp	(a0)
	or.l	d3,d2
	jmp	(a0)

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
	bmi.s	.l02a68
	bsr.s	malloc_linked
	moveq	#0,d1
	move.l	(sp)+,d2
	addq.l	#1,d2
	lsr.l	#2,d2
	bcc.s	.l02a42
	move.w	d1,(a0)+
.l02a42:
	lsr.l	#1,d2
	bcc.s	.l02a48
	move.l	d1,(a0)+
.l02a48:
	lsr.l	#1,d2
	bcc.s	.l02a58
	bra.s	.l02a54
.l02a4e:
	swap	d2
.l02a50:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02a54:
	move.l	d1,(a0)+
	move.l	d1,(a0)+
.l02a58:
	dbra	d2,.l02a50
	swap	d2
	dbra	d2,.l02a4e
	movem.l	(sp)+,d1-d2/a0-a2
	rts
.l02a68:
	move.w	#$48,-(sp)                      ; MEMORY(-1): Malloc(-1)
	bsr.w	rt_gemdos
	movem.l	(sp)+,d1-d2/a0-a2
	addq.l	#6,sp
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
	bra.s	.l02a8a
.l02a88:
	move.b	(a1)+,(a0)+
.l02a8a:
	dbra	d1,.l02a88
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
;------------------------------------------------------------------------------
key_buffer_full:
	bra.w	bell

;------------------------------------------------------------------------------
; Outputs the character d0 on the current output (sub_09702).
;------------------------------------------------------------------------------
char_out_stub:
	bra.w	output_char

;------------------------------------------------------------------------------
; Jumps to poll_keyboard.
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
	bne.s	.l02b9c
	lsr.w	#5,d3
	moveq	#15,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	moveq	#31,d4
	move.w	d2,d3
.l02b7c:
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#8,d3
	lsr.w	#1,d3
	addi.w	#$50,d3                         ; years since 1980 -> two digits
	moveq	#100,d4
	cmp.w	d4,d3
	bcs.s	.l02b92
	sub.w	d4,d3
.l02b92:
	moveq	#127,d4
	bsr.s	two_digits
	movem.l	(sp)+,d2-d5/a0-a2
	rts
.l02b9c:
	subq.w	#2,d4
	bne.s	.l02ba2
	moveq	#46,d5
.l02ba2:
	moveq	#31,d4
	bsr.s	two_digits
	move.b	d5,(a0)+
	move.w	d2,d3
	lsr.w	#5,d3
	moveq	#15,d4
	bra.s	.l02b7c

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
.l02bca:
	beq.w	err_bad_file_mode
	cmpi.b	#$52,3(a3)
	beq.s	.l02bf2
	cmpi.b	#$4f,3(a3)
	beq.s	.l02bca
	bsr.w	file_read_byte
	cmpi.b	#$1a,d0
	seq	d0
.l02be8:
	ext.w	d0
	ext.l	d0
	movem.l	(sp)+,d1-d2/a0-a4
	rts
.l02bf2:
	tst.w	$e(a3)
	sne	d0
	bra.s	.l02be8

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
.l02c14:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02c14
	cmpi.b	#$4f,3(a3)
	beq.s	.l02c14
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
	bne.s	.l02c88
	move.l	d3,d1
	clr.w	d1
	swap	d1
	divu.w	$c(a3),d1
	move.w	d1,d0
	move.w	d3,d1
	swap	d0
	divu.w	$c(a3),d1
	move.w	d1,d0
.l02c88:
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
.l02ca8:
	beq.w	err_bad_file_mode
	cmpi.b	#$46,2(a3)
	beq.s	.l02ca8
	cmpi.b	#$4f,3(a3)
	beq.s	.l02ca8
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
	bcs.s	.l02d46
	bmi.s	.l02d4a
	move.l	a0,-(sp)
	movea.l	d0,a0
	move.b	(a0)+,d0
	cmpi.b	#$3a,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02d46
	subi.b	#$40,d0
	andi.w	#$1f,d0
	move.w	d0,-(sp)
	pea	input_line(a5)
	move.w	#$36,-(sp)                      ; Dfree
	bsr.w	rt_gemdos
	addq.l	#8,sp
	move.w	$74c(a5),d0
	mulu.w	$750(a5),d0
	mulu.w	chain_hdr(a5),d0
	rts
.l02d46:
	bsr.w	str_garbage_collect
.l02d4a:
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
	beq.s	.l02d7a
	movea.l	usr_address(a5),a1
	lea	prog_data(a5),a0
	jsr	(a1)
	movem.l	(sp)+,d1-d7/a0-a6
	rts
.l02d7a:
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
	bra.s	.l02da2
.l02d94:
	movem.l	d3/a3,-(sp)
	bsr.w	get_char_channel
	movem.l	(sp)+,d3/a3
	move.b	d0,(a3)+
.l02da2:
	dbra	d3,.l02d94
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
	bmi.s	.l02dc4
	bsr.w	event_check_trace
.l02dc4:
	move.w	d0,sr
	beq.s	.l02ddc
	bsr.w	get_char_channel
	move.l	d0,d2
	moveq	#4,d1
	bsr.w	str_alloc_temp
	move.l	d2,(a0)
	movem.l	(sp)+,d2/a0-a2
	rts
.l02ddc:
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
	bra.s	.l02e22
.l02e20:
	move.b	d2,(a0)+
.l02e22:
	dbra	d1,.l02e20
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
	bcs.s	.l02e7c
	sub.w	d4,d3
	bcs.s	.l02e7c
	add.w	d3,d5
	swap	d5
	subq.w	#1,d1
	bcs.s	.l02e72
	subq.w	#1,d1
	movea.l	d0,a0
	move.b	(a0)+,d4
	move.l	a0,d0
.l02e50:
	movea.l	d2,a1
.l02e52:
	cmp.b	(a1)+,d4
	dbeq	d3,.l02e52
	bne.s	.l02e7c
	move.w	d1,d5
	bmi.s	.l02e72
	move.l	a0,d0
	move.l	a1,d2
.l02e62:
	cmpm.b	(a0)+,(a1)+
	dbne	d5,.l02e62
	beq.s	.l02e72
	movea.l	d0,a0
	dbra	d3,.l02e50
	bra.s	.l02e7c
.l02e72:
	swap	d5
	sub.w	d3,d5
	moveq	#0,d0
	move.w	d5,d0
	bra.s	.l02e7e
.l02e7c:
	moveq	#0,d0
.l02e7e:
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
	bgt.s	.l02ecc
	bcs.s	.l02eea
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
	bne.s	.l02ebe
	btst	d1,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02eba
	moveq	#0,d0
	rts
.l02eba:
	moveq	#2,d0
	rts
.l02ebe:
	btst	d1,(a0)
	movea.l	(sp)+,a0
	bne.s	.l02ec8
	moveq	#1,d0
	rts
.l02ec8:
	moveq	#3,d0
	rts
.l02ecc:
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
	bne.s	.l02ee6
	moveq	#0,d0
	rts
.l02ee6:
	moveq	#1,d0
	rts
.l02eea:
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
	beq.s	.l02f0e
	addq.w	#8,d0
.l02f0e:
	btst	d1,4(a0)
	beq.s	.l02f16
	addq.w	#4,d0
.l02f16:
	btst	d1,2(a0)
	beq.s	.l02f1e
	addq.w	#2,d0
.l02f1e:
	btst	d1,(a0)
	beq.s	.l02f24
	addq.w	#1,d0
.l02f24:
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
	bne.s	.l02f3c
	move.w	output_channel(a5),d2
.l02f3c:
	bmi.s	.l02f62
	beq.s	.l02f5c
	lea	$2bf(a5),a0
	moveq	#0,d3
	move.b	0(a0,d2.w),d3
	sub.w	d3,d1
.l02f4c:
	bcc.s	.l02f56
	rts
.l02f50:
	moveq	#32,d0
	bsr.w	output_char
.l02f56:
	dbra	d1,.l02f50
	rts
.l02f5c:
	moveq	#-1,d1
	bra.w	rt_locate
.l02f62:
	sub.w	lpos(a5),d1
	bra.s	.l02f4c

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
	bne.s	.l0317c
	bclr	#$0,d3
	bne.s	next_cmp_greater
	cmp.w	d3,d1
	beq.s	.l0316c
	rts
.l0316c:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	beq.s	.l03178
	rts
.l03178:
	cmp.l	d5,d4
	rts
.l0317c:
	bclr	#$0,d3
	beq.s	next_cmp_less
	cmp.w	d1,d3
	beq.s	.l03188
	rts
.l03188:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d0,d2
	beq.s	.l03194
	rts
.l03194:
	cmp.l	d4,d5
	rts

;------------------------------------------------------------------------------
; Comparison of different signs: d0 = 1.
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
	bne.s	.l031d0
	bclr	#$0,d3
	bne.s	next_cmp_greater
	cmp.w	d3,d1
	beq.s	.l031c6
	rts
.l031c6:
	moveq	#31,d1
	bchg	d1,d0
	bchg	d1,d2
	cmp.l	d2,d0
	rts
.l031d0:
	bclr	#$0,d3
	beq.s	next_cmp_less
	cmp.w	d1,d3
	beq.s	.l031dc
	rts
.l031dc:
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
	bne.s	.l031f6
	bsr.s	deg_to_rad_double
.l031f6:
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
	bne.s	.l0320c
	bsr.s	deg_to_rad_double
.l0320c:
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
	bne.s	.l03222
	bsr.s	deg_to_rad_double
.l03222:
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
	bne.s	.l03238
	bsr.s	deg_to_rad_double
.l03238:
	bsr.w	fp_cot_double
	movem.l	(sp)+,d2-d3/d5-d7/a2-a3
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by pi/180 (degrees -> radians).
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
	bne.s	.l03260
	bsr.s	deg_to_rad_double
.l03260:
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
	bne.s	.l03276
	bsr.s	deg_to_rad_double
.l03276:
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
	bne.s	.l0328c
	bsr.s	deg_to_rad_double
.l0328c:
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
	bne.s	.l032a2
	bsr.s	deg_to_rad_single
.l032a2:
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
	bne.s	.l032b8
	bsr.s	deg_to_rad_single
.l032b8:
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
	bne.s	.l032ce
	bsr.s	deg_to_rad_single
.l032ce:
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
	bne.s	.l032e4
	bsr.s	deg_to_rad_single
.l032e4:
	bsr.w	fp_cot_single
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the single d0/d1 by pi/180.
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
	bne.s	.l03306
	bsr.s	deg_to_rad_single
.l03306:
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
	bne.s	.l0331c
	bsr.s	deg_to_rad_single
.l0331c:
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
	bne.s	.l03332
	bsr.s	deg_to_rad_single
.l03332:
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
	bne.s	.l0334c
	bsr.s	rad_to_deg_double
.l0334c:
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
	bne.s	.l03362
	bsr.s	rad_to_deg_single
.l03362:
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
	bne.s	.l03378
	bsr.s	rad_to_deg_double
.l03378:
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
	bne.s	.l0338e
	bsr.s	rad_to_deg_single
.l0338e:
	movem.l	(sp)+,d2-d7/a2
	rts

;------------------------------------------------------------------------------
; Multiplies the double d0/d1/d4 by 180/pi (radians -> degrees).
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
; ATN of a double (mod_1ae), result in degrees unless RAD.
; jsr $1610(a5): ATN of a double (result in degrees unless RAD)
;------------------------------------------------------------------------------
rt_atn_double:
	movem.l	d2-d3/d5-d7/a2-a3,-(sp)
	bsr.w	fp_atn_double
	tst.b	rad_mode(a5)
	bne.s	.l033c2
	bsr.s	rad_to_deg_double
.l033c2:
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
	bne.s	.l033d8
	bsr.s	rad_to_deg_single
.l033d8:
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
	bne.s	.l033ee
	bsr.s	rad_to_deg_double
.l033ee:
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
	bne.s	.l03404
	bsr.s	rad_to_deg_single
.l03404:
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
	bmi.s	.l03500
	move.l	d0,mem_reserve(a5)
.l03500:
	tst.l	d1
	bmi.s	.l03516
	movea.w	#$200,a0
	cmp.l	a0,d1
	bcc.s	.l0350e
	move.l	a0,d1
.l0350e:
	add.l	a0,d1
	add.l	a0,d1
	move.l	d1,stack_size(a5)
.l03516:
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
	beq.s	.l03540
	subq.w	#1,d0
	beq.s	.l03542
	move.w	d0,(a0)
.l03540:
	rts
.l03542:
	move.w	sr,d3
	move.w	#$2700,sr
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
	beq.s	.l0355c
	addq.w	#1,(a0)
	rts
.l0355c:
	move.w	sr,d3
	move.w	#$2700,sr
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
;------------------------------------------------------------------------------
trap_return:
	move.l	(a5)+,-(sp)
	movem.l	8(a5),d1-d2/a0-a2
	addq.b	#1,events_disabled(a5)
	bne.s	.l03588
	bsr.w	event_check_trace
.l03588:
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
.l035b6:
	move.b	(a2)+,(a3)+
	dbra	d1,.l035b6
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
	move.l	a4,$778(a5)
	moveq	#2,d0
	move.l	d0,aes_control_counts(a5)
	swap	d0
	move.l	d0,$730(a5)
	moveq	#90,d0                          ; fsel_input
	bsr.s	aes_call
	movem.l	(sp)+,a0/a2
	lea	fsel_name(a5),a3
	bsr.s	cstring_to_var
	movea.l	a0,a2
	lea	path_buffer(a5),a3
	bsr.s	cstring_to_var
	moveq	#0,d0
	subq.w	#1,aes_intout(a5)
	bne.s	.l0361a
	move.w	$780(a5),d0
.l0361a:
	movem.l	(sp)+,a3-a4
	rts

;------------------------------------------------------------------------------
; Stores the C string at a3 in the string variable a2 (rt_a_string_variable).
;------------------------------------------------------------------------------
cstring_to_var:
	move.l	a3,d0
.l03622:
	tst.b	(a3)+
	bne.s	.l03622
	move.l	a3,d1
	subq.w	#1,d1
	sub.w	d0,d1
	bra.w	rt_string_assign

;------------------------------------------------------------------------------
; AES call d0 (opcode): builds the parameter block at $4a6(a5) (control $4be, global $4de, intin $4fc,
; intout $51a, addrin $510, addrout $52e) and calls trap #2 with d0 = 200, events disabled.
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
	lea	$792(a5),a0
	move.l	a0,(a1)+
	move.w	#$c8,d0                         ; AES magic $c8

;------------------------------------------------------------------------------
; Disables events before the trap #2.
;------------------------------------------------------------------------------
gem_trap_disable_events:
	subq.b	#1,events_disabled(a5)

;------------------------------------------------------------------------------
; trap #2 (AES/VDI) with usp set to the area below $10e8(a5).
;------------------------------------------------------------------------------
gem_trap:
	lea	$134c(a5),a0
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
;------------------------------------------------------------------------------
make_prg_name:
	move.l	a1,-(sp)
	movea.l	d0,a0
	cmpi.w	#$78,d1
	bcc.w	err_string_too_long
	sf	d2
	moveq	#46,d3
	bra.s	.l036a2
.l03690:
	move.b	(a0)+,d0
	move.b	d0,(a1)+
	cmpi.b	#$5c,d0
	bne.s	.l0369c
	sf	d2
.l0369c:
	cmp.b	d3,d0
	bne.s	.l036a2
	st	d2
.l036a2:
	dbra	d1,.l03690
	tst.b	d2
	bne.s	.l036b8
	move.b	d3,(a1)+
	move.b	#$50,(a1)+
	move.b	#$52,(a1)+
	move.b	#$47,(a1)+
.l036b8:
	clr.b	(a1)
	movea.l	(sp)+,a1
	rts

;------------------------------------------------------------------------------
; Copies the file name d0/d1 to $4de(a5) as a C string (sub_03574).
;------------------------------------------------------------------------------
name_to_buffer:
	lea	input_line(a5),a1
	movea.l	d0,a0
	cmpi.w	#$7c,d1
	bcc.w	err_string_too_long
.l036cc:
	move.b	(a0)+,(a1)+
	dbra	d1,.l036cc
	clr.b	-(a1)
	lea	input_line(a5),a1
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
	bra.s	.l0370c
.l0370a:
	move.b	(a0)+,(a1)+
.l0370c:
	dbra	d3,.l0370a
	clr.b	(a1)
	lea	input_line(a5),a1
	cmpi.w	#$49,d1                         ; 'I'
	beq.s	open_input
	cmpi.w	#$4f,d1
	beq.w	open_output

;------------------------------------------------------------------------------
; OPEN modes 'A' (append) and 'R' (random); other modes fall through to the device modes.
;------------------------------------------------------------------------------
open_mode_a_r:
	cmpi.w	#$41,d1
	beq.w	open_append
	cmpi.w	#$52,d1
	beq.w	open_random

;------------------------------------------------------------------------------
; OPEN: modes 'P', 'V', 'C', 'M' (devices), 'K' (keyboard), 'F'; other -> ERROR 54 (Bad file mode).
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
	beq.s	.l03792
	rts
.l03792:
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
	bpl.s	.l03854
	moveq	#-33,d2                         ; file not found: create it
	cmp.l	d2,d0
	bne.w	err_tos
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
.l03854:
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
	bpl.s	.l038b8
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
	not.w	$e(a3)
	moveq	#0,d0
.l038b8:
	addq.l	#8,sp

;------------------------------------------------------------------------------
; Copies the 44-byte DTA at $374(a5) into the channel buffer.
;------------------------------------------------------------------------------
copy_dta_to_buffer:
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l038c4:
	move.l	(a1)+,(a0)+
	dbra	d0,.l038c4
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
	beq.s	.l03968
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
.l03968:
	tst.w	$e(a3)
	bne.s	.l039a0
	tst.w	4(a3)
	bne.s	.l039a0
	lea	dta(a5),a1
	movea.l	8(a3),a0
	moveq	#10,d0
.l0397e:
	move.l	(a0)+,(a1)+
	dbra	d0,.l0397e
	move.w	#$4f,-(sp)                      ; Fsnext
	bsr.w	rt_gemdos
	bpl.s	.l0399a
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	not.w	$e(a3)
.l0399a:
	addq.l	#2,sp
	bra.w	copy_dta_to_buffer
.l039a0:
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
	bpl.s	.l039fe
	moveq	#-64,d1
	cmp.l	d1,d0
	bne.w	err_tos
	addq.l	#8,sp
	move.w	#$2,(sp)
	move.w	(a3),-(sp)
	clr.l	-(sp)
	move.w	#$42,-(sp)
	bsr.w	rt_gemdos
.l039fe:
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
.l03a24:
	tst.l	d3
	beq.s	.l03a50
	pea	$1000.w                         ; fill from address $1000 (any data)
	move.l	d3,d0
	cmpi.l	#$70000,d0
	bcs.s	.l03a3c
	move.l	#$70000,d0
.l03a3c:
	move.l	d0,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	sub.l	d0,d3
	bra.s	.l03a24
.l03a50:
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
;------------------------------------------------------------------------------
create_file:
	move.l	a1,-(sp)
	move.w	#$41,-(sp)
	bsr.w	rt_gemdos
	addq.l	#6,sp
	bpl.s	.l03a84
	cmpi.w	#$ffdf,d0
	bne.w	err_tos
.l03a84:
	clr.w	-(sp)
	move.l	a1,-(sp)
	move.w	#$3c,-(sp)
	bsr.w	rt_gemdos
	bmi.w	err_tos
	addq.l	#8,sp
	rts

;------------------------------------------------------------------------------
; Fopen(a1, 0) (read). Out: d0 = handle. Error -> mod_182.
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
	beq.s	.l03b32
	addi.l	#$ff,d0
	andi.l	#$ffff00,d0
	tst.w	d1
	beq.s	.l03b32
	move.l	d0,(a0)
.l03b32:
	move.l	(a0),d0
	move.l	d0,$44e.w                       ; _v_bas_ad
	moveq	#1,d1
	cmp.w	-(a0),d1
	bcs.s	.l03b48
	tst.w	d2
	beq.s	.l03b48
	lsr.w	#2,d2
	and.w	d1,d2
	move.w	d2,(a0)
.l03b48:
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
	bcc.s	.l03b96
	move.l	d3,d1
.l03b96:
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
.l03bb8:
	move.l	d0,d2
.l03bba:
	move.l	d2,d4
	addq.l	#1,d2
	move.l	d2,d5
	jsr	(a1)
	bcc.s	.l03bc6
	jsr	(a0)
.l03bc6:
	cmp.l	d1,d2
	bcs.s	.l03bba
	subq.l	#1,d1
	cmp.l	d1,d0
	bcs.s	.l03bb8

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
	bcc.s	.l03bea
	jsr	(a0)
.l03bea:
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
	bcc.s	.l03c06
	jsr	(a0)
	bra.s	.l03c1e
.l03c06:
	move.l	d4,d5
	move.l	d0,d4
	jsr	(a1)
	bcc.s	.l03c10
	jsr	(a0)
.l03c10:
	move.l	d5,d4
	bra.s	.l03c1e
.l03c14:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
	move.l	d5,d4
.l03c1e:
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03c76
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03c14
	cmp.l	d3,d4
	beq.s	.l03c14
	move.l	d4,d5
	move.l	d2,d4
	addq.l	#1,d2
	jsr	(a1)
	bcc.s	.l03c4e
	move.l	d4,d2
	move.l	d5,-(sp)
	move.l	d3,d5
	jsr	(a0)
	move.l	(sp)+,d5
	subq.l	#1,d3
	bra.s	.l03c4e
.l03c46:
	move.l	d2,d5
	add.l	d3,d5
	lsr.l	#1,d5
	jsr	(a0)
.l03c4e:
	move.l	d5,d4
	addq.l	#1,d2
	cmp.l	d2,d3
	beq.s	.l03c76
	subq.l	#1,d2
	cmp.l	d2,d4
	beq.s	.l03c46
	cmp.l	d3,d4
	beq.s	.l03c46
	move.l	d3,d5
	subq.l	#1,d3
	jsr	(a1)
	bcc.s	.l03c1e
	move.l	d5,d3
	move.l	d4,-(sp)
	move.l	d2,d4
	jsr	(a0)
	move.l	(sp)+,d4
	addq.l	#1,d2
	bra.s	.l03c1e
.l03c76:
	subq.l	#1,d2
	exg	d2,d4
	move.l	d3,d5
	jsr	(a1)
	bcc.s	.l03c88
	jsr	(a0)
	add.l	d4,d5
	sub.l	d2,d5
	move.l	d5,d2
.l03c88:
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
	dc.w	$0646,$8000,$0647,$8000,$0806,$0000,$6610,$0807
	dc.w	$0000,$661e,$be46,$6614,$2e19,$be98,$600e,$0807
	dc.w	$0000,$6718,$bc47,$6604,$2e18,$be99,$4cdf,$0300
	dc.w	$4e75,$44fc,$00ff,$4cdf,$0300,$4e75,$44fc,$0000
	dc.w	$4cdf,$0300,$4e75,$48e7,$00c0,$2c04,$2e05,$e586
	dc.w	$e587,$dc84,$de85,$dc86,$de87,$41f3,$6800,$43f3
	dc.w	$7800,$3c18,$3e19,$0646,$8000,$0647,$8000,$0806
	dc.w	$0000,$6618,$0807,$0000,$662e,$be46,$6624,$2e19
	dc.w	$be98,$661e,$2e19,$2c18,$be86,$6016,$0807,$0000
	dc.w	$6720,$bc47,$660c,$2e18,$be99,$6606,$2e18,$2c19
	dc.w	$be86,$4cdf,$0300,$4e75,$44fc,$00ff,$4cdf,$0300
	dc.w	$4e75,$44fc,$0000,$4cdf,$0300,$4e75,$48e7,$00c0
	dc.w	$2c04,$2e05,$dc86,$de87,$dc84,$de85,$dc86,$de87
	dc.w	$2073,$6800,$3c33,$6804,$2273,$7800,$3f33,$7804
	dc.w	$3e06,$4847,$3e1f,$be46,$6402,$3c07,$bc46,$6002
	dc.w	$b308,$56ce,$fffc,$6606,$3c07,$4847,$bc47,$4cdf
	dc.w	$0300,$4e75,$48e7,$c0e0,$2c04,$2e05,$dc86,$de87
	dc.w	$dc84,$de85,$dc86,$de87,$2073,$6800,$3c33,$6804
	dc.w	$2273,$7800,$3e33,$7804,$7000,$7200

; Alphabetical string compare (SORT of strings): next character of the first string, skipping the
; ignored ones.
strcmp_alpha_loop:
	dc.w	$51ce,$0008

; First string ended: result 'less or equal' (ccr = 0).
strcmp_alpha_first_ended:
	dc.w	$44fc,$0000,$600e

; Gets the sort key of the next character of the first string.
strcmp_alpha_get_a:
	dc.w	$1018,$613a,$67f0

; Gets the sort key of the next character of the second string; the second string ended: ccr = $ff.
strcmp_alpha_get_b:
	dc.w	$51cf,$000c,$44fc,$00ff

; Alphabetical compare exit (restores d0-d1/a0-a2).
strcmp_alpha_done:
	dc.w	$4cdf,$0703,$4e75

; Compares the sort keys of the two characters (two-letter keys for umlauts/sharp s).
strcmp_alpha_compare:
	dc.w	$c141,$1019,$6124,$c141,$67e8,$b200,$66ec,$e049
	dc.w	$6606,$e048,$67cc,$60da,$e048,$66ee,$51ce,$0004
	dc.w	$60c4,$1018,$6104,$67f4,$60e0

; Sort key of the character d0 for alphabetical SORT: letters case-insensitive (1-26), digits as
; themselves, accented letters via the table after it (umlauts as two letters, sharp s as 'SS'),
; space and others 0 (ignored).
char_sort_key:
	dc.w	$0c00,$0020,$6740,$0c00,$0030,$6542,$0c00,$003a
	dc.w	$653a,$0c00,$0041,$6536,$0c00,$005b,$6528,$0c00
	dc.w	$0061,$652a,$0c00,$007b,$651c,$0c00,$0039,$681e
	dc.w	$103b,$00a0,$6aca,$0640,$0541,$0c00,$0014,$6604
	dc.w	$303c,$2020,$4e75,$0240,$001f
	dc.b	'R@Nup',0
	dc.w	$4e75,$43d5,$4541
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
;------------------------------------------------------------------------------
copy_path_find_name:
	move.b	(a0)+,d2
	move.b	d2,(a1)+
	cmpi.b	#$3a,d2
	beq.s	.l04036
	cmpi.b	#$5c,d2
	bne.s	.l0403a
.l04036:
	movea.l	a1,a2
	sf	d4
.l0403a:
	cmpi.b	#$3f,d2
	bne.s	.l04042
	st	d4
.l04042:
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
;------------------------------------------------------------------------------
copy_build_names:
	movem.l	a3-a4,-(sp)
	move.l	(a1)+,d7
	tst.b	d5
	beq.s	.l0408c
	bpl.s	.l04068
.l0405e:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	move.b	d0,(a4)+
	bne.s	.l0405e
	bra.s	.l04090
.l04068:
	move.b	(a1)+,d0
	move.b	d0,(a3)+
	cmpi.b	#$2e,d0
	beq.s	.l0407a
	move.b	d0,(a4)+
	bne.s	.l04068
	subq.l	#1,a0
	subq.l	#1,a4
.l0407a:
	move.b	#$2e,(a4)+                      ; no extension: '.BAK'
	move.b	#$42,(a4)+
	move.b	#$41,(a4)+
	move.b	#$4b,(a4)+
	clr.b	(a4)+
.l0408c:
	move.b	(a1)+,(a3)+
	bne.s	.l0408c
.l04090:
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
.l040f0:
	bsr.w	rt_gemdos
	bmi.s	.l0410e
	moveq	#8,d0
	lea	dta_size(a5),a0
	cmp.l	a2,d3
	bcs.w	err_out_of_memory
.l04102:
	move.w	(a0)+,(a2)+
	dbra	d0,.l04102
	move.w	#$4f,(sp)                       ; Fsnext
	bra.s	.l040f0
.l0410e:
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
	bne.s	.l04128
	movem.l	(sp)+,d6-d7/a3-a4
	rts
.l04128:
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
	bcs.s	.l04184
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
	beq.s	.l041a4
	bra.s	.l04128
.l04184:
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
.l041a4:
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
	bcs.s	.l0420c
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
	beq.s	.l04228
	bra.s	copy_write_files
.l0420c:
	move.l	d6,-(sp)
	add.l	d0,d6
	move.l	d0,-(sp)
	add.l	d0,d2
	move.w	load_handle(a5),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	lea	$c(sp),sp
	bsr.w	close_load_file
.l04228:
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
	bpl.s	.l04244
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l04244:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l0424c
	move.w	d2,d1
.l0424c:
	sub.w	d1,d2
	bra.s	.l04252
.l04250:
	move.b	(a1)+,(a0)+
.l04252:
	dbra	d1,.l04250
	moveq	#32,d0
	bra.s	.l0425c
.l0425a:
	move.b	d0,(a0)+
.l0425c:
	dbra	d2,.l0425a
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
	bpl.s	.l0427a
	move.w	(a0)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a1
	movea.l	(a0)+,a0
	adda.l	0(a1,d3.w),a0
.l0427a:
	movea.l	d0,a1
	cmp.w	d1,d2
	bcc.s	.l04282
	move.w	d2,d1
.l04282:
	sub.w	d1,d2
	moveq	#32,d0
	bra.s	.l0428a
.l04288:
	move.b	d0,(a0)+
.l0428a:
	dbra	d2,.l04288
	bra.s	.l04292
.l04290:
	move.b	(a1)+,(a0)+
.l04292:
	dbra	d1,.l04290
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
	bmi.s	.l0432c
	move.w	#$280,d2
	moveq	#16,d4
	move.w	#$190,d3
	moveq	#16,d5
	moveq	#80,d6
	moveq	#1,d7
	cmpi.w	#$5,(a0)
	bcc.s	.l042ec
	move.w	#$c8,d3
	moveq	#8,d5
	add.w	d6,d6
	moveq	#2,d7
	cmpi.w	#$3,(a0)
	bcc.s	.l042ec
	move.w	#$140,d2
	moveq	#8,d4
	moveq	#3,d7
.l042ec:
	btst	#$0,1(a0)
	bne.s	.l042f8
	add.w	d4,d4
	add.w	d5,d5
.l042f8:
	sub.w	d4,d2
	sub.w	d5,d3
	cmp.w	d2,d0
	bcs.s	.l04302
	move.w	d2,d0
.l04302:
	cmp.w	d3,d1
	bcs.s	.l04308
	move.w	d3,d1
.l04308:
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
.l0432c:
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
	lea	$10a(a5),a0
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
.l04368:
	movea.l	(a1),a1
	adda.l	a2,a1
	cmpa.l	a1,a0
	bcc.s	.l04368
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
	bne.s	.l04388
	lea	files_default_pattern(pc),a0
	moveq	#3,d3
.l04388:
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
.l043ac:
	bsr.w	rt_gemdos
	bpl.s	.l043bc
	cmpi.w	#$ffcf,d0
	bne.w	err_tos
	bra.s	.l04424
.l043bc:
	tst.w	cmd_channel(a5)
	bne.s	.l043c8
	moveq	#75,d0                          ; ESC K: clear to end of line
	bsr.w	print_esc_sequence
.l043c8:
	lea	files_padding(pc),a0
	moveq	#6,d1
	bsr.w	print_chars
	lea	$37e(a5),a0
	movea.l	a2,a1
.l043d8:
	move.b	(a0)+,(a1)+
	bne.s	.l043d8
	subq.l	#1,a1
	btst	#$4,$375(a5)                    ; directory: show '\*.*'
	beq.s	.l043f6
	moveq	#42,d2
	move.b	#$5c,(a1)+
	move.b	d2,(a1)+
	move.b	#$2e,(a1)+
	move.b	d2,(a1)+
	clr.b	(a1)
.l043f6:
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
	bra.s	.l043ac
.l04424:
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
	bra.s	.l044ae
.l044a0:
	move.l	d4,d0
	bsr.w	mat_elem_offset
	move.w	d2,0(a3,d3.l)
	move.l	d1,2(a3,d3.l)
.l044ae:
	dbra	d4,.l044a0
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
.l044da:
	movem.l	(sp),d0-d1/d4
	move.w	d7,-(sp)
	bsr.w	mat_row_scale
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d1
	move.w	(sp)+,d7
	cmp.w	d7,d1
	bcs.s	.l044da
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
.l0453a:
	clr.w	mat_pivot(a5)
.l0453e:
	clr.w	mat_col(a5)
	bsr.w	fp_zero_double
	movem.l	d0-d1/d4,-(sp)
.l0454a:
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
	bcs.s	.l0454a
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
	bcs.w	.l0453e
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	$96(a5),d0
	bcs.w	.l0453a
	movem.l	(sp)+,d7/a3-a4
	rts

;------------------------------------------------------------------------------
; Arms the deferred event check: copies the jump table slot $1384 over slot $1388 (between statements),
; so the next statement boundary branches 4 bytes past rt_1384 (to the hook that restores the slot and
; runs the pending events).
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
	bcs.s	.l04656
	ble.s	.l0463e
	moveq	#1,d0
	subq.b	#2,d4
	bgt.s	.l04606
	bmi.s	.l04604
	moveq	#2,d0
	bra.s	.l04606
.l04604:
	moveq	#4,d0
.l04606:
	add.l	a1,d0
	sub.l	a0,d0
	moveq	#1,d1
	and.w	d0,d1
	moveq	#0,d2
	lsr.l	#2,d0
	bcc.s	.l04616
	move.w	d2,(a0)+
.l04616:
	lsr.l	#1,d0
	bcc.s	.l0461c
	move.l	d2,(a0)+
.l0461c:
	lsr.l	#1,d0
	bcc.s	.l0462c
	bra.s	.l04628
.l04622:
	swap	d0
.l04624:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l04628:
	move.l	d2,(a0)+
	move.l	d2,(a0)+
.l0462c:
	dbra	d0,.l04624
	swap	d0
	dbra	d0,.l04622
	tst.w	d1
	beq.s	.l0463c
	move.b	d2,(a0)+
.l0463c:
	rts
.l0463e:
	beq.s	.l04644
	move.l	a5,d1
	bra.s	.l0464a
.l04644:
	move.l	#$80000000,d1
.l0464a:
	clr.w	d2
.l0464c:
	move.l	d1,(a0)+
	move.w	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l0464c
	rts
.l04656:
	move.w	#$8000,d1
	moveq	#0,d2
.l0465c:
	move.w	d1,(a0)+
	move.l	d2,(a0)+
	move.l	d2,(a0)+
	cmpa.l	a0,a1
	bcc.s	.l0465c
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
	bmi.s	.l046d0
	movea.l	d2,a0
	jmp	(a0)
.l046d0:
	addq.w	#1,d2
	beq.s	.l046da
	movea.l	d1,a0
	jmp	-$4(a0)
.l046da:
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
;------------------------------------------------------------------------------
mode_country:
	bsr.w	rt_upper
	movea.l	d0,a0
	moveq	#0,d0
	bra.s	.l046fe
.l046fa:
	asl.l	#8,d0
	move.b	(a0)+,d0
.l046fe:
	dbra	d1,.l046fa
	lea	country_codes(pc),a0
	moveq	#4,d1
.l04708:
	cmp.l	(a0)+,d0
	dbeq	d1,.l04708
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
;------------------------------------------------------------------------------
vdi_set_attribute:
	move.w	d1,vdi_control(a5)
	clr.w	$736(a5)
	move.w	#$1,$73a(a5)
	move.w	d0,vdi_intin(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; LOCATE row,column: moves the text cursor of the current window (relative to the origin $324/$326(a5)),
; keeping it inside the window; with bit 15 of the arguments set, stores the new origin instead.
; jsr $1730(a5): LOCATE row d0, column d1: positions the text cursor (ESC Y)
;------------------------------------------------------------------------------
rt_locate:
	move.l	d0,d2
	or.l	d1,d2
	bmi.s	.l04758
	add.w	d2,d2
	bcc.s	.l04758
	bmi.w	err_illegal_function_call_2
	move.b	d0,$2f9(a5)
	move.b	d1,$2fb(a5)
	rts
.l04758:
	sub.w	$2f8(a5),d0
	sub.w	$2fa(a5),d1
	exg	d0,d1
	movea.l	cur_window(a5),a2
	move.w	$1c(a2),d2
	cmp.w	d0,d2
	bcs.s	.l04786
	move.w	d0,d2
	moveq	#0,d0
	bsr.w	print_esc_sequence
	sub.w	2(a2),d2
	add.w	d2,2(a2)
	muls.w	#$50,d2
	add.l	d2,cursor_ptr(a5)
.l04786:
	move.w	$18(a2),d2
	cmp.w	d1,d2
	bcs.s	.l0479e
	moveq	#0,d0
	bsr.w	print_esc_sequence
	sub.w	(a2),d1
	add.w	d1,(a2)
	ext.l	d1
	add.l	d1,cursor_ptr(a5)
.l0479e:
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
	move.l	0(a6,d3.w),(a1)+
	move.l	0(a6,d4.w),(a1)+
	move.l	0(a6,d5.w),(a1)+
	swap	d2
	swap	d3
	swap	d4
	swap	d5
	move.w	d0,(a2)+
	move.w	d3,(a2)+
	move.w	d5,(a2)+
	move.w	d2,(a2)+
	move.w	d4,(a2)+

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
;------------------------------------------------------------------------------
parse_time_field:
	moveq	#0,d1
	moveq	#0,d2
	moveq	#32,d3
	moveq	#48,d4
	moveq	#10,d5
	bsr.s	parse_digit_accum
	beq.s	.l04864
	cmp.b	(a1),d5
	beq.s	.l0486e
.l04864:
	bsr.s	parse_digit_accum
	move.b	(a1),d2
	sub.b	d4,d2
	cmp.b	d5,d2
	bcs.s	.l04870
.l0486e:
	addq.l	#1,a1
.l04870:
	rts

;------------------------------------------------------------------------------
; Next character at a1: space -> Z set; digit -> d1 = d1*10 + digit; anything else ends the field
; (drops the caller's return address and returns to its caller).
;------------------------------------------------------------------------------
parse_digit_accum:
	move.b	(a1)+,d2
	cmp.b	d3,d2
	beq.s	.l04886
	sub.b	d4,d2
	bcs.s	.l04888
	cmp.b	d5,d2
	bcc.s	.l04888
	mulu.w	d5,d1
	add.w	d2,d1
	tst.w	d5
.l04886:
	rts
.l04888:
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
	bne.s	.l048a4
	asl.w	#5,d0
	bra.s	.l048a6
.l048a4:
	asl.w	#5,d1
.l048a6:
	or.w	d1,d0
	bsr.s	parse_time_field
	subi.w	#$50,d1                         ; two-digit year: -80, +100 below 80
	bcc.s	.l048b4
	addi.w	#$64,d1
.l048b4:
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
	bpl.s	.l048e0
	move.w	(a0)+,d4
	asl.w	#4,d4
	lea	channel_buffers(a5),a2
	movea.l	(a0)+,a0
	adda.l	0(a2,d4.w),a0
.l048e0:
	subq.w	#1,d2
	sub.w	d2,d0
	bcs.s	.l048fc
	adda.w	d2,a0
	cmp.w	d0,d3
	bcc.s	.l048ee
	move.w	d3,d0
.l048ee:
	cmp.w	d0,d1
	bcc.s	.l048f4
	move.w	d1,d0
.l048f4:
	bra.s	.l048f8
.l048f6:
	move.b	(a1)+,(a0)+
.l048f8:
	dbra	d0,.l048f6
.l048fc:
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
;------------------------------------------------------------------------------
vdi_pline_2points:
	move.l	#$60002,vdi_control(a5)                ; VDI v_pline (6), 2 points
	clr.w	$73a(a5)
	bra.w	vdi_call_ptsin_a2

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
	beq.s	.l04958
	bgt.s	.l04956
	subq.w	#2,d3
.l04956:
	addq.w	#1,d3
.l04958:
	move.w	d3,(a0)+
	move.l	#$60005,vdi_control(a5)                ; v_pline, 5 points
	clr.w	$73a(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PBOX x1,y1,x2,y2 (d2-d5): VDI v_bar (GDP 1).
; jsr $1758(a5): PBOX x1,y1,x2,y2 (d2-d5): filled rectangle (v_bar)
;------------------------------------------------------------------------------
rt_pbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)                ; GDP (11), sub-opcode in $4d2(a5)
	clr.w	$73a(a5)
	move.w	#$1,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; RBOX x1,y1,x2,y2 (d2-d5): VDI v_rbox (GDP 8).
; jsr $175c(a5): RBOX x1,y1,x2,y2 (d2-d5): rounded rectangle (v_rbox)
;------------------------------------------------------------------------------
rt_rbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	clr.w	$73a(a5)
	move.w	#$8,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PRBOX x1,y1,x2,y2 (d2-d5): VDI v_rfbox (GDP 9).
; jsr $1760(a5): PRBOX x1,y1,x2,y2 (d2-d5): filled rounded rectangle (v_rfbox)
;------------------------------------------------------------------------------
rt_prbox:
	movem.w	d2-d5,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	clr.w	$73a(a5)
	move.w	#$9,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; CLIP x,y,w,h (d2-d5): turns clipping on (d0 = 1) and falls into clip_set_common.
; jsr $1764(a5): CLIP x,y,w,h (d2-d5): sets the clipping rectangle (vs_clip on) and remembers it
;------------------------------------------------------------------------------
rt_clip_set:
	moveq	#1,d0

;------------------------------------------------------------------------------
; CLIP: d0 = on/off flag (to intin $97c(a5)), d2-d5 = rectangle (to ptsin $742(a5)); vs_clip (VDI 129)
; through vdi_call_ptsin_a2.
;------------------------------------------------------------------------------
clip_set_common:
	move.w	d0,vdi_intin(a5)
	movem.w	d2-d5,input_line(a5)
	move.l	#$810002,vdi_control(a5)               ; vs_clip (129)
	move.w	#$1,$73a(a5)
	bra.w	vdi_call_ptsin_a2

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
	move.w	d3,$74e(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0004,vdi_control(a5)                ; GDP (11) with 4 points
	moveq	#2,d0
	move.w	d0,$73a(a5)
	move.w	d0,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PCIRCLE x,y,r: d1/d2 = centre, d3 = radius; VDI v_circle (GDP 4).
; jsr $1770(a5): PCIRCLE x d1, y d2, r d3: filled circle (v_circle)
;------------------------------------------------------------------------------
rt_pcircle:
	move.w	d3,$74a(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0003,vdi_control(a5)
	clr.w	$73a(a5)
	move.w	#$4,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PCIRCLE x,y,r,start,end: VDI v_pieslice (GDP 3).
; jsr $1774(a5): PCIRCLE x,y,r,start,end: pie slice (v_pieslice)
;------------------------------------------------------------------------------
rt_pcircle_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d3,$74e(a5)
	movem.w	d1-d2,input_line(a5)
	move.l	#$b0004,vdi_control(a5)
	move.w	#$2,$73a(a5)
	move.w	#$3,$73e(a5)
	bra.w	vdi_call_ptsin_a2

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
	move.w	#$2,$73a(a5)
	move.w	#$6,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry: VDI v_ellipse (GDP 5).
; jsr $1780(a5): PELLIPSE x,y,rx,ry: filled ellipse (v_ellipse)
;------------------------------------------------------------------------------
rt_pellipse:
	move.l	#$e10,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	move.w	#$0,$73a(a5)
	move.w	#$5,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; PELLIPSE x,y,rx,ry,start,end: VDI v_ellpie (GDP 7).
; jsr $1784(a5): PELLIPSE x,y,rx,ry,start,end: elliptical pie (v_ellpie)
;------------------------------------------------------------------------------
rt_pellipse_pie:
	movem.w	d4-d5,vdi_intin(a5)
	move.w	d0,d4
	movem.w	d1-d4,input_line(a5)
	move.l	#$b0002,vdi_control(a5)
	move.w	#$2,$73a(a5)
	move.w	#$7,$73e(a5)
	bra.w	vdi_call_ptsin_a2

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
	clr.w	$73a(a5)
	bra.w	vdi_call_ptsin_a2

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
	move.w	#$a,$73e(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; Copies the string d0 (length d1) to a0 as one word per character and sets contrl[3] ($4ce(a5)) = d1.
; Error 15 when longer than 256.
;------------------------------------------------------------------------------
text_to_intin:
	move.w	d1,$73a(a5)
	cmpi.w	#$101,d1
	bcc.w	err_string_too_long
	movea.l	d0,a1
	clr.w	d0
	bra.s	.l04b26
.l04b22:
	move.b	(a1)+,d0
	move.w	d0,(a0)+
.l04b26:
	dbra	d1,.l04b22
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
	addq.w	#2,$73a(a5)
	move.w	#$a,$73e(a5)
	bra.w	vdi_call_ptsin_a2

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
	move.w	#$1,$73a(a5)
	move.w	d1,vdi_intin(a5)
	move.l	d0,-(sp)
	bsr.w	vdi_call_ptsin_a2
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
	move.w	#$1,$73a(a5)
	bra.w	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; Frees a MALLOC block: d0 = its address. Unlinks it from the block list at $354(a5) and calls GEMDOS Mfree.
; jsr $17a8(a5): FRE(address d0) as a statement: unlinks a MEMORY block from the block list and Mfrees it
;------------------------------------------------------------------------------
rt_fre_block:
	subq.l	#4,d0
	lea	malloc_chain(a5),a0
	bra.s	.l04ba0
.l04b9a:
	cmp.l	d1,d0
	beq.s	.l04ba6
	movea.l	d1,a0
.l04ba0:
	move.l	(a0),d1
	bne.s	.l04b9a
	bra.s	.l04baa
.l04ba6:
	movea.l	d1,a1
	move.l	(a1),(a0)
.l04baa:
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
	bne.s	.l04bde
	move.l	a2,-(sp)
	move.w	d2,-(sp)
	addq.l	#6,common_list_size(a5)
	subq.l	#6,stack_top4(a5)
	move.l	a0,-(sp)
	movea.l	heap_top(a5),a0
	move.l	strtemp_size(a5),d0
	beq.s	.l04c12
	suba.l	d0,a0
	cmpa.l	strtemp_base(a5),a0
.l04bde:
	bne.w	err_illegal_function_call_2
	move.l	a0,d1
	move.l	(a0)+,d0
	sub.l	d1,d0
	add.l	d0,strtemp_base(a5)
	sub.l	d0,strtemp_size(a5)
	subq.b	#1,d2
	beq.s	.l04c0a
	bcs.s	.l04c08
	bpl.s	.l04c00
	move.w	(a0)+,d1
	move.l	a0,d0
	bra.w	rt_string_assign
.l04c00:
	subq.b	#2,d2
	bcs.s	.l04c0c
	beq.s	.l04c0e
	bra.s	.l04c10
.l04c08:
	move.l	(a0)+,(a2)+
.l04c0a:
	move.w	(a0)+,(a2)+
.l04c0c:
	move.w	(a0)+,(a2)+
.l04c0e:
	move.b	(a0)+,(a2)+
.l04c10:
	move.b	(a0)+,(a2)+
.l04c12:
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
	bne.s	.l04cb4
	subi.w	#$ff41,d0                       ; drive letter -> drive number
	cmpi.w	#$10,d0
	bcc.s	.l04cb4
	move.w	d0,-(sp)
	move.w	#$e,-(sp)                       ; GEMDOS Dsetdrv
	bsr.w	rt_gemdos
	addq.l	#4,sp
.l04cb4:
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
	bra.s	.l04d3c
.l04d30:
	moveq	#79,d4
.l04d32:
	move.b	(a3)+,d0
	bsr.w	output_char
	dbra	d4,.l04d32
.l04d3c:
	bsr.w	print_newline
	dbra	d3,.l04d30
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
.l04d60:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	beq.s	.l04d60
.l04d76:
	movep.w	1(a0),d2
	move.w	d2,d0
	swap	d0
	move.w	d2,d0
	asl.l	#8,d0
	add.l	d1,d0
	movep.l	3(a0),d2
	cmp.l	d0,d2
	bne.s	.l04d76
	move.w	sr,d0
	andi.w	#$f00,d0
	cmpi.w	#$400,d0
	bcs.s	.l04da0
	move.w	sr,-(sp)
	movea.l	$70.w,a0                        ; VBL vector
	jmp	(a0)
.l04da0:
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
	bra.s	.l04dc6
.l04dbe:
	move.l	d0,-(sp)
	bsr.w	rt_between_statements
	move.l	(sp)+,d0
.l04dc6:
	cmp.l	$4ba.w,d0                       ; _hz_200
	bgt.s	.l04dbe
	rts

;------------------------------------------------------------------------------
; TUNE channel,period: d1 = channel (1-3), d0 = tone period; writes the PSG period registers and
; enables (d0 <> 0) or disables the channel's tone in the mixer (falls into mod_1d3).
; jsr $17e0(a5): TUNE channel d1, period d0: PSG tone period and mixer (0 = off)
;------------------------------------------------------------------------------
rt_tune:
	subq.w	#1,d1
	move.w	sr,-(sp)
	subq.w	#1,d0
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
;------------------------------------------------------------------------------
psg_mixer_tone:
	move.b	#$7,(a0)                        ; PSG mixer register
	move.b	(a0),d0
	tst.w	d2
	bne.s	.l04e00
	bset	d3,d0
	bra.s	.l04e02
.l04e00:
	bclr	d3,d0
.l04e02:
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
	subq.w	#1,d0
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
	subq.w	#1,d0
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
	subq.w	#1,d0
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
	beq.s	.l04ec2
	move.l	a3,-(sp)
	move.w	d3,-(sp)
	move.w	(a1)+,d3
	asl.w	#4,d3
	lea	channel_buffers(a5),a3
	movea.l	(a1),a1
	adda.l	0(a3,d3.w),a1
	move.w	(sp)+,d3
	movea.l	(sp)+,a3
.l04ec2:
	tst.w	d0
	beq.s	.l04ec8
	subq.w	#1,d0
.l04ec8:
	adda.w	d0,a1
	sub.w	(a2),d0
	bcc.s	mid_str_empty_result
	neg.w	d0
	cmp.w	d1,d0
	bcc.s	.l04ed6
	move.w	d0,d1
.l04ed6:
	bsr.w	str_alloc_temp
	move.w	d1,-(sp)
	bra.s	.l04ee0
.l04ede:
	move.b	(a1)+,(a0)+
.l04ee0:
	dbra	d1,.l04ede
	move.w	(sp)+,d1
	movea.l	(sp)+,a1
	movea.l	(sp)+,a0
	rts

;------------------------------------------------------------------------------
; jsr $17f4(a5): TEXT ROTATION = d0 (vst_rotation, VDI 13)
;------------------------------------------------------------------------------
rt_text_rotation:
	illegal

;------------------------------------------------------------------------------
; jsr $17f8(a5): FILL PATTERN = a%(0): d1 = address of the pattern words, d0 = planes; vsf_udpat (VDI 112)
;------------------------------------------------------------------------------
rt_fill_pattern:
	illegal

;------------------------------------------------------------------------------
; jsr $17fc(a5): LINE PATTERN = d0 (vsl_udsty, VDI 113)
;------------------------------------------------------------------------------
rt_line_pattern:
	illegal

;------------------------------------------------------------------------------
; jsr $1800(a5): LINE WIDTH = d0 (vsl_width, VDI 16); scaled when NDC is on
;------------------------------------------------------------------------------
rt_line_width:
	illegal

;------------------------------------------------------------------------------
; jsr $1804(a5): NDC x1,y1,x2,y2 (d2-d5): sets the normalised-coordinate window and switches NDC mode on
;------------------------------------------------------------------------------
rt_ndc_window:
	illegal

;------------------------------------------------------------------------------
; jsr $1808(a5): EXEC program, command line: shuts the runtime down, Pexec(0) of the program, then reinitialises and
; returns
;------------------------------------------------------------------------------
rt_exec:
	illegal

;------------------------------------------------------------------------------
; jsr $180c(a5): SEEK channel d0, position d1, mode d2 (0 when left out): Fseek; not open -> ERROR 56, not random ->
; ERROR 54
;------------------------------------------------------------------------------
rt_seek:
	illegal

;------------------------------------------------------------------------------
; jsr $1810(a5): GET channel d0, address, count (d1/d2): Fread into memory; short read -> ERROR 62
;------------------------------------------------------------------------------
rt_get_block:
	illegal

;------------------------------------------------------------------------------
; jsr $1814(a5): PUT channel d0, address/string d2, length d1: Fwrite from memory; fewer bytes written -> ERROR 61 (disk
; full)
;------------------------------------------------------------------------------
rt_put_block:
	illegal

;------------------------------------------------------------------------------
; jsr $1818(a5): POLYGON: d0 points of the coordinate array whose address is at (a0); v_pline (NDC-transformed when on)
;------------------------------------------------------------------------------
rt_polygon:
	illegal

;------------------------------------------------------------------------------
; jsr $181c(a5): PPOLYGON: d0 points of the coordinate array at (a0); filled polygon (v_fillarea)
;------------------------------------------------------------------------------
rt_ppolygon:
	illegal

;------------------------------------------------------------------------------
; jsr $1820(a5): OUTLINE ON/OFF: d0 = flag; vsf_perimeter (VDI 104)
;------------------------------------------------------------------------------
rt_outline:
	illegal

;------------------------------------------------------------------------------
; jsr $1824(a5): unused jump-table entry (illegal)
;------------------------------------------------------------------------------
rt_unused_1824:
	illegal

;------------------------------------------------------------------------------
; jsr $1828(a5): INLINE hex$: converts the hex string d0/d1 (at most 511 chars, else ERROR 15) into code, appends rts
; and calls it with a0 = parameter
;------------------------------------------------------------------------------
rt_inline:
	illegal

;------------------------------------------------------------------------------
; jsr $182c(a5): NDC without arguments: switches NDC (normalised coordinates) mode off
;------------------------------------------------------------------------------
rt_ndc_off:
	illegal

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
;------------------------------------------------------------------------------
str_alloc_temp:
	movea.l	strtemp_free(a5),a0
	suba.w	d1,a0
	btst	#$0,d1
	beq.s	.l04f44
	subq.l	#1,a0
.l04f44:
	cmpa.l	str_heap_ptr(a5),a0
	bcc.s	.l04f54
	bsr.s	str_garbage_collect
	cmpa.l	str_heap_ptr(a5),a0
	bcs.w	err_out_of_memory
.l04f54:
	move.l	a0,strtemp_free(a5)
	move.l	a0,d0
	rts

;------------------------------------------------------------------------------
; Compacts the string heap from $8a(a5) to $60(a5): keeps the blocks whose back-pointer still points at them,
; updates those pointers and sets $60(a5) to the new end. Preserves all registers.
;------------------------------------------------------------------------------
str_garbage_collect:
	movem.l	d0-d1/a0-a2,-(sp)
	movea.l	heap_ptr4(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l04fa2
.l04f6e:
	move.w	(a0)+,d0
	movea.l	(a0)+,a2
	cmpa.l	(a2),a0
	bne.s	.l04fa0
	move.w	d0,(a1)+
	move.l	a2,(a1)+
	move.l	a1,(a2)
	lsr.w	#2,d0
	bcc.s	.l04f82
	move.w	(a0)+,(a1)+
.l04f82:
	lsr.w	#1,d0
	bcc.s	.l04f88
	move.l	(a0)+,(a1)+
.l04f88:
	lsr.w	#1,d0
	bcs.s	.l04f92
	bra.s	.l04f96
.l04f8e:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l04f92:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l04f96:
	dbra	d0,.l04f8e
	cmpa.l	d1,a0
	bcs.s	.l04f6e
	bra.s	.l04fa6
.l04fa0:
	adda.l	d0,a0
.l04fa2:
	cmpa.l	d1,a0
	bcs.s	.l04f6e
.l04fa6:
	move.l	a1,str_heap_ptr(a5)
	movem.l	(sp)+,d0-d1/a0-a2
	rts

;------------------------------------------------------------------------------
; Single subtract: d0/d1 = d2/d3 - d0/d1 (negates d0/d1 and adds).
;------------------------------------------------------------------------------
fp_rsub_single:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Single add: d0/d1 = d0/d1 + d2/d3 (mantissa d0, d1 = exponent*2 + sign bit). Error 6 on overflow.
;------------------------------------------------------------------------------
fp_add_single:
	move.w	d1,d6
	move.w	d3,d7
	asr.w	#1,d1
	scs	d5
	asr.w	#1,d3
	scs	d4
	sub.w	d1,d3
	ble.s	.l04ffe
	cmpi.w	#$21,d3
	bcc.s	.l04ff8
	lsr.l	d3,d0
	move.w	d7,d1
	eor.b	d5,d4
	beq.s	.l0503a
	subx.l	d0,d2
	move.l	d2,d0
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l04ff6
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l0502c
	swap	d0
	moveq	#-17,d4
.l04fea:
	add.l	d0,d0
	dbmi	d4,.l04fea
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l04ff6:
	rts
.l04ff8:
	move.l	d2,d0
	move.w	d7,d1
	rts
.l04ffe:
	neg.w	d3
	cmpi.w	#$21,d3
	bcc.s	.l05048
	lsr.l	d3,d2
	move.w	d6,d1
	eor.b	d4,d5
	beq.s	.l0503a
	subx.l	d2,d0
	bcc.s	.l05018
	neg.l	d0
	eori.w	#$1,d1
.l05018:
	tst.l	d0
	beq.s	fp_set_zero_exp
	bmi.s	.l05038
	moveq	#-1,d4
	cmpi.l	#$8000,d0
	bcc.s	.l0502c
	swap	d0
	moveq	#-17,d4
.l0502c:
	add.l	d0,d0
	dbmi	d4,.l0502c
	add.w	d4,d4
	add.w	d4,d1
	bvs.s	fp_zero_single
.l05038:
	rts
.l0503a:
	addx.l	d2,d0
	bcc.s	.l05038
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l05048:
	move.w	d6,d1
	rts

;------------------------------------------------------------------------------
; Returns single 0 (d0 = 0, d1 = $8000).
;------------------------------------------------------------------------------
fp_zero_single:
	moveq	#0,d0

;------------------------------------------------------------------------------
; Sets d1 = $8000 (the zero exponent).
;------------------------------------------------------------------------------
fp_set_zero_exp:
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Exponent overflowed in a multiply: overflow (error 6) when it went too big, else returns 0.
;------------------------------------------------------------------------------
fp_exp_out_of_range:
	tst.w	d1
	bmi.w	err_overflow
	moveq	#0,d4
	bra.s	fp_zero_single

;------------------------------------------------------------------------------
; Single multiply: d0/d1 = d0/d1 * d2/d3. Error 6 on overflow; underflow gives 0.
;------------------------------------------------------------------------------
fp_mul_single:
	moveq	#0,d7
	bclr	d7,d1
	beq.s	.l05066
	bchg	d7,d3
.l05066:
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
	bmi.s	.l050a0
	add.w	d5,d5
	addx.l	d0,d0
	beq.s	.l050b4
	subq.w	#2,d1
	bvs.s	fp_zero_single
.l050a0:
	add.w	d5,d5
	addx.l	d7,d0
	bcs.s	.l050a8
	rts
.l050a8:
	bset	#$1f,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts
.l050b4:
	moveq	#0,d0
	move.w	#$8000,d1
	rts

;------------------------------------------------------------------------------
; Exponent overflowed in a divide: division by zero (11) if the divisor is 0, overflow (6) or 0.
;------------------------------------------------------------------------------
fp_div_exp_out_of_range:
	tst.l	d0
	beq.w	err_division_by_zero
	tst.w	d1
	bmi.w	err_overflow
	bra.w	fp_zero_double

;------------------------------------------------------------------------------
; Divide with equal mantissas: result mantissa $80000000 (exponent adjusted). Error 11 if divisor 0.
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
	beq.s	.l050ea
	eori.w	#$1,d3
.l050ea:
	sub.w	d1,d3
	bvs.s	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.w	d0
	beq.w	.l051ae
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l05102
	moveq	#-1,d3
	sub.l	d0,d2
	beq.s	fp_div_equal_mantissas
.l05102:
	swap	d0
	divu.w	d0,d2
	bvc.s	.l05130
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	moveq	#-1,d4
.l05114:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l05114
	sub.l	d5,d2
	swap	d2
	tst.w	d2
	beq.s	.l05134
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	clr.w	d2
	sub.l	d5,d2
	bra.s	.l05144
.l05130:
	move.w	d2,d4
	clr.w	d2
.l05134:
	swap	d0
	move.w	d4,d5
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l05144
.l0513e:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l0513e
.l05144:
	swap	d4
	swap	d0
	divu.w	d0,d2
	bvc.s	.l05168
	move.w	d0,d5
	swap	d5
	clr.w	d5
	moveq	#0,d6
	move.w	d0,d6
	move.w	#$ffff,d4
.l0515a:
	sub.l	d6,d5
	cmp.l	d5,d2
	dbcc	d4,.l0515a
	sub.l	d5,d2
	swap	d2
	bra.s	.l0516c
.l05168:
	move.w	d2,d4
	clr.w	d2
.l0516c:
	move.w	d4,d5
	swap	d0
	mulu.w	d0,d5
	sub.l	d5,d2
	bcc.s	.l0517c
.l05176:
	subq.w	#1,d4
	add.l	d0,d2
	bcc.s	.l05176
.l0517c:
	dbra	d3,.l05196
	lsr.l	#1,d0
	cmp.l	d0,d2
	bcs.s	.l05192
.l05186:
	addq.l	#1,d4
	bcc.s	.l05192
	roxr.l	#1,d4
.l0518c:
	addq.w	#2,d1
	bvs.w	err_overflow
.l05192:
	move.l	d4,d0
	rts
.l05196:
	move.w	#$ff,ccr
	roxr.l	#1,d4
	bcc.s	.l0518c
	addq.l	#1,d4
	bcc.s	.l0518c
	roxr.l	#1,d4
	addq.w	#4,d1
	bvs.w	err_overflow
	move.l	d4,d0
	rts
.l051ae:
	clr.w	d3
	cmp.l	d0,d2
	bcs.s	.l051bc
	moveq	#-1,d3
	sub.l	d0,d2
	beq.w	fp_div_equal_mantissas
.l051bc:
	swap	d0
	divu.w	d0,d2
	move.w	d2,d4
	swap	d4
	clr.w	d2
	divu.w	d0,d2
	move.w	d2,d4
	dbra	d3,.l05196
	swap	d2
	lsr.w	#1,d0
	cmp.w	d0,d2
	bcc.s	.l05186
	move.l	d4,d0
	rts

;------------------------------------------------------------------------------
; v_opnvwk (VDI 100) with intin = 1,1,...,1,2 (11 words).
;------------------------------------------------------------------------------
vdi_open_virtual_workstation:
	move.l	#$640000,vdi_control(a5)               ; v_opnvwk (100)
	move.w	#$b,$73a(a5)
	moveq	#10,d0
	lea	vdi_intin(a5),a0
.l051ee:
	move.w	#$1,(a0)+
	dbra	d0,.l051ee
	addq.w	#1,-(a0)
	bra.s	vdi_call_ptsin_a2

;------------------------------------------------------------------------------
; v_clsvwk (VDI 101): no ptsin/intin; falls into vdi_call_ptsin_a2.
;------------------------------------------------------------------------------
vdi_close_virtual_workstation:
	move.l	#$650000,vdi_control(a5)               ; v_clsvwk (101), 0 ptsin
	clr.w	$73a(a5)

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
	lea	input_line(a5),a1
	move.l	a1,(a0)+
	lea	input_line(a5),a2
	move.l	a2,(a0)+
	move.l	a1,(a0)
	moveq	#115,d0                         ; VDI magic for trap #2
	bsr.w	gem_trap_disable_events
	rts

;------------------------------------------------------------------------------
; x + 0.5 (single) by a full add; used by fp_add_half_single for small or large exponents.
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
	bcs.s	.l0525e
	subq.w	#2,d6
	blt.s	fp_add_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l05254
	rts
.l05254:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l0525e:
	subq.w	#2,d6
	blt.s	fp_add_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l05272
	rts
.l05272:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 0.5 (single) by a full subtract.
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
	bcc.s	.l052ac
	subq.w	#2,d6
	blt.s	fp_sub_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	add.l	d6,d0
	bcs.s	.l052a2
	rts
.l052a2:
	moveq	#-1,d6
	sub.l	d6,d0
	roxr.l	#1,d0
	addq.w	#2,d1
	rts
.l052ac:
	subq.w	#2,d6
	blt.s	fp_sub_half_single_slow
	moveq	#30,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_single_slow
	moveq	#0,d6
	bset	d7,d6
	sub.l	d6,d0
	bpl.s	.l052c0
	rts
.l052c0:
	add.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x + 0.5 (double) by a full add.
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
	bcs.s	.l0530e
	subq.w	#2,d6
	blt.s	fp_add_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l052f6
	add.l	d6,d4
	bcs.s	.l052f4
	rts
.l052f4:
	moveq	#1,d6
.l052f6:
	add.l	d6,d0
	bcs.s	.l052fc
	rts
.l052fc:
	addq.l	#1,d4
	bcc.s	.l05302
	addq.l	#1,d0
.l05302:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l0530e:
	subq.w	#2,d6
	blt.s	fp_add_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_add_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l0532a
	sub.l	d6,d4
	bcs.s	.l05328
	rts
.l05328:
	moveq	#1,d6
.l0532a:
	sub.l	d6,d0
	bpl.s	.l05330
	rts
.l05330:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; x - 0.5 (double) by a full subtract.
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
	bcc.s	.l05384
	subq.w	#2,d6
	blt.s	fp_sub_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l0536c
	add.l	d6,d4
	bcs.s	.l0536a
	rts
.l0536a:
	moveq	#1,d6
.l0536c:
	add.l	d6,d0
	bcs.s	.l05372
	rts
.l05372:
	addq.l	#1,d4
	bcc.s	.l05378
	addq.l	#1,d0
.l05378:
	move.w	#$ff,ccr
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l05384:
	subq.w	#2,d6
	blt.s	fp_sub_half_double_slow
	moveq	#62,d7
	sub.w	d6,d7
	bcs.s	fp_sub_half_double_slow
	moveq	#0,d6
	bset	d7,d6
	cmpi.w	#$20,d7
	bcc.s	.l053a0
	sub.l	d6,d4
	bcs.s	.l0539e
	rts
.l0539e:
	moveq	#1,d6
.l053a0:
	sub.l	d6,d0
	bpl.s	.l053a6
	rts
.l053a6:
	add.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	rts

;------------------------------------------------------------------------------
; Double subtract: d0/d4/d1 = d2/d5/d3 - d0/d4/d1.
;------------------------------------------------------------------------------
fp_rsub_double:
	eori.w	#$1,d1

;------------------------------------------------------------------------------
; Double add: d0/d4/d1 = d0/d4/d1 + d2/d5/d3 (mantissa d0:d4, d1 = exponent*2 + sign). Error 6 on overflow.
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
	bge.s	.l053d0
	neg.w	d1
	exg	d0,d2
	exg	d4,d5
	exg	d6,d7
.l053d0:
	move.w	d1,d3
	move.w	d6,d1
	cmpi.w	#$41,d3
	bcc.s	.l05416
	cmpi.w	#$20,d3
	bcs.s	.l053ec
	move.l	d2,d5
	moveq	#0,d2
	subi.w	#$20,d3
	lsr.l	d3,d5
	bra.s	.l05400
.l053ec:
	move.l	d2,d6
	lsr.l	d3,d2
	lsr.l	d3,d5
	move.w	sr,d7
	neg.w	d3
	addi.w	#$20,d3
	asl.l	d3,d6
	or.l	d6,d5
	move.w	d7,ccr
.l05400:
	tst.w	(sp)+
	bne.s	.l0541a
	addx.l	d5,d4
	addx.l	d2,d0
	bcc.s	.l05414
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	bvs.w	err_overflow
.l05414:
	rts
.l05416:
	addq.l	#2,sp
	rts
.l0541a:
	subx.l	d5,d4
	subx.l	d2,d0
	bcc.s	.l05428
	neg.l	d4
	negx.l	d0
	eori.w	#$1,d1
.l05428:
	tst.l	d0
	bmi.s	.l05414
	bne.s	.l05432
	tst.l	d4
	beq.s	fp_zero_double
.l05432:
	clr.w	d6
	tst.l	d0
	bne.s	.l05440
	move.l	d4,d0
	moveq	#0,d4
	subi.w	#$20,d6
.l05440:
	cmpi.l	#$10000,d0
	bcc.s	.l05454
	swap	d0
	swap	d4
	move.w	d4,d0
	clr.w	d4
	subi.w	#$10,d6
.l05454:
	tst.l	d0
	bmi.s	.l05462
	subq.w	#1,d6
.l0545a:
	add.l	d4,d4
	addx.l	d0,d0
	dbmi	d6,.l0545a
.l05462:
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
; Double divide: d0/d4/d1 = d2/d5/d3 / d0/d4/d1 (64-step restoring division). Errors 11, 6.
;------------------------------------------------------------------------------
fp_div_double:
	bclr	#$0,d1
	beq.s	.l0547e
	eori.w	#$1,d3
.l0547e:
	sub.w	d1,d3
	bvs.w	fp_div_exp_out_of_range
	move.w	d3,d1
	tst.l	d0
	beq.w	err_division_by_zero
	clr.w	-(sp)
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l0549a
	add.l	d4,d5
	addx.l	d0,d2
	subq.w	#1,(sp)
.l0549a:
	moveq	#64,d3
	move.w	#$ff,ccr
	bra.s	.l054ac
.l054a2:
	sub.l	d4,d5
	subx.l	d0,d2
	bcc.s	.l054ac
	add.l	d4,d5
	addx.l	d0,d2
.l054ac:
	addx.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcs.s	.l054bc
.l054b6:
	dbra	d3,.l054a2
	bra.s	.l054dc
.l054bc:
	subq.w	#1,d3
	bmi.s	.l054d2
.l054c0:
	sub.l	d4,d5
	subx.l	d0,d2
	add.l	d7,d7
	addx.l	d6,d6
	add.l	d5,d5
	addx.l	d2,d2
	bcc.s	.l054b6
	dbra	d3,.l054c0
.l054d2:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l054f2
	bne.s	.l054ea
.l054dc:
	not.l	d6
	not.l	d7
	tst.w	(sp)+
	beq.s	.l054f2
	sub.l	d4,d5
	subx.l	d0,d2
	bcs.s	.l05512
.l054ea:
	addq.l	#1,d7
	bcc.s	.l05512
	addq.l	#1,d6
	bcc.s	.l05512
.l054f2:
	move.w	#$ff,ccr
	roxr.l	#1,d6
	roxr.l	#1,d7
	bcc.s	.l0550c
	addq.l	#1,d7
	bcc.s	.l0550c
	addq.l	#1,d6
	bcc.s	.l0550c
	roxr.l	#1,d6
	addq.w	#2,d1
	bvs.w	err_overflow
.l0550c:
	addq.w	#2,d1
	bvs.w	err_overflow
.l05512:
	move.l	d7,d4
	move.l	d6,d0
	rts

;------------------------------------------------------------------------------
; Double multiply exponent overflow: restores a5 and goes to fp_exp_out_of_range.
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
	beq.s	.l05532
	eori.w	#$1,d3
.l05532:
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
	bcc.s	.l0554e
	addq.w	#1,-sort_state(a5)
.l0554e:
	move.l	d5,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l0555e
	addq.w	#1,-sort_state(a5)
.l0555e:
	move.l	d4,d6
	swap	d6
	move.l	d5,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,-(a5)
	bcc.s	.l05570
	addq.w	#1,-$2(a5)
.l05570:
	move.l	d0,d6
	mulu.w	d5,d6
	add.l	d6,(a5)
	bcc.s	.l0557c
	addq.w	#1,-$2(a5)
.l0557c:
	move.w	d4,d6
	mulu.w	d2,d6
	add.l	d6,(a5)
	bcc.s	.l05588
	addq.w	#1,-$2(a5)
.l05588:
	move.l	d5,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05598
	addq.w	#1,-sort_state(a5)
.l05598:
	move.l	d4,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l055a8
	addq.w	#1,-sort_state(a5)
.l055a8:
	move.l	d0,d6
	swap	d6
	mulu.w	d5,d6
	add.l	d6,-$2(a5)
	bcc.s	.l055b8
	addq.w	#1,-sort_state(a5)
.l055b8:
	move.l	d2,d6
	swap	d6
	mulu.w	d4,d6
	add.l	d6,-$2(a5)
	bcc.s	.l055c8
	addq.w	#1,-sort_state(a5)
.l055c8:
	move.l	d0,d6
	mulu.w	d2,d6
	add.l	d6,-(a5)
	bcc.s	.l055d4
	addq.w	#1,-$2(a5)
.l055d4:
	move.l	d5,d6
	swap	d6
	move.l	d0,d7
	swap	d7
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l055e6
	addq.w	#1,-$2(a5)
.l055e6:
	move.l	d2,d6
	move.l	d4,d7
	swap	d7
	swap	d6
	mulu.w	d7,d6
	add.l	d6,(a5)
	bcc.s	.l055f8
	addq.w	#1,-$2(a5)
.l055f8:
	move.l	d0,d6
	swap	d6
	mulu.w	d2,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05608
	addq.w	#1,-sort_state(a5)
.l05608:
	move.l	d2,d6
	swap	d6
	mulu.w	d0,d6
	add.l	d6,-$2(a5)
	bcc.s	.l05618
	addq.w	#1,-sort_state(a5)
.l05618:
	move.l	d0,d6
	move.l	d2,d7
	swap	d6
	swap	d7
	mulu.w	d7,d6
	move.w	4(a5),d3
	move.l	(a5),d4
	move.l	-(a5),d0
	add.l	d6,d0
	bmi.s	.l0563c
	beq.s	.l05646
	add.w	d3,d3
	addx.l	d4,d4
	addx.l	d0,d0
	subq.w	#2,d1
	bvs.w	fp_zero_double
.l0563c:
	tst.w	d3
	bpl.s	.l05644
	addq.l	#1,d4
	bcs.s	.l05650
.l05644:
	rts
.l05646:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l05650:
	addq.l	#1,d0
	bcc.s	.l05644
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
	rts

;------------------------------------------------------------------------------
; Compare result: CCR = 0 (greater).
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
	beq.s	.l05682
	move.w	(sp)+,d3
	btst	#$0,d1
	beq.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l05682:
	move.w	(sp)+,d3
	cmp.w	d1,d3
	beq.s	.l05690
	blt.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l05690:
	cmp.l	d2,d0
	beq.s	fp_cmp_ret_eq
	rts
	cmp.w	d1,d3
	beq.s	.l056a2
	bge.s	fp_cmp_ret_gt
	move.w	#$1,ccr
	rts
.l056a2:
	cmp.l	d0,d2
	beq.s	fp_cmp_ret_eq
	rts

;------------------------------------------------------------------------------
; Converts the long d0 to floating point (d0 = mantissa, d1 = exponent/sign; also valid as a double with d4 = 0).
;------------------------------------------------------------------------------
fp_from_long:
	moveq	#64,d1
	tst.l	d0
	beq.w	fp_set_zero_exp
	bpl.s	.l056b8
	addq.w	#1,d1
	neg.l	d0
	bvs.s	.l056d0
.l056b8:
	cmpi.l	#$8000,d0
	bcc.s	.l056c6
	subi.w	#$20,d1
	swap	d0
.l056c6:
	subq.w	#1,d1
	add.l	d0,d0
	dbmi	d1,.l056c6
	subq.w	#1,d1
.l056d0:
	rts

;------------------------------------------------------------------------------
; Converts the float d0/d1 to a long in d0 (truncating). Error 6 when out of range.
;------------------------------------------------------------------------------
fp_to_long:
	tst.w	d1
	bmi.s	.l05710
	lsr.w	#1,d1
	beq.s	.l05710
	bcs.s	.l056ee
	cmpi.w	#$20,d1
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	rts
.l056ee:
	cmpi.w	#$20,d1
	beq.s	.l05704
	bcc.w	err_overflow
	neg.w	d1
	addi.w	#$20,d1
	lsr.l	d1,d0
	neg.l	d0
	rts
.l05704:
	cmpi.l	#$80000000,d0
	bne.w	err_overflow
	rts
.l05710:
	moveq	#0,d0
	rts

; Number bases for VAL: 4 entries of (base word, base as a float): 10, 16, 2, 8.
radix_table:
	dc.w	$000a,$a000,$0000,$0000,$0000,$0008,$0010,$8000
	dc.w	$0000,$0000,$0000,$000a,$0002,$8000,$0000,$0000
	dc.w	$0000,$0004,$0008,$8000,$0000,$0000,$0000,$0008

; Doubles 10^1, 10^2, 10^4, ... 10^2048 (mantissa 8 bytes, exponent word); 10^4096 follows at pow10_4096.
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
.l057d4:
	bsr.w	parse_next_char
	cmpi.b	#$9,d2
	beq.s	.l057d4
	cmpi.b	#$20,d2
	beq.s	.l057d4
	lea	radix_table(pc),a2
	clr.w	-(sp)
	cmpi.b	#$2b,d2
	beq.s	.l057fa
	cmpi.b	#$2d,d2
	bne.s	.l057fe
	move.w	#$ffff,(sp)
.l057fa:
	bsr.w	parse_next_char
.l057fe:
	cmpi.b	#$24,d2
	beq.s	.l05852
	cmpi.b	#$25,d2
	beq.s	.l0584e
	cmpi.b	#$26,d2
	bne.s	.l0585a
	bsr.w	parse_next_char
	cmpi.b	#$48,d2
	beq.s	.l05852
	cmpi.b	#$44,d2
	beq.s	.l05856
	cmpi.b	#$42,d2
	beq.s	.l0584e
	cmpi.b	#$4f,d2
	beq.s	.l0584a
	cmpi.b	#$68,d2
	beq.s	.l05852
	cmpi.b	#$64,d2
	beq.s	.l05856
	cmpi.b	#$62,d2
	beq.s	.l0584e
	cmpi.b	#$6f,d2
	beq.s	.l0584a
	adda.w	#$24,a2
	bra.s	.l0585a
.l0584a:
	adda.w	#$c,a2
.l0584e:
	adda.w	#$c,a2
.l05852:
	adda.w	#$c,a2
.l05856:
	bsr.w	parse_next_char
.l0585a:
	cmpi.b	#$2d,d2
	bne.s	.l0586e
	not.w	(sp)
	bne.s	.l0586a
	movea.l	a3,a4
	clr.b	d2
	bra.s	.l0586e
.l0586a:
	bsr.w	parse_next_char
.l0586e:
	clr.w	-(sp)
.l05870:
	cmpi.b	#$2e,d2
	bne.s	.l0587e
	move.w	#$ffff,(sp)
	bsr.w	parse_next_char
.l0587e:
	cmpi.b	#$30,d2
	bcs.s	.l058da
	addq.w	#1,num_digit_count(a5)
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l058a4
	subq.b	#7,d2
	cmpi.b	#$a,d2
	bcs.s	.l058d6
	cmpi.b	#$2a,d2
	bcs.s	.l058a4
	subi.b	#$20,d2
.l058a4:
	cmp.w	(a2),d2
	bcc.s	.l058d6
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
	beq.s	.l05870
	subq.w	#1,(sp)
	bra.s	.l0587e
.l058d6:
	move.b	-$1(a3),d2
.l058da:
	moveq	#0,d5
	tst.w	(sp)
	beq.s	.l058e2
	addq.w	#1,(sp)
.l058e2:
	cmpi.b	#$65,d2
	beq.s	.l058fa
	cmpi.b	#$45,d2
	beq.s	.l058fa
	cmpi.b	#$64,d2
	beq.s	.l058fa
	cmpi.b	#$44,d2
	bne.s	.l05954
.l058fa:
	bsr.w	parse_next_char
	moveq	#0,d7
	cmpi.b	#$2b,d2
	beq.s	.l0590e
	cmpi.b	#$2d,d2
	bne.s	.l05912
	moveq	#-1,d7
.l0590e:
	bsr.w	parse_next_char
.l05912:
	move.w	(a2),d3
.l05914:
	cmpi.b	#$30,d2
	bcs.s	.l0594e
	subi.b	#$30,d2
	cmpi.b	#$a,d2
	bcs.s	.l05938
	subi.b	#$7,d2
	cmpi.b	#$a,d2
	bcs.s	.l0594e
	cmpi.b	#$2a,d2
	bcs.s	.l05938
	subi.b	#$20,d2
.l05938:
	cmp.b	d3,d2
	bcc.s	.l0594e
	cmpi.l	#$ffff,d5
	bcc.s	.l05948
	mulu.w	d3,d5
	add.l	d2,d5
.l05948:
	bsr.w	parse_next_char
	bra.s	.l05914
.l0594e:
	tst.w	d7
	bpl.s	.l05954
	neg.l	d5
.l05954:
	moveq	#0,d2
	move.w	(sp),d2
	ext.l	d2
	add.l	d5,d2
	beq.s	.l059ae
	smi	d7
	bpl.s	.l05964
	neg.l	d2
.l05964:
	cmpi.l	#$3fff,d2
	bcs.s	.l05974
.l0596c:
	tst.b	d7
	bne.s	.l059ba
	bra.w	err_overflow
.l05974:
	move.w	(a2),d3
	cmpi.w	#$a,d3
	beq.s	.l059c6
	cmpi.w	#$2,d3
	bne.s	.l05984
	clr.w	d3
.l05984:
	cmpi.w	#$8,d3
	bne.s	.l0598c
	moveq	#2,d3
.l0598c:
	cmpi.w	#$10,d3
	bne.s	.l05994
	moveq	#3,d3
.l05994:
	add.w	d2,d2
	tst.b	d7
	bmi.s	.l059a6
.l0599a:
	add.w	d2,d1
	bvs.w	err_overflow
	dbra	d3,.l0599a
	bra.s	.l059ae
.l059a6:
	sub.w	d2,d1
	bvs.s	.l059ba
	dbra	d3,.l059a6
.l059ae:
	tst.w	2(sp)
	beq.s	.l059b6
	addq.w	#1,d1
.l059b6:
	addq.l	#4,sp
	rts
.l059ba:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	addq.l	#4,sp
	rts
.l059c6:
	move.w	d2,d3
	cmpi.w	#$1388,d3
	bcc.s	.l0596c
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,-(sp)
	bsr.s	pow10_double
	move.w	(sp)+,d3
	tst.b	d7
	bne.s	.l059e2
	bsr.w	fp_mul_double
	bra.s	.l059ae
.l059e2:
	bsr.w	fp_div_double
	bra.s	.l059ae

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
.l059fe:
	move.w	d6,-(sp)
	btst	d6,d3
	beq.s	.l05a1e
	movem.w	d3/d6,-(sp)
	move.l	(a2),d2
	move.l	4(a2),d5
	move.w	8(a2),d3
	move.l	a2,-(sp)
	bsr.w	fp_mul_double
	movea.l	(sp)+,a2
	movem.w	(sp)+,d3/d6
.l05a1e:
	subq.l	#8,a2
	subq.l	#2,a2
	move.w	(sp)+,d6
	dbra	d6,.l059fe
	movem.l	(sp)+,d2-d3/d5-d7/a2
	rts

;------------------------------------------------------------------------------
; Next character of the number being parsed: d2 = byte at a3 (a3 advanced), 0 past the end (a4).
;------------------------------------------------------------------------------
parse_next_char:
	moveq	#0,d2
	move.b	(a3)+,d2
	cmpa.l	a3,a4
	bcs.s	.l05a38
	rts
.l05a38:
	clr.b	d2
	rts

;------------------------------------------------------------------------------
; Converts the float in d0/d4/d1 to decimal text at a3 (sign or space first); d6 <> 0 for double.
; Fixed or exponent form by the size and the flags $5e6/$5e7(a5); exponent letter E (single) or D (double).
;------------------------------------------------------------------------------
double_to_str:
	moveq	#45,d2
	bclr	#$0,d1
	bne.s	.l05a46
	moveq	#32,d2
.l05a46:
	move.b	d2,(a3)+
	tst.l	d0
	beq.w	num_str_zero
	movem.l	d0-d1/d4,-(sp)
	move.w	d1,d0
	asr.w	#1,d0
	ext.l	d0
	subi.l	#$15,d0
	tst.w	d6
	bne.s	.l05a68
	subi.l	#$20,d0
.l05a68:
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
	bpl.s	.l05a9a
	neg.w	d3
	cmpi.w	#$1344,d3
	bcc.w	num_str_zero_drop
.l05a9a:
	bsr.w	pow10_double
	move.w	d7,d3
	tst.w	(sp)
	bmi.s	.l05aaa
	bsr.w	fp_div_double
	bra.s	.l05aae
.l05aaa:
	bsr.w	fp_mul_double
.l05aae:
	tst.w	2(sp)
	beq.s	.l05ada
.l05ab4:
	move.l	#$98967fe6,d2
	move.w	#$30,d3
	bsr.w	fp_cmp
	beq.s	.l05ac8
	bcc.w	num_str_digits_single
.l05ac8:
	move.l	#$a0000000,d2
	move.w	#$8,d3
	bsr.w	fp_mul_single
	subq.w	#1,(sp)
	bra.s	.l05ab4
.l05ada:
	move.l	#$8e1bc9bf,d2
	move.l	#$3ffff9d,d5
	move.w	#$6c,d3
	bsr.w	fp_cmp
	bne.s	.l05af2
	cmp.l	d5,d4
.l05af2:
	beq.s	.l05af6
	bcc.s	.l05b0a
.l05af6:
	move.l	#$a0000000,d2
	moveq	#0,d5
	move.w	#$8,d3
	bsr.w	fp_mul_double
	subq.w	#1,(sp)
	bra.s	.l05ada
.l05b0a:
	move.l	#$80000000,d2
	moveq	#0,d5
	clr.w	d3
	bsr.w	fp_add_double
	lsr.w	#1,d1
	neg.w	d1
	addi.w	#$3f,d1
.l05b20:
	lsr.l	#1,d0
	roxr.l	#1,d4
	dbra	d1,.l05b20
	addi.w	#$10,(sp)
	bmi.s	.l05b4e
	tst.b	using_state(a5)
	bne.s	.l05b64
	tst.b	num_fixed_form(a5)
	bne.s	.l05b40
	cmpi.w	#$e,(sp)
	bcc.s	.l05b64
.l05b40:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l05b66
	move.w	#$28,d7
	bra.s	.l05b66
.l05b4e:
	tst.b	using_state(a5)
	bne.s	.l05b64
	lea	pow10_quad_table(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l05b9e
	tst.b	num_fixed_form(a5)
	bne.s	.l05b9e
.l05b64:
	clr.w	d7
.l05b66:
	lea	pow10_quad_table(pc),a2
.l05b6a:
	moveq	#48,d6
	move.l	(a2),d3
.l05b6e:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l05b6e
	bne.s	.l05b7e
	tst.l	d4
	beq.s	.l05b86
.l05b7e:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l05b86:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l05b92
	subq.l	#8,a2
.l05b92:
	dbra	d7,.l05b6a
	tst.l	d4
	bne.s	.l05b9e
	tst.l	d0
	beq.s	.l05bfa
.l05b9e:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l05bca
	tst.b	using_state(a5)
	bne.s	.l05bca
	not.w	d6
	beq.s	.l05bb8
	tst.b	num_fixed_form(a5)
	beq.s	.l05bca
.l05bb8:
	cmpi.w	#$20,d6
	bcs.s	.l05bc2
	move.w	#$20,d6
.l05bc2:
	move.b	#$30,(a3)+
	dbra	d6,.l05bc2
.l05bca:
	moveq	#48,d6
	move.l	(a2),d3
.l05bce:
	addq.w	#1,d6
	sub.l	4(a2),d4
	subx.l	d3,d0
	bhi.s	.l05bce
	bne.s	.l05bde
	tst.l	d4
	beq.s	.l05be6
.l05bde:
	add.l	4(a2),d4
	addx.l	d3,d0
	subq.w	#1,d6
.l05be6:
	move.b	d6,(a3)+
	addq.l	#8,a2
	tst.l	-$4(a2)
	bne.s	.l05bf2
	subq.l	#8,a2
.l05bf2:
	tst.l	d4
	bne.s	.l05bca
	tst.l	d0
	bne.s	.l05bca
.l05bfa:
	moveq	#68,d6

;------------------------------------------------------------------------------
; Number formatting: appends the exponent (letter in d6, sign, digits) when required; drops 2 stack words.
;------------------------------------------------------------------------------
num_str_exponent:
	tst.b	using_state(a5)
	bne.s	.l05c24
	tst.b	num_fixed_form(a5)
	bne.s	.l05c14
	cmpi.w	#$fffe,(sp)
	blt.s	.l05c18
	cmpi.w	#$8,(sp)
	bge.s	.l05c18
.l05c14:
	addq.w	#4,sp
	rts
.l05c18:
	cmpi.b	#$44,d6
	bne.s	.l05c24
	cmpi.w	#$e,(sp)
	bcs.s	.l05c14
.l05c24:
	move.b	d6,(a3)+
	moveq	#43,d2
	move.w	(sp)+,d6
	bpl.s	.l05c30
	neg.w	d6
	moveq	#45,d2
.l05c30:
	move.b	d2,(a3)+
	tst.w	d6
	bne.s	.l05c3e
	move.b	#$30,(a3)+
	addq.l	#2,sp
	rts
.l05c3e:
	lea	exp_digit_divisors(pc),a2
.l05c42:
	move.w	(a2)+,d0
	moveq	#47,d7
	addq.w	#1,d7
	cmp.w	d0,d6
	bcs.s	.l05c42
.l05c4c:
	moveq	#48,d7
.l05c4e:
	addq.w	#1,d7
	sub.w	d0,d6
	bhi.s	.l05c4e
	beq.s	.l05c5a
	add.w	d0,d6
	subq.w	#1,d7
.l05c5a:
	move.b	d7,(a3)+
	move.w	(a2)+,d0
	bne.s	.l05c4c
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
	bmi.s	.l05ca2
	tst.b	using_state(a5)
	bne.s	.l05cb8
	tst.b	num_fixed_form(a5)
	bne.s	.l05c94
	cmpi.w	#$8,(sp)
	bcc.s	.l05cb8
.l05c94:
	move.w	(sp),d7
	cmpi.w	#$28,d7
	bcs.s	.l05cba
	move.w	#$28,d7
	bra.s	.l05cba
.l05ca2:
	tst.b	using_state(a5)
	bne.s	.l05cb8
	lea	pow10_long_table(pc),a2
	cmpi.w	#$fffe,(sp)
	bge.s	.l05ce0
	tst.b	num_fixed_form(a5)
	bne.s	.l05ce0
.l05cb8:
	clr.w	d7
.l05cba:
	lea	pow10_long_table(pc),a2
.l05cbe:
	moveq	#48,d6
.l05cc0:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l05cc0
	beq.s	.l05ccc
	add.l	(a2),d0
	subq.w	#1,d6
.l05ccc:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l05cd6
	subq.l	#4,a2
.l05cd6:
	move.b	d6,(a3)+
	dbra	d7,.l05cbe
	tst.l	d0
	beq.s	.l05d28
.l05ce0:
	move.b	#$2e,(a3)+
	move.w	(sp),d6
	addq.w	#1,d6
	bpl.s	.l05d0a
	tst.b	using_state(a5)
	bne.s	.l05d0a
	not.w	d6
	beq.s	.l05cfa
	tst.b	num_fixed_form(a5)
	beq.s	.l05d0a
.l05cfa:
	cmpi.w	#$20,d6
	bcs.s	.l05d02
	moveq	#32,d6
.l05d02:
	move.b	#$30,(a3)+
	dbra	d6,.l05d02
.l05d0a:
	moveq	#48,d6
.l05d0c:
	addq.w	#1,d6
	sub.l	(a2),d0
	bhi.s	.l05d0c
	beq.s	.l05d18
	add.l	(a2),d0
	subq.w	#1,d6
.l05d18:
	addq.l	#4,a2
	tst.l	-$4(a2)
	bne.s	.l05d22
	subq.l	#4,a2
.l05d22:
	move.b	d6,(a3)+
	tst.l	d0
	bne.s	.l05d0a
.l05d28:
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
	beq.s	.l05d4a
	moveq	#69,d0
	tst.b	d6
	bne.s	.l05d44
	moveq	#68,d0
.l05d44:
	move.b	d0,(a3)+
	move.b	#$30,(a3)+
.l05d4a:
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
	bcc.s	.l05e1a
	move.l	#$be77a2cf,d2
	clr.w	d3
	bra.s	.l05e22
.l05e1a:
	move.l	#$c203c4b1,d2
	clr.w	d3
.l05e22:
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
	bne.s	.l05e6e
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l05e6e:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l05e82
	add.w	d1,d1
	move.l	#$b504f334,d2
	moveq	#2,d3
	bra.w	fp_mul_single
.l05e82:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; SQR (double): Newton iteration until it converges. Error 5 for a negative argument.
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
.l05eb8:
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
	bne.s	.l05eb8
	cmp.l	d4,d5
	bne.s	.l05eb8
	addq.l	#8,sp
	cmpi.l	#$80000000,d0
	bne.s	.l05efa
	addq.w	#4,(sp)
	bvs.w	err_overflow
.l05efa:
	move.w	(sp)+,d1
	asr.w	#2,d1
	bcc.s	.l05f14
	add.w	d1,d1
	move.l	#$b504f333,d2
	move.l	#$f9de6484,d5
	moveq	#2,d3
	bra.w	fp_mul_double
.l05f14:
	add.w	d1,d1
	rts

;------------------------------------------------------------------------------
; INT (single): rounds d0/d1 down to an integer (towards minus infinity).
;------------------------------------------------------------------------------
fp_int_single:
	move.w	d1,d6
	bpl.s	.l05f2e
.l05f1c:
	btst	#$0,d1
	beq.w	fp_zero_single
	moveq	#3,d1
	move.l	#$80000000,d0
.l05f2c:
	rts
.l05f2e:
	lsr.w	#1,d6
	beq.s	.l05f1c
	cmpi.w	#$20,d6
	bcc.s	.l05f2c
	moveq	#-1,d7
	lsr.l	d6,d7
	not.l	d7
	move.l	d0,d6
	and.l	d7,d0
	btst	#$0,d1
	beq.s	.l05f5c
	cmp.l	d0,d6
	beq.s	.l05f5c
	not.l	d7
	addq.l	#1,d7
	add.l	d7,d0
	bcc.s	.l05f5c
	roxr.l	#1,d0
	addq.w	#2,d1
	bvs.w	err_overflow
.l05f5c:
	rts

;------------------------------------------------------------------------------
; EXP (single): x/ln 2 split into integer and fraction; 2^fraction by the polynomial at exp_coeffs_single,
; then the integer added to the exponent. Error 6 on overflow, 0 on underflow.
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
.l05f96:
	move.l	(sp),d2
	move.w	4(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,6(sp)
	bne.s	.l05f96
	addq.l	#8,sp
	move.l	(sp)+,d3
	bmi.s	.l05fc0
	cmpi.l	#$3fff,d3
	bcc.w	err_overflow
	bra.s	.l05fca
.l05fc0:
	cmpi.l	#$ffffc001,d3
	bcs.w	fp_zero_single
.l05fca:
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
.l0601c:
	move.l	2(sp),d2
	move.w	6(sp),d3
	bsr.w	fp_mul_single
	move.l	(a2)+,d2
	move.w	(a2)+,d3
	bsr.w	fp_add_single
	subq.w	#1,(sp)
	bne.s	.l0601c
	addq.l	#8,sp
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_single

;------------------------------------------------------------------------------
; ATN (single): reduces |x| > 1 by 1/x and |x| > 2-sqrt 3 by the sqrt 3 identity, then a polynomial;
; adds pi/6 / subtracts from pi/2 as needed and restores the sign.
;------------------------------------------------------------------------------
fp_atn_single:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	cmpi.w	#$2,d1
	blt.s	.l0605a
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	subq.w	#1,(sp)
.l0605a:
	clr.w	-(sp)
	move.l	#$8930a2f5,d2
	move.w	#$fffe,d3
	bsr.w	fp_cmp
	bcs.s	.l060a6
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
.l060a6:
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
	beq.s	.l06132
	move.l	#$860a91c1,d2
	clr.w	d3
	bsr.w	fp_add_single
.l06132:
	tst.w	(sp)+
	beq.s	.l06142
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_rsub_single
.l06142:
	move.w	(sp)+,d3
	andi.w	#$1,d3
	or.w	d3,d1
	rts

;------------------------------------------------------------------------------
; FACT(n): n! for the integer part of d0/d1 (single, or double when d6 = 0). Error 5 for a negative n.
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
	bcs.s	.l0619a
	tst.w	d6
	beq.s	.l0619c
.l06172:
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
	dbra	d7,.l06172
.l0619a:
	rts
.l0619c:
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
	dbra	d7,.l0619c
	rts

;------------------------------------------------------------------------------
; COS (single) = SIN(x + pi/2).
;------------------------------------------------------------------------------
fp_cos_single:
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bsr.w	fp_add_single

;------------------------------------------------------------------------------
; SIN (single): reduces x modulo 2 pi into -pi/2..pi/2, then the odd polynomial at sin_coeffs_single.
;------------------------------------------------------------------------------
fp_sin_single:
	move.l	d0,d2
	move.w	d1,d3
	move.l	#$c90fdaa2,d0
	moveq	#6,d1
	cmpi.w	#$fffe,d1
	blt.s	.l06228
	bsr.w	fp_div_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_int_single
	bsr.w	fp_rsub_single
	cmpi.w	#$fffe,d1
	blt.s	.l06228
	beq.s	.l0621c
	cmpi.l	#$c0000000,d0
	bcs.s	.l0621c
	moveq	#3,d3
	move.l	#$80000000,d2
	bsr.w	fp_add_single
	bra.s	.l06228
.l0621c:
	move.l	#$80000000,d2
	clr.w	d3
	bsr.w	fp_rsub_single
.l06228:
	lea	sin_coeffs_single(pc),a2
	bra.w	fp_poly_odd_single

; Polynomial coefficients for SIN (single).
sin_coeffs_single:
	dc.w	$0005,$e61a,$2d1b,$0009,$a807,$fbf8,$000c,$9968
	dc.w	$8901,$000f,$a335,$dfe1,$000e,$a55d,$e728,$000d
	dc.w	$c90f,$daa2,$0006

;------------------------------------------------------------------------------
; COS (double) = SIN(x + pi/2).
;------------------------------------------------------------------------------
fp_cos_double:
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bsr.w	fp_add_double

;------------------------------------------------------------------------------
; SIN (double): x/(2 pi), reduced, divided by 9, odd polynomial, then the triple-angle formula twice.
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
	blt.s	.l06296
	move.l	d0,d2
	move.l	d4,d5
	move.w	d1,d3
	bsr.w	fp_int_double
	bsr.w	fp_rsub_double
.l06296:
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
;------------------------------------------------------------------------------
fp_int_double:
	move.w	d1,d6
	asr.w	#1,d6
	bcs.s	.l0636e
	ble.s	.l06364
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l06354
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	not.l	d6
	cmpi.w	#$20,d7
	bcs.s	.l06352
	and.l	d6,d0
	moveq	#0,d4
	rts
.l06352:
	and.l	d6,d4
.l06354:
	rts
.l06356:
	move.l	#$80000000,d0
	moveq	#0,d4
	move.w	#$3,d1
	rts
.l06364:
	moveq	#0,d0
	moveq	#0,d4
	move.w	#$8000,d1
	rts
.l0636e:
	ble.s	.l06356
	moveq	#64,d7
	sub.w	d6,d7
	ble.s	.l06354
	moveq	#0,d6
	bset	d7,d6
	subq.l	#1,d6
	cmpi.w	#$20,d7
	bcs.s	.l0639a
	tst.l	d4
	bne.s	.l06388
	subq.l	#1,d0
.l06388:
	moveq	#0,d4
	or.l	d6,d0
.l0638c:
	addq.l	#1,d0
	bcs.s	.l06392
	rts
.l06392:
	roxr.l	#1,d0
	roxr.l	#1,d4
	addq.w	#2,d1
	rts
.l0639a:
	subq.l	#1,d4
	or.l	d6,d4
	addq.l	#1,d4
	bcs.s	.l0638c
	rts

;------------------------------------------------------------------------------
; Double x * P(x^2) with the table at a2 (count word, then double coefficients).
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
.l063c4:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l063c4
	addq.l	#8,sp
	addq.l	#4,sp
	move.l	(sp)+,d5
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bra.w	fp_mul_double

;------------------------------------------------------------------------------
; Double P(x) by Horner's rule with the table at a2.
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
.l06400:
	move.l	2(sp),d5
	move.l	6(sp),d2
	move.w	$a(sp),d3
	bsr.w	fp_mul_double
	move.l	(a3)+,d2
	move.l	(a3)+,d5
	move.w	(a3)+,d3
	bsr.w	fp_add_double
	subq.w	#1,(sp)
	bne.s	.l06400
	addq.l	#8,sp
	addq.l	#4,sp
	rts

;------------------------------------------------------------------------------
; Series x + x^3/3 + x^5/5 ... (double): carry clear -> the table at a2 (fp_poly_odd_double); carry set -> the
; short 8-term table atanh_coeffs_short.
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
	beq.s	.l0653c
	bmi.s	.l0653c
	cmpi.w	#$40,d3
	bcc.w	.l065a2
	cmpi.w	#$20,d3
	bcs.s	.l06516
	move.l	d5,d2
	move.l	d6,d5
	subi.w	#$20,d3
	beq.s	.l06528
.l06516:
	asl.l	d3,d2
	move.l	d5,d7
	asl.l	d3,d5
	neg.w	d3
	addi.w	#$20,d3
	lsr.l	d3,d7
	or.l	d7,d2
	clr.w	d3
.l06528:
	tst.l	d2
	bmi.s	.l0653c
	bne.s	.l06532
	tst.l	d5
	beq.s	.l065a2
.l06532:
	subq.w	#1,d3
.l06534:
	add.l	d5,d5
	addx.l	d2,d2
	dbmi	d3,.l06534
.l0653c:
	add.w	d3,d3
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	move.w	4(sp),d2
	andi.w	#$1,d2
	beq.s	.l0655c
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_rsub_double
.l0655c:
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
.l06578:
	move.l	(sp)+,d3
	addq.l	#2,sp
	movem.l	d0-d1/d4,-(sp)
	tst.l	d3
	bmi.s	.l06592
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_mul_double
	rts
.l06592:
	neg.l	d3
	bsr.w	pow10_double
	movem.l	(sp)+,d2-d3/d5
	bsr.w	fp_div_double
	rts
.l065a2:
	moveq	#0,d4
	move.l	#$80000000,d0
	moveq	#2,d1
	bra.s	.l06578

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
;------------------------------------------------------------------------------
fp_atn_double:
	move.w	d1,-(sp)
	andi.w	#$fffe,d1
	clr.w	-(sp)
	lea	atn_ranges_double(pc),a2
.l06652:
	move.l	(a2)+,d2
	move.l	(a2)+,d5
	move.w	(a2)+,d3
	addq.l	#8,a2
	addq.l	#2,a2
	bsr.w	fp_cmp
	bne.s	.l06664
	cmp.l	d5,d4
.l06664:
	bcs.s	.l0666e
	addq.w	#1,(sp)
	cmpi.w	#$7,(sp)
	bne.s	.l06652
.l0666e:
	move.w	(sp),d7
	beq.s	.l066da
	cmpi.w	#$7,d7
	bne.s	.l06688
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	.l066da
.l06688:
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
.l066da:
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
;------------------------------------------------------------------------------
fp_sec_single:
	bsr.w	fp_cos_single

;------------------------------------------------------------------------------
; Single 1/x.
;------------------------------------------------------------------------------
fp_recip_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SIN (single).
;------------------------------------------------------------------------------
fp_csc_single:
	bsr.w	fp_sin_single
	bra.s	fp_recip_single

;------------------------------------------------------------------------------
; 1/COS (double).
;------------------------------------------------------------------------------
fp_sec_double:
	bsr.w	fp_cos_double

;------------------------------------------------------------------------------
; Double 1/x.
;------------------------------------------------------------------------------
fp_recip_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/SIN (double).
;------------------------------------------------------------------------------
fp_csc_double:
	bsr.w	fp_sin_double
	bra.s	fp_recip_double

;------------------------------------------------------------------------------
; ARCSIN (single) = ATN(x/SQR(1-x^2)); +-pi/2 when x = +-1.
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
;------------------------------------------------------------------------------
fp_arccot_single:
	bsr.w	fp_atn_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOT (double) = pi/2 - ATN(x).
;------------------------------------------------------------------------------
fp_arccot_double:
	bsr.w	fp_atn_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; ARCCOS (single) = pi/2 - ARCSIN(x).
;------------------------------------------------------------------------------
fp_arccos_single:
	bsr.w	fp_arcsin_single
	move.l	#$c90fdaa2,d2
	moveq	#2,d3
	bra.w	fp_rsub_single

;------------------------------------------------------------------------------
; ARCCOS (double) = pi/2 - ARCSIN(x).
;------------------------------------------------------------------------------
fp_arccos_double:
	bsr.s	fp_arcsin_double
	move.l	#$c90fdaa2,d2
	move.l	#$2168c236,d5
	moveq	#2,d3
	bra.w	fp_rsub_double

;------------------------------------------------------------------------------
; SINH (single) = (e^x - e^-x)/2.
;------------------------------------------------------------------------------
fp_sinh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_rsub_single

;------------------------------------------------------------------------------
; Single x/2 (exponent - 1); underflow gives 0.
;------------------------------------------------------------------------------
fp_half_single:
	subq.w	#2,d1
	bvs.w	fp_zero_single
	rts

;------------------------------------------------------------------------------
; COSH (single) = (e^x + e^-x)/2.
;------------------------------------------------------------------------------
fp_cosh_single:
	bsr.s	fp_exp_pair_single
	bsr.w	fp_add_single
	bra.s	fp_half_single

;------------------------------------------------------------------------------
; SINH (double).
;------------------------------------------------------------------------------
fp_sinh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_rsub_double

;------------------------------------------------------------------------------
; Double x/2; underflow gives 0.
;------------------------------------------------------------------------------
fp_half_double:
	subq.w	#2,d1
	bvs.w	fp_zero_double
	rts

;------------------------------------------------------------------------------
; COSH (double).
;------------------------------------------------------------------------------
fp_cosh_double:
	bsr.s	fp_exp_pair_double
	bsr.w	fp_add_double
	bra.s	fp_half_double

;------------------------------------------------------------------------------
; Single e^x and e^-x of d0/d1: returns e^-x in d0/d1 and e^x in d2/d3 (two fp_exp_single calls).
;------------------------------------------------------------------------------
fp_exp_pair_single:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.w	fp_exp_single
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	move.l	6(sp),d0
	move.w	$a(sp),d1
	eori.w	#$1,d1                          ; negate: e^-x
	bsr.w	fp_exp_single
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	addq.l	#6,sp
	rts

;------------------------------------------------------------------------------
; Double e^x and e^-x of d0/d4/d1: returns e^-x in d0/d4/d1 and e^x in d2/d5/d3 (two fp_exp_double calls).
;------------------------------------------------------------------------------
fp_exp_pair_double:
	movem.l	d0-d1/d4,-(sp)
	bsr.w	fp_exp_double
	movem.l	(sp)+,d2-d3/d5
	movem.l	d0-d1/d4,-(sp)
	move.l	d2,d0
	move.l	d5,d4
	move.w	d3,d1
	eori.w	#$1,d1
	bsr.w	fp_exp_double
	movem.l	(sp)+,d2-d3/d5
	rts

;------------------------------------------------------------------------------
; TANH (single) = (e^x - e^-x)/(e^x + e^-x).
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
;------------------------------------------------------------------------------
fp_sech_single:
	bsr.w	fp_cosh_single

;------------------------------------------------------------------------------
; Single 1/x (second copy, for the hyperbolic pieces).
;------------------------------------------------------------------------------
fp_recip_single_2:
	move.l	#$80000000,d2
	moveq	#2,d3
	bra.w	fp_div_single

;------------------------------------------------------------------------------
; 1/SINH (single).
;------------------------------------------------------------------------------
fp_csch_single:
	bsr.w	fp_sinh_single
	bra.s	fp_recip_single_2

;------------------------------------------------------------------------------
; TANH (double).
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
;------------------------------------------------------------------------------
fp_coth_double:
	bsr.s	fp_tanh_double

;------------------------------------------------------------------------------
; Double 1/x (second copy).
;------------------------------------------------------------------------------
fp_recip_double_2:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bra.w	fp_div_double

;------------------------------------------------------------------------------
; 1/COSH (double).
;------------------------------------------------------------------------------
fp_sech_double:
	bsr.w	fp_cosh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; 1/SINH (double).
;------------------------------------------------------------------------------
fp_csch_double:
	bsr.w	fp_sinh_double
	bra.s	fp_recip_double_2

;------------------------------------------------------------------------------
; ARSINH (single) = LN(x + SQR(x^2+1)).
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
;------------------------------------------------------------------------------
fp_arcoth_single:
	move.l	#$80000000,d2
	moveq	#2,d3
	bsr.w	fp_div_single
	bra.w	fp_artanh_single

;------------------------------------------------------------------------------
; ARCOTH (double) = ARTANH(1/x).
;------------------------------------------------------------------------------
fp_arcoth_double:
	move.l	#$80000000,d2
	moveq	#0,d5
	moveq	#2,d3
	bsr.w	fp_div_double
	bra.s	fp_artanh_double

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
	bne.s	.l06cde
	addq.w	#2,d3
	move.l	(sp)+,d0
	move.w	(sp)+,d1
	bra.s	fp_pow_single_pos
.l06cde:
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
	bne.s	.l06d42
	cmp.l	d5,d4
	bne.s	.l06d42
	addq.w	#2,d3
	movem.l	(sp)+,d0-d1/d4
	bra.s	fp_pow_double_pos
.l06d42:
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
	bne.s	.l06d7c
	moveq	#2,d1
	rts
.l06d7c:
	moveq	#3,d1
	rts
	andi.w	#$fffe,d1                       ; ABS: clears the sign bit
	rts

;------------------------------------------------------------------------------
; RND(x) (single): x = 0 -> the last value ($b6/$ba(a5)); x = 1 -> a new value in 0..1; otherwise INT(RND*x).
;------------------------------------------------------------------------------
fp_rnd:
	tst.l	d0
	beq.s	.l06dac
	cmpi.l	#$80000000,d0
	bne.s	.l06d98
	cmpi.w	#$2,d1
	beq.s	fp_rnd_unit
.l06d98:
	move.w	d1,-(sp)
	move.l	d0,-(sp)
	bsr.s	fp_rnd_unit
	move.l	(sp)+,d2
	move.w	(sp)+,d3
	bsr.w	fp_mul_single
	bsr.w	fp_int_single
	bra.s	rnd_store_last
.l06dac:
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
	subi.w	#$30,d1
	move.l	#$c0923753,d2
	moveq	#4,d3                           ; scale of the XBIOS random number
	bsr.w	fp_mul_single
	move.l	d0,d2
	move.w	d1,d3
	bsr.w	fp_int_single
	bsr.w	fp_rsub_single

;------------------------------------------------------------------------------
; Stores d0/d1 as the last RND value ($b6/$ba(a5)).
;------------------------------------------------------------------------------
rnd_store_last:
	move.l	d0,rnd_last(a5)
	move.w	d1,$ba(a5)
	rts

;------------------------------------------------------------------------------
; FIX (double): truncates d0/d4/d1 towards zero.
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
	beq.s	.l06ecc
	bsr.w	cursor_toggle
.l06ecc:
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
	bsr.w	rt_wvbl
	move.b	$11(a3),$44c.w                  ; sshiftmd
	move.b	$44c.w,$ffff8260.w              ; sshiftmd, shift mode
	move.l	$12(a3),$44e.w                  ; _v_bas_ad
	move.b	$13(a3),$ffff8201.w             ; video base high
	move.b	$14(a3),$ffff8203.w             ; video base mid
	move.w	(sp)+,sr
	movem.l	(sp)+,d5-d6/a3/a5-a6
	rts

;------------------------------------------------------------------------------
; Waits for the next frame: VBL on (vblsem cleared), IPL 3, waits until the low word of _frclock ($468)
; changes, restores sr and vblsem.
;------------------------------------------------------------------------------
wait_vbl_frame:
	move.w	sr,-(sp)
	clr.w	$452.w                          ; vblsem
	move.w	$468.w,d0                       ; _frclock (low word)
	move.w	#$2300,sr
.l06f2e:
	cmp.w	$468.w,d0
	beq.s	.l06f2e
	move.w	(sp)+,sr
	addq.w	#1,$452.w                       ; vblsem
	rts

;------------------------------------------------------------------------------
; Moves the string heap ($8a(a5)..$60(a5)) by d4 bytes from address a4 on (for growing/shrinking memory
; below it), adjusting the descriptors that point into the moved part. Error 7 if there is no room.
;------------------------------------------------------------------------------
str_heap_shift:
	tst.l	d4
	bne.s	.l06f42
	rts
.l06f42:
	movem.l	d0-d2/a0-a2,-(sp)
	movea.l	strtemp_free(a5),a0
	suba.l	d4,a0
	cmpa.l	str_heap_ptr(a5),a0
	bcc.s	.l06f5e
	bsr.w	str_garbage_collect
	cmpa.l	str_heap_ptr(a5),a0
	bcs.w	err_out_of_memory
.l06f5e:
	movea.l	heap_ptr4(a5),a0
	movea.l	a0,a1
	moveq	#0,d0
	move.l	str_heap_ptr(a5),d1
	bra.s	.l06f84
.l06f6c:
	move.w	(a0)+,d0
	movea.l	(a0)+,a2
	cmpa.l	(a2),a0
	bne.s	.l06f82
	add.l	d4,(a2)
	cmpa.l	d1,a2
	bcc.s	.l06f82
	cmpa.l	a4,a2
	bcs.s	.l06f82
	add.l	d4,-$4(a0)
.l06f82:
	adda.l	d0,a0
.l06f84:
	cmpa.l	d1,a0
	bcs.s	.l06f6c
	add.l	d4,str_heap_ptr(a5)
	add.l	d4,heap_ptr4(a5)
	tst.l	d4
	bmi.s	.l06fca
	movea.l	d1,a0
	movea.l	d1,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l06fa4
	move.w	-(a0),-(a1)
.l06fa4:
	lsr.l	#1,d0
	bcc.s	.l06faa
	move.l	-(a0),-(a1)
.l06faa:
	lsr.l	#1,d0
	bcs.s	.l06fb6
	bra.s	.l06fba
.l06fb0:
	swap	d0
.l06fb2:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l06fb6:
	move.l	-(a0),-(a1)
	move.l	-(a0),-(a1)
.l06fba:
	dbra	d0,.l06fb2
	swap	d0
	dbra	d0,.l06fb0
	movem.l	(sp)+,d0-d2/a0-a2
	rts
.l06fca:
	movea.l	a4,a0
	movea.l	a4,a1
	adda.l	d4,a1
	move.l	d1,d0
	sub.l	a4,d0
	lsr.l	#2,d0
	bcc.s	.l06fda
	move.w	(a0)+,(a1)+
.l06fda:
	lsr.l	#1,d0
	bcc.s	.l06fe0
	move.l	(a0)+,(a1)+
.l06fe0:
	lsr.l	#1,d0
	bcs.s	.l06fec
	bra.s	.l06ff0
.l06fe6:
	swap	d0
.l06fe8:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l06fec:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
.l06ff0:
	dbra	d0,.l06fe8
	swap	d0
	dbra	d0,.l06fe6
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
.l07010:
	addq.l	#1,d0
	move.b	1(a2,d0.w),d2
	beq.s	.l0702a
	cmpi.b	#$2e,d2
	beq.s	.l0702a
	cmpi.b	#$45,d2
	beq.s	.l0702a
	cmpi.b	#$44,d2
	bne.s	.l07010
.l0702a:
	move.b	-$28(a3),d1
	tst.w	d0
	bne.s	.l0703a
	move.b	#$30,(a2)
	addq.l	#1,d0
	subq.w	#1,a2
.l0703a:
	move.w	d0,d6
	sub.w	d0,d1
	tst.b	-$24(a3)
	beq.s	.l07052
	subq.l	#1,d0
	divu.w	#$3,d0
	move.w	d0,d5
	swap	d0
	move.w	d0,d6
	sub.w	d5,d1
.l07052:
	tst.w	d1
	bmi.w	.l07130
	bne.s	.l07064
	tst.b	-$22(a3)
	beq.w	.l07130
	bra.s	.l07076
.l07064:
	move.w	d1,d0
	subq.w	#1,d0
.l07068:
	move.b	-$1e(a3,d0.w),d2
	move.b	-$23(a3),0(a3,d2.w)
	dbra	d0,.l07068
.l07076:
	move.w	#$20,d3
	move.b	-$22(a3),d2
	bne.s	.l07088
	move.b	-$1f(a3,d1.w),d2
	move.b	-$23(a3),d3
.l07088:
	move.b	using_sign_char(a5),0(a3,d2.w)
	addq.w	#1,a2
	cmpi.b	#$2d,using_sign_char(a5)
	beq.s	.l070a8
	move.b	d3,0(a3,d2.w)
	tst.b	-$21(a3)
	beq.s	.l070a8
	move.b	#$2b,0(a3,d2.w)
.l070a8:
	tst.b	-$24(a3)
	bne.s	.l070be
	clr.w	d5
	bra.s	.l070c8
.l070b2:
	move.b	-$1e(a3,d1.w),d2
	move.b	-$24(a3),0(a3,d2.w)
	addq.w	#1,d1
.l070be:
	move.b	-$1e(a3,d1.w),d2
	move.b	(a2)+,0(a3,d2.w)
	addq.w	#1,d1
.l070c8:
	dbra	d6,.l070be
	moveq	#2,d6
	dbra	d5,.l070b2
	tst.b	-$26(a3)
	beq.s	.l07106
	move.b	-$27(a3),d7
	cmpi.b	#$2e,(a2)+
	bne.s	.l070f2
.l070e2:
	move.b	(a2)+,d3
	beq.s	.l070f2
	cmpi.b	#$45,d3
	beq.s	.l070f2
	cmpi.b	#$44,d3
	bne.s	.l070f8
.l070f2:
	subq.l	#1,a2
	move.b	#$30,d3
.l070f8:
	move.b	-$1e(a3,d1.w),d2
	addq.w	#1,d1
	move.b	d3,0(a3,d2.w)
	dbra	d7,.l070e2
.l07106:
	move.b	-$25(a3),d3
	beq.s	.l07158
.l0710c:
	move.b	(a2)+,d0
	cmpi.b	#$45,d0
	beq.s	.l0711a
	cmpi.b	#$44,d0
	bne.s	.l0710c
.l0711a:
	subq.l	#1,a2
	move.b	(a2)+,0(a3,d3.w)
	move.b	-$20(a3),d2
	subq.w	#1,d2
	move.l	a2,d7
.l07128:
	tst.b	(a2)+
	dbeq	d2,.l07128
	beq.s	.l07146
.l07130:
	clr.w	d0
	move.b	-$1e(a3),d0
	move.b	#$25,0(a3,d0.w)
	rts
.l0713e:
	addq.w	#1,d3
	move.b	#$20,0(a3,d3.w)
.l07146:
	dbra	d2,.l0713e
	movea.l	d7,a2
.l0714c:
	addq.w	#1,d3
	move.b	(a2)+,d0
	beq.s	.l07158
	move.b	d0,0(a3,d3.w)
	bra.s	.l0714c
.l07158:
	rts

;------------------------------------------------------------------------------
; PRINT USING: analyses the format string d0/d1 into the descriptor bytes below fmt_buf $84e(a5) (digits
; before/after the point, separators, sign, fill char, ^^^^ exponent); sets $84c(a5). Error 2 on a bad format.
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
.l0718a:
	addq.w	#1,d0
.l0718c:
	bsr.w	using_next_format_char
	bcc.s	.l071ba
	cmpi.b	#$5f,d1
	beq.s	.l0718a
	cmpi.b	#$23,d1
	bne.s	.l071a2
	move.b	d2,-$1e(a3)
.l071a2:
	cmpi.b	#$2c,d1
	bne.s	.l071ae
	addi.w	#$100,d4
	move.b	d2,d4
.l071ae:
	cmp.b	d5,d1
	bne.s	.l0718c
	addi.w	#$100,d3
	move.b	d2,d3
	bra.s	.l0718c
.l071ba:
	subq.w	#1,d2
	move.w	d2,fmt_len(a5)
	addq.w	#1,d2
	tst.w	d3
	beq.s	.l071e2
	tst.w	d4
	beq.s	.l071ea
	cmp.b	d3,d4
	bcs.s	.l071d2
	move.w	d4,d3
	swap	d5
.l071d2:
	move.b	d5,-$1f(a3)
	swap	d5
	move.b	d5,-$24(a3)
	move.b	d3,-$26(a3)
	bra.s	.l071fe
.l071e2:
	tst.w	d4
	beq.s	.l071fe
	move.w	d4,d3
	swap	d5
.l071ea:
	cmpi.w	#$200,d3
	bcc.s	.l071fa
	move.b	d3,-$26(a3)
	move.b	d5,-$1f(a3)
	bra.s	.l071fe
.l071fa:
	move.b	d5,-$24(a3)
.l071fe:
	moveq	#-2,d0
	moveq	#0,d2
	moveq	#0,d4
.l07204:
	addq.w	#1,d0
.l07206:
	bsr.w	using_next_format_char
	bcc.w	.l072fe
.l0720e:
	cmpi.b	#$5e,d1
	bne.s	.l0722e
	addq.b	#1,-$20(a3)
	cmpi.b	#$5e,-$1(a1,d0.w)
	beq.s	.l07206
	tst.b	-$25(a3)
	bne.w	err_syntax
	move.b	d2,-$25(a3)
	bra.s	.l07206
.l0722e:
	cmpi.b	#$5f,d1
	bne.s	.l0723c
	move.b	1(a1,d0.w),0(a3,d2.w)
	bra.s	.l07204
.l0723c:
	cmpi.b	#$2a,d1
	bne.s	.l0726e
	tst.b	-$26(a3)
	beq.s	.l07250
	cmp.b	-$26(a3),d2
	bcc.w	err_syntax
.l07250:
	addq.b	#2,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	bsr.w	using_next_format_char
	bcc.w	err_syntax
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	move.b	d1,-$23(a3)
	bra.s	.l07206
.l0726e:
	cmpi.b	#$2d,d1
	beq.s	.l07280
	cmpi.b	#$2b,d1
	bne.s	.l072c0
	move.b	#$1,-$21(a3)
.l07280:
	move.b	d2,-$22(a3)
	tst.b	-$28(a3)
	bne.w	.l07206
	tst.b	-$27(a3)
	bpl.w	.l07206
	bsr.s	using_next_format_char
	bcc.w	err_syntax
	cmpi.b	#$23,d1
	beq.s	.l072a8
	cmpi.b	#$2a,d1
	bne.w	.l0720e
.l072a8:
	clr.b	-$22(a3)
	addi.b	#$1,-$28(a3)
	move.b	d2,-$1e(a3,d4.w)
	subq.b	#1,-$1e(a3,d4.w)
	addq.w	#1,d4
	bra.w	.l0720e
.l072c0:
	cmpi.b	#$23,d1
	bne.s	.l072e8
.l072c6:
	move.b	d2,-$1e(a3,d4.w)
	addq.w	#1,d4
	tst.b	-$26(a3)
	beq.s	.l072e0
	cmp.b	-$26(a3),d2
	bcs.s	.l072e0
	addq.b	#1,-$27(a3)
	bra.w	.l07206
.l072e0:
	addq.b	#1,-$28(a3)
	bra.w	.l07206
.l072e8:
	cmp.b	-$24(a3),d1
	beq.s	.l072c6
	cmp.b	-$1f(a3),d1
	bne.w	.l07206
	cmp.b	-$26(a3),d2
	beq.w	.l07206
.l072fe:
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
	bne.s	.l07338
	add.l	d3,d3
.l07338:
	add.l	(sp)+,d3
	add.l	d3,d3
	move.l	(sp)+,d2
	rts

;------------------------------------------------------------------------------
; MAT: swaps rows d4 and d5 of the matrix at a3 (all $92(a5) columns); toggles the sign flag $33a(a5).
;------------------------------------------------------------------------------
mat_swap_rows:
	movem.l	d0-d6/a4,-(sp)
	moveq	#0,d4
.l07346:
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
	bne.s	.l07380
	move.l	6(a3,d3.l),d6
	move.l	6(a3,a4.l),6(a3,d3.l)
	move.l	d6,6(a3,a4.l)
.l07380:
	addq.w	#1,d4
	cmp.w	det_dim(a5),d4
	bcs.s	.l07346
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
.l073ac:
	move.w	mat_pivot(a5),d4
	move.w	d4,d0
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	bne.s	.l073f2
.l073bc:
	addq.w	#1,d0
	cmp.w	det_dim(a5),d0
	bcs.s	.l073d0
	tst.b	mat_inv_flag(a5)
	bne.w	err_matrix_not_regular
	bra.w	fp_zero_double
.l073d0:
	bsr.w	mat_elem_offset
	tst.l	2(a3,d3.l)
	beq.s	.l073bc
	move.w	d4,d5
	bsr.w	mat_swap_rows
	tst.b	mat_inv_flag(a5)
	beq.s	.l073f2
	move.l	a3,-(sp)
	movea.l	mat_inverse_ptr(a5),a3
	bsr.w	mat_swap_rows
	movea.l	(sp)+,a3
.l073f2:
	move.w	mat_row(a5),d0
.l073f6:
	move.w	mat_pivot(a5),d4
	cmp.w	d0,d4
	bne.s	.l0740a
	addq.w	#1,d0
	move.w	d0,mat_row(a5)
	cmp.w	det_dim(a5),d0
	bcc.s	.l0745a
.l0740a:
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
	beq.s	.l0744c
	move.l	a3,-(sp)
	movea.l	mat_inverse_ptr(a5),a3
	bsr.w	mat_row_subtract
	movea.l	(sp)+,a3
.l0744c:
	addq.w	#1,mat_row(a5)
	move.w	mat_row(a5),d0
	cmp.w	det_dim(a5),d0
	bcs.s	.l073f6
.l0745a:
	addq.w	#1,mat_pivot(a5)
	clr.w	mat_row(a5)
	move.w	mat_pivot(a5),d4
	cmp.w	det_dim(a5),d4
	bcs.w	.l073ac
	clr.w	mat_pivot(a5)
	clr.w	mat_row(a5)
	clr.w	d0
	clr.w	d4
	tst.b	mat_inv_flag(a5)
	bne.w	mat_normalize_inverse_rows
	bsr.s	mat_load_elem
.l07484:
	movem.l	d0-d1/d4,-(sp)
	addq.w	#1,mat_pivot(a5)
	move.w	mat_pivot(a5),d4
	move.w	d4,d0
	cmp.w	det_dim(a5),d0
	bcc.s	.l074b0
	bsr.w	mat_elem_offset
	move.l	2(a3,d3.l),d2
	move.l	6(a3,d3.l),d5
	move.w	0(a3,d3.l),d3
	movem.l	(sp)+,d0-d1/d4
	bsr.s	mat_fp_mul
	bra.s	.l07484
.l074b0:
	movem.l	(sp)+,d0-d1/d4
	tst.b	mat_det_negate(a5)
	beq.s	.l074be
	eori.w	#$1,d1
.l074be:
	clr.w	d6
	move.b	det_type(a5),d6
	rts

;------------------------------------------------------------------------------
; Multiplies single or double by $338(a5).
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
;------------------------------------------------------------------------------
mat_fp_add:
	tst.b	det_type(a5)
	bne.w	fp_add_single
	bra.w	fp_add_double

;------------------------------------------------------------------------------
; Loads element (d4, d0) of the matrix at a3 into d0/d4/d1 (offset in d3).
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
.l0751a:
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
	bcs.s	.l0751a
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
;------------------------------------------------------------------------------
mat_row_scale:
	movem.l	d0-d1/d4,-(sp)
	clr.w	mat_col(a5)
	move.w	mat_col(a5),d4
.l075a6:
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
	bcs.s	.l075a6
	adda.w	#$c,sp
	rts

;------------------------------------------------------------------------------
; Stores d0/d4/d1 as the element at offset a4 of the matrix at a3.
;------------------------------------------------------------------------------
mat_store_elem:
	move.w	d1,0(a3,a4.l)
	move.l	d0,2(a3,a4.l)
	tst.b	det_type(a5)
	bne.s	.l075e4
	move.l	d4,6(a3,a4.l)
.l075e4:
	rts

;------------------------------------------------------------------------------
; ERROR 47: Matrix not regular.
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
	bcs.s	.l07612
	bsr.w	str_garbage_collect
	move.l	strtemp_free(a5),d1
	sub.l	str_heap_ptr(a5),d1
	cmp.l	d1,d0
	bcs.s	.l07612
	bra.s	err_out_of_memory
.l07612:
	movea.l	str_heap_ptr(a5),a0
	subq.l	#6,a3
	lsr.l	#1,d0
.l0761a:
	move.w	(a3)+,(a0)+
	subq.l	#1,d0
	bne.s	.l0761a
	movea.l	str_heap_ptr(a5),a3
	addq.l	#6,a3
	rts

;------------------------------------------------------------------------------
; TOS error: ERROR 57 ("TOS error #nn") with the negated GEMDOS code in the high byte.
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
;------------------------------------------------------------------------------
err_overflow:
	moveq	#6,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 44: Out of memory or odd MALLOCation.
;------------------------------------------------------------------------------
err_malloc:
	moveq	#44,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 7: Out of memory (resets sp from $7c(a5) first).
;------------------------------------------------------------------------------
err_out_of_memory:
	movea.l	stack_top(a5),sp
	moveq	#7,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 56: File not open.
;------------------------------------------------------------------------------
err_file_not_open:
	moveq	#56,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 54: Bad file mode.
;------------------------------------------------------------------------------
err_bad_file_mode:
	moveq	#54,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 61: Disk full.
;------------------------------------------------------------------------------
err_disk_full:
	moveq	#61,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 5: Illegal function call (d0 = 5, raise_error).
;------------------------------------------------------------------------------
err_illegal_function_call_2:
	moveq	#5,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 11: Division by zero.
;------------------------------------------------------------------------------
err_division_by_zero:
	moveq	#11,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 15: String too long.
;------------------------------------------------------------------------------
err_string_too_long:
	moveq	#15,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 55: File already open.
;------------------------------------------------------------------------------
err_file_already_open:
	moveq	#55,d0
	bra.s	raise_error

;------------------------------------------------------------------------------
; ERROR 2: Syntax error (bad PRINT USING format).
;------------------------------------------------------------------------------
err_syntax:
	moveq	#2,d0

;------------------------------------------------------------------------------
; Raises ERROR d0 (rt_error_n).
;------------------------------------------------------------------------------
raise_error:
	bra.w	rt_error

; Exception handlers: 8 word offsets ($10..$2c, misread as ori.b) to stubs moveq #34..#41,d0 / bra raise_error
; (bus error, address error, illegal, zero divide, CHK, TRAPV, privilege, trace).
exception_error_stubs:
	dc.w	$0010,$0014,$0018,$001c,$0020,$0024,$0028,$002c
	dc.w	$7022,$60e8,$7023,$60e4,$7024,$60e0,$7025,$60dc
	dc.w	$7026,$60d8,$7027,$60d4,$7028,$60d0,$7029,$60cc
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
	dc.b	$05

;------------------------------------------------------------------------------
; Inverts the text cursor cell (8 or 16 lines, all planes) when the cursor is enabled ($b(a3)); flips the
; cursor-drawn flag $1029(a5).
;------------------------------------------------------------------------------
cursor_toggle:
	tst.b	$b(a3)
	beq.s	.l09210
	lea	a5_base(pc),a0
	lea	$128d(a0),a0
	not.b	(a0)
	move.w	d0,-(sp)
	move.l	a6,-(sp)
	bsr.w	cursor_screen_addr
	movea.l	(sp)+,a6
	move.w	(sp)+,d0
	moveq	#7,d1
	subq.w	#1,d2
	bmi.s	.l09222
	beq.s	.l09212
	moveq	#80,d2
.l09204:
	not.b	(a0)
	adda.w	d2,a0
	not.b	(a0)
	adda.w	d2,a0
	dbra	d1,.l09204
.l09210:
	rts
.l09212:
	not.b	(a0)
	not.b	2(a0)
	adda.w	#$a0,a0
	dbra	d1,.l09212
	rts
.l09222:
	not.b	(a0)
	not.b	2(a0)
	not.b	4(a0)
	not.b	6(a0)
	adda.w	#$a0,a0
	dbra	d1,.l09222
	rts

;------------------------------------------------------------------------------
; Output to a channel opened on a device: "P" printer, "V" RS232 (aux), "M" MIDI, "C" console, else device 4;
; BIOS Bconout.
;------------------------------------------------------------------------------
output_to_device_channel:
	move.b	3(a3),d1
	cmpi.b	#$50,d1
	beq.s	.l0925c
	cmpi.b	#$56,d1
	beq.s	.l09260
	cmpi.b	#$43,d1
	beq.w	screen_output_char
	cmpi.b	#$4d,d1
	beq.s	.l09264
	moveq	#4,d1
	bra.s	.l0925e
.l0925c:
	moveq	#0,d1
.l0925e:
	bra.s	.l09262
.l09260:
	moveq	#1,d1
.l09262:
	bra.s	.l09266
.l09264:
	moveq	#3,d1
.l09266:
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
	bmi.w	.l09312
	subq.w	#1,d1
	lea	chan_column(a5),a0
	adda.w	d1,a0
	moveq	#-1,d2
	moveq	#1,d3
	cmpi.b	#$20,d0
	bcc.s	.l092ac
	moveq	#-8,d2
	moveq	#8,d3
	cmpi.b	#$9,d0
	beq.s	.l092ac
	moveq	#0,d2
	moveq	#0,d3
	cmpi.b	#$d,d0
	beq.s	.l092ac
	moveq	#-1,d2
	cmpi.b	#$8,d0
	bne.s	.l092ac
	tst.b	(a0)
	sne	d3
.l092ac:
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
	bne.s	.l092f8
	move.l	a4,-(sp)
	move.l	d1,-(sp)
	move.w	(a3),-(sp)
	move.w	#$40,-(sp)
	bsr.w	gemdos_write_checked
	adda.w	#$c,sp
	clr.w	d1
.l092f8:
	move.w	d1,$e(a3)
	movem.l	(sp)+,d0-d7/a0-a6
	rts
.l09302:
	subq.w	#1,(a0)
	bcc.s	bios_bconout_char
	clr.w	(a0)
	bra.s	bios_bconout_char
.l0930a:
	addq.w	#8,(a0)
	andi.w	#$fff8,(a0)
	bra.s	bios_bconout_char
.l09312:
	andi.w	#$ff,d0
	lea	lpos(a5),a0
	cmpi.b	#$7f,d0
	beq.s	.l09302
	addq.w	#1,(a0)
	cmpi.b	#$20,d0
	bcc.s	printer_translate_char
	subq.w	#1,(a0)
	cmpi.b	#$8,d0
	beq.s	.l09302
	cmpi.b	#$9,d0
	beq.s	.l0930a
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
	bne.s	.l09354
	bsr.w	check_events_stub
.l09354:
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
.l09368:
	cmp.b	(a3)+,d0
	dbeq	d1,.l09368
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
	beq.s	.l09464
	sf	output_paused(a5)
	bra.s	.l09472
.l09464:
	tst.b	key_event_pending(a5)
	beq.s	.l09472
	move.w	d0,-(sp)
	bsr.w	poll_keyboard_stub
	move.w	(sp)+,d0
.l09472:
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
	beq.s	.l094a6
	bsr.w	cursor_toggle
.l094a6:
	clr.w	4(a5)
	pea	console_put_done(pc)
	tst.b	d4
	bne.w	console_esc_state

;------------------------------------------------------------------------------
; Control characters: CR, LF, ESC, ^A literal, ^B insert, ^C delete, ^D/^E window corners, BEL, BS, TAB.
;------------------------------------------------------------------------------
console_control_char:
	cmpi.b	#$20,d0
	bcc.s	.l0950e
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
.l0950e:
	cmpi.b	#$5e,d0
	bne.w	console_draw_char
	lea	a5_base(pc),a0
	cmpi.w	#$3,$2f6(a0)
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
	dc.w	$286d,$12be,$7200,$2a41,$1200,$2078,$04a8,$4e90
	dc.w	$4cdf,$7fff,$4e75

; Dead key accent table (count, then result/base pairs): acute.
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
.l09616:
	move.b	(a0)+,d2
	cmp.b	(a0)+,d0
	dbeq	d1,.l09616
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
	beq.s	.l096c6
	addq.w	#1,d6
	adda.w	#$50,a4
	rts
.l096c6:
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
	bmi.s	.l096f8
	clr.b	d4
	tst.w	d4
	bpl.s	vt52_rts
	bsr.w	console_cr
	bra.w	console_lf
.l096f8:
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
	beq.s	.l0971a
	subq.w	#1,d5
	subq.l	#1,a4
	tst.w	d5
	bne.s	vt52_rts
.l0971a:
	tst.l	d4
	bpl.s	vt52_rts
	tst.w	d6
	beq.s	vt52_rts
	cmpi.b	#$7c,(a4)
	bne.s	vt52_rts
	lea	1(a4),a0
	moveq	#32,d0
	move.w	d3,d1
	bra.s	.l09734
.l09732:
	or.b	(a0)+,d0
.l09734:
	dbra	d1,.l09732
	cmpi.b	#$20,d0
	bne.s	.l09742
	bsr.w	vt52_delete_line
.l09742:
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
	bra.s	.l09756
.l09752:
	bsr.w	vt52_cursor_up
.l09756:
	bsr.s	vt52_clear_to_eol
	tst.w	d6
	bne.s	.l09752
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
	bne.s	.l0977a
	moveq	#39,d0
.l0977a:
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
	bra.s	.l097c0
.l097ba:
	bsr.s	vt52_clear_to_eol
	bsr.w	vt52_cursor_up
.l097c0:
	cmp.w	(sp),d6
	bne.s	.l097ba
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
	bmi.w	.l098a2
	beq.s	.l09848
	move.w	#$f,d3
.l09802:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l0980e
	move.b	d4,(a1)+
.l0980e:
	lsr.w	#1,d2
	bcc.s	.l09814
	move.w	d4,(a1)+
.l09814:
	lsr.w	#1,d2
	bcc.s	.l0981a
	move.l	d4,(a1)+
.l0981a:
	lsr.w	#1,d2
	bcc.s	.l09828
	bra.s	.l09824
.l09820:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09824:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09828:
	dbra	d2,.l09820
	btst	#$0,d0
	beq.s	.l09834
	move.b	d4,(a1)+
.l09834:
	adda.w	#$50,a0
	dbra	d3,.l09802
	swap	d3
	move.l	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
	rts
.l09848:
	move.w	#$7,d3
	swap	d4
	lsr.w	#1,d7
	subx.w	d4,d4
.l09852:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l09866
	swap	d4
	move.b	d4,(a1)+
	swap	d4
	addq.l	#1,a1
	move.b	d4,(a1)+
.l09866:
	lsr.w	#1,d2
	bcc.s	.l0986c
	move.l	d4,(a1)+
.l0986c:
	lsr.w	#1,d2
	bcs.s	.l09876
	bra.s	.l0987a
.l09872:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l09876:
	move.l	d4,(a1)+
	move.l	d4,(a1)+
.l0987a:
	dbra	d2,.l09872
	btst	#$0,d0
	beq.s	.l0988e
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
.l0988e:
	adda.w	#$a0,a0
	dbra	d3,.l09852
	swap	d3
	move.l	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
	rts
.l098a2:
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
.l098ba:
	move.w	d0,d2
	lsr.w	#1,d2
	movea.l	a0,a1
	tst.b	d1
	beq.s	.l098da
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
	swap	d5
	move.b	d5,4(a1)
	swap	d5
	addq.l	#6,a1
	move.b	d5,(a1)+
.l098da:
	lsr.w	#1,d2
	bcs.s	.l098e4
	bra.s	.l098e8
.l098e0:
	move.l	d4,(a1)+
	move.l	d5,(a1)+
.l098e4:
	move.l	d4,(a1)+
	move.l	d5,(a1)+
.l098e8:
	dbra	d2,.l098e0
	btst	#$0,d0
	beq.s	.l09908
	swap	d4
	move.b	d4,(a1)
	swap	d4
	move.b	d4,2(a1)
	swap	d5
	move.b	d5,4(a1)
	swap	d5
	move.b	d5,6(a1)
.l09908:
	adda.w	#$a0,a0
	dbra	d3,.l098ba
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
.l09928:
	move.b	d0,(a0)+
	dbra	d1,.l09928
	cmp.w	d6,d7
	beq.s	console_rts_2
	move.l	a4,-(sp)
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.w	vt52_cursor_down
.l0993c:
	suba.w	d5,a4
	clr.w	d5
	cmpi.b	#$7c,(a4)
	bne.s	.l0994c
	bsr.w	vt52_delete_line
	bra.s	.l0993c
.l0994c:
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
	bra.s	.l09974
.l09970:
	adda.w	#$50,a1
.l09974:
	dbra	d1,.l09970
	lea	-$50(a1),a0
	bra.s	.l0998c
.l0997e:
	move.b	(a2)+,(a6)+
	dbra	d1,.l0997e
	suba.w	#$50,a0
	suba.w	#$50,a1
.l0998c:
	movea.l	a0,a2
	movea.l	a1,a6
	move.w	d3,d1
	dbra	d2,.l0997e
	move.l	d4,-(sp)
	moveq	#0,d4
	bsr.w	vt52_clear_to_eol
	moveq	#32,d0
	move.w	d3,d1
	movea.l	a4,a0
.l099a4:
	move.b	d0,(a0)+
	dbra	d1,.l099a4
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
.l099d4:
	adda.w	#$500,a0
	dbra	d3,.l099d4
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
.l099f4:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09a04
	move.b	(a2)+,(a6)+
.l09a04:
	lsr.w	#2,d2
	bcc.s	.l09a0a
	move.w	(a2)+,(a6)+
.l09a0a:
	lsr.w	#1,d2
	bcc.s	.l09a10
	move.l	(a2)+,(a6)+
.l09a10:
	lsr.w	#1,d2
	bcc.s	.l09a1e
	bra.s	.l09a1a
.l09a16:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09a1a:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09a1e:
	dbra	d2,.l09a16
	btst	#$0,d0
	beq.s	.l09a2a
	move.b	(a2)+,(a6)+
.l09a2a:
	dbra	d3,.l099f4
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
.l09a3c:
	move.w	#$7,d3
.l09a40:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09a56
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09a56:
	lsr.w	#2,d2
	bcc.s	.l09a5c
	move.l	(a2)+,(a6)+
.l09a5c:
	lsr.w	#1,d2
	bcc.s	.l09a6a
	bra.s	.l09a66
.l09a62:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09a66:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09a6a:
	dbra	d2,.l09a62
	btst	#$0,d0
	beq.s	.l09a7c
	move.b	(a2)+,(a6)+
	addq.l	#1,a2
	addq.l	#1,a6
	move.b	(a2)+,(a6)+
.l09a7c:
	dbra	d3,.l09a40
	dbra	d5,.l09a3c
	swap	d5
	swap	d6
	swap	d3
	rts

;------------------------------------------------------------------------------
; Line copy loop for low resolution.
;------------------------------------------------------------------------------
scroll_copy_low:
	add.w	d6,d6
.l09a8e:
	move.w	#$7,d3
.l09a92:
	move.w	d0,d2
	adda.w	d6,a0
	adda.w	d6,a1
	movea.l	a0,a2
	movea.l	a1,a6
	tst.b	d1
	beq.s	.l09ab4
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
.l09ab4:
	lsr.w	#2,d2
	bcc.s	.l09ac2
	bra.s	.l09abe
.l09aba:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09abe:
	move.l	(a2)+,(a6)+
	move.l	(a2)+,(a6)+
.l09ac2:
	dbra	d2,.l09aba
	btst	#$0,d0
	beq.s	.l09ae0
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
.l09ae0:
	dbra	d3,.l09a92
	dbra	d5,.l09a8e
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
	bra.s	.l09b1a
.l09b0c:
	move.b	(a2)+,(a6)+
	dbra	d1,.l09b0c
	adda.w	#$50,a0
	adda.w	#$50,a1
.l09b1a:
	movea.l	a0,a2
	movea.l	a1,a6
	move.w	d3,d1
	dbra	d2,.l09b0c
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
.l09b42:
	cmp.w	d6,d7
	beq.s	.l09b4c
	bsr.w	vt52_cursor_down
	bra.s	.l09b42
.l09b4c:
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
.l09bb8:
	tst.w	d6
	beq.s	.l09bc4
	bsr.w	vt52_cursor_up
	bsr.s	vt52_clear_line
	bra.s	.l09bb8
.l09bc4:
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
	bmi.s	.l09c16
	move.w	d3,-(sp)
	suba.w	d5,a4
	move.w	d5,d3
	clr.w	d5
	bsr.w	vt52_clear_to_eol
	move.w	d3,d5
	adda.w	d5,a4
	move.w	(sp)+,d3
	rts
.l09c16:
	move.w	d5,-(sp)
	move.w	d6,-(sp)
	bsr.w	console_cr
.l09c1e:
	cmp.w	(sp),d6
	beq.s	.l09c2a
	bsr.w	vt52_delete_line
	subq.w	#1,(sp)
	bra.s	.l09c1e
.l09c2a:
	addq.l	#2,sp
	move.w	(sp)+,d5
	move.l	d4,-(sp)
	move.w	d5,d4
.l09c32:
	move.b	#$20,(a4)+
	dbra	d4,.l09c32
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
	bpl.s	.l09c76
	tst.w	d6
	bne.s	.l09c74
	tst.w	d5
	bne.s	.l09c74
	cmpi.b	#$7c,d0
	bne.s	.l09c74
	moveq	#63,d0
.l09c74:
	move.b	d0,(a4)
.l09c76:
	lea	8(a3),a6
	swap	d3
	swap	d7
	move.b	(a6)+,d3
	move.b	(a6)+,d7
	tst.w	(a6)+
	bpl.s	.l09c8c
	move.b	d3,d2
	move.b	d7,d3
	move.b	d2,d7
.l09c8c:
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
	bmi.w	.l09d88
	beq.s	.l09cf4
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
.l09cd0:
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
	dbra	d6,.l09cd0
	swap	d3
	swap	d6
	swap	d7
	bra.s	.l09d4e
.l09cf4:
	add.w	d6,d6
	bclr	#$1,d6
	beq.s	.l09cfe
	addq.w	#1,d6
.l09cfe:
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
.l09d2a:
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
	dbra	d6,.l09d2a
	swap	d3
	move.w	(sp)+,d4
	swap	d5
	swap	d6
	swap	d7
.l09d4e:
	move.w	(sp)+,d0
	btst	#$17,d4
	beq.w	vt52_cursor_right
	cmpi.b	#$5e,d0
	bcs.w	vt52_cursor_right
	beq.s	.l09d82
	cmpi.b	#$60,d0
	beq.s	.l09d82
	cmpi.b	#$7e,d0
	bcs.w	vt52_cursor_right
	beq.s	.l09d82
	cmpi.b	#$b9,d0
	bcs.w	vt52_cursor_right
	cmpi.b	#$bb,d0
	bcc.w	vt52_cursor_right
.l09d82:
	move.b	d0,$f(a3)
	rts
.l09d88:
	asl.w	#2,d6
	bclr	#$2,d6
	beq.s	.l09d92
	addq.w	#1,d6
.l09d92:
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
.l09dd2:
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
	dbra	d7,.l09dd2
	swap	d3
	move.l	(sp)+,d4
	move.w	d6,d5
	swap	d6
	swap	d7
	bra.w	.l09d4e

;------------------------------------------------------------------------------
; CR: cursor to column 0 (to the first line of a logical line).
;------------------------------------------------------------------------------
console_cr:
	suba.w	d5,a4
	clr.w	d5
	tst.l	d4
	bpl.s	console_rts_4
.l09e04:
	cmpi.b	#$7c,(a4)
	bne.s	console_rts_4
	bsr.w	vt52_cursor_up
	bra.s	.l09e04

;------------------------------------------------------------------------------
; LF: cursor down (past the continuation lines in logical line mode).
;------------------------------------------------------------------------------
console_lf:
	tst.l	d4
	bpl.w	vt52_cursor_down
.l09e16:
	bsr.w	vt52_cursor_down
	move.w	d5,d0
	neg.w	d0
	cmpi.b	#$7c,0(a4,d0.w)
	beq.s	.l09e16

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
.l09e50:
	move.w	d2,d0
	move.b	(a4),d2
	move.w	d2,-(sp)
	addq.w	#1,d3
	bsr.w	console_draw_char
	subq.w	#1,d3
	move.w	(sp)+,d2
	cmp.w	d5,d3
	bcc.s	.l09e50
	cmp.w	d7,d6
	beq.s	.l09e96
	move.w	d2,-(sp)
	bsr.w	vt52_cursor_down
	suba.w	d5,a4
	moveq	#1,d5
	move.w	(sp)+,d2
	cmpi.b	#$7c,(a4)+
	beq.s	.l09e50
	clr.w	d5
	subq.l	#1,a4
	cmpi.b	#$20,d2
	beq.s	.l09e96
	move.w	d2,-(sp)
	bsr.w	vt52_insert_line
	moveq	#124,d0
	bsr.w	console_draw_char
	move.w	(sp)+,d0
	bsr.w	console_draw_char
.l09e96:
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
	bra.s	.l09ef4
.l09ee8:
	clr.w	d0
	move.b	1(a4),d0
	or.b	d0,(sp)
	bsr.w	console_draw_char
.l09ef4:
	cmp.w	d3,d5
	bne.s	.l09ee8
	cmp.w	d6,d7
	beq.s	.l09f18
	move.w	d5,d0
	neg.w	d0
	lea	$50(a4,d0.w),a0
	cmpi.b	#$7c,(a0)+
	bne.s	.l09f18
	clr.w	d0
	move.b	(a0),d0
	bsr.w	console_draw_char
	move.w	#$20,(sp)
	bra.s	.l09ee8
.l09f18:
	moveq	#32,d0
	addq.w	#1,d3
	bsr.w	console_draw_char
	subq.w	#1,d3
	cmpi.b	#$20,(sp)+
	bne.s	.l09f30
	cmp.w	(sp),d6
	beq.s	.l09f30
	bsr.w	vt52_delete_line
.l09f30:
	move.w	(sp)+,d6
	move.w	(sp)+,d5
	movea.l	(sp)+,a4
	move.l	(sp)+,d4
	rts

;------------------------------------------------------------------------------
; BIOS Bconout(2, 7): rings the bell.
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
	bpl.s	.l09f68
	movea.l	a4,a0
	suba.w	d5,a0
	cmpi.b	#$7c,(a0)
	beq.s	.l09f6c
.l09f68:
	tst.w	d5
	beq.s	console_rts_6
.l09f6c:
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
.l09f88:
	move.w	d0,-(sp)
	bsr.w	vt52_cursor_right
	move.w	(sp)+,d0
	dbra	d0,.l09f88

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
	beq.s	.l0a014
	addq.w	#1,d6
.l0a014:
	add.w	d6,d1
	swap	d6
	adda.w	d1,a0
	rts
	dc.w	$0000

text_end:

	end
