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
	ld [wHighScore + 2], a

InitTitleScreen:
	bankswitch BANK(CommonSpriteTileGraphics)
	ld hl, CommonSpriteTileGraphics
	ld de, vTiles0
	ld bc, $1000
	call CopyBytes

	ld hl, SolarstrikerLogoGraphics
	ld de, vTiles2
	ld bc, $630
	call CopyBytes

	bankswitch BANK(TitleScreenBlockDefinitions)
	ld hl, TitleScreenBlockDefinitions
	ld de, wd000
	ld bc, $80
	call CopyBytes

	ld hl, TitleScreenBackgroundMap
	ld de, wd200
	ld bc, $90
	call CopyBytes

	bankswitch $01
	call ClearBGMap0

	ld bc, $ff0
	ld hl, wShadowOAM
	call ZeroFill

	ld hl, wBackgroundRowPosition
	ld a, $a2
	ld [hli], a
	ld a, $9a
	ld [hl], a
	call DrawInitialBackground

	xor a
	ldh [rSCY], a
	ldh [rSB], a
	ldh [rSC], a
	ld [wVBlankOccurred], a
	ld [wCurrentStage], a
	ld a, $20
	ldh [rSCX], a
	ld a, $20
	ldh [rSCY], a
	ld a, [wHardModeUnlocked]
	or a
	jr nz, .drawPushSelectButton

	ld de, TitleScreenStartPromptTilePackets
	call DrawBackgroundTilePackets
	jr .drawHighScoreSetup

.drawPushSelectButton:
	ld de, TitleScreenStartSelectPromptTilePackets
	call DrawBackgroundTilePackets

.drawHighScoreSetup:
	ld hl, $9a4c
	ld de, wHighScore
	ld b, 7
.drawHighScore:
	ld a, [de]
	or CHARVAL("０")
	ld [hli], a
	inc de
	dec b
	jr nz, .drawHighScore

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
	ld de, HandleTitleScreenInput
	call FindFreeCallbackSlot

	ld hl, TitleScreenMusic
	xor a
	call SetupAudioPlayback

	ld [wCurrentMusicPlaybackSlot], a
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %0111
	ldh [rIE], a
	ld a, %10000111
	ldh [rLCDC], a
	ei

.titleScreenLoop:
	ld a, [wVBlankOccurred]
	and a
	jr z, .titleScreenLoop

	ld a, %0111
	ldh [rIE], a
	ei
	xor a
	ld [wOAMReady], a
	ld a, [wGameStartRequested]
	or a
	jp nz, InitializeNewGame

	call UpdateJoypad
	call ProcessCallbacks
	call BuildShadowOAM
	xor a
	ld [wVBlankOccurred], a
	inc a
	ld [wOAMReady], a
	call TrySoftReset
	or a
	jp nz, SoftReset

	jr .titleScreenLoop
