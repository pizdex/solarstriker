InitializeNewGame:
	call DisableLCD
	di
	call ClearTileMap9800

	ld bc, $20
	ld hl, vBGMap1
	call ZeroFill

	ld de, StageTileGraphicsTable
	call CopyStageTileGraphicsToVram

	ld de, StageBackgroundDataTable
	call LoadStageDataToWram

	ld hl, wBackgroundRowPosition
	ld de, $9b82
	ld a, e
	ld [hli], a
	ld [hl], d
	call DrawInitialBackground

	ld de, InitialHUDTilePackets
	call DrawBackgroundTilePackets

	ld de, wHUDLabelTileBuffer
	ld hl, ScoreLabelTiles
	ld b, 5
CopyScoreLabelLoop:
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, CopyScoreLabelLoop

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
	ld de, InitPlayerEntity
	call FindFreeCallbackSlot
	ld de, HandleShotRequest
	call FindFreeCallbackSlot
	ld de, UpdatePlayerStatus
	call FindFreeCallbackSlot
	ld de, InitializeStageEventReader
	call FindFreeCallbackSlot

	ld b, 3
RegisterPlayerShotInitCallbacks:
	push bc
	ld de, InitializePlayerShot
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, RegisterPlayerShotInitCallbacks

	xor a
	ld [wPlayerInput], a
	ld [wVBlankOccurred], a
	ld [wPlayerShotAllocationIndex], a

	ld a, %11100111
	ldh [rLCDC], a
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, 2
	ld [wPlayerLives], a
	ei
	jp StartStageMusic

RunStageTransition:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	di
	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	ld [wNextStageRequested], a
	ld [wOAMReady], a
	call DisableLCD

	ld a, [wCurrentStage]
	cp 8
	jr nz, SetupNextStage

	bankswitch BANK(Stage8SpriteTileGraphics)
	ld hl, Stage8SpriteTileGraphics
	ld de, vTiles0
	ld bc, $800
	call CopyBytes

SetupNextStage:
	call ClearTileMap9800
	ld de, StageTileGraphicsTable
	call CopyStageTileGraphicsToVram

	ld de, StageBackgroundDataTable
	call LoadStageDataToWram

	call ClearTileMap9800
	ld hl, wBackgroundRowPosition
	ld de, $9b82
	ld a, e
	ld [hli], a
	ld [hl], d
	call DrawInitialBackground

	ld hl, wStageTickCounter
	xor a
	ld [hli], a
	ld [hl], a

	ld hl, wPendingHorizontalScrollOffset
	ld [hli], a
	ld [hl], a

	ld [wGameOverRequested], a
	ld [wPlayerDeathRequested], a
	ld [wDisableBackgroundScroll], a
	ld [wVBlankOccurred], a
	ld [wStageTransitionActive], a
	ld [wBackgroundScrollTimer], a
	ld [wBossMusicMode], a
	ld [wNextCreditsEntryIndex], a
	ld [wTextCopyPending], a
	ld [wScreenShakeRequested], a
	ld [wScreenShakeOffset], a

	ld a, [wCurrentStage]
	cp 7
	jr nc, .postGame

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

	ld de, InitializeStageEventReader
	call FindFreeCallbackSlot

	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %11100111
	ldh [rLCDC], a
	jr StartStageMusic

.postGame:
	ld a, $50
	ldh [rSCX], a
	ld a, $60
	ldh [rSCY], a

	ld d, $88
	ld a, [wCurrentStage]
	cp 7
	jr z, .setWindowPosition

	call ClearTileMap9C00
	ld d, $68

.setWindowPosition:
	ld hl, rWY
	ld a, d
	ld [hli], a
	ld a, $07
	ld [hl], a
	ld a, %11100100
	ldh [rBGP], a
	ld de, InitializeStageEventReader
	call FindFreeCallbackSlot

	ld a, [wCurrentStage]
	cp 8
	jr z, .setupStageEight

	ld de, InitializeStageSevenCutscene
	call FindFreeCallbackSlot
	jr .finishSetup

.setupStageEight:
	xor a
	ld hl, vBGMap1
	ld b, BG_MAP_WIDTH - 1
