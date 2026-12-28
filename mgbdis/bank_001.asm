; Created with mgbdis v1.4 - Game Boy ROM disassembler by Matt Currie and contributors.
; https://github.com/mattcurrie/mgbdis

InitializeDestructor:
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
	ld de, $40dd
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
	ld de, $40dd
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
	ld de, $40dd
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

	ld de, $40ed
	call SetEntityGraphicsPointer

.applyMovementCallback:
	ld de, $403b
	jp SetCallbackAndDispatch

StartBossDestructionSequence:
	ld a, $53
	call AddPlayerScore
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, $46d7
	call FindFreeCallbackSlot
	ld de, UpdateBossDestructionSequence
	jp SetCallbackAndDispatch

HandleDestructorExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld hl, wPlayerInvincible
	ld [hli], a
	ld [hl], a
	ld de, $46d7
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

InitializeUltraCrusher:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10
.clearStateBytes
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld bc, UltraCrusherInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, UpdateUltraCrusherShotTimer
	call FindFreeCallbackSlot
	ld de, ConfigureUltraCrusher
	jp SetCallbackAndDispatch

ConfigureUltraCrusher:
	ld a, [bc]
	ld [wBossFiringSequenceIndex], a
	call GetEntityStructPointer

	ld de, UltraCrusherMovementScript
	call InitializeMovementScript
	ld de, $41c0
	call SetEntityGraphicsPointer
	ld de, UpdateUltraCrusherMovement
	jp SetCallbackAndDispatch

UpdateUltraCrusherMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleUltraCrusherDefeat

	ld a, $05
	ld [wEnemyShotSpeedLevel], a
	ld de, UpdateUltraCrusherStatus
	jp SetCallbackAndDispatch

HandleUltraCrusherDefeat:
	ld de, $41c0
	call SetEntityGraphicsPointer
	jp StartBossDestructionSequence

UpdateUltraCrusherStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, HandleUltraCrusherExit

	call CheckEnemyShotTimer
	or a
	jr nz, .restoreBaseGraphics

	ld de, wEnemyFiringSequenceSpawnY
	ld bc, $100c
	call StoreOffsetEntityPosition

	ld a, $06
	ld [de], a
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	cp $50
	jr c, .updateFiringSequence

	ld a, $07
	ld [de], a

.updateFiringSequence:
	inc de
	xor a
	ld [de], a
	ld de, $11a1
	call FindFreeCallbackSlot

.restoreBaseGraphics:
	ld de, $41c0
	call SetEntityGraphicsPointer
	ld de, $4190
	jp SetCallbackAndDispatch

CheckUltraCrusherCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld de, $41d0
	call SetEntityGraphicsPointer

.setMovementCallback
	ld de, $4136
	jp SetCallbackAndDispatch

HandleUltraCrusherExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, $46d7
	call FindFreeCallbackSlot
	jp FinishBossExitAndStartStageTransition

UltraCrusherInitTemplate:
	db $24, $10, $10, $02, $02, $1c, $1c, $60, $8c, $00, $8e, $00, $8e, $20, $8c, $20
	db $90, $00, $92, $00, $92, $20, $90, $20, $8c, $10, $8e, $10, $8e, $30, $8c, $30
	db $90, $10, $92, $10, $92, $30, $90, $30

InitializeEpikhan:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10
.clearStateBytes
	ld [hli], a
	dec b
	jr nz, .clearStateBytes
	ld [wBossFiringSequenceIndex], a
	ld bc, EpikhanInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback
	ld de, ConfigureEpikhan
	jp SetCallbackAndDispatch

ConfigureEpikhan:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $38c9
	call InitializeMovementScript
	ld de, $4295
	call SetEntityGraphicsPointer
	ld de, $4213
	jp SetCallbackAndDispatch


	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jp c, HandleEpikhanDefeat

	ld a, $05
	ld [wEnemyShotSpeedLevel], a
	ld de, $422e
	jp SetCallbackAndDispatch

HandleEpikhanDefeat:
	ld de, $4295
	call SetEntityGraphicsPointer
	jp StartBossDestructionSequence


	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, HandleEpikhanExit

	ld hl, wBossFiringSequenceIndex
	inc [hl]
	ld a, [hl]
	cp $0b
	jr nz, UpdateEpikhanStatus.restoreBaseGraphics

	xor a
	ld [hl], a
	ld de, wEnemyFiringSequenceSpawnY
	ld bc, $100c
	call StoreOffsetEntityPosition

	ld a, $03
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, $11a1
	call FindFreeCallbackSlot

UpdateEpikhanStatus.restoreBaseGraphics:
	ld de, $4295
	call SetEntityGraphicsPointer
	ld de, $4265
	jp SetCallbackAndDispatch


	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, CheckEpikhanCollision.scheduleMovement

	ld de, $42a5
	call SetEntityGraphicsPointer

CheckEpikhanCollision.scheduleMovement:
	ld de, $4213
	jp SetCallbackAndDispatch

HandleEpikhanExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, $46d7
	call FindFreeCallbackSlot
	jp FinishBossExitAndStartStageTransition

EpikhanInitTemplate:
	db $24, $10, $10, $02, $02, $1c, $1c, $60, $64, $00, $66, $00, $66, $20, $64, $20
	db $68, $00, $6a, $00, $6a, $20, $68, $20, $64, $10, $66, $10, $66, $30, $64, $30
	db $68, $10, $6a, $10, $6a, $30, $68, $30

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
	ld bc, $43b7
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
	ld de, $43ad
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
	ld bc, $43b7
	call ResetEntityAttributes
	pop af
	ld de, $43bf
	or a
	jr nz, .applyGraphics

	ld de, $43c3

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

	ld de, $4355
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


	call CheckPlayerCenterInEnemyHitbox
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr nz, CheckOmniquadCollision.applyOuterBaseGraphics

	ld de, $43c3
	call SetEntityGraphicsPointer
	jr CheckOmniquadCollision.setStatusCallback

CheckOmniquadCollision.applyOuterBaseGraphics:
	ld de, $43bf
	call SetEntityGraphicsPointer

CheckOmniquadCollision.setStatusCallback:
	ld de, $437a
	jp SetCallbackAndDispatch


	ld a, [bc]
	call GetEntityStructPointer
	inc hl

jr_001_437f:
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	call CheckForNewEnemyDamage
	or a
	jr z, UpdateOmniquadStatus.setMovementCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr nz, UpdateOmniquadStatus.setOuterDamageGraphics

	ld de, $43cb
	call SetEntityGraphicsPointer
	jr UpdateOmniquadStatus.setMovementCallback

UpdateOmniquadStatus.setOuterDamageGraphics:
	ld de, $43c7
	call SetEntityGraphicsPointer

UpdateOmniquadStatus.setMovementCallback:
	ld de, $432a
	jp SetCallbackAndDispatch


	ld d, l
	add hl, sp
	or a
	add hl, sp
	ld de, $6b3a
	ld a, [hld]
	push bc
	ld a, [hld]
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
	jr nc, jr_001_437f

	ld hl, wNextBossPartIndex
	ld [hli], a
	ld [hl], a
	ld b, $04

InitializeXenocrypt.registerPartCallbacks:
	push bc
	ld de, $43e5
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, InitializeXenocrypt.registerPartCallbacks

	jp RemoveCurrentCallback


	ld de, wNextBossPartIndex
	ld a, [de]
	xor $07
	add $02
	ld [wScriptParamLowNibble], a
	ld bc, $44d6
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
	ld de, $4411
	jp SetCallbackAndDispatch


	ld a, [bc]
	push bc
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, XenocryptMovementScriptTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call InitializeMovementScript
	pop bc
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	ld hl, $0f29
	call GetStartingXCoord
	ld bc, $44d6

jr_001_4438:
	call ResetEntityAttributes
	ld de, XenocryptPartBaseGraphics

jr_001_443e:
	call SetEntityGraphicsPointer
	ld de, $4447
	jp SetCallbackAndDispatch


	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jr c, HandleXenocryptPartDefeat

	ld de, $445f
	jp SetCallbackAndDispatch


HandleXenocryptPartDefeat:
	ld de, XenocryptPartBaseGraphics
	call SetEntityGraphicsPointer
	ld de, DestroyXenocryptPart
	jp SetCallbackAndDispatch


	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0004
	add hl, de
	xor a
	ld [hl], a
	call CheckEnemyShotTimer
	or a
	jr nz, UpdateXenocryptPartStatus.setCollisionCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, UpdateXenocryptPartStatus.setCollisionCallback

	ld bc, $1c00
	call StoreOffsetEntityPosition
	ld de, $1141
	call FindFreeCallbackSlot

UpdateXenocryptPartStatus.setCollisionCallback:
	ld de, XenocryptPartBaseGraphics
	call SetEntityGraphicsPointer
	ld de, CheckXenocryptPartCollision
	jp SetCallbackAndDispatch

CheckXenocryptPartCollision:
	push bc
	call CheckEnemyCollisionWithPlayer
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld de, $44e2
	call SetEntityGraphicsPointer

.setMovementCallback:
	ld de, $4447
	jp SetCallbackAndDispatch

DestroyXenocryptPart:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld de, wSmokeSpawnY
	ld a, [hli]
	add $10
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot
	ld hl, BossPartDestructionSound
	ld a, $01
	call SetupAudioPlayback
	ld d, $33
	jp HandleEnemyDefeat

XenocryptMovementScriptTable:
	dr $44ce, $44de

XenocryptPartBaseGraphics:
	dr $44de, $44e6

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

	ld de, $46be
	jp SetCallbackAndDispatch


	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, $46ce
	jp SetCallbackAndDispatch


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

AudioWaveformTable:
	dr $4703, $4803

AudioVolumeSequenceTable:
	db $ff, $cc, $aa, $aa, $aa, $88, $88, $77, $ff, $55, $77, $99, $aa, $bb, $dd, $ff
	db $fe, $dc, $ba, $98, $89, $ab, $cd, $ef, $89, $ab, $cd, $ef, $fe, $dc, $ba, $98
	db $fd, $b9, $75, $31, $ec, $a8, $64

unkData_001_482a:
	dr $482a, $4863

AudioVolumeSequence0D:
	db $bb, $aa, $66, $66, $44, $44, $22, $22, $ff, $ff, $88, $aa, $88, $77, $66, $55
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

AudioPitchSequence01:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $01, $00, $80

AudioPitchSequence02:
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $80

AudioPitchSequence03:
	dr $4892, $489c

AudioPitchSequence04:
	dr $489c, $48a2

AudioPitchSequence05:
	dr $48a2, $48a9

AudioPitchSequence06:
	dr $48a9, $48b3

AudioPitchSequence07:
	dr $48b3, $48bd

AudioPitchSequence08:
	dr $48bd, $48c7

AudioPitchSequence09:
	dr $48c7, $48d1

AudioPitchSequence0A:
	dr $48d1, $48db

AudioPitchSequence0B:
	dr $48db, $48e5

AudioPitchSequence0C:
	dr $48e5, $48ef

AudioPitchSequence0D:
	dr $48ef, $48f9

AudioPitchSequence0E:
	dr $48f9, $490b

AudioPitchSequenceTable:
	db $00, $80
	dw AudioPitchSequence01
	dw AudioPitchSequence02
	dw AudioPitchSequence03
	dw AudioPitchSequence04
	dw AudioPitchSequence05
	dw AudioPitchSequence06
	dw AudioPitchSequence07
	dw AudioPitchSequence08
	dw AudioPitchSequence09
	dw AudioPitchSequence0A
	dw AudioPitchSequence0B
	dw AudioPitchSequence0C
	dw AudioPitchSequence0D
	dw AudioPitchSequence0E
	db $03

unkData_001_492a:
; Percussion?
	dw $6d49
	db $15, $04, $19, $00, $12, $37, $70, $65, $8a, $8f, $d0, $d4, $60, $64, $70, $73, $19, $5a, $45, $65, $67, $69, $6b, $6d, $6e, $60, $63, $d4, $d8, $df, $65, $6a, $02, $04, $07, $55, $0a, $4f, $80, $87, $8a, $8f, $d0, $d4, $d8, $df, $3a, $6d

INCLUDE "engine/audio.asm"

InitializeRestVolume:
	ld hl, $0008
	add hl, bc
	ld a, [hl]
	ld [wAudioVolumeTemp], a
	ld hl, $000a
	add hl, bc
	ld [hl], $00
	ld a, $01
	ld hl, $000e
	add hl, bc
	ld [hl], a
	jr SetNoteVolumeAndDuration

SetNoiseNote:
	ld a, d
	and $ff
	jr z, InitializeRestVolume

	ld hl, unkData_001_492a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hl]
	cp $e0
	jr c, .setNoise
	xor a

.setNoise
	ld hl, $0029
	add hl, bc
	ld [hl], a
	ld hl, $0014
	add hl, bc
	ld [hl], $00
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	ld [wAudioVolumeTemp], a

InitializeNoteSequences:
	ld hl, $0009
	add hl, bc
	ld h, [hl]
	ld a, [wAudioStreamArgument]
	sub h
	jr z, .setOne
	jr nc, .initializeSequences

.setOne
	ld a, $01

.initializeSequences
	ld hl, $000a
	add hl, bc
	ld [hl], a
	ld a, $01
	ld hl, $000e
	add hl, bc
	ld [hl], a
	ld hl, $0018
	add hl, bc
	ld [hl], a
	ld hl, $0015
	add hl, bc
	ld a, [hl]
	ld hl, $0016
	add hl, bc
	ld [hl], a
	xor a
	ld hl, $000f
	add hl, bc
	ld [hl], a
	ld hl, $0012
	add hl, bc
	ld [hl], a
	ld hl, $0014
	add hl, bc
	ld a, [hl]
	add a
	ld hl, AudioPitchSequenceTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld e, [hl]
	ld hl, $0019
	add hl, bc
	ld [hli], a
	ld [hl], e

