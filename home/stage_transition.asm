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

.setWaitForStageReady:
	ld de, WaitForStageReady
	jp SetCallbackAndDispatch

.stageSevenNext:
	ld a, [wSecondStageEventParamMask]
	cp $0f
	jr nz, .setWaitForStageReady

	ld de, WaitForMotherAtenaSetup
	jp SetCallbackAndDispatch

WaitForStageReady:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, .configurePlayerForNextStage
	jp SetCallbackAndDispatch


.configurePlayerForNextStage:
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
	ld de, .movePlayerToStageStartPosition
	jp SetCallbackAndDispatch


.movePlayerToStageStartPosition:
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


.waitForStage8Ready:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, .waitForStage8LeftScroll
	jp SetCallbackAndDispatch


.waitForStage8LeftScroll:
	ldh a, [rSCX]
	cp $11
	jp nc, AdvanceToNextCallback

	ld de, .movePlayerShipsStage8Left
	jp SetCallbackAndDispatch


.movePlayerShipsStage8Left:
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

	ld de, .configureStageAnnouncement
	jp SetCallbackAndDispatch


.configureStageAnnouncement:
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
	ld de, .waitForStageAnnouncementDismissal
	jp SetCallbackAndDispatch

.waitForStageAnnouncementDismissal:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld [wStageReady], a
	jp FreeEntityAndRemoveCallback

INCLUDE "data/stage_announcement.asm"
