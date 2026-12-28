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
