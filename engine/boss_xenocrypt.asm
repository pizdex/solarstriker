	ld hl, wNextBossPartIndex
	ld [hli], a
	ld [hl], a
	ld b, $04

InitializeXenocrypt.registerPartCallbacks:
	push bc
	ld de, $43e5
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, InitializeXenocrypt.registerPartCallbacks

	jp RemoveCurrentCallback


	ld de, wNextBossPartIndex
	ld a, [de]
	xor $07
	add $02
	ld [wScriptParamLowNibble], a
	ld bc, $44d6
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
	ld de, $4411
	jp SetCallbackAndDispatch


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
	ld bc, $44d6

jr_001_4438:
	call ResetEntityAttributes
	ld de, XenocryptPartBaseGraphics

jr_001_443e:
	call SetEntityGraphicsPointer
	ld de, $4447
	jp SetCallbackAndDispatch


	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleXenocryptPartDefeat

	ld de, $445f
	jp SetCallbackAndDispatch


HandleXenocryptPartDefeat:
	ld de, XenocryptPartBaseGraphics
	call SetEntityGraphicsPointer
	ld de, DestroyXenocryptPart
	jp SetCallbackAndDispatch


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
	jr nz, UpdateXenocryptPartStatus.setCollisionCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, UpdateXenocryptPartStatus.setCollisionCallback

	ld bc, $1c00
	call StoreOffsetEntityPosition
	ld de, $1141
	call FindFreeCallbackSlot

UpdateXenocryptPartStatus.setCollisionCallback:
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

	ld de, $44e2
	call SetEntityGraphicsPointer

.setMovementCallback:
	ld de, $4447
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
	dr $44ce, $44de

XenocryptPartBaseGraphics:
	dr $44de, $44e6
