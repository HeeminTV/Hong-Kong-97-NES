		; .BYTE $4E, $45, $53, $1A, $08, $00, $70, $00, $00, $00, $00, $00, $00, $00, $00, $00 ; Header

PPUCTRL = $2000
PPUMASK = $2001
PPUSTATUS = $2002
OAMADDR = $2003
OAMDATA = $2004
PPUSCROLL = $2005
PPUADDR = $2006
PPUDATA = $2007

JOY_A = $80
JOY_B = $40
JOY_SEL = $20
JOY_START = $10
JOY_UP = $08
JOY_DOWN = $04
JOY_LEFT = $02
JOY_RIGHT = $01
JOY_CONFIRM = $FF;JOY_A|JOY_B|JOY_START

; DEBUGMODE = 1

enum $00
		temp0: .dsb 1
		temp1: .dsb 1
		temp2: .dsb 1
		temp3: .dsb 1
		temp4: .dsb 1
		temp5: .dsb 1
		temp6: .dsb 1
		temp7: .dsb 1
		
		temp8: .dsb 1

		temp_ptr: .dsb 2
		temp_ptr_2: .dsb 2
		
		sprbuild_oam_offset: .dsb 1
		
		wait_count: .dsb 1 ; $FF = lag frame
		
		pal_id_bg: .dsb 2
		pal_id_spr: .dsb 2
		pal_brightness: .dsb 2
		
		joy_hold: .dsb 2
		joy_pressed: .dsb 1
		
		objid: .dsb 9 ; $FF = no draw
		objx: .dsb 9
		objy: .dsb 9

		objtimer: .dsb 7
		objvar: .dsb 7
		objdeathtimer: .dsb 7 ; $00 = no override
		objframerng: .dsb 7

		enemy_guitarboy_bullet_y_loc: .dsb 5 ; $FF = none
		; enemy_guitarboy_bullet_2_y_loc: .dsb 7 ; $FF = none
		enemy_guitarboy_bullet_x_loc: .dsb 5
		; enemy_guitarboy_bullet_2_x_loc: .dsb 7
		
		enemy_drop_type: .dsb 1 ; $FF = none
		enemy_drop_x_loc: .dsb 1
		enemy_drop_y_loc: .dsb 1
		enemy_drop_anim: .dsb 1

		car_wait_timer: .dsb 2
		car_loc: .dsb 1 ; 0, 1, 2
		deng_enemy_defeat_count: .dsb 1 ; Set to 30 (?) and decreases one when killing an enemy, when it goes to 0, Deng attempts to spawn
		deng_wall_hit_count: .dsb 1 ; Automatically dies after hitting the wall (edge of screen) 8 times?
		; deng_safe_timer: .dsb 1 ; Set to 28 when Deng sees the player and decreases every frame. And when it reaches 0, Deng now presses Chin
		deng_hp: .dsb 1 ; 31?
		deng_died_once_flag: .dsb 1 ; for background transition
		
		framecounter: .dsb 1
		
		title_selection: .dsb 1
		
		dialogue_flag: .dsb 1
		
		nmi_wait_amount: .dsb 1
		
		rng_seed: .dsb 3
		
		; pal_bss: .dsb 32
		
		chin_x_loc: .dsb 1
		chin_y_loc: .dsb 1
		chin_anim: .dsb 1
		chin_drug_timer: .dsb 1
		
		bullet_y_loc: .dsb 4 ; $FF = none
		bullet_x_loc: .dsb 4
		
		game_background_palette_transition_flag: .dsb 1 ; $x0 = no events, $x1 = boss appeared, $x2 = boss appeared again, $x3 = boss died
		; game_background_palette_transition_var: .dsb 1 ; Timer
		
		; nmi_lag_ignore_flag: .dsb 1 ; non-$00 = ignore lag flag
		
		; score: .dsb 4 ; 00000xxxx
		
		chin_died_flag: .dsb 1
		
		stagebg_count: .dsb 1
		
		last_zp_memory: .dsb 1
ende

chr_base = $700

szh_yloc = _nmi_szh_yloc_instruction+1
dpcm_count = _dpcm_count_instruction+1
curr_prg_bank = _curr_prg_bank_instruction+1
curr_dmc_bank = _curr_dmc_bank_instruction+1
curr_chr_bank = _curr_chr_bank_instruction+1
; InputStream = _inputstream_instruction+1
nmi_ppuctrl_or_val = _nmi_ppuctrl_or_instruction+1

