
StageEventCallbackTable:
	dw RemoveCurrentCallback
	dw NextStage
	dw DisableBackgroundScroll
	dw SetAlternatePlayerExitFlag
	dw InitializeStageAnnouncement
	dw InitializeProtodroid
	dw InitializeCruiser
	dw InitializeRotomech
	dw InitializePincher
	dw InitializeArrowhead
	dw InitializeHarrier
	dw InitializePowerUpContainer
	dw $4000
	db $c7, $20, $e0, $41
	db $b5, $42, $cf, $43, $e6, $44, $a6, $0d, $ae, $0d, $2e, $20, $97, $0d, $f7, $20
	db $22, $23, $57, $24, $ff, $24, $09, $2d, $67, $0a, $cb, $0d, $dd, $0d, $ba, $0d
	db $c9, $2e, $18, $1b, $78, $1b, $a8, $1b, $a9, $1c, $a6, $1f, $81, $0d, $23, $21
	db $4f, $21, $7f, $21, $b2, $21, $45, $22, $fd, $40

GetStartingXCoord::
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wHorizontalScrollOffset]
	add [hl]
	ld e, a
	ret

EnemySpawnXCoords:
	db $08, $18, $20, $28, $30, $38, $48, $50, $58, $68, $70
	db $78, $80, $88, $98, $a0, $48, $50, $58, $60, $48, $58

ApplyHorizontalScrollOffsetToCoordinatePair::
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld d, a
	ld a, [wHorizontalScrollOffset]
	add [hl]
	ld e, a
	ret

OmniquadStartingCoordinates:
	db $10, $50, $20, $50, $10, $40, $10, $60, $00, $50, $20, $48, $18, $38, $18, $58
	db $30, $50, $38, $48, $28, $38, $28, $58, $38, $18, $38, $68, $60, $40, $60, $58
	db $58, $30, $58, $68, $50, $18, $50, $80, $48, $08, $48, $90, $30, $08, $30, $90
	db $28, $18, $28, $80, $20, $30, $20, $68, $18, $40, $18, $58, $18, $50, $28, $1c
	db $40, $54, $28, $8c, $1c, $08, $1c, $10, $34, $30, $2c, $40, $2c, $48, $2c, $60
	db $2c, $68, $34, $78, $1c, $98, $1c, $a0, $34, $30, $2c, $40, $2c, $48, $2c, $60
	db $2c, $68, $34, $78, $18, $50, $38, $2c, $38, $7c, $88, $1c, $88, $8c

InitializeCallbackDataPair:
	ld de, $08
	add hl, de
	push hl
	ld a, [wScriptParamLowNibble]
	add a
	ld l, a
	ld h, 0
	ld de, .firingTimingTable
	add hl, de
	pop de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, [wGameMode]
	or a
	ret z

	ldh a, [rDIV]
	and $3f
	or $0f
	ld [de], a
	dec de
	ldh a, [rDIV]
	and $07
	or $01
	ld [de], a
	ret

.firingTimingTable:
	db $e0, $f0
	db $1c, $40, $1c, $38, $18, $38, $18, $30, $16, $30, $16, $2c, $14, $2c
	db $14, $28, $12, $28, $10, $24, $0c, $24, $0a, $20, $08, $1c, $04, $18, $04, $10

InitializeSmokeEntity::
	ld bc, SmokePuffInitTemplate
	ld hl, wSmokeSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	ld a, $01
	ld [wInitialObjCollisionFlag], a
	call FindFreeEntitySlot
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, AssignSmokeGraphics
	jp SetCallbackAndDispatch


AssignSmokeGraphics:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $12
	ld [hl], a
	ld de, SmokePuffGraphicsFrame0
	call SetEntityGraphicsPointer
UpdateSmokeMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $08
	call CalculateYMovement
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, .updateSmokeAnimation
	jp SetCallbackAndDispatch


.updateSmokeAnimation:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	xor $01
	ld [bc], a
	jr nz, .scheduleSmokeMovement

	inc bc
	ld a, [bc]
	add a
	ld e, a
	ld d, 0
	ld hl, .smokePuffAnimationTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp z, FreeEntityAndRemoveCallback

.scheduleSmokeMovement:
	ld de, .resumeSmokeMovement
	jp SetCallbackAndDispatch

.resumeSmokeMovement:
	ld de, UpdateSmokeMovement
	jp SetCallbackAndDispatch

.smokePuffAnimationTable:
	db $77, $10
	db $7b, $10
	db $7f, $10
	db $77, $10

SmokePuffInitTemplate:
	db $12, $00, $00, $00, $00

SmokePuffGraphicsFrame0:
	db $22, $00, $24, $00
	db $26, $00, $28, $00
	db $2a, $00, $2c, $00
