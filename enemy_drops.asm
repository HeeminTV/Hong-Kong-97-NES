game_try_to_spawn_drop: ; Check if the slot is empty and spawn at the current enemy's position
		LDA enemy_drop_type
		CMP #$FF
		BNE @slot_is_used
		
		LDY #1
		LDA rng_seed+1
		AND #3
		BEQ @drug
		DEY
@drug:
		STY enemy_drop_type

		LDA #0
		STA enemy_drop_anim
		LDA objx,X
		STA enemy_drop_x_loc
		LDA objy,X
		STA enemy_drop_y_loc
@slot_is_used:
		RTS

game_enemy_drops: ; Process drops from enemy
		LDX enemy_drop_type
		CPX #$FF
		BEQ @no_drop
		
		LDY enemy_drop_anim
		
		CPX #1
		BEQ @drug_anim
		
		TYA
		LSR
		LSR
		JMP @mine_anim_done
@drug_anim:
		; LDA enemy_drop_anim
		TYA
		STA temp0
		LSR
		LSR
		TAY
		LDA @drug_anim_tbl,Y
		LDY temp0
@mine_anim_done:
		STA objid+8

		LDA enemy_drop_x_loc
		STA objx+8

		LDY enemy_drop_y_loc
		STY objy+8
		
		INC enemy_drop_anim
		LDA enemy_drop_anim
		CMP @enemy_anim_limit_tbl,X
		BCC @no_anim_overflow
		LDA #0
		STA enemy_drop_anim
@no_anim_overflow:
		INY
		CPY #240
		BCS @kill_drop
		STY enemy_drop_y_loc
		RTS

@no_drop:
		STX objid+8
		RTS
		
@enemy_anim_limit_tbl:
		.BYTE 6*4, 12*4
		
@drug_anim_tbl:
		.BYTE 27, 28, 29, 30
		.BYTE 29|$80, 28|$80, 27|$80
		.BYTE 28|$C0, 29|$C0, 30|$40 ; not a mistake
		.BYTE 29|$40, 28|$40
		
@kill_drop:
		LDA #$FF
		STA enemy_drop_type
		RTS