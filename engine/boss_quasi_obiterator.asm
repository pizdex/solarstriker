InitializeQuasiObliterator:
	xor a
	ld hl, wNextBossPartIndex
	ld [hli], a
	ld [hl], a
	ld b, 2
.registerPartCallbacks
	push bc
	ld de, InitializeQuasiObliteratorPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .registerPartCallbacks
	jp RemoveCurrentCallback

InitializeQuasiObliteratorPart:
	ld de, wNextBossPartIndex
	ld a, [de]
	xor 7
	ld [wScriptParamLowNibble], a
	ld bc, QuasiObliteratorInitTemplate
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
	ld de, ConfigureQuasiObliteratorPart
	jp SetCallbackAndDispatch


ConfigureQuasiObliteratorPart:
	ld a, [bc]
	push bc
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld de, QuasiObliteratorMovementScriptA
	ld a, [hl]
	or a
	jr z, .setMovementScript

	ld de, QuasiObliteratorMovementScriptB

.setMovementScript:
	call InitializeMovementScript
	pop bc
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	push af
	ld hl, $0f2d
	call GetStartingXCoord
	ld bc, QuasiObliteratorInitTemplate
	call ResetEntityAttributes
	pop af
	ld de, QuasiObliteratorInitTemplate + $08
	or a
	jr z, .applyGraphics

	ld de, QuasiObliteratorInitTemplate + $10

.applyGraphics:
	call SetEntityGraphicsPointer
	ld de, UpdateQuasiObliteratorMovement
	jp SetCallbackAndDispatch

UpdateQuasiObliteratorMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleQuasiObliteratorPartDefeat

	ld de, UpdateQuasiObliteratorPartStatus
	jp SetCallbackAndDispatch

HandleQuasiObliteratorPartDefeat:
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, QuasiObliteratorInitTemplate + $10
	ld a, [hl]
	or a
	jr nz, .destroyPart

	ld de, QuasiObliteratorInitTemplate + $08
.destroyPart:
	call SetEntityGraphicsPointer
	ld a, $14
	call AddPlayerScore
	ld de, UpdateQuasiObliteratorPartDestructionSequence
	jp SetCallbackAndDispatch


UpdateQuasiObliteratorPartStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	call CheckEnemyShotTimer
	or a
	jr nz, .setCollisionCallback

	ld de, wEnemyFiringSequenceSpawnY
	ld bc, $1008
	call StoreOffsetEntityPosition

	ld a, $02
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, $11a1
	call FindFreeCallbackSlot

.setCollisionCallback:
	ld de, CheckQuasiObliteratorPartCollision
	jp SetCallbackAndDispatch


CheckQuasiObliteratorPartCollision:
	call CheckPlayerCenterInEnemyHitbox
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, QuasiObliteratorInitTemplate + $10
	ld a, [hl]
	or a
	jr nz, .applyGraphics

	ld de, QuasiObliteratorInitTemplate + $08

.applyGraphics:
	call SetEntityGraphicsPointer
	ld de, HandleQuasiObliteratorPartHit
	jp SetCallbackAndDispatch


HandleQuasiObliteratorPartHit:
	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, QuasiObliteratorInitTemplate + $20
	ld a, [hl]
	or a
	jr nz, .applyGraphics

	ld de, QuasiObliteratorInitTemplate + $18

.applyGraphics:
	call SetEntityGraphicsPointer

.setMovementCallback:
	ld de, UpdateQuasiObliteratorMovement
	jp SetCallbackAndDispatch

QuasiObliteratorInitTemplate:
	db $22, $10, $08, $00, $00, $20, $10, $3c, $7c, $00, $7e, $00, $7c, $40, $7e, $40
	db $7e, $20, $7c, $20, $7e, $60, $7c, $60, $7c, $10, $7e, $10, $7c, $50, $7e, $50
	db $7e, $30, $7c, $30, $7e, $70, $7c, $70
