TrySpawnEnemyProjectile:
	ld bc, EnemyProjectileEntityTemplate
	ld hl, wEnemyShotSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, .setDirection
	jp SetCallbackAndDispatch


.setDirection:
	push bc
	ld de, wEnemyShotSpawnY
	call GetDirectionToPlayer
	pop bc
	ld hl, $000e
	add hl, bc
	ld [hl], a
	xor a
	ld hl, wEnemyShotSpawnY
	ld [hli], a
	ld [hli], a
	ld de, .configureMovement
	jp SetCallbackAndDispatch


.configureMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, EnemyShotAlternateMovementTable
	ld a, [wEnableAltProjectileMovement]
	or a
	jr nz, SetProjectileVelocityAndStartUpdateCycle

	ld a, [wEnemyShotSpeedLevel]
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementIndexByPowerLevel
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementTablePointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a

ApplyEnemyMovementPair:
SetProjectileVelocityAndStartUpdateCycle:
	ld hl, $000e
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, $0008
	add hl, bc
	ld [hli], a
	ld [hl], e
	ld de, EnemyProjectileGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	or a
	jr z, .setStatusCallback

	ld de, UpdateProjectilePosition
	jp SetCallbackAndDispatch


.setStatusCallback
	ld de, UpdateProjectileStatus
	jp SetCallbackAndDispatch


UpdateProjectilePosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	call CalculateYMovement
	ld a, e
	call CalculateXMovement
	ld hl, wCalculatedYMovement
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, UpdateProjectileStatus
	jp SetCallbackAndDispatch


UpdateProjectileStatus:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	call CheckEnemyCollisionWithPlayer
	ld de, UpdateProjectilePosition
	jp SetCallbackAndDispatch

FailedProjectileSpawn:
	ld hl, wEnemyFiringSequenceSpawnY
	xor a
	ld [hli], a
	ld [hl], a
	jp RemoveCurrentCallback


TrySpawnAlternateEnemyProjectile:
	ld bc, AlternateEnemyProjectileObjectTemplate
	ld hl, wEnemyShotSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	xor a
	ld hl, wEnemyShotSpawnY
	ld [hli], a
	ld [hli], a
	ld de, .configureAlternate
	jp SetCallbackAndDispatch


.configureAlternate
	ld a, [bc]
	call GetEntityStructPointer
	ld de, AlternateEnemyProjectileGraphics
	call SetEntityGraphicsPointer
	ld de, UpdateAlternateProjectilePosition
	jp SetCallbackAndDispatch


UpdateAlternateProjectilePosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $05
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, .updateStatus
	jp SetCallbackAndDispatch


.updateStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $98
	jp nc, FreeEntityAndRemoveCallback

	ld de, .checkCollision
	jp SetCallbackAndDispatch


.checkCollision
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateAlternateProjectilePosition
	jp SetCallbackAndDispatch


UpdateEnemyFiringSequence:
	ld hl, wFiringCadenceCounter
	inc [hl]
	ld a, [hl]
	and $01
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, .trySpawnProjectile
	call FindFreeCallbackSlot
	ld a, [wFiringPatternIndex]
	ld e, a
	ld d, 0
	ld hl, FiringSequenceSpawnCounts
	add hl, de
	ld b, [hl]
	ld hl, wFiringSpawnAttemptsCounter
	inc [hl]
	ld a, [hl]
	cp b
	jp nz, AdvanceToNextCallback

	xor a
	ld [wFiringSpawnAttemptsCounter], a
	jp RemoveCurrentCallback


.trySpawnProjectile:
	ld bc, EnemyProjectileEntityTemplate
	ld hl, wEnemyFiringSequenceSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, .getDirection
	jp SetCallbackAndDispatch


.getDirection:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	push hl
	ld bc, wFiringPatternIndex
	ld a, [bc]
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, FiringSequenceDirectionTable
	add hl, de
	inc bc
	ld a, [bc]
	ld e, a
	ld d, 0
	add hl, de
	pop de
	ld a, [hl]
	ld [de], a
	ld a, [bc]
	inc a
	and $0f
	ld [bc], a
	ld de, .getMovement
	jp SetCallbackAndDispatch

.getMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wEnemyShotSpeedLevel]
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementIndexByPowerLevel
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementTablePointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	jp ApplyEnemyMovementPair


.checkAltAndSet:
	ld de, EnemyShotAdditionalAlternateMovementTable
	ld a, [wEnableAltProjectileMovement]
	or a
	jp nz, ApplyEnemyMovementPair

	ld de, EnemyShotAdditionalMovementTable
	jp ApplyEnemyMovementPair

INCLUDE "data/enemy_projectile.asm"
