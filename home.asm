INCLUDE "constants.asm"

SECTION "Home", ROM0

INCLUDE "home/header.asm"

INCLUDE "home/init.asm"

INCLUDE "home/main_loop.asm"

INCLUDE "home/softreset.asm"

INCLUDE "home/pause.asm"

INCLUDE "home/callbacks.asm"

UpdateHUDTilemap:
	ld a, [wCurrentStage]
	cp 7
	jr nc, CopyQueuedTextToTilemap

; Copy player's score, and lives into BGMap
	ld c, 13
	ld hl, vBGMap1 + 6 ; Display after "SCORE"
	ld de, wPlayerScore

PrintNum:
CopyHUDScoreDigitsAndLabels:
	ld a, [de]
	or CHARVAL("０") ; Convert digit into tile
	ld [hli], a
	inc de
	dec c
	jr nz, CopyHUDScoreDigitsAndLabels

; Copy "SCORE" or "PAUSE" into BGMap
	ld c, 6
	ld hl, vBGMap1
	ld de, wHUDLabelTileBuffer
.copyBuffer
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .copyBuffer
	ret

CopyQueuedTextToTilemap:
	ld a, [wTextCopyPending]
	or a
	ret z

	ld a, [wTextCopyLength]
	ld b, a
	ld hl, wTextCopyDestinationPointer
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wTextCopySourcePointer
	ld a, [hli]
	ld h, [hl]
	ld l, a

.copyBytes
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copyBytes

	ld a, b
	ld [wTextCopyPending], a
	ret

ShakeScreen:
	ld hl, rSCY
	ld de, wScreenShakeOffset
	ld a, [de]
	or a
	jr nz, UndoScreenShakeOffset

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

UndoScreenShakeOffset:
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

HandleTitleScreenInput:
; Load first stage
	ld a, [wJoypadHeld]
	ld b, a
	and $08
	jr z, CheckSelectButtonHeld
	ld a, [wStartAlreadyHeld]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $01
	ld [wGameStartRequested], a
	ld a, STAGE_1
	ld [wCurrentStage], a
	ld a, $0f
	ld [wSecondStageEventParamMask], a
	jp RemoveCurrentCallback

CheckSelectButtonHeld:
	ld [wStartAlreadyHeld], a
	ld a, b
	and $04
	jp nz, HandleSelectButtonHeld

	ld [wSelectAlreadyHeld], a
	jp AdvanceToNextCallback

HandleSelectButtonHeld:
	ld a, [wSelectAlreadyHeld]
	or a
	jp nz, AdvanceToNextCallback
	ld a, [wHardModeUnlocked]
	or a
	jp z, AdvanceToNextCallback

	ld a, $01
	ld [wGameStartRequested], a
	ld a, STAGE_1
	ld [wCurrentStage], a
	ld a, $0f
	ld [wSecondStageEventParamMask], a
	ld a, $01
	ld [wGameMode], a
	jp RemoveCurrentCallback

INCLUDE "home/stage_setup.asm"

PauseLabelTiles:
	db "PAUSE", $bf

ScoreLabelTiles:
	db "SCORE", $bf

INCLUDE "home/joypad.asm"
INCLUDE "home/oam_dma.asm"

DisableLCD:
	ldh a, [rLY]
	cp 145
	jr c, DisableLCD
	cp 150
	jr nc, DisableLCD

	ldh a, [rLCDC]
	and LOW(~LCDC_ON) ; could use "res 7, a" or "xor a"
	ldh [rLCDC], a
	ret

ClearTileMap9800:
	ld hl, vBGMap0 + $3ff
	ld bc, $400
.zerofill:
	ld a, 0
	ld [hld], a
	dec bc
	ld a, b
	or c
	jr nz, .zerofill
	ret

ClearTileMap9C00:
	ld hl, vBGMap1 + $3ff
	ld bc, $400
	jr ClearTileMap9800.zerofill

CopyBytes:
; copy bc bytes from hl to de
CopyMemory:
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, CopyMemory
	ret

INCLUDE "home/map_decompress.asm"

GetDirectionToPlayer:
	ld hl, wEntityTable + 1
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
	jr c, .playerRight
	ld a, e
	sub $18
	sub c
	jr nc, .playerLeft
	ld a, d
	sub b
	jr c, .playerBelow
	xor a
	ret

.playerBelow
	ld a, $04
	ret

.playerRight:
	ld a, d
	add $18
	sub b
	jr c, .downRight

	ld a, d
	sub $18
	sub b
	jr nc, .upRight
	ld a, $02
	ret

.downRight
	ld a, $03
	ret

.upRight
	ld a, $01
	ret

.playerLeft:
	ld a, d
	add $18
	sub b
	jr c, .downLeft

	ld a, d
	sub $18
	sub b
	jr nc, .upLeft

	ld a, $06
	ret

.downLeft
	ld a, $05
	ret

.upLeft
	ld a, $07
	ret

INCLUDE "home/entity_helpers.asm"

CheckPointInHitbox:
; c = Collision status (0 = No hit, $ff = hit)
	ld c, 0
	ld a, [wCollisionPointY]
	cp [hl]
	ret c

	inc hl
	inc hl
	cp [hl]
	ret nc

	dec hl
	ld a, [wCollisionPointX]
	cp [hl]
	ret c

	inc hl
	inc hl
	cp [hl]
	ret nc

	dec c
	ret

HandleEnemyDefeat::
	ld a, d
	call AddPlayerScore
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $05
	add hl, de
	inc [hl]
	ld a, [wSoundSuppressionTimer]
	or a
	jr nz, .setSmokeGraphics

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
	ld de, DefeatSoundPointers
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, $01
	call SetupAudioPlayback

.setSmokeGraphics:
	ld de, AssignSmokeGraphics
	jp SetCallbackAndDispatch

MoveEntityWithFractionalVelocity:
	ld a, d
	call CalculateYMovement
	ld a, e
	call CalculateXMovement
	ld hl, wCalculatedYMovement
	ld a, [hli]
	ld e, [hl]
	ld d, a
	jp AddVelocityToEntityCoords

GetCurrentPlaybackStatus:
	ld a, [wCurrentMusicPlaybackSlot]
	dec a
	ld l, a
	ld h, 0
	ld de, wPlaybackSlotActiveTable
	add hl, de
	ld a, [hl]
	ret

DefeatSoundPointers:
	dw DefeatSound0
	dw DefeatSound1
	dw DefeatSound2
	dw DefeatSound3

UpdatePlayerStatus:
	call UpdatePlayerLivesHUD
	ld hl, wSoundSuppressionTimer
	ld a, [hl]
	or a
	jr z, .updateInvincibility

	inc a
	and $3f
	ld [hl], a

.updateInvincibility:
	ld a, [wca2a]
	or a
	jr z, UpdatePlayerInvincibilityTimer

	ld [wPlayerInvincible], a
	jp AdvanceToNextCallback

UpdatePlayerInvincibilityTimer:
	ld hl, wPlayerInvincibilityTimer
	ld de, wPlayerDeathRequested
	ld a, [hl]
	or a
	jr nz, UpdateInvincibilityTimer

	dec hl
	ld a, [de]
	or a
	jr z, CheckPendingInvincibility

	ld [hl], a
	jp AdvanceToNextCallback

CheckPendingInvincibility:
	ld a, [hli]
	or a
	jp z, AdvanceToNextCallback

UpdateInvincibilityTimer:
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

.checkBit6:
	rlca
	jr nc, .checkBit5
	ld d, $03

.checkBit5:
	rlca
	jr nc, .checkBit4
	ld e, $fd

.checkBit4:
	rlca
	jr nc, .checkBit3
	ld e, $03

.checkBit3:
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

INCLUDE "home/stage_script.asm"

StageEventCallbackTable:
	dw RemoveCurrentCallback
	dw RequestNextStage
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
	ld de, FiringTimingTable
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

FiringTimingTable:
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
	ld de, UpdateSmokeAnimation
	jp SetCallbackAndDispatch


UpdateSmokeAnimation:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	xor $01
	ld [bc], a
	jr nz, ScheduleSmokeMovement

	inc bc
	ld a, [bc]
	add a
	ld e, a
	ld d, 0
	ld hl, SmokePuffAnimationTable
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

ScheduleSmokeMovement:
	ld de, ResumeSmokeMovement
	jp SetCallbackAndDispatch

ResumeSmokeMovement:
	ld de, UpdateSmokeMovement
	jp SetCallbackAndDispatch

SmokePuffAnimationTable:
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

TrySpawnEnemyProjectile:
	ld bc, EnemyProjectileEntityTemplate
	ld hl, wEnemyShotSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, SetEnemyProjectileDirection
	jp SetCallbackAndDispatch