SetNoteVolumeAndDuration:
	ld a, [wAudioStreamArgument]
	ld hl, $000b
	add hl, bc
	ld [hl], a
	push bc
	ld hl, $0004
	add hl, bc
	ld c, [hl]
	ld a, [wAudioVolumeTemp]
	call EncodeAudioVolume
	ld e, b
	pop bc
	ld hl, $000c
	add hl, bc
	ld a, [hl]
	or a
	ld a, e
	jr nz, .storeVolume

	ld hl, $0013
	add hl, bc
	ld a, [hl]
	or e

.storeVolume:
	ld hl, $0028
	add hl, bc
	ld [hl], a
	ret

EncodeAudioVolume:
	swap a
	and $f0
	ld b, a
	ld a, c
	cp $03
	jr nz, .return

	ld a, b
	rlca
	rlca
	and $03
	push hl
	ld hl, WaveChannelVolumeTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld b, [hl]
	pop hl

.return
	ld a, b
	ret

WaveChannelVolumeTable:
	db $00, $60, $40, $20

HandleCountedAudioJump:
	and $0f
	jp z, .checkArgument

	ld e, a
	ld hl, $001c
	add hl, bc
	ld a, [hl]
	or a
	jr z, .setRepeatCounter
	dec [hl]
	jr nz, .checkArgument
	jp ReadNextAudioStreamEntry

.setRepeatCounter:
	ld [hl], e

.checkArgument:
	ld a, [wAudioStreamArgument]
	ld l, a
	ld h, 0
	cp $80
	jr c, .reposition
	dec h

.reposition:
	add hl, hl
	ld e, l
	ld d, h
	ld hl, $0002
	add hl, bc
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	dec hl
	dec hl
	add hl, de
	ld a, h
	ld e, l
	pop hl
	ld [hld], a
	ld [hl], e
	jp ReadNextAudioStreamEntry

HandleAudioLoop:
	and $0f
	jp z, Jump_001_4f64

	ld [wAudioLoopRepeatCountTemp], a
	ld hl, $0002
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, $001d
	add hl, bc
	ld c, $00

.checkEntry:
	ld a, [hli]
	cp e
	jr nz, .nextEntry

	ld a, [hl]
	cp d
	jr z, .decrementLoopCounter

.nextEntry:
	inc hl
	inc c
	ld a, c
	cp $03
	jr c, .checkEntry

	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld hl, $001d
	add hl, de
	ld c, $00

.findFreeLoopSlot:
	ld a, [hli]
	or [hl]
	jr z, .storePointer

	inc hl
	inc c
	ld a, c
	cp $03
	jr c, .findFreeLoopSlot
	jp ReadNextAudioStreamEntry

.storePointer:
	push hl
	ld hl, $0002
	add hl, de
	ld a, [hli]
	ld b, [hl]
	pop hl
	ld [hl], b
	dec hl
	ld [hl], a
	ld b, 0
	ld hl, $0023
	add hl, de
	add hl, bc
	ld a, [wAudioLoopRepeatCountTemp]
	ld [hl], a
	jr HandleAudioLoop.checkArgument

.decrementLoopCounter:
	ld b, 0
	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld hl, $0023
	add hl, de
	add hl, bc
	dec [hl]
	jr z, HandleAudioLoop.clearPointer

Jump_001_4f64:
HandleAudioLoop.checkArgument:
	ld a, [wAudioStreamArgument]
	ld l, a
	ld h, 0
	cp $80
	jr c, HandleAudioLoop.newPointer
	dec h

HandleAudioLoop.newPointer:
	ld a, [wCurrentAudioChannelRecordPointer]
	ld c, a
	ld a, [wcc0e]
	ld b, a
	add hl, hl
	ld e, l
	ld d, h
	ld hl, $0002
	add hl, bc
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	dec hl
	dec hl
	add hl, de
	ld a, h
	ld e, l
	pop hl
	ld [hld], a
	ld [hl], e
	jp ReadNextAudioStreamEntry

HandleAudioLoop.clearPointer:
	ld a, c
	add a
	ld c, a
	ld b, 0
	ld hl, $001d
	add hl, de
	add hl, bc
	ld [hl], 0
	inc hl
	ld [hl], 0
	jp ReadNextAudioStreamEntry

DispatchAudioCommand:
	ld hl, ReadNextAudioStreamEntry
	push hl

	cp $ed
	ret c