MACRO JEQ addr
		BNE @l0
		JMP addr
@l0:
ENDM

MACRO JPL addr
		BMI @l0
		JMP addr
@l0:
ENDM

MACRO JCS addr
		BCC @l0
		JMP addr
@l0:
ENDM

MACRO JCC addr
		BCS @l0
		JMP addr
@l0:
ENDM

; ==================================================================================================================================================

.base $8000 ; bank A

logo_chr: incbin "graphicbank\logo.toku"
logo_nam: incbin "graphicbank\logo.pbj"

sc1_chr: incbin "graphicbank\sc1.toku"
sc1_nam: incbin "graphicbank\sc1.pbj"

sc4_chr: incbin "graphicbank\sc4.toku"
sc4_nam: incbin "graphicbank\sc4.pbj"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank B
		
langsel_chr: incbin "graphicbank\langsel.toku"
jp1_chr: incbin "graphicbank\jp1.toku"
jp2_chr: incbin "graphicbank\jp2.toku"
jp3_chr: incbin "graphicbank\jp3.toku"
cn1_chr: incbin "graphicbank\cn1.toku"
cn2_chr: incbin "graphicbank\cn2.toku"
cn3_chr: incbin "graphicbank\cn3.toku"
en1_chr: incbin "graphicbank\en1.toku"
en2_chr: incbin "graphicbank\en2.toku"
en3_chr: incbin "graphicbank\en3.toku"
		
langsel_nam: incbin "graphicbank\langsel.pbj"
jp1_nam: incbin "graphicbank\jp1.pbj"
jp2_nam: incbin "graphicbank\jp2.pbj"
jp3_nam: incbin "graphicbank\jp3.pbj"
cn1_nam: incbin "graphicbank\cn1.pbj"
cn2_nam: incbin "graphicbank\cn2.pbj"
cn3_nam: incbin "graphicbank\cn3.pbj"
en1_nam: incbin "graphicbank\en1.pbj"
en2_nam: incbin "graphicbank\en2.pbj"
en3_nam: incbin "graphicbank\en3.pbj"

spr_chr: incbin "temp_build\spr.toku"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank C

d1_chr: incbin "graphicbank\d1.toku"
d1_nam: incbin "graphicbank\d1.pbj"
d2_chr: incbin "graphicbank\d2.toku"
d2_nam: incbin "graphicbank\d2.pbj"
d3_chr: incbin "graphicbank\d3.toku"
d3_nam: incbin "graphicbank\d3.pbj"
d4_chr: incbin "graphicbank\d4.toku"
d4_nam: incbin "graphicbank\d4.pbj"

d1_c_chr: incbin "graphicbank\d1_c.toku"
d1_c_nam: incbin "graphicbank\d1_c.pbj"
d2_c_chr: incbin "graphicbank\d2_c.toku"
d2_c_nam: incbin "graphicbank\d2_c.pbj"
d3_c_chr: incbin "graphicbank\d3_c.toku"
d3_c_nam: incbin "graphicbank\d3_c.pbj"
d4_c_chr: incbin "graphicbank\d4_c.toku"
d4_c_nam: incbin "graphicbank\d4_c.pbj"

d1_e_chr: incbin "graphicbank\d1_e.toku"
d1_e_nam: incbin "graphicbank\d1_e.pbj"
d2_e_chr: incbin "graphicbank\d2_e.toku"
d2_e_nam: incbin "graphicbank\d2_e.pbj"
d3_e_chr: incbin "graphicbank\d3_e.toku"
d3_e_nam: incbin "graphicbank\d3_e.pbj"
d4_e_chr: incbin "graphicbank\d4_e.toku"
d4_e_nam: incbin "graphicbank\d4_e.pbj"

dead_chr_2: incbin "graphicbank\dead_part2.toku"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank D

sc2_chr: incbin "graphicbank\sc2.toku"
sc2_nam: incbin "graphicbank\sc2.pbj"

sc3_chr: incbin "graphicbank\sc3.toku"
sc3_nam: incbin "graphicbank\sc3.pbj"

stage1_chr: incbin "graphicbank\stage1.toku"
stage1_nam: incbin "graphicbank\stage1.pbj"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank E

