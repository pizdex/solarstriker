INCLUDE "constants.asm"

SECTION "Home", ROM0

INCLUDE "home/header.asm"

INCLUDE "home/init.asm"

INCLUDE "home/main_loop.asm"

INCLUDE "home/softreset.asm"

INCLUDE "home/pause.asm"

INCLUDE "home/callbacks.asm"

UpdateHud:
	ld a, [wCurrentStage]
	cp 7
	jr nc, CopyCutsceneData

; Copy player's score, and lives into BGMap
	ld c, 13
	ld hl, vBGMap1 + 6 ; Display after "SCORE"
	ld de, wScore

PrintNum:
.copy_digit
	ld a, [de]
	or CHARVAL("０") ; Convert digit into tile
	ld [hli], a
	inc de
	dec c
	jr nz, .copy_digit

; Copy "SCORE" or "PAUSE" into BGMap
	ld c, 6
	ld hl, vBGMap1
	ld de, wHudLabel
.copy_char
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .copy_char
	ret

CopyCutsceneData:
	ld a, [wCutsceneCopyFlag]
	or a
	ret z

	ld a, [wCutsceneCopyLen]
	ld b, a
	ld hl, wCutsceneCopyDst
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wCutsceneCopySrc
	ld a, [hli]
	ld h, [hl]
	ld l, a

.asm_04c8
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .asm_04c8

	ld a, b
	ld [wCutsceneCopyFlag], a
	ret

ShakeScreen:
	ld hl, rSCY
	ld de, wShakeAmount
	ld a, [de]
	or a
	jr nz, .original_pos

; Generate odd number between 1 and 7
	ldh a, [rDIV]
	and 7
	or %0001
	ld [de], a

; Increment [rSCY]
	inc [hl]
; Add random number to [rSCX]
	inc hl
	add [hl]
	ld [hl], a
	ret

.original_pos
; Revert scroll to original position
; Decrement [rSCY]
	dec [hl]
; Subtract random number from [rSCX]
	inc hl
	ld b, a
	xor a
	sub b
	add [hl]
	ld [hl], a
; shake amount
	xor a
	ld [de], a
; counter
	dec de
	ld [de], a
	ret

Func_04f5:
; Load first stage
	ld a, [wJoypadDown]
	ld b, a
	and $08
	jr z, jr_0516
	ld a, [wcffa]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $01
	ld [wStartGameFlag], a
	ld a, STAGE_1
	ld [wCurrentStage], a
	ld a, $0f
	ld [wca22], a
	jp FreeEntitySlot

jr_0516:
	ld [wcffa], a
	ld a, b
	and $04
	jp nz, Func_0525

	ld [wcffb], a
	jp AdvanceToNextCallback

Func_0525:
	ld a, [wcffb]
	or a
	jp nz, AdvanceToNextCallback
	ld a, [wcffc]
	or a
	jp z, AdvanceToNextCallback

	ld a, $01
	ld [wStartGameFlag], a
	ld a, STAGE_1
	ld [wCurrentStage], a
	ld a, $0f
	ld [wca22], a
	ld a, $01
	ld [wca2e], a
	jp FreeEntitySlot

INCLUDE "home/stage_setup.asm"

PauseText:
	db "PAUSE", $bf

ScoreText:
	db "SCORE", $bf

INCLUDE "home/joypad.asm"
INCLUDE "home/oam_dma.asm"

DisableLCD:
.wait
	ldh a, [rLY]
	cp 145
	jr c, .wait
	cp 150
	jr nc, .wait

	ldh a, [rLCDC]
	and LOW(~LCDC_ON) ; could use "res 7, a" or "xor a"
	ldh [rLCDC], a
	ret

ClearBGMap0:
	ld hl, vBGMap0 + $3ff
	ld bc, $400
.zerofill
	ld a, 0
	ld [hld], a
	dec bc
	ld a, b
	or c
	jr nz, .zerofill
	ret

ClearBGMap1:
	ld hl, vBGMap1 + $3ff
	ld bc, $400
	jr ClearBGMap0.zerofill

CopyBytes:
; copy bc bytes from hl to de
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

INCLUDE "home/map_decompress.asm"

GetRelativePositionOctant:
	ld hl, wc780 + 1
	ld a, [hli]
	ld c, [hl]
	ld b, a
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld d, h
	ld e, a
	add $18
	sub c
	jr c, .asm_0902
	ld a, e
	sub $18
	sub c
	jr nc, .asm_0917
	ld a, d
	sub b
	jr c, .asm_08ff
	xor a
	ret

.asm_08ff
	ld a, $04
	ret

.asm_0902:
	ld a, d
	add $18
	sub b
	jr c, .asm_0911

	ld a, d
	sub $18
	sub b
	jr nc, .asm_0914
	ld a, $02
	ret

.asm_0911
	ld a, $03
	ret

.asm_0914
	ld a, $01
	ret

.asm_0917:
	ld a, d
	add $18
	sub b
	jr c, .asm_0926

	ld a, d
	sub $18
	sub b
	jr nc, .asm_0929

	ld a, $06
	ret

.asm_0926
	ld a, $05
	ret

.asm_0929
	ld a, $07
	ret

INCLUDE "home/entity_helpers.asm"

CheckCollision:
; c = Collision status (0 = No hit, $ff = hit)
	ld c, 0
	ld a, [wCollisionX]
	cp [hl]
	ret c

	inc hl
	inc hl
	cp [hl]
	ret nc

	dec hl
	ld a, [wCollisionY]
	cp [hl]
	ret c

	inc hl
	inc hl
	cp [hl]
	ret nc

	dec c
	ret

ScoreEnemyKill::
	ld a, d
	call AddBCDToScore
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $05
	add hl, de
	inc [hl]
	ld a, [wSFXBusyFlag]
	or a
	jr nz, .asm_0bed

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $12
	add hl, de
	ld a, [hl]
	and $03
	add a
	ld l, a
	ld h, 0
	ld de, EnemyDeathSFXTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, $01
	call Call_001_49aa

.asm_0bed:
	ld de, $1019
	jp SetCallbackAndDispatch

MoveEntityByCarryVelocity:
	ld a, d
	call AddFixedPointToEntityX
	ld a, e
	call AddFixedPointToEntityY
	ld hl, wXCarry
	ld a, [hli]
	ld e, [hl]
	ld d, a
	jp AddVelocityToEntityCoords

LookupMusicTableByte:
	ld a, [wCurrentMusic]
	dec a
	ld l, a
	ld h, 0
	ld de, wcc04
	add hl, de
	ld a, [hl]
	ret

EnemyDeathSFXTable:
	dw unkData_001_732d
	dw $73d8
	dw $7400
	dw $744a

UpdatePlayerDeathState:
	call FormatScoreAndLives
	ld hl, wSFXBusyFlag
	ld a, [hl]
	or a
	jr z, jr_0c27

	inc a
	and $3f
	ld [hl], a

jr_0c27:
	ld a, [wca2a]
	or a
	jr z, jr_0c33

	ld [wca69], a
	jp AdvanceToNextCallback

jr_0c33:
	ld hl, wca68
	ld de, wPlayerHP
	ld a, [hl]
	or a
	jr nz, jr_0c4b

	dec hl
	ld a, [de]
	or a
	jr z, jr_0c46

	ld [hl], a
	jp AdvanceToNextCallback

jr_0c46:
	ld a, [hli]
	or a
	jp z, AdvanceToNextCallback

jr_0c4b:
	inc [hl]
	ld a, [hli]
	and $7f
	ld [hld], a
	ld [hld], a
	ld [hld], a
	xor a
	ld [de], a
	jp AdvanceToNextCallback

INCLUDE "home/score.asm"

DecodeEnemyMovementBits::
	ld hl, $000c
	add hl, bc
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	inc bc
	ld de, $0000
	rlca
	jr nc, jr_0cf5
	ld d, $fd

jr_0cf5:
	rlca
	jr nc, jr_0cfa
	ld d, $03

jr_0cfa:
	rlca
	jr nc, jr_0cff
	ld e, $fd

jr_0cff:
	rlca
	jr nc, jr_0d04
	ld e, $03

jr_0d04:
	rlca
	jr c, jr_0d0b
	ld a, b
	ld [hld], a
	ld [hl], c
	ret

jr_0d0b:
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

INCLUDE "home/stage_script.asm"

StageScriptCommandTable:
	dw FreeEntitySlot
	dw NextStage
	dw Func_0d8f
	dw Func_0d9e
	dw SpawnStageBanner
	dw Func_19db
	dw $1a47
	dw $1a77
	dw $1b48
	dw $1c1e
	dw $1d34
	dw $1e1a
	dw $4000
	db $c7, $20, $e0, $41
	db $b5, $42, $cf, $43, $e6, $44, $a6, $0d, $ae, $0d, $2e, $20, $97, $0d, $f7, $20
	db $22, $23, $57, $24, $ff, $24, $09, $2d, $67, $0a, $cb, $0d, $dd, $0d, $ba, $0d
	db $c9, $2e, $18, $1b, $78, $1b, $a8, $1b, $a9, $1c, $a6, $1f, $81, $0d, $23, $21
	db $4f, $21, $7f, $21, $b2, $21, $45, $22, $fd, $40

GetTableEntryPlusScrollOffset::
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wScrollOffset]
	add [hl]
	ld e, a
	ret

EnemySpawnYOffsetTable:
	db $08, $18, $20, $28, $30, $38, $48, $50, $58, $68, $70
	db $78, $80, $88, $98, $a0, $48, $50, $58, $60, $48, $58

LookupPairAndAddScroll::
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld d, a
	ld a, [wScrollOffset]
	add [hl]
	ld e, a
	ret

EnemyMovementOffsetTable:
	db $10, $50, $20, $50, $10, $40, $10, $60, $00, $50, $20, $48, $18, $38, $18, $58
	db $30, $50, $38, $48, $28, $38, $28, $58, $38, $18, $38, $68, $60, $40, $60, $58
	db $58, $30, $58, $68, $50, $18, $50, $80, $48, $08, $48, $90, $30, $08, $30, $90
	db $28, $18, $28, $80, $20, $30, $20, $68, $18, $40, $18, $58, $18, $50, $28, $1c
	db $40, $54, $28, $8c, $1c, $08, $1c, $10, $34, $30, $2c, $40, $2c, $48, $2c, $60
	db $2c, $68, $34, $78, $1c, $98, $1c, $a0, $34, $30, $2c, $40, $2c, $48, $2c, $60
	db $2c, $68, $34, $78, $18, $50, $38, $2c, $38, $7c, $88, $1c, $88, $8c

SetEntityTileFromAnimIndex:
	ld de, $08
	add hl, de
	push hl
	ld a, [wScriptParamLowNibble]
	add a
	ld l, a
	ld h, 0
	ld de, EntityTilePairTable
	add hl, de
	pop de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, [wca2e]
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

EntityTilePairTable:
	db $e0, $f0
	db $1c, $40, $1c, $38, $18, $38, $18, $30, $16, $30, $16, $2c, $14, $2c
	db $14, $28, $12, $28, $10, $24, $0c, $24, $0a, $20, $08, $1c, $04, $18, $04, $10

SpawnPickup::
	ld bc, PickupEntityTemplate
	ld hl, wSavedEntityPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	ld a, $01
	ld [wEntitySpawnFlag], a
	call AllocateEnemyPoolSlot
	jp c, FreeEntitySlot

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, $1019
	jp SetCallbackAndDispatch


InitExplosion:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $12
	ld [hl], a
	ld de, $1077
	call SetEntityDataPointer
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $08
	call AddFixedPointToEntityX
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, $103b
	jp SetCallbackAndDispatch


