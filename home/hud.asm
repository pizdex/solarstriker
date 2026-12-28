UpdateHUDTilemap:
	ld a, [wCurrentStage]
	cp 7
	jr nc, CopyQueuedTextToTilemap

; Copy player's score, and lives into BGMap
	ld c, 13
	ld hl, vBGMap1 + 6 ; Display after "SCORE"
	ld de, wPlayerScore

PrintNum:
.copyHUDScoreDigitsAndLabels:
	ld a, [de]
	or CHARVAL("０") ; Convert digit into tile
	ld [hli], a
	inc de
	dec c
	jr nz, .copyHUDScoreDigitsAndLabels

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
	jr nz, .undoScreenShakeOffset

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

.undoScreenShakeOffset:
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
	jr z, .checkSelectButtonHeld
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

.checkSelectButtonHeld:
	ld [wStartAlreadyHeld], a
	ld a, b
	and $04
	jp nz, .handleSelectButtonHeld

	ld [wSelectAlreadyHeld], a
	jp AdvanceToNextCallback

.handleSelectButtonHeld:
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
