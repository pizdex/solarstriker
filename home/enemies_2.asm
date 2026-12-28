ConfigureAnthrop:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, AnthropMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, AnthropGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setMovementCallback

	ld de, CheckAnthropCollision
	jp SetCallbackAndDispatch


.setMovementCallback:
	ld de, UpdateAnthropMovement
	jp SetCallbackAndDispatch


UpdateAnthropMovement:
	call UpdateScriptedEnemyMovement
	ld d, $52
	cp [hl]
	jp c, HandleEnemyDefeat

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $e0
	jp nc, FreeEntityAndRemoveCallback

	ld de, .tryFireAnthropMissile
	jp SetCallbackAndDispatch


.tryFireAnthropMissile:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	jr nz, .setCollisionCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setCollisionCallback

	ld bc, $0800
	call StoreOffsetEntityPosition
	call RegisterAnthropMissileCallback

.setCollisionCallback:
	ld de, CheckAnthropCollision
	jp SetCallbackAndDispatch


CheckAnthropCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateAnthropMovement
	jp SetCallbackAndDispatch


AnthropMovementScriptTable:
	dw AnthropMovementScriptA
	dw AnthropMovementScriptB
AnthropInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
AnthropGraphics:
	dw $0046
	dw $2046

InitializeTerraCannon:

	ld bc, TerraCannonInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureTerraCannon
	jp SetCallbackAndDispatch


.configureTerraCannon:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, TerraCannonGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setPositionCallback

	ld de, UpdateTerraCannonStatus
	jp SetCallbackAndDispatch


.setPositionCallback:
	ld de, UpdateTerraCannonPosition
	jp SetCallbackAndDispatch


UpdateTerraCannonPosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wDisableBackgroundScroll]
	or a
	jr nz, .stopMovement

	ld a, $08
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	jr .applyMovement

.stopMovement:
	xor a

.applyMovement:
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, .tryFireTerraCannonShot
	jp SetCallbackAndDispatch

.tryFireTerraCannonShot:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	jr nz, .setStatusUpdateCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setStatusUpdateCallback

	ld bc, $0804
	call StoreOffsetEntityPosition
	ld de, TrySpawnEnemyProjectile
	call FindFreeCallbackSlot

.setStatusUpdateCallback:
	ld de, UpdateTerraCannonStatus
	jp SetCallbackAndDispatch


UpdateTerraCannonStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0a
	add hl, de
	ld d, $13
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, UpdateTerraCannonPosition
	jp SetCallbackAndDispatch


TerraCannonInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $18
TerraCannonGraphics:
	db $50, $00, $50, $20

	ld bc, OctopodInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureOctopod
	jp SetCallbackAndDispatch


ConfigureOctopod:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .octopodMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, OctopodGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.octopodMovementScriptTable:
	dw OctopodMovementScriptA
	dw OctopodMovementScriptB
OctopodInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
OctopodGraphics:
	dw $0052
	dw $2052

InitializeSkimbot:

	ld bc, .skimbotInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureSkimbot
	jp SetCallbackAndDispatch


.configureSkimbot:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, SkimbotMovementScript
	call InitializeMovementScript
	ld de, .skimbotGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.skimbotInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
.skimbotGraphics:
	dw $0054
	dw $2054

	ld bc, .twerkInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureTwerk
	jp SetCallbackAndDispatch


.configureTwerk:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, TwerkMovementScript
	call InitializeMovementScript
	ld de, .twerkGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.twerkInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
.twerkGraphics:
	dw $0040
	dw $2040

.initializeScarab:
	ld bc, .scarabInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureScarab
	jp SetCallbackAndDispatch


.configureScarab:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .scarabMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, .scarabGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.scarabMovementScriptTable:
	dw ScarabMovementScriptA
	dw ScarabMovementScriptB
.scarabInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
.scarabGraphics:
	dw $004c
	dw $204c

.initializeMack:

	ld bc, .mackInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureMack
	jp SetCallbackAndDispatch


.configureMack:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, MackMovementScript
	call InitializeMovementScript
	ld de, .mackGraphics
	call SetEntityGraphicsPointer
	jp Func_1cd6


.mackInitTemplate:
	dw $1022
	dw $0008
	dw $20fe
	dw $0412
.mackGraphics:
	dw $004e
	dw $204e
	dw $0062
	dw $2062

	ld bc, VexorInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureVexor
	jp SetCallbackAndDispatch


.configureVexor:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, VexorMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, VexorGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setMovementCallback

	ld de, CheckVexorCollision
	jp SetCallbackAndDispatch


.setMovementCallback:
	ld de, UpdateVexorMovement
	jp SetCallbackAndDispatch


UpdateVexorMovement:
	call UpdateScriptedEnemyMovement
	ld d, $32
	cp [hl]
	jp c, HandleEnemyDefeat

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $90
	jp nc, FreeEntityAndRemoveCallback

	ld de, .tryFireVexorShot
	jp SetCallbackAndDispatch


.tryFireVexorShot:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	jr nz, .setCollisionCallback

	ld a, [wFiringSpawnAttemptsCounter]
	or a
	jr nz, .setCollisionCallback

	ld de, wEnemyFiringSequenceSpawnY
	ld bc, $0804
	call StoreOffsetEntityPosition
	ld a, $03
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, UpdateEnemyFiringSequence
	call FindFreeCallbackSlot

.setCollisionCallback:
	ld de, CheckVexorCollision
	jp SetCallbackAndDispatch


CheckVexorCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateVexorMovement
	jp SetCallbackAndDispatch


VexorMovementScriptTable:
	db $ed, $36, $fd, $36
VexorInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $02
VexorGraphics:
	db $56, $00, $56, $20

	ld bc, WarhawkInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureWarhawk
	jp SetCallbackAndDispatch


ConfigureWarhawk:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .warhawkMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, WarhawkGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setMovementCallback

	ld de, CheckAlternateFireEnemyCollision
	jp SetCallbackAndDispatch


.setMovementCallback:
	ld de, UpdateAlternateFireEnemyMovement
	jp SetCallbackAndDispatch


.warhawkMovementScriptTable:
	dw WarhawkMovementScriptA
	dw WarhawkMovementScriptB
WarhawkInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0212
WarhawkGraphics:
	dw $0058
	dw $2058

RegisterAnthropMissileCallback:
	ld de, .initializeAnthropMissile
	call FindFreeCallbackSlot
	ret


.initializeAnthropMissile:
	ld bc, AnthropMissileInitTemplate
	ld hl, wEnemyShotSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	xor a
	ld [wInitialObjCollisionFlag], a
	call FindFreeEntitySlot
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld a, [wAllocatedEntityIndex]
	ld [de], a
	xor a
	ld hl, wEnemyShotSpawnY
	ld [hli], a
	ld [hli], a
	ld de, .configureAnthropMissile
	jp SetCallbackAndDispatch


.configureAnthropMissile:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, AnthropMissileGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setMovementCallback

	ld de, CheckAnthropMissileCollision
	jp SetCallbackAndDispatch


.setMovementCallback:
	ld de, UpdateAnthropMissileMovement

.jr_22d2:
	jp SetCallbackAndDispatch


UpdateAnthropMissileMovement:
	ld a, [bc]
	call GetEntityStructPointer
	push hl
	ld d, 8
	ld e, 0
	call AddVelocityToEntityCoords
	pop hl
	ld de, $0c
	add hl, de
	ld d, $52
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, .checkAnthropMissileOutOfBounds
	jp SetCallbackAndDispatch


.checkAnthropMissileOutOfBounds:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	ld de, .tryFireAnthropMissileShot
	jp SetCallbackAndDispatch


.tryFireAnthropMissileShot:
	call TryScheduleEnemyShot
	or a
	jp z, FreeEntityAndRemoveCallback

	ld de, CheckAnthropMissileCollision
	jp SetCallbackAndDispatch


CheckAnthropMissileCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateAnthropMissileMovement
	jp SetCallbackAndDispatch


AnthropMissileInitTemplate:
	dw $0812
	dw $0008
	dw $1000
	dw $0210
AnthropMissileGraphics:
	dw $0012
	dw $2012
