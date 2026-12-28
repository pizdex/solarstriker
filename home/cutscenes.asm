SetupStageSixTransition::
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
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	call UpdateHighScore
	ld de, WaitForStageSixTransition
	jp SetCallbackAndDispatch


WaitForStageSixTransition:
	ld a, [wPlayerExitPositionReached]
	or a
	jp z, AdvanceToNextCallback

	ld [wPlayerExitAllowed], a
	ld de, .waitStageSixAndSetRequestNextStageCallback
	jp SetCallbackAndDispatch


.waitStageSixAndSetRequestNextStageCallback:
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
	jp RemoveCurrentCallback


InitializeStageSevenCutscene:
	ld bc, FinalBossCutsceneInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureFinalBossCutsceneEntity
	jp SetCallbackAndDispatch


.configureFinalBossCutsceneEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, FinalBossCutsceneInitTemplate
	ld de, $6872
	call ResetEntityAttributes
	ld de, FinalBossCutsceneGraphics
	call SetEntityGraphicsPointer
	ld de, .waitForFinalBossCutsceneDelay
	jp SetCallbackAndDispatch


.waitForFinalBossCutsceneDelay:
	ld hl, $0010
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $ff
	jp nz, AdvanceToNextCallback

	ld de, .updateFinalBossCutsceneDestruction
	jp SetCallbackAndDispatch


.updateFinalBossCutsceneDestruction:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $001c
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $07
	ld [hli], a
	jp nz, AdvanceToNextCallback

	ld a, [hl]
	inc [hl]
	cp $07
	jp z, FreeEntityAndRemoveCallback

	push hl
	ld hl, FinalBossCutsceneDestructionSmokeOffsets
	call TriggerSmokeEffect
	pop hl
	ld a, [hl]
	cp $04
	jp nz, AdvanceToNextCallback

	ld de, .initializeCutscenePlayerEntity
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


.initializeCutscenePlayerEntity:
	ld bc, PlayerShipCutsceneInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureCutscenePlayerEntity
	jp SetCallbackAndDispatch


.configureCutscenePlayerEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld hl, $0018
	add hl, bc
	ld bc, PlayerShipCutsceneInitTemplate
	ld de, $606a
	call ResetEntityAttributes
	ld de, PlayerShipCutsceneGraphics
	call SetEntityGraphicsPointer
	ld de, UpdateCutscenePlayerShipMovement
	jp SetCallbackAndDispatch


UpdateCutscenePlayerShipMovement:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $f0
	jr nc, .startTextDisplay

	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call MoveEntityWithFractionalVelocity
	ld de, .accelerateCutscenePlayerShip
	jp SetCallbackAndDispatch


.startTextDisplay:
	call ClearCurrentEntityStruct
	ld a, [wSecondStageEventParamMask]
	cp $0f
	jr nz, .alternatePath

	ld de, .queueFinalMissionText
	jp SetCallbackAndDispatch


.alternatePath:
	ld de, .queueFinalMissionTextAlternate
	jp SetCallbackAndDispatch


.accelerateCutscenePlayerShip:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	inc a
	and $03
	ld [hli], a
	jr nz, .setMovementCallback

	dec [hl]
	inc hl
	dec [hl]

.setMovementCallback:
	ld de, UpdateCutscenePlayerShipMovement
	jp SetCallbackAndDispatch


.queueFinalMissionText:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wTextCopyLength], a
	ld de, FinalMissionText
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, .queueIsOverText
	jp SetCallbackAndDispatch


.queueIsOverText:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, IsOverText
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, .waitThenEndStageSevenCutscene
	jp SetCallbackAndDispatch


.waitThenEndStageSevenCutscene:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, NextStage
	jp SetCallbackAndDispatch


.queueFinalMissionTextAlternate:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wTextCopyLength], a
	ld de, FinalMissionTextDuplicate
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, .queueIsOverTextAlternate
	jp SetCallbackAndDispatch


.queueIsOverTextAlternate:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, IsOverTextLeftTrimmed
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, .waitThenEndStageSevenCutsceneAlternate
	jp SetCallbackAndDispatch


.waitThenEndStageSevenCutsceneAlternate:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, NextStage
	jp SetCallbackAndDispatch


InitializeStageEightCredits:
	ld de, SetupMotherAtenaInitCallbacks
	call FindFreeCallbackSlot
	ld de, .waitThenScrollBackgroundLeft
	jp SetCallbackAndDispatch


.waitThenScrollBackgroundLeft:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wBackgroundScrollTimer
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, rSCX
	dec [hl]
	ld a, [hl]
	cp $11
	jp nc, AdvanceToNextCallback

	jp RemoveCurrentCallback


InitializeCreditsEndEntity:
	ld bc, CreditsEndEntityInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureCreditsEndEntity
	jp SetCallbackAndDispatch


.configureCreditsEndEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, CreditsEndEntityInitTemplate
	ld de, $a048
	call ResetEntityAttributes
	ld de, CreditsEndObjectGraphics
	call SetEntityGraphicsPointer
	ld de, .updateCreditsEndEntityMovement
	jp SetCallbackAndDispatch


.updateCreditsEndEntityMovement:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $30
	jr c, .displayScore

	ld d, b
	ld e, c
	ld a, $fc
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

.displayScore:
	ld de, .queueDisplayScoreAndFinishCredits
	jp SetCallbackAndDispatch

.queueDisplayScoreAndFinishCredits:
	ld hl, wFinalScoreTextBuffer
	ld de, FinalScoreTextPrefix
	ld b, 6
.copyBytes
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copyBytes

	ld hl, wcaf6
	ld de, wPlayerScore
	ld b, 7
.copyPlayerScore
	ld a, [de]
	or $f0
	ld [hli], a
	inc de
	dec b
	jr nz, .copyPlayerScore

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, wFinalScoreTextBuffer
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d

	ld de, $9a25
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d

	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld [wHardModeUnlocked], a
	ld [wEnableQuickSoftReset], a

	ld a, [wGameMode]
	or a
	jp z, RemoveCurrentCallback

	ld [wEnableAltProjectileMovement], a
	jp RemoveCurrentCallback

INCLUDE "data/credits_end.asm"
