clear_objects:
		LDA #$FF
		LDX #8
@loop:
		STA objid,X
		STA objy,X
		DEX
		BPL @loop
		RTS

		sprbuild_x_reload = temp0
		sprbuild_curr_y = temp1
		sprbuild_curr_x = temp2
		sprbuild_x_count = temp3
		sprbuild_y_count = temp4
		sprbuild_x_count_reload = temp5
		sprbuild_y_inc = temp6
		sprbuild_attribute_or_val = temp7 ; for flipping stuff
		sprbuild_x_inc = temp8

build_object_from_X: ; X = sprite id
		LDY #8
		LDA nmi_ppuctrl_or_val
		AND #$20
		BEQ @8x8mode
		LDY #16
@8x8mode:
		STY sprbuild_y_inc
		LDA objid,X
		AND #$3F
		TAY

		LDA objx,X
		CLC
		ADC @spr_xoffset,Y
		STA sprbuild_curr_x
		STA sprbuild_x_reload
		
		LDA objy,X
		CLC
		ADC @spr_yoffset,Y
		STA sprbuild_curr_y
		
		LDA objid,X
		AND #$C0
		ASL
		ROL
		ROL
		TAY
		LDA @bit_swap,Y
		BPL @dont_touch_y_inc
		LDA #0
		SEC
		SBC sprbuild_y_inc
		STA sprbuild_y_inc
		LDA @bit_swap,Y
@dont_touch_y_inc:
		STA sprbuild_attribute_or_val
		LDA @x_inc_tbl,Y

		; LDA #8
		STA sprbuild_x_inc
		

		LDA objid,X
		; ASL
		; BCC @no_flip
		; LDX #-8
		; STX sprbuild_x_inc
; @no_flip:
		; AND #$7F
		AND #$3F
		ASL
		TAX

		LDA @spr_ptr+0,X
		STA temp_ptr+0
		LDA @spr_ptr+1,X
		STA temp_ptr+1
		LDA @attribute_ptr+0,X
		STA temp_ptr_2+0
		LDA @attribute_ptr+1,X
		STA temp_ptr_2+1
		
		LDY #0
		LAX (temp_ptr),Y
		INY
		STA sprbuild_x_count
		STA sprbuild_x_count_reload

		LDA sprbuild_attribute_or_val
		AND #$40
		BEQ @not_h_flipped
		TXA
		ASL
		ASL
		ASL
		CLC
		ADC sprbuild_curr_x
		SEC
		SBC #8
		STA sprbuild_curr_x
		STA sprbuild_x_reload
@not_h_flipped:

		LAX (temp_ptr),Y
		INY
		STA sprbuild_y_count

		LDA sprbuild_attribute_or_val
		BPL @not_v_flipped
		TXA
		ASL
		ASL
		ASL
		CLC
		ADC sprbuild_curr_y
		SEC
		SBC #8
		STA sprbuild_curr_y
@not_v_flipped:

		LDX sprbuild_oam_offset
@buildloop:
		LDA (temp_ptr),Y
		CMP #$FF
		BEQ @skip
		STA $701,X
		
		LDA sprbuild_curr_y
		STA $700,X
		
		LDA sprbuild_curr_x
		STA $703,X
		
		LDA (temp_ptr_2),Y
		ORA sprbuild_attribute_or_val
		STA $702,X
		
		TXA
		AXS #-4
@skip:
		INY
		
		LDA sprbuild_curr_x
		CLC
		; ADC #8
		ADC sprbuild_x_inc
		; BCS @x_overflow
		STA sprbuild_curr_x
		
		DEC sprbuild_x_count
		BNE @buildloop
		
; @x_overflow:
		LDA sprbuild_curr_y
		CLC
		ADC sprbuild_y_inc
		CMP #240
		BCS @y_overflow
		STA sprbuild_curr_y

		LDA sprbuild_x_count_reload
		STA sprbuild_x_count
		LDA sprbuild_x_reload
		STA sprbuild_curr_x

		DEC sprbuild_y_count
		BNE @buildloop
@y_overflow:
		STX sprbuild_oam_offset
		RTS
		
@bit_swap:
		.BYTE $00, $80, $40, $C0
		
@x_inc_tbl:
		.BYTE 8, 8, -8, -8

@spr_ptr:
		; 0
		.WORD @mine_1_tbl, @mine_2_tbl, @mine_3_tbl, @mine_4_tbl, @mine_5_tbl, @mine_6_tbl
		; 6
		.WORD @smol_chin_tbl, @big_chin_tbl, @big_chin_2_tbl
		
		; 9
		.WORD @chin_idle_tbl
		; 10
		.WORD @chin_side_1, @chin_side_2, @chin_side_3, @chin_side_4, @chin_side_5;, @chin_side_6
		; 15
		.WORD @chin_up

		; 16
		.WORD @jjolbyeong_tbl, @wavy_idiot_tbl, @guitarboy_tbl, @car_tbl, @deng_tbl, @empty_tbl
		
		; 22
		.WORD 0, 0
		
		; 24
		.WORD @explosion_tbl, @empty_tbl, @dead_tbl
		; 27
		.WORD @drug_1_tbl, @drug_2_tbl, @drug_3_tbl, @drug_4_tbl
		
