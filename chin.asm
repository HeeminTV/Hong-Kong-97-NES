; ID shouldn't be > 127

		CHIN_ID_IDLE = $00
		CHIN_ID_WALK_LEFT = $01
		CHIN_ID_WALK_RIGHT = $02
		CHIN_ID_WALK_UP = $03
		CHIN_ID_WALK_DOWN = $04

		chin_behav = temp0

game_chin: ; Chin movement handler + Register Object
		LDA joy_hold
		AND #JOY_UP|JOY_DOWN|JOY_LEFT|JOY_RIGHT
		BNE @theres_input
		STA chin_anim
		BEQ @anim_reset_done ; always
@theres_input:
; X, Y loc handling
		LDA joy_hold
		AND #JOY_LEFT
		BEQ @no_left
		LDA chin_x_loc
		CMP #20
		BCC @no_go_left
		DEC chin_x_loc
		DEC chin_x_loc
@no_go_left:
@no_left:
		LDA joy_hold
		AND #JOY_RIGHT
		BEQ @no_right
		LDA chin_x_loc
		CMP #-20
		BCS @no_go_right
		INC chin_x_loc
		INC chin_x_loc
@no_go_right:
@no_right:
		LDA joy_hold
		AND #JOY_UP
		BEQ @no_up
		LDA chin_y_loc
		CMP #16
		BCC @no_go_up
		DEC chin_y_loc
		DEC chin_y_loc
@no_go_up:
@no_up:
		LDA joy_hold
		AND #JOY_DOWN
		BEQ @no_down
		LDA chin_y_loc
		CMP #208
		BCS @no_go_down
		INC chin_y_loc
		INC chin_y_loc
@no_go_down:
@no_down:

; Animation counter reset handling
		
; if horizontal_pressed:
    ; animation_count = 0
; elif vertical_pressed:
    ; if not horizontal_holding:
        ; animation_count = 0

		LDA joy_pressed
		AND #JOY_LEFT|JOY_RIGHT
		BEQ @lr_not_pressed
		LDA #0
		STA chin_anim
		BEQ @anim_reset_done ; always
@lr_not_pressed:
		LDA joy_pressed
		AND #JOY_UP|JOY_DOWN
		BEQ @ud_not_pressed
		
		LDA joy_hold
		AND #JOY_LEFT|JOY_RIGHT
		BNE @lr_holding
		STA chin_anim
@lr_holding:
@ud_not_pressed:
@anim_reset_done:

; Animation decision

; if horizontal_holding:
    ; animation_id = ID_WALK_SIDE
; elif effective_joy & (UP | DOWN):
    ; animation_id = ID_WALK_VERTICAL
; else:
    ; animation_id = ID_IDLE
		
		LDA joy_hold
		AND #JOY_LEFT
		BEQ @not_l_hold
		LDA #CHIN_ID_WALK_LEFT
		BPL @behav_decided ; always
@not_l_hold:
		LDA joy_hold
		AND #JOY_RIGHT
		BEQ @not_r_hold
		LDA #CHIN_ID_WALK_RIGHT
		BPL @behav_decided ; always
@not_r_hold:

		LDA joy_hold
		AND #JOY_UP
		BEQ @not_u_hold
		LDA #CHIN_ID_WALK_UP
		BPL @behav_decided ; always
@not_u_hold:
		LDA joy_hold
		AND #JOY_DOWN
		BEQ @not_d_hold
		LDA #CHIN_ID_WALK_DOWN
		BPL @behav_decided ; always
@not_d_hold:
		LDA #CHIN_ID_IDLE
@behav_decided:
		; STA chin_behav
		; LDA chin_behav
		; STA $7F
		; CMP #CHIN_ID_IDLE
		; BEQ @chin_idle
		TAX
		LDA #>(@anim_done-1)
		PHA
		LDA #<(@anim_done-1)
		PHA

		CPX #CHIN_ID_WALK_LEFT
		BEQ @chin_walk_left
		CPX #CHIN_ID_WALK_RIGHT
		BEQ @chin_walk_right
		CPX #CHIN_ID_WALK_UP
		BEQ @chin_walk_up
		CPX #CHIN_ID_WALK_DOWN
		BEQ @chin_walk_down

		LDA #9
		RTS
@anim_done:
		STA objid+7
		LDA chin_x_loc
		STA objx+7
		LDA chin_y_loc
		STA objy+7
		
		LDA chin_drug_timer
		AND #2
		BEQ @no_blinking_from_drug
		LDA #25
		STA objid+7
@no_blinking_from_drug:
		
		; INC chin_anim
		RTS
		