; Get index from table
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	add a
	ld hl, AudioCommandTables - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a

	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, d
	cpl
	add a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z

	ld a, [wAudioStreamArgument]
	ld d, a
	jp hl

AudioCommandTables:
	dw AudioCommandCallbacks_1
	dw AudioCommandCallbacks_2
	dw AudioCommandCallbacks_3
	dw AudioCommandCallbacks_4

AudioCommandCallbacks_1:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw AudioCmd_SetSweep
	dw AudioCmd_SetDutyCycle
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_2:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw NULL
	dw AudioCmd_SetDutyCycle
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_3:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw NULL
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw NULL
	dw NULL
	dw NULL
	dw StoreWaveformIndexThenLoad
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_4:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw NULL
	dw AudioCmd_SetLengthMode
	dw NULL

AudioCmd_StopPlayback:
	pop hl
	ld a, [wCurrentSoftwareChannelId]
	ld e, a
	ld d, 0
	ld hl, wcc14
	add hl, de
	ld [hl], 0
	ld hl, wcc20
	add hl, de
	ld [hl], 0
	call SilenceHardwareChannelFromRecord
	xor a
	ld hl, $0007
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetBaseVolume:
	and $0f
	ld hl, $0007
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetAlternateVolume:
	and $0f
	ld hl, $0008
	add hl, bc
	ld [hl], a
	ret

StoreVolumeSequencePointer:
	and $0f
	ld hl, $000c
	add hl, bc
	ld [hl], a
	ret z

	add a
	add a
	add a
	ld de, $47fb
	add e
	ld e, a
	ld a, $00
	adc d
	ld d, a
	ld hl, $0010
	add hl, bc
	ld [hl], e
	inc hl
	ld [hl], d
	ret

AudioCmd_SetVolumeLowBits:
	and $0f
	ld hl, $0013
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetVolumeSequenceInterval:
	ld hl, $000d
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetLengthPreserveDuty:
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	cp $03
	ld a, d
	jr z, .return

	and $3f
	ld d, a
	ld hl, $0027
	add hl, bc
	ld a, [hl]
	and $c0
	or d

.return:
	ld [hl], a
	ret

AudioCmd_SetVolumeSequenceDurationShortening:
	ld hl, $0009
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceIndex:
	and $0f
	ld hl, $0014
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceStepInterval:
	and $0f
	ld hl, $0017
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceStartDelay:
	ld hl, $0015
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetSweep:
	ld hl, $0026
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetDutyCycle:
	and $c0
	ld d, a
	ld hl, $0027
	add hl, bc
	ld a, [hl]
	and $3f
	or d
	ld [hl], a
	ret

StoreWaveformIndexThenLoad:
	and $0f
	ld hl, $0006
	add hl, bc
	ld [hl], a

LoadWaveformToWaveRam:
	swap a
	ld hl, AudioWaveformTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld de, AUD3WAVERAM
	ld bc, $10
	jp AudioCopyMemorySetup

AudioCmd_SetMasterVolume:
	ldh [rNR50], a
	ret

AudioCmd_SetPanningMask:
	ld hl, $0004
	add hl, bc
	ld e, [hl]
	jp StoreAudioPanningMask

AudioCmd_SetLengthMode:
	ld hl, $001b
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetNoteIndexOffset:
	ld hl, $0005
	add hl, bc
	ld [hl], a
	ret

UpdateChannelVolumeSequences:
	ld c, 0
	ld hl, wcc7e
	ld de, wSoftwareChannelActivity
.checkChannel:
	push de
	push hl
	ld a, [de]
	or a
	jr z, .nextChannel

	ld a, [hli]
	or a
	jr z, .nextChannel

	ld b, a
	ld a, [hli]
	dec [hl]
	jr nz, .nextChannel

	ld [hl], a
	push bc
	ld a, c
	ld [wSoftwareChannelBeingProcessed], a
	call UpdateChannelVolumeSequence
	pop bc

.nextChannel:
	pop hl
	ld de, $002b
	add hl, de
	pop de
	inc de
	inc c
	ld a, c
	cp 6
	jr c, .checkChannel
	ret

UpdateChannelVolumeSequence:
	ld e, l
	ld d, h
	ld hl, $fffa
	add hl, de
	ld c, [hl]
	ld hl, $fffc
	add hl, de
	ld a, [hl]
	or a
	ld a, c
	jr z, .checkBaseVolume

	ld hl, $0001
	add hl, de
	ld a, [hl]
	cp $10
	jr c, .getPointer

	ld a, $0f

.getPointer:
	ld c, a
	inc a
	ld [hl], a
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	srl a
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [hl]
	bit 0, c
	jr nz, .clearTopNibble

	swap a