@attribute_ptr:
		; 0
		.WORD @mine_attribute, @mine_attribute, @mine_attribute, @mine_attribute, @mine_attribute, @mine_attribute
		; 6
		.WORD @smol_chin_attribute, @big_chin_attribute, @big_chin_attribute
		
		; 9
		.WORD @big_chin_attribute
		; 10
		.WORD @big_chin_attribute, @big_chin_attribute, @big_chin_attribute, @big_chin_attribute, @big_chin_attribute;, @big_chin_attribute
		; 15
		.WORD @big_chin_attribute

		; 16
		.WORD @jjolbyeong_attribute, @wavy_idiot_attribute, @guitarboy_attribute, @jjolbyeong_attribute, @deng_attribute, @deng_attribute
		
		; 22
		.WORD 0, 0
		
		; 24
		.WORD @explosion_attribute, @explosion_attribute, @explosion_attribute
		; 27
		.WORD @big_chin_attribute, @big_chin_attribute, @big_chin_attribute, @big_chin_attribute
		
@spr_xoffset:
		.BYTE -8, -8, -8, -8, -8, -8
		.BYTE 0, 0, 0

		.BYTE -8 ; chin
		.BYTE -18, -18, -18, -18, -18
		.BYTE -8
		
		.BYTE -8, -8, -8, -28, -32, 0

		.BYTE 0, 0

		.BYTE -16, 0, -20 ; explosion
		.BYTE -8, -8, -10, -4
		
@spr_yoffset:
		.BYTE 0, -2, -4, -4, -3, -2
		.BYTE 0, 0, 0

		.BYTE -20 ; chin
		.BYTE -12, -12, -12, -12, -12
		.BYTE -20
		
		.BYTE -20, -20, -20, -12, -32, 0

		.BYTE 0, 0

		.BYTE -16, 0, -12 ; explosion
		.BYTE -4, -11, -8, -8

@mine_1_tbl:
		.BYTE 2, 1
		.BYTE $70, $71
		
@mine_2_tbl:
		.BYTE 2, 2
		.BYTE $D8, $D9
		.BYTE $E8, $E9
		
@mine_3_tbl:
		.BYTE 2, 2
		.BYTE $DA, $DB
		.BYTE $EA, $EB
		
@mine_4_tbl:
		.BYTE 2, 2
		.BYTE $DC, $DD
		.BYTE $EC, $ED
		
@mine_5_tbl:
		.BYTE 2, 2
		.BYTE $DE, $DF
		.BYTE $EE, $EF
		
@mine_6_tbl:
		.BYTE 2, 2
		.BYTE $F8, $F9
		.BYTE $FA, $FB
		
@mine_attribute:
		.BYTE 2, 2 ; ignored
		.BYTE $00, $00
		.BYTE $00, $00
		
@smol_chin_tbl:
		.BYTE 7, 9
		.BYTE $FF, $88, $89, $8A, $8B, $FF, $FF
		.BYTE $FF, $8C, $8D, $8E, $8F, $FF, $FF
		.BYTE $FF, $90, $91, $92, $93, $FF, $FF
		.BYTE $FF, $94, $95, $96, $97, $FF, $FF
		.BYTE $FF, $98, $99, $9A, $9B, $FF, $FF
		.BYTE $FF, $FF, $9C, $9D, $9E, $FF, $FF
		.BYTE $9F, $A0, $A1, $A2, $A3, $A4, $FF
		.BYTE $A5, $A6, $A7, $A8, $A9, $AA, $AB
		.BYTE $AC, $AD, $AE, $AF, $B0, $B1, $B2
		
@smol_chin_attribute:
		.BYTE 7, 9 ; ignored
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00
		.BYTE $01, $01, $00, $00, $01, $01, $00
		.BYTE $01
@jjolbyeong_attribute:
		.BYTE      $01, $00, $01, $01, $01, $01
		.BYTE $01, $01, $01, $01, $01, $01, $01
		.BYTE $01, $01, $01, $01, $01, $01, $01, $01, $01, $01
		
@big_chin_tbl:
		.BYTE 8, 8/2
		.BYTE $FF, $E3, $E5, $E7, $E9, $EB, $ED, $EF
		.BYTE $FF, $F1, $F3, $F5, $F7, $FF, $81, $83
		.BYTE $FF, $85, $87, $89, $8B, $8D, $8F, $91
		.BYTE $93, $95, $97, $99, $9B, $9D, $9F, $A1
		