SetEnemyProjectileDirection:
	push bc
	ld de, wEnemyShotSpawnY
	call GetDirectionToPlayer
	pop bc
	ld hl, $000e
	add hl, bc
	ld [hl], a
	xor a
	ld hl, wEnemyShotSpawnY
	ld [hli], a
	ld [hli], a
	ld de, ConfigureEnemyProjectileMovement
	jp SetCallbackAndDispatch


ConfigureEnemyProjectileMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, EnemyShotAlternateMovementTable
	ld a, [wEnableAltProjectileMovement]
	or a
	jr nz, SetProjectileVelocityAndStartUpdateCycle

	ld a, [wEnemyShotSpeedLevel]
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementIndexByPowerLevel
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementTablePointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a

ApplyEnemyMovementPair:
SetProjectileVelocityAndStartUpdateCycle:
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
	ld de, EnemyProjectileGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	or a
	jr z, SetUpdateProjectileStatusCallback

	ld de, UpdateProjectilePosition
	jp SetCallbackAndDispatch


SetUpdateProjectileStatusCallback:
	ld de, UpdateProjectileStatus
	jp SetCallbackAndDispatch


UpdateProjectilePosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	call CalculateYMovement
	ld a, e
	call CalculateXMovement
	ld hl, wCalculatedYMovement
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, UpdateProjectileStatus
	jp SetCallbackAndDispatch


UpdateProjectileStatus:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	call CheckEnemyCollisionWithPlayer
	ld de, UpdateProjectilePosition
	jp SetCallbackAndDispatch

FailedProjectileSpawn:
	ld hl, wEnemyFiringSequenceSpawnY
	xor a
	ld [hli], a
	ld [hl], a
	jp RemoveCurrentCallback


TrySpawnAlternateEnemyProjectile:
	ld bc, AlternateEnemyProjectileObjectTemplate
	ld hl, wEnemyShotSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	xor a
	ld hl, wEnemyShotSpawnY
	ld [hli], a
	ld [hli], a
	ld de, ConfigureAlternateEnemyProjectile
	jp SetCallbackAndDispatch


ConfigureAlternateEnemyProjectile:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, AlternateEnemyProjectileGraphics
	call SetEntityGraphicsPointer
	ld de, UpdateAlternateProjectilePosition
	jp SetCallbackAndDispatch


UpdateAlternateProjectilePosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $05
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, UpdateAlternateProjectileStatus
	jp SetCallbackAndDispatch


UpdateAlternateProjectileStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $98
	jp nc, FreeEntityAndRemoveCallback

	ld de, CheckAlternateProjectileCollision
	jp SetCallbackAndDispatch


CheckAlternateProjectileCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateAlternateProjectilePosition
	jp SetCallbackAndDispatch


UpdateEnemyFiringSequence:
	ld hl, wFiringCadenceCounter
	inc [hl]
	ld a, [hl]
	and $01
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, TrySpawnFiringSequenceProjectile
	call FindFreeCallbackSlot
	ld a, [wFiringPatternIndex]
	ld e, a
	ld d, 0
	ld hl, FiringSequenceSpawnCounts
	add hl, de
	ld b, [hl]
	ld hl, wFiringSpawnAttemptsCounter
	inc [hl]
	ld a, [hl]
	cp b
	jp nz, AdvanceToNextCallback

	xor a
	ld [wFiringSpawnAttemptsCounter], a
	jp RemoveCurrentCallback


TrySpawnFiringSequenceProjectile:
	ld bc, EnemyProjectileEntityTemplate
	ld hl, wEnemyFiringSequenceSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call TryInitializeEnemyProjectile
	jp c, FailedProjectileSpawn

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, GetFiringSequenceDirection
	jp SetCallbackAndDispatch


GetFiringSequenceDirection:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	push hl
	ld bc, wFiringPatternIndex
	ld a, [bc]
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, FiringSequenceDirectionTable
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
	ld de, GetFiringSequenceMovement
	jp SetCallbackAndDispatch

GetFiringSequenceMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wEnemyShotSpeedLevel]
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementIndexByPowerLevel
	add hl, de
	ld a, [hl]
	add a
	ld l, a
	ld h, 0
	ld de, EnemyShotMovementTablePointers
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	jp ApplyEnemyMovementPair


CheckAltProjectileMovementAndSetCallback:
	ld de, EnemyShotAdditionalAlternateMovementTable
	ld a, [wEnableAltProjectileMovement]
	or a
	jp nz, ApplyEnemyMovementPair

	ld de, EnemyShotAdditionalMovementTable
	jp ApplyEnemyMovementPair

EnemyProjectileEntityTemplate:
	db $11, $08, $04, $06, $02, $0a, $06
EnemyProjectileGraphics:
	db $0a, $00
AlternateEnemyProjectileObjectTemplate:
	db $11, $08, $04, $00, $00, $10, $08
AlternateEnemyProjectileGraphics:
	db $10, $00

EnemyShotMovementIndexByPowerLevel:
	db $00, $01, $01, $02, $02, $03, $03, $03

EnemyShotMovementTablePointers:
	dw EnemyShotMovementTable0
	dw EnemyShotMovementTable1
	dw EnemyShotMovementTable2
	dw EnemyShotMovementTable3
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4

FiringSequenceSpawnCounts:
	db $01, $02, $02, $03, $03, $04, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05
FiringSequenceDirectionTable:
	db $04, $04, $04, $04, $04, $04, $04, $04, $02, $06, $02, $06, $02, $06, $02, $06
	db $00, $04, $00, $04, $00, $04, $00, $04, $03, $04, $05, $03, $04, $05, $05, $07
	db $01, $03, $05, $07, $01, $03, $05, $07, $00, $02, $04, $06, $00, $02, $04, $06
	db $02, $03, $04, $05, $06, $04, $04, $04, $06, $07, $00, $01, $02, $03, $04, $05
	db $00, $01, $05, $09, $0a, $04, $04, $04, $02, $04, $05, $06, $08, $04, $04, $04
	db $01, $03, $05, $07, $09, $04, $04, $04, $03, $04, $05, $06, $07, $04, $04, $04
EnemyShotMovementTable0:
	db $dc, $00, $e7, $19, $00, $24, $19, $19, $24, $00, $19, $e7, $00, $dc, $e7, $e7
EnemyShotMovementTable1:
	db $d8, $00, $e4, $1c, $00, $28, $1c, $1c, $28, $00, $1c, $e4, $00, $d8, $e4, $e4
EnemyShotMovementTable2:
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de
EnemyShotMovementTable3:
	db $c8, $00, $d8, $28, $00, $38, $28, $28, $38, $00, $28, $d8, $00, $c8, $d8, $d8
EnemyShotMovementTable4:
	db $c0, $00, $d3, $2d, $00, $40, $2d, $2d, $40, $00, $2d, $d3, $00, $c0, $d3, $d3
	db $b0, $00, $c7, $39, $00, $50, $39, $39, $50, $00, $39, $c7, $00, $b0, $c7, $c7
EnemyShotAlternateMovementTable:
	db $a0, $00, $bc, $44, $00, $60, $44, $44, $60, $00, $44, $bc, $00, $a0, $bc, $bc
EnemyShotAdditionalMovementTable:
	db $00, $40, $2d, $2d, $3b, $18, $3e, $0c, $3f, $06, $40, $00, $3f, $fa, $3e, $f4
	db $3b, $e8, $2d, $d3, $00, $c0
EnemyShotAdditionalAlternateMovementTable:
	db $00, $60, $44, $44, $59, $25, $5d, $13, $5f, $09
	db $60, $00, $5f, $f7, $5d, $ed, $59, $db, $44, $bc, $00, $a0

INCLUDE "home/scroll_oam.asm"

ClampPlayerMovement:
	ld hl, wEntityTable + 1
; Check if player's y-coord is above minimum
	ld a, [hli]
	cp 21
	jr nc, ClampDownwardMovement
	res D_UP_F, b
	jr ClampRightwardMovement

ClampDownwardMovement:
	cp 133
	jr c, ClampRightwardMovement
	res D_DOWN_F, b

ClampRightwardMovement:
; Check if player's x-coord is below maximum
	ld a, [hl]
	cp 148
	jr c, ClampLeftwardMovement
	res D_RIGHT_F, b
	jr FinishMovementClamp

ClampLeftwardMovement:
	cp 13
	jr nc, FinishMovementClamp
	res D_LEFT_F, b
FinishMovementClamp:
	ld hl, wPlayerInput
	ld a, [hl]
	and BUTTONS
	or b
	ld [hl], a
	ret

StartPlayerDeathSequence:
	ld hl, PlayerDeathSound
	ld a, $01
	call SetupAudioPlayback
	xor a
	ld [wPlayerShotCooldown], a
	ld de, InitializePlayerDeathSmoke
	jp SetCallbackAndDispatch

InitializePlayerDeathSmoke:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld b, [hl]
	ld a, $c0
	ld [hli], a
	ld c, [hl]
	ld hl, wSmokeSpawnY
	ld [hl], b
	inc hl
	ld [hl], c
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot
	ld de, WaitAndConfigurePlayerRespawn
	jp SetCallbackAndDispatch