AnimateExplosion:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	xor $01
	ld [bc], a
	jr nz, jr_105e

	inc bc
	ld a, [bc]
	add a
	ld e, a
	ld d, 0
	ld hl, ExplosionFramePointerTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityDataPointer
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp z, FreeEntityAndClearStruct

jr_105e:
	ld de, Func_1064
	jp SetCallbackAndDispatch

Func_1064:
	ld de, $1026
	jp SetCallbackAndDispatch

ExplosionFramePointerTable:
	db $77, $10
	db $7b, $10
	db $7f, $10
	db $77, $10

PickupEntityTemplate:
	db $12, $00, $00, $00, $00

	db $22, $00, $24, $00
	db $26, $00, $28, $00
	db $2a, $00, $2c, $00

Func_1083:
	ld bc, EnemySpawnTemplate
	ld hl, wSpawnPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AllocateSecondaryPoolSlot
	jp c, ClearSpawnBufferAndFree

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, $10a2
	jp SetCallbackAndDispatch


ComputeEnemyDirection:
	push bc
	ld de, wSpawnPos
	call GetRelativePositionOctant
	pop bc
	ld hl, $000e
	add hl, bc
	ld [hl], a
	xor a
	ld hl, wSpawnPos
	ld [hli], a
	ld [hli], a
	ld de, $10bb
	jp SetCallbackAndDispatch


InitEnemyMovementFromPattern:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $133e
	ld a, [wca2f]
	or a
	jr nz, jr_10de

	ld a, [wca2c]
	ld l, a
	ld h, 0
	ld de, $1256
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyMovementPairPointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a

ApplyEnemyMovementPair:
jr_10de:
	ld hl, $000e
	add hl, bc
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, $0008
	add hl, bc
	ld [hli], a
	ld [hl], e
	ld de, $124b
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	or a
	jr z, jr_1102

	ld de, $1108
	jp SetCallbackAndDispatch


jr_1102:
	ld de, $1128
	jp SetCallbackAndDispatch


MoveEnemyWithCarryVelocity:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	call AddFixedPointToEntityX
	ld a, e
	call AddFixedPointToEntityY
	ld hl, wXCarry
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, $1128
	jp SetCallbackAndDispatch


CheckEnemyOffScreenAndCollision:
	call IsEnemyOnScreen
	or a
	jp nz, FreeEntityAndClearStruct

	call CheckRegularEnemyCollision
	ld de, $1108
	jp SetCallbackAndDispatch

ClearSpawnBufferAndFree:
	ld hl, wChildSpawnPos
	xor a
	ld [hli], a
	ld [hl], a
	jp FreeEntitySlot


Func_1141:
	ld bc, $124d
	ld hl, wSpawnPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AllocateSecondaryPoolSlot
	jp c, ClearSpawnBufferAndFree

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	xor a
	ld hl, wSpawnPos
	ld [hli], a
	ld [hli], a
	ld de, $1166
	jp SetCallbackAndDispatch


InitStraightEnemy:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1254
	call SetEntityDataPointer
	ld de, $1176
	jp SetCallbackAndDispatch


MoveEnemyDown:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $05
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, $1187
	jp SetCallbackAndDispatch


KillEnemyIfPastY:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $98
	jp nc, FreeEntityAndClearStruct

	ld de, $1198
	jp SetCallbackAndDispatch


CheckEnemyCollisionAndLoop:
	call CheckRegularEnemyCollision
	ld de, $1176
	jp SetCallbackAndDispatch


SpawnEnemyChildrenPeriodically:
	ld hl, wChildSpawnTimer
	inc [hl]
	ld a, [hl]
	and $01
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, $11cd
	call FindFreeCallbackSlot
	ld a, [wEnemyFormationIndex]
	ld e, a
	ld d, 0
	ld hl, EnemyDataTable
	add hl, de
	ld b, [hl]
	ld hl, wChildSpawnCount
	inc [hl]
	ld a, [hl]
	cp b
	jp nz, AdvanceToNextCallback

	xor a
	ld [wChildSpawnCount], a
	jp FreeEntitySlot


SpawnChildEnemy:
	ld bc, EnemySpawnTemplate
	ld hl, wChildSpawnPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AllocateSecondaryPoolSlot
	jp c, ClearSpawnBufferAndFree

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, $11ec
	jp SetCallbackAndDispatch


AssignChildEnemyPattern:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	push hl
	ld bc, wEnemyFormationIndex
	ld a, [bc]
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, $127e
	add hl, de
	inc bc
	ld a, [bc]
	ld e, a
	ld d, 0
	add hl, de
	pop de
	ld a, [hl]
	ld [de], a
	ld a, [bc]
	inc a
	and $0f
	ld [bc], a
	ld de, LoadEnemyMovementPair
	jp SetCallbackAndDispatch

LoadEnemyMovementPair:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wca2c]
	ld l, a
	ld h, 0
	ld de, EnemyPatternIndexTable
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyMovementPairPointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	jp ApplyEnemyMovementPair


SelectEnemyMovementTable:
	ld de, $1364
	ld a, [wca2f]
	or a
	jp nz, ApplyEnemyMovementPair

	ld de, $134e
	jp ApplyEnemyMovementPair

EnemySpawnTemplate:
	db $11, $08, $04, $06, $02, $0a, $06, $0a, $00, $11, $08, $04, $00, $00, $10, $08
	db $10, $00

EnemyPatternIndexTable:
	db $00, $01, $01, $02, $02, $03, $03, $03

EnemyMovementPairPointers:
	dw $12de
	dw $12ee
	dw $12fe
	dw $130e
	dw $131e
	dw $131e
	dw $131e
	dw $131e

EnemyDataTable:
	db $01, $02, $02, $03, $03, $04, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05
	db $04, $04, $04, $04, $04, $04, $04, $04, $02, $06, $02, $06, $02, $06, $02, $06
	db $00, $04, $00, $04, $00, $04, $00, $04, $03, $04, $05, $03, $04, $05, $05, $07
	db $01, $03, $05, $07, $01, $03, $05, $07, $00, $02, $04, $06, $00, $02, $04, $06
	db $02, $03, $04, $05, $06, $04, $04, $04, $06, $07, $00, $01, $02, $03, $04, $05
	db $00, $01, $05, $09, $0a, $04, $04, $04, $02, $04, $05, $06, $08, $04, $04, $04
	db $01, $03, $05, $07, $09, $04, $04, $04, $03, $04, $05, $06, $07, $04, $04, $04
	db $dc, $00, $e7, $19, $00, $24, $19, $19, $24, $00, $19, $e7, $00, $dc, $e7, $e7
	db $d8, $00, $e4, $1c, $00, $28, $1c, $1c, $28, $00, $1c, $e4, $00, $d8, $e4, $e4
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de
	db $c8, $00, $d8, $28, $00, $38, $28, $28, $38, $00, $28, $d8, $00, $c8, $d8, $d8
	db $c0, $00, $d3, $2d, $00, $40, $2d, $2d, $40, $00, $2d, $d3, $00, $c0, $d3, $d3
	db $b0, $00, $c7, $39, $00, $50, $39, $39, $50, $00, $39, $c7, $00, $b0, $c7, $c7
	db $a0, $00, $bc, $44, $00, $60, $44, $44, $60, $00, $44, $bc, $00, $a0, $bc, $bc
	db $00, $40, $2d, $2d, $3b, $18, $3e, $0c, $3f, $06, $40, $00, $3f, $fa, $3e, $f4
	db $3b, $e8, $2d, $d3, $00, $c0, $00, $60, $44, $44, $59, $25, $5d, $13, $5f, $09
	db $60, $00, $5f, $f7, $5d, $ed, $59, $db, $44, $bc, $00, $a0

INCLUDE "home/scroll_oam.asm"

ClampPlayerMovementByBounds:
	ld hl, wc780 + 1
; Check if player's y-coord is above minimum
	ld a, [hli]
	cp 21
	jr nc, .check_y_max
	res D_UP_F, b
	jr .check_x_max

.check_y_max
	cp 133
	jr c, .check_x_max
	res D_DOWN_F, b

.check_x_max
; Check if player's x-coord is below maximum
	ld a, [hl]
	cp 148
	jr c, .check_x_min
	res D_RIGHT_F, b
	jr .asm_15df

.check_x_min
	cp 13
	jr nc, .asm_15df
	res D_LEFT_F, b
.asm_15df:
	ld hl, wPlayerJoypad
	ld a, [hl]
	and BUTTONS
	or b
	ld [hl], a
	ret

StartPlayerDeathSequence:
	ld hl, unkData_001_739b
	ld a, $01
	call Call_001_49aa
	xor a
	ld [wca24], a
	ld de, SavePlayerPositionAndSpawnExplosion
	jp SetCallbackAndDispatch

SavePlayerPositionAndSpawnExplosion:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld b, [hl]
	ld a, $c0
	ld [hli], a
	ld c, [hl]
	ld hl, wSavedEntityPos
	ld [hl], b
	inc hl
	ld [hl], c
	ld de, SpawnPickup
	call FindFreeCallbackSlot
	ld de, RespawnPlayer
	jp SetCallbackAndDispatch

RespawnPlayer:
	ld hl, $000e
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $3f
	jp nz, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld e, [hl]
	ld d, $a0
	ld bc, $1694
	call InitEntityPositionAndVelocities
	ld de, $169b
	call SetEntityDataPointer

	ld a, [wPowerLevel]
	ld l, a
	ld h, 0
	ld de, PowerLevelDowngradeTable
	add hl, de
	ld a, [hl]
	ld [wPowerLevel], a
	ld [wca2c], a

	ld a, [wLives]
	or a
	jr z, jr_1658

	call DecrementLivesBCD
	ld de, AscendPlayerAfterRespawn
	jp SetCallbackAndDispatch

jr_1658:
	ld de, GameOverCheckLives
	jp SetCallbackAndDispatch

AscendPlayerAfterRespawn:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $60
	jp c, EndRespawnEnterPlayerControl

	ld de, $ff00
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

EndRespawnEnterPlayerControl:
	xor a
	ld [wPlayerHP], a
	ld de, UpdatePlayerMovement
	jp SetCallbackAndDispatch

DPadToDirectionTable:
	db $ff, $02, $06, $ff
	db $00, $01, $07, $ff
	db $04, $03, $05, $ff
	db $ff, $ff, $ff, $ff

PowerLevelDowngradeTable:
	db $00, $00, $00

	db $01

	db $01, $03

	inc bc
	inc bc

	db $12, $08, $08, $02, $02, $0e, $0e, $02, $00, $02, $20, $00, $00, $00, $00

DirectionVelocityTable:
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de

SpawnPlayerEntity:
	ld bc, $1694
	ld de, $603a
	xor a
	call AllocateEntitySlot
	jp c, FreeEntitySlot

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld d, [hl]
	ld e, a
	xor a
	ld [de], a
	ld de, $293a
	jp SetCallbackAndDispatch

UpdatePlayerMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wJoypadDown]
	ld [wPlayerJoypad], a
	and D_PAD
	jp z, PlayerStateDispatch

	push bc
	ld b, a
	call ClampPlayerMovementByBounds
	swap a
	and $0f
	ld l, a
	ld h, 0
	ld de, DPadToDirectionTable
	add hl, de
	ld a, [hl]
	ld [wPlayerDirection], a
	pop bc
	cp $ff
	jr z, PlayerStateDispatch

	add a
	ld e, a
	ld d, 0
	ld hl, DirectionVelocityTable
	add hl, de
	ld a, [hli]
	push hl
	call AddFixedPointToEntityX

	pop hl
	ld a, [hl]
	call AddFixedPointToEntityY

	ld hl, wPlayerDirection
	call ApplyPlayerScrollParallax

	ld hl, wXCarry
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords

PlayerStateDispatch:
	ld de, PlayerStateMain
	jp SetCallbackAndDispatch

PlayerStateMain:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wcac5]
	or a
	jr nz, .asm_1774

	ld a, [wca69]
	or a
	jr nz, .asm_1734

	ld a, [wPlayerHP]
	or a
	jp nz, StartPlayerDeathSequence

.asm_1734:
	ld bc, wPlayerJoypad
	ld a, [bc]
	and START
	ld [wPaused], a
	ld hl, wca24
	ld a, [bc]
	and $03
	jr z, .asm_174b

	ld a, [hl]
	or a
	jr nz, .asm_174b

	inc a
	ld [hl], a

.asm_174b:
	ld a, [wca69]
	or a
	jr z, .asm_1768

	ld hl, wcfa3
	ld a, [hl]
	xor $01
	ld [hl], a
	jr nz, .asm_1768

	ld a, [wPaused]
	or a
	jr nz, .asm_1768

	ld de, $169f
	call SetEntityDataPointer
	jr .asm_176e

.asm_1768:
	ld de, $169b
	call SetEntityDataPointer

.asm_176e:
	ld de, $16ce
	jp SetCallbackAndDispatch

.asm_1774:
	ld de, $169b
	call SetEntityDataPointer
	ld de, BossIntroStartMusic
	jp SetCallbackAndDispatch

BossIntroStartMusic:
	ld a, [wCurrentStage]
	cp $06
	jr z, .asm_1792

	ld hl, unkData_001_600e
	ld a, $01
	call Call_001_49aa
	ld [wCurrentMusic], a

.asm_1792:
	ld de, $1798
	jp SetCallbackAndDispatch


BossIntroCenterPlayer:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0000
	inc hl
	ld a, [hli]
	cp $80
	jr z, jr_17ab

	ld d, $08
	jr c, jr_17ab

	ld d, $f8

jr_17ab:
	ld a, [hl]
	cp $28
	jr z, jr_17b6

	ld e, $08
	jr c, jr_17b6

	ld e, $f8

jr_17b6:
	ld a, d
	or e
	jr z, jr_17c0

	call MoveEntityByCarryVelocity
	jp AdvanceToNextCallback


jr_17c0:
	ld a, $01
	ld [wcac7], a
	ld de, $17cb
	jp SetCallbackAndDispatch


BossIntroWaitThenLaunch:
	ld a, [wcacb]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	ld hl, $000f
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld [wca69], a
	ld de, $28f0
	jp SetCallbackAndDispatch

PowerUpDropTimer:
	ld bc, wca24
	ld a, [bc]
	or a
	jp z, AdvanceToNextCallback

	cp $01
	jr z, jr_17f6

	inc a
	and $07
	ld [bc], a
	jp AdvanceToNextCallback

jr_17f6:
	inc a
	ld [bc], a
	ld a, [wPowerLevel]
	ld de, PowerUpClaimLevel
	jp SetCallbackAndDispatch

SpawnPowerUpPickup:
	ld bc, unkData_18cb
	ld de, $0000
	ld a, [wca54]
	inc a
	ld [wca54], a
	call AllocateEntitySlot
	jp c, FreeEntitySlot

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, PowerUpPickupWait
	jp SetCallbackAndDispatch

PowerUpPickupSelectSprite:
	ld a, [wPowerLevel]
	or a
	jr z, .asm_1835

	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, 18
	ld [bc], a
	ld bc, unkData_18d2
	jr .asm_183e

.asm_1835:
	ld a, [hli]
	ld d, a
	ld a, [hl]
	add 6
	ld e, a
	ld bc, unkData_18cb

.asm_183e:
	jp InitEntityPositionAndVelocities

IsEnemyOnScreen:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jr nc, .asm_1854

	ld a, [hl]
	add $20
	cp $d0
	jr nc, .asm_1854

	xor a
	ret

.asm_1854:
	ld a, $ff
	ret

PowerUpPickupCollideOff:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionX
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	jr jr_1895

PowerUpPickupCollideLeft:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionX
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	sub 4
	ld [bc], a
	jr jr_1895

PowerUpPickupCollideRight:
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, 6
	add hl, bc
	ld bc, wCollisionX
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	add 4
	ld [bc], a

jr_1895:
	ld hl, wc7c0
	ld b, 12

PowerUpPickupScanPlayer:
	push hl
	ld a, [hl]
	or a
	jp z, .asm_18c0

	ld de, $05
	add hl, de
	ld a, [hli]
	or a
	jr nz, .asm_18c0

	inc hl
	inc hl
	push hl
	call CheckCollision
	pop hl
	ld a, c
	or a
	jr z, .asm_18c0

	ld de, $05
	add hl, de
	ld a, [wca33]
	add [hl]
	ld [hl], a
	pop hl
	ld a, 1
	ret

.asm_18c0:
	pop hl
	ld de, $10
	add hl, de
	dec b
	jp nz, PowerUpPickupScanPlayer
	ld a, b
	ret

unkData_18cb:
	db $11, $08, $04, $00, $01, $10, $07

unkData_18d2:
	db $12, $08, $08, $00, $fe, $10, $12

	db $01, $02, $02, $03, $03, $04, $eb, $18, $ed, $18, $ed, $18, $f1, $18, $f1, $18
	db $f5, $18, $0c, $00, $0c, $00, $0c, $20, $0e, $00, $0e, $20, $1c, $00, $1e, $00

PowerUpClaimLevel:
	ld bc, wca51
	ld a, [bc]
	or a
	jr z, .asm_190c

	inc bc
	ld a, [bc]
	or a
	jr z, .asm_190c

	inc bc
	ld a, [bc]
	or a
	jr z, .asm_190c
	jr .asm_1918

.asm_190c
	ld a, [wPowerLevel]
	inc a
	ld [bc], a
	ld a, [wSFXBusyFlag]
	or a
	call z, PowerUpPlaySFX

.asm_1918
	ld de, PowerUpDropTimer
	jp SetCallbackAndDispatch

PowerUpPlaySFX:
	ld hl, unkData_001_72d1
	ld a, [wPowerLevel]
	cp 5
	jr nz, .asm_192b

	ld hl, unkData_001_72ef
.asm_192b:
	ld a, $01
	jp Call_001_49aa

PowerUpPickupWait:
	ld a, [bc]
	ld l, a
	ld h, 0
	ld de, wca50
	add hl, de
	ld a, [hl]
	or a
	jp z, AdvanceToNextCallback

	ld de, $1943
	jp SetCallbackAndDispatch


PowerUpPickupDraw:
	ld a, [bc]
	call GetEntityStructPointer
	ld b, h
	ld c, l
	ld hl, wc780 + 1
	call PowerUpPickupSelectSprite
	ld a, [wPowerLevel]
	add a
	ld l, a
	ld h, 0
	ld de, $18df
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityDataPointer
	ld de, $1966
	jp SetCallbackAndDispatch


PowerUpPickupDrift:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $e0
	jr nc, jr_1984

	ld a, [hl]
	add $20
	cp $d0
	jr nc, jr_1984

	ld d, $f8
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, $198a
	jp SetCallbackAndDispatch

jr_1984:
	ld de, $19c1
	jp SetCallbackAndDispatch


PowerUpPickupCheckPickup:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wPowerLevel]
	ld l, a
	ld h, 0
	ld de, $18d9
	add hl, de
	ld a, [hl]
	ld [wca33], a
	ld a, [wPowerLevel]
	or a
	jr z, jr_19af

	call PowerUpPickupCollideLeft
	or a
	jr nz, jr_19b5

	call PowerUpPickupCollideRight
	jr z, jr_19bb

	jr jr_19b5

jr_19af:
	call PowerUpPickupCollideOff
	or a
	jr z, jr_19bb

jr_19b5:
	ld de, $19c1
	jp SetCallbackAndDispatch


jr_19bb:
	ld de, $1966
	jp SetCallbackAndDispatch


PowerUpPickupReset:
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
	ld de, PowerUpPickupWait
	jp SetCallbackAndDispatch


Func_19db:
	ld bc, $1a3b
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $19eb
	jp SetCallbackAndDispatch


Func_19eb:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1a37
	call LoadIndexedWordPair
	ld de, $1a43
	jp EnemyDispatchMoveShoot


EnemyDispatchMoveShoot:
	call SetEntityDataPointer
	ld de, $1a0f
	ld a, [wCallbackIndex]
	and $01
	jp nz, SetCallbackAndDispatch

	ld de, $1a2e
	jp SetCallbackAndDispatch


Func_1a0f:
	call IsEnemyOnScreen
	or a
	jp nz, FreeEntityAndClearStruct

	call MoveEntityByXVelocity
	ld d, $22
	cp [hl]
	jp c, ScoreEnemyKill

	ld de, $1a25
	jp SetCallbackAndDispatch


Func_1a25:
	call TrySpawnChildEnemyIfDue
	ld de, $1a2e
	jp SetCallbackAndDispatch


Func_1a2e:
	call CheckRegularEnemyCollision
	ld de, $1a0f
	jp SetCallbackAndDispatch


	db $31, $35, $29, $35, $12, $08, $08, $00, $fe, $10, $12, $00, $2e, $00, $2e, $20

	ld bc, $1a6b
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1a57
	jp SetCallbackAndDispatch


Func_1a57:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1a67
	call LoadIndexedWordPair
	ld de, $1a73
	jp EnemyDispatchMoveShoot


	db $4f, $35, $61, $35, $12, $08, $08, $00, $fe, $10, $12, $00, $30, $00, $30, $20

	ld bc, $1b00
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1a87
	jp SetCallbackAndDispatch


Func_1a87:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1af4
	call LoadIndexedWordPair
	ld de, $1b08
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1aa4

	ld de, $1acf
	jp SetCallbackAndDispatch


jr_1aa4:
	ld de, $1aaa
	jp SetCallbackAndDispatch


Func_1aaa:
	call MoveEntityByXVelocity
	ld d, $22
	cp [hl]
	jp c, ScoreEnemyKill

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $90
	jp nc, FreeEntityAndClearStruct

	ld de, $1ac6
	jp SetCallbackAndDispatch


Func_1ac6:
	call TrySpawnChildEnemyIfDue
	ld de, $1acf
	jp SetCallbackAndDispatch


Func_1acf:
	call CheckRegularEnemyCollision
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
	ld hl, $1af8
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityDataPointer
	ld de, $1aaa
	jp SetCallbackAndDispatch


	db $73, $35, $7f, $35, $08, $1b, $10, $1b, $0c, $1b, $14, $1b, $12, $08, $08, $00
	db $fe, $10, $12, $00, $32, $00, $32, $20, $34, $00, $34, $20, $36, $60, $36, $00
	db $36, $20, $36, $40

	ld bc, $1b3c
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1b28
	jp SetCallbackAndDispatch


Func_1b28:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1b38
	call LoadIndexedWordPair
	ld de, $1b44
	jp EnemyDispatchMoveShoot


	db $8b, $35

	sub l
	dec [hl]

	db $12, $08, $08, $00, $fe, $10, $12, $01, $42, $00, $42, $20

	ld bc, $1b6c
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1b58
	jp SetCallbackAndDispatch


Func_1b58:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1b68
	call LoadIndexedWordPair
	ld de, $1b74
	jp EnemyDispatchMoveShoot


	db $9f, $35, $c3, $35, $12, $08, $08, $00, $fe, $10, $12, $01, $38, $00, $38, $20

	ld bc, $1b9c
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1b88
	jp SetCallbackAndDispatch