stage2_chr: incbin "graphicbank\stage2.toku"
stage2_nam: incbin "graphicbank\stage2.pbj"
stage4_chr: incbin "graphicbank\stage4.toku"
stage4_nam: incbin "graphicbank\stage4.pbj"
stage5_chr: incbin "graphicbank\stage5.toku"
stage5_nam: incbin "graphicbank\stage5.pbj"

ending1_chr: incbin "graphicbank\ending1.toku"
ending1_nam: incbin "graphicbank\ending1.pbj"
ending2_chr: incbin "graphicbank\ending2.toku"
ending2_nam: incbin "graphicbank\ending2.pbj"

clear_oam:
		LDA #$F8
		i=0
REPT 64
		STA $700+i
		i=i+4
ENDR
		RTS
		
filter_joy_input:
		LDA joy_hold
		AND #JOY_LEFT|JOY_RIGHT
		CMP #JOY_LEFT|JOY_RIGHT
		BNE @not_lr_invalid
		; STA $47FF
		EOR joy_hold
		STA joy_hold
@not_lr_invalid:
		LDA joy_hold
		AND #JOY_UP|JOY_DOWN
		CMP #JOY_UP|JOY_DOWN
		BNE @not_ud_invalid
		EOR joy_hold
		STA joy_hold
@not_ud_invalid:

		LDA joy_hold+1
		EOR #$FF
		AND joy_hold+0
		STA joy_pressed
		LDA joy_hold+0
		STA joy_hold+1
		RTS

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank F

stage3_chr: incbin "graphicbank\stage3.toku"
stage3_nam: incbin "graphicbank\stage3.pbj"
stage6_chr: incbin "graphicbank\stage6.toku"
stage6_nam: incbin "graphicbank\stage6.pbj"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank G

dead_chr_1: incbin "graphicbank\dead_part1.toku"
dead_nam: incbin "graphicbank\dead.pbj"

.pad $C000,$FF

; ==================================================================================================================================================

.base $8000 ; bank H
.pad $C000,$FF

; ==================================================================================================================================================

.base $F000 ; last bank
.align 256,$FF
_bankbustbl:
		i=0
REPT 32
		.BYTE i
		i=i+1
ENDR

		include "graphicbank\decompress.asm"
		include "graphicbank\pbj-decode.asm"
		include "sprite.asm"

pal_bg_tbl:
		.BYTE $0F, $0F, $0F, $20, $FF, $0F, $0F, $0F ; 0 (title)
		.BYTE $0F, $16, $00, $00, $0F, $2D, $17, $26 ; 1 (logo)
		.BYTE $07, $18, $16, $36, $0F, $0F, $0F, $20 ; 2 (screen 1)
		.BYTE $20, $11, $10, $01, $0F, $0F, $0F, $20 ; 3 (screen 2)
		.BYTE $0C, $0F, $00, $10, $0F, $0F, $0F, $20 ; 4 (screen 3)
		.BYTE $0F, $01, $12, $21, $0F, $0F, $0F, $20 ; 5 (screen 4)

		.BYTE $21, $01, $11, $0F, $0F, $0F, $0F, $0F ; 6 (stage)
		.BYTE $22, $02, $12, $0F, $0F, $0F, $0F, $0F ; 7 (stage trans. to boss 1 / after boss)
		.BYTE $23, $03, $13, $0F, $0F, $0F, $0F, $0F ; 8 (stage trans. to boss 2)
		.BYTE $24, $04, $14, $0F, $0F, $0F, $0F, $0F ; 9 (stage trans. to boss 3)
		.BYTE $25, $05, $15, $0F, $0F, $0F, $0F, $0F ; 10 (boss)
		
		.BYTE $0F, $16, $38, $20 ; 11 (game over)
		
pal_spr_tbl:
		.BYTE $0F, $2D, $10, $19, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F ; 0 (title / intro)
		.BYTE $0F, $07, $27, $36, $0F, $07, $00, $3D, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F ; 1 (screen 2)
		.BYTE $0F, $07, $17, $26, $0F, $FF, $FF, $FF, $0F, $0F, $0F, $0F, $0F, $0F, $0F, $0F ; 2 (screen 3)
		.BYTE $0F, $07, $10, $37, $0F, $07, $2D, $37, $0F, $26, $16, $36, $0F, $07, $16, $26 ; 3 (in-game)

; .org $C36D,$FF

RESET:
		LDA #15
		; STA _bankbustbl+2
		STA $5000
		STA RESET+1
		JMP RESET_continue
		
