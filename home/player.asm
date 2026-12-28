ClampPlayerMovement:
	ld hl, wEntityTable + 1
; Check if player's y-coord is above minimum
	ld a, [hli]
	cp 21
	jr nc, .clampDownwardMovement
	res D_UP_F, b
	jr .clampRightwardMovement

.clampDownwardMovement:
	cp 133
	jr c, .clampRightwardMovement
	res D_DOWN_F, b

.clampRightwardMovement:
; Check if player's x-coord is below maximum
	ld a, [hl]
	cp 148
	jr c, .clampLeftwardMovement
	res D_RIGHT_F, b
	jr .finishMovementClamp

.clampLeftwardMovement:
	cp 13
	jr nc, .finishMovementClamp
	res D_LEFT_F, b
.finishMovementClamp:
	ld hl, wPlayerInput
	ld a, [hl]
	and BUTTONS
	or b
	ld [hl], a
	ret

StartPlayerDeathSequence:
	ld hl, PlayerDeathSound
	ld a, $01
	call SetupAudioPlayback
	xor a
	ld [wPlayerShotCooldown], a
	ld de, .initializePlayerDeathSmoke
	jp SetCallbackAndDispatch

.initializePlayerDeathSmoke:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld b, [hl]
	ld a, $c0
	ld [hli], a
	ld c, [hl]
	ld hl, wSmokeSpawnY
	ld [hl], b
	inc hl
	ld [hl], c
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot
	ld de, .waitAndConfigurePlayerRespawn
	jp SetCallbackAndDispatch

.waitAndConfigurePlayerRespawn:
	ld hl, $000e
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $3f
	jp nz, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld e, [hl]
	ld d, $a0
	ld bc, PlayerInitTemplate
	call ResetEntityAttributes
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer

	ld a, [wWeaponPowerLevel]
	ld l, a
	ld h, 0
	ld de, WeaponPowerAfterDeathTable
	add hl, de
	ld a, [hl]
	ld [wWeaponPowerLevel], a
	ld [wEnemyShotSpeedLevel], a

	ld a, [wPlayerLives]
	or a
	jr z, .startGameOver

	call DecrementPlayerLives
	ld de, MovePlayerBackToStage
	jp SetCallbackAndDispatch

.startGameOver:
	ld de, StartGameOverSequence
	jp SetCallbackAndDispatch

MovePlayerBackToStage:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $60
	jp c, .finishPlayerDeathSequence

	ld de, $ff00
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

.finishPlayerDeathSequence:
	xor a
	ld [wPlayerDeathRequested], a
	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch

PlayerDirectionLookupTable:
	db $ff, $02, $06, $ff
	db $00, $01, $07, $ff
	db $04, $03, $05, $ff
	db $ff, $ff, $ff, $ff

WeaponPowerAfterDeathTable:
	db $00, $00, $00

	db $01

	db $01, $03

	inc bc
	inc bc

PlayerInitTemplate:
	db $12, $08, $08, $02, $02, $0e, $0e
PlayerSpriteData:
	db $02, $00, $02, $20
PlayerBlinkSpriteData:
	db $00, $00, $00, $00

PlayerMovementTable:
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de

InitPlayerEntity:
	ld bc, PlayerInitTemplate
	ld de, $603a
	xor a
	call TryInitializeEntityAtIndex
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld d, [hl]
	ld e, a
	xor a
	ld [de], a
	ld de, WaitForStageReady
	jp SetCallbackAndDispatch

PlayerMovementCallback:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wJoypadHeld]
	ld [wPlayerInput], a
	and D_PAD
	jp z, .schedulePlayerStateUpdate

	push bc
	ld b, a
	call ClampPlayerMovement
	swap a
	and $0f
	ld l, a
	ld h, 0
	ld de, PlayerDirectionLookupTable
	add hl, de
	ld a, [hl]
	ld [wPlayerDirectionIndex], a
	pop bc
	cp $ff
	jr z, .schedulePlayerStateUpdate

	add a
	ld e, a
	ld d, 0
	ld hl, PlayerMovementTable
	add hl, de
	ld a, [hli]
	push hl
	call CalculateYMovement

	pop hl
	ld a, [hl]
	call CalculateXMovement

	ld hl, wPlayerDirectionIndex
	call ScrollBackgroundHorizontal

	ld hl, wCalculatedYMovement
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords

.schedulePlayerStateUpdate:
	ld de, .updatePlayerState
	jp SetCallbackAndDispatch

.updatePlayerState:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wStageTransitionActive]
	or a
	jr nz, .startMovePlayerToNextStage

	ld a, [wPlayerInvincible]
	or a
	jr nz, .handlePlayerActionInput

	ld a, [wPlayerDeathRequested]
	or a
	jp nz, StartPlayerDeathSequence

.handlePlayerActionInput:
	ld bc, wPlayerInput
	ld a, [bc]
	and START
	ld [wPauseRequested], a
	ld hl, wPlayerShotCooldown
	ld a, [bc]
	and $03
	jr z, .setPlayerSpriteGraphics

	ld a, [hl]
	or a
	jr nz, .setPlayerSpriteGraphics

	inc a
	ld [hl], a

.setPlayerSpriteGraphics:
	ld a, [wPlayerInvincible]
	or a
	jr z, .setNormalPlayerSpriteGraphics

	ld hl, wcfa3
	ld a, [hl]
	xor $01
	ld [hl], a
	jr nz, .setNormalPlayerSpriteGraphics

	ld a, [wPauseRequested]
	or a
	jr nz, .setNormalPlayerSpriteGraphics

	ld de, PlayerBlinkSpriteData
	call SetEntityGraphicsPointer
	jr .setPlayerMovementCallback

.setNormalPlayerSpriteGraphics:
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer

.setPlayerMovementCallback:
	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch

.startMovePlayerToNextStage:
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, .playStageTransitionAudio
	jp SetCallbackAndDispatch

.playStageTransitionAudio:
	ld a, [wCurrentStage]
	cp $06
	jr z, .startMoveToExit

	ld hl, StageTransitionMusic
	ld a, $01
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a

.startMoveToExit:
	ld de, .moveToExitPosition
	jp SetCallbackAndDispatch


.moveToExitPosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0000
	inc hl
	ld a, [hli]
	cp $80
	jr z, .checkXPos

	ld d, $08
	jr c, .checkXPos

	ld d, $f8

.checkXPos:
	ld a, [hl]
	cp $28
	jr z, .checkFinalPos

	ld e, $08
	jr c, .checkFinalPos

	ld e, $f8

.checkFinalPos:
	ld a, d
	or e
	jr z, .positionReached

	call MoveEntityWithFractionalVelocity
	jp AdvanceToNextCallback


.positionReached:
	ld a, $01
	ld [wPlayerExitPositionReached], a
	ld de, .waitForPlayerExitPermission
	jp SetCallbackAndDispatch


.waitForPlayerExitPermission:
	ld a, [wPlayerExitAllowed]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	ld hl, $000f
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld [wPlayerInvincible], a
	ld de, UpdatePlayerStageExitMovement
	jp SetCallbackAndDispatch