Func_1b88:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1b98
	call LoadIndexedWordPair
	ld de, $1ba4
	jp EnemyDispatchMoveShoot


	db $e7, $35, $e9, $35, $12, $08, $08, $00, $fe, $10, $12, $01, $4a, $00, $4a, $20

	ld bc, $1c12
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1bb8
	jp SetCallbackAndDispatch


Func_1bb8:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, wc780 + 2
	ld e, [hl]
	ld d, 0
	ld bc, $1c12
	call InitEntityPositionAndVelocities
	ld de, $1c1a
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1bdb

	ld de, $1c04
	jp SetCallbackAndDispatch


jr_1bdb:
	ld de, $1be1
	jp SetCallbackAndDispatch


Func_1be1:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jp nc, FreeEntityAndClearStruct

	ld de, $0a
	add hl, de
	ld d, $53
	ld a, [hli]
	cp [hl]
	jp c, ScoreEnemyKill

	ld d, $06
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, $1c04
	jp SetCallbackAndDispatch


Func_1c04:
	push bc
	call TrySpawnChildEnemyIfDue
	pop bc
	call CheckRegularEnemyCollision
	ld de, $1be1
	jp SetCallbackAndDispatch


unkData_1c12:
	dw $0812
	dw $0008
	dw $10fe
	dw $1212
	dw $0044
	dw $2044

Func_1c1e:

	ld bc, $1c9d
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1c2e
	jp SetCallbackAndDispatch


Func_1c2e:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0010
	add hl, bc
	ld a, $20
	ld [hl], a
	ld de, $1ca5
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1c4c

	ld de, $1c94
	jp SetCallbackAndDispatch


jr_1c4c:
	ld de, $1c52
	jp SetCallbackAndDispatch


Func_1c52:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	ld hl, $0010
	add hl, bc
	cp $90
	jp nc, FreeEntityAndClearStruct

	cp $30
	jr c, jr_1c67

	inc [hl]
	inc [hl]

jr_1c67:
	ld a, [hl]
	call AddFixedPointToEntityX
	ld a, [wXCarry]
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
	jp c, ScoreEnemyKill

	ld de, $1c8b
	jp SetCallbackAndDispatch


Func_1c8b:
	call TrySpawnChildEnemyIfDue
	ld de, $1c94
	jp SetCallbackAndDispatch


Func_1c94:
	call CheckRegularEnemyCollision
	ld de, $1c52
	jp SetCallbackAndDispatch


unkData_1c9d:
	dw $0812
	dw $0008
	dw $14fe
	dw $0012
	dw $003a
	dw $203a

	ld bc, $1d28
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1cb9
	jp SetCallbackAndDispatch


Func_1cb9:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1d24
	call LoadIndexedWordPair
	ld de, $1d30
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1cd6

	ld de, $1d1b
	jp SetCallbackAndDispatch


Func_1cd6:
jr_1cd6:
	ld de, $1cdc
	jp SetCallbackAndDispatch


Func_1cdc:
	call MoveEntityByXVelocity
	ld d, $32
	cp [hl]
	jp c, ScoreEnemyKill

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $e0
	jp nc, FreeEntityAndClearStruct

	ld de, $1cf8
	jp SetCallbackAndDispatch


Func_1cf8:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	jr nz, jr_1d15

	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_1d15

	ld bc, $0806
	call ComputeOffsetPosition
	ld de, $1141
	call FindFreeCallbackSlot

jr_1d15:
	ld de, $1d1b
	jp SetCallbackAndDispatch


Func_1d1b:
	call CheckRegularEnemyCollision
	ld de, $1cdc
	jp SetCallbackAndDispatch

unkData_1d24:
	dw $35fd
	dw $3613
	dw $0812
	dw $0008
	dw $10fe
	dw $0212
	dw $0048
	dw $2048

EnemyJSpawn:
	ld bc, $1e0e
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1d44
	jp SetCallbackAndDispatch


EnemyJInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1e16
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1d5b

	ld de, $1df1
	jp SetCallbackAndDispatch


jr_1d5b:
	ld de, $1d61
	jp SetCallbackAndDispatch


EnemyJTrackX:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld d, $32
	ld a, [hli]
	cp [hl]
	jp c, ScoreEnemyKill

	ld a, $28
	call AddFixedPointToEntityX
	ld a, [wXCarry]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, wc780 + 1
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [de]
	sub $04
	cp [hl]
	jr nc, jr_1d9f

	inc de
	inc hl
	ld a, [de]
	cp [hl]
	jr c, jr_1d95

	xor a

jr_1d95:
	ld hl, $000f
	add hl, bc
	inc [hl]
	ld hl, $0011
	add hl, bc
	ld [hl], a

jr_1d9f:
	ld de, $1dd3
	jp SetCallbackAndDispatch


EnemyJTrackY:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld d, $22
	ld a, [hli]
	cp [hl]
	jp c, ScoreEnemyKill

	ld d, $60
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	or a
	jr z, jr_1dc0

	ld d, $a0

jr_1dc0:
	ld a, d
	call AddFixedPointToEntityY
	ld a, [wYCarry]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	ld de, $1dd3
	jp SetCallbackAndDispatch


EnemyJBounds:
	call TrySpawnChildEnemyIfDue
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, FreeEntityAndClearStruct

	ld a, [hl]
	add $20
	cp $d0
	jp nc, FreeEntityAndClearStruct

	ld de, $1df1
	jp SetCallbackAndDispatch


EnemyJCollision:
	call CheckRegularEnemyCollision
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0f
	add hl, de
	ld a, [hl]
	or a
	jr z, jr_1e08

	ld de, $1da5
	jp SetCallbackAndDispatch


jr_1e08:
	ld de, $1d61
	jp SetCallbackAndDispatch


	db $12, $08, $08, $00, $fe, $10, $12, $00, $3c, $00, $3c, $20

	ld bc, $1f8e
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1e2a
	jp SetCallbackAndDispatch


PowerUpCarrierInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $1f96
	call SetEntityDataPointer
	ld de, $1e3a
	jp SetCallbackAndDispatch


Func_1e3a:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $02
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, $1e4b
	jp SetCallbackAndDispatch


PowerUpCarrierConvert:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, FreeEntityAndClearStruct

	ld de, $0b
	add hl, de
	ld a, [hl]
	or a
	jr nz, jr_1e64

	ld de, $1e6a
	jp SetCallbackAndDispatch

jr_1e64:
	ld de, $1e73
	jp SetCallbackAndDispatch


Func_1e6a:
	call CheckRegularEnemyCollision
	ld de, $1e3a
	jp SetCallbackAndDispatch


PowerUpCarrierOnHit:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld de, wSavedEntityPos
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld de, $03
	add hl, de
	inc [hl]
	ld de, SpawnPickup
	call FindFreeCallbackSlot

	ld a, $22
	call AddBCDToScore

	ld hl, unkData_001_732d
	ld a, $01
	call Call_001_49aa

	ld de, $1f9a
	call SetEntityDataPointer

	ld de, Func_1ea4
	jp SetCallbackAndDispatch

Func_1ea4:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld de, $1f9a
	call SetEntityDataPointer
	ld de, PowerUpPickupBossCollide
	jp SetCallbackAndDispatch

PowerUpPickupBossCollide:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, wc780 + 6
	ld de, wCollisionX
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, 8
	add hl, de
	call CheckCollision
	ld a, c
	or a
	jr nz, .asm_1ee1

	ld de, $1ee7
	jp SetCallbackAndDispatch

.asm_1ee1:
	ld de, PowerUpPickupCollect
	jp SetCallbackAndDispatch


Func_1ee7:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndClearStruct

	ld hl, $000e
	add hl, bc
	ld a, [hli]
	or a
	jr nz, .asm_1f08

	inc [hl]
	ld a, [hl]
	and $03
	jr nz, .asm_1f08

	dec hl
	inc [hl]
	ld de, $1f9e
	call SetEntityDataPointer

.asm_1f08:
	ld de, $1f0e
	jp SetCallbackAndDispatch


PowerUpPickupMove:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $08
	call AddFixedPointToEntityX
	ld a, [wXCarry]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld hl, $001e
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, .asm_1f37

	cp $08
	jr nz, .asm_1f3d

	ld de, $1fa2
	call SetEntityDataPointer
	jr .asm_1f3d

.asm_1f37
	ld de, $1f9e
	call SetEntityDataPointer

.asm_1f3d
	ld de, $1ebb
	jp SetCallbackAndDispatch

PowerUpPickupCollect:
	ld a, $22
	call AddBCDToScore
	ld hl, $5e5b
	ld a, $01
	call Call_001_49aa
	ld [wSFXBusyFlag], a
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0013
	add hl, bc
	ld bc, wPowerLevel
	ld a, [bc]
	cp $05
	jr z, jr_1f71

	inc a
	ld [bc], a
	ld [wca2c], a
	jp FreeEntityAndClearStruct


jr_1f71:
	ld a, $82
	call AddBCDToScore
	jp FreeEntityAndClearStruct


Func_1f79:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $06
	call AddFixedPointToEntityX
	ld a, [wXCarry]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback


	db $12, $08, $08, $00, $fe, $10, $12, $00, $3e, $00, $3e, $20, $00, $00, $00, $00
	db $04, $00, $06, $00, $16, $00, $18, $00

	ld bc, $2022
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $1fb6
	jp SetCallbackAndDispatch


EnemyKInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $201e
	call LoadIndexedWordPair
	ld de, $202a
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_1fd3

	ld de, $2015
	jp SetCallbackAndDispatch


jr_1fd3:
	ld de, $1fd9
	jp SetCallbackAndDispatch


EnemyKMove:
	call MoveEntityByXVelocity
	ld d, $52
	cp [hl]
	jp c, ScoreEnemyKill

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $e0
	jp nc, FreeEntityAndClearStruct

	ld de, $1ff5
	jp SetCallbackAndDispatch


EnemyKShoot:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	jr nz, jr_200f

	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_200f

	ld bc, $0800
	call ComputeOffsetPosition
	call SpawnEnemyBullet

jr_200f:
	ld de, $2015
	jp SetCallbackAndDispatch


Func_2015:
	call CheckRegularEnemyCollision
	ld de, $1fd9
	jp SetCallbackAndDispatch


unkData_201e:
	dw $3629
	dw $363f
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
	dw $0046
	dw $2046

EnemyLSpawn:

	ld bc, $20bb
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $203e
	jp SetCallbackAndDispatch


EnemyLInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $20c3
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_2055

	ld de, $209f
	jp SetCallbackAndDispatch


jr_2055:
	ld de, $205b
	jp SetCallbackAndDispatch


EnemyLMove:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wca81]
	or a
	jr nz, jr_206f

	ld a, $08
	call AddFixedPointToEntityX
	ld a, [wXCarry]
	jr jr_2070

jr_206f:
	xor a

jr_2070:
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld de, $207c
	jp SetCallbackAndDispatch

EnemyLShoot:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	jr nz, jr_2099

	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_2099

	ld bc, $0804
	call ComputeOffsetPosition
	ld de, Func_1083
	call FindFreeCallbackSlot

jr_2099:
	ld de, $209f
	jp SetCallbackAndDispatch


EnemyLBounds:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $90
	jp nc, FreeEntityAndClearStruct

	ld de, $0a
	add hl, de
	ld d, $13
	ld a, [hli]
	cp [hl]
	jp c, ScoreEnemyKill

	ld de, $205b
	jp SetCallbackAndDispatch


	db $12, $08, $08, $00, $fe, $10, $12, $18, $50, $00, $50, $20

	ld bc, $20eb
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $20d7
	jp SetCallbackAndDispatch