; _bankbustbl:
		; i=0
; REPT 32
		; .BYTE i
		; i=i+1
; ENDR

fadein_and_wait_for_controller: ; A = bg id, X = szh
		; STA temp0
		; TXA
		; PHA
		; LDA temp0
		STX szh_yloc
		JSR load_bg_graphic
		; PLA
		; STA szh_yloc
		JSR fadein
@wait_for_loop:
		JSR wait_NMI
		LDA joy_pressed
		AND #JOY_CONFIRM
		BEQ @wait_for_loop
		JSR fadeout
		LDA #$FF
		STA szh_yloc
		RTS
		
; game_get_flip_constant:
		; LDA framecounter
		; AND #$08
		; ASL
		; ASL
		; ASL
		; ASL
		; RTS
		
game_begin:
		; LDA #112
		; PHA
		; INC stagebg_count
		; INC stagebg_count
		; LDA stagebg_count
		; BEQ @not_first_bg
		; PLA
		; LDA #104
		; PHA
		LAX stagebg_count
; @not_first_bg:
		CLC
		ADC #17
		PHA
		LDA stagebg_count
		CLC
		ADC #1
		CMP #6
		BCC @no_stagebg_count_overflow
		LDA #0
@no_stagebg_count_overflow:
		STA stagebg_count
		LDA @stagebg_szh_tbl,X
		STA szh_yloc
		PLA
		; LDA #17
		JSR load_bg_graphic
		; LDX #112
		; PLA
		; STA szh_yloc
		LDA #3
		STA pal_id_spr

		JSR game_initialize
		LDA #0 ; lock controller
		STA joy_pressed
		STA joy_hold
		STA chin_drug_timer
		JSR game_chin
		JSR fadein
		; JSR fadein_and_wait_for_controller
@main_loop:
		JSR game_spawn_enemies
		JSR game_attempt_to_spawn_car
		JSR game_attempt_to_spawn_deng
		JSR game_chin
		JSR game_bullet
		JSR game_enemies
		JSR game_enemy_drops
		; JSR game_is_chin_dead
		; JSR game_pal_transition

		LDA #$80 ; NOP imm
		STA _nmi_lag_flag_instruction
		JSR wait_NMI
		LDA #$F0 ; BEQ rel
		STA _nmi_lag_flag_instruction
		; JMP @main_loop
		LDA chin_died_flag
		BEQ @main_loop
		JSR fadeout
		JSR game_initialize
		LDA #25
		LDX #88
		JSR fadein_and_wait_for_controller
		LDA #23
		LDX #$FF
		JSR fadein_and_wait_for_controller
		LDA #24
		LDX #$FF
		JSR fadein_and_wait_for_controller
; @jmp:
		; JMP @jmp
		JMP display_title_logo
		
@stagebg_szh_tbl:
		.BYTE 112, 104, 96, 144, 104, 136

		include "chin.asm"
		include "bullet.asm"
		include "enemies.asm"
		include "enemy_drops.asm"
		include "car.asm"
		include "deng.asm"

.pad $FFF8,$FF
		.BYTE "V", 0
		.WORD NMI
		.WORD RESET
		.WORD IRQ
		
; ==================================================================================================================================================

.base $E896
RESET_continue:
		SEI
		CLD

		LDY #0
		STY PPUCTRL
		STY PPUMASK
		STY nmi_ppuctrl_or_val
		STY temp_ptr_2+1
		LDA #<last_zp_memory
		STA temp_ptr_2+0

		LDX #$1F
		TXS
		
		; LDA #2
		; STA @poll-1
		
		LDA #<@copy_target
		STA temp_ptr+0
		LDA #>@copy_target
		STA temp_ptr+1
		
		; LDY #0
@copy_fixed_Bank:
		LDA (temp_ptr),Y
		STA (temp_ptr_2),Y

		CLC
		ADC rng_seed+0
		STA rng_seed+0
		EOR rng_seed+1
		STA rng_seed+2
		SEC
		SBC rng_seed+0
		STA rng_seed+1

		INC temp_ptr+0
		BNE @noincA
		INC temp_ptr+1
@noincA:
		INC temp_ptr_2+0
		BNE @noincB
		INC temp_ptr_2+1
@noincB:
		LDX temp_ptr_2+1
		CPX #$07
		BNE @copy_fixed_Bank

		; LDX #3