.clearTopNibble:
	and $0f

.checkBaseVolume:
	ld c, a
	ld hl, $fff9
	add hl, de
	ld a, [hl]
	and $0f
	add c
	sub $0f
	ld b, 0
	jr c, .storeVolume

	ld hl, $fff6
	add hl, de
	ld c, [hl]
	call EncodeAudioVolume

.storeVolume:
	ld hl, $001a
	add hl, de
	ld a, [hl]
	and $0f
	or b
	push hl
	ld hl, $001a
	add hl, de
	cp [hl]
	ld [hl], a
	pop hl
	ret z

	ld [hl], a
	inc hl
	inc hl
	set 7, [hl]
	ld a, [wSoftwareChannelBeingProcessed]
	ld c, a
	ld b, 0
	ld hl, wSoftwareChannelRegisterUpdatePending
	add hl, bc
	ld [hl], $ff
	ret

UnidentifiedData_51D7:
	cp $fd
	ei
	rst $30

UpdateChannelPitchSequences:
	ld c, $00
	ld hl, wcc86
	ld de, wSoftwareChannelActivity

.checkChannel:
	push de
	push hl
	ld a, [de]
	or a
	jr z, .nextChannel

	ld a, [hli]
	or a
	jr z, .nextChannel

	inc hl
	ld a, [hl]
	or a
	jr z, .tickStepCountdown

	dec [hl]
	jr .nextChannel

.tickStepCountdown:
	inc hl
	ld a, [hli]
	dec [hl]
	jr nz, .nextChannel

	ld [hl], a
	push bc
	ld a, c
	ld [wSoftwareChannelBeingProcessed], a
	call UpdateChannelPitchSequence
	pop bc

.nextChannel:
	pop hl
	ld de, $002b
	add hl, de
	pop de
	inc de
	inc c
	ld a, c
	cp $06
	jr c, .checkChannel
	ret

UpdateChannelPitchSequence:
	inc hl
	ld e, l
	ld d, h
	ld l, e
	ld h, d
	ld c, [hl]
	inc hl
	ld b, [hl]

.readDelta:
	ld a, [bc]
	inc bc
	ld [hl], b
	dec hl
	ld [hl], c
	cp $80
	jr nz, .applyDelta

	push hl
	ld hl, $fffb
	add hl, de
	ld a, [hl]
	add a
	ld hl, AudioPitchSequenceTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop hl
	inc hl
	jr .readDelta

.applyDelta:
	or a
	ret z

	ld hl, $0010
	add hl, de
	ld b, 0
	cp $80
	jr c, .addDelta

	dec b

.addDelta:
	add [hl]
	ld [hl], a
	inc hl
	ld a, b
	adc [hl]
	and $07
	ld b, a
	ld a, [hl]
	and $c0
	or b
	ld [hl], a
	dec hl
	push hl
	ld a, [wSoftwareChannelBeingProcessed]
	add a
	ld hl, $526e
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop hl
	ld a, [hl]
	ld [bc], a
	inc bc
	inc hl
	ld a, [hl]
	ld [bc], a
	ret


	inc de
	rst $38
	jr @+$01

	dec e
	rst $38
	ld [hli], a
	rst $38

WritePendingAudioRegisters:
	ld a, $80
	xor a
	ld [wAudioPanningAccumulator], a
	ld c, $00
	ld hl, wHardwareChannel1List

.checkChannel:
	ld a, [hl]
	or a
	jr z, .nextChannel

	ld b, a
	push hl
	ld hl, wcc1a
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [wAudioPanningAccumulator]
	or [hl]
	ld [wAudioPanningAccumulator], a
	ld a, b
	ld hl, wcc20
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [hl]
	or a
	jr z, .restoreThenNext

	ld [hl], $00
	push bc
	ld a, b
	call GetAudioChannelRecord
	push hl
	ld de, $0026
	add hl, de
	ld a, c
	call UpdateHardwareChannelRegisters
	pop hl
	ld de, $002a
	add hl, de
	res 7, [hl]
	pop bc

.restoreThenNext:
	pop hl

.nextChannel:
	ld de, $0004
	add hl, de
	inc c
	ld a, c
	cp $04
	jr c, .checkChannel

	ld a, [wAudioPanningAccumulator]
	ldh [rNR51], a
	ret

UpdateHardwareChannelRegisters:
	push bc
	push af
	ld e, l
	ld d, h
	inc de
	inc de
	ld c, a
	ld a, [de]
	push af
	ld a, c
	cp $02
	jr nz, .getAddress

	push af
	ldh a, [rNR30]
	and $7f
	ldh [rNR30], a
	pop af

