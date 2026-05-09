game_car_set_new_wait_timer: ; Force updating the spawn timer to a random value
		LDA rng_seed+2
		CLC
		ADC #<512
		STA car_wait_timer+0
		LDA #0
		ADC #>512
		STA car_wait_timer+1
		RTS
		
; ==================================================================================================================================================

game_attempt_to_spawn_car: ; Attempt to spawn a car. The actual handling is done in `enemies.asm`
		JSR game_check_deng_flag
		LDA car_wait_timer+0
		SEC
		SBC #1
		STA car_wait_timer
		LDA car_wait_timer+1
		SBC #0
		STA car_wait_timer+1
		ORA car_wait_timer+0
		BNE @not_spawn_yet
; Attempt to spawn
		INC car_wait_timer+0
		LDX #6
@check_empty_slot_loop:
		LDA objid,X
		CMP #$FF
		BEQ @empty
		DEX
		BPL @check_empty_slot_loop
		BMI @reserve_for_next_attempt ; No empty slots were found. Try next time
@empty:
		LDA #19 ; car_tbl
		STA objid,X
		LDA #255
		STA objx,X
		LDA #0
		STA objtimer,X
		STA objdeathtimer,X

		LDY car_loc
		LDA @loc_tbl,Y
		STA objy,X
		INY
		CPY #3
		BCC @car_loc_didnt_exceed
		LDY #0
@car_loc_didnt_exceed:
		STY car_loc
		JSR game_car_set_new_wait_timer
		; STA $47FF
@reserve_for_next_attempt:
@not_spawn_yet:
		RTS
		
@loc_tbl:
		.BYTE 192, 48, 128