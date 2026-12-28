GetPacketDestinationAndMode:
	inc de
	ld h, a
	ld a, [de]
	ld l, a
	inc de
	ld a, [de]
	inc de
	call WriteTilePacket

DrawBackgroundTilePackets:
	ld a, [de]
	cp 0
	jr nz, GetPacketDestinationAndMode
	ret

WriteTilePacket:
	push af
	and $3f
	ld b, a
	pop af
	rlca
	rlca
	and 3
	jr z, CopyBytesAcross
	dec a
	jr z, CopyOneByteAcrossSetup
	dec a
	jr z, CopyBytesDown
	jr CopyOneByteDown

CopyBytesAcross:
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, CopyBytesAcross
	ret

CopyOneByteAcrossSetup:
	ld a, [de]
	inc de
CopyOneByteAcross:
	ld [hli], a
	dec b
	jr nz, CopyOneByteAcross
	ret

CopyBytesDown:
	ld a, [de]
	ld [hl], a
	inc de
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, CopyBytesDown
	ret

CopyOneByteDown:
	ld a, [de]
	ld [hl], a
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, CopyOneByteDown
	inc de
	ret