@big_chin_2_tbl:
		.BYTE 14, 8/2
		.BYTE $FF, $FF, $FF, $A3, $A5, $A7, $A9, $AB, $AD, $AF, $B1, $FF, $FF, $FF
		.BYTE $FF, $FF, $B3, $B5, $B7, $B9, $FF, $BB, $BD, $BF, $FF, $C1, $FF, $FF
		.BYTE $FF, $C3, $C5, $C7, $C9, $FF, $FF, $FF, $CB, $FF, $CD, $CF, $D1, $FF
		.BYTE $D3, $D5, $D7, $D9, $FF, $FF, $FF, $FF, $FF, $FF, $DB, $DD, $DF, $E1
		
@big_chin_attribute:
		.BYTE 13, 8/2 ; ignored
		.BYTE $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
		.BYTE $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
		
; In-Game Objects

@chin_idle_tbl: ; Idle / Go down
		.BYTE 2, 5
		.BYTE $00, $01
		.BYTE $10, $11
		.BYTE $20, $21
		.BYTE $30, $31
		.BYTE $06, $07
		
@chin_side_1:
		.BYTE 4, 4
		.BYTE $04, $05, $FF, $FF
		.BYTE $14, $15, $16, $17
		.BYTE $24, $25, $26, $27
		.BYTE $34, $FF, $36, $37
		
@chin_side_2:
		.BYTE 4, 4
		.BYTE $04, $05, $0E, $FF
		.BYTE $1C, $1D, $1E, $FF
		.BYTE $2C, $2D, $2E, $FF
		.BYTE $3C, $3D, $3E, $37
		
@chin_side_3:
		.BYTE 4, 4
		.BYTE $04, $48, $FF, $FF
		.BYTE $57, $58, $59, $FF
		.BYTE $67, $68, $69, $FF
		.BYTE $77, $78, $79, $FF
		
@chin_side_4:
		.BYTE 4, 4
		.BYTE $04, $05, $FF, $FF
		.BYTE $5A, $5B, $5C, $FF
		.BYTE $6A, $6B, $6C, $6D
		.BYTE $7A, $7B, $7C, $7D
		
@chin_side_5:
		.BYTE 4, 4
		.BYTE $04, $05, $FF, $FF
		.BYTE $5A, $5B, $5C, $FF
		.BYTE $6A, $6B, $6C, $6D
		.BYTE $7A, $7B, $7C, $7D
		
@chin_up:
		.BYTE 2, 5
		.BYTE $02, $03
		.BYTE $12, $13
		.BYTE $22, $23
		.BYTE $30, $33
		.BYTE $08, $09
		
; @chin_side_6:
		; .BYTE 4, 4
		; .BYTE $04, $05, $0A, $0B
		; .BYTE $18, $19, $1A, $1B
		; .BYTE $28, $29, $2A, $2B
		; .BYTE $38, $FF, $3A, $4B
		
; @chin_h: ; Go left / Go right
		; .BYTE 2, 5
		; .BYTE $80, $81
		; .BYTE $90, $91
		; .BYTE $A0, $A1
		; .BYTE $B0, $B1
		; .BYTE $C0, $C1
		
@jjolbyeong_tbl:
		.BYTE 2, 5
		.BYTE $82, $83
		.BYTE $92, $93
		.BYTE $A2, $A3
		.BYTE $B2, $B3
		.BYTE $C2, $C3
		
@wavy_idiot_tbl:
		.BYTE 2, 5
		.BYTE $80, $81
		.BYTE $90, $91
		.BYTE $A0, $A1
		.BYTE $B0, $B1
		.BYTE $C0, $C1

@wavy_idiot_attribute:
		.BYTE 2, 5 ; ignored
		.BYTE $01, $01
		.BYTE $02, $02
		.BYTE $02, $02
		.BYTE $01, $01
		.BYTE $01, $01
		
@explosion_tbl:
		.BYTE 4, 4
		.BYTE $86, $87, $A6, $A7
		.BYTE $96, $97, $B6, $B7
		.BYTE $0C, $0D, $39, $49
		.BYTE $C6, $C7, $C7, $C6
		
@explosion_attribute:
		.BYTE 4, 4 ; ignored
		.BYTE $02, $02, $02, $02
		.BYTE $02, $02, $02, $02
		.BYTE $02, $02, $02, $02
		.BYTE $02, $02, $42, $42
		
@empty_tbl:
		.BYTE 1, 1
		.BYTE $FF
		
@dead_tbl:
		.BYTE 5, 3
		.BYTE $0F, $1F, $2F, $35, $46
		.BYTE $47, $4C, $4D, $5D, $72
		.BYTE $88, $F0, $F1, $F7, $FE
		
