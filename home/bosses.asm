InitializeStageFourBoss:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10

.clearStateBytes
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld de, .center
	call FindFreeCallbackSlot
	ld b, $02

.verticalInitCallbacks:
	push bc
	ld de, .verticalPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .verticalInitCallbacks

	ld b, $02

.horizontalInitCallbacks:
	push bc
	ld de, .horizontalPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .horizontalInitCallbacks

	ld de, WaitForBossFiringStart
	jp SetCallbackAndDispatch

.center
	ld bc, StageFourBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	jr .registerPart

.verticalPart
	ld bc, StageFourBossVerticalInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	jr .registerPart

.horizontalPart
	ld bc, StageFourBossHorizontalInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

.registerPart
	call AssignBossPartIndex
	ld de, .configureStageFourBoss
	jp SetCallbackAndDispatch

.configureStageFourBoss:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	push af
	ld hl, $0f4e
	call ApplyHorizontalScrollOffsetToCoordinatePair
	pop af
	ld bc, StageFourBossCenterInitTemplate
	or a
	jr z, .applyTemplate

	ld bc, StageFourBossVerticalInitTemplate
	cp $03
	jr c, .applyTemplate

	ld bc, StageFourBossHorizontalInitTemplate

.applyTemplate
	call ResetEntityAttributes
	ld de, .checkPartAndSetup
	jp SetCallbackAndDispatch

.checkPartAndSetup:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr nz, .setPartCallback

	ld de, UpdateStageFourBossStatus
	jp SetCallbackAndDispatch

.setPartCallback
	ld de, UpdateStageFourBossPartStatus
	jp SetCallbackAndDispatch

UpdateStageFourBossStatus:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jr c, HandleStationaryBossDefeat

	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, CheckStageFourBossCollision
	jp SetCallbackAndDispatch

HandleStationaryBossDefeat:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	ld a, $14
	call AddPlayerScore
	ld de, StartStationaryBossDestructionSequence
	jp SetCallbackAndDispatch

CheckStageFourBossCollision:
	call CheckPlayerCenterInEnemyHitbox
	ld de, .checkForHit
	jp SetCallbackAndDispatch

.checkForHit
	call CheckForNewEnemyDamage
	or a
	jr z, .setStatusCallback

	ld [wScreenShakeRequested], a

.setStatusCallback
	ld de, UpdateStageFourBossStatus
	jp SetCallbackAndDispatch

StartStationaryBossDestructionSequence:
	ld hl, $18
	add hl, bc
	ld a, [hl]
	inc [hl]
	and $07
	jp nz, AdvanceToNextCallback

	call AdvanceBossDestructionCounter
	cp $07
	jp z, FinishBossExitAndStartStageTransition

	ld hl, SmokeSpawnOffsetTable
	call TriggerSmokeEffect
	jp AdvanceToNextCallback

StageFourBossCenterInitTemplate:
	dw $0812
	dw $fe08
	dw EnemyShotMovementTable2
	dw $6014 ; packed byte pair, not an address

StageFourBossVerticalInitTemplate:
	dw $1832
	dw $0008
	dw $3000
	dw $f010

StageFourBossHorizontalInitTemplate:
	dw $0814
	dw $0010
	dw $1000
	dw $f020

SmokeSpawnOffsetTable:
	dw $0000
	dw $1010
	dw $f010
	dw $10f0
	dw $f0f0
	dw $2000
	db $00

InitializeStageFiveBoss:
	ldh [$ffaf], a
	ld hl, wNextBossPartIndex
	ld b, $10

.clearStateBytes:
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld de, .initializeCenter
	call FindFreeCallbackSlot
	ld de, WaitForBossFiringStart
	call FindFreeCallbackSlot
	ld de, WaitForBossAlternateFiringStart
	jp SetCallbackAndDispatch

.initializeCenter:
	ld bc, StageFiveBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	call AssignBossPartIndex
	ld de, .configureCenter
	jp SetCallbackAndDispatch

.configureCenter:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0f78
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld bc, StageFiveBossCenterInitTemplate
	call ResetEntityAttributes
	ld de, .handleActivation
	jp SetCallbackAndDispatch

.handleActivation:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, UpdateStageFiveBossStatus
	jp SetCallbackAndDispatch

UpdateStageFiveBossStatus:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jp c, HandleStationaryBossDefeat

	ld de, $0000
	call AddVelocityToEntityCoords
	ld a, $05
	ld [wEnemyShotSpeedLevel], a
	ld de, .checkCollision
	jp SetCallbackAndDispatch

.checkCollision
	call CheckPlayerCenterInEnemyHitbox
	ld de, .checkForHit
	jp SetCallbackAndDispatch

.checkForHit
	call CheckForNewEnemyDamage
	or a
	jr z, .checkPlayerAbove

	ld [wScreenShakeRequested], a

.checkPlayerAbove
	ld hl, wEntityTable + 1
	ld a, [hl]
	cp $34
	jr nc, .setStatusCallback

	ld a, 1
	ld [wPlayerDeathRequested], a

.setStatusCallback
	ld de, UpdateStageFiveBossStatus
	jp SetCallbackAndDispatch

StageFiveBossCenterInitTemplate:
	dw $0812
	dw $0008
	dw $1000
	dw $7010 ; packed byte pair, not an address

InitializeFinalBoss:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10

.clearStateBytes:
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld [wBossFiringSequenceIndex], a
	ld de, .center
	call FindFreeCallbackSlot
	ld de, WaitForFinalBossFiringStart
	call FindFreeCallbackSlot
	jp RemoveCurrentCallback

.center:
	ld bc, FinalBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	call AssignBossPartIndex
	ld de, .configureCenter
	jp SetCallbackAndDispatch

.configureCenter:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0fa0
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld bc, FinalBossCenterInitTemplate
	call ResetEntityAttributes
	ld de, .handleActivation
	jp SetCallbackAndDispatch

.handleActivation:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, UpdateFinalBossStatus
	jp SetCallbackAndDispatch

UpdateFinalBossStatus:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jr c, .handleFinalBossDefeat

	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, .checkFinalBossCollision
	jp SetCallbackAndDispatch

.handleFinalBossDefeat:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	ld a, $24
	call AddPlayerScore
	call IncrementPlayerLives
	ld de, StartStationaryBossDestructionSequence
	jp SetCallbackAndDispatch

.checkFinalBossCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .tryShot

	ld [wScreenShakeRequested], a

.tryShot
	ld de, .tryFireFinalBossSpread
	jp SetCallbackAndDispatch

.tryFireFinalBossSpread:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	jr nz, .setStatusCallback

	ld de, wEnemyFiringSequenceSpawnY
	ld bc, $0804
	call StoreOffsetEntityPosition
	ld a, $06
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, UpdateEnemyFiringSequence
	call FindFreeCallbackSlot

.setStatusCallback
	ld de, UpdateFinalBossStatus
	jp SetCallbackAndDispatch

FinalBossCenterInitTemplate:
	dw $0812
	dw $0008
	dw $1000
	dw $8010
	dw $1023
	dw $000c
	dw $2000
	dw $e018
