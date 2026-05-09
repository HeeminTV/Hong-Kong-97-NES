		.BYTE $4E, $45, $53, $1A, $20, $00, $F0, $60, $00, $00, $00, $00, $00, $00, $00, $00 ; Header
		
MACRO insert_dpcm_p1
		incbin "0x0F_new.dmc", $0000, $3000
ENDM

MACRO insert_dpcm_p2
		incbin "0x0F_new.dmc", $3000
ENDM
		
.base $8000 ; bank 0, DPCM 0
		incbin "temp_build\output.bin", $0000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 1, DPCM 0
		incbin "temp_build\output.bin", $4000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 2, DPCM 0
		incbin "temp_build\output.bin", $8000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 3, DPCM 0
		incbin "temp_build\output.bin", $C000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 4, DPCM 0
		incbin "temp_build\output.bin", $10000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 5, DPCM 0
		incbin "temp_build\output.bin", $14000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 6, DPCM 0
		incbin "temp_build\output.bin", $18000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 7, DPCM 0
		incbin "temp_build\output.bin", $1C000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p1
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF



.base $8000 ; bank 0, DPCM 1
		incbin "temp_build\output.bin", $0000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 1, DPCM 1
		incbin "temp_build\output.bin", $4000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 2, DPCM 1
		incbin "temp_build\output.bin", $8000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 3, DPCM 1
		incbin "temp_build\output.bin", $C000, $4000
.base $C000
		insert_dpcm_p2
; .org $E896,$FF
		; incbin "temp_build\output.bin", $21000
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 4, DPCM 1
		incbin "temp_build\output.bin", $10000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 5, DPCM 1
		incbin "temp_build\output.bin", $14000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 6, DPCM 1
		incbin "temp_build\output.bin", $18000, $4000
.pad $C000,$FF
.base $C000
		insert_dpcm_p2
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF

.base $8000 ; bank 7, DPCM 1
		incbin "temp_build\output.bin", $1C000, $4000
.base $C000
		insert_dpcm_p2
.org $E896,$FF
		incbin "temp_build\output.bin", $21000
.pad $F000,$FF
.base $F000
		incbin "temp_build\output.bin", $20000, $1000
.pad $10000,$FF