GetDirectionToPlayer:
	ld hl, wEntityTable + 1
	ld a, [hli]
	ld c, [hl]
	ld b, a
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld d, h
	ld e, a
	add $18
	sub c
	jr c, .playerRight
	ld a, e
	sub $18
	sub c
	jr nc, .playerLeft
	ld a, d
	sub b
	jr c, .playerBelow
	xor a
	ret

.playerBelow
	ld a, $04
	ret

.playerRight:
	ld a, d
	add $18
	sub b
	jr c, .downRight

	ld a, d
	sub $18
	sub b
	jr nc, .upRight
	ld a, $02
	ret

.downRight
	ld a, $03
	ret

.upRight
	ld a, $01
	ret

.playerLeft:
	ld a, d
	add $18
	sub b
	jr c, .downLeft

	ld a, d
	sub $18
	sub b
	jr nc, .upLeft

	ld a, $06
	ret

.downLeft
	ld a, $05
	ret

.upLeft
	ld a, $07
	ret

InitializeMovementScriptFromTable:
	ld hl, $11
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a

InitializeMovementScript::
	ld hl, $000a
	add hl, bc
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	ret

TryInitializeEntityInFreeSlot::
; Spawn enemy?
	ld a, [wScriptParamHighNibble]
	ld hl, EnemySpawnXCoords
	call GetStartingXCoord

	xor a
	ld [wInitialObjCollisionFlag], a
	call FindFreeEntitySlot
	jp c, EntityInitializationFailed

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	push hl
	call InitializeCallbackDataPair
	pop hl
	ld de, $10
	add hl, de
	ld b, 4
	ld de, wScriptParamLowNibble

CopyStageEventParamsToCallbackData:
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, CopyStageEventParamsToCallbackData

	ld a, b
	dec a
	ret

EntityInitializationFailed:
	xor a
	ret

UpdateScriptedEnemyMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $04
	call CalculateYMovement
	call ReadMovementScriptCommand
	ld a, [wCalculatedYMovement]
	add d
	ld d, a
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0c
	add hl, de
	ld a, [hli]
	ret

TryScheduleEnemyShot:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	ret nz

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	ret nz

	ld bc, $0804
	call StoreOffsetEntityPosition
	ld de, TrySpawnEnemyProjectile
	jp FindFreeCallbackSlot

CheckEnemyShotTimer::
	ld hl, $0007
	add hl, bc
	inc [hl]
	ld a, [hli]
	cp [hl]
	jr z, .returnZero
	ret c

	inc hl
	cp [hl]
	ret nz

	dec hl
	dec hl
	xor a
	ld [hl], a
	dec a
	ret

.returnZero
	xor a
	ret

CheckEnemyCollisionWithPlayer::
; Regular enemy collision
; Called every frame an enemy is on-screen
	ld a, [bc]
	call GetEntityStructPointer
	ld de, 6
	add hl, de
	ld de, wCollisionPointY
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wEntityTable + 8
	call CheckCollision
	ld a, c
	or a
	ret z

	ld a, 1
	ld [wPlayerDeathRequested], a
	ret

CheckPlayerCenterInEnemyHitbox::
; Boss collision
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, wEntityTable + 6
	ld de, wCollisionPointY
	ld a, [bc]
	ld [de], a
	inc de
	inc bc
	ld a, [bc]
	ld [de], a
	ld de, 8
	add hl, de
	call CheckCollision
	ld a, c
	or a
	ret z

	ld a, 1
	ld [wPlayerDeathRequested], a
	ret

CheckForNewEnemyDamage::
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	ld d, [hl]
	ld hl, $0016
	add hl, bc
	ld a, [hl]
	ld [hl], d
	xor d
	or a
	ret z

	ld a, [wSoundSuppressionTimer]
	or a
	ret nz

	ld hl, BossDamageSound
	ld a, $01
	call SetupAudioPlayback
	ld a, $01
	ret

StoreOffsetEntityPosition::
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hli]
	add b
	ld [de], a
	inc de
	ld a, [hl]
	add c
	ld [de], a
	inc de
	ret

FindFreeCallbackSlot::
	ld b, 0
	ld hl, wCallbackTable
FindFreeTwoByteSlotInWram:
	inc b
	ld a, $20 - 1
	cp b
	ret c
; Check if 2 bytes are zero
	ld a, [hli]
	ld c, a
	ld a, [hli]
	or c
	jr nz, FindFreeTwoByteSlotInWram
; Store them into slot
	dec hl
	ld a, d
	ld [hld], a
	ld [hl], e
	ret

