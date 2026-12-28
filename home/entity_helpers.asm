LoadIndexedWordPair:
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

CopyIndexedEntryToEntityState::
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

SpawnStageEnemy::
; Spawn enemy?
	ld a, [wScriptParamHighNibble]
	ld hl, EnemySpawnYOffsetTable
	call GetTableEntryPlusScrollOffset

	xor a
	ld [wEntitySpawnFlag], a
	call AllocateEnemyPoolSlot
	jp c, .asm_097b

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	push hl
	call SetEntityTileFromAnimIndex
	pop hl
	ld de, $10
	add hl, de
	ld b, 4
	ld de, wScriptParamLowNibble

.asm_0972
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .asm_0972

	ld a, b
	dec a
	ret

.asm_097b
	xor a
	ret

MoveEntityByXVelocity:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $04
	call AddFixedPointToEntityX
	call DecodeEnemyMovementBits
	ld a, [wXCarry]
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

TrySpawnChildEnemyIfDue:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	ret nz

	ld de, wSpawnPos
	ld a, [de]
	or a
	ret nz

	ld bc, $0804
	call ComputeOffsetPosition
	ld de, Func_1083
	jp FindFreeCallbackSlot

IncrementCounterToLimit::
	ld hl, $0007
	add hl, bc
	inc [hl]
	ld a, [hli]
	cp [hl]
	jr z, .asm_09cb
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

.asm_09cb
	xor a
	ret

CheckRegularEnemyCollision::
; Regular enemy collision
; Called every frame an enemy is on-screen
	ld a, [bc]
	call GetEntityStructPointer
	ld de, 6
	add hl, de
	ld de, wCollisionX
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wc780 + 8
	call CheckCollision
	ld a, c
	or a
	ret z

	ld a, 1
	ld [wPlayerHP], a
	ret

CheckBossCollision::
; Boss collision
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, wc780 + 6
	ld de, wCollisionX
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
	ld [wPlayerHP], a
	ret

PlaySFXIfStateChanged::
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

	ld a, [wSFXBusyFlag]
	or a
	ret nz

	ld hl, unkData_001_7311
	ld a, $01
	call Call_001_49aa
	ld a, $01
	ret

ComputeOffsetPosition::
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
.empty_slot
	inc b
	ld a, $20 - 1
	cp b
	ret c
; Check if 2 bytes are zero
	ld a, [hli]
	ld c, a
	ld a, [hli]
	or c
	jr nz, .empty_slot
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

FreeEntityAndClearStruct::
	call ClearCurrentEntityStruct

FreeEntitySlot::
	ld a, [wCallbackIndex]
	rlca
	ld l, a
	ld h, 0
	ld de, wCallbackTable
	add hl, de
	xor a
	ld [hli], a
	ld [hl], a
	call .asm_0a7b
	jp AdvanceToNextCallback

.asm_0a7b:
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $20
	jp ZeroFill

ZeroFill:
; fill bc bytes with 0, starting at hl
.loop
	xor a
	ld [hli], a
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

AllocateEntitySlot:
	ld [wAllocatedEntityIndex], a
	push de
	push bc
	ld c, a
	swap a
	ld l, a
	ld h, 0
	ld de, wc780
	add hl, de
	ld a, [hli]
	or [hl]
	jp z, InitializeAllocatedEntity

	pop bc
	pop de
	scf
	ret

AllocateEnemyPoolSlot:
	ld hl, wc7c0
	push de
	push bc
	ld c, $04

.asm_0aae:
	ld a, [hli]
	or [hl]
	jr z, jr_0ad9

	ld de, $0f
	add hl, de
	inc c
	ld a, $10
	cp c
	jr nz, .asm_0aae

	pop bc
	pop de
	scf
	ret

AllocateSecondaryPoolSlot:
	ld hl, wc880
	push de
	push bc
	ld c, $10
.asm_0ac7:
	ld a, [hli]
	or [hl]
	jr z, jr_0ad9
	ld de, $0f
	add hl, de
	inc c
	ld a, $26
	cp c
	jr nz, .asm_0ac7

	pop bc
	pop de
	scf
	ret

jr_0ad9:
	ld a, c
	ld [wAllocatedEntityIndex], a

InitializeAllocatedEntity:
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
	ld a, [wEntitySpawnFlag]
	ld [hli], a

WriteThreeVelocityPairs:
	call .asm_0afa
	call .asm_0afa
	call .asm_0afa
	ld a, [bc]
	ld [hl], a
	xor a
	ret

.asm_0afa:
	ld a, [bc]
	add d
	ld [hli], a
	inc bc
	ld a, [bc]
	add e
	ld [hli], a
	inc bc
	ret

SetEntityDataPointer::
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
.clear
	ld [hli], a
	dec b
	jr nz, .clear
	ret

AddVelocityToEntityCoords::
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	call .asm_0b31
	inc hl
	inc hl
	inc hl
	call .asm_0b31
	call .asm_0b31

.asm_0b31:
	ld a, d
	add [hl]
	ld [hli], a
	ld a, e
	add [hl]
	ld [hli], a
	ret

InitEntityPositionAndVelocities::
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
	jp WriteThreeVelocityPairs

GetEntityStructPointer::
; Multiply 'a' by $10
	swap a
	ld l, a
	and $0f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	ld de, wc780
	add hl, de
; Save pointer
	ld de, wEntityStructPtr
	ld a, l
	ld [de], a
	inc de
	ld a, h
	ld [de], a
	ret

AddFixedPointToEntityX:
	bit 7, a
	jr z, .asm_0b72

	ld hl, $0003
	add hl, bc
	cpl
	inc a
	call AddNibbleFixedPoint
	cpl
	inc a
	jr .asm_0b79

.asm_0b72:
	ld hl, $0004
	add hl, bc
	call AddNibbleFixedPoint

.asm_0b79:
	ld [wXCarry], a
	ret

AddFixedPointToEntityY:
	bit 7, a
	jr z, .asm_0b8e

	ld hl, $0005
	add hl, bc
	cpl
	inc a
	call AddNibbleFixedPoint
	cpl
	inc a
	jr .asm_0b95

.asm_0b8e:
	ld hl, $0006
	add hl, bc
	call AddNibbleFixedPoint

.asm_0b95:
	ld [wYCarry], a
	ret

AddNibbleFixedPoint:
	add [hl]
	ld d, a
	and $0f
	ld [hl], a
	swap d
	ld a, d
	and $0f
	ret