; @chin_idle:
		; LDA #9
		
@chin_walk_left:
		LDX chin_anim
		LDA @side_walk_pattern,X
		INX
		CPX #26
		BCC @not_anim_overflow
		LDX #0
@not_anim_overflow:
		STX chin_anim
		CLC
		ADC #9
		RTS
		
@chin_walk_right:
		JSR @chin_walk_left
		ORA #$80
		RTS
		
@chin_walk_down:
		; JSR game_get_flip_constant
		JSR @game_get_chin_flip_constant
		ORA #9
		RTS

@chin_walk_up:
		JSR @game_get_chin_flip_constant
		ORA #15
		RTS
		
@side_walk_pattern: ; 26 long
		.BYTE 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 4, 4, 5, 5, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3
		
@game_get_chin_flip_constant:
		LDA chin_anim
		INC chin_anim
		AND #8
		ASL
		ASL
		ASL
		ASL
		EOR #$80
		RTS
		
; ==================================================================================================================================================

game_is_chin_dead: ; Collision detection with enemies
; Decrease drug timer
		LDA framecounter
		LSR
		BCS @dont_decrease_drug
		LDA chin_drug_timer
		BEQ @dont_decrease_drug
		DEC chin_drug_timer
@dont_decrease_drug:
		LDA chin_drug_timer
		BEQ @drug_is_not_present
		RTS
		; LSR
		; BCS @no_blinking
		; LDA #25
		; STA objid+7
; @no_blinking:
@drug_is_not_present:
; Check with normal enemies
		LDX #6
@normal_check:
		LDA objid,X
		CMP #$FF
		BEQ @not_this_slot
		LDY objdeathtimer,X
		BNE @not_this_slot
		LDY #11
		STY temp4
		LDY #22
		STY temp5
		CMP #20
		BNE @not_deng_1
@deng:
		ASL temp4
		ASL temp5
		ASL temp4
		ASL temp5
		JMP @deng_check_done
@not_deng_1:
		CMP #21
		BEQ @deng
@deng_check_done:
		CMP #19
		BNE @not_car
		ASL temp4
		ASL temp5
@not_car:
; Actual check
		LDA objx,X
		SEC
		SBC temp4
		STA temp0 ; X compare 1
		CLC
		ADC temp5
		STA temp1 ; X compare 2
		LDA objy,X
		SEC
		SBC #24
		STA temp2 ; Y compare 1
		CLC
		ADC #48
		STA temp3 ; Y compare 2
		
		JSR @check_range
@not_this_slot:
		DEX
		BPL @normal_check
		
; Check guitarboy bullets
		LDX #4
@guitarboy_check:
		LDA enemy_guitarboy_bullet_y_loc,X
		CMP #$FF
		BEQ @not_this_slot_2
		SEC
		SBC #4
		STA temp2
		CLC
		ADC #12
		STA temp3
		LDA enemy_guitarboy_bullet_x_loc,X
		SEC
		SBC #4
		STA temp0
		CLC
		ADC #12
		STA temp1
		
		JSR @check_range
; @not_guitarboy:
@not_this_slot_2:
		DEX
		BPL @guitarboy_check
		
		LDA enemy_drop_type
		CMP #$FF
		BEQ @no_drops
		LDA enemy_drop_x_loc
		SEC
		SBC #16
		STA temp0
		CLC
		ADC #32
		STA temp1
		LDA enemy_drop_y_loc
		SEC
		SBC #16
		STA temp2
		CLC
		ADC #32
		STA temp3
		
		LDA chin_x_loc
		CMP temp0
		BCC @didnt_receive_drop
		CMP temp1
		BCS @didnt_receive_drop
		LDA chin_y_loc
		CMP temp2
		BCC @didnt_receive_drop
		CMP temp3
		BCS @didnt_receive_drop
		LDA #$FF
		LDX enemy_drop_type
		STA enemy_drop_type
		BEQ game_die
		LDA #480/2
		STA chin_drug_timer
@didnt_receive_drop:
@no_drops:
		RTS
		
@check_range:
		LDA chin_x_loc
		CMP temp0
		BCC @not_touch
		CMP temp1
		BCS @not_touch
		LDA chin_y_loc
		CMP temp2
		BCC @not_touch
		CMP temp3
		BCS @not_touch
		PLA
		PLA
		JMP game_die
@not_touch:
		RTS
		
; ==================================================================================================================================================

game_die:
		; .BYTE $02
		; PLA
		; PLA
		; JSR fadeout
; @loop:
		; JMP @loop
		LDA #$FF
		STA chin_died_flag
		RTS