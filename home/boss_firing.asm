UpdateUltraCrusherShotTimer::
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld a, [bc]
	ld hl, $0004
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, TryFireUltraCrusherLaser
	jp SetCallbackAndDispatch


TryFireUltraCrusherLaser:
	ld a, [wBossFiringSequenceIndex]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	add $10
	ld b, a
	ld de, wEntityTable + 2
	ld a, [de]
	add $10
	cp b
	jr c, .setFireCallback

	ld a, [de]
	sub $10
	cp b
	jr nc, .setFireCallback

	ld c, $18
	ld a, [de]
	add $04
	cp b
	jr nc, .trySpawnShot

	ld c, $00

.trySpawnShot:
	ld b, $10
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFireCallback

	call StoreOffsetEntityPosition
	ld de, TrySpawnAlternateEnemyProjectile
	call FindFreeCallbackSlot

.setFireCallback:
	ld de, UpdateUltraCrusherShotTimer
	jp SetCallbackAndDispatch


.tryFireDestructorOrb:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld hl, $0002
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	ld [hl], a
	jp nz, AdvanceToNextCallback

	ld de, .initializeDestructorOrb
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


.initializeDestructorOrb:
	ld bc, DestructorOrbInitTemplate
	xor a
	ld d, a
	ld e, a
	ld [wInitialObjCollisionFlag], a
	call FindFreeEntitySlot
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, .configureDestructorOrb
	jp SetCallbackAndDispatch


.configureDestructorOrb:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0004
	add hl, bc
	ld a, [wNextDestructorOrbDirection]
	ld [hl], a
	inc a
	and $03
	ld [wNextDestructorOrbDirection], a
	ld a, [hli]
	ld b, h
	ld c, l
	add a
	ld l, a
	ld h, 0
	ld de, DestructorOrbMovementTable
	add hl, de
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	ld hl, wEnemyFiringSequenceSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	ld bc, DestructorOrbInitTemplate
	call ResetEntityAttributes
	ld de, DestructorOrbGraphics
	call SetEntityGraphicsPointer
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, UpdateDestructorOrbMovement
	jp SetCallbackAndDispatch


UpdateDestructorOrbMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0005
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, .updateDestructorOrbStatus
	jp SetCallbackAndDispatch


.updateDestructorOrbStatus:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0c
	add hl, de
	ld d, $12
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, .checkDestructorOrbCollision
	jp SetCallbackAndDispatch


.checkDestructorOrbCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateDestructorOrbMovement
	jp SetCallbackAndDispatch

DestructorOrbMovementTable:
	db $fc, $fc, $04, $fc, $04, $04, $fc, $04
DestructorOrbInitTemplate:
	db $12, $08, $08, $00, $00, $10, $10, $01
DestructorOrbGraphics:
	db $7a, $00, $7a, $20

WaitForBossFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld de, UpdateBossFiringTimer
	jp SetCallbackAndDispatch


UpdateBossFiringTimer:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $07
	jr z, .firingTimerComplete

	ld de, .checkBossFiringActive
	jp SetCallbackAndDispatch


.firingTimerComplete:
	xor a
	ld b, a
	ld a, [wCurrentStage]
	cp $05
	jr z, .updateTimer

	ld b, $03

.updateTimer:
	ld a, b
	ld [hl], a
	ld de, .tryFireBossShot
	jp SetCallbackAndDispatch


.tryFireBossShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringActiveCallback

	ld de, BossFiringPositionSequence
	ld bc, $0f58
	ld a, [wCurrentStage]
	cp $05
	jr nz, .scheduleProjectile

	ld bc, $0f80

.scheduleProjectile:
	call PrepareBossProjectileSpawn
	ld de, TrySpawnEnemyProjectile
	call FindFreeCallbackSlot

.setFiringActiveCallback:
	ld de, .checkBossFiringActive
	jp SetCallbackAndDispatch


.checkBossFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateBossFiringTimer
	jp SetCallbackAndDispatch


PrepareBossProjectileSpawn:
	ld hl, wBossFiringSequenceIndex
	ld a, [hl]
	and $1f
	inc [hl]
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hl]
	and $0f
	ld h, b
	ld l, c
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld hl, wEnemyShotSpawnY
	ld a, d
	ld [hli], a
	ld [hl], e
	inc hl
	ld a, [wcacc]
	ld [hl], a
	xor $01
	ld [wcacc], a
	ret


BossFiringPositionSequence:
	dec b
	ld b, $03
	inc c
	ld a, [bc]
	ld [bc], a
	rrca
	rlca
	inc c
	inc b
	nop
	ld [bc], a
	ld [$0e0d], sp
	ld [bc], a
	inc bc
	ld [bc], a
	dec b
	ld bc, $0c09
	ld a, [bc]
	inc b
	dec bc
	rrca
	ld bc, $0009
	dec bc
	ld b, $0f
WaitForBossAlternateFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wBossAlternateFiringPositionCounter], a
	ld de, UpdateBossAlternateFiringTimer
	jp SetCallbackAndDispatch


UpdateBossAlternateFiringTimer:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	cp $0d
	jr z, .firingTimerComplete

	ld de, .checkBossAlternateFiringActive
	jp SetCallbackAndDispatch


.firingTimerComplete:
	xor a
	ld [hl], a
	ld de, .tryFireBossAlternateShot
	jp SetCallbackAndDispatch


.tryFireBossAlternateShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringActiveCallback

	ld hl, wBossAlternateFiringPositionCounter
	ld a, [hl]
	and $03
	inc [hl]
	ld de, .bossAlternateShotCoordinateIndices
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hl]
	and $03
	ld hl, $0f7a
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld hl, wEnemyShotSpawnY
	ld a, d
	ld [hli], a
	ld [hl], e
	ld de, TrySpawnAlternateEnemyProjectile
	call FindFreeCallbackSlot

.setFiringActiveCallback:
	ld de, .checkBossAlternateFiringActive
	jp SetCallbackAndDispatch


.checkBossAlternateFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateBossAlternateFiringTimer
	jp SetCallbackAndDispatch


.bossAlternateShotCoordinateIndices:
	ld bc, $0102
	nop
WaitForFinalBossFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wBossFiringSequenceIndex], a
	ld de, UpdateFinalBossFiringTimer
	jp SetCallbackAndDispatch


UpdateFinalBossFiringTimer:
	ld hl, $0016
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, .tryShot

	ld de, .checkFinalBossFiringActive
	jp SetCallbackAndDispatch


.tryShot:
	ld de, .tryFireFinalBossAimedShot
	jp SetCallbackAndDispatch


.tryFireFinalBossAimedShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringCallback

	ld de, .finalBossFiringPositionSequence
	ld bc, $0fa2
	call PrepareBossProjectileSpawn
	ld de, TrySpawnEnemyProjectile
	call FindFreeCallbackSlot

.setFiringCallback:
	ld de, .checkFinalBossFiringActive
	jp SetCallbackAndDispatch


.checkFinalBossFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateFinalBossFiringTimer
	jp SetCallbackAndDispatch


.finalBossFiringPositionSequence:
	inc bc
	ld bc, $0002
	ld bc, $0302
	nop
	inc bc
	ld [bc], a
	nop
	ld bc, $0301
	ld [bc], a
	nop
	ld [bc], a
	nop
	nop
	ld [bc], a
	inc bc
	ld bc, $0103
	ld bc, $0302
	ld [bc], a
	ld bc, $0300
	nop
	ld a, [wcac8]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, MovePlayerUp
	jp SetCallbackAndDispatch
