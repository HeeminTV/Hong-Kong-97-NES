		DENG_INIT_Y_LOC = 88

game_deng_reset_enemy_death_counter: ; Reset the counter to 30
		LDA #30-1
		STA deng_enemy_defeat_count
		RTS
		
; ==================================================================================================================================================

game_attempt_to_spawn_deng: ; Make an attempt to spawn deng if death counter is negative
		BIT deng_enemy_defeat_count
		BPL @not_spawn
		; JSR game_deng_reset_enemy_death_counter
		LDX #6
@check_another_deng_existence: ; eh i'm lazy to make a flag for Deng
		LDA objid,X
		CMP #20 ; deng_tbl
		BEQ @deng_is_already_there
		CMP #21 ; blinking deng
		BEQ @deng_is_already_there
		DEX
		BPL @check_another_deng_existence

		LDX #6
@find_empty_slot:
		LDA objid,X
		CMP #$FF
		BEQ @empty
		DEX
		BPL @find_empty_slot
		BMI @cant_spawn_deng_in_this_frame
@empty:

		LDA #20 ; deng_tbl
		STA objid,X
		LDA #0
		STA objtimer,X
		STA objvar,X
		STA objdeathtimer,X
		LDA #128
		STA objx,X
		LDA #DENG_INIT_Y_LOC
		STA objy,X
		LDA #8
		STA deng_wall_hit_count
		LDA #31
		STA deng_hp

		LDA #1
		STA game_background_palette_transition_flag
		LDA deng_died_once_flag
		BEQ @first_appear
		INC game_background_palette_transition_flag
@first_appear:
@deng_is_already_there:
@cant_spawn_deng_in_this_frame:
@not_spawn:
		RTS
		
; ==================================================================================================================================================
		
game_check_deng_flag:
		BIT deng_enemy_defeat_count
		BPL @fine_to_spawn
		PLA
		PLA
@fine_to_spawn:
		RTS
		
; ==================================================================================================================================================

; objtimer action
;     0-31    = intro (blinking)
;     32      = idle
;     33-65   = deng wait
;     66-149  = compress player (attack), deng stun
;     150-255 = return to location

; objvar = FxSSSSSS
;     F = facing direction (0 = left, 1 = right)
;     S = bouncing index

_blink:
		LDA objtimer,X
		LSR
		BCC @no_blink
		INC objid,X
@no_blink:
		RTS

game_deng_handler: ; `game_enemy` jumps to here instead
		LDA #20 ; deng_tbl
		STA objid,X

		LDA objtimer,X
		CMP #32
		BCC _blink
		PHP
		PHA
		LDA #28
		JSR game_check_bullet_hit
		BEQ @no_hit
		DEC deng_hp
		BNE @no_die
		PLA
		PLP
		LDA #151
		STA objtimer,X
		JMP @trigger_die
@no_die:
@no_hit:
		PLA
		PLP
		BEQ @idle
		CMP #66
		BCC @do_deng_bounce
		CMP #150
		BCC @press_player
		BEQ @return_to_y_loc
		; CMP #151
		JMP @trigger_die

@idle:
		JSR @do_deng_bounce
		
; Compare with player location
		LDA chin_x_loc
		SEC
		SBC #28
		STA temp0 ; X compare 1
		CLC
		ADC #56
		CMP objx,X
		BCC @not_in_chin_area
		LDA temp0
		CMP objx,X
		BCS @not_in_chin_area
; Player is in range
		; LDA objvar,X
		; ORA #$40
		; STA objvar,X
		; LDA #28
		; STA deng_safe_timer
		; LDA #96
		; STA objtimer,X
		RTS
@not_in_chin_area:
		DEC objtimer,X ; dont let the enemy handler increase the timer
		
; Check if Deng is preparing to press the player
		; LDA objvar,X
		; AND #$40
		; BNE @x_locked

; Go left? or right?
		LDY objx,X
		LDA objvar,X
		BMI @go_right
		DEY
		CPY #48
		STY objx,X
		BCS @done
		JMP @reverse_direction
@done:
		RTS
		
@go_right:
		INY
		CPY #-48
		STY objx,X
		BCC @done
		JMP @reverse_direction
		
