ProcessCallbacks:
	ld hl, wCallbackTable
	ld bc, wCallbackIndex

RunNextCallback:
	push hl
	ld a, [hli]
	ld e, a
	ld d, [hl]
	or d
	jp z, AdvanceToNextCallback

	ld a, [bc]
	; Multiply 'a' by $20
	rlca
	swap a
	ld b, a
	and $0f
	ld h, a
	ld a, b
	and $f0
	ld l, a

	ld bc, wCallbackState
	add hl, bc
	ld c, l
	ld b, h
	; Store result
	ld hl, wCurrentCallbackStatePtr
	ld a, c
	ld [hli], a
	ld [hl], b

	ld l, e
	ld h, d
	jp hl

AdvanceToNextCallback::
; Called once per frame
	pop hl
	inc hl
	inc hl
	ld bc, wCallbackIndex
	ld a, [bc]
	inc a
	and $20 - 1
	ld [bc], a
	jp nz, RunNextCallback
	ret
