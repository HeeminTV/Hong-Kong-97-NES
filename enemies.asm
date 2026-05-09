game_spawn_enemies: ; Only 'spawn' enemies. Handling is done by other routine.
; Do every 32 fps otherwise return right away.
		LDA framecounter
		AND #$20
		BNE @dont_spawn_in_this_frame
		JSR game_check_deng_flag
; Get empty slot.
		LDX #6
@find_empty_slot:
		LDA objid,X
		CMP #$FF
		BEQ @empty
		DEX
		BPL @find_empty_slot
		; BMI @no_more_slot ; always
		RTS
@empty:
		LDA objframerng,X
		CMP #200
		BCC @dont_spawn_in_this_frame
		AND #7
		TAY
		; CMP #3
		; BCC @no_3
		; LDA #0
; @no_3:
		LDA @random_enemy_tbl,Y
		BPL @spawn ; always
@dont_spawn_in_this_frame:
; @no_more_slot:
		RTS
		
@random_enemy_tbl:
		.BYTE 0, 0, 0, 0, 1, 1, 2, 2
		
@spawn: ; A = enemy type
		CLC
		ADC #16
		STA objid,X

		LDA rng_seed+0
		CMP #12
		BCS @x_min_ok
		LDA #12
		BCC @x_clip_done ; always
@x_min_ok:
		CMP #-12
		BCC @x_max_ok
		LDA #-12
		BCS @x_clip_done ; always
@x_max_ok:
@x_clip_done:
		STA objx,X

		LDA #248
		STA objy,X
		LDA #0
		STA objtimer,X
		STA objvar,X
		STA objdeathtimer,X
		RTS
		
; ==================================================================================================================================================

game_enemies: ; Actually handle enemies
		LDX #6
@loop:
		LDA objid,X
		CMP #$FF
		BEQ @emptyslot
		SBC #16-1 ; carry is clear
		ASL
		TAY
		LDA objdeathtimer,X
		BNE @obj_is_dying

		; LDA #$4C
		; STA temp_ptr+0
		LDA @obj_handler_ptr+0,Y
		STA temp_ptr+0
		LDA @obj_handler_ptr+1,Y
		STA temp_ptr+1
		LDA #>(@returnaddr-1)
		PHA
		LDA #<(@returnaddr-1)
		PHA
		JMP (temp_ptr)
		; JSR temp_ptr
@returnaddr:
		INC objtimer,X
; Check if the enemy got out of screen
		LDA objy,X
		CMP #240
		BCC @dont_kill_object
		CMP #248
		BCS @dont_kill_object
		LDA #$FF
		STA objid,X
@dont_kill_object:
@emptyslot:
		DEX
		BPL @loop
		; RTS
		JMP game_fall_guitarboy_bullets
		
@obj_is_dying:
		CMP #1
		BNE @not_first_frame_of_dying
		
; Spawn enemy drops
		LDA rng_seed+1
		CMP #192
		BCC @dont_spawn_drop
		JSR game_try_to_spawn_drop
@dont_spawn_drop:
		LDA objdeathtimer,X
@not_first_frame_of_dying:
		CMP #32
		BCS @deadbody
		
		LDA objdeathtimer,X
		AND #$04
		ASL
		ASL
		ASL
		ASL
		ASL
		ORA #24
		STA objid,X
		BNE @obj_is_dying_done ; always
@deadbody:
		CMP #128+32
		BCS @objdie
		LSR
		BCC @no_blink
		LDA #25 ; blinking
		STA objid,X
		BNE @obj_is_dying_done ; always
@no_blink:
		LDA #26 ; dead
		STA objid,X
		BNE @obj_is_dying_done ; always
@objdie:
		; JSR game_deng_reset_enemy_death_counter
		DEC deng_enemy_defeat_count
		LDA #$FF
		STA objid,X
@obj_is_dying_done:
		INC objdeathtimer,X
		JMP @returnaddr
		
; ==================================================================================================================================================