@guitarboy_tbl: ; looks like so
		.BYTE 2, 5
		.BYTE $84, $85
		.BYTE $94, $95
		.BYTE $A4, $A5
		.BYTE $B4, $B5
		.BYTE $C4, $C5
		
@guitarboy_attribute:
		.BYTE 2, 5 ; ignored
		.BYTE $01, $01
		.BYTE $03, $03
		.BYTE $03, $03
		.BYTE $01, $01
		.BYTE $01, $01
		
@drug_1_tbl:
		.BYTE 2, 1
		.BYTE $73, $74
		
@drug_2_tbl:
		.BYTE 2, 2
		.BYTE $4E, $4F
		.BYTE $5E, $5F
		
@drug_3_tbl:
		.BYTE 2, 2
		.BYTE $6E, $6F
		.BYTE $7E, $7F
		
@drug_4_tbl:
		.BYTE 1, 2
		.BYTE $75
		.BYTE $76
		
@car_tbl:
		.BYTE 7, 3
		.BYTE $FF, $FF, $42, $43, $44, $45, $FF
		.BYTE $50, $51, $52, $53, $54, $55, $56
		.BYTE $60, $61, $62, $63, $64, $65, $66
		
@deng_tbl:
		.BYTE 8, 8
		.BYTE $FF, $89, $8A, $8B, $8C, $8D, $8E, $8F
		.BYTE $98, $99, $9A, $9B, $9C, $9D, $9E, $9F
		.BYTE $A8, $A9, $AA, $AB, $AC, $AD, $AE, $AF
		.BYTE $B8, $B9, $BA, $BB, $BC, $BD, $BE, $BF
		.BYTE $C8, $C9, $CA, $CB, $CC, $CD, $CE, $CF
		.BYTE $D0, $D1, $D2, $D3, $D4, $D5, $D6, $D7
		.BYTE $E0, $E1, $E2, $E3, $E4, $E5, $E6, $E7
		.BYTE $FF, $FF, $F2, $F3, $F4, $F5, $F6, $FF
		
@deng_attribute:
		.BYTE 8, 8 ; attribute
		.BYTE $00, $01, $01, $01, $01, $01, $01, $01
		.BYTE $03, $03, $03, $03, $03, $03, $01, $01
		.BYTE $03, $03, $03, $03, $03, $03, $03, $01
		.BYTE $03, $03, $03, $03, $03, $03, $03, $03
		.BYTE $03, $03, $03, $03, $03, $03, $03, $03
		.BYTE $03, $03, $03, $03, $03, $03, $03, $03
		.BYTE $03, $03, $03, $03, $03, $03, $03, $03
		.BYTE $00, $00, $03, $03, $03, $03, $03, $00

; ==================================================================================================================================================

render_bullets:
		LDX sprbuild_oam_offset
		LDY #3
@loop:
		LDA bullet_y_loc,Y
		CMP #$FF
		BEQ @skip_slot
		SBC #4-1 ; carry is clear
		STA $700,X
		
		LDA #$32 ; tile id
		STA $701,X
		
		LDA #$00 ; attribute
		STA $702,X
		
		LDA bullet_x_loc,Y
		SEC
		SBC #4
		STA $703,X
		
		TXA
		AXS #-4

		; LDA bullet_y_loc
		
@skip_slot:
		DEY
		BPL @loop
		STX sprbuild_oam_offset
		RTS
		
; ==================================================================================================================================================

render_guitarboy_bullets:
		LDX sprbuild_oam_offset
		LDY #4
; @page_loop:
		; LDA #7
		; STA temp0
@slot_loop:
		LDA enemy_guitarboy_bullet_y_loc,Y
		CMP #$FF
		BEQ @skip_slot
		SBC #4-1 ; carry is clear
		STA $700,X
		
		LDA #$4A ; tile id
		STA $701,X
		
		LDA #$00 ; attribute
		STA $702,X
		
		LDA enemy_guitarboy_bullet_x_loc,Y
		SEC
		SBC #4
		STA $703,X
		
		TXA
		AXS #-4
		
@skip_slot:
		DEY
		; INY
		; DEC temp0
		BPL @slot_loop
		; CPY #7
		; BEQ @page_loop
		RTS
		
; ==================================================================================================================================================
		
j_clear_oam:
		LDA curr_prg_bank
		PHA
		LDA #4
		JSR banksw_prg
		JSR clear_oam
		PLA
		JMP banksw_prg
		; LDX #0
		; LDA #$F8
; @loop:
		; i=0
; REPT 64
		; STA $700+i;,X
		; i=i+4
; ENDR
		; AXS #-16
		; BNE @loop
		; RTS