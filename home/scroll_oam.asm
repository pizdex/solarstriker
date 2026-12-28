UpdateVerticalScroll:
; Map scroll?
	ld hl, wca80
	inc [hl]
	ld a, [hl]
	cp 6
	ret nz

	xor a
	ld [hl], a
	ld hl, wca82
	inc [hl]
	ld a, [hli]
	or a
	jr nz, .asm_138d
	inc [hl]

.asm_138d:
	ld a, $01
	ld [wca87], a
	ld a, [wca81]
	or a
	ret nz

	ld hl, rSCY
	dec [hl]
	ld de, wca84
	ld a, [de]
	cp $ff
	ret z

	inc de
	inc de
	ld a, [hl]
	and $0f
	jr nz, .asm_13ba

	ld [de], a
	ld hl, wca8a
	ld bc, wca90
	ld a, [hli]
	and $f0
	or $02
	ld [bc], a
	inc bc
	ld a, [hli]
	ld [bc], a
	ret

.asm_13ba:
	ld a, [de]
	or a
	ret nz

	ld a, [wca87]
	or a
	ret z

	call FetchNextTileRow
	ld hl, wca85
	inc [hl]
	ld a, [hli]
	cp $0e
	ret nz

	inc a
	ld [hld], a
	xor a
	ld [hl], a
	jp UpdateScrollMapPointer

BuildTilemap:
	ld de, wMapSourcePtr
	ld hl, wca8a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hl], a

	ld hl, wca8e
	xor a
	ld [hli], a
	ld a, $d2
	ld [hl], a
	ld b, $0b

.asm_13e9:
	ld hl, wca8a
	ld de, wca90
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld c, $0e

.asm_13f6:
	push bc
	call FetchNextTileRow
	call CopyTileRow
	pop bc
	dec c
	jr nz, .asm_13f6

	push bc
	call UpdateScrollMapPointer
	pop bc
	dec b
	jr nz, .asm_13e9

	ld hl, wca8a
	ld de, wca90
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, $01
	ld [wca87], a
	xor a
	ld [wca85], a
	ret

FetchNextTileRow:
	ld hl, wca8e
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	ld bc, wca84
	ld a, [de]
	ld [bc], a
	cp $ff
	ret z

	inc de
	ld a, e
	ld [hli], a
	ld [hl], d
	ld a, [bc]
	ld h, 0
	ld l, a
	ld de, wd000
	add hl, hl
	add hl, hl
	add hl, de
	ld d, h
	ld a, l
	ld hl, wca8c
	ld [hli], a
	ld [hl], d
	xor a
	ld [wca87], a
	ret

CopyTileRow:
	ld a, [wca87]
	or a
	ret nz

	ld hl, wca8c
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wca90
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	inc de
	ld bc, $001e
	add hl, bc
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	ld hl, wca90
	inc [hl]
	inc [hl]
	ld a, $01
	ld [wca87], a
	ret

UpdateScrollMapPointer:
	ld hl, wMapSourcePtr
	ld d, h
	ld e, l
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $ffc0
	add hl, bc
	ld a, l
	ld b, a
	ld [de], a
	ld a, h
	cp $97
	jr nz, .asm_1488
	ld a, $9b

.asm_1488:
	ld hl, wca8b
	inc de
	ld [de], a
	ld [hld], a
	ld [hl], b
	ret

ShiftEntityYByScroll:
	ld a, [wca28]
	or a
	ret z

	ld c, a
	ld hl, wc790
	ld b, $27
.asm_149b:
	ld a, [hli]
	or a
	jr z, .asm_14b4

	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	ld de, $04
	add hl, de
	ld a, [hl]
	add c
	ld [hli], a
	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	jr .asm_14b8

.asm_14b4:
	ld de, $0b
	add hl, de

.asm_14b8:
	ld de, $04
	add hl, de
	dec b
	jr nz, .asm_149b

	ld a, b
	ld [wca28], a
	ret

BuildOAMFromEntities:
	ld a, [wca7b]
	swap a
	ld l, a
	and $0f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	ld de, wc780
	add hl, de
	xor a
	ld [wca70], a
	ld [wca71], a

ExpandEntityToOAM:
	push hl
	ld a, [hl]
	or a
	jp z, AdvanceOAMScrollTimer

	ld de, wca72
	ld bc, $0005
	call CopyBytes
	ld hl, wca75
	ld a, [hli]
	or [hl]
	jp z, AdvanceOAMScrollTimer

	ld de, wca77
	ld hl, wca73
	ld bc, 4
	call CopyBytes
	ld a, [wca72]
	ld c, a
	and $0f
	ld b, a
	swap c
	ld a, c
	and $0f
	ld c, a
	ld a, [wca70]
	ld e, a
	ld d, $c0

EmitOAMEntry:
	push bc
	ld hl, wca77
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, [bc]
	ld [de], a
	inc bc
	inc de
	ld a, [bc]
	ld [de], a
	inc bc
	inc de
	ld a, b
	ld [hld], a
	ld [hl], c
	ld hl, wca78
	ld a, [hl]
	add $08
	ld [hld], a
	pop bc
	dec b
	jp nz, EmitOAMEntry

	ld a, [hl]
	add $10
	ld [hli], a
	ld a, [wca74]
	ld [hl], a
	ld a, [wca72]
	and $0f
	ld b, a
	dec c
	jp nz, EmitOAMEntry

	ld a, e
	ld [wca70], a

AdvanceOAMScrollTimer:
	ld hl, wca71
	ld a, [hl]
	inc a
	ld [hl], a
	cp $28
	jr z, jr_1567

	pop hl
	ld de, $10
	add hl, de
	ld a, h
	cp $ca
	jp nz, ExpandEntityToOAM

	ld hl, wc780
	jp ExpandEntityToOAM


jr_1567:
	pop hl
	ld a, [wca70]
	ld l, a
	ld h, $c0

jr_156e:
	xor a
	ld [hli], a
	ld a, l
	cp $f0
	jr c, jr_156e

	ld hl, wca7b
	ld a, [hl]
	inc a
	ld [hl], a
	cp $27
	jr nz, jr_1581

	xor a
	ld [hl], a

jr_1581:
	ld a, $01
	ld [wVBlankEnabled], a
	ret

ApplyPlayerScrollParallax:
	ld a, [hl]
	and $03
	ret z

	ld a, [hli]
	cp $04
	jr c, jr_15a4

	ld a, [wYCarry]
	cpl
	inc a
	add [hl]
	ld b, a
	and $03
	ld [hli], a
	srl b
	srl b
	xor a
	sub b
	ld b, a
	inc hl
	jr jr_15b1

jr_15a4:
	inc hl
	ld a, [wYCarry]
	add [hl]
	ld b, a
	and $03
	ld [hli], a
	srl b
	srl b

jr_15b1:
	ldh a, [rSCX]
	add b
	ldh [rSCX], a
	xor a
	sub b
	ld [hli], a
	add [hl]
	ld [hl], a
	jp ShiftEntityYByScroll
