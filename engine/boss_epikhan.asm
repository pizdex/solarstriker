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
	ld de, EpikhanMovementScript
	call InitializeMovementScript
	ld de, EpikhanInitTemplate + $08
	call SetEntityGraphicsPointer
	ld de, UpdateEpikhanMovement
	jp SetCallbackAndDispatch


UpdateEpikhanMovement:
	call UpdateScriptedEnemyMovementNoDrift
	cp [hl]
	jp c, HandleEpikhanDefeat

	ld a, $05
	ld [wEnemyShotSpeedLevel], a
	ld de, UpdateEpikhanStatus
	jp SetCallbackAndDispatch

HandleEpikhanDefeat:
	ld de, EpikhanInitTemplate + $08
	call SetEntityGraphicsPointer
	jp StartBossDestructionSequence


UpdateEpikhanStatus:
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
	jr nz, .restoreBaseGraphics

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

.restoreBaseGraphics:
	ld de, EpikhanInitTemplate + $08
	call SetEntityGraphicsPointer
	ld de, CheckEpikhanCollision
	jp SetCallbackAndDispatch


CheckEpikhanCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .scheduleMovement

	ld de, EpikhanInitTemplate + $18
	call SetEntityGraphicsPointer

.scheduleMovement:
	ld de, UpdateEpikhanMovement
	jp SetCallbackAndDispatch

HandleEpikhanExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	jp FinishBossExitAndStartStageTransition

EpikhanInitTemplate:
	db $24, $10, $10, $02, $02, $1c, $1c, $60, $64, $00, $66, $00, $66, $20, $64, $20
	db $68, $00, $6a, $00, $6a, $20, $68, $20, $64, $10, $66, $10, $66, $30, $64, $30
	db $68, $10, $6a, $10, $6a, $30, $68, $30
