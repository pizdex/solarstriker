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

.stopAudioForSoftReset:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

.waitForSRButtonsRelease:
; Pause game until reset buttons are released
	ld a, [wVBlankOccurred]
	or a
	jr z, .waitForSRButtonsRelease

	call UpdateJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and A_BUTTON | B_BUTTON | SELECT | START
	jr nz, .waitForSRButtonsRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret

.checkQuickSoftReset:
	ld a, [wJoypadHeld]
	and START
	jr nz, .stopAudioForQuickSoftReset
	xor a
	ret

.stopAudioForQuickSoftReset:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

.waitForStartButtonRelease:
; Pause game until start button is released
	ld a, [wVBlankOccurred]
	or a
	jr z, .waitForStartButtonRelease

	call UpdateJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and START
	jr nz, .waitForStartButtonRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret
