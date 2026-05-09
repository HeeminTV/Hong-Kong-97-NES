game_bullet: ; Bullet movement handler + Register Object. Hit detection is handled by enemies themselves
		LDX #0
@count:
		LDA bullet_y_loc,X
		CMP #$FF
		BEQ @empty
		INX
		CPX #4
		BNE @count
		BEQ @bulletfull ; always
@empty:
		
		LDA joy_pressed
		AND #JOY_B
		BEQ @player_didnt_shot

; Register new bullet
		LDA chin_y_loc
		CLC
		ADC #16
		STA bullet_y_loc,X
		
		LDA chin_x_loc
		SEC
		SBC #4
		STA bullet_x_loc,X
		
@bulletfull:
@player_didnt_shot:

; Process

		LDX #0
@process_loop:
		LDA bullet_y_loc,X
		CMP #$FF
		BEQ @skipthisslot
		SEC
		SBC #4 ; bullet speed
		BCS @no_outof_screen
		LDA #$FF
@no_outof_screen:
		STA bullet_y_loc,X
@skipthisslot:
		INX
		CPX #4
		BNE @process_loop
		RTS