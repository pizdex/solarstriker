HandleShotRequest:
	ld bc, wPlayerShotCooldown
	ld a, [bc]
	or a
	jp z, AdvanceToNextCallback

	cp $01
	jr z, .tryFirePlayerShot

	inc a
	and $07
	ld [bc], a
	jp AdvanceToNextCallback

.tryFirePlayerShot:
	inc a
	ld [bc], a
	ld a, [wWeaponPowerLevel]
	ld de, FindEmptyShotSlot
	jp SetCallbackAndDispatch

InitializePlayerShot:
	ld bc, PlayerShotNarrowInitTemplate
	ld de, $0000
	ld a, [wPlayerShotAllocationIndex]
	inc a
	ld [wPlayerShotAllocationIndex], a
	call TryInitializeEntityAtIndex
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, WaitForShotRequest
	jp SetCallbackAndDispatch

InitializePlayerShotAttributes:
	ld a, [wWeaponPowerLevel]
	or a
	jr z, .setNarrowTemplate

	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, 18
	ld [bc], a
	ld bc, PlayerShotWideInitTemplate
	jr .resetAttributes

.setNarrowTemplate:
	ld a, [hli]
	ld d, a
	ld a, [hl]
	add 6
	ld e, a
	ld bc, PlayerShotNarrowInitTemplate

.resetAttributes:
	jp ResetEntityAttributes

CheckEntityOutOfBounds:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jr nc, .markForRemoval

	ld a, [hl]
	add $20
	cp $d0
	jr nc, .markForRemoval

	xor a
	ret

.markForRemoval:
	ld a, $ff
	ret

CheckNarrowShotCollision:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionPointY
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	jr CheckActiveEntitiesForShotCollision

CheckWideShotCollisionLeft:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionPointY
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	sub 4
	ld [bc], a
	jr CheckActiveEntitiesForShotCollision

CheckWideShotCollisionRight:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionPointY
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	add 4
	ld [bc], a

CheckActiveEntitiesForShotCollision:
	ld hl, wc7c0
	ld b, 12

.checkCurrentEntityForCollision:
	push hl
	ld a, [hl]
	or a
	jp z, .moveToNextEntity

	ld de, $05
	add hl, de
	ld a, [hli]
	or a
	jr nz, .moveToNextEntity

	inc hl
	inc hl
	push hl
	call CheckCollision
	pop hl
	ld a, c
	or a
	jr z, .moveToNextEntity

	ld de, $05
	add hl, de
	ld a, [wPlayerShotDamage]
	add [hl]
	ld [hl], a
	pop hl
	ld a, 1
	ret

.moveToNextEntity:
	pop hl
	ld de, $10
	add hl, de
	dec b
	jp nz, .checkCurrentEntityForCollision
	ld a, b
	ret

PlayerShotNarrowInitTemplate:
	db $11, $08, $04, $00, $01, $10, $07

PlayerShotWideInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12

PlayerShotDamageByPowerLevel:
	db $01, $02, $02, $03, $03, $04
PlayerShotGraphicsByPowerLevel:
	db $eb, $18, $ed, $18, $ed, $18, $f1, $18, $f1, $18
	db $f5, $18, $0c, $00, $0c, $00, $0c, $20, $0e, $00, $0e, $20, $1c, $00, $1e, $00

FindEmptyShotSlot:
	ld bc, wWeaponShotSlots
	ld a, [bc]
	or a
	jr z, .queuePlayerShot

	inc bc
	ld a, [bc]
	or a
	jr z, .queuePlayerShot

	inc bc
	ld a, [bc]
	or a
	jr z, .queuePlayerShot
	jr .scheduleShotRequestCallback

.queuePlayerShot:
	ld a, [wWeaponPowerLevel]
	inc a
	ld [bc], a
	ld a, [wSoundSuppressionTimer]
	or a
	call z, .choosePlayerFiringSound

.scheduleShotRequestCallback:
	ld de, HandleShotRequest
	jp SetCallbackAndDispatch

.choosePlayerFiringSound:
	ld hl, PlayerFiringSound
	ld a, [wWeaponPowerLevel]
	cp 5
	jr nz, .playPlayerFiringSound

	ld hl, MaxPowerFiringSound
.playPlayerFiringSound:
	ld a, $01
	jp SetupAudioPlayback

WaitForShotRequest:
	ld a, [bc]
	ld l, a
	ld h, 0
	ld de, wca50
	add hl, de
	ld a, [hl]
	or a
	jp z, AdvanceToNextCallback

	ld de, .configurePlayerShot
	jp SetCallbackAndDispatch


.configurePlayerShot:
	ld a, [bc]
	call GetEntityStructPointer
	ld b, h
	ld c, l
	ld hl, wEntityTable + 1
	call InitializePlayerShotAttributes
	ld a, [wWeaponPowerLevel]
	add a
	ld l, a
	ld h, 0
	ld de, PlayerShotGraphicsByPowerLevel
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	ld de, UpdateShotPosition
	jp SetCallbackAndDispatch


UpdateShotPosition:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $e0
	jr nc, .deactivateShot

	ld a, [hl]
	add $20
	cp $d0
	jr nc, .deactivateShot

	ld d, $f8
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, .checkPlayerShotCollision
	jp SetCallbackAndDispatch

.deactivateShot:
	ld de, .deactivatePlayerShot
	jp SetCallbackAndDispatch


.checkPlayerShotCollision:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wWeaponPowerLevel]
	ld l, a
	ld h, 0
	ld de, PlayerShotDamageByPowerLevel
	add hl, de
	ld a, [hl]
	ld [wPlayerShotDamage], a
	ld a, [wWeaponPowerLevel]
	or a
	jr z, .narrowShot

	call CheckWideShotCollisionLeft
	or a
	jr nz, .deactivateShot2

	call CheckWideShotCollisionRight
	jr z, .setUpdatePositionCallback

	jr .deactivateShot2

.narrowShot:
	call CheckNarrowShotCollision
	or a
	jr z, .setUpdatePositionCallback

.deactivateShot2:
	ld de, .deactivatePlayerShot
	jp SetCallbackAndDispatch


.setUpdatePositionCallback:
	ld de, UpdateShotPosition
	jp SetCallbackAndDispatch


.deactivatePlayerShot:
	ld a, [bc]
	ld l, a
	ld h, 0
	ld de, wca50
	add hl, de
	xor a
	ld [hl], a
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $11
	ld [hl], a
	inc hl
	xor a
	ld [hl], a
	ld de, WaitForShotRequest
	jp SetCallbackAndDispatch
