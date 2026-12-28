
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
	ld de, .waitAndSetRequestNextStageCallback
	jp SetCallbackAndDispatch


.waitAndSetRequestNextStageCallback:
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

.setupForFade:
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

.copyPlayerScore:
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