@poll:
		BIT PPUSTATUS
		BPL @poll
		DEX
		BPL @poll
		
		STX $4017
		STX szh_yloc
		STX wait_count
		STX pal_id_bg+0
		; STX pal_id_bg+1
		STX pal_id_spr+0
		; STX pal_id_spr+1
		STX pal_brightness+0
		; STX pal_brightness+1
		; STX bullet_y_loc+0
		; STX bullet_y_loc+1
		; STX bullet_y_loc+2
		; STX bullet_y_loc+3
		JSR game_initialize
		JSR clear_objects
		
		; BIT PPUSTATUS
		; LDA #$2B
		; STA PPUADDR
		; LDA #$A0
		; STA PPUADDR
		; LDA #0
		; LDX #32
; @clrntb:
		; STA PPUDATA
		; DEX
		; BNE @clrntb
		
		; LDA #0
		; STA pal_id_spr
		; JSR load_bg_graphic
		; JSR fadein
		; JMP copy_spr

		JMP intro_title
; .pad $E945,$FF

@copy_target:
.base last_zp_memory
fadein:
		LDX #1
@loop:
		STX pal_brightness
		LDA #5
		JSR wait_frames
		LDX pal_brightness
		INX
		CPX #5
		BNE @loop
		RTS
		
fadeout:
		LDX #4
@loop:
		STX pal_brightness
		LDA #5
		JSR wait_frames
		LDX pal_brightness
		DEX
		BNE @loop
		STX pal_brightness
		JSR wait_NMI
		RTS
		
banksw_prg:
		AND #7
		STA curr_prg_bank
		BPL update_bank_status ; always
		
banksw_chr:
		AND #1
		ASL
		ASL
		ASL
		ASL
		STA curr_chr_bank
		
update_bank_status:
		PHP
		SEI
		; STX _update_bank_status_x_saver_instruction+1

_curr_prg_bank_instruction:
		LDA #0
_curr_dmc_bank_instruction:
		ORA #0
_curr_chr_bank_instruction:
		ORA #0
		; TAX
		STA $5000
		STA @bus_conflict_register_write_instruction+1
@bus_conflict_register_write_instruction:
		STA _bankbustbl;,X

; _update_bank_status_x_saver_instruction:
		; LDX #0
		PLP
		RTS
		
; ReadBit:

	;read a bit from the stream and return it in the carry flag
	; asl BitBuffer
	; bne _return
; _inputstream_instruction:
	; lda (InputStream), y
	; LDA $FFFF,Y
	; iny
	; bne @noinc
	; inc InputStream+1
; @noinc:
	; rol
	; sta BitBuffer
; _return:
	; RTS

game_initialize: ; Initialize all game variables and draw chin as starting point
		JSR clear_objects
		LDA #128
		STA chin_x_loc
		LDA #200
		STA chin_y_loc
		
		LDX #0 ; lock joypads
		; STX game_background_palette_transition_flag
		STX chin_died_flag
		STX deng_died_once_flag
		
		; LDX #4-1
; @clear_score:
		; STA score,X
		; DEX
		; BPL @clear_score
		; STX score+0
		; STX score+1
		; STX score+2
		; STX score+3
		STX car_loc
		DEX
		STX bullet_y_loc+0
		STX bullet_y_loc+1
		STX bullet_y_loc+2
		STX bullet_y_loc+3
		STX enemy_drop_type
		STX game_background_palette_transition_flag
		TXA
		LDX #4
@remove_guitarboy_bullet:
		STA enemy_guitarboy_bullet_y_loc,X
		; STA enemy_guitarboy_bullet_2_y_loc,X
		DEX
		BPL @remove_guitarboy_bullet
		; RTS
		; LDA #$F0
		; STX game_background_palette_transition_flag
		JSR game_deng_reset_enemy_death_counter
		JMP game_car_set_new_wait_timer
		; JMP game_chin
		
_loctbl:
		.BYTE ($D000-$C000)/64
		.BYTE ($E000-$C000)/64
		.BYTE ($C000-$C000)/64
		.BYTE ($D000-$C000)/64
		.BYTE ($E000-$C000)/64
		.BYTE ($C000-$C000)/64
		
_lentbl:
		.BYTE $FF
		.BYTE $FF
		.BYTE $FF
		.BYTE $FF
		.BYTE $89
		.BYTE $FF
		
