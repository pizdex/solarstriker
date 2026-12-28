PauseMenuLoop:
	ld a, [wCurrentMusic]
	call unk_001_4bd1
	ld a, $01
	ld hl, unkHeader_001_5d8a
	call Call_001_49aa
	ld [wCurrentMusic], a
	xor a
	ld [wPaused], a
	call SetHudLabelToPause

.asm_0399
	ld a, [wFrameReady]
	or a
	jr z, .asm_0399

	xor a
	ld [wVBlankEnabled], a
	call UpdateHud
	call UpdateJoypad
	call BuildOAMFromEntities
	call unk_001_4c97
	call LookupMusicTableByte
	or a
	jp nz, .asm_03f6

	call TrySoftReset
	or a
	jp nz, SoftReset

	ld hl, wPaused
	ld a, [hli]
	or a
	jr z, .asm_03d5
	ld a, [hli]
	or a
	jr z, .asm_03e1
	ld a, [hli]
	or a
	jr z, .asm_03ec

	ld a, [wJoypadDown]
	and $08
	jr z, .asm_03fc

	jr .asm_03f6

.asm_03d5:
	ld a, [wJoypadDown]
	and $08
	jr nz, .asm_03f6

	inc a
	dec hl
	ld [hl], a
	jr .asm_03f6

.asm_03e1:
	ld a, [wJoypadDown]
	and $08
	jr z, .asm_03f6

	dec hl
	ld [hl], a
	jr .asm_03f6

.asm_03ec:
	ld a, [wJoypadDown]
	and $08
	jr nz, .asm_03f6

	inc a
	dec hl
	ld [hl], a

.asm_03f6:
	xor a
	ld [wFrameReady], a
	jr .asm_0399

.asm_03fc:
	ld hl, wPaused
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wFrameReady], a
	ld [wcfa2], a
	call RestoreHudLabelToScore

	ld a, [wBossMusicPlaying]
	or a
	jr z, .asm_041f

	ld hl, unkHeader_001_5eb0
	ld a, [wBossMusicPlaying]
	dec a
	jr z, .asm_042d

	ld hl, unkHeader_001_5f23
	jr .asm_042d

.asm_041f:
	ld a, [wCurrentStage]
	add a
	ld l, a
	ld h, 0
	ld de, StageMusicTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

.asm_042d:
	xor a
	call Call_001_49aa
	ld [wCurrentMusic], a
	jp MainLoop

SetHudLabelToPause:
	ld de, PauseText
	ld hl, wHudLabel
	ld b, 4
.copy
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copy
	ret

RestoreHudLabelToScore:
	ld hl, wHudLabel
	ld de, ScoreText
	ld b, 6
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, SetHudLabelToPause.copy
	ret
