AddBCDToScore::
	ld b, a
	and $0f
	ld hl, wcf8f
	dec hl
.asm_0c5e
	dec hl
	dec a
	jr nz, .asm_0c5e

	swap b
	ld a, b
	and $0f

jr_0c67:
	add [hl]
	cp $0a
	jr nc, jr_0c6e
	ld [hl], a
	ret

jr_0c6e:
	sub $0a
	ld [hld], a
	ld a, $01
	jr jr_0c67

FormatScoreAndLives:
	call CheckExtraLifeAward
	ld hl, wcf8f
	ld a, $0b
	ld [hli], a
	ld [hli], a
	dec a
	ld [hli], a
	ld a, [wLives]
	ld b, a
	swap a
	and $0f
	ld [hli], a
	ld a, b
	and $0f
	ld [hli], a
	ld a, $0b
	ld [hl], a
	ret

CheckExtraLifeAward:
	ld hl, wcf87
	ld de, 3
	add hl, de
	ld a, [hl]
	or a
	jr z, jr_0ca7

	cp 5
	jr z, jr_0ca7

	ld a, 1
	ld [wcf96], a
	ret

jr_0ca7:
	ld a, [wcf96]
	or a
	ret z

	call IncrementLivesBCD
	xor a
	ld [wcf96], a
	inc a
	ld hl, unkData_001_5d41
	call Call_001_49aa
	ld [wSFXBusyFlag], a
	ret

; Life stuff
IncrementLivesBCD:
	ld hl, wLives
	ld a, [hl]
	cp $99
	ret z

	inc [hl]
	ld a, [hl]
	and $0f
	cp $0a
	ret c

	ld a, [hl]
	and $f0
	add $10
	ld [hl], a
	ret

DecrementLivesBCD:
	ld hl, wLives
	dec [hl]
	ld a, [hl]
	and $0f
	cp $0a
	ret c

	ld a, [hl]
	and $f0
	add 9
	ld [hl], a
	ret