_banktbl:
		.BYTE $00
		.BYTE $00
		.BYTE $08
		.BYTE $08
		.BYTE $08
		.BYTE $00

; .org $100,$FF
.org $120,$FF

		include "nmi.asm"
		include "irq.asm"

load_bg_graphic:
		; STA pal_id_bg
		STA temp0
		TAX
		LDA @pal_id_tbl,X
		STA pal_id_bg
		LDA curr_prg_bank
		PHA

		LDA #0
		STA PPUMASK

		BIT PPUSTATUS
		
		LDX temp0
		LDA @bank_tbl,X
		STA dialogue_flag
		PHA
		PHA
		AND #$40
		BEQ @no_copy_spr

		LDA #1
		JSR banksw_prg
		LDA #<spr_chr
		STA InputStream+0
		LDA #>spr_chr
		STA InputStream+1
		JSR Decompress_to_sprite
@no_copy_spr:
		PLA
		; BPL @no_intro_mode
		BMI @intro_mode
		JMP @no_intro_mode
@intro_mode:
		
; Write attribute for bottom
		LDA #$23
		STA PPUADDR
		LDA #$C0
		STA PPUADDR
		LDA #$00
		LDY #40
@clear_attribute:
		STA PPUDATA
		DEY
		BNE @clear_attribute
		LDA #$55
		LDY #24
@clear_attribute_2:
		STA PPUDATA
		DEY
		BNE @clear_attribute_2

; Decompress dialogue
		LDA #2
		JSR banksw_prg
		
		LDA temp0
		CMP #25 ; dead, hardcoded
		BNE @not_dead_body
		LDA #<dead_chr_2
		STA InputStream+0
		LDA #>dead_chr_2
		STA InputStream+1
		LDA #1
		JSR banksw_chr
		LDA #$10
		STA PPUADDR
		LDA #$00
		STA PPUADDR
		JSR Decompress
		JMP @dead_body_done
@not_dead_body:
		
		LDA title_selection
		ASL
		ASL
		STA temp1

		LDA temp0
		PHA
		SEC
		SBC #13
		CLC
		ADC temp1
		ASL
		TAY
		LDA @dialogue_gfxptr+0,Y
		STA InputStream+0
		LDA @dialogue_gfxptr+1,Y
		STA InputStream+1

		TYA
		PHA
		JSR Decompress_to_sprite
		PLA
		TAY
		
		LDA @dialogue_ntptr+0,Y
		STA pbj_data_ptr+0
		LDA @dialogue_ntptr+1,Y
		STA pbj_data_ptr+1

		LDA #$22
		STA PPUADDR
		LDA #$80
		STA PPUADDR

		JSR pbj_unpack
		
		PLA
		STA temp0

		; JMP @dialog_done
@dead_body_done:
@no_intro_mode:
		; LDA #1
		; JSR banksw_prg
		; LDA #<spr_chr
		; STA InputStream+0
		; LDA #>spr_chr
		; STA InputStream+1
		; JSR Decompress_to_sprite
; @dialog_done:
		PLA
		AND #$7F
		JSR banksw_prg

		LDA temp0
		ASL
		TAX
		
		LDA #0
		; TAY
		STA PPUADDR
		STA PPUADDR
		JSR banksw_chr

		LDA @gfxptr+0,X
		STA InputStream+0
		LDA @gfxptr+1,X
		STA InputStream+1
		
		; STY PPUADDR
		; STY PPUADDR

		LDA @ntptr+0,X
		PHA
		LDA @ntptr+1,X
		PHA

		JSR Decompress
		
		PLA
		STA pbj_data_ptr+1
		PLA
		STA pbj_data_ptr+0
		
		LDA #$20
		STA PPUADDR
		; STA temp_ptr+1
		LDA #$00
		STA PPUADDR
		; STA temp_ptr+0
		JSR pbj_unpack
		
		LDY #0
@createwallloop: ; for each bank
		TYA
		JSR banksw_chr
		
		LDA #$0F
		STA PPUADDR
		LDA #$F0
		STA PPUADDR

		LDX #0
@fill_max_tile:
		LDA @szh_tile,X
		STA PPUDATA
		INX
		CPX #16
		BNE @fill_max_tile
		
		INY
		CPY #2
		BNE @createwallloop

		PLA
		JMP banksw_prg
		
@szh_tile:
		.BYTE $00, $00, $00, $00, $00, $00, $00, $80 ; plane 1
		; .BYTE $00, $00, $00, $00, $00, $00, $00, $00 ; plane 2

@pal_id_tbl:
		.BYTE 0 ; Title
		.BYTE 0, 0, 0, 0 ; JP messages
		.BYTE 0, 0, 0, 0 ; CN messages
		.BYTE 0, 0, 0 ; EN messages
		.BYTE 1 ; Logo
		.BYTE 2, 3, 4, 5 ; Screens
		.BYTE 6, 6, 6, 6, 6, 6 ; Stage
		.BYTE 0, 0 ; Ending
		.BYTE 11 ; Game over
		
@bank_tbl:
		.BYTE 1|$40 ; Title
		.BYTE 1, 1, 1, 0 ; JP messages
		.BYTE 1, 1, 1, 0 ; CN messages
		.BYTE 1, 1, 1 ; EN messages
		.BYTE 0 ; Logo
		.BYTE 0|$80, 3|$80, 3|$80, 0|$80 ; Screens
		.BYTE 3|$40, 4|$40, 5|$40, 4|$40, 4|$40, 5|$40 ; Stage
		.BYTE 4, 4 ; Ending
		.BYTE 6|$80 ; Game over
		
@gfxptr:
		.WORD langsel_chr
		.WORD jp1_chr
		.WORD jp2_chr
		.WORD jp3_chr
		.WORD 0
		.WORD cn1_chr
		.WORD cn2_chr
		.WORD cn3_chr
		.WORD 0
		.WORD en1_chr
		.WORD en2_chr
		.WORD en3_chr
		.WORD logo_chr
		.WORD sc1_chr
		.WORD sc2_chr
		.WORD sc3_chr
		.WORD sc4_chr
		.WORD stage1_chr
		.WORD stage2_chr
		.WORD stage3_chr
		.WORD stage4_chr
		.WORD stage5_chr
		.WORD stage6_chr
		.WORD ending1_chr
		.WORD ending2_chr
		.WORD dead_chr_1
		
@ntptr:
		.WORD langsel_nam
		.WORD jp1_nam
		.WORD jp2_nam
		.WORD jp3_nam
		.WORD 0
		.WORD cn1_nam
		.WORD cn2_nam
		.WORD cn3_nam
		.WORD 0
		.WORD en1_nam
		.WORD en2_nam
		.WORD en3_nam
		.WORD logo_nam
		.WORD sc1_nam
		.WORD sc2_nam
		.WORD sc3_nam
		.WORD sc4_nam
		.WORD stage1_nam
		.WORD stage2_nam
		.WORD stage3_nam
		.WORD stage4_nam
		.WORD stage5_nam
		.WORD stage6_nam
		.WORD ending1_nam
		.WORD ending2_nam
		.WORD dead_nam
		
@dialogue_gfxptr:
		.WORD d1_chr
		.WORD d2_chr
		.WORD d3_chr
		.WORD d4_chr
		.WORD d1_c_chr
		.WORD d2_c_chr
		.WORD d3_c_chr
		.WORD d4_c_chr
		.WORD d1_e_chr
		.WORD d2_e_chr
		.WORD d3_e_chr
		.WORD d4_e_chr
		
@dialogue_ntptr:
		.WORD d1_nam
		.WORD d2_nam
		.WORD d3_nam
		.WORD d4_nam
		.WORD d1_c_nam
		.WORD d2_c_nam
		.WORD d3_c_nam
		.WORD d4_c_nam
		.WORD d1_e_nam
		.WORD d2_e_nam
		.WORD d3_e_nam
		.WORD d4_e_nam
		
Decompress_to_sprite:
		JSR @set_ppuaddr
		JSR banksw_chr
		LDA InputStream+0
		PHA
		LDA InputStream+1
		PHA
		JSR Decompress
		LDA #1
		JSR banksw_chr
		JSR @set_ppuaddr
		PLA
		STA InputStream+1
		PLA
		STA InputStream+0
		JMP Decompress

@set_ppuaddr:
		LDA #$10
		STA PPUADDR
		LDA #$00
		STA PPUADDR
		RTS
		
wait_NMI:
		LDA #1
wait_frames:
		; STA wait_count
		PHA
		
		LDA curr_prg_bank
		PHA

		LDA #4
		STA sprbuild_oam_offset
		LDA #0
		JSR banksw_prg
		LDA framecounter
		LSR
		BCS @reverse_oambuild

		LDX #0
