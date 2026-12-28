InitializePowerUpContainer:
	ld bc, PowerUpContainerInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configurePowerUpContainer
	jp SetCallbackAndDispatch


.configurePowerUpContainer:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, PowerUpContainerGraphics
	call SetEntityGraphicsPointer
	ld de, UpdatePowerUpContainerMovement
	jp SetCallbackAndDispatch


UpdatePowerUpContainerMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $02
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, .updatePowerUpContainerStatus
	jp SetCallbackAndDispatch


.updatePowerUpContainerStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0b
	add hl, de
	ld a, [hl]
	or a
	jr nz, .schedulePowerUpContainerHit

	ld de, .checkPowerUpContainerCollision
	jp SetCallbackAndDispatch

.schedulePowerUpContainerHit:
	ld de, .handlePowerUpContainerHit
	jp SetCallbackAndDispatch


.checkPowerUpContainerCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdatePowerUpContainerMovement
	jp SetCallbackAndDispatch


.handlePowerUpContainerHit:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld de, wSmokeSpawnY
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld de, $03
	add hl, de
	inc [hl]
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot

	ld a, $22
	call AddPlayerScore

	ld hl, DefeatSound0
	ld a, $01
	call SetupAudioPlayback

	ld de, PowerUpContainerHiddenGraphics
	call SetEntityGraphicsPointer

	ld de, .initializePowerUpReveal
	jp SetCallbackAndDispatch

.initializePowerUpReveal:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld de, PowerUpContainerHiddenGraphics
	call SetEntityGraphicsPointer
	ld de, CheckPowerUpCollection
	jp SetCallbackAndDispatch

CheckPowerUpCollection:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, wEntityTable + 6
	ld de, wCollisionPointY
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, 8
	add hl, de
	call CheckCollision
	ld a, c
	or a
	jr nz, .schedulePowerUpAward

	ld de, .updatePowerUpStatus
	jp SetCallbackAndDispatch

.schedulePowerUpAward:
	ld de, .awardPowerUp
	jp SetCallbackAndDispatch


.updatePowerUpStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld hl, $000e
	add hl, bc
	ld a, [hli]
	or a
	jr nz, .schedulePowerUpMovementAndAnimation

	inc [hl]
	ld a, [hl]
	and $03
	jr nz, .schedulePowerUpMovementAndAnimation

	dec hl
	inc [hl]
	ld de, PowerUpGraphicsFrame0
	call SetEntityGraphicsPointer

.schedulePowerUpMovementAndAnimation:
	ld de, .updatePowerUpMovementAndAnimation
	jp SetCallbackAndDispatch


.updatePowerUpMovementAndAnimation:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $08
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld hl, $001e
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, .setPowerUpGraphicsFrame0

	cp $08
	jr nz, .schedulePowerUpCollection

	ld de, PowerUpGraphicsFrame1
	call SetEntityGraphicsPointer
	jr .schedulePowerUpCollection

.setPowerUpGraphicsFrame0:
	ld de, PowerUpGraphicsFrame0
	call SetEntityGraphicsPointer

.schedulePowerUpCollection:
	ld de, CheckPowerUpCollection
	jp SetCallbackAndDispatch

.awardPowerUp:
	ld a, $22
	call AddPlayerScore
	ld hl, PowerUpAwardSound
	ld a, $01
	call SetupAudioPlayback
	ld [wSoundSuppressionTimer], a
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0013
	add hl, bc
	ld bc, wWeaponPowerLevel
	ld a, [bc]
	cp $05
	jr z, .awardMaxPowerBonus

	inc a
	ld [bc], a
	ld [wEnemyShotSpeedLevel], a
	jp FreeEntityAndRemoveCallback


.awardMaxPowerBonus:
	ld a, $82
	call AddPlayerScore
	jp FreeEntityAndRemoveCallback


.func_1f79:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $06
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback


PowerUpContainerInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
PowerUpContainerGraphics:
	db $3e, $00, $3e, $20
PowerUpContainerHiddenGraphics:
	db $00, $00, $00, $00
PowerUpGraphicsFrame0:
	db $04, $00, $06, $00
PowerUpGraphicsFrame1:
	db $16, $00, $18, $00

	ld bc, AnthropInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureAnthrop
	jp SetCallbackAndDispatch
