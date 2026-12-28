AddPlayerScore::
	ld b, a
	and $0f
	ld hl, wcf8f
	dec hl
.selectScoreDigit
	dec hl
	dec a
	jr nz, .selectScoreDigit

	swap b
	ld a, b
	and $0f

.addToDigit:
	add [hl]
	cp $0a
	jr nc, .carryToNextDigit
	ld [hl], a
	ret

.carryToNextDigit:
	sub $0a
	ld [hld], a
	ld a, $01
	jr .addToDigit

UpdatePlayerLivesHUD:
	call .checkPlayerScoreForExtraLife
	ld hl, wcf8f
	ld a, $0b
	ld [hli], a
	ld [hli], a
	dec a
	ld [hli], a
	ld a, [wPlayerLives]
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

.checkPlayerScoreForExtraLife:
	ld hl, wcf87
	ld de, 3
	add hl, de
	ld a, [hl]
	or a
	jr z, .tryAwardExtraLife

	cp 5
	jr z, .tryAwardExtraLife

	ld a, 1
	ld [wScoreExtraLifeReady], a
	ret

.tryAwardExtraLife:
	ld a, [wScoreExtraLifeReady]
	or a
	ret z

	call IncrementPlayerLives
	xor a
	ld [wScoreExtraLifeReady], a
	inc a
	ld hl, ExtraLifeSound
	call SetupAudioPlayback
	ld [wSoundSuppressionTimer], a
	ret

; Life stuff
IncrementPlayerLives:
	ld hl, wPlayerLives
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

DecrementPlayerLives:
	ld hl, wPlayerLives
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