@obj_handler_ptr:
		.WORD @jjolbyeong
		.WORD @wavy_idiot
		.WORD @guitarboy
		.WORD @car
		.WORD game_deng_handler ; `deng.asm`
		.WORD game_deng_handler ; for blinking Deng
		
@jjolbyeong:
		JSR game_check_bullet_hit_and_kill
		INC objy,X
		; LDA #8
		JMP @game_flip_object
		
@wavy_idiot:
		JSR game_check_bullet_hit_and_kill
		LDY objvar,X
		LDA game_sin_tbl,Y
		CLC
		ADC objx,X
		STA objx,X
		
		INC objvar,X
		LDA objvar,X
		CMP #41
		BCC @wavy_idiot_no_timer_overflow
		LDA #0
		STA objvar,X
@wavy_idiot_no_timer_overflow:
		INC objy,X
		INC objy,X
		; LDA #8
		JMP @game_flip_object

@guitarboy:
		JSR game_check_bullet_hit_and_kill
		LDA chin_x_loc
		SEC
		SBC #8
		STA temp0 ; X compare 1
		CLC
		ADC #16
		STA temp1 ; X compare 2
		
		LDA objx,X
		CMP temp0
		BCC @guitarboy_no_player_area
		LDA objx,X
		CMP temp1
		BCS @guitarboy_no_player_area
		LDA objtimer,X
		ORA #$90
		STA objtimer,X
@guitarboy_no_player_area:
		LDA objvar,X
		AND #$80
		STA temp0
		LDA objvar,X
		LSR
		LSR
		LSR
		; LSR
		ORA temp0
		LSR temp0
		ORA temp0
		LSR temp0
		ORA temp0
		; LSR temp0
		; ORA temp0
		JSR game_2scomplement_x_add_and_kill_if_it_got_out_of_screen
		; CLC
		; ADC objx,X
		; STA objx,X
		
		; LDA objx,X
		CMP chin_x_loc
		BCS @decrease_vel
		INC objvar,X
		; BCC @wavy_idiot_no_timer_overflow ; always
		BCC @clip_vel ; always
@decrease_vel:
		DEC objvar,X
		; BCS @wavy_idiot_no_timer_overflow ; always
		
@clip_vel:
		LDA objvar,X
		BMI @negativevel
		CMP #4*8
		BCC @no_positive_clip
		LDA #4*8
@no_positive_clip:
@no_negative_clip:
@negative_clip_done:
		STA objvar,X
		
		LDA objtimer,X
		AND #$80
		STA temp0
		BEQ @no_shoot_bullet

		LDA objtimer,X
		AND #$1F
		BNE @no_shoot_bullet
		; JSR @make_bullet
		LDY #4
@find_empty_bullet_slot:
		LDA enemy_guitarboy_bullet_y_loc,Y
		CMP #$FF
		BEQ @empty_bullet
		DEY
		BPL @find_empty_bullet_slot
		BMI @no_shoot_bullet
@empty_bullet:
		LDA objx,X
		STA enemy_guitarboy_bullet_x_loc,Y
		LDA objy,X
		STA enemy_guitarboy_bullet_y_loc,Y
@no_shoot_bullet:
		; LDA #$FF
		; CMP enemy_guitarboy_bullet_y_loc,X
		; BEQ @this_bullet_slot_does_not_exit
		; DEC enemy_guitarboy_bullet_y_loc,X
		; BNE @not_bullet_kill
		; STA enemy_guitarboy_bullet_y_loc,X
; @this_bullet_slot_does_not_exit:
; @not_bullet_kill:

		LDA objtimer,X
		CLC
		ADC #1
		AND #$1F
		ORA temp0
		SEC
		SBC #1
		STA objtimer,X
		JMP @wavy_idiot_no_timer_overflow

@negativevel:
		CMP #-(4*8)
		BCS @no_negative_clip
		LDA #-(4*8)
		BMI @negative_clip_done ; always
; @no_negative_clip:
		; STA temp0
		; LDA #0
		; SEC
		; SBC temp0
		; BMI @negative_clip_done ; always
		
; @make_bullet:
		; LDA enemy_guitarboy_bullet_1_y_loc,X
		; CMP #$FF
		
		