@normal_build_loop:
		JSR @build_single_object
		INX
		CPX #9
		BNE @normal_build_loop
		JMP @poll

@reverse_oambuild:
		LDX #8
@reverse_build_loop:
		JSR @build_single_object
		DEX
		BPL @reverse_build_loop
@poll:
		JSR render_bullets
		JSR render_guitarboy_bullets

		PLA
		JSR banksw_prg
		
		PLA
		STA wait_count
@pollloop:
		LDA wait_count
		BNE @pollloop
		DEC wait_count
		
		; LDX #0
		; LDA #$FC
; @loop:
		; STA $700,X
		; AXS #-4
		; BNE @loop
		RTS
		
@build_single_object:
		LDA objid,X
		CMP #$FF
		BEQ @skipthisslow
		TXA
		PHA
		JSR build_object_from_X
		PLA
		TAX
@skipthisslow:
		RTS
		
intro_title:
		LDX #0
		STX $4015
		STX $4011
		STX $4012
		STX dpcm_count
		STX curr_prg_bank
		STX curr_dmc_bank
		STX curr_chr_bank
		STX stagebg_count
		LDA #$8F
		STA $4010
		LDA #$FF
		STA $4013
		STA game_background_palette_transition_flag
		LDA #$10
		STA $4015
		
		CLI

		; LDA #0
		TXA
		STA pal_id_spr
		JSR load_bg_graphic
		
		LDA #$80
		STA PPUCTRL

		JSR fadein

		LDX #0
		STX title_selection
@loop:
		TXA
		LSR
		LSR
		STA objid+8
		LDA #48+8
		STA objx+8
		
		; LDA @offsettbl,X
		LDA title_selection
		ASL
		ASL
		ASL
		ASL
		CLC
		ADC #145
		STA objy+8
		
		LDA joy_pressed
		AND #JOY_UP
		BEQ @not_up
		LDA title_selection
		BEQ @not_up
		DEC title_selection
@not_up:
		LDA joy_pressed
		AND #JOY_DOWN
		BEQ @not_down
		LDA title_selection
		CMP #2
		BEQ @not_down
		INC title_selection
@not_down:
		LDA joy_pressed
		AND #JOY_A|JOY_B
		BNE @show_intros

		TXA
		PHA
		JSR wait_NMI
		PLA
		TAX

		INX
		CPX #6*4
		BNE @loop
		LDX #0
		BEQ @loop ; always
		
@show_intros:
		JSR fadeout
		JSR clear_objects
		
IFDEF DEBUGMODE
		JMP game_begin
ENDIF
		
		LDX #$FF
		LDA title_selection
		ASL
		ASL
		ADC #1
		CMP #1
		BNE @no_szh1
		LDX #96
@no_szh1:
		JSR fadein_and_wait_for_controller
		LDX #$FF
		LDA title_selection
		ASL
		ASL
		ADC #2
		CMP #2
		BNE @no_szh2
		LDX #112
@no_szh2:
		JSR fadein_and_wait_for_controller
		LDA title_selection
		ASL
		ASL
		ADC #3
		LDX #$FF
		JSR fadein_and_wait_for_controller
		
display_title_logo:
		LDA #0
		STA pal_id_spr

		LDA #12
		LDX #136
		JSR fadein_and_wait_for_controller ; Title logo
		
		LDA #13
		LDX #72
		JSR fadein_and_wait_for_controller
		
		INC pal_id_spr
		LDA #6
		STA objid+7
		LDA #188
		STA objx+7
		LDA #95
		STA objy+7
		LDA #14
		LDX #112
		JSR fadein_and_wait_for_controller
		
		INC pal_id_spr
		
		LDX #7
		STX objid+7
		INX
		STX objid+8

		LDA #184
		STA objx+7
		LDA #140
		STA objx+8

		LDA #39
		STA objy+7
		LDA #103
		STA objy+8

		LDA #$20
		STA nmi_ppuctrl_or_val ; 8x16
		; LDA #$80
		; STA dialogue_flag
		LDA #15
		LDX #80
		JSR fadein_and_wait_for_controller
		
		LDX #$00
		STX nmi_ppuctrl_or_val
		DEX
		STX objid+7
		STX objid+8
		
		LDA #16
		LDX #8
		JSR fadein_and_wait_for_controller
		
		JMP game_begin
		
.pad $700,$FF