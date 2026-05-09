NMI:
		CLI
		PHA
		TXA
		PHA
		
		LDA #1
		STA nmi_wait_amount
		
		LDA wait_count
		CMP #$FF
_nmi_lag_flag_instruction:
		BEQ @lag

		BIT PPUSTATUS

		LDA pal_id_bg+0
		CMP pal_id_bg+1
		STA pal_id_bg+1
		BNE @upload_pal_1 ; 25
		LDA pal_id_spr+0
		CMP pal_id_spr+1
		STA pal_id_spr+1
		BNE @upload_pal_2 ; 25
		LDA pal_brightness+0
		CMP pal_brightness+1
		STA pal_brightness+1
		BNE @upload_pal_3 ; 25
		BEQ @pal_done ; always
@upload_pal_1:
		PHA
		PLA
		PHA
		PLA
		NOP
		.BYTE $04, $FF
		JMP @upload_pal_delay_done
@upload_pal_2:
		NOP
		NOP
		NOP
		NOP
		JMP @upload_pal_delay_done
@upload_pal_3:
@upload_pal_delay_done:
		DEC nmi_wait_amount
		JSR upload_pal
@pal_done:
		JSR set_ppu_regs
		
		LDA wait_count
		BEQ @no_dec
		DEC wait_count
@no_dec:
		INC framecounter
		JSR j_filter_joy_input
		JSR do_szh_poll
		
		LDA szh_yloc ; Check if `do_szh_poll` already cleared OAM.
		CMP #$FF
		BNE @lag
		LDA wait_count
		BNE @lag
		JSR j_clear_oam
@lag:

		PLA
		TAX
		PLA
		RTI

; ==================================================================================================================================================
		
upload_pal:
		TYA
		PHA
		
		LDX #$3F
		STX PPUADDR
		INX
		STX PPUADDR

		LDX pal_brightness
		LDA @fade_table,X
		STA @sbc_instruction+1
		STA @sbc_instruction2+1

; Background palettes
		LDY #8-1
		LDA pal_id_bg
		ASL
		ASL
		ASL
		TAX

		LDA pal_bg_tbl,X
		SEC
		SBC @sbc_instruction+1
		BCS @nounderfloww
		LDA #$0F
		BNE @watashi ; always
@nounderfloww:
		NOP
		NOP
@watashi:
		PHA

		SEC
@pal_loop:
		LDA pal_bg_tbl,X
@sbc_instruction:
		SBC #0
		BCS @nounderflow
		LDA #$0F
		SEC
		BCS @pal_loop_jmp ; always
@nounderflow:
		NOP
		NOP
		NOP
@pal_loop_jmp:
		STA PPUDATA
		INX
		DEY
		BPL @pal_loop
		
		STY PPUADDR
		LDY #$10
		STY PPUADDR
		
; Sprite palettes
		LDA pal_id_spr
		ASL
		ASL
		ASL
		ASL
		TAX
		SEC
@pal_loop2:
		LDA pal_spr_tbl,X
@sbc_instruction2:
		SBC #0
		BCS @nounderflow2
		LDA #$0F
		SEC
		BCS @pal_loop_jmp2 ; always
@nounderflow2:
		NOP
		NOP
		NOP
@pal_loop_jmp2:
		STA PPUDATA
		INX
		DEY
		BNE @pal_loop2
		
		PLA
		STA PPUDATA

		PLA
		TAY
		RTS
		
@fade_table:
		.BYTE $40, $30, $20, $10, $00
		
; ==================================================================================================================================================

set_ppu_regs:
		LDX #0
		STX OAMADDR
		SEI
		LDA #7
		STA $4014
		
		; ldx #1             ; get put          <- strobe code must take an odd number of cycles total
		INX
		stx joy_hold+0      ; get put get      <- buttons must be in the zeropage
		stx $4016          ; put get put get
		dex                ; put get
		stx $4016          ; put get put get
@joypoll:
		lda $4016          ; put get put GET
		and #3             ; put get
		cmp #1             ; put get
		rol joy_hold+0      ; put get put get put
		bcc @joypoll           ; get put [get]    <- this branch must not be allowed to cross a page
		CLI

		LDA #$8A
_nmi_ppuctrl_or_instruction:
		ORA #0
		STA PPUCTRL
		LDA #$16
		STA PPUMASK

		LDA szh_yloc
		CMP #$FF
		BNE @do_szh
		LDX #20
@no_szh_wait:
		DEX
		BNE @no_szh_wait
		BEQ @no_szh_wait_done ; always
@do_szh:
		ADC #6
		STA OAMDATA
		
		LDX #$FF
		LDA nmi_ppuctrl_or_val
		AND #$20
		BEQ @8x16
		LDX #$FD
