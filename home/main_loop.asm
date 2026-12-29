MainLoop:

.gameLoop:
	ld a, [wVBlankOccurred]
	or a
	jr z, .gameLoop

	xor a
	ld [wOAMReady], a
	ld a, %0111
	ldh [rIE], a

	ei
	call ScrollBackground
	call UpdateJoypad
	call ProcessCallbacks
	call BuildShadowOAM

	ld hl, wNextStageRequested
	ld a, [hli]
	or a
	jp nz, RunStageTransition
	ld a, [hli]
	or a
	jp nz, SetupGameOverScreen
	ld a, [hli]
	or a
	jp nz, SetupPauseScreen

	call TrySoftReset
	or a
	jp nz, SoftReset

	ld a, [wScreenShakeRequested]
	or a
	call nz, ShakeScreen
	xor a
	ld [wVBlankOccurred], a
	jr .gameLoop

WaitForGameOverDelay:

.gameOverScreenLoop:
	ld a, [wVBlankOccurred]
	or a
	jr z, .gameOverScreenLoop

	ld a, %0111
	ldh [rIE], a
	ei
	call UpdateJoypad
	call ProcessCallbacks
	ld a, $01
	ld [wOAMReady], a
	xor a
	ld [wVBlankOccurred], a
	ld hl, wGameOverExitTimer
	ld a, [hl]
	or a
	jr z, .gameOverScreenLoop

	inc [hl]
	cp $04
	jr c, .gameOverScreenLoop

	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

SoftReset:

.returnToTitleScreen:
	ldh a, [rLY]
	cp 144
	jr c, .returnToTitleScreen
	cp 150
	jr nc, .returnToTitleScreen

	ldh a, [rLCDC]
	and $7f
	ldh [rLCDC], a
	ld hl, $ffff
	ld sp, hl
	jp InitTitleScreen

VBlank:
	di
	push af
	push bc
	push de
	push hl
	di
	ld a, %0011
	ldh [rIE], a
	ld a, [wOAMReady]
	and a
	call nz, $FF80
	ld a, $01
	ld [wVBlankOccurred], a
	ldh a, [rLCDC]
	or $02
	ldh [rLCDC], a
	call DrawMapBlock
	call UpdateHUDTilemap
	pop hl
	pop de
	pop bc
	pop af
	reti

LCD:
	push af
	ldh a, [rLCDC]
	and $fd
	ldh [rLCDC], a
	pop af
	reti

Timer:
	push af
	di
	ld a, %0011
	ldh [rIE], a
	ei
	call UpdateAudio
	ld a, %0111
	ldh [rIE], a
	pop af
	reti

TrySoftReset:
	ld a, [wEnableQuickSoftReset]
	or a
	jr nz, .checkQuickSoftReset

	ld a, [wJoypadHeld]
	and A_BUTTON | B_BUTTON | SELECT | START
	cp A_BUTTON | B_BUTTON | SELECT | START
	jr z, .stopAudioForSoftReset

	xor a
	ret

.stopAudioForSoftReset
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

.waitForSRRelease:
; Pause game until reset buttons are released
	ld a, [wVBlankOccurred]
	or a
	jr z, .waitForSRRelease

	call UpdateJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and A_BUTTON | B_BUTTON | SELECT | START
	jr nz, .waitForSRRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret

.checkQuickSoftReset
	ld a, [wJoypadHeld]
	and START
	jr nz, .stopAudioQuick
	xor a
	ret

.stopAudioQuick
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

.waitForStartRelease:
; Pause game until start button is released
	ld a, [wVBlankOccurred]
	or a
	jr z, .waitForStartRelease

	call UpdateJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and START
	jr nz, .waitForStartRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret
