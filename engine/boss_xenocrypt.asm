	InitializeXenocrypt:
	ld hl, wNextBossPartIndex
	ld [hli], a
	ld [hl], a
	ld b, $04

.registerPartCallbacks:
	push bc
	ld de, InitializeXenocryptPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .registerPartCallbacks

	jp RemoveCurrentCallback


InitializeXenocryptPart:
	ld de, wNextBossPartIndex
	ld a, [de]
	xor $07
	add $02
	ld [wScriptParamLowNibble], a
	ld bc, XenocryptMovementScriptTable + $08
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0011
	add hl, de
	ld de, wNextBossPartIndex
	ld a, [de]
	ld [hl], a
	inc a
	ld [de], a
	ld de, ConfigureXenocryptPart
	jp SetCallbackAndDispatch


ConfigureXenocryptPart:
	ld a, [bc]
	push bc
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, XenocryptMovementScriptTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call InitializeMovementScript
	pop bc
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	ld hl, $0f29
	call GetStartingXCoord
	ld bc, XenocryptMovementScriptTable + $08

	call ResetEntityAttributes
	ld de, XenocryptPartBaseGraphics

	call SetEntityGraphicsPointer
	ld de, UpdateXenocryptPartMovement
	jp SetCallbackAndDispatch


UpdateXenocryptPartMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleXenocryptPartDefeat

	ld de, UpdateXenocryptPartStatus
	jp SetCallbackAndDispatch


HandleXenocryptPartDefeat:
	ld de, XenocryptPartBaseGraphics
	call SetEntityGraphicsPointer
	ld de, DestroyXenocryptPart
	jp SetCallbackAndDispatch


UpdateXenocryptPartStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0004
	add hl, de
	xor a
	ld [hl], a
	call CheckEnemyShotTimer
	or a
	jr nz, .setCollisionCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setCollisionCallback

	ld bc, $1c00
	call StoreOffsetEntityPosition
	ld de, $1141
	call FindFreeCallbackSlot

.setCollisionCallback:
	ld de, XenocryptPartBaseGraphics
	call SetEntityGraphicsPointer
	ld de, CheckXenocryptPartCollision
	jp SetCallbackAndDispatch

CheckXenocryptPartCollision:
	push bc
	call CheckEnemyCollisionWithPlayer
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld de, XenocryptPartBaseGraphics + $04
	call SetEntityGraphicsPointer

.setMovementCallback:
	ld de, UpdateXenocryptPartMovement
	jp SetCallbackAndDispatch

DestroyXenocryptPart:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld de, wSmokeSpawnY
	ld a, [hli]
	add $10
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot
	ld hl, BossPartDestructionSound
	ld a, $01
	call SetupAudioPlayback
	ld d, $33
	jp HandleEnemyDefeat

XenocryptMovementScriptTable:
	db $1f, $3b, $67, $3b, $b5, $3b, $01, $3c, $21, $10, $04, $00, $00, $20, $08, $20

XenocryptPartBaseGraphics:
	db $78, $00, $78, $40, $78, $10, $78, $50