SetCallbackAndDispatch::
	ld a, [wCallbackIndex]
	rlca
	ld h, 0
	ld l, a
	ld bc, wCallbackTable
	add hl, bc
	ld a, e
	ld [hli], a
	ld [hl], d
	jp AdvanceToNextCallback

FreeEntityAndRemoveCallback::
	call ClearCurrentEntityStruct

RemoveCurrentCallback::
	ld a, [wCallbackIndex]
	rlca
	ld l, a
	ld h, 0
	ld de, wCallbackTable
	add hl, de
	xor a
	ld [hli], a
	ld [hl], a
	call ClearCurrentCallbackData
	jp AdvanceToNextCallback

ClearCurrentCallbackData:
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $20
	jp ZeroFill

ZeroFill:
; fill bc bytes with 0, starting at hl
.zeroMemory:
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .zeroMemory
	ret

TryInitializeEntityAtIndex:
	ld [wAllocatedEntityIndex], a
	push de
	push bc
	ld c, a
	swap a
	ld l, a
	ld h, 0
	ld de, wEntityTable
	add hl, de
	ld a, [hli]
	or [hl]
	jp z, InitializeEntityHeader

	pop bc
	pop de
	scf
	ret

FindFreeEntitySlot:
	ld hl, wc7c0
	push de
	push bc
	ld c, $04

.checkCurrentEntitySlot:
	ld a, [hli]
	or [hl]
	jr z, RecordEntityIndex

	ld de, $0f
	add hl, de
	inc c
	ld a, $10
	cp c
	jr nz, .checkCurrentEntitySlot

	pop bc
	pop de
	scf
	ret

TryInitializeEnemyProjectile:
	ld hl, wc880
	push de
	push bc
	ld c, $10
.findOpenProjectileSlot:
	ld a, [hli]
	or [hl]
	jr z, RecordEntityIndex
	ld de, $0f
	add hl, de
	inc c
	ld a, $26
	cp c
	jr nz, .findOpenProjectileSlot

	pop bc
	pop de
	scf
	ret

RecordEntityIndex:
	ld a, c
	ld [wAllocatedEntityIndex], a

InitializeEntityHeader:
	dec hl
	pop bc
	ld a, [bc]
	inc bc
	ld [hli], a
	pop de
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	inc hl
	inc hl
	ld a, [wInitialObjCollisionFlag]
	ld [hli], a

InitializeEntityAttributes:
	call .copyCoordinatePairWithOffset
	call .copyCoordinatePairWithOffset
	call .copyCoordinatePairWithOffset
	ld a, [bc]
	ld [hl], a
	xor a
	ret

.copyCoordinatePairWithOffset:
	ld a, [bc]
	add d
	ld [hli], a
	inc bc
	ld a, [bc]
	add e
	ld [hli], a
	inc bc
	ret

SetEntityGraphicsPointer::
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	inc hl
	inc hl
	ld a, e
	ld [hli], a
	ld [hl], d
	ret

ClearCurrentEntityStruct:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld b, $10
	xor a
.clearBytes
	ld [hli], a
	dec b
	jr nz, .clearBytes
	ret

AddVelocityToEntityCoords::
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	call ApplyMovementOffsets
	inc hl
	inc hl
	inc hl
	call ApplyMovementOffsets
	call ApplyMovementOffsets

ApplyMovementOffsets:
	ld a, d
	add [hl]
	ld [hli], a
	ld a, e
	add [hl]
	ld [hli], a
	ret

ResetEntityAttributes::
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	inc hl
	inc hl
	inc hl
	inc bc
	jp InitializeEntityAttributes

GetEntityStructPointer::
; Multiply 'a' by $10
	swap a
	ld l, a
	and $0f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	ld de, wEntityTable
	add hl, de
; Save pointer
	ld de, wEntityStructPtr
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	ret

CalculateYMovement:
	bit 7, a
	jr z, .positiveSign

	ld hl, $0003
	add hl, bc
	cpl
	inc a
	call AccumulateFractionalMovement
	cpl
	inc a
	jr .return

.positiveSign:
	ld hl, $0004
	add hl, bc
	call AccumulateFractionalMovement

.return:
	ld [wCalculatedYMovement], a
	ret

CalculateXMovement:
	bit 7, a
	jr z, .positiveSign

	ld hl, $0005
	add hl, bc
	cpl
	inc a
	call AccumulateFractionalMovement
	cpl
	inc a
	jr .return

.positiveSign:
	ld hl, $0006
	add hl, bc
	call AccumulateFractionalMovement

.return:
	ld [wCalculatedXMovement], a
	ret

AccumulateFractionalMovement:
	add [hl]
	ld d, a
	and $0f
	ld [hl], a
	swap d
	ld a, d
	and $0f
	ret
