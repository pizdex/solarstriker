MainLoop:
.loop
	ld a, [wFrameReady]
	or a
	jr z, .loop

	xor a
	ld [wca18], a
	ld a, %0111
	ldh [rIE], a

	ei
	call UpdateVerticalScroll
	call UpdateJoypad
	call ProcessCallbacks
	call BuildOAMFromEntities

	ld hl, wNextStageFlag
	ld a, [hli]
	or a
	jp nz, InitStageOrCutscene
	ld a, [hli]
	or a
	jp nz, ShowGameOverScreen
	ld a, [hli]
	or a
	jp nz, PauseMenuLoop

	call TrySoftReset
	or a
	jp nz, SoftReset

	ld a, [wShakeCounter]
	or a
	call nz, ShakeScreen
	xor a
	ld [wFrameReady], a
	jr .loop

Func_02a2:
.asm_02a2
	ld a, [wFrameReady]
	or a
	jr z, .asm_02a2

	ld a, %0111
	ldh [rIE], a
	ei
	call UpdateJoypad
	call ProcessCallbacks
	ld a, $01
	ld [wca18], a
	xor a
	ld [wFrameReady], a
	ld hl, wcf98
	ld a, [hl]
	or a
	jr z, .asm_02a2

	inc [hl]
	cp $04
	jr c, .asm_02a2

	ld a, [wCurrentMusic]
	call unk_001_4bd1

SoftReset:
.asm_02ce
	ldh a, [rLY]
	cp 144
	jr c, .asm_02ce
	cp 150
	jr nc, .asm_02ce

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
	ld a, [wca18]
	and a
	call nz, $FF80
	ld a, $01
	ld [wFrameReady], a
	ldh a, [rLCDC]
	or $02
	ldh [rLCDC], a
	call Func_1447
	call Func_048d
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
	call unk_001_4c97
	ld a, %0111
	ldh [rIE], a
	pop af
	reti
