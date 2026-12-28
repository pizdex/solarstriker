CheckCollision:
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
	jr z, .updatePlayerInvincibilityTimer

	ld [wPlayerInvincible], a
	jp AdvanceToNextCallback

.updatePlayerInvincibilityTimer:
	ld hl, wPlayerInvincibilityTimer
	ld de, wPlayerDeathRequested
	ld a, [hl]
	or a
	jr nz, .updateInvincibilityTimer

	dec hl
	ld a, [de]
	or a
	jr z, .checkPendingInvincibility

	ld [hl], a
	jp AdvanceToNextCallback

.checkPendingInvincibility:
	ld a, [hli]
	or a
	jp z, AdvanceToNextCallback

.updateInvincibilityTimer:
	inc [hl]
	ld a, [hli]
	and $7f
	ld [hld], a
	ld [hld], a
	ld [hld], a
	xor a
	ld [de], a
	jp AdvanceToNextCallback