Func_20d7:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $20e7
	call LoadIndexedWordPair
	ld de, $20f3
	jp EnemyDispatchMoveShoot


unkData_20e7:
	dw $3655
	dw $3669
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
	dw $0052
	dw $2052

Func_20f7:

	ld bc, $2117
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2107
	jp SetCallbackAndDispatch


Func_2107:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $367d
	call CopyIndexedEntryToEntityState
	ld de, $211f
	jp EnemyDispatchMoveShoot


unkData_2117:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
	dw $0054
	dw $2054

	ld bc, $2143
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2133
	jp SetCallbackAndDispatch


Func_2133:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $3687
	call CopyIndexedEntryToEntityState
	ld de, $214b
	jp EnemyDispatchMoveShoot


unkData_2143:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
	dw $0040
	dw $2040

Func_214f:
	ld bc, $2173
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $215f
	jp SetCallbackAndDispatch


Func_215f:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $216f
	call LoadIndexedWordPair
	ld de, $217b
	jp EnemyDispatchMoveShoot


unkData_216f:
	dw $36a5
	dw $36bd
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
	dw $004c
	dw $204c

Func_217f:

	ld bc, $21a2
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $218f
	jp SetCallbackAndDispatch


Func_218f:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $36d5
	call CopyIndexedEntryToEntityState
	ld de, $21aa
	call SetEntityDataPointer
	jp Func_1cd6


unkData_219f:
	dw $1022
	dw $0008
	dw $20fe
	dw $0412
	dw $004e
	dw $204e
	dw $0062
	dw $2062

	ld bc, $2239
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $21c2
	jp SetCallbackAndDispatch


Func_21c2:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $2235
	call LoadIndexedWordPair
	ld de, $2241
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_21df

	ld de, $222c
	jp SetCallbackAndDispatch


jr_21df:
	ld de, $21e5
	jp SetCallbackAndDispatch


Func_21e5:
	call MoveEntityByXVelocity
	ld d, $32
	cp [hl]
	jp c, ScoreEnemyKill

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $90
	jp nc, FreeEntityAndClearStruct

	ld de, $2201
	jp SetCallbackAndDispatch


Func_2201:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	jr nz, jr_2226

	ld a, [wChildSpawnCount]
	or a
	jr nz, jr_2226

	ld de, wChildSpawnPos
	ld bc, $0804
	call ComputeOffsetPosition
	ld a, $03
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, $11a1
	call FindFreeCallbackSlot

jr_2226:
	ld de, $222c
	jp SetCallbackAndDispatch


Func_222c:
	call CheckRegularEnemyCollision
	ld de, $21e5
	jp SetCallbackAndDispatch


	db $ed, $36, $fd, $36, $12, $08, $08, $00, $fe, $10, $12, $02, $56, $00, $56, $20

	ld bc, $227c
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2255
	jp SetCallbackAndDispatch


Func_2255:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $2278
	call LoadIndexedWordPair
	ld de, $2284
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_2272

	ld de, $1d1b
	jp SetCallbackAndDispatch


jr_2272:
	ld de, $1cdc
	jp SetCallbackAndDispatch


unkData_2278:
	dw $370d
	dw $3725
	dw $0812
	dw $0008
	dw $10fe
	dw $0212
	dw $0058
	dw $2058

SpawnEnemyBullet:
	ld de, $228f
	call FindFreeCallbackSlot
	ret


EnemyBulletAlloc:
	ld bc, $2316
	ld hl, wSpawnPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	xor a
	ld [wEntitySpawnFlag], a
	call AllocateEnemyPoolSlot
	jp c, FreeEntitySlot

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld a, [wAllocatedEntityIndex]
	ld [de], a
	xor a
	ld hl, wSpawnPos
	ld [hli], a
	ld [hli], a
	ld de, $22b8
	jp SetCallbackAndDispatch


EnemyBulletInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $231e
	call SetEntityDataPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, jr_22cf

	ld de, $230d
	jp SetCallbackAndDispatch


jr_22cf:
	ld de, $22d5

jr_22d2:
	jp SetCallbackAndDispatch


EnemyBulletMove:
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
	jp c, ScoreEnemyKill

	ld de, $22f3
	jp SetCallbackAndDispatch


EnemyBulletOffScreen:
	call IsEnemyOnScreen
	or a
	jp nz, FreeEntityAndClearStruct

	ld de, $2300
	jp SetCallbackAndDispatch


EnemyBulletTick:
	call TrySpawnChildEnemyIfDue
	or a
	jp z, FreeEntityAndClearStruct

	ld de, $230d
	jp SetCallbackAndDispatch


EnemyBulletCollision:
	call CheckRegularEnemyCollision
	ld de, $22d5
	jp SetCallbackAndDispatch


unkData_2316:
	dw $0812
	dw $0008
	dw $1000
	dw $0210
	dw $0012
	dw $2012

InitBossA:
	xor a
	ld hl, wcac0
	ld b, $10
.asm_2328:
	ld [hli], a
	dec b
	jr nz, .asm_2328

	ld de, $2352
	call FindFreeCallbackSlot
	ld b, $02

jr_2334:
	push bc
	ld de, $235e
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, jr_2334

	ld b, $02

jr_2341:
	push bc
	ld de, $236a
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, jr_2341

	ld de, $2700
	jp SetCallbackAndDispatch


SpawnBossA:
	ld bc, $2431
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	jr jr_2374

	ld bc, $2439
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	jr jr_2374

	ld bc, $2441
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

jr_2374:
	call $4690
	ld de, $237d
	jp SetCallbackAndDispatch


BossASelectSprite:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0011
	add hl, bc
	ld a, [hl]
	push af
	ld hl, $0f4e
	call LookupPairAndAddScroll
	pop af
	ld bc, $2431
	or a
	jr z, jr_239e

	ld bc, $2439
	cp $03
	jr c, jr_239e

	ld bc, $2441

jr_239e:
	call InitEntityPositionAndVelocities
	ld de, $23a7
	jp SetCallbackAndDispatch


Func_23a7:
	ld a, [wcaca]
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
	jr nz, jr_23c6

	ld de, $23cc
	jp SetCallbackAndDispatch

jr_23c6:
	ld de, unk_001_46ad
	jp SetCallbackAndDispatch


BossAIdle:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jr c, jr_23e4

	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, $23fd
	jp SetCallbackAndDispatch

BossADie:
jr_23e4:
	ld a, $01
	ld [wcac1], a
	ld [wca69], a
	ld de, $46d7
	call FindFreeCallbackSlot
	ld a, $14
	call AddBCDToScore
	ld de, BossADieAnim
	jp SetCallbackAndDispatch


BossACollision:
	call CheckBossCollision
	ld de, $2406
	jp SetCallbackAndDispatch


BossAHitFlash:
	call PlaySFXIfStateChanged
	or a
	jr z, .asm_240f

	ld [wShakeCounter], a

.asm_240f:
	ld de, $23cc
	jp SetCallbackAndDispatch

BossADieAnim:
	ld hl, $18
	add hl, bc
	ld a, [hl]
	inc [hl]
	and $07
	jp nz, AdvanceToNextCallback

	call unk_001_46a2
	cp $07
	jp z, Jump_001_46ea

	ld hl, $2449
	call Call_001_465d
	jp AdvanceToNextCallback


BossASpriteTable:
	dw $0812
	dw $fe08
	dw $12fe
	dw $6014
	dw $1832
	dw $0008
	dw $3000
	dw $f010
	dw $0814
	dw $0010
	dw $1000
	dw $f020
	dw $0000
	dw $1010
	dw $f010
	dw $10f0
	dw $f0f0
	dw $2000
	db $00

InitBossB:
	ldh [$ffaf], a
	ld hl, wcac0
	ld b, $10

jr_245d:
	ld [hli], a
	dec b
	jr nz, jr_245d

	ld de, $2473
	call FindFreeCallbackSlot
	ld de, $2700
	call FindFreeCallbackSlot
	ld de, $27ad
	jp SetCallbackAndDispatch


SpawnBossB:
	ld bc, BossBDef
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	call $4690
	ld de, $2486
	jp SetCallbackAndDispatch


BossBInit:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0f78
	call LookupPairAndAddScroll
	ld bc, BossBDef
	call InitEntityPositionAndVelocities
	ld de, $249d
	jp SetCallbackAndDispatch


BossBWait:
	ld a, [wcaca]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, $24b4
	jp SetCallbackAndDispatch


BossBIdle:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jp c, BossADie

	ld de, $0000
	call AddVelocityToEntityCoords
	ld a, $05
	ld [wca2c], a
	ld de, $24d2
	jp SetCallbackAndDispatch


BossBCollision:
	call CheckBossCollision
	ld de, $24db
	jp SetCallbackAndDispatch


BossBHitPlayer:
	call PlaySFXIfStateChanged
	or a
	jr z, jr_24e4

	ld [wShakeCounter], a

jr_24e4:
	ld hl, wc780 + 1
	ld a, [hl]
	cp $34
	jr nc, jr_24f1

	ld a, 1
	ld [wPlayerHP], a

jr_24f1:
	ld de, $24b4
	jp SetCallbackAndDispatch

BossBDef:
	dw $0812
	dw $0008
	dw $1000
	dw $7010

InitBossC:
	xor a
	ld hl, wcac0
	ld b, $10
.asm_2505
	ld [hli], a
	dec b
	jr nz, .asm_2505

	ld [wcf99], a
	ld de, SpawnBossC
	call FindFreeCallbackSlot
	ld de, $281c
	call FindFreeCallbackSlot
	jp FreeEntitySlot

SpawnBossC:
	ld bc, BossCDef
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	call $4690
	ld de, BossCInit
	jp SetCallbackAndDispatch

BossCInit:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0fa0
	call LookupPairAndAddScroll
	ld bc, BossCDef
	call InitEntityPositionAndVelocities
	ld de, $2545
	jp SetCallbackAndDispatch


BossCWait:
	ld a, [wcaca]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, $255c
	jp SetCallbackAndDispatch


BossCIdle:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0c
	add hl, de
	ld a, [hli]
	cp [hl]
	jr c, jr_2574

	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, $2590
	jp SetCallbackAndDispatch

jr_2574:
	ld a, $01
	ld [wcac1], a
	ld [wca69], a
	ld de, $46d7
	call FindFreeCallbackSlot
	ld a, $24
	call AddBCDToScore
	call IncrementLivesBCD
	ld de, $2415
	jp SetCallbackAndDispatch


BossCCollision:
	push bc
	call CheckBossCollision
	pop bc
	call PlaySFXIfStateChanged
	or a
	jr z, jr_259e

	ld [wShakeCounter], a

jr_259e:
	ld de, $25a4
	jp SetCallbackAndDispatch


BossCFire:
	ld a, [bc]
	call GetEntityStructPointer
	call IncrementCounterToLimit
	or a
	jr nz, jr_25c3

	ld de, wChildSpawnPos
	ld bc, $0804
	call ComputeOffsetPosition
	ld a, $06
	ld [de], a
	inc de
	xor a
	ld [de], a
	ld de, $11a1
	call FindFreeCallbackSlot

jr_25c3:
	ld de, $255c
	jp SetCallbackAndDispatch

BossCDef:
	dw $0812
	dw $0008
	dw $1000
	dw $8010
	dw $1023
	dw $000c
	dw $2000
	dw $e018


BossTimerFireOnProximity::
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld a, [bc]
	ld hl, $0004
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, $25f3
	jp SetCallbackAndDispatch