@car:
		LDA objtimer,X
		BMI @faster
		DEC objx,X
		BEQ @car_got_out_of_screen
		RTS
@faster:
		LDA objx,X
		SEC
		SBC #4
		BCC @car_got_out_of_screen
		STA objx,X
		RTS
		
@car_got_out_of_screen:
		LDA #$FF
		STA objid,X
		RTS

@game_flip_object:
		LDA objtimer,X
		AND #8
		BEQ @noflip
		LDA objid,X
		ORA #$80
@noflip_done:
		STA objid,X
		; INC objtimer,X
		RTS
@noflip:
		LDA objid,X
		AND #$7F
		BPL @noflip_done ; always
		
; ==================================================================================================================================================

game_check_bullet_hit_and_kill:
		LDA #8
		JSR game_check_bullet_hit
		BEQ @no_hit
		; ORA objid,X
		; STA objid,X
		INC objdeathtimer,X
		PLA
		PLA
@no_hit:
		RTS
		
; ==================================================================================================================================================

game_check_bullet_hit: ; Check if the enemy got hit by one of the four bullets, the result is stored as zero flag.
		STA temp4
		ASL
		STA temp5
		LDY #3
@bullet_check_loop:
		LDA bullet_y_loc,Y
		CMP #$FF
		BEQ @bullet_not_exit
		; STA $47FF
		; SEC
		; SBC #8-1 ; carry is clear
		SEC
		SBC temp4
		STA temp2 ; Y compare 1
		CLC
		ADC temp5
		STA temp3 ; Y compare 2
		LDA bullet_x_loc,Y
		SEC
		SBC temp4
		STA temp0 ; X compare 1
		CLC
		ADC temp5
		STA temp1 ; X compare 2
		
		LDA objx,X
		CMP temp0
		BCC @not_hit
		CMP temp1
		BCS @not_hit

		LDA objy,X
		CMP temp2
		BCC @not_hit
		CMP temp3
		BCS @not_hit
		LDA #$FF
		STA bullet_y_loc,Y
		RTS
		; STA objid,X
		; BNE @bullet_check_done ; always
@not_hit:
@bullet_not_exit:
		DEY
		BPL @bullet_check_loop
		INY
		TYA
@bullet_check_done:
		RTS
		
; ==================================================================================================================================================

game_2scomplement_x_add_and_kill_if_it_got_out_of_screen:
		BMI @subtract
		CLC
		ADC objx,X
		BCC @add_normally
@kill_obj:
		PLA
		PLA
		LDA #$FF
		STA objid,X
		RTS
@add_normally:
@subtract_normally:
		STA objx,X
		RTS
@subtract:
		EOR #$FF
		STA temp0
		; STA $47FF
		LDA objx,X
		SEC
		SBC temp0
		BCS @subtract_normally
		BCC @kill_obj ; always
		; JMP @add_normally
		
; ==================================================================================================================================================

game_sin_tbl: ; Original ROM offset 0x272D
		.BYTE $FF, $FF, $FF, $FF, $FE, $FE, $FE, $FE
		.BYTE $FC, $FC, $FC, $FC, $FE, $FE, $FE, $FE
		.BYTE $FF, $FF, $FF, $FF, $01, $01, $01, $01
		.BYTE $02, $02, $02, $02, $04, $04, $04, $04
		.BYTE $02, $02, $02, $02, $01, $01, $01, $01
		.BYTE $00
		
; ==================================================================================================================================================

game_fall_guitarboy_bullets:
		LDX #4
@loop:
		LDA #$FF
		CMP enemy_guitarboy_bullet_y_loc,X
		BEQ @this_bullet_slot_does_not_exit
		LDA enemy_guitarboy_bullet_y_loc,X
		CLC
		ADC #3
		CMP #240
		BCC @not_bullet_kill
		LDA #$FF
@not_bullet_kill:
		STA enemy_guitarboy_bullet_y_loc,X
@this_bullet_slot_does_not_exit:
		DEX
		BPL @loop
		RTS