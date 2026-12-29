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
	dw OmniquadMovementScript0
	dw OmniquadMovementScript1
	dw OmniquadMovementScript2
	dw OmniquadMovementScript3
	dw OmniquadMovementScript4

OmniquadPartInitTemplate:
	db $12, $08, $08, $00, $00, $10, $10, $38, $76, $00, $76, $20, $74, $00, $74, $20
	db $76, $10, $76, $30, $74, $10, $74, $30, $af