WaitAndConfigurePlayerRespawn:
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
	ld bc, PlayerInitTemplate
	call ResetEntityAttributes
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer

	ld a, [wWeaponPowerLevel]
	ld l, a
	ld h, 0
	ld de, WeaponPowerAfterDeathTable
	add hl, de
	ld a, [hl]
	ld [wWeaponPowerLevel], a
	ld [wEnemyShotSpeedLevel], a

	ld a, [wPlayerLives]
	or a
	jr z, .startGameOver

	call DecrementPlayerLives
	ld de, MovePlayerBackToStage
	jp SetCallbackAndDispatch

.startGameOver:
	ld de, StartGameOverSequence
	jp SetCallbackAndDispatch

MovePlayerBackToStage:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $60
	jp c, FinishPlayerDeathSequence

	ld de, $ff00
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

FinishPlayerDeathSequence:
	xor a
	ld [wPlayerDeathRequested], a
	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch

PlayerDirectionLookupTable:
	db $ff, $02, $06, $ff
	db $00, $01, $07, $ff
	db $04, $03, $05, $ff
	db $ff, $ff, $ff, $ff

WeaponPowerAfterDeathTable:
	db $00, $00, $00

	db $01

	db $01, $03

	inc bc
	inc bc

PlayerInitTemplate:
	db $12, $08, $08, $02, $02, $0e, $0e
PlayerSpriteData:
	db $02, $00, $02, $20
PlayerBlinkSpriteData:
	db $00, $00, $00, $00

PlayerMovementTable:
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de

InitPlayerEntity:
	ld bc, PlayerInitTemplate
	ld de, $603a
	xor a
	call TryInitializeEntityAtIndex
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld d, [hl]
	ld e, a
	xor a
	ld [de], a
	ld de, WaitForStageReady
	jp SetCallbackAndDispatch

PlayerMovementCallback:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wJoypadHeld]
	ld [wPlayerInput], a
	and D_PAD
	jp z, SchedulePlayerStateUpdate

	push bc
	ld b, a
	call ClampPlayerMovement
	swap a
	and $0f
	ld l, a
	ld h, 0
	ld de, PlayerDirectionLookupTable
	add hl, de
	ld a, [hl]
	ld [wPlayerDirectionIndex], a
	pop bc
	cp $ff
	jr z, SchedulePlayerStateUpdate

	add a
	ld e, a
	ld d, 0
	ld hl, PlayerMovementTable
	add hl, de
	ld a, [hli]
	push hl
	call CalculateYMovement

	pop hl
	ld a, [hl]
	call CalculateXMovement

	ld hl, wPlayerDirectionIndex
	call ScrollBackgroundHorizontal

	ld hl, wCalculatedYMovement
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords

SchedulePlayerStateUpdate:
	ld de, UpdatePlayerState
	jp SetCallbackAndDispatch

UpdatePlayerState:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, [wStageTransitionActive]
	or a
	jr nz, StartMovePlayerToNextStage

	ld a, [wPlayerInvincible]
	or a
	jr nz, HandlePlayerActionInput

	ld a, [wPlayerDeathRequested]
	or a
	jp nz, StartPlayerDeathSequence

HandlePlayerActionInput:
	ld bc, wPlayerInput
	ld a, [bc]
	and START
	ld [wPauseRequested], a
	ld hl, wPlayerShotCooldown
	ld a, [bc]
	and $03
	jr z, SetPlayerSpriteGraphics

	ld a, [hl]
	or a
	jr nz, SetPlayerSpriteGraphics

	inc a
	ld [hl], a

SetPlayerSpriteGraphics:
	ld a, [wPlayerInvincible]
	or a
	jr z, SetNormalPlayerSpriteGraphics

	ld hl, wcfa3
	ld a, [hl]
	xor $01
	ld [hl], a
	jr nz, SetNormalPlayerSpriteGraphics

	ld a, [wPauseRequested]
	or a
	jr nz, SetNormalPlayerSpriteGraphics

	ld de, PlayerBlinkSpriteData
	call SetEntityGraphicsPointer
	jr SetPlayerMovementCallback

SetNormalPlayerSpriteGraphics:
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer

SetPlayerMovementCallback:
	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch

StartMovePlayerToNextStage:
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, PlayStageTransitionAudio
	jp SetCallbackAndDispatch

PlayStageTransitionAudio:
	ld a, [wCurrentStage]
	cp $06
	jr z, .startMoveToExit

	ld hl, StageTransitionMusic
	ld a, $01
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a

.startMoveToExit:
	ld de, MoveToExitPosition
	jp SetCallbackAndDispatch


MoveToExitPosition:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0000
	inc hl
	ld a, [hli]
	cp $80
	jr z, .checkXPos

	ld d, $08
	jr c, .checkXPos

	ld d, $f8

.checkXPos:
	ld a, [hl]
	cp $28
	jr z, .checkFinalPos

	ld e, $08
	jr c, .checkFinalPos

	ld e, $f8

.checkFinalPos:
	ld a, d
	or e
	jr z, .positionReached

	call MoveEntityWithFractionalVelocity
	jp AdvanceToNextCallback


.positionReached:
	ld a, $01
	ld [wPlayerExitPositionReached], a
	ld de, WaitForPlayerExitPermission
	jp SetCallbackAndDispatch


WaitForPlayerExitPermission:
	ld a, [wPlayerExitAllowed]
	or a
	jp z, AdvanceToNextCallback

	ld a, [bc]
	ld hl, $000f
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld [wPlayerInvincible], a
	ld de, UpdatePlayerStageExitMovement
	jp SetCallbackAndDispatch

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

CheckCurrentEntityForCollision:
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
	call CheckPointInHitbox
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
	jp nz, CheckCurrentEntityForCollision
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
	jr z, QueuePlayerShot

	inc bc
	ld a, [bc]
	or a
	jr z, QueuePlayerShot

	inc bc
	ld a, [bc]
	or a
	jr z, QueuePlayerShot
	jr ScheduleShotRequestCallback

QueuePlayerShot:
	ld a, [wWeaponPowerLevel]
	inc a
	ld [bc], a
	ld a, [wSoundSuppressionTimer]
	or a
	call z, ChoosePlayerFiringSound

ScheduleShotRequestCallback:
	ld de, HandleShotRequest
	jp SetCallbackAndDispatch

ChoosePlayerFiringSound:
	ld hl, PlayerFiringSound
	ld a, [wWeaponPowerLevel]
	cp 5
	jr nz, PlayPlayerFiringSound

	ld hl, MaxPowerFiringSound
PlayPlayerFiringSound:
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

	ld de, ConfigurePlayerShot
	jp SetCallbackAndDispatch


ConfigurePlayerShot:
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
	ld de, CheckPlayerShotCollision
	jp SetCallbackAndDispatch

.deactivateShot:
	ld de, DeactivatePlayerShot
	jp SetCallbackAndDispatch


CheckPlayerShotCollision:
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
	jr nz, .deactivateShot

	call CheckWideShotCollisionRight
	jr z, .setUpdatePositionCallback

	jr .deactivateShot

.narrowShot:
	call CheckNarrowShotCollision
	or a
	jr z, .setUpdatePositionCallback

.deactivateShot:
	ld de, DeactivatePlayerShot
	jp SetCallbackAndDispatch


.setUpdatePositionCallback:
	ld de, UpdateShotPosition
	jp SetCallbackAndDispatch


DeactivatePlayerShot:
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


InitializeProtodroid:
	ld bc, ProtodroidInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureProtodroid
	jp SetCallbackAndDispatch


ConfigureProtodroid:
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

	ld de, TryFireScriptedEnemyShot
	jp SetCallbackAndDispatch


TryFireScriptedEnemyShot:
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
	ld bc, CruiserInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureCruiser
	jp SetCallbackAndDispatch


ConfigureCruiser:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, CruiserMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, CruiserGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


CruiserMovementScriptTable:
	db $4f, $35, $61, $35
CruiserInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
CruiserGraphics:
	db $30, $00, $30, $20

InitializeRotomech:
	ld bc, RotomechInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureRotomech
	jp SetCallbackAndDispatch


ConfigureRotomech:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, RotomechMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, RotomechGraphicsFrame0
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, SetRotomechMovementCallback

	ld de, UpdateRotomechState
	jp SetCallbackAndDispatch


SetRotomechMovementCallback:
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

	ld de, TryFireRotomechShot
	jp SetCallbackAndDispatch


TryFireRotomechShot:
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
	ld de, BatwingMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, BatwingGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


BatwingMovementScriptTable:
	db $8b, $35

	sub l
	dec [hl]

BatwingInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
BatwingGraphics:
	db $42, $00, $42, $20

