CopyBytes:

; copy bc bytes from hl to de
.loop:
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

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
	jr z, .copyBytesAcross
	dec a
	jr z, .copyOneByteAcrossSetup
	dec a
	jr z, .copyBytesDown
	jr .copyOneByteDown

.copyBytesAcross
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, .copyBytesAcross
	ret

.copyOneByteAcrossSetup
	ld a, [de]
	inc de

.copyOneByteAcross
	ld [hli], a
	dec b
	jr nz, .copyOneByteAcross
	ret

.copyBytesDown:
	ld a, [de]
	ld [hl], a
	inc de
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, .copyBytesDown
	ret

.copyOneByteDown:
	ld a, [de]
	ld [hl], a
	ld a, b
	ld bc, $20
	add hl, bc
	ld b, a
	dec b
	jr nz, .copyOneByteDown
	inc de
	ret
