DecompressNextMapChunk:
	inc de
	ld h, a
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	inc de
	call ExpandRLETileData

DecompressCompressedMap:
	ld a, [de]
	cp 0
	jr nz, DecompressNextMapChunk
	ret

ExpandRLETileData:
	push af
	and $3f
	ld b, a
	pop af
	rlca
	rlca
	and 3
	jr z, .asm_08ba
	dec a
	jr z, .asm_08c1
	dec a
	jr z, .asm_08c8
	jr .asm_08d5

.asm_08ba:
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .asm_08ba
	ret

.asm_08c1:
	ld a, [de]
	inc de
.asm_08c3
	ld [hli], a
	dec b
	jr nz, .asm_08c3
	ret

.asm_08c8:
	ld a, [de]
	ld [hl], a
	inc de
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, .asm_08c8
	ret

.asm_08d5:
	ld a, [de]
	ld [hl], a
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, .asm_08d5
	inc de
	ret
