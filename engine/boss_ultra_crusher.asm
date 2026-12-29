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
	ld de, UltraCrusherInitTemplate + $08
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
	ld de, UltraCrusherInitTemplate + $08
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
	ld de, UltraCrusherInitTemplate + $08
	call SetEntityGraphicsPointer
	ld de, CheckUltraCrusherCollision
	jp SetCallbackAndDispatch

CheckUltraCrusherCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .setMovementCallback

	ld de, UltraCrusherInitTemplate + $18
	call SetEntityGraphicsPointer

.setMovementCallback
	ld de, UpdateUltraCrusherMovement
	jp SetCallbackAndDispatch

HandleUltraCrusherExit:
	ld a, $01
	ld [wBossEncounterEnding], a
	ld [wPlayerInvincible], a
	ld de, DelayThenHideBackground
	call FindFreeCallbackSlot
	jp FinishBossExitAndStartStageTransition

UltraCrusherInitTemplate:
	db $24, $10, $10, $02, $02, $1c, $1c, $60, $8c, $00, $8e, $00, $8e, $20, $8c, $20
	db $90, $00, $92, $00, $92, $20, $90, $20, $8c, $10, $8e, $10, $8e, $30, $8c, $30
	db $90, $10, $92, $10, $92, $30, $90, $30