; @x_locked:
		; DEC deng_safe_timer
		; BNE @dont_change_to_press_mode_yet
		; LDA #96
		; STA objtimer,X
; @dont_change_to_press_mode_yet:
		; RTS
		
@reverse_direction:
		DEC deng_wall_hit_count
		BEQ @trigger_die
		LDA objvar,X
		EOR #$80
		STA objvar,X
		RTS
		
@do_deng_bounce:
		LDA objvar,X
		AND #$3F
		TAY
		LDA game_sin_tbl,Y
		CLC
		ADC objy,X
		STA objy,X
		INY
		CPY #41
		BCC @no_bounce_tbl_overflow
		LDA #DENG_INIT_Y_LOC
		STA objy,X
		LDY #0
@no_bounce_tbl_overflow:
		STY temp0
		LDA objvar,X
		AND #$C0
		ORA temp0
		STA objvar,X
		RTS

@press_player:
		LDA objy,X
		CLC
		ADC #16
		CMP #192
		BCC @no_y_overflow
		LDA #192
@no_y_overflow:
		STA objy,X
		RTS
		
@return_to_y_loc:
		DEC objtimer,X
		DEC objy,X
		LDA objy,X
		CMP #DENG_INIT_Y_LOC
		BCS @not_yet
		LDA #32-1
		STA objtimer,X
		LDA objvar,X
		AND #$C0
		STA objvar,X
@not_yet:
		RTS
		
@trigger_die:
		; LDA game_background_palette_transition_flag
		; AND #$0F
		; CMP 
		LDY #3
		STY game_background_palette_transition_flag
		; LDA deng_died_once_flag
		; BNE @not_first_death
		; INC game_background_palette_transition_flag
; @not_first_death:
		; STY 
		LDA #$FF
		STA deng_died_once_flag
		; INC objdeathtimer,X
		; INC objdeathtimer,X
		DEY
		STY objdeathtimer,X
		JSR game_deng_reset_enemy_death_counter
		INC deng_enemy_defeat_count ; because of Deng dying himself
		JMP game_car_set_new_wait_timer
		
; ==================================================================================================================================================

game_pal_transition:
		LDA framecounter
		; LSR
		AND #3
		BNE @return
		LDA game_background_palette_transition_flag
		AND #$F0
		CMP #$F0 
		BEQ @trans_done
		
; Something is there
		LDA game_background_palette_transition_flag
		AND #$0F
		TAX
		BEQ @normal
		DEX
		BEQ @boss_first_appear
		DEX
		BEQ @boss_reappear
		BNE @boss_died ; always
@trans_done:
@return:
		RTS
		
@normal:
		LDA #6
		STA pal_id_bg
@trans_finalize:
		LDA #$FF
		STA game_background_palette_transition_flag
		RTS
		
@boss_first_appear:
		JSR @get_hnybble
		LDA @boss_appear_tbl,X
@trans_do:
		BMI @trans_finalize
		STA pal_id_bg
		INX
		TXA
		ASL
		ASL
		ASL
		ASL
		STA temp0
		LDA game_background_palette_transition_flag
		AND #$0F
		ORA temp0
		STA game_background_palette_transition_flag
		RTS
		
@boss_appear_tbl:
		.BYTE 6, 7, 8, 9, 10, $FF
		
@boss_reappear:
		JSR @get_hnybble
		LDA @boss_reappear_tbl,X
		BNE @trans_do ; always
		
@boss_reappear_tbl = @boss_appear_tbl+1;:
		; .BYTE 
		
@boss_died:
		JSR @get_hnybble
		LDA @boss_die_tbl,X
		BNE @trans_do ; always
		
@boss_die_tbl:
		.BYTE 10, 9, 8, 7, $FF
		
@get_hnybble:
		LDA game_background_palette_transition_flag
		LSR
		LSR
		LSR
		LSR
		TAX
		RTS

		; JSR @check_flags
; @check_flags:
		; LDX game_background_palette_transition_flag
		; BEQ @normal
		; DEX
		; BEQ @boss_first_appeared
		
; @normal:
		; LDA #6
		; STA pal_id_bg
		; LDA #$FF
		; STA game_background_palette_transition_var
		; RTS
		
; @boss_first_appeared:
		; LDA #0
		; STA game_background_palette_transition_var
		; RTS