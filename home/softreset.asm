CheckForSoftReset:
	ld a, [wEnableQuickSoftReset]
	or a
	jr nz, CheckQuickSoftReset

	ld a, [wJoypadHeld]
	and A_BUTTON | B_BUTTON | SELECT | START
	cp A_BUTTON | B_BUTTON | SELECT | START
	jr z, StopAudioForSoftReset

	xor a
	ret

StopAudioForSoftReset:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

WaitForSRButtonsRelease:
; Pause game until reset buttons are released
	ld a, [wVBlankOccurred]
	or a
	jr z, WaitForSRButtonsRelease

	call ReadJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and A_BUTTON | B_BUTTON | SELECT | START
	jr nz, WaitForSRButtonsRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret

CheckQuickSoftReset:
	ld a, [wJoypadHeld]
	and START
	jr nz, StopAudioForQuickSoftReset
	xor a
	ret

StopAudioForQuickSoftReset:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback

WaitForStartButtonRelease:
; Pause game until start button is released
	ld a, [wVBlankOccurred]
	or a
	jr z, WaitForStartButtonRelease

	call ReadJoypad
	xor a
	ld [wVBlankOccurred], a
	ld a, [wJoypadHeld]
	and START
	jr nz, WaitForStartButtonRelease

	xor a
	ldh [rTAC], a
	ldh [rTMA], a
	inc a
	ret
