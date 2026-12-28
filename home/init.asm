_Start:
	bankswitch $01
	call DisableLCD
	di
	call WriteOAMDMACodeToHRAM
	call InitSound

	ld bc, $10
	ld hl, wcff0
	call ZeroFill

	ld a, 2
	ld [wTopScore + 2], a

InitTitleScreen:
	bankswitch BANK(unkImage_002_4000)
	ld hl, unkImage_002_4000
	ld de, vTiles0
	ld bc, $1000
	call CopyBytes

	ld hl, SolarstrikerLogoGraphics
	ld de, vTiles2
	ld bc, $630
	call CopyBytes

	bankswitch BANK(unkData_003_58b0)
	ld hl, unkData_003_58b0
	ld de, wd000
	ld bc, $80
	call CopyBytes

	ld hl, unkData_003_5930
	ld de, wd200
	ld bc, $90
	call CopyBytes

	bankswitch $01
	call ClearBGMap0

	ld bc, $ff0
	ld hl, wc000
	call ZeroFill

	ld hl, wMapSourcePtr
	ld a, $a2
	ld [hli], a
	ld a, $9a
	ld [hl], a
	call BuildTilemap

	xor a
	ldh [rSCY], a
	ldh [rSB], a
	ldh [rSC], a
	ld [wFrameReady], a
	ld [wCurrentStage], a
	ld a, $20
	ldh [rSCX], a
	ld a, $20
	ldh [rSCY], a
	ld a, [wcffc]
	or a
	jr nz, .asm_01e7

	ld de, TitleStartPromptTextRLE
	call DecompressCompressedMap
	jr .asm_01ed

.asm_01e7
	ld de, TitleSelectPromptTextRLE
	call DecompressCompressedMap

.asm_01ed:
	ld hl, $9a4c
	ld de, wTopScore
	ld b, 7
.copy_digit
	ld a, [de]
	or CHARVAL("０")
	ld [hli], a
	inc de
	dec b
	jr nz, .copy_digit

	ld a, %11100100
	ldh [rBGP], a
	ldh [rOBP0], a
	ld a, %01000000
	ldh [rOBP1], a

	ld a, %10001000
	ldh [rLYC], a
	ld a, %01000000
	ldh [rSTAT], a
	xor a
	ldh [rTMA], a
	ldh [rIF], a
	ld de, Func_04f5
	call FindFreeCallbackSlot

	ld hl, unkHeader_001_5ddb
	xor a
	call Call_001_49aa

	ld [wCurrentMusic], a
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %0111
	ldh [rIE], a
	ld a, %10000111
	ldh [rLCDC], a
	ei

.asm_0231
	ld a, [wFrameReady]
	and a
	jr z, .asm_0231

	ld a, %0111
	ldh [rIE], a
	ei
	xor a
	ld [wVBlankEnabled], a
	ld a, [wStartGameFlag]
	or a
	jp nz, InitGameplay

	call UpdateJoypad
	call ProcessCallbacks
	call BuildOAMFromEntities
	xor a
	ld [wFrameReady], a
	inc a
	ld [wVBlankEnabled], a
	call TrySoftReset
	or a
	jp nz, SoftReset

	jr .asm_0231
