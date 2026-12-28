InitGameplay:
	call DisableLCD
	di
	call ClearBGMap0

	ld bc, $20
	ld hl, vBGMap1
	call ZeroFill

	ld de, StageTilePointers
	call LoadStageTileset

	ld de, StageMapPointers
	call LoadStageMaps

	ld hl, wMapSourcePtr
	ld de, $9b82
	ld a, e
	ld [hli], a
	ld [hl], d
	call BuildTilemap

	ld de, CompressedStageOverlayRLE
	call DecompressCompressedMap

	ld de, wHudLabel
	ld hl, ScoreText
	ld b, 5
.copyText
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copyText

	ld de, $8807
	ld hl, rWY
	ld a, d
	ld [hli], a
	ld [hl], e

	ld de, $6030
	ld hl, rSCY
	ld a, d
	ld [hli], a
	ld [hl], e
	ld de, SpawnPlayerEntity
	call FindFreeCallbackSlot
	ld de, PowerUpDropTimer
	call FindFreeCallbackSlot
	ld de, UpdatePlayerDeathState
	call FindFreeCallbackSlot
	ld de, StartStageScript
	call FindFreeCallbackSlot

	ld b, 3
.asm_05b2
	push bc
	ld de, SpawnPowerUpPickup
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .asm_05b2

	xor a
	ld [wPlayerJoypad], a
	ld [wFrameReady], a
	ld [wca54], a

	ld a, %11100111
	ldh [rLCDC], a
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, 2
	ld [wLives], a
	ei
	jp StartStageMusic

InitStageOrCutscene:
	ld a, [wCurrentMusic]
	call unk_001_4bd1
	di
	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	ld [wNextStageFlag], a
	ld [wVBlankEnabled], a
	call DisableLCD

	ld a, [wCurrentStage]
	cp 8
	jr nz, .not_final_cutscene

	bankswitch BANK(unkImage_002_7950)
	ld hl, unkImage_002_7950
	ld de, vTiles0
	ld bc, $800
	call CopyBytes

.not_final_cutscene:
	call ClearBGMap0
	ld de, StageTilePointers
	call LoadStageTileset

	ld de, StageMapPointers
	call LoadStageMaps

	call ClearBGMap0
	ld hl, wMapSourcePtr
	ld de, $9b82
	ld a, e
	ld [hli], a
	ld [hl], d
	call BuildTilemap

	ld hl, wca82
	xor a
	ld [hli], a
	ld [hl], a

	ld hl, wca28
	ld [hli], a
	ld [hl], a

	ld [wGameOverFlag], a
	ld [wPlayerHP], a
	ld [wca81], a
	ld [wFrameReady], a
	ld [wcac5], a
	ld [wca80], a
	ld [wBossMusicPlaying], a
	ld [wcad8], a
	ld [wCutsceneCopyFlag], a
	ld [wShakeCounter], a
	ld [wShakeAmount], a

	ld a, [wCurrentStage]
	cp 7
	jr nc, .asm_067b

	ld a, $30
	ldh [rSCX], a
	ld a, $60
	ldh [rSCY], a
	ld de, $8807
	ld hl, rWY
	ld a, d
	ld [hli], a
	ld [hl], e
	ld a, %11100100
	ldh [rBGP], a

	ld de, StartStageScript
	call FindFreeCallbackSlot

	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %11100111
	ldh [rLCDC], a
	jr StartStageMusic

.asm_067b:
	ld a, $50
	ldh [rSCX], a
	ld a, $60
	ldh [rSCY], a

	ld d, $88
	ld a, [wCurrentStage]
	cp 7
	jr z, .cutscene_1

	call ClearBGMap1
	ld d, $68

.cutscene_1:
	ld hl, rWY
	ld a, d
	ld [hli], a
	ld a, $07
	ld [hl], a
	ld a, %11100100
	ldh [rBGP], a
	ld de, StartStageScript
	call FindFreeCallbackSlot

	ld a, [wCurrentStage]
	cp 8
	jr z, .final_cutscene

	ld de, $2d09
	call FindFreeCallbackSlot
	jr .asm_06c2

