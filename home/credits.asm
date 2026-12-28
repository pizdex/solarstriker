CreditsSetup:
	ld de, Func_3040
	call FindFreeCallbackSlot
	ld de, Func_30d9
	call FindFreeCallbackSlot
	ld a, $01
	ld [wca2d], a
	ld de, Func_3030
	jp SetCallbackAndDispatch

Func_3030:
	ld bc, unkData_31ba
	call Func_0947
	or a
	jp z, FreeEntitySlot

	ld de, Func_3050
	jp SetCallbackAndDispatch

Func_3040:
	ld bc, $31bb
	call Func_0947
	or a
	jp z, FreeEntitySlot

	ld de, Func_3069
	jp SetCallbackAndDispatch

Func_3050:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, unkData_31ba
	ld de, $30e1
	call Func_0b38
	ld de, unkData_31bc
	call Func_0b03

	ld de, CreditsScroll
	jp SetCallbackAndDispatch

Func_3069:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $31bb
	ld de, $4000
	call Func_0b38
	ld de, $31d4
	call Func_0b03
	ld de, $3082
	jp SetCallbackAndDispatch

CreditsScroll:
	ld hl, wca80
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ldh a, [rSCX]
	cp $12
	jp c, Func_309e

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $01
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

Func_309e:
	ld de, $30a4
	jp SetCallbackAndDispatch

Func_30a4:
	ld a, [wca1c]
	or a
	jp z, AdvanceToNextCallback

	ld de, $30b1
	jp SetCallbackAndDispatch

Func_30b1:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, Func_0a64

	ld hl, $0004
	add hl, bc
	ld a, [hl]
	inc [hl]
	inc hl
	and $07
	jr nz, jr_30c9

	inc [hl]

jr_30c9:
	ld a, [hl]
	call Func_0b7d
	ld a, [wYCarry]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

Func_30d9:
	ld a, [wca1b]
	or a
	jp z, AdvanceToNextCallback

	ld bc, $31dc
	call Func_0947
	or a
	jp z, FreeEntitySlot

	ld de, $30f0
	jp SetCallbackAndDispatch


Func_30f0:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $31dc
	ld de, $4012
	call Func_0b38
	ld de, $3103
	jp SetCallbackAndDispatch


Func_3103:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	inc [hl]
	cp $04
	jr z, jr_312c

	and $01
	add a
	ld l, a
	ld h, 0
	ld de, $31dd
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call Func_0b03
	jp AdvanceToNextCallback

jr_312c:
	xor a
	ld [bc], a
	ld de, $3134
	jp SetCallbackAndDispatch


Func_3134:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	inc [hl]
	cp $03
	jr z, jr_315b

	add a
	ld l, a
	ld h, 0
	ld de, $31e1
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call Func_0b03
	jp AdvanceToNextCallback


jr_315b:
	xor a
	ld [bc], a
	inc a
	ld [wca1c], a
	ld de, $3167
	jp SetCallbackAndDispatch


Func_3167:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, Func_31ad

	ld hl, $0004
	add hl, bc
	ld a, [hl]
	inc [hl]
	inc hl
	and $07
	jr nz, jr_317f

	inc [hl]

jr_317f:
	ld a, [hl]
	call Func_0b7d
	ld a, [wYCarry]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	xor $01
	ld [hl], a
	add a
	ld l, a
	ld h, 0
	ld de, unkData_31e7
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call Func_0b03
	jp AdvanceToNextCallback

Func_31ad:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $2ef1
	call FindFreeCallbackSlot
	jp Func_0a64

unkData_31ba:
	db $34, $14

unkData_31bc:
	db $06, $00, $08, $00, $0a, $00, $0c, $00, $0e, $00, $10, $00, $12, $00
	db $14, $00, $16, $00, $18, $00, $1a, $00, $1c, $00, $1e, $00, $20, $00, $22, $00
	db $24, $00, $12, $eb, $31, $ef, $31, $f3, $31, $f7, $31, $fb, $31

unkData_31e7:
	db $ff, $31, $03
	db $32, $00, $00, $26, $00, $00, $00, $28, $00, $00, $00, $2a, $00, $00, $00, $2c
	db $00, $2e, $00, $30, $00
	db $32, $00
	db $34, $00
	db $36, $00
	db $38, $00

Func_3207:
	ld hl, 4
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	xor a
	ld [wcad8], a
	ld de, Func_321b
	jp SetCallbackAndDispatch

Func_321b:
	call DisplayNextCreditLine
	ld a, $90
	ldh [rWX], a
	ld de, Func_3228
	jp SetCallbackAndDispatch

Func_3228:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	call DisplayNextCreditLine
	ld a, [wcad8]
	cp 2 ; +2
	jr z, .asm_3264
	cp 5 ; +3
	jr z, .asm_3264
	cp 8 ; +3
	jr z, .asm_3264
	cp 10 ; +2
	jr z, .asm_3264
	cp 13 ; +3
	jr z, .asm_3264
	cp 15 ; +2
	jr z, .asm_3264
	cp 18 ; +3
	jr z, .asm_3264
	cp 20 ; +2
	jr z, .asm_3264
	cp 22 ; +2
	jr z, .asm_3264
	cp 24 ; +2
	jr z, .asm_3264
	cp 28 ; +4
	jr z, .asm_3264

	jp AdvanceToNextCallback

.asm_3264
	ld de, Func_326a
	jp SetCallbackAndDispatch

Func_326a:
	ld a, [wCutsceneCopyFlag]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, wcad1
	ld a, [hl]
	inc a
	ld [hl], a
	and $03
	jp nz, AdvanceToNextCallback

	ld hl, rWX
	dec [hl]
	ld a, [hl]
	cp $08
	jp nc, AdvanceToNextCallback

	ld de, $328c
	jp SetCallbackAndDispatch


Func_328c:
	ld hl, wcad8
	ld a, [hli]
	cp $1c
	jr nz, jr_329c

	ld a, $01
	ld [wca1b], a
	jp FreeEntitySlot


jr_329c:
	inc [hl]
	ld a, [hl]
	cp $e0
	jp nz, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld de, $321b
	jp SetCallbackAndDispatch

DisplayNextCreditLine:
	ld a, [wcad8]
	ld b, a
	ld a, $11
	ld [wCutsceneCopyLen], a
	ld a, b
	add a
	ld l, a
	ld h, 0
	ld de, unkData_3315
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, wCutsceneCopySrc
	ld [hli], a
	ld [hl], e
	ld a, b
	add a
	ld l, a
	ld h, 0
	ld de, unkData_32dd
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, wCutsceneCopyDst
	ld [hli], a
	ld [hl], e
	ld a, b
	inc a
	ld [wCutsceneCopyFlag], a
	ld [wcad8], a
	ret

INCLUDE "data/credits.asm"