InitializePincher:
	ld bc, PincherInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigurePincher
	jp SetCallbackAndDispatch


ConfigurePincher:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, PincherMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, PincherGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


PincherMovementScriptTable:
	db $9f, $35, $c3, $35
PincherInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
PincherGraphics:
	db $38, $00, $38, $20

	ld bc, ZigzagInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureZigzag
	jp SetCallbackAndDispatch


ConfigureZigzag:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, ZigzagMovementTable
	call InitializeMovementScriptFromTable
	ld de, ZigzagGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


ZigzagMovementTable:
	db $e7, $35, $e9, $35
ZigzagInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $01
ZigzagGraphics:
	db $4a, $00, $4a, $20

	ld bc, BlazerInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureBlazer
	jp SetCallbackAndDispatch


ConfigureBlazer:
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

	ld de, ConfigureArrowhead
	jp SetCallbackAndDispatch


ConfigureArrowhead:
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

	ld de, TryFireArrowheadShot
	jp SetCallbackAndDispatch


TryFireArrowheadShot:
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

	ld de, TryFireAlternateShot
	jp SetCallbackAndDispatch


TryFireAlternateShot:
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

	ld de, ConfigureHarrier
	jp SetCallbackAndDispatch


ConfigureHarrier:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, HarrierGraphics
	call SetEntityGraphicsPointer
	ld a, [wCallbackIndex]
	and $01
	jr z, SetUpdateHarrierMovementCallback

	ld de, CheckHarrierCollision
	jp SetCallbackAndDispatch


SetUpdateHarrierMovementCallback:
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
	jr nc, SetUpdateHarrierStatusCallback

	inc de
	inc hl
	ld a, [de]
	cp [hl]
	jr c, ActivateHarrierHorizontalMovement

	xor a

ActivateHarrierHorizontalMovement:
	ld hl, $000f
	add hl, bc
	inc [hl]
	ld hl, $0011
	add hl, bc
	ld [hl], a

SetUpdateHarrierStatusCallback:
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

InitializePowerUpContainer:
	ld bc, PowerUpContainerInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigurePowerUpContainer
	jp SetCallbackAndDispatch


ConfigurePowerUpContainer:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, PowerUpContainerGraphics
	call SetEntityGraphicsPointer
	ld de, UpdatePowerUpContainerMovement
	jp SetCallbackAndDispatch


UpdatePowerUpContainerMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld d, $02
	ld e, $00
	call AddVelocityToEntityCoords
	ld de, UpdatePowerUpContainerStatus
	jp SetCallbackAndDispatch


UpdatePowerUpContainerStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hli]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld de, $0b
	add hl, de
	ld a, [hl]
	or a
	jr nz, SchedulePowerUpContainerHit

	ld de, CheckPowerUpContainerCollision
	jp SetCallbackAndDispatch

SchedulePowerUpContainerHit:
	ld de, HandlePowerUpContainerHit
	jp SetCallbackAndDispatch


CheckPowerUpContainerCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdatePowerUpContainerMovement
	jp SetCallbackAndDispatch


HandlePowerUpContainerHit:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld de, wSmokeSpawnY
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a
	ld de, $03
	add hl, de
	inc [hl]
	ld de, InitializeSmokeEntity
	call FindFreeCallbackSlot

	ld a, $22
	call AddPlayerScore

	ld hl, DefeatSound0
	ld a, $01
	call SetupAudioPlayback

	ld de, PowerUpContainerHiddenGraphics
	call SetEntityGraphicsPointer

	ld de, InitializePowerUpReveal
	jp SetCallbackAndDispatch

InitializePowerUpReveal:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000e
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld de, PowerUpContainerHiddenGraphics
	call SetEntityGraphicsPointer
	ld de, CheckPowerUpCollection
	jp SetCallbackAndDispatch

CheckPowerUpCollection:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, wEntityTable + 6
	ld de, wCollisionPointY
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
	call CheckPointInHitbox
	ld a, c
	or a
	jr nz, SchedulePowerUpAward

	ld de, UpdatePowerUpStatus
	jp SetCallbackAndDispatch

SchedulePowerUpAward:
	ld de, AwardPowerUp
	jp SetCallbackAndDispatch


UpdatePowerUpStatus:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $a0
	jp nc, FreeEntityAndRemoveCallback

	ld hl, $000e
	add hl, bc
	ld a, [hli]
	or a
	jr nz, SchedulePowerUpMovementAndAnimation

	inc [hl]
	ld a, [hl]
	and $03
	jr nz, SchedulePowerUpMovementAndAnimation

	dec hl
	inc [hl]
	ld de, PowerUpGraphicsFrame0
	call SetEntityGraphicsPointer

SchedulePowerUpMovementAndAnimation:
	ld de, UpdatePowerUpMovementAndAnimation
	jp SetCallbackAndDispatch


UpdatePowerUpMovementAndAnimation:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $08
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	ld hl, $001e
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, SetPowerUpGraphicsFrame0

	cp $08
	jr nz, SchedulePowerUpCollection

	ld de, PowerUpGraphicsFrame1
	call SetEntityGraphicsPointer
	jr SchedulePowerUpCollection

SetPowerUpGraphicsFrame0:
	ld de, PowerUpGraphicsFrame0
	call SetEntityGraphicsPointer

SchedulePowerUpCollection:
	ld de, CheckPowerUpCollection
	jp SetCallbackAndDispatch

AwardPowerUp:
	ld a, $22
	call AddPlayerScore
	ld hl, PowerUpAwardSound
	ld a, $01
	call SetupAudioPlayback
	ld [wSoundSuppressionTimer], a
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0013
	add hl, bc
	ld bc, wWeaponPowerLevel
	ld a, [bc]
	cp $05
	jr z, AwardMaxPowerBonus

	inc a
	ld [bc], a
	ld [wEnemyShotSpeedLevel], a
	jp FreeEntityAndRemoveCallback


AwardMaxPowerBonus:
	ld a, $82
	call AddPlayerScore
	jp FreeEntityAndRemoveCallback


Func_1f79:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $06
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback


PowerUpContainerInitTemplate:
	db $12, $08, $08, $00, $fe, $10, $12, $00
PowerUpContainerGraphics:
	db $3e, $00, $3e, $20
PowerUpContainerHiddenGraphics:
	db $00, $00, $00, $00
PowerUpGraphicsFrame0:
	db $04, $00, $06, $00
PowerUpGraphicsFrame1:
	db $16, $00, $18, $00

	ld bc, AnthropInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureAnthrop
	jp SetCallbackAndDispatch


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

	ld de, TryFireAnthropMissile
	jp SetCallbackAndDispatch


TryFireAnthropMissile:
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

	ld de, ConfigureTerraCannon
	jp SetCallbackAndDispatch


ConfigureTerraCannon:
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
	ld de, TryFireTerraCannonShot
	jp SetCallbackAndDispatch

TryFireTerraCannonShot:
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
	ld de, OctopodMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, OctopodGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


OctopodMovementScriptTable:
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

	ld bc, SkimbotInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureSkimbot
	jp SetCallbackAndDispatch


ConfigureSkimbot:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, SkimbotMovementScript
	call InitializeMovementScript
	ld de, SkimbotGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


SkimbotInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
SkimbotGraphics:
	dw $0054
	dw $2054

	ld bc, TwerkInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureTwerk
	jp SetCallbackAndDispatch


ConfigureTwerk:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, TwerkMovementScript
	call InitializeMovementScript
	ld de, TwerkGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


TwerkInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
TwerkGraphics:
	dw $0040
	dw $2040

InitializeScarab:
	ld bc, ScarabInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureScarab
	jp SetCallbackAndDispatch


ConfigureScarab:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, ScarabMovementScriptTable
	call InitializeMovementScriptFromTable
	ld de, ScarabGraphics
	jp SetEnemyGraphicsAndStartUpdateCycle


ScarabMovementScriptTable:
	dw ScarabMovementScriptA
	dw ScarabMovementScriptB
ScarabInitTemplate:
	dw $0812
	dw $0008
	dw $10fe
	dw $0112
ScarabGraphics:
	dw $004c
	dw $204c

InitializeMack:

	ld bc, MackInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureMack
	jp SetCallbackAndDispatch


ConfigureMack:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, MackMovementScript
	call InitializeMovementScript
	ld de, MackGraphics
	call SetEntityGraphicsPointer
	jp Func_1cd6


MackInitTemplate:
	dw $1022
	dw $0008
	dw $20fe
	dw $0412
MackGraphics:
	dw $004e
	dw $204e
	dw $0062
	dw $2062

	ld bc, VexorInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureVexor
	jp SetCallbackAndDispatch


ConfigureVexor:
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

	ld de, TryFireVexorShot
	jp SetCallbackAndDispatch


TryFireVexorShot:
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
	ld de, WarhawkMovementScriptTable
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