.getAddress:
	push hl
	and $03
	ld c, a
	add a
	add c
	ld hl, $5320
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld c, [hl]
	ld b, 0
	pop hl
	ld a, c
	cp $04
	jr nz, .update

	inc hl

.update:
	pop af
	and $f0
	jr nz, .copy

.copy:
	call AudioCopyMemorySetup
	ld a, $77
	ldh [rNR50], a
	pop af
	cp $02
	jr nz, .return

	ldh a, [rNR52]
	or $04
	ld a, $80
	ldh [rNR30], a
	ld a, $77
	ldh [rNR50], a

.return:
	pop bc
	ret

HardwareChannelRegisterCopyTable:
	db $10, $ff, $05, $16, $ff, $04, $1a, $ff, $05, $20, $ff, $04

CheckPlaybackCompletion:
	ld a, [wCurrentPlaybackSlot]
	ld c, a
	ld b, $06
	ld hl, wChannelPlaybackSlotOwnerTable
	ld de, wSoftwareChannelActivity

.checkSlot:
	ld a, [hli]
	cp c
	jr nz, .nextSlot

	ld a, [de]
	or a
	ret nz

.nextSlot:
	inc de
	dec b
	jr nz, .checkSlot

	ld a, [wCurrentPlaybackRecord]
	or a
	jr z, CheckPlaybackCompletion.endPlayback

	cp $ff
	jr z, .repeatPlayback

	dec a
	ld [wCurrentPlaybackRecord], a

.repeatPlayback:
	call RestartPlaybackSlotChannels

Call_001_5354:
	or a
	ret

CheckPlaybackCompletion.endPlayback:
	ld a, [wCurrentPlaybackSlot]
	call ReleasePlaybackSlot
	scf
	ret

RestartPlaybackSlotChannels:
	ld a, [wCurrentPlaybackSlot]
	ld c, a
	ld b, 6
	ld hl, wChannelPlaybackSlotOwnerTable
.checkChannel:
	ld a, [hl]
	cp c
	jr nz, .nextChannel

	ld a, 7
	sub b
	push hl
	push bc
	call RestartSoftwareChannelPlayback
	pop bc
	pop hl

.nextChannel
	inc hl
	dec b
	jr nz, .checkChannel
	ret

RestartSoftwareChannelPlayback:
	ld [wCurrentSoftwareChannelId], a
	call LoadAudioChannelRecord

	ld a, [wCurrentAudioStreamStartPointer]
	ld [wcc49], a
	ld a, [wcc48]
	ld [wcc4a], a

	ld hl, wcc4c
	ld de, wcc4d
	ld bc, $25
	ld [hl], 0
	call AudioCopyMemorySetup

	ld a, 0
	ld [wcc50], a

	ld a, 2
	ld [wcc54], a
	ld a, 2
	ld [wcc5e], a

	ld a, 40
	ld [wcc5c], a

	ld a, 15
	ld [wcc4e], a

	ld a, 1
	ld [wcc52], a
	ld [wcc55], a

	ld a, [wCurrentPlaybackHardwareChannel]
	ld e, a
	ld a, 3
	call Call_001_5411

	xor a
	call StoreVolumeSequencePointer

	ld a, 8
	ld [wcc6d], a
	ld a, [wCurrentPlaybackHardwareChannel]
	cp 3
	jr nz, .setVolume

	ld a, $80
	ld [wcc6d], a
	xor a
	call StoreWaveformIndexThenLoad

.setVolume:
	ld a, [wCurrentPlaybackHardwareChannel]
	add a
	ld hl, AudioChannelVolumeRegisterTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, 0
	ldh [rNR50], a
	ld [hl], %00001000
	ld a, %01110111
	ldh [rNR50], a

	ld a, [wCurrentSoftwareChannelId]
	ld hl, wcc14
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld [hl], $ff
	call CopyToAudioChannelWram
	ret

AudioChannelVolumeRegisterTable:
	dw rNR12
	dw rNR22
	dw rNR32
	dw rNR42

Call_001_5411:
StoreAudioPanningMask:
	and $03
	ld d, a
	rrca
	swap a
	or d
	and $11
	ld d, a
	ld a, e

.loop:
	dec a
	jr z, .storeMask

	rlc d
	jr .loop

.storeMask:
	ld a, [wCurrentSoftwareChannelId]
	ld hl, wcc1a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld [hl], d
	ret

SilenceHardwareChannelFromRecord:
	ld hl, 4
	add hl, bc
	ld a, [hl]
; fallthrough

SilenceHardwareChannel:
	add a
	ld hl, AudioChannelControlRegisterTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	push hl

