; BASLIB.REQ  -  CUTLIB's table of the Omikron BASIC runtime library
;
; Devpac source, disassembled by Darren Birks, 1 December 2026.  Assembled, it gives BASLIB.REQ byte for byte:
;
;     vasmm68k_mot -devpac -m68000 -Fbin -o BASLIB.REQ BASLIB_REQ.S
;
; CUTLIB (the linker) reads it to keep only the parts of BASLIB_3 that a program needs: for each piece of BASLIB_3, the pieces it needs, ending with $ffff.  Pieces 0 to
; $141 are the routines of the jump table (piece i is the entry at $1380+4*i(a5)); the others are
; parts they share.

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
	dc.w	$015a,$0143,$ffff		; rt_asc: needs mod_15a, mod_143
	dc.w	$015a,$0143,$ffff		; rt_data: needs mod_15a, mod_143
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
	dc.w	$0043,$0071,$0005,$ffff		; rt_print_using_end: needs rt_input_long, rt_inkey, rt_double_to_long
	dc.w	$0179,$017a,$017b,$0165,$ffff	; rt_input_long: needs mod_179, mod_17a, mod_17b, mod_165
	dc.w	$ffff				; rt_input_double
	dc.w	$017b,$0032,$0044,$ffff		; rt_input_item: needs mod_17b, rt_long_mod, rt_input_double
	dc.w	$ffff				; rt_input_end
	dc.w	$0042,$0005,$ffff		; rt_input_using: needs rt_print_using_end, rt_double_to_long
	dc.w	$ffff				; rt_line_input
	dc.w	$0173,$0180,$0181,$0001,$0154,$00c2,$0182,$014f,$0183,$004a,$ffff ; rt_input_single: needs mod_173, mod_180, mod_181, rt_event_hook_template, mod_154, rt_mouseon, mod_182, mod_14f, mod_183, rt_close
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
	dc.w	$0143,$ffff			; rt_bitblt_convert: needs mod_143
	dc.w	$0143,$ffff			; rt_bitblt_screen_to_screen: needs mod_143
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
	dc.w	$ffff				; rt_string_fill
	dc.w	$0072,$ffff			; rt_instr: needs rt_chr
	dc.w	$0179,$00ea,$ffff		; rt_point: needs mod_179, rt_mode_date
	dc.w	$0180,$0181,$0183,$0001,$0154,$0002,$ffff ; rt_space: needs mod_180, mod_181, mod_183, rt_event_hook_template, mod_154, rt_between_statements
	dc.w	$018d,$ffff			; rt_tab: needs mod_18d
	dc.w	$018e,$ffff			; rt_run_file: needs mod_18e
	dc.w	$018f,$ffff			; rt_exp_double: needs mod_18f
	dc.w	$0190,$ffff			; rt_exp_single: needs mod_190
	dc.w	$0191,$ffff			; rt_ln_double: needs mod_191
	dc.w	$0192,$ffff			; rt_ln_single: needs mod_192
	dc.w	$0193,$ffff			; rt_log_double: needs mod_193
	dc.w	$0194,$ffff			; rt_log_single: needs mod_194
	dc.w	$ffff				; rt_sqr_double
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
	dc.w	$ffff				; rt_next_double
	dc.w	$ffff				; rt_next_single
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
	dc.w	$ffff				; rt_cosec_single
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
	dc.w	$0187,$0143,$ffff		; rt_bload: needs mod_187, mod_143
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
	dc.w	$0149,$0153,$ffff		; rt_on_help_gosub: needs mod_149, mod_153
	dc.w	$0147,$016d,$0004,$ffff		; rt_on_key_gosub: needs mod_147, mod_16d, rt_end
	dc.w	$0187,$0188,$00e5,$ffff		; rt_on_mousebut_gosub: needs mod_187, mod_188, rt_mat_scalar_mul
	dc.w	$0187,$01c9,$ffff		; rt_on_timer_gosub: needs mod_187, mod_1c9
	dc.w	$0187,$01ca,$0188,$01cb,$01cc,$01cd,$ffff ; rt_mat_identity: needs mod_187, mod_1ca, mod_188, mod_1cb, mod_1cc, mod_1cd
	dc.w	$ffff				; rt_mat_scalar_mul
	dc.w	$00e2,$0187,$0188,$01ce,$ffff	; rt_mat_mul: needs rt_on_mousebut_gosub, mod_187, mod_188, mod_1ce
	dc.w	$0038,$0178,$ffff		; rt_mat_clear: needs rt_input_channel, mod_178
	dc.w	$01c2,$ffff			; rt_mat_inv: needs mod_1c2
	dc.w	$01ef,$ffff			; rt_resume: needs mod_1ef
	dc.w	$0143,$017c,$ffff		; rt_mode_date: needs mod_143, mod_17c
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
	dc.w	$0179,$0165,$ffff		; rt_rmdir: needs mod_179, mod_165
	dc.w	$00c4,$ffff			; rt_form_alert: needs rt_gemdos
	dc.w	$ffff				; rt_hcopy_text
	dc.w	$017c,$ffff			; rt_hcopy: needs mod_17c
	dc.w	$0029,$0004,$0000,$ffff		; rt_wvbl: needs rt_str_single, rt_end, rt_between_statements_events
	dc.w	$01d3,$ffff			; rt_cls: needs mod_1d3
	dc.w	$01d3,$ffff			; rt_wait: needs mod_1d3
	dc.w	$ffff				; rt_tune
	dc.w	$ffff				; rt_volume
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
	dc.w	$ffff				; rt_unused_1834
	dc.w	$ffff				; rt_unused_1838
	dc.w	$ffff				; rt_unused_183c
	dc.w	$ffff				; rt_unused_1840
	dc.w	$ffff				; rt_unused_1844
	dc.w	$ffff				; rt_unused_1848
	dc.w	$ffff				; rt_unused_184c
	dc.w	$ffff				; rt_unused_1850
	dc.w	$ffff				; rt_using_fpu
	dc.w	$ffff				; rt_print_using_fpu
	dc.w	$ffff				; rt_print_using_end_fpu
	dc.w	$ffff				; rt_mat_clear_fpu
	dc.w	$ffff				; rt_mat_identity_fpu
	dc.w	$ffff				; rt_unused_1868
	dc.w	$ffff				; rt_unused_186c
	dc.w	$ffff				; rt_unused_1870
	dc.w	$ffff				; rt_unused_1874
	dc.w	$ffff				; rt_unused_1878
	dc.w	$00c2,$ffff			; rt_unused_187c: needs rt_mouseon
	dc.w	$00c3,$01e6,$01fc,$01ea,$ffff	; rt_unused_1880: needs rt_mouseoff, mod_1e6, mod_1fc, mod_1ea
	dc.w	$0142,$0038,$ffff		; rt_unused_1884: needs mod_142, rt_input_channel
	dc.w	$0149,$014b,$014a,$0155,$ffff	; mod_142: needs mod_149, mod_14b, mod_14a, mod_155
	dc.w	$0145,$0152,$0113,$01e9,$01ff,$ffff ; mod_143: needs mod_145, mod_152, rt_hcopy_text, mod_1e9, mod_1ff
	dc.w	$0145,$0143,$ffff		; mod_144: needs mod_145, mod_143
	dc.w	$0155,$ffff			; mod_145: needs mod_155
	dc.w	$01d5,$ffff			; mod_146: needs mod_1d5
	dc.w	$014a,$0148,$0155,$ffff		; mod_147: needs mod_14a, mod_148, mod_155
	dc.w	$ffff				; mod_148
	dc.w	$0147,$014a,$0148,$0155,$ffff	; mod_149: needs mod_147, mod_14a, mod_148, mod_155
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
	dc.w	$0006,$0027,$016c,$0162,$0040,$003e,$0161,$017d,$ffff ; mod_157: needs rt_single_to_long, rt_print_char, mod_16c, mod_162, rt_using, rt_def_sprite_word_e, mod_161, mod_17d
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
	dc.w	$016d,$016f,$01d9,$0167,$ffff	; mod_197: needs mod_16d, mod_16f, mod_1d9, mod_167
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
	dc.w	$01f5,$01cb,$01cd,$ffff		; mod_1c9: needs mod_1f5, mod_1cb, mod_1cd
	dc.w	$ffff				; mod_1ca
	dc.w	$016d,$016e,$ffff		; mod_1cb: needs mod_16d, mod_16e
	dc.w	$015f,$0160,$ffff		; mod_1cc: needs mod_15f, mod_160
	dc.w	$ffff				; mod_1cd
	dc.w	$0188,$01f4,$01ca,$01f5,$01cb,$0169,$016a,$0167,$0168,$01cd,$01c9,$0173,$0174,$ffff ; mod_1ce: needs mod_188, mod_1f4, mod_1ca, mod_1f5, mod_1cb, mod_169, mod_16a, mod_167, mod_168, mod_1cd, mod_1c9, mod_173, mod_174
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
	dc.w	$0140,$ffff			; mod_1e8: needs rt_unused_1880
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

	end
