InitializeDestructor::
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10
.clearStateBytes
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld bc, DestructorInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld a, $05
	ld [wEnemyShotSpeedLevel], a
	ld de, ConfigureDestructor
	jp SetCallbackAndDispatch

ConfigureDestructor:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, DestructorMovementScript
	call InitializeMovementScript
	ld de, DestructorInitTemplate + $08
	call SetEntityGraphicsPointer
	ld de, $2630
	call FindFreeCallbackSlot
	ld de, UpdateDestructorMovement
	jp SetCallbackAndDispatch

UpdateDestructorMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleDestructorDefeat

	ld de, UpdateDestructorStatus
	jp SetCallbackAndDispatch

HandleDestructorDefeat:
	ld de, DestructorInitTemplate + $08
	call SetEntityGraphicsPointer
	jp StartBossDestructionSequence

UpdateDestructorStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, HandleDestructorExit

	ld de, wEnemyFiringSequenceSpawnY
	add $10
	ld [de], a
	inc de
	ld a, [hl]
	add $0c
	ld [de], a
	ld de, DestructorInitTemplate + $08
	call SetEntityGraphicsPointer
	ld de, CheckDestructorCollision
	jp SetCallbackAndDispatch

CheckDestructorCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .applyMovementCallback

	ld de, DestructorInitTemplate + $18
	call SetEntityGraphicsPointer

.applyMovementCallback:
	ld de, UpdateDestructorMovement
	jp SetCallbackAndDispatch

StartBossDestructionSequence:
	ld a, $53
	call AddPlayerScore
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	ld de, UpdateBossDestructionSequence
	jp SetCallbackAndDispatch

HandleDestructorExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld hl, wPlayerInvincible
	ld [hli], a
	ld [hl], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	jp FinishBossExitAndStartStageTransition

UpdateBossDestructionSequence:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $001c
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $07
	ld [hli], a
	jp nz, AdvanceToNextCallback

	ld a, [hl]
	inc [hl]
	cp $05
	jp z, FinishBossExitAndStartStageTransition

	ld hl, BossPartDestructionSmokeOffsets
	call TriggerSmokeEffect
	jp AdvanceToNextCallback

DestructorInitTemplate:
	db $24, $10, $10, $00, $00, $20, $20, $70, $6c, $00, $6e, $00, $6e, $20, $6c, $20
	db $70, $00, $72, $00, $72, $20, $70, $20, $6c, $10, $6e, $10, $6e, $30, $6c, $30
	db $70, $10, $72, $10, $72, $30, $70, $30