@8x16:
		STX OAMDATA
		LDA #$20 ; behind background
		STA OAMDATA
		LDA #0
		STA OAMDATA

		LDA temp0
		PHA
		
		LDA #0
		STA temp0
		LDA szh_yloc
		AND #$F8
		SBC #8-1 ; carry is clear
		ASL
		ROL temp0
		ASL
		ROL temp0
		PHA
		LDA temp0
		CLC
		ADC #$20
		STA PPUADDR
		PLA
		STA PPUADDR
		LDA #$FF
		STA PPUDATA

		PLA
		STA temp0
@no_szh_wait_done:
		LDA #$28
		STA PPUADDR
		LDA #$00
		STA PPUADDR
		STA PPUSCROLL
		JSR banksw_chr
		LDA #240-8
		STA PPUSCROLL

		JSR generate_rng_for_obj
		
		LDX nmi_wait_amount
		LDA @wait_tbl,X
		TAX
@hidetop:
		PHA
		PLA
		DEX
		BNE @hidetop
		
		LDA #$1E
		STA $3E01
		RTS
		
@wait_tbl:
		.BYTE 72, 134
		
; ==================================================================================================================================================

; .align 64,$FF
do_szh_poll:
_nmi_szh_yloc_instruction:
		LDA #0
		CMP #$FF
		BEQ @no_szh_wait

@szh_off_poll:
		BIT PPUSTATUS
		BVS @szh_off_poll
		
		JSR prng
		LDA wait_count
		BNE @szh_poll
		JSR game_pal_transition ; Doesn't do anything if `game_background_palette_transition_flag` == $FF
		JSR game_is_chin_dead ; Doesn't do anything if objects are empty
		JSR j_clear_oam
@szh_poll:
		BIT PPUSTATUS
		BVC @szh_poll

		LDX #9
@wait_a_bit:
		DEX
		BPL @wait_a_bit

		LDA #1
		JSR banksw_chr
		
		BIT dialogue_flag
		BPL @dont_do_second_split
		
		LDA #240
		SEC
		SBC szh_yloc
		SBC #240-160+1
		TAX
@wait_scanlines:
		TXA
		LDX #18
@wait_a_scanline:
		DEX
		BNE @wait_a_scanline
		
		PHA
		AND #7
		BNE @no_delay
		NOP
		NOP
		NOP
@no_delay:
		PLA
		TAX

		DEX 
		BNE @wait_scanlines
		
		LDX #13
@wait_more:
		DEX
		BNE @wait_more
		
		LDA #$9A
		ORA nmi_ppuctrl_or_val
		STA @nmi_openbus_safe_load_value_instruction+1
		AND #$3F
		ORA #$20
		STA @nmi_openbus_safe_instruction+2
@nmi_openbus_safe_load_value_instruction:
		LDA #0
@nmi_openbus_safe_instruction:
		STA $3A00
		; LDA #0
		; STA PPUSCROLL
		; STA PPUSCROLL
@no_szh_wait:
@dont_do_second_split:
		RTS
		
; ==================================================================================================================================================
		
generate_rng_for_obj:
		LDX #6
@loop:
		TXA
		PHA
		JSR prng
		PLA
		TAX
		LDA rng_seed+0
		STA objframerng,X
		DEX
		BPL @loop
		RTS
		
; ==================================================================================================================================================

prng:
	; ldX #8
	; lda rng_seed+0
; @l0:
	; asl
	; rol rng_seed+1
	; rol rng_seed+2
	; bcc @l1
	; eor #$1B
	; JMP @l2
; @l1:
	; NOP
	; NOP
; @l2:
	; deX
	; bne @l0
	; sta rng_seed+0
	; cmp #0
	; rts
; prng:
	; rotate the middle byte left
	ldX rng_seed+1 ; will move to seed+2 at the end
	; compute seed+1 ($1B>>1 = %1101)
	lda rng_seed+2
	lsr
	lsr
	lsr
	lsr
	sta rng_seed+1 ; reverse: %1011
	lsr
	lsr
	eor rng_seed+1
	lsr
	eor rng_seed+1
	eor rng_seed+0
	sta rng_seed+1
	; compute seed+0 ($1B = %00011011)
	lda rng_seed+2
	asl
	eor rng_seed+2
	asl
	asl
	eor rng_seed+2
	asl
	eor rng_seed+2
	stX rng_seed+2 ; finish rotating byte 1 into 2
	sta rng_seed+0
	rts
	
; ==================================================================================================================================================
	
j_filter_joy_input:
		LDA curr_prg_bank
		PHA
		LDA #4
		JSR banksw_prg
		JSR filter_joy_input
		PLA
		JMP banksw_prg