WarhawkMovementScriptTable:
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
	ld de, InitializeAnthropMissile
	call FindFreeCallbackSlot
	ret


InitializeAnthropMissile:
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
	ld de, ConfigureAnthropMissile
	jp SetCallbackAndDispatch


ConfigureAnthropMissile:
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

jr_22d2:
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

	ld de, CheckAnthropMissileOutOfBounds
	jp SetCallbackAndDispatch


CheckAnthropMissileOutOfBounds:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	ld de, TryFireAnthropMissileShot
	jp SetCallbackAndDispatch


TryFireAnthropMissileShot:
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

InitializeStageFourBoss:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10
.clearStateBytes:
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld de, InitializeStageFourBossCenter
	call FindFreeCallbackSlot
	ld b, $02

.verticalInitCallbacks:
	push bc
	ld de, InitializeStageFourBossVerticalPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .verticalInitCallbacks

	ld b, $02

.horizontalInitCallbacks:
	push bc
	ld de, InitializeStageFourBossHorizontalPart
	call FindFreeCallbackSlot
	pop bc
	dec b
	jr nz, .horizontalInitCallbacks

	ld de, WaitForBossFiringStart
	jp SetCallbackAndDispatch


InitializeStageFourBossCenter:
	ld bc, StageFourBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	jr RegisterStageFourBossPart

InitializeStageFourBossVerticalPart:
	ld bc, StageFourBossVerticalInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	jr RegisterStageFourBossPart

InitializeStageFourBossHorizontalPart:
	ld bc, StageFourBossHorizontalInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

RegisterStageFourBossPart:
	call AssignBossPartIndex
	ld de, ConfigureStageFourBoss
	jp SetCallbackAndDispatch


ConfigureStageFourBoss:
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

.applyTemplate:
	call ResetEntityAttributes
	ld de, CheckStageFourBossPartAndSetupCallback
	jp SetCallbackAndDispatch


CheckStageFourBossPartAndSetupCallback:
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

.setPartCallback:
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
	ld de, CheckForStageFourBossHit
	jp SetCallbackAndDispatch


CheckForStageFourBossHit:
	call CheckForNewEnemyDamage
	or a
	jr z, .setStatusCallback

	ld [wScreenShakeRequested], a

.setStatusCallback:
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
	dw $6014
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

InitBossB:
	ldh [$ffaf], a
	ld hl, wNextBossPartIndex
	ld b, $10

InitializeStageFiveBoss.clearStateBytes:
	ld [hli], a
	dec b
	jr nz, InitializeStageFiveBoss.clearStateBytes

	ld de, InitializeStageFiveBossCenter
	call FindFreeCallbackSlot
	ld de, WaitForBossFiringStart
	call FindFreeCallbackSlot
	ld de, WaitForBossAlternateFiringStart
	jp SetCallbackAndDispatch


InitializeStageFiveBossCenter:
	ld bc, StageFiveBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	call AssignBossPartIndex
	ld de, ConfigureStageFiveBossCenter
	jp SetCallbackAndDispatch


ConfigureStageFiveBossCenter:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0f78
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld bc, StageFiveBossCenterInitTemplate
	call ResetEntityAttributes
	ld de, HandleStageFiveBossActivation
	jp SetCallbackAndDispatch


HandleStageFiveBossActivation:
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
	ld de, CheckStageFiveBossCollision
	jp SetCallbackAndDispatch


CheckStageFiveBossCollision:
	call CheckPlayerCenterInEnemyHitbox
	ld de, CheckForStageFiveBossHit
	jp SetCallbackAndDispatch


CheckForStageFiveBossHit:
	call CheckForNewEnemyDamage
	or a
	jr z, .checkPlayerAboveBossBoundary

	ld [wScreenShakeRequested], a

.checkPlayerAboveBossBoundary:
	ld hl, wEntityTable + 1
	ld a, [hl]
	cp $34
	jr nc, .setStatusCallback

	ld a, 1
	ld [wPlayerDeathRequested], a

.setStatusCallback:
	ld de, UpdateStageFiveBossStatus
	jp SetCallbackAndDispatch

StageFiveBossCenterInitTemplate:
	dw $0812
	dw $0008
	dw $1000
	dw $7010

InitializeFinalBoss:
	xor a
	ld hl, wNextBossPartIndex
	ld b, $10
.clearStateBytes
	ld [hli], a
	dec b
	jr nz, .clearStateBytes

	ld [wBossFiringSequenceIndex], a
	ld de, InitializeFinalBossCenter
	call FindFreeCallbackSlot
	ld de, WaitForFinalBossFiringStart
	call FindFreeCallbackSlot
	jp RemoveCurrentCallback

InitializeFinalBossCenter:
	ld bc, FinalBossCenterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	call AssignBossPartIndex
	ld de, ConfigureFinalBossCenter
	jp SetCallbackAndDispatch

ConfigureFinalBossCenter:
	ld a, [bc]
	call GetEntityStructPointer
	xor a
	ld hl, $0fa0
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld bc, FinalBossCenterInitTemplate
	call ResetEntityAttributes
	ld de, HandleFinalBossActivation
	jp SetCallbackAndDispatch


HandleFinalBossActivation:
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
	jr c, HandleFinalBossDefeat

	ld de, $0000
	call AddVelocityToEntityCoords
	ld de, CheckFinalBossCollision
	jp SetCallbackAndDispatch

HandleFinalBossDefeat:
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


CheckFinalBossCollision:
	push bc
	call CheckPlayerCenterInEnemyHitbox
	pop bc
	call CheckForNewEnemyDamage
	or a
	jr z, .tryShot

	ld [wScreenShakeRequested], a

.tryShot:
	ld de, TryFireFinalBossSpread
	jp SetCallbackAndDispatch


TryFireFinalBossSpread:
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

.setStatusCallback:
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


UpdateUltraCrusherShotTimer::
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld a, [bc]
	ld hl, $0004
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	jp nz, AdvanceToNextCallback

	ld [hl], a
	ld de, TryFireUltraCrusherLaser
	jp SetCallbackAndDispatch


TryFireUltraCrusherLaser:
	ld a, [wBossFiringSequenceIndex]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	add $10
	ld b, a
	ld de, wEntityTable + 2
	ld a, [de]
	add $10
	cp b
	jr c, .setFireCallback

	ld a, [de]
	sub $10
	cp b
	jr nc, .setFireCallback

	ld c, $18
	ld a, [de]
	add $04
	cp b
	jr nc, .trySpawnShot

	ld c, $00

.trySpawnShot:
	ld b, $10
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFireCallback

	call StoreOffsetEntityPosition
	ld de, TrySpawnAlternateEnemyProjectile
	call FindFreeCallbackSlot

.setFireCallback:
	ld de, UpdateUltraCrusherShotTimer
	jp SetCallbackAndDispatch


TryFireDestructorOrb:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld hl, $0002
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $0f
	ld [hl], a
	jp nz, AdvanceToNextCallback

	ld de, InitializeDestructorOrb
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


InitializeDestructorOrb:
	ld bc, DestructorOrbInitTemplate
	xor a
	ld d, a
	ld e, a
	ld [wInitialObjCollisionFlag], a
	call FindFreeEntitySlot
	jp c, RemoveCurrentCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wAllocatedEntityIndex]
	ld [hl], a
	ld de, ConfigureDestructorOrb
	jp SetCallbackAndDispatch


ConfigureDestructorOrb:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0004
	add hl, bc
	ld a, [wNextDestructorOrbDirection]
	ld [hl], a
	inc a
	and $03
	ld [wNextDestructorOrbDirection], a
	ld a, [hli]
	ld b, h
	ld c, l
	add a
	ld l, a
	ld h, 0
	ld de, DestructorOrbMovementTable
	add hl, de
	ld a, [hli]
	ld [bc], a
	inc bc
	ld a, [hl]
	ld [bc], a
	ld hl, wEnemyFiringSequenceSpawnY
	ld a, [hli]
	ld e, [hl]
	ld d, a
	ld bc, DestructorOrbInitTemplate
	call ResetEntityAttributes
	ld de, DestructorOrbGraphics
	call SetEntityGraphicsPointer
	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0d
	add hl, de
	xor a
	ld [hl], a
	ld de, UpdateDestructorOrbMovement
	jp SetCallbackAndDispatch


UpdateDestructorOrbMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0005
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call AddVelocityToEntityCoords
	ld de, UpdateDestructorOrbStatus
	jp SetCallbackAndDispatch


UpdateDestructorOrbStatus:
	call CheckEntityOutOfBounds
	or a
	jp nz, FreeEntityAndRemoveCallback

	ld hl, wEntityStructPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, $0c
	add hl, de
	ld d, $12
	ld a, [hli]
	cp [hl]
	jp c, HandleEnemyDefeat

	ld de, CheckDestructorOrbCollision
	jp SetCallbackAndDispatch


