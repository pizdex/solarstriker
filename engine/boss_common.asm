UpdateScriptedEnemyMovementNoDrift:
	ld a, [bc]
	call GetEntityStructPointer
	call ReadMovementScriptCommand
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $000c
	add hl, de
	ld a, [hli]
	ret

UpdateQuasiObliteratorPartDestructionSequence:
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
	jp z, FreeEntityAndRemoveCallback

	ld hl, BossPartDestructionSmokeOffsets
	call TriggerSmokeEffect
	jp AdvanceToNextCallback

TriggerSmokeEffect::
	add a
	ld c, a
	ld b, 0
	add hl, bc
	push hl
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	pop bc
	ld de, wSmokeSpawnY
	ld a, [bc]
	add [hl]
	ld [de], a
	inc bc
	inc de
	inc hl
	ld a, [bc]
	add [hl]
	ld [de], a
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot
	ld hl, BossPartDestructionSound
	ld a, $01
	call SetupAudioPlayback
	ret

BossPartDestructionSmokeOffsets:
	db $08, $08, $10, $10, $10, $00, $00, $10, $00, $00

AssignBossPartIndex::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0011
	add hl, de
	ld de, wNextBossPartIndex
	ld a, [de]

jr_001_469e:
	ld [hl], a
	inc a
	ld [de], a
	ret

AdvanceBossDestructionCounter::
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $001c
	add hl, bc
	ld a, [hl]
	inc [hl]
	ret

UpdateStageFourBossPartStatus::
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wBossEncounterEnding]
	or a
	jp nz, FreeEntityAndRemoveCallback

	ld de, UpdateStageFourBossPartMovement
	jp SetCallbackAndDispatch


UpdateStageFourBossPartMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, CheckStageFourBossPartCollision
	jp SetCallbackAndDispatch


CheckStageFourBossPartCollision:
	call CheckPlayerCenterInEnemyHitbox
	ld de, UpdateStageFourBossPartStatus
	jp SetCallbackAndDispatch


DelayThenHideBackground::
	ld hl, wBossBackgroundHideTimer
	inc [hl]
	ld a, [hli]
	cp $20
	jp c, AdvanceToNextCallback

	ldh a, [rLCDC]
	and $fe
	ldh [rLCDC], a
	jp RemoveCurrentCallback

FinishBossExitAndStartStageTransition::
	ld a, [wCurrentStage]
	cp 6
	jr nz, .subStageSix

	ld de, SetupStageSixTransition
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

.subStageSix
	ld de, SetupStageTransition
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback
