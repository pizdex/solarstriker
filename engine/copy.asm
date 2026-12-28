AudioCopyMemorySetup:
; copy bc bytes from hl to de, preserving af
	push af
AudioCopyMemory:
	ld a, [hli]
	ld [de], a
	inc de
	dec bc
	ld a, b
	or c
	jr nz, AudioCopyMemory
	pop af
	ret

CopyMemoryBackward:
; same as AudioCopyMemorySetup, but decrementing hl and de
	push af
CopyMemoryBackwardLoop:
	ld a, [hld]
	ld [de], a
	dec de
	dec bc
	ld a, b
	or c
	jr nz, CopyMemoryBackwardLoop
	pop af
	ret