CheckDestructorOrbCollision:
	call CheckEnemyCollisionWithPlayer
	ld de, UpdateDestructorOrbMovement
	jp SetCallbackAndDispatch

DestructorOrbMovementTable:
	db $fc, $fc, $04, $fc, $04, $04, $fc, $04
DestructorOrbInitTemplate:
	db $12, $08, $08, $00, $00, $10, $10, $01
DestructorOrbGraphics:
	db $7a, $00, $7a, $20

WaitForBossFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld de, UpdateBossFiringTimer
	jp SetCallbackAndDispatch


UpdateBossFiringTimer:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $07
	jr z, .firingTimerComplete

	ld de, CheckBossFiringActive
	jp SetCallbackAndDispatch


.firingTimerComplete:
	xor a
	ld b, a
	ld a, [wCurrentStage]
	cp $05
	jr z, .updateTimer

	ld b, $03

.updateTimer:
	ld a, b
	ld [hl], a
	ld de, TryFireBossShot
	jp SetCallbackAndDispatch


TryFireBossShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringActiveCallback

	ld de, BossFiringPositionSequence
	ld bc, $0f58
	ld a, [wCurrentStage]
	cp $05
	jr nz, .scheduleProjectile

	ld bc, $0f80

.scheduleProjectile:
	call PrepareBossProjectileSpawn
	ld de, TrySpawnEnemyProjectile
	call FindFreeCallbackSlot

.setFiringActiveCallback:
	ld de, CheckBossFiringActive
	jp SetCallbackAndDispatch


CheckBossFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateBossFiringTimer
	jp SetCallbackAndDispatch


PrepareBossProjectileSpawn:
	ld hl, wBossFiringSequenceIndex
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
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld hl, wEnemyShotSpawnY
	ld a, d
	ld [hli], a
	ld [hl], e
	inc hl
	ld a, [wcacc]
	ld [hl], a
	xor $01
	ld [wcacc], a
	ret


BossFiringPositionSequence:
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
WaitForBossAlternateFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wBossAlternateFiringPositionCounter], a
	ld de, UpdateBossAlternateFiringTimer
	jp SetCallbackAndDispatch


UpdateBossAlternateFiringTimer:
	ld hl, $0016
	add hl, bc
	inc [hl]
	ld a, [hl]
	cp $0d
	jr z, .firingTimerComplete

	ld de, CheckBossAlternateFiringActive
	jp SetCallbackAndDispatch


.firingTimerComplete:
	xor a
	ld [hl], a
	ld de, TryFireBossAlternateShot
	jp SetCallbackAndDispatch


TryFireBossAlternateShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringActiveCallback

	ld hl, wBossAlternateFiringPositionCounter
	ld a, [hl]
	and $03
	inc [hl]
	ld de, BossAlternateShotCoordinateIndices
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hl]
	and $03
	ld hl, $0f7a
	call ApplyHorizontalScrollOffsetToCoordinatePair
	ld hl, wEnemyShotSpawnY
	ld a, d
	ld [hli], a
	ld [hl], e
	ld de, TrySpawnAlternateEnemyProjectile
	call FindFreeCallbackSlot

.setFiringActiveCallback:
	ld de, CheckBossAlternateFiringActive
	jp SetCallbackAndDispatch


CheckBossAlternateFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateBossAlternateFiringTimer
	jp SetCallbackAndDispatch


BossAlternateShotCoordinateIndices:
	ld bc, $0102
	nop
WaitForFinalBossFiringStart:
	ld a, [wBossActive]
	or a
	jp z, AdvanceToNextCallback

	ld hl, $0016
	add hl, bc
	xor a
	ld [hl], a
	ld [wBossFiringSequenceIndex], a
	ld de, UpdateFinalBossFiringTimer
	jp SetCallbackAndDispatch


UpdateFinalBossFiringTimer:
	ld hl, $0016
	add hl, bc
	ld a, [hl]
	inc a
	and $0f
	ld [hl], a
	jr z, .tryShot

	ld de, CheckFinalBossFiringActive
	jp SetCallbackAndDispatch


.tryShot:
	ld de, TryFireFinalBossAimedShot
	jp SetCallbackAndDispatch


TryFireFinalBossAimedShot:
	ld de, wEnemyShotSpawnY
	ld a, [de]
	or a
	jr nz, .setFiringCallback

	ld de, FinalBossFiringPositionSequence
	ld bc, $0fa2
	call PrepareBossProjectileSpawn
	ld de, TrySpawnEnemyProjectile
	call FindFreeCallbackSlot

.setFiringCallback:
	ld de, CheckFinalBossFiringActive
	jp SetCallbackAndDispatch


CheckFinalBossFiringActive:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld de, UpdateFinalBossFiringTimer
	jp SetCallbackAndDispatch


FinalBossFiringPositionSequence:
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
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, MovePlayerUp
	jp SetCallbackAndDispatch


MovePlayerUp:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $f800
	call MoveEntityWithFractionalVelocity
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
	ld de, MovePlayerDownLeft
	jp SetCallbackAndDispatch


MovePlayerDownLeft:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $08f8
	call MoveEntityWithFractionalVelocity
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
	ld de, UpdatePlayerStageExitMovement
	jp SetCallbackAndDispatch


UpdatePlayerStageExitMovement:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $000f
	add hl, bc
	ld a, [hl]
	xor $01
	ld [hli], a
	jr nz, .movePlayer

	dec [hl]

.movePlayer:
	ld a, [hl]
	call CalculateYMovement
	ld hl, wCalculatedYMovement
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
	ld hl, wPlayerTransitionComplete
	ld [hli], a
	ld [hl], a
	ld a, [wCurrentStage]
	cp $06
	jr z, .stageSevenNext

.setWaitForStageReady:
	ld de, WaitForStageReady
	jp SetCallbackAndDispatch

.stageSevenNext:
	ld a, [wSecondStageEventParamMask]
	cp $0f
	jr nz, .setWaitForStageReady

	ld de, WaitForMotherAtenaSetup
	jp SetCallbackAndDispatch

WaitForStageReady:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, ConfigurePlayerForNextStage
	jp SetCallbackAndDispatch


ConfigurePlayerForNextStage:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, PlayerInitTemplate
	ld de, $a050
	call ResetEntityAttributes
	ld de, PlayerSpriteData
	call SetEntityGraphicsPointer
	ld de, MovePlayerToStageStartPosition
	jp SetCallbackAndDispatch


MovePlayerToStageStartPosition:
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

	ld de, PlayerMovementCallback
	jp SetCallbackAndDispatch


WaitForMotherAtenaSetup:
	ld a, [wMotherAtenaSetup]
	or a
	jp z, AdvanceToNextCallback

	ld de, ConfigurePlayerStage8
	jp SetCallbackAndDispatch


ConfigurePlayerStage8:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $0f
	add hl, de
	xor a
	ld [hl], a
	ld bc, PlayerInitTemplate
	ld de, $3c98
	call ResetEntityAttributes
	ld de, Stage8PlayerGraphics
	call SetEntityGraphicsPointer
	ld de, WaitForStage8Ready
	jp SetCallbackAndDispatch


WaitForStage8Ready:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld de, WaitForStage8LeftScroll
	jp SetCallbackAndDispatch


WaitForStage8LeftScroll:
	ldh a, [rSCX]
	cp $11
	jp nc, AdvanceToNextCallback

	ld de, MovePlayerShipsStage8Left
	jp SetCallbackAndDispatch


MovePlayerShipsStage8Left:
	ld a, [bc]
	call GetEntityStructPointer
	ld a, $f8
	call CalculateXMovement
	ld a, [wCalculatedXMovement]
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

	ld de, WaitAndClearCreditIndex
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

InitializeStageAnnouncement:
	ld bc, StageAnnouncementEntityTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureStageAnnouncement
	jp SetCallbackAndDispatch


ConfigureStageAnnouncement:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, StageAnnouncementEntityTemplate
	ld de, InitializeMotherAtenaBow
	call ResetEntityAttributes
	ld a, [wCurrentStage]
	dec a
	add a
	ld l, a
	ld h, 0
	ld de, StageAnnouncementGraphicsTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	ld de, WaitForStageAnnouncementDismissal
	jp SetCallbackAndDispatch

WaitForStageAnnouncementDismissal:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld [wStageReady], a
	jp FreeEntityAndRemoveCallback

StageAnnouncementEntityTemplate:
	db $27, $08, $08, $00, $00, $10, $10, $01

StageAnnouncementGraphicsTable:
	dw Stage1AnnouncementGraphics
	dw Stage2AnnouncementGraphics
	dw Stage3AnnouncementGraphics
	dw Stage4AnnouncementGraphics
	dw Stage5AnnouncementGraphics
	dw Stage6AnnouncementGraphics