Func_25f3:
	ld a, [wcf99]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	add $10
	ld b, a
	ld de, wc780 + 2
	ld a, [de]
	add $10
	cp b
	jr c, jr_262a

	ld a, [de]
	sub $10
	cp b
	jr nc, jr_262a

	ld c, $18
	ld a, [de]
	add $04
	cp b
	jr nc, jr_2618

	ld c, $00

jr_2618:
	ld b, $10
	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_262a

	call ComputeOffsetPosition
	ld de, $1141
	call FindFreeCallbackSlot

jr_262a:
	ld de, BossTimerFireOnProximity
	jp SetCallbackAndDispatch


EnemyTimerSpawnCycler:
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld hl, $0002
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	ld [hl], a
	jp nz, AdvanceToNextCallback

	ld de, $264c
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


SpawnCyclerEnemy:
	ld bc, $26f4
	xor a
	ld d, a
	ld e, a
	ld [wEntitySpawnFlag], a
	call AllocateEnemyPoolSlot
	jp c, FreeEntitySlot

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, $266b
	jp SetCallbackAndDispatch


CyclerSetVelocity:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0004
	add hl, bc
	ld a, [wcace]
	ld [hl], a
	inc a
	and $03
	ld [wcace], a
	ld a, [hli]
	ld b, h
	ld c, l
	add a
	ld l, a
	ld h, 0
	ld de, unkData_26ec
	add hl, de
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	ld hl, wChildSpawnPos
	ld a, [hli]
	ld e, [hl]
	ld d, a
	ld bc, $26f4
	call InitEntityPositionAndVelocities
	ld de, $26fc
	call SetEntityDataPointer
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, $26b1
	jp SetCallbackAndDispatch


Func_26b1:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0005
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, $26c5
	jp SetCallbackAndDispatch


Func_26c5:
	call IsEnemyOnScreen
	or a
	jp nz, FreeEntityAndClearStruct

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0c
	add hl, de
	ld d, $12
	ld a, [hli]
	cp [hl]
	jp c, ScoreEnemyKill

	ld de, $26e3
	jp SetCallbackAndDispatch


Func_26e3:
	call CheckRegularEnemyCollision
	ld de, $26b1
	jp SetCallbackAndDispatch

unkData_26ec:
	db $fc, $fc, $04, $fc, $04, $04, $fc, $04, $12, $08, $08, $00, $00, $10, $10, $01
	db $7a, $00, $7a, $20

StageTimerStart:
	ld a, [wcaca]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld de, $2713
	jp SetCallbackAndDispatch


Func_2713:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $07
	jr z, jr_2723

	ld de, $275c
	jp SetCallbackAndDispatch


jr_2723:
	xor a
	ld b, a
	ld a, [wCurrentStage]
	cp $05
	jr z, jr_272e

	ld b, $03

jr_272e:
	ld a, b
	ld [hl], a
	ld de, $2736
	jp SetCallbackAndDispatch


StageTimerSpawnSprite:
	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_2756

	ld de, $278d
	ld bc, $0f58
	ld a, [wCurrentStage]
	cp $05
	jr nz, jr_274d

	ld bc, $0f80

jr_274d:
	call FetchTimerSprite
	ld de, Func_1083
	call FindFreeCallbackSlot

jr_2756:
	ld de, $275c
	jp SetCallbackAndDispatch


Func_275c:
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld de, $2713
	jp SetCallbackAndDispatch


FetchTimerSprite:
	ld hl, wcf99
	ld a, [hl]
	and $1f
	inc [hl]
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hl]
	and $0f
	ld h, b
	ld l, c
	call LookupPairAndAddScroll
	ld hl, wSpawnPos
	ld a, d
	ld [hli], a
	ld [hl], e
	inc hl
	ld a, [wcacc]
	ld [hl], a
	xor $01
	ld [wcacc], a
	ret


Func_278d:
	dec b
	ld b, $03
	inc c
	ld a, [bc]
	ld [bc], a
	rrca
	rlca
	inc c
	inc b
	nop
	ld [bc], a
	ld [$0e0d], sp
	ld [bc], a
	inc bc
	ld [bc], a
	dec b
	ld bc, $0c09
	ld a, [bc]
	inc b
	dec bc
	rrca
	ld bc, $0009
	dec bc
	ld b, $0f
	ld a, [wcaca]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wcfa4], a
	ld de, $27c3
	jp SetCallbackAndDispatch


BossTimerWait:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	cp $0d
	jr z, jr_27d3

	ld de, $280b
	jp SetCallbackAndDispatch


jr_27d3:
	xor a
	ld [hl], a
	ld de, $27db
	jp SetCallbackAndDispatch


BossTimerSpawnFromTable:
	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_2805

	ld hl, wcfa4
	ld a, [hl]
	and $03
	inc [hl]
	ld de, $2818
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hl]
	and $03
	ld hl, $0f7a
	call LookupPairAndAddScroll
	ld hl, wSpawnPos
	ld a, d
	ld [hli], a
	ld [hl], e
	ld de, $1141
	call FindFreeCallbackSlot

jr_2805:
	ld de, $280b
	jp SetCallbackAndDispatch


Func_280b:
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld de, $27c3
	jp SetCallbackAndDispatch


Func_2818:
	ld bc, $0102
	nop
	ld a, [wcaca]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wcf99], a
	ld de, $2832
	jp SetCallbackAndDispatch


Func_2832:
	ld hl, $0016
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, jr_2843

	ld de, $2865
	jp SetCallbackAndDispatch


jr_2843:
	ld de, $2849
	jp SetCallbackAndDispatch


BossTimerSpawnSpriteB:
	ld de, wSpawnPos
	ld a, [de]
	or a
	jr nz, jr_285f

	ld de, $2872
	ld bc, $0fa2
	call FetchTimerSprite
	ld de, Func_1083
	call FindFreeCallbackSlot

jr_285f:
	ld de, $2865
	jp SetCallbackAndDispatch


Func_2865:
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld de, $2832
	jp SetCallbackAndDispatch


Func_2872:
	inc bc
	ld bc, $0002
	ld bc, $0302
	nop
	inc bc
	ld [bc], a
	nop
	ld bc, $0301
	ld [bc], a
	nop
	ld [bc], a
	nop
	nop
	ld [bc], a
	inc bc
	ld bc, $0103
	ld bc, $0302
	ld [bc], a
	ld bc, $0300
	nop
	ld a, [wcac8]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $169b
	call SetEntityDataPointer
	ld de, $28a9
	jp SetCallbackAndDispatch


BossTimerMovePhase1:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $f800
	call MoveEntityByCarryVelocity
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0e
	add hl, de
	inc [hl]
	ld a, [hl]
	cp $60
	jp c, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld de, $28cc
	jp SetCallbackAndDispatch


BossTimerMovePhase2:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $08f8
	call MoveEntityByCarryVelocity
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0e
	add hl, de
	inc [hl]
	ld a, [hli]
	cp $40
	jp c, AdvanceToNextCallback

	xor a
	ld [hli], a
	ld [hli], a
	ld de, $28f0
	jp SetCallbackAndDispatch


BossTimerFinalMove:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000f
	add hl, bc
	ld a, [hl]
	xor $01
	ld [hli], a
	jr nz, jr_28ff

	dec [hl]

jr_28ff:
	ld a, [hl]
	call AddFixedPointToEntityX
	ld hl, wXCarry
	ld d, [hl]
	ld e, $00
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $a0
	jp c, AdvanceToNextCallback

	ld a, $01
	ld hl, wcac6
	ld [hli], a
	ld [hl], a
	ld a, [wCurrentStage]
	cp $06
	jr z, jr_292d

jr_2927:
	ld de, FinalBossWait
	jp SetCallbackAndDispatch

jr_292d:
	ld a, [wca22]
	cp $0f
	jr nz, jr_2927

	ld de, $2983
	jp SetCallbackAndDispatch

FinalBossWait:
	ld a, [wcac9]
	or a
	jp z, AdvanceToNextCallback

	ld de, $2947
	jp SetCallbackAndDispatch


FinalBossInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, $1694
	ld de, $a050
	call InitEntityPositionAndVelocities
	ld de, $169b
	call SetEntityDataPointer
	ld de, $2966
	jp SetCallbackAndDispatch


FinalBossDescend:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $ff00
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	ld a, [hl]
	cp $60
	jp nz, AdvanceToNextCallback

	ld de, $16ce
	jp SetCallbackAndDispatch


FinalBossStage6Wait:
	ld a, [wca2d]
	or a
	jp z, AdvanceToNextCallback

	ld de, $2990
	jp SetCallbackAndDispatch


FinalBossStage6Init:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, $1694
	ld de, $3c98
	call InitEntityPositionAndVelocities
	ld de, $2af0
	call SetEntityDataPointer
	ld de, $29af
	jp SetCallbackAndDispatch


Func_29af:
	ld a, [wcac9]
	or a
	jp z, AdvanceToNextCallback

	ld de, $29bc
	jp SetCallbackAndDispatch


Func_29bc:
	ldh a, [rSCX]
	cp $11
	jp nc, AdvanceToNextCallback

	ld de, $29c9
	jp SetCallbackAndDispatch


FinalBossStage6Scroll:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $f8
	call AddFixedPointToEntityY
	ld a, [wYCarry]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc hl
	inc hl
	ld a, [hl]
	cp $38
	jp nc, AdvanceToNextCallback

	ld de, $3207
	call FindFreeCallbackSlot
	jp FreeEntityAndClearStruct

SpawnStageBanner:
	ld bc, StageBannerDef
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2a02
	jp SetCallbackAndDispatch


StageBannerInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, StageBannerDef
	ld de, CreditsSpawnSecondBanner
	call InitEntityPositionAndVelocities
	ld a, [wCurrentStage]
	dec a
	add a
	ld l, a
	ld h, 0
	ld de, StageBannerTextPointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityDataPointer
	ld de, Func_2a27
	jp SetCallbackAndDispatch

Func_2a27:
	ld a, [wcac9]
	or a
	jp z, AdvanceToNextCallback

	ld [wcac9], a
	jp FreeEntityAndClearStruct

StageBannerDef:
	db $27, $08, $08, $00, $00, $10, $10, $01

StageBannerTextPointers:
	dw unkData_2a48
	dw unkData_2a64
	dw unkData_2a80
	dw unkData_2a9c
	dw unkData_2ab8
	dw unkData_2ad4

unkData_2a48:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a2, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

unkData_2a64:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a4, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

unkData_2a80:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a6, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

unkData_2a9c:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a8, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

unkData_2ab8:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $aa, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00

unkData_2ad4:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $ac, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00, $02, $00, $04, $00

StageClearWait::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc [hl]
	ld a, [hl]
	cp $40
	jp c, AdvanceToNextCallback

	ld a, $01
	ld [wcac5], a
	ld bc, $2b6d
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld a, [wCurrentMusic]
	call unk_001_4bd1
	ld a, [wPowerLevel]
	ld [wca2c], a
	ld de, $2b22
	jp SetCallbackAndDispatch


StageClearInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $2b6d
	ld de, CreditsSpawnSecondBanner
	call InitEntityPositionAndVelocities
	ld de, $2b75
	call SetEntityDataPointer
	ld de, $2b3b
	jp SetCallbackAndDispatch


StageClearWaitText:
	ld a, [wcac7]
	or a
	jp z, AdvanceToNextCallback

	call LookupMusicTableByte
	or a
	jp nz, AdvanceToNextCallback

	inc a
	ld [wcacb], a
	ld de, $2b53
	jp SetCallbackAndDispatch


StageClearNext:
	ld a, [wcac6]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld de, NextStage
	call FindFreeCallbackSlot
	jp FreeEntityAndClearStruct

