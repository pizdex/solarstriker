InitializeOmniquad:
	xor a
	ld hl, wNextBossPartIndex
	ld [hli], a
	ld [hl], a
	ld b, $05

.registerPartCallbacks:
	push bc
	ld de, InitializeOmniquadPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .registerPartCallbacks
	jp RemoveCurrentCallback

InitializeOmniquadPart:
	ld bc, OmniquadPartInitTemplate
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
	ld de, ConfigureOmniquadPart
	jp SetCallbackAndDispatch

ConfigureOmniquadPart:
	ld a, [bc]
	push bc
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, OmniquadPartMovementScriptTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call InitializeMovementScript
	pop bc
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	push af
	ld hl, $0f3c
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld bc, OmniquadPartInitTemplate
	call ResetEntityAttributes
	pop af
	ld de, OmniquadPartInitTemplate + $08
	or a
	jr nz, .applyGraphics

	ld de, OmniquadPartInitTemplate + $0c

.applyGraphics:
	call SetEntityGraphicsPointer
	ld de, UpdateOmniquadMovement
	jp SetCallbackAndDispatch

UpdateOmniquadMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleOmniquadPartDefeat

	ld a, [wBossEncounterEnding]
	or a
	jp nz, HandleEnemyDefeat

	ld de, CheckOmniquadCollision
	jp SetCallbackAndDispatch

HandleOmniquadPartDefeat:
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0011
	add hl, de
	ld d, $23
	ld a, [hl]
	or a
	jp nz, HandleEnemyDefeat

	inc a
	ld [wBossEncounterEnding], a
	jp HandleEnemyDefeat


CheckOmniquadCollision:
	call CheckPlayerCenterInEnemyHitbox
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr nz, .applyOuterBaseGraphics

	ld de, OmniquadPartInitTemplate + $0c
	call SetEntityGraphicsPointer
	jr .setStatusCallback

.applyOuterBaseGraphics:
	ld de, OmniquadPartInitTemplate + $08
	call SetEntityGraphicsPointer

.setStatusCallback:
	ld de, UpdateOmniquadStatus
	jp SetCallbackAndDispatch


UpdateOmniquadStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl

.jr_001_437f:
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr nz, .setOuterDamageGraphics

	ld de, OmniquadPartInitTemplate + $14
	call SetEntityGraphicsPointer
	jr .setMovementCallback

.setOuterDamageGraphics:
	ld de, OmniquadPartInitTemplate + $10
	call SetEntityGraphicsPointer

.setMovementCallback:
	ld de, UpdateOmniquadMovement
	jp SetCallbackAndDispatch


OmniquadPartMovementScriptTable:
	ld d, l
	add hl, sp
	or a
	add hl, sp
	ld de, $6b3a
	ld a, [hld]
	push bc
	ld a, [hld]
OmniquadPartInitTemplate:
	ld [de], a
	ld [$0008], sp
	nop
	db $10
	db $10
	jr c, @+$78

	nop
	db $76
	jr nz, jr_001_4438

	nop
	ld [hl], h
	jr nz, jr_001_443e

	db $10
	db $76
	jr nc, @+$76

	db $10
	ld [hl], h
	jr nc, UpdateOmniquadStatus.jr_001_437f
