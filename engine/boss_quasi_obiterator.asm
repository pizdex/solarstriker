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
	ld de, $4526
	jp SetCallbackAndDispatch


	ld a, [bc]
	push bc
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld de, $3c45
	ld a, [hl]
	or a
	jr z, ConfigureQuasiObliteratorPart.setMovementScript

	ld de, $3c67

ConfigureQuasiObliteratorPart.setMovementScript:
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
	ld de, $4607
	or a
	jr z, ConfigureQuasiObliteratorPart.applyGraphics

	ld de, $460f

ConfigureQuasiObliteratorPart.applyGraphics:
	call SetEntityGraphicsPointer
	ld de, UpdateQuasiObliteratorMovement
	jp SetCallbackAndDispatch

UpdateQuasiObliteratorMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleQuasiObliteratorPartDefeat

	ld de, $4590
	jp SetCallbackAndDispatch

HandleQuasiObliteratorPartDefeat:
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, $460f
	ld a, [hl]
	or a
	jr nz, .destroyPart

	ld de, $4607
.destroyPart:
	call SetEntityGraphicsPointer
	ld a, $14
	call AddPlayerScore
	ld de, UpdateQuasiObliteratorPartDestructionSequence
	jp SetCallbackAndDispatch


	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	call CheckEnemyShotTimer
	or a
	jr nz, UpdateQuasiObliteratorPartStatus.setCollisionCallback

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

UpdateQuasiObliteratorPartStatus.setCollisionCallback:
	ld de, $45bc
	jp SetCallbackAndDispatch


	call CheckPlayerCenterInEnemyHitbox
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, $460f
	ld a, [hl]
	or a
	jr nz, CheckQuasiObliteratorPartCollision.applyGraphics

	ld de, $4607

CheckQuasiObliteratorPartCollision.applyGraphics:
	call SetEntityGraphicsPointer
	ld de, $45dc
	jp SetCallbackAndDispatch


	call CheckForNewEnemyDamage
	or a
	jr z, HandleQuasiObliteratorPartHit.setMovementCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld de, $461f
	ld a, [hl]
	or a
	jr nz, HandleQuasiObliteratorPartHit.applyGraphics

	ld de, $4617

HandleQuasiObliteratorPartHit.applyGraphics:
	call SetEntityGraphicsPointer

HandleQuasiObliteratorPartHit.setMovementCallback:
	ld de, UpdateQuasiObliteratorMovement
	jp SetCallbackAndDispatch

QuasiObliteratorInitTemplate:
	dr $45ff, $4627