unkData_2b6d:
	db $25, $08, $08, $00, $00, $10, $10, $01, $ce, $00, $bc, $00, $e2, $00, $da, $00
	db $00, $00, $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00

unkData_2b89:
	db $ce, $00, $bc, $00, $e2, $00, $da, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $00, $00, $00, $00
	db $cc, $00, $b4, $00, $ba, $00, $00, $00, $d8, $00, $bc, $00, $b4, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $c0, $00, $dc, $00, $ce, $00, $b8, $00, $c4, $00, $da, $00, $e4, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $ba, $00, $b4, $00, $d6, $00, $c8, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $b8, $00, $b4, $00, $de, $00, $bc, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $be, $00, $d0, $00, $d6, $00, $da, $00, $d6, $00, $bc, $00, $d8, $00, $d8, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $be, $00, $c4, $00, $ce, $00, $b4, $00, $ca, $00, $00, $00, $00, $00, $00, $00
	db $cc, $00, $c4, $00, $d8, $00, $d8, $00, $c4, $00, $d0, $00, $ce, $00, $00, $00

GameOverCheckLives:
	ld a, [wLives]
	or a
	jr z, jr_2c59

	xor a
	ld [wLives], a
	ld de, AscendPlayerAfterRespawn
	jp SetCallbackAndDispatch

jr_2c59:
	xor a
	ld [wFadeoutCounter], a
	ld de, FadeOutScreen
	jp SetCallbackAndDispatch

WaitStartButton:
	ld a, [wJoypadDown]
	and $08
	jp z, AdvanceToNextCallback

	ld a, $01
	ld [wcffa], a
	ld [wcffb], a
	ld [wGameOverDelayCounter], a
	jp FreeEntitySlot

UpdateTopScore:
	ld c, 8
	ld de, wScore
	ld hl, wTopScore
jr_2c81:
	ld a, [de]
	cp [hl]
	ret c
	jr nz, jr_2c8c

	inc de
	inc hl
	dec c
	jr nz, jr_2c81
	ret

jr_2c8c:
	ld c, 8
	ld hl, wScore
	ld de, wTopScore
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ret

unkData_2c9b:
	db $99, $cf, $09, $c0, $b4, $cc, $bc, $00, $d0, $de, $bc, $d6, $00, $9a, $0f, $09
	db $da, $d0, $d2, $00, $d8, $b8, $d0, $d6, $bc, $00, $9a, $71, $05, $d8, $b8, $d0
	db $d6, $bc, $00

FinalStageClearWait::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc [hl]
	ld a, [hl]
	cp $40
	jp c, AdvanceToNextCallback

	ld a, $01
	ld [wcac5], a
	ld a, [wCurrentMusic]
	call unk_001_4bd1
	call UpdateTopScore
	ld de, $2cdf
	jp SetCallbackAndDispatch


FinalStageClearWaitText:
	ld a, [wcac7]
	or a
	jp z, AdvanceToNextCallback

	ld [wcacb], a
	ld de, $2cef
	jp SetCallbackAndDispatch


FinalStageClearNext:
	ld a, [wcac6]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld de, NextStage
	call FindFreeCallbackSlot
	jp FreeEntitySlot


InterStageCutsceneStart:
	ld bc, $2f9b
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2d19
	jp SetCallbackAndDispatch


Func_2d19:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $2f9b
	ld de, $6872
	call InitEntityPositionAndVelocities
	ld de, $2fa3
	call SetEntityDataPointer
	ld de, $2d32
	jp SetCallbackAndDispatch


Func_2d32:
	ld hl, $0010
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $ff
	jp nz, AdvanceToNextCallback

	ld de, $2d43
	jp SetCallbackAndDispatch


InterStageCutsceneAnimate:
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
	cp $07
	jp z, FreeEntityAndClearStruct

	push hl
	ld hl, $2fc7
	call Call_001_465d
	pop hl
	ld a, [hl]
	cp $04
	jp nz, AdvanceToNextCallback

	ld de, $2d71
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


Func_2d71:
	ld bc, $2faf
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2d81
	jp SetCallbackAndDispatch


InterStageScrollerInit:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld hl, $0018
	add hl, bc
	ld bc, $2faf
	ld de, $606a
	call InitEntityPositionAndVelocities
	ld de, $2fb7
	call SetEntityDataPointer
	ld de, $2da5
	jp SetCallbackAndDispatch


InterStageScrollerMove:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $f0
	jr nc, jr_2dbf

	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call MoveEntityByCarryVelocity
	ld de, $2dd5
	jp SetCallbackAndDispatch


jr_2dbf:
	call ClearCurrentEntityStruct
	ld a, [wca22]
	cp $0f
	jr nz, jr_2dcf

	ld de, $2ded
	jp SetCallbackAndDispatch


jr_2dcf:
	ld de, $2e5b
	jp SetCallbackAndDispatch


Func_2dd5:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	inc a
	and $03
	ld [hli], a
	jr nz, jr_2de7

	dec [hl]
	inc hl
	dec [hl]

jr_2de7:
	ld de, $2da5
	jp SetCallbackAndDispatch


CutsceneText1:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wCutsceneCopyLen], a
	ld de, $2fdb
	ld hl, wCutsceneCopySrc
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ld de, $2e18
	jp SetCallbackAndDispatch


CutsceneText2:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wCutsceneCopyLen], a
	ld de, $2fe9
	ld hl, wCutsceneCopySrc
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ld de, $2e44
	jp SetCallbackAndDispatch


Func_2e44:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, NextStage
	jp SetCallbackAndDispatch


CutsceneTextAlt1:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wCutsceneCopyLen], a
	ld de, $2ff7
	ld hl, wCutsceneCopySrc
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ld de, $2e86
	jp SetCallbackAndDispatch


CutsceneTextAlt2:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wCutsceneCopyLen], a
	ld de, $3005
	ld hl, wCutsceneCopySrc
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ld de, $2eb2
	jp SetCallbackAndDispatch


Func_2eb2:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, NextStage
	jp SetCallbackAndDispatch


FinalStageCreditsTransition:
	ld de, CreditsSetup
	call FindFreeCallbackSlot
	ld de, $2ed5
	jp SetCallbackAndDispatch


Func_2ed5:
	ld a, [wcac9]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wca80
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, rSCX
	dec [hl]
	ld a, [hl]
	cp $11
	jp nc, AdvanceToNextCallback

	jp FreeEntitySlot


EndScreenInit:
	ld bc, EndScreenDef
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $2f01
	jp SetCallbackAndDispatch


Func_2f01:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, EndScreenDef
	ld de, $a048
	call InitEntityPositionAndVelocities
	ld de, $2f95
	call SetEntityDataPointer
	ld de, $2f1a
	jp SetCallbackAndDispatch


Func_2f1a:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $30
	jr c, jr_2f37

	ld d, b
	ld e, c
	ld a, $fc
	call AddFixedPointToEntityX
	ld a, [wXCarry]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

jr_2f37:
	ld de, Func_2f3d
	jp SetCallbackAndDispatch

Func_2f3d:
	ld hl, wcaf0
	ld de, ScoreLabelText
	ld b, 6
.asm_2f45
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .asm_2f45

	ld hl, wcaf6
	ld de, wScore
	ld b, 7
.copy_digit
	ld a, [de]
	or $f0
	ld [hli], a
	inc de
	dec b
	jr nz, .copy_digit

	ld a, $0e
	ld [wCutsceneCopyLen], a
	ld de, wcaf0
	ld hl, wCutsceneCopySrc
	ld a, e
	ld [hli], a
	ld [hl], d

	ld de, $9a25
	ld a, e
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], d

	ld a, $01
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ld [wcffc], a
	ld [wEndScreen], a

	ld a, [wca2e]
	or a
	jp z, FreeEntitySlot

	ld [wca2f], a
	jp FreeEntitySlot

EndScreenDef:
	db $13, $08, $08, $00, $00, $10, $10, $01, $bc, $00, $ce, $00, $ba, $00, $13, $08
	db $08, $00, $00, $10, $10, $01, $80, $00, $82, $00, $84, $00, $00, $00, $00, $00
	db $00, $00, $24, $08, $08, $00, $00, $10, $10, $01, $5a, $00, $5c, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $5e, $00, $60, $00, $04, $04, $00, $04, $04, $00
	db $00, $fc, $fc, $00, $00, $00, $fc, $fc, $fc, $04, $00, $04, $04, $fc, $be, $c4
	db $ce, $b4, $ca, $bf, $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf, $bf, $bf, $bf, $c4
	db $d8, $bf, $d0, $de, $bc, $d6, $bf, $bf, $bf, $bf, $be, $c4, $ce, $b4, $ca, $bf
	db $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf, $c4, $d8, $bf, $d0, $de, $bc, $d6, $bf
	db $bf, $bf, $bf, $bf, $bf, $bf

ScoreLabelText:
	db $d8, $b8, $d0, $d6, $bc, $bf

INCLUDE "home/credits.asm"

unkData_3529:
	db $43, $3e, $4e, $3e, $45, $3d, $a1, $3c, $6f, $3e, $7a, $3e, $3d, $3d, $91, $3c
	db $43, $3e, $4e, $3e, $45, $3d, $a1, $3c, $6f, $3e, $7a, $3e, $3d, $3d, $05, $00
	db $91, $3c, $43, $3e, $4e, $3e, $b1, $3c, $01, $3e, $0c, $3e, $91, $3c, $91, $3c
	db $91, $3c, $91, $3c, $91, $3c, $91, $3c, $b1, $3c, $a9, $3d, $b4, $3d, $a1, $3c
	db $a1, $3c, $a1, $3c, $a1, $3c, $a1, $3c, $a1, $3c, $a9, $3d, $65, $3d, $f6, $3d
	db $01, $3e, $5d, $3d, $9e, $3d, $01, $3e, $5d, $3d, $9e, $3d, $a9, $3d, $65, $3d
	db $f6, $3d, $b1, $3c, $b1, $3c, $f1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c
	db $01, $3d, $b1, $3c, $b1, $3c, $4d, $3d, $89, $3c, $3d, $3d, $4d, $3d, $89, $3c
	db $3d, $3d, $4d, $3d, $89, $3c, $3d, $3d, $4d, $3d, $89, $3c, $3d, $3d, $4d, $3d
	db $89, $3c, $3d, $3d, $4d, $3d, $89, $3c, $3d, $3d, $b1, $3c, $89, $3c, $a1, $3c
	db $b1, $3c, $89, $3c, $a1, $3c, $b1, $3c, $89, $3c, $a1, $3c, $b1, $3c, $89, $3c
	db $a1, $3c, $b1, $3c, $89, $3c, $a1, $3c, $b1, $3c, $89, $3c, $a1, $3c, $d1, $3c
	db $e1, $3c, $d1, $3c, $e1, $3c, $d1, $3c, $e1, $3c, $e1, $3c, $d1, $3c, $e1, $3c
	db $d1, $3c, $e1, $3c, $4d, $3d, $4d, $3d, $3d, $3d, $3d, $3d, $3d, $3d, $c1, $3c
	db $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $4d, $3d, $4d, $3d, $45, $3d
	db $45, $3d, $45, $3d, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c
	db $4d, $3d, $5d, $3d, $6d, $3d, $5d, $3d, $6d, $3d, $c1, $3c, $c1, $3c, $c1, $3c
	db $c1, $3c, $c1, $3c, $c1, $3c, $4d, $3d, $65, $3d, $75, $3d, $65, $3d, $75, $3d
	db $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $b1, $3c, $4d, $3d
	db $7a, $3e, $85, $3e, $90, $3e, $6f, $3e, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c
	db $b1, $3c, $4d, $3d, $4e, $3e, $59, $3e, $64, $3e, $43, $3e, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $4e, $3e
	db $43, $3e, $64, $3e, $59, $3e, $b1, $3c, $4e, $3e, $43, $3e, $64, $3e, $59, $3e
	db $b1, $3c, $4e, $3e, $43, $3e, $64, $3e, $59, $3e, $b1, $3c, $01, $3e, $0c, $3e
	db $eb, $3d, $f6, $3d, $01, $3e, $0c, $3e, $eb, $3d, $f6, $3d, $01, $3e, $0c, $3e
	db $eb, $3d, $f6, $3d, $a9, $3d, $b4, $3d, $93, $3d, $9e, $3d, $a9, $3d, $b4, $3d
	db $93, $3d, $9e, $3d, $a9, $3d, $b4, $3d, $93, $3d, $9e, $3d, $4d, $3d, $89, $3c
	db $4d, $3d, $89, $3c, $4d, $3d, $89, $3c, $4d, $3d, $89, $3c, $4d, $3d, $89, $3c
	db $4d, $3d, $89, $3c, $b1, $3c, $3d, $3d, $93, $3d, $9e, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c, $b1, $3c, $45, $3d, $eb, $3d, $f6, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c, $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c
	db $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c, $b1, $3c, $a1, $3c
	db $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c
	db $b1, $3c, $91, $3c