.final_cutscene:
	xor a
	ld hl, vBGMap1
	ld b, BG_MAP_WIDTH - 1
.loop
	ld [hli], a
	dec b
	jr nz, .loop

	ld de, $2ec9
	call FindFreeCallbackSlot

.asm_06c2:
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld [wca81], a
	ld a, %11100111
	ldh [rLCDC], a

StartStageMusic:
	ei
	ld b, 0

	ld a, [wCurrentStage]
	cp 7
	jp z, MainLoop
	jr c, .asm_06db
	inc b

.asm_06db:
	add a
	ld l, a
	ld h, 0
	ld de, StageMusicTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	call Call_001_49aa
	ld [wCurrentMusic], a
	ei
	jp MainLoop

FadeOutScreen:
	ld hl, wFadeoutCounter
	ld a, [hl]
	inc [hl]
	cp $20
	jr nc, .asm_0705

	ld a, $90
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.asm_0705:
	cp $30
	jr nc, .asm_0714
	ld a, %01000000
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.asm_0714:
	cp $40
	jr nc, .asm_0722
	xor a
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.asm_0722:
	ld a, %11100100
	ldh [rOBP0], a
	ldh [rOBP1], a
	ld a, $01
	ld [wGameOverFlag], a
	jp FreeEntitySlot

ShowGameOverScreen:
	ld a, [wCurrentMusic]
	call unk_001_4bd1

	di
	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	ld [wVBlankEnabled], a
	call DisableLCD

	bankswitch BANK(unkData_002_6230)
	ld hl, unkData_002_6230
	ld de, vTiles2
	ld bc, $360
	call CopyBytes

	bankswitch BANK(unkData_003_59c0)
	ld hl, unkData_003_59c0
	ld de, wd000
	ld bc, $200
	call CopyBytes

	ld hl, unkData_003_5a20
	ld de, wd200
	ld bc, $90
	call CopyBytes

	bankswitch $01
	call ClearBGMap0

	ld hl, wc000
	ld bc, $c00
	call ZeroFill

	ld hl, wMapSourcePtr
	ld a, $82
	ld [hli], a
	ld a, $9b
	ld [hl], a
	call BuildTilemap

	ld de, $2c9b
	call DecompressCompressedMap
	ld de, $2ca8
	call DecompressCompressedMap
	ld de, $2cb5
	call DecompressCompressedMap
	call UpdateTopScore

; Copy TopScore and Score into 
	ld c, 7
	ld hl, $9a30 ; 16, 17
	ld de, wTopScore
	call PrintNum
	ld c, 7
	ld hl, $9a90 ; 16, 20
	ld de, wScore
	call PrintNum

; Clear first 20 tiles in BGMap1
	ld hl, vBGMap1
	xor a
	ld c, 20
.loop
	ld [hli], a
	dec c
	jr nz, .loop

	ld a, $50
	ldh [rSCY], a
	ld a, $50
	ldh [rSCX], a
	ld a, %11100100
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a

	ld de, WaitStartButton
	call FindFreeCallbackSlot

	xor a
	ld [wGameOverDelayCounter], a
	ld [wFrameReady], a
	ld hl, unkData_001_5541
	call Call_001_49aa
	ld [wCurrentMusic], a

	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %0101
	ldh [rIE], a
	ld a, %11000111
	ldh [rLCDC], a
	ei
	jp WaitForGameOverDelay

StageMusicTable:
	dw unkData_001_6210 ; stage 0
	dw unkData_001_6210 ; stage 1
	dw unkData_001_6210 ; stage 2
	dw unkData_001_6b60 ; stage 3
	dw unkData_001_651d ; stage 4
	dw unkData_001_6fcf ; stage 5
	dw unkData_001_70f8 ; stage 6

	dw unkData_001_5603
	dw unkData_001_5603
	dw unkData_001_5541
	dw unkHeader_001_5eb0