Stage1AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a2, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage2AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a4, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage3AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a6, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage4AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a8, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage5AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $aa, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00

Stage6AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $ac, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00
Stage8PlayerGraphics:
	db $02, $00, $04, $00

SetupStageTransition::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc [hl]
	ld a, [hl]
	cp $40
	jp c, AdvanceToNextCallback

	ld a, $01
	ld [wStageTransitionActive], a
	ld bc, NextStageObjInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	ld a, [wWeaponPowerLevel]
	ld [wEnemyShotSpeedLevel], a
	ld de, ConfigureNextStageObj
	jp SetCallbackAndDispatch


ConfigureNextStageObj:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, NextStageObjInitTemplate
	ld de, InitializeMotherAtenaBow
	call ResetEntityAttributes
	ld de, NextStageObjGraphics
	call SetEntityGraphicsPointer
	ld de, WaitForStageTransition
	jp SetCallbackAndDispatch


WaitForStageTransition:
	ld a, [wPlayerExitPositionReached]
	or a
	jp z, AdvanceToNextCallback

	call GetCurrentPlaybackStatus
	or a
	jp nz, AdvanceToNextCallback

	inc a
	ld [wPlayerExitAllowed], a
	ld de, WaitAndSetRequestNextStageCallback
	jp SetCallbackAndDispatch


WaitAndSetRequestNextStageCallback:
	ld a, [wPlayerTransitionComplete]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld de, RequestNextStage
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

NextStageObjInitTemplate:
	db $25, $08, $08, $00, $00, $10, $10, $01
NextStageObjGraphics:
	db $ce, $00, $bc, $00, $e2, $00, $da, $00
	db $00, $00, $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00

NextStageWideGraphics:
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

StartGameOverSequence:
	ld a, [wPlayerLives]
	or a
	jr z, .setupForFade

	xor a
	ld [wPlayerLives], a
	ld de, MovePlayerBackToStage
	jp SetCallbackAndDispatch

.setupForFade:
	xor a
	ld [wGameOverFadeTimer], a
	ld de, UpdateGameOverFadeOut
	jp SetCallbackAndDispatch

WaitForGameOverStartPress:
	ld a, [wJoypadHeld]
	and $08
	jp z, AdvanceToNextCallback

	ld a, $01
	ld [wStartAlreadyHeld], a
	ld [wSelectAlreadyHeld], a
	ld [wGameOverExitTimer], a
	jp RemoveCurrentCallback

UpdateHighScore:
	ld c, 8
	ld de, wPlayerScore
	ld hl, wHighScore
.checkNextDigit:
	ld a, [de]
	cp [hl]
	ret c
	jr nz, .copyPlayerScore

	inc de
	inc hl
	dec c
	jr nz, .checkNextDigit
	ret

.copyPlayerScore:
	ld c, 8
	ld hl, wPlayerScore
	ld de, wHighScore
.copyBytes
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .copyBytes
	ret

GameOverTilePackets:
	db $99, $cf, $09, $c0, $b4, $cc, $bc, $00, $d0, $de, $bc, $d6, $00
TopScoreTilePackets:
	db $9a, $0f, $09
	db $da, $d0, $d2, $00, $d8, $b8, $d0, $d6, $bc, $00
ScoreTilePackets:
	db $9a, $71, $05, $d8, $b8, $d0
	db $d6, $bc, $00

SetupStageSixTransition::
	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	inc [hl]
	ld a, [hl]
	cp $40
	jp c, AdvanceToNextCallback

	ld a, $01
	ld [wStageTransitionActive], a
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	call UpdateHighScore
	ld de, WaitForStageSixTransition
	jp SetCallbackAndDispatch


WaitForStageSixTransition:
	ld a, [wPlayerExitPositionReached]
	or a
	jp z, AdvanceToNextCallback

	ld [wPlayerExitAllowed], a
	ld de, WaitStageSixAndSetRequestNextStageCallback
	jp SetCallbackAndDispatch


WaitStageSixAndSetRequestNextStageCallback:
	ld a, [wPlayerTransitionComplete]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wCurrentCallbackStatePtr
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	call GetEntityStructPointer
	ld de, RequestNextStage
	call FindFreeCallbackSlot
	jp RemoveCurrentCallback


InitializeStageSevenCutscene:
	ld bc, FinalBossCutsceneInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureFinalBossCutsceneEntity
	jp SetCallbackAndDispatch


ConfigureFinalBossCutsceneEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, FinalBossCutsceneInitTemplate
	ld de, $6872
	call ResetEntityAttributes
	ld de, FinalBossCutsceneGraphics
	call SetEntityGraphicsPointer
	ld de, WaitForFinalBossCutsceneDelay
	jp SetCallbackAndDispatch


WaitForFinalBossCutsceneDelay:
	ld hl, $0010
	add hl, bc
	inc [hl]
	ld a, [hl]
	and $ff
	jp nz, AdvanceToNextCallback

	ld de, UpdateFinalBossCutsceneDestruction
	jp SetCallbackAndDispatch


UpdateFinalBossCutsceneDestruction:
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
	jp z, FreeEntityAndRemoveCallback

	push hl
	ld hl, FinalBossCutsceneDestructionSmokeOffsets
	call TriggerSmokeEffect
	pop hl
	ld a, [hl]
	cp $04
	jp nz, AdvanceToNextCallback

	ld de, InitializeCutscenePlayerEntity
	call FindFreeCallbackSlot
	jp AdvanceToNextCallback


InitializeCutscenePlayerEntity:
	ld bc, PlayerShipCutsceneInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureCutscenePlayerEntity
	jp SetCallbackAndDispatch


ConfigureCutscenePlayerEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0008
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	ld hl, $0018
	add hl, bc
	ld bc, PlayerShipCutsceneInitTemplate
	ld de, $606a
	call ResetEntityAttributes
	ld de, PlayerShipCutsceneGraphics
	call SetEntityGraphicsPointer
	ld de, UpdateCutscenePlayerShipMovement
	jp SetCallbackAndDispatch


UpdateCutscenePlayerShipMovement:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $f0
	jr nc, .startTextDisplay

	ld hl, $0008
	add hl, bc
	ld a, [hli]
	ld e, [hl]
	ld d, a
	call MoveEntityWithFractionalVelocity
	ld de, AccelerateCutscenePlayerShip
	jp SetCallbackAndDispatch


.startTextDisplay:
	call ClearCurrentEntityStruct
	ld a, [wSecondStageEventParamMask]
	cp $0f
	jr nz, .alternatePath

	ld de, QueueFinalMissionText
	jp SetCallbackAndDispatch


.alternatePath:
	ld de, QueueFinalMissionTextAlternate
	jp SetCallbackAndDispatch


AccelerateCutscenePlayerShip:
	ld a, [bc]
	call GetEntityStructPointer
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	inc a
	and $03
	ld [hli], a
	jr nz, .setMovementCallback

	dec [hl]
	inc hl
	dec [hl]

.setMovementCallback:
	ld de, UpdateCutscenePlayerShipMovement
	jp SetCallbackAndDispatch


QueueFinalMissionText:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wTextCopyLength], a
	ld de, FinalMissionText
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, QueueIsOverText
	jp SetCallbackAndDispatch


QueueIsOverText:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, IsOverText
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, WaitThenEndStageSevenCutscene
	jp SetCallbackAndDispatch


WaitThenEndStageSevenCutscene:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, RequestNextStage
	jp SetCallbackAndDispatch


QueueFinalMissionTextAlternate:
	ld hl, $0018
	add hl, bc
	xor a
	ld [hl], a
	ld a, $0e
	ld [wTextCopyLength], a
	ld de, FinalMissionTextDuplicate
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a2e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, QueueIsOverTextAlternate
	jp SetCallbackAndDispatch


QueueIsOverTextAlternate:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, IsOverTextLeftTrimmed
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d
	ld de, $9a4e
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d
	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld de, WaitThenEndStageSevenCutsceneAlternate
	jp SetCallbackAndDispatch


WaitThenEndStageSevenCutsceneAlternate:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, $0018
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld de, RequestNextStage
	jp SetCallbackAndDispatch


InitializeStageEightCredits:
	ld de, SetupMotherAtenaInitCallbacks
	call FindFreeCallbackSlot
	ld de, WaitThenScrollBackgroundLeft
	jp SetCallbackAndDispatch


WaitThenScrollBackgroundLeft:
	ld a, [wStageReady]
	or a
	jp z, AdvanceToNextCallback

	ld hl, wBackgroundScrollTimer
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, rSCX
	dec [hl]
	ld a, [hl]
	cp $11
	jp nc, AdvanceToNextCallback

	jp RemoveCurrentCallback


InitializeCreditsEndEntity:
	ld bc, CreditsEndEntityInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureCreditsEndEntity
	jp SetCallbackAndDispatch