unkData_373d::
	db $4d, $3d, $45, $3d, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e
	db $91, $3c, $43, $3e, $4e, $3e, $a1, $3c, $59, $3e, $64, $3e, $91, $3c, $85, $3e
	db $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e
	db $91, $3c, $43, $3e, $4e, $3e, $a1, $3c, $59, $3e, $64, $3e, $91, $3c, $85, $3e
	db $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $45, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c

unkData_37bf::
	db $4d, $3d, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $c1, $3c, $c1, $3c, $a1, $3c, $91, $3c, $91, $3c
	db $a1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c

unkData_38c9:
	db $4d, $3d, $89, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $a1, $3c
	db $a1, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c
	db $91, $3c, $91, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c

unkData_38f5:
	db $91, $3c, $91, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c
	db $89, $3c, $a1, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $a1, $3c
	db $a1, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c
	db $91, $3c, $91, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c
	db $89, $3c, $a1, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $a1, $3c
	db $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d
	db $b1, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e
	db $59, $3e, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e
	db $59, $3e, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c
	db $89, $3c, $7d, $3d, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e
	db $4e, $3e, $59, $3e, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c
	db $89, $3c, $89, $3c, $7d, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d
	db $83, $3d, $b1, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e
	db $4e, $3e, $59, $3e, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e
	db $4e, $3e, $59, $3e, $89, $3c, $27, $3d, $89, $3c, $f1, $3c, $89, $3c, $1c, $3d
	db $89, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e
	db $59, $3e, $89, $3c, $11, $3d, $89, $3c, $01, $3d, $89, $3c, $27, $3d, $89, $3c
	db $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $b1, $3c, $90, $3e
	db $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e, $59, $3e, $90, $3e
	db $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e, $59, $3e, $89, $3c
	db $1c, $3d, $89, $3c, $d1, $3c, $89, $3c, $32, $3d, $89, $3c, $90, $3e, $6f, $3e
	db $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e, $59, $3e, $89, $3c, $27, $3d
	db $89, $3c, $f1, $3c, $89, $3c, $1c, $3d, $89, $3c, $83, $3d, $83, $3d, $83, $3d
	db $83, $3d, $83, $3d, $83, $3d, $b1, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e
	db $64, $3e, $43, $3e, $4e, $3e, $59, $3e, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e
	db $64, $3e, $43, $3e, $4e, $3e, $59, $3e, $89, $3c, $11, $3d, $89, $3c, $01, $3d
	db $89, $3c, $27, $3d, $89, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e
	db $43, $3e, $4e, $3e, $59, $3e, $89, $3c, $32, $3d, $89, $3c, $e1, $3c, $89, $3c
	db $11, $3d, $89, $3c, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d
	db $b1, $3c, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e
	db $59, $3e, $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e
	db $59, $3e, $89, $3c, $32, $3d, $89, $3c, $e1, $3c, $89, $3c, $11, $3d, $89, $3c
	db $90, $3e, $6f, $3e, $7a, $3e, $85, $3e, $64, $3e, $43, $3e, $4e, $3e, $59, $3e
	db $89, $3c, $1c, $3d, $89, $3c, $d1, $3c, $89, $3c, $32, $3d, $89, $3c, $83, $3d
	db $83, $3d, $83, $3d, $83, $3d, $83, $3d, $83, $3d, $4d, $3d, $89, $3c, $3d, $3d
	db $43, $3e, $4e, $3e, $45, $3d, $45, $3d, $59, $3e, $64, $3e, $3d, $3d, $a1, $3c
	db $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c
	db $89, $3c, $89, $3c, $89, $3c, $89, $3c, $91, $3c, $91, $3c, $89, $3c, $4e, $3e
	db $59, $3e, $89, $3c, $a1, $3c, $89, $3c, $89, $3c, $d1, $3c, $89, $3c, $d1, $3c
	db $d1, $3c, $4d, $3d, $89, $3c, $3d, $3d, $43, $3e, $4e, $3e, $45, $3d, $45, $3d
	db $59, $3e, $64, $3e, $3d, $3d, $45, $3d, $89, $3c, $89, $3c, $89, $3c, $45, $3d
	db $89, $3c, $89, $3c, $89, $3c, $89, $3c, $3d, $3d, $89, $3c, $89, $3c, $89, $3c
	db $89, $3c, $91, $3c, $3d, $3d, $89, $3c, $89, $3c, $4e, $3e, $59, $3e, $89, $3c
	db $45, $3d, $89, $3c, $89, $3c, $89, $3c, $d1, $3c, $89, $3c, $d1, $3c, $d1, $3c
	db $4d, $3d, $89, $3c, $3d, $3d, $43, $3e, $4e, $3e, $45, $3d, $45, $3d, $59, $3e
	db $64, $3e, $3d, $3d, $3d, $3d, $89, $3c, $89, $3c, $89, $3c, $a1, $3c, $45, $3d
	db $89, $3c, $89, $3c, $91, $3c, $3d, $3d, $89, $3c, $89, $3c, $3d, $3d, $89, $3c
	db $89, $3c, $89, $3c, $89, $3c, $4e, $3e, $59, $3e, $89, $3c, $3d, $3d, $89, $3c
	db $89, $3c, $89, $3c, $e1, $3c, $89, $3c, $e1, $3c, $e1, $3c, $4d, $3d, $89, $3c
	db $3d, $3d, $43, $3e, $4e, $3e, $45, $3d, $45, $3d, $59, $3e, $64, $3e, $3d, $3d
	db $91, $3c, $89, $3c, $89, $3c, $a1, $3c, $a1, $3c, $89, $3c, $91, $3c, $91, $3c
	db $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $89, $3c, $4e, $3e, $59, $3e
	db $89, $3c, $91, $3c, $89, $3c, $89, $3c, $e1, $3c, $89, $3c, $e1, $3c, $e1, $3c
	db $b1, $3c, $a1, $3c, $55, $3d, $91, $3c, $a1, $3c, $b1, $3c, $91, $3c, $55, $3d
	db $a1, $3c, $91, $3c, $4d, $3d, $a1, $3c, $55, $3d, $91, $3c, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c, $91, $3c, $55, $3d, $a1, $3c, $91, $3c, $b1, $3c, $a1, $3c
	db $55, $3d, $91, $3c, $a1, $3c, $4d, $3d, $91, $3c, $55, $3d, $a1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c

unkData_3c89:
	db $00, $00, $00, $00, $00, $00, $00, $08, $10, $10, $10, $10, $10, $10, $10, $10
	db $10, $10, $10, $10, $10, $10, $10, $18, $20, $20, $20, $20, $20, $20, $20, $20
	db $20, $20, $20, $20, $20, $20, $20, $28, $40, $40, $40, $40, $40, $40, $40, $40
	db $40, $40, $40, $40, $40, $40, $40, $48, $80, $80, $80, $80, $80, $80, $80, $80
	db $80, $80, $80, $80, $80, $80, $80, $88, $50, $50, $50, $50, $50, $50, $50, $50
	db $50, $50, $50, $50, $50, $50, $50, $58, $60, $60, $60, $60, $60, $60, $60, $60
	db $60, $60, $60, $60, $60, $60, $60, $68

unkData_3cf1:
	db $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $98
	db $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a8
	db $10, $10, $10, $10, $10, $10, $10, $10, $10, $10, $18, $20, $20, $20, $20, $20
	db $20, $20, $20, $20, $20, $28, $40, $40, $40, $40, $40, $40, $40, $40, $40, $40
	db $48, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $88

unkData_3d3d:
	db $10, $10, $10, $10, $10, $10, $10, $18, $20, $20, $20, $20, $20, $20, $20, $28
	db $40, $40, $40, $40, $40, $40, $40, $48, $80, $80, $80, $80, $80, $80, $80, $88
	db $50, $50, $50, $50, $50, $50, $50, $58, $60, $60, $60, $60, $60, $60, $60, $68
	db $90, $90, $90, $90, $90, $90, $90, $98, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a8
	db $00, $00, $00, $00, $00, $08, $40, $00, $40, $00, $40, $00, $40, $00, $40, $00
	db $40, $00, $40, $00, $40, $08, $10, $10, $10, $50, $10, $10, $50, $10, $50, $50
	db $58, $50, $50, $50, $40, $50, $40, $40, $50, $40, $40, $48, $40, $40, $40, $60
	db $40, $40, $60, $40, $60, $60, $68, $60, $60, $60, $20, $60, $20, $20, $60, $20
	db $20, $28, $20, $20, $20, $a0, $20, $20, $a0, $20, $a0, $a0, $a8, $a0, $a0, $a0
	db $20, $a0, $80, $80, $a0, $80, $80, $88, $80, $80, $80, $90, $80, $80, $90, $80
	db $90, $90, $98, $90, $90, $90, $10, $90, $10, $10, $90, $10, $10, $18, $20, $20
	db $20, $60, $20, $20, $60, $20, $60, $60, $68, $60, $60, $60, $40, $60, $40, $40
	db $60, $40, $40, $48, $40, $40, $40, $50, $40, $40, $50, $40, $50, $50, $58, $50
	db $50, $50, $10, $50, $10, $10, $50, $10, $10, $18, $10, $10, $10, $90, $10, $10
	db $90, $10, $90, $90, $98, $90, $90, $90, $80, $90, $80, $80, $90, $80, $80, $88
	db $80, $80, $80, $a0, $80, $80, $a0, $80, $a0, $a0, $a8, $a0, $a0, $a0, $20, $a0
	db $20, $20, $a0, $20, $20, $28

unkData_3e43:
	db $10, $10, $50, $10, $50, $50, $50, $40, $50, $40, $48, $40, $40, $60, $40, $60
	db $60, $60, $20, $60, $20, $28, $20, $20, $a0, $20, $a0, $a0, $a0, $80, $a0, $80
	db $88, $80, $80, $90, $80, $90, $90, $90, $10, $90, $10, $18, $20, $20, $60, $20
	db $60, $60, $60, $40, $60, $40, $48, $40, $40, $50, $40, $50, $50, $50, $10, $50
	db $10, $18, $10, $10, $90, $10, $90, $90, $90, $80, $90, $80, $88, $80, $80, $a0
	db $80, $a0, $a0, $a0, $20, $a0, $20, $28

INCLUDE "home/text_data.asm"
