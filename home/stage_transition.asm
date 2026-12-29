MovePlayerUp:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $f800
	call MoveEntityWithFractionalVelocity
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0e
	add hl, de
	inc [hl]
	ld a, [hl]
	cp $60
	jp c, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld de, .movePlayerDownLeft
	jp SetCallbackAndDispatch

.movePlayerDownLeft:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $08f8
	call MoveEntityWithFractionalVelocity
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0e
	add hl, de
	inc [hl]
	ld a, [hli]
	cp $40
	jp c, AdvanceToNextCallback

	xor a
	ld [hli], a
	ld [hli], a
	ld de, UpdatePlayerStageExitMovement
	jp SetCallbackAndDispatch

UpdatePlayerStageExitMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000f
	add hl, bc
	ld a, [hl]
	xor $01
	ld [hli], a
	jr nz, .movePlayer

	dec [hl]

.movePlayer:
	ld a, [hl]
	call CalculateYMovement
	ld hl, wCalculatedYMovement
	ld d, [hl]
	ld e, $00
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $a0
	jp c, AdvanceToNextCallback

	ld a, $01
	ld hl, wPlayerTransitionComplete
	ld [hli], a
	ld [hl], a
	ld a, [wCurrentStage]
	cp $06
	jr z, .stageSevenNext

.setWaitForStageReady
	ld de, WaitForStageReady
	jp SetCallbackAndDispatch

.stageSevenNext
	ld a, [wSecondStageEventParamMask]
	cp $0f
	jr nz, .setWaitForStageReady

	ld de, WaitForMotherAtenaSetup
	jp SetCallbackAndDispatch

WaitForStageReady:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, .configurePlayerNext
	jp SetCallbackAndDispatch

.configurePlayerNext:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, PlayerInitTemplate
	ld de, $a050
	call ResetEntityAttributes
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, .movePlayerToStart
	jp SetCallbackAndDispatch

.movePlayerToStart:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $ff00
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $60
	jp nz, AdvanceToNextCallback

	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch

WaitForMotherAtenaSetup:
	ld a, [wMotherAtenaSetup]
	or a
	jp z, AdvanceToNextCallback

	ld de, .configurePlayerStage8
	jp SetCallbackAndDispatch

.configurePlayerStage8:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, PlayerInitTemplate
	ld de, $3c98
	call ResetEntityAttributes
	ld de, Stage8PlayerGraphics
	call SetEntityGraphicsPointer
	ld de, .waitForStage8Ready
	jp SetCallbackAndDispatch

.waitForStage8Ready
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, .waitForStage8LeftScroll
	jp SetCallbackAndDispatch

.waitForStage8LeftScroll
	ldh a, [rSCX]
	cp $11
	jp nc, AdvanceToNextCallback

	ld de, .moveShipsLeft
	jp SetCallbackAndDispatch

.moveShipsLeft:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $f8
	call CalculateXMovement
	ld a, [wCalculatedXMovement]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	inc hl
	ld a, [hl]
	cp $38
	jp nc, AdvanceToNextCallback

	ld de, WaitAndClearCreditIndex
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

InitializeStageAnnouncement:
	ld bc, StageAnnouncementEntityTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureAnnouncement
	jp SetCallbackAndDispatch

.configureAnnouncement:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, StageAnnouncementEntityTemplate
	ld de, InitializeMotherAtenaBow
	call ResetEntityAttributes
	ld a, [wCurrentStage]
	dec a
	add a
	ld l, a
	ld h, 0
	ld de, StageAnnouncementGraphicsTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	ld de, .waitForDismissal
	jp SetCallbackAndDispatch

.waitForDismissal
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld [wStageReady], a
	jp FreeEntityAndRemoveCallback

INCLUDE "data/stage_announcement.asm"

SetupStageTransition::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc [hl]
	ld a, [hl]
	cp $40
	jp c, AdvanceToNextCallback

	ld a, $01
	ld [wStageTransitionActive], a
	ld bc, NextStageObjInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	ld a, [wWeaponPowerLevel]
	ld [wEnemyShotSpeedLevel], a
	ld de, ConfigureNextStageObj
	jp SetCallbackAndDispatch

ConfigureNextStageObj:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, NextStageObjInitTemplate
	ld de, InitializeMotherAtenaBow
	call ResetEntityAttributes
	ld de, NextStageObjGraphics
	call SetEntityGraphicsPointer
	ld de, .waitForStageTransition
	jp SetCallbackAndDispatch

.waitForStageTransition:
	ld a, [wPlayerExitPositionReached]
	or a
	jp z, AdvanceToNextCallback

	call GetCurrentPlaybackStatus
	or a
	jp nz, AdvanceToNextCallback

	inc a
	ld [wPlayerExitAllowed], a
	ld de, .setRequestCallback
	jp SetCallbackAndDispatch

.setRequestCallback:
	ld a, [wPlayerTransitionComplete]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld de, NextStage
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

NextStageObjInitTemplate:
	db $25, $08, $08, $00, $00, $10, $10, $01

NextStageObjGraphics:
	db $ce, $00, $bc, $00, $e2, $00, $da, $00
	db $00, $00, $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00

NextStageWideGraphics:
	db $ce, $00, $bc, $00, $e2, $00, $da, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $00, $00, $00, $00
	db $cc, $00, $b4, $00, $ba, $00, $00, $00, $d8, $00, $bc, $00, $b4, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $c0, $00, $dc, $00, $ce, $00, $b8, $00, $c4, $00, $da, $00, $e4, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $ba, $00, $b4, $00, $d6, $00, $c8, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $b8, $00, $b4, $00, $de, $00, $bc, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $be, $00, $d0, $00, $d6, $00, $da, $00, $d6, $00, $bc, $00, $d8, $00, $d8, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $be, $00, $c4, $00, $ce, $00, $b4, $00, $ca, $00, $00, $00, $00, $00, $00, $00
	db $cc, $00, $c4, $00, $d8, $00, $d8, $00, $c4, $00, $d0, $00, $ce, $00, $00, $00

StartGameOverSequence:
	ld a, [wPlayerLives]
	or a
	jr z, .setupForFade

	xor a
	ld [wPlayerLives], a
	ld de, MovePlayerBackToStage
	jp SetCallbackAndDispatch

.setupForFade
	xor a
	ld [wGameOverFadeTimer], a
	ld de, UpdateGameOverFadeOut
	jp SetCallbackAndDispatch

WaitForGameOverStartPress:
	ld a, [wJoypadHeld]
	and $08
	jp z, AdvanceToNextCallback

	ld a, $01
	ld [wStartAlreadyHeld], a
	ld [wSelectAlreadyHeld], a
	ld [wGameOverExitTimer], a
	jp RemoveCurrentCallback

UpdateHighScore:
	ld c, 8
	ld de, wPlayerScore
	ld hl, wHighScore

.checkNextDigit:
	ld a, [de]
	cp [hl]
	ret c
	jr nz, .copyPlayerScore

	inc de
	inc hl
	dec c
	jr nz, .checkNextDigit
	ret

.copyPlayerScore
	ld c, 8
	ld hl, wPlayerScore
	ld de, wHighScore

.copyBytes
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copyBytes
	ret

GameOverTilePackets:
	db $99, $cf, $09, $c0, $b4, $cc, $bc, $00, $d0, $de, $bc, $d6, $00

TopScoreTilePackets:
	db $9a, $0f, $09
	db $da, $d0, $d2, $00, $d8, $b8, $d0, $d6, $bc, $00

ScoreTilePackets:
	db $9a, $71, $05, $d8, $b8, $d0
	db $d6, $bc, $00
