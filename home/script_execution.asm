ReadMovementScriptCommand::
	ld hl, $000c
	add hl, bc
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld a, [bc]
	inc bc
	ld de, $0000
	rlca
	jr nc, .checkBit6
	ld d, $fd

.checkBit6:
	rlca
	jr nc, .checkBit5
	ld d, $03

.checkBit5:
	rlca
	jr nc, .checkBit4
	ld e, $fd

.checkBit4:
	rlca
	jr nc, .checkBit3
	ld e, $03

.checkBit3:
	rlca
	jr c, AdvanceToNextMovementSequence
	ld a, b
	ld [hld], a
	ld [hl], c
	ret

AdvanceToNextMovementSequence:
	dec hl
	dec hl
	ld a, [hld]
	ld c, [hl]
	ld b, a
	inc bc
	inc bc
	ld a, c
	ld [hli], a
	ld [hl], b
	inc hl
	ld a, [bc]
	ld [hli], a
	inc bc
	ld a, [bc]
	ld [hli], a
	ret