.clearWindowMapBytes
	ld [hli], a
	dec b
	jr nz, .clearWindowMapBytes

	ld de, InitializeStageEightCredits
	call FindFreeCallbackSlot

.finishSetup:
	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld [wDisableBackgroundScroll], a
	ld a, %11100111
	ldh [rLCDC], a

StartStageMusic:
	ei
	ld b, 0

	ld a, [wCurrentStage]
	cp 7
	jp z, MainLoop
	jr c, GetMusicIndexAndSetupAudio
	inc b

GetMusicIndexAndSetupAudio:
	add a
	ld l, a
	ld h, 0
	ld de, StageMusicPointerTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	ei
	jp MainLoop

UpdateGameOverFadeOut:
	ld hl, wGameOverFadeTimer
	ld a, [hl]
	inc [hl]
	cp $20
	jr nc, .fadeSecondPhase

	ld a, $90
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.fadeSecondPhase:
	cp $30
	jr nc, .fadeLastPhase
	ld a, %01000000
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.fadeLastPhase:
	cp $40
	jr nc, .setGameOverRequested
	xor a
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a
	jp AdvanceToNextCallback

.setGameOverRequested:
	ld a, %11100100
	ldh [rOBP0], a
	ldh [rOBP1], a
	ld a, $01
	ld [wGameOverRequested], a
	jp RemoveCurrentCallback

SetupGameOverScreen:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

	di
	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	ld [wOAMReady], a
	call DisableLCD

	bankswitch BANK(GameOverBackgroundTileGraphics)
	ld hl, GameOverBackgroundTileGraphics
	ld de, vTiles2
	ld bc, $360
	call CopyBytes

	bankswitch BANK(GameOverBlockDefinitions)
	ld hl, GameOverBlockDefinitions
	ld de, wd000
	ld bc, $200
	call CopyBytes

	ld hl, GameOverBackgroundMap
	ld de, wd200
	ld bc, $90
	call CopyBytes

	bankswitch $01
	call ClearTileMap9800

	ld hl, wShadowOAM
	ld bc, $c00
	call ZeroFill

	ld hl, wBackgroundRowPosition
	ld a, $82
	ld [hli], a
	ld a, $9b
	ld [hl], a
	call DrawInitialBackground

	ld de, GameOverTilePackets
	call DrawBackgroundTilePackets
	ld de, TopScoreTilePackets
	call DrawBackgroundTilePackets
	ld de, ScoreTilePackets
	call DrawBackgroundTilePackets
	call UpdateHighScore

; Copy TopScore and Score into 
	ld c, 7
	ld hl, $9a30 ; 16, 17
	ld de, wHighScore
	call PrintNum
	ld c, 7
	ld hl, $9a90 ; 16, 20
	ld de, wPlayerScore
	call PrintNum

; Clear first 20 tiles in BGMap1
	ld hl, vBGMap1
	xor a
	ld c, 20
.clearBytes
	ld [hli], a
	dec c
	jr nz, .clearBytes

	ld a, $50
	ldh [rSCY], a
	ld a, $50
	ldh [rSCX], a
	ld a, %11100100
	ldh [rBGP], a
	ldh [rOBP0], a
	ldh [rOBP1], a

	ld de, WaitForGameOverStartPress
	call FindFreeCallbackSlot

	xor a
	ld [wGameOverExitTimer], a
	ld [wVBlankOccurred], a
	ld hl, GameOverMusic
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a

	ld a, TAC_START + TAC_16KHZ
	ldh [rTAC], a
	ld a, %0101
	ldh [rIE], a
	ld a, %11000111
	ldh [rLCDC], a
	ei
	jp WaitForGameOverDelay

StageMusicPointerTable:
	dw Stage1Music ; stage 0
	dw Stage1Music ; stage 1
	dw Stage1Music ; stage 2
	dw Stage3Music ; stage 3
	dw Stage4Music ; stage 4
	dw Stage5Music ; stage 5
	dw Stage6Music ; stage 6

	dw Stage8Music
	dw Stage8Music
	dw GameOverMusic
	dw BossMusic
