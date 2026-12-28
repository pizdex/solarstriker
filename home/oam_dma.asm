WriteOAMDMACodeToHRAM:
	ld c, LOW($FF80) ; $ff80
	ld b, .oAMDMACodeEnd - .oAMDMACode
	ld hl, .oAMDMACode

.copyDMARoutineToHRAM
	ld a, [hli]
	ldh [c], a
	inc c
	dec b
	jr nz, .copyDMARoutineToHRAM
	ret

.oAMDMACode
	ld a, $c0
	ldh [rDMA], a
	ld a, 40

.wait
	dec a
	jr nz, .wait
	ret

.oAMDMACodeEnd

DisableLCD:
	ldh a, [rLY]
	cp 145
	jr c, DisableLCD
	cp 150
	jr nc, DisableLCD

	ldh a, [rLCDC]
	and LOW(~LCDC_ON) ; could use "res 7, a" or "xor a"
	ldh [rLCDC], a
	ret

ClearBGMap0:
	ld hl, vBGMap0 + $3ff
	ld bc, $400

.zerofill:
	ld a, 0
	ld [hld], a
	dec bc
	ld a, b
	or c
	jr nz, .zerofill
	ret

ClearBGMap1:
	ld hl, vBGMap1 + $3ff
	ld bc, $400
	jr ClearBGMap0.zerofill
