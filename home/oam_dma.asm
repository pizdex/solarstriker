CopyDMARoutineToHRAMLoopSetup:
	ld c, LOW($FF80) ; $ff80
	ld b, OAMDMACodeEnd - OAMDMARoutine
	ld hl, OAMDMARoutine
CopyDMARoutineToHRAM:
	ld a, [hli]
	ldh [c], a
	inc c
	dec b
	jr nz, CopyDMARoutineToHRAM
	ret

OAMDMARoutine:
	ld a, $c0
	ldh [rDMA], a
	ld a, 40
.wait
	dec a
	jr nz, .wait
	ret
OAMDMACodeEnd:
