ReadMovementScriptCommand::
	ld hl, $000c
	add hl, bc
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	inc bc
	ld de, $0000
	rlca
	jr nc, .checkBit6
	ld d, $fd

.checkBit6
	rlca
	jr nc, .checkBit5
	ld d, $03

.checkBit5
	rlca
	jr nc, .checkBit4
	ld e, $fd

.checkBit4
	rlca
	jr nc, .checkBit3
	ld e, $03

.checkBit3
	rlca
	jr c, AdvanceToNextMovementSequence
	ld a, b
	ld [hld], a
	ld [hl], c
	ret

AdvanceToNextMovementSequence:
	dec hl
	dec hl
	ld a, [hld]
	ld c, [hl]
	ld b, a
	inc bc
	inc bc
	ld a, c
	ld [hli], a
	ld [hl], b
	inc hl
	ld a, [bc]
	ld [hli], a
	inc bc
	ld a, [bc]
	ld [hli], a
	ret

InitializeStageEventReader:
	xor a
	ld hl, wStageEventPointer
	ld [hli], a
	ld a, $d8
	ld [hl], a
	ld de, .scheduleStageEvents
	jp SetCallbackAndDispatch

.scheduleStageEvents:
	ld hl, wStageEventPointer
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld hl, wStageTickCounter
	ld a, [bc]
	cp [hl]
	jp nz, AdvanceToNextCallback

	inc hl
	inc bc
	ld a, [bc]
	cp [hl]
	jp nz, AdvanceToNextCallback

	inc bc
	ld a, [bc]
	or a
	jp z, RemoveCurrentCallback
	dec a
	jp z, NextStage

	inc a
	push bc
	add a
	ld l, a
	ld h, 0
	ld de, StageEventCallbackTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call FindFreeCallbackSlot

	pop bc
	ld hl, wScriptParamHighNibble
	inc bc
	ld e, $02

.unpackParameters:
	ld a, [bc]
	ld d, a
	swap a
	and $0f
	ld [hli], a
	ld a, d
	and $0f
	ld [hli], a
	inc bc
	dec e
	jr nz, .unpackParameters

	ld hl, wStageEventPointer
	ld a, c
	ld [hli], a
	ld [hl], b
	ld hl, wScriptParamLowNibble
	ld b, [hl]
	ld a, [wSecondStageEventParamMask]
	and b
	ld [hl], a
	jp AdvanceToNextCallback

.increaseScrollSpeed
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld hl, rSCY
	dec [hl]
	jp AdvanceToNextCallback

DisableBackgroundScroll:
	ld a, $01
	ld [wDisableBackgroundScroll], a
	jp RemoveCurrentCallback

.enableBackgroundScroll
	xor a
	ld [wDisableBackgroundScroll], a
	jp RemoveCurrentCallback

SetAlternatePlayerExitFlag:
	ld a, $01
	ld [wcac8], a
	jp RemoveCurrentCallback

.activateBoss
	ld a, $01
	ld [wBossActive], a
	jp RemoveCurrentCallback

.setStageReady
	ld a, $01
	ld [wStageReady], a
	xor a
	ld [wBossEncounterEnding], a
	jp RemoveCurrentCallback

.startAlternateBossAudio:
	ld hl, wBossMusicMode
	inc [hl]
	ld hl, AlternateBossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	jp RemoveCurrentCallback

.startBossAudio:
	ld hl, BossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	ld a, $01
	ld [wBossMusicMode], a
	jp RemoveCurrentCallback

.stopStageAudio
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	jp RemoveCurrentCallback

NextStage:
	ld a, $01
	ld [wNextStageRequested], a
	ld hl, wCurrentStage
	inc [hl]
	ld hl, wcc40
	ld bc, $200
	call ZeroFill
	jp RemoveCurrentCallback

CopyStageTileGraphicsToVram:
	bankswitch BANK("bank2")
	ld a, [wCurrentStage]
	add a
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, vTiles2
	jp CopyBytes

LoadStageDataToWram:
	bankswitch BANK("bank3")
	ld a, [wCurrentStage]
	add a
	add a
	ld l, a
	ld h, 0
	add hl, de
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd000
	ld bc, $200
	call CopyBytes

	pop hl
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd200
	ld bc, $550
	call CopyBytes

	ld a, [wCurrentStage]
	ld de, StageEventDataPointerTable
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd800
	ld bc, $400
	call CopyBytes

	bankswitch $01
	ret

INCLUDE "data/stage_tables.asm"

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
	dw InitializeDestructor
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

.firingTimingTable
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

.scheduleSmokeMovement
	ld de, .resumeSmokeMovement
	jp SetCallbackAndDispatch

.resumeSmokeMovement
	ld de, UpdateSmokeMovement
	jp SetCallbackAndDispatch

.smokePuffAnimationTable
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