ConfigureCreditsEndEntity:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, CreditsEndEntityInitTemplate
	ld de, $a048
	call ResetEntityAttributes
	ld de, CreditsEndObjectGraphics
	call SetEntityGraphicsPointer
	ld de, UpdateCreditsEndEntityMovement
	jp SetCallbackAndDispatch


UpdateCreditsEndEntityMovement:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	ld a, [hl]
	cp $30
	jr c, .displayScore

	ld d, b
	ld e, c
	ld a, $fc
	call CalculateYMovement
	ld a, [wCalculatedYMovement]
	ld d, a
	ld e, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

.displayScore:
	ld de, QueueDisplayScoreAndFinishCredits
	jp SetCallbackAndDispatch

QueueDisplayScoreAndFinishCredits:
	ld hl, wFinalScoreTextBuffer
	ld de, FinalScoreTextPrefix
	ld b, 6
.copyBytes
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copyBytes

	ld hl, wcaf6
	ld de, wPlayerScore
	ld b, 7
.copyPlayerScore
	ld a, [de]
	or $f0
	ld [hli], a
	inc de
	dec b
	jr nz, .copyPlayerScore

	ld a, $0e
	ld [wTextCopyLength], a
	ld de, wFinalScoreTextBuffer
	ld hl, wTextCopySourcePointer
	ld a, e
	ld [hli], a
	ld [hl], d

	ld de, $9a25
	ld a, e
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], d

	ld a, $01
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ld [wHardModeUnlocked], a
	ld [wEnableQuickSoftReset], a

	ld a, [wGameMode]
	or a
	jp z, RemoveCurrentCallback

	ld [wEnableAltProjectileMovement], a
	jp RemoveCurrentCallback

CreditsEndEntityInitTemplate:
	db $13, $08, $08, $00, $00, $10, $10, $01
CreditsEndObjectGraphics:
	db $bc, $00, $ce, $00, $ba, $00
FinalBossCutsceneInitTemplate:
	db $13, $08
	db $08, $00, $00, $10, $10, $01
FinalBossCutsceneGraphics:
	db $80, $00, $82, $00, $84, $00, $00, $00, $00, $00
	db $00, $00
PlayerShipCutsceneInitTemplate:
	db $24, $08, $08, $00, $00, $10, $10, $01
PlayerShipCutsceneGraphics:
	db $5a, $00, $5c, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $5e, $00, $60, $00
FinalBossCutsceneDestructionSmokeOffsets:
	db $04, $04, $00, $04, $04, $00
	db $00, $fc, $fc, $00, $00, $00, $fc, $fc, $fc, $04, $00, $04, $04, $fc
FinalMissionText:
	db $be, $c4
	db $ce, $b4, $ca, $bf, $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf
IsOverText:
	db $bf, $bf, $bf, $c4
	db $d8, $bf, $d0, $de, $bc, $d6, $bf, $bf, $bf, $bf
FinalMissionTextDuplicate:
	db $be, $c4, $ce, $b4, $ca, $bf
	db $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf
IsOverTextLeftTrimmed:
	db $c4, $d8, $bf, $d0, $de, $bc, $d6, $bf
	db $bf, $bf, $bf, $bf, $bf, $bf

FinalScoreTextPrefix:
	db $d8, $b8, $d0, $d6, $bc, $bf

INCLUDE "home/credits.asm"

ProtodroidMovementScriptB:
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
	db $d1, $3c, $e1, $3c
MiditronMovementScriptA:
	db $4d, $3d, $4d, $3d, $3d, $3d, $3d, $3d, $3d, $3d, $c1, $3c
	db $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c
MiditronMovementScriptB:
	db $4d, $3d, $4d, $3d, $45, $3d
	db $45, $3d, $45, $3d, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c
AnthropMovementScriptA:
	db $4d, $3d, $5d, $3d, $6d, $3d, $5d, $3d, $6d, $3d, $c1, $3c, $c1, $3c, $c1, $3c
	db $c1, $3c, $c1, $3c, $c1, $3c
AnthropMovementScriptB:
	db $4d, $3d, $65, $3d, $75, $3d, $65, $3d, $75, $3d
	db $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c, $c1, $3c
OctopodMovementScriptA:
	db $b1, $3c, $4d, $3d
	db $7a, $3e, $85, $3e, $90, $3e, $6f, $3e, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c
OctopodMovementScriptB:
	db $b1, $3c, $4d, $3d, $4e, $3e, $59, $3e, $64, $3e, $43, $3e, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c
SkimbotMovementScript:
	db $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c, $b1, $3c
TwerkMovementScript:
	db $4e, $3e
	db $43, $3e, $64, $3e, $59, $3e, $b1, $3c, $4e, $3e, $43, $3e, $64, $3e, $59, $3e
	db $b1, $3c, $4e, $3e, $43, $3e, $64, $3e, $59, $3e, $b1, $3c
ScarabMovementScriptA:
	db $01, $3e, $0c, $3e
	db $eb, $3d, $f6, $3d, $01, $3e, $0c, $3e, $eb, $3d, $f6, $3d, $01, $3e, $0c, $3e
	db $eb, $3d, $f6, $3d
ScarabMovementScriptB:
	db $a9, $3d, $b4, $3d, $93, $3d, $9e, $3d, $a9, $3d, $b4, $3d
	db $93, $3d, $9e, $3d, $a9, $3d, $b4, $3d, $93, $3d, $9e, $3d
MackMovementScript:
	db $4d, $3d, $89, $3c
	db $4d, $3d, $89, $3c, $4d, $3d, $89, $3c, $4d, $3d, $89, $3c, $4d, $3d, $89, $3c
	db $4d, $3d, $89, $3c, $b1, $3c, $3d, $3d, $93, $3d, $9e, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c, $b1, $3c, $45, $3d, $eb, $3d, $f6, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c, $b1, $3c
WarhawkMovementScriptA:
	db $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c
	db $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c
WarhawkMovementScriptB:
	db $b1, $3c, $a1, $3c
	db $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c, $b1, $3c, $91, $3c, $b1, $3c, $a1, $3c
	db $b1, $3c, $91, $3c

DestructorMovementScript::
	db $4d, $3d, $45, $3d, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e
	db $91, $3c, $43, $3e, $4e, $3e, $a1, $3c, $59, $3e, $64, $3e, $91, $3c, $85, $3e
	db $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e
	db $91, $3c, $43, $3e, $4e, $3e, $a1, $3c, $59, $3e, $64, $3e, $91, $3c, $85, $3e
	db $90, $3e, $a1, $3c, $6f, $3e, $7a, $3e, $91, $3c, $43, $3e, $4e, $3e, $a1, $3c
	db $59, $3e, $64, $3e, $91, $3c, $85, $3e, $90, $3e, $45, $3d, $b1, $3c, $b1, $3c
	db $b1, $3c

UltraCrusherMovementScript::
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

EpikhanMovementScript:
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

MovementPause8Commands:
	db $00, $00, $00, $00, $00, $00, $00, $08, $10, $10, $10, $10, $10, $10, $10, $10
	db $10, $10, $10, $10, $10, $10, $10, $18, $20, $20, $20, $20, $20, $20, $20, $20
	db $20, $20, $20, $20, $20, $20, $20, $28, $40, $40, $40, $40, $40, $40, $40, $40
	db $40, $40, $40, $40, $40, $40, $40, $48, $80, $80, $80, $80, $80, $80, $80, $80
	db $80, $80, $80, $80, $80, $80, $80, $88, $50, $50, $50, $50, $50, $50, $50, $50
	db $50, $50, $50, $50, $50, $50, $50, $58, $60, $60, $60, $60, $60, $60, $60, $60
	db $60, $60, $60, $60, $60, $60, $60, $68

MovementUpRight16Commands:
	db $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $90, $98
	db $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a0, $a8
	db $10, $10, $10, $10, $10, $10, $10, $10, $10, $10, $18, $20, $20, $20, $20, $20
	db $20, $20, $20, $20, $20, $28, $40, $40, $40, $40, $40, $40, $40, $40, $40, $40
	db $48, $80, $80, $80, $80, $80, $80, $80, $80, $80, $80, $88

MovementRight8Commands:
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

MovementRightToDownCommands:
	db $10, $10, $50, $10, $50, $50, $50, $40, $50, $40, $48, $40, $40, $60, $40, $60
	db $60, $60, $20, $60, $20, $28, $20, $20, $a0, $20, $a0, $a0, $a0, $80, $a0, $80
	db $88, $80, $80, $90, $80, $90, $90, $90, $10, $90, $10, $18, $20, $20, $60, $20
	db $60, $60, $60, $40, $60, $40, $48, $40, $40, $50, $40, $50, $50, $50, $10, $50
	db $10, $18, $10, $10, $90, $10, $90, $90, $90, $80, $90, $80, $88, $80, $80, $a0
	db $80, $a0, $a0, $a0, $20, $a0, $20, $28

INCLUDE "home/text_data.asm"