; Channel volume
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, 0 ; Mute
	ldh [rNR50], a
	ld [hl], %00001000
	ld a, %01110111
	ldh [rNR50], a

; Channel freq hi
	pop de
	ld hl, 8
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], %10000000
	ret

AudioChannelControlRegisterTable:
	dw rNR12
	dw rNR22
	dw rNR32
	dw rNR42

	dw rNR14
	dw rNR24
	dw rNR34
	dw rNR44

INCLUDE "data/notes.asm"

INCLUDE "engine/copy.asm"

INCLUDE "data/music.asm"

PlayerFiringSound::
; Bullet fire noise?
	db $01, $00
	dw PlayerFiringSoundStream1
	db $04, $00, $00, $00, $00, $00, $01, $00, $00

PlayerFiringSoundStream1:
	db $f0, $03, $f5, $2e, $f4, $40, $fc, $0d, $fa, $06, $fe, $0a, $fd, $01, $60, $04
	db $ff

MaxPowerFiringSound::
	db $02, $00
	dw MaxPowerFiringSoundStream1
	db $04, $00, $00, $00, $00, $00, $01, $00, $00

MaxPowerFiringSoundStream1:
	db $f0, $03, $fe, $08, $f5, $2f, $fc, $0f, $fd, $08, $fa, $01, $f4, $80, $f8, $00, $57, $04, $00, $02
	db $ff

BossDamageSound::
	db $03, $00
	dw BossDamageSoundStream1
	db $04, $00, $00, $00, $00, $00, $01, $00, $00

BossDamageSoundStream1:
	db $f0, $03, $f5, $08, $f4, $00, $fb, $02, $fe, $07, $fd, $01, $60, $04
	db $ff

DefeatSound0::
	db $03, $00, $00, $00, $00, $00, $00, $01, $00, $00, $02, $3b, $73, $05, $f0, $03
	db $fe, $0c, $f1, $77, $fd, $05, $fb, $01, $f9, $04, $10, $02, $00, $02, $ff

BossPartDestructionSound:
	db $02
	db $02, $00, $00, $00, $00, $00, $01, $00, $00, $02, $5a, $73, $05, $fe, $0b, $fd
	db $02, $f0, $03, $10, $02, $fe, $09, $f0, $01, $10, $02, $fe, $06, $f0, $02, $10
	db $02, $fe, $09, $fd, $04, $f0, $03, $10, $04, $fe, $09, $f0, $01, $10, $06, $fe
	db $06, $f0, $03, $10, $04, $f0, $01, $10, $01, $f0, $03, $10, $01, $f0, $02, $10
	db $01, $f0, $03, $fe, $03, $10, $06

	cp $01
	db $fd
	nop
	db $10
	inc b
	rst $38

PlayerDeathSound::
	db $03, $03, $00, $00, $00, $00, $00, $01, $00, $00, $02, $a9, $73, $05, $fe, $0f
	db $fd, $02, $f0, $03, $fb, $07, $f9, $04, $0f, $0f, $fe, $0d, $f0, $01, $0f, $06
	db $fe, $08, $f0, $02, $0f, $04, $f0, $01, $0f, $02, $f0, $02, $0f, $01, $f0, $01
	db $0f, $01, $f0, $01, $0f, $01, $fe, $04, $f0, $03, $0f, $08, $ff
DefeatSound1::
	db $01, $01, $e5
	db $73, $04, $00, $00, $01, $00, $00, $02, $00, $00

DefeatSound1Stream1:
	db $fe, $08, $f5, $0d, $fc, $00
	db $fb, $02, $f8, $00, $f0, $03, $f4, $40, $60, $01, $50, $01, $57, $01, $47, $01
	db $59, $01, $49, $01, $ff
DefeatSound2::
	db $00, $01, $0d, $74, $04, $00, $00, $01, $00, $00, $02
	db $00, $00, $fe, $08, $f5, $08, $fc, $00, $fb, $05, $f8, $00, $f0, $03, $f4, $40
	db $ed, $f4, $60, $01, $70, $01, $5b, $01, $6b, $01, $4a, $01, $5a, $01, $59, $01
	db $69, $01, $57, $01, $67, $01, $56, $01, $66, $01, $55, $01, $65, $01, $54, $01
	db $64, $01, $50, $01, $60, $01, $49, $01, $59, $01, $47, $01, $57, $01, $ff
DefeatSound3::
	db $03
	db $01, $00, $00, $00, $00, $00, $01, $00, $00, $02, $58, $74, $05, $fe, $07, $fd
	db $02, $f0, $03, $fb, $05, $f9, $04, $0e, $0d, $ff, $d7

unkData_001_7466:
	dr $7466, $8000
