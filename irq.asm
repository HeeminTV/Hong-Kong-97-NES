IRQ:
		STA $4015
		PHA
		LDA #$00
		STA $4015
		TXA
		PHA
		
_dpcm_count_instruction:
		LDX #0
		CPX #5
		BNE @notlastsample
		LDA #$FF
		STA dpcm_count
@notlastsample:
		LDA _loctbl,X
		STA $4012
		LDA _lentbl,X
		STA $4013
		LDA _banktbl,X
		STA curr_dmc_bank
		LDA #$10
		STA $4015
		
		INC dpcm_count
		
		JSR update_bank_status
		
		PLA
		TAX
		PLA
		RTI