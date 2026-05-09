	;variables in page 0
	.enum chr_base

ColorCount .dsb 4 ;number of colors that can follow each color
NextColor0 .dsb 4 ;first color that can follow each color
NextColor1 .dsb 4 ;second color that can follow each color
NextColor2 .dsb 4 ;third color that can follow each color

SpecifiedColor ;color necessary to find all the colors that follow a color
TempBit .dsb 1 ;temporally holds a bit when reading 2 from the stream
CurrentColor ;color that can be followed by other colors
CurrentRow .dsb 1 ;backup of the index of the row being worked on

; InputStream .dsb 2 ;pointer to the data being decompressed
TileCount .dsb 2 ;number of tiles to decompress
BitBuffer .dsb 1 ;buffer of bits comming from the stream

Plane0 .dsb 1 ;lower plane of a tile's row
Plane1 .dsb 1 ;upper plane of a tile's row
PlaneBuffer .dsb 8 ;buffer that holds the second plane until it's time to output it

TileIncCount: .dsb 1

	.ende
	
	InputStream = temp_ptr
	
MACRO read_bit
	asl BitBuffer
	bne @return
	lda (InputStream), y
	iny
	bne @l0
	inc InputStream+1
@l0:
	rol
	sta BitBuffer

@return:
ENDM

MACRO read_2_bits
	read_bit
	rol TempBit
	read_bit
	lda TempBit
	rol
	and #$03
ENDM

;decompresses a group of tiles from PRG-ROM to CHR-RAM
Decompress:
	; LDA #0
	; TAY
	; JSR banksw_chr

	;clear the bit buffer
	lda #$80
	sta BitBuffer

	;copy the tile count from the stream
	ldy #$00
	STY TileIncCount
	lda (InputStream), y
	sta TileCount+1
	INY
	lda (InputStream), y
	sta TileCount+0
	iny

-StartBlock:

	;start by specifying how many colors can follow color 3 and listing all of them
	ldx #$03

-ProcessColor:

	;copy from the stream the number of colors that can follow the current one
	; jsr +Read2Bits
	read_2_bits
	sta ColorCount, x

	;go process the next color if the current one is only followed by itself
	beq +AdvanceColor

	;read from the stream the one color necessary to figure all of them out
	lda #$01
	sta SpecifiedColor
	read_bit
	bcc +
	inc SpecifiedColor
	read_bit
	bcc +
	inc SpecifiedColor
+	cpx SpecifiedColor
	bcc +ListColors
	dec SpecifiedColor

+ListColors:

	;assume the color is going to be listed
	lda SpecifiedColor
	pha

	;go list the color if it's the only one that can follow the current one
	lda ColorCount, x
	cmp #$02
	bcc +List1Color

	;keep the color from being listed if only 2 colors follow the current one
	bne +FindColors
	pla

+FindColors:

	;save a copy of the current color so that values can be compared to it
	stx CurrentColor

	;find the 2 colors that are not the current one or the specified one
	lda #$00
-	cmp SpecifiedColor
	beq +
	cmp CurrentColor
	beq +
	pha
	sec
+	adc #$00
	cmp #$04
	bne -

	;skip listing the third color if only 2 can follow the current one
	lda ColorCount, x
	cmp #$02
	beq +List2Colors

	;write the third color that can follow the current one
	pla
	sta NextColor2, x

+List2Colors:

	;write the second color that can follow the current one
	pla
	sta NextColor1, x

+List1Color:

	;write the first color that can follow the current one
	pla
	sta NextColor0, x

+AdvanceColor:

	;move on to the next color if there are still colors left
	dex
	; bpl -ProcessColor
	JPL -ProcessColor

	;pretend that all pixels of the previous row used color 0
	lda #$00
	sta Plane0
	sta Plane1

-DecodeTile:

	;prepare to decode 8 rows
	ldx #$07

-DecodeRow:

	;decide between repeating the previous row or decoding a new one
	read_bit
	; bcs +WriteRow
	JCS +WriteRow

	;prepare the flag that will indicate the end of the row
	lda #$01
	sta Plane1

	;remember which row is being decoded
	stx CurrentRow

	;read a pixel from the stream and draw it
	; jsr +Read2Bits
	read_2_bits
	bpl +DrawNewPixel

-CheckCount:

	;go draw the pixel if its color can't be followed by any other
	lda ColorCount, x
	; beq +RepeatPixel
	JEQ +RepeatPixel

	;decide between repeating the previous pixel or decoding a new one
	read_bit
	; bcs +RepeatPixel
	JCS +RepeatPixel

	;skip if more than one color can follow the current one
	lda ColorCount, x
	cmp #$01
	bne +DecodeColor

	;go draw the only color that follows the current one
	lda NextColor0, x
	bcs +DrawNewPixel

+DecodeColor:

	;decode a pixel from the stream
	read_bit
	bcs +
	lda NextColor0, x
	bcc +DrawNewPixel
+	lda ColorCount, x
	cmp #$03
	bcc +
	read_bit
	bcs ++
+	lda NextColor1, x
	bcc +DrawNewPixel
++	lda NextColor2, x

+DrawNewPixel:

	;make a copy of the pixel for the next iteration
	tax

-DrawPixel:

	;draw the pixel to the row
	lsr
	rol Plane0
	lsr
	rol Plane1

	;go process the next pixel if the row isn't done
	bcc -CheckCount

	;restore the index of the row
	ldx CurrentRow

+WriteRow:

	;output the fist plane of the row and buffer the second one
	lda Plane0
	sta $2007
	lda Plane1
	sta PlaneBuffer, x

	;move on to the next row if there are still rows left
	dex
	; bpl -DecodeRow
	JPL -DecodeRow

	;output the second plane of the tile
	; ldx #$07
; -	lda PlaneBuffer, x
	i=7
REPT 8
	LDA PlaneBuffer+i
	sta $2007
	i=i-1
ENDR
	; dex
	; bpl -

	;return if there are no more tiles to decode
	; dec TileCount
	
	INC TileIncCount+0
	BNE @no_inc
	LDA #1
	JSR banksw_chr
	LDA #$00
	STA PPUADDR
	STA PPUADDR
@no_inc:

	DEC TileCount+0
	LDA TileCount+0
	CMP #$FF
	BNE @not_dech
	DEC TileCount+1
@not_dech:
	LDA TileCount+0
	ORA TileCount+1
	beq +Return

	;decide between decoding another tile or starting a new block
	read_bit
	; bcc -DecodeTile
	; bcs @nodecode
	; JMP -DecodeTile
; @nodecode:
	JCC -DecodeTile
	jmp -StartBlock

+RepeatPixel:

	;go draw a pixel of the same color as the previous one
	txa
	; bpl -DrawPixel
	JPL -DrawPixel
	read_2_bits

; +Read2Bits:

	;read 2 bits from the stream and return them in the accumulator
	; read_bit
	; rol TempBit
	; read_bit
	; lda TempBit
	; rol
	; and #$03
+Return:
	rts

; +ReadBit:

	; read a bit from the stream and return it in the carry flag
	; asl BitBuffer
	; bne +Return
; +	lda (InputStream), y
	; iny
	; bne +
	; inc InputStream+1
; +	rol
	; sta BitBuffer

; +Return:

	;return
	; rts