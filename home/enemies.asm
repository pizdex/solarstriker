InitializeProtodroid:
	ld bc, ProtodroidInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureProtodroid
	jp SetCallbackAndDispatch


.configureProtodroid:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, ProtodroidMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, ProtodroidGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


SetEnemyGraphicsAndStartUpdateCycle:
	call SetEntityGraphicsPointer
	ld de, UpdateScriptedEnemyMovementCallback
	ld a, [wCallbackIndex]
	and $01
	jp nz, SetCallbackAndDispatch

	ld de, CheckScriptedEnemyCollision
	jp SetCallbackAndDispatch


UpdateScriptedEnemyMovementCallback:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	call UpdateScriptedEnemyMovement
	ld d, $22
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, .tryFireScriptedEnemyShot
	jp SetCallbackAndDispatch


.tryFireScriptedEnemyShot:
	call TryScheduleEnemyShot
	ld de, CheckScriptedEnemyCollision
	jp SetCallbackAndDispatch


CheckScriptedEnemyCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateScriptedEnemyMovementCallback
	jp SetCallbackAndDispatch


ProtodroidMovementScriptTable:
	db $31, $35, $29, $35
ProtodroidInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
ProtodroidGraphics:
	db $2e, $00, $2e, $20

InitializeCruiser:
	ld bc, .cruiserInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureCruiser
	jp SetCallbackAndDispatch


.configureCruiser:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .cruiserMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, .cruiserGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.cruiserMovementScriptTable:
	db $4f, $35, $61, $35
.cruiserInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
.cruiserGraphics:
	db $30, $00, $30, $20

InitializeRotomech:
	ld bc, RotomechInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureRotomech
	jp SetCallbackAndDispatch


.configureRotomech:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, RotomechMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, RotomechGraphicsFrame0
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setRotomechMovementCallback

	ld de, UpdateRotomechState
	jp SetCallbackAndDispatch


.setRotomechMovementCallback:
	ld de, UpdateRotomechMovement
	jp SetCallbackAndDispatch


UpdateRotomechMovement:
	call UpdateScriptedEnemyMovement
	ld d, $22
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

	ld de, .tryFireRotomechShot
	jp SetCallbackAndDispatch


.tryFireRotomechShot:
	call TryScheduleEnemyShot
	ld de, UpdateRotomechState
	jp SetCallbackAndDispatch


UpdateRotomechState:
	call CheckEnemyCollisionWithPlayer
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 20
	add hl, bc
	inc [hl]
	ld a, [hl]
	and 3
	add a
	ld e, a
	ld d, 0
	ld hl, RotomechAnimationTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	ld de, UpdateRotomechMovement
	jp SetCallbackAndDispatch


RotomechMovementScriptTable:
	db $73, $35, $7f, $35
RotomechAnimationTable:
	db $08, $1b, $10, $1b, $0c, $1b, $14, $1b
RotomechInitTemplate:
	db $12, $08, $08, $00
	db $fe, $10, $12, $00
RotomechGraphicsFrame0:
	db $32, $00, $32, $20, $34, $00, $34, $20, $36, $60, $36, $00
	db $36, $20, $36, $40

	ld bc, BatwingInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureBatwing
	jp SetCallbackAndDispatch


ConfigureBatwing:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .batwingMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, BatwingGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.batwingMovementScriptTable:
	db $8b, $35

	sub l
	dec [hl]

BatwingInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
BatwingGraphics:
	db $42, $00, $42, $20

InitializePincher:
	ld bc, .pincherInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configurePincher
	jp SetCallbackAndDispatch


.configurePincher:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .pincherMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, .pincherGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.pincherMovementScriptTable:
	db $9f, $35, $c3, $35
.pincherInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
.pincherGraphics:
	db $38, $00, $38, $20

	ld bc, .zigzagInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureZigzag
	jp SetCallbackAndDispatch


.configureZigzag:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, .zigzagMovementTable
	call InitializeMovementScriptFromTable
	ld de, .zigzagGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


.zigzagMovementTable:
	db $e7, $35, $e9, $35
.zigzagInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
.zigzagGraphics:
	db $4a, $00, $4a, $20

	ld bc, BlazerInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureBlazer
	jp SetCallbackAndDispatch


.configureBlazer:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, wEntityTable + 2
	ld e, [hl]
	ld d, 0
	ld bc, BlazerInitTemplate
	call ResetEntityAttributes
	ld de, BlazerGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setStatusCallback

	ld de, TryFireBlazerShot
	jp SetCallbackAndDispatch


.setStatusCallback:
	ld de, UpdateBlazerStatus
	jp SetCallbackAndDispatch


UpdateBlazerStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0a
	add hl, de
	ld d, $53
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld d, $06
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, TryFireBlazerShot
	jp SetCallbackAndDispatch


TryFireBlazerShot:
	push bc
	call TryScheduleEnemyShot
	pop bc
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateBlazerStatus
	jp SetCallbackAndDispatch


BlazerInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $1212
BlazerGraphics:
	dw $0044
	dw $2044

InitializeArrowhead:

	ld bc, ArrowheadInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureArrowhead
	jp SetCallbackAndDispatch


.configureArrowhead:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0010
	add hl, bc
	ld a, $20
	ld [hl], a
	ld de, ArrowheadGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .arrowheadMovementCallback

	ld de, CheckArrowheadCollision
	jp SetCallbackAndDispatch


.arrowheadMovementCallback:
	ld de, UpdateArrowheadMovement
	jp SetCallbackAndDispatch


UpdateArrowheadMovement:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	ld hl, $0010
	add hl, bc
	cp $90
	jp nc, FreeEntityAndRemoveCallback

	cp $30
	jr c, .applyArrowheadMovement

	inc [hl]
	inc [hl]

.applyArrowheadMovement:
	ld a, [hl]
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0c
	add hl, de
	ld d, $22
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, .tryFireArrowheadShot
	jp SetCallbackAndDispatch


.tryFireArrowheadShot:
	call TryScheduleEnemyShot
	ld de, CheckArrowheadCollision
	jp SetCallbackAndDispatch


CheckArrowheadCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateArrowheadMovement
	jp SetCallbackAndDispatch


ArrowheadInitTemplate:
	dw $0812
	dw $0008
	dw $14fe
	dw $0012
ArrowheadGraphics:
	dw $003a
	dw $203a

	ld bc, MiditronInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureMiditron
	jp SetCallbackAndDispatch


ConfigureMiditron:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, MiditronMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, MiditronGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, SetAlternateFireEnemyMovementCallback

	ld de, CheckAlternateFireEnemyCollision
	jp SetCallbackAndDispatch


Func_1cd6:
SetAlternateFireEnemyMovementCallback:
	ld de, UpdateAlternateFireEnemyMovement
	jp SetCallbackAndDispatch


UpdateAlternateFireEnemyMovement:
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
	cp $e0
	jp nc, FreeEntityAndRemoveCallback

	ld de, .tryFireAlternateShot
	jp SetCallbackAndDispatch


.tryFireAlternateShot:
	ld a, [bc]
	call GetEntityStructPointer
	call CheckEnemyShotTimer
	or a
	jr nz, .setCollisionCallback

	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setCollisionCallback

	ld bc, $0806
	call StoreOffsetEntityPosition
	ld de, TrySpawnAlternateEnemyProjectile
	call FindFreeCallbackSlot

.setCollisionCallback:
	ld de, CheckAlternateFireEnemyCollision
	jp SetCallbackAndDispatch


CheckAlternateFireEnemyCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateAlternateFireEnemyMovement
	jp SetCallbackAndDispatch

MiditronMovementScriptTable:
	dw MiditronMovementScriptA
	dw MiditronMovementScriptB
MiditronInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0212
MiditronGraphics:
	dw $0048
	dw $2048

InitializeHarrier:
	ld bc, HarrierInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureHarrier
	jp SetCallbackAndDispatch


.configureHarrier:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, HarrierGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, .setUpdateHarrierMovementCallback

	ld de, CheckHarrierCollision
	jp SetCallbackAndDispatch


.setUpdateHarrierMovementCallback:
	ld de, UpdateHarrierVerticalMovement
	jp SetCallbackAndDispatch


UpdateHarrierVerticalMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld d, $32
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld a, $28
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, wEntityTable + 1
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [de]
	sub $04
	cp [hl]
	jr nc, .setUpdateHarrierStatusCallback

	inc de
	inc hl
	ld a, [de]
	cp [hl]
	jr c, .activateHarrierHorizontalMovement

	xor a

.activateHarrierHorizontalMovement:
	ld hl, $000f
	add hl, bc
	inc [hl]
	ld hl, $0011
	add hl, bc
	ld [hl], a

.setUpdateHarrierStatusCallback:
	ld de, UpdateHarrierStatus
	jp SetCallbackAndDispatch


UpdateHarrierHorizontalMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld d, $22
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld d, $60
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr z, .applyHorizontalMovement

	ld d, $a0

.applyHorizontalMovement:
	ld a, d
	call CalculateXMovement
	ld a, [wCalculatedXMovement]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	ld de, UpdateHarrierStatus
	jp SetCallbackAndDispatch


UpdateHarrierStatus:
	call TryScheduleEnemyShot
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld a, [hl]
	add $20
	cp $d0
	jp nc, FreeEntityAndRemoveCallback

	ld de, CheckHarrierCollision
	jp SetCallbackAndDispatch


CheckHarrierCollision:
	call CheckEnemyCollisionWithPlayer
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0f
	add hl, de
	ld a, [hl]
	or a
	jr z, .skipHorizontalMovement

	ld de, UpdateHarrierHorizontalMovement
	jp SetCallbackAndDispatch


.skipHorizontalMovement:
	ld de, UpdateHarrierVerticalMovement
	jp SetCallbackAndDispatch


HarrierInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
HarrierGraphics:
	db $3c, $00, $3c, $20
