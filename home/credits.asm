CreditsSetup:
	ld de, CreditsSpawnSecondBanner
	call FindFreeCallbackSlot
	ld de, CreditsSpawnText
	call FindFreeCallbackSlot
	ld a, $01
	ld [wca2d], a
	ld de, CreditsSpawnMainBanner
	jp SetCallbackAndDispatch

CreditsSpawnMainBanner:
	ld bc, CreditsBannerDef
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, CreditsInitMainBanner
	jp SetCallbackAndDispatch

CreditsSpawnSecondBanner:
	ld bc, $31bb
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, CreditsInitSecondBanner
	jp SetCallbackAndDispatch

CreditsInitMainBanner:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, CreditsBannerDef
	ld de, $30e1
	call InitEntityPositionAndVelocities
	ld de, CreditsBannerAnim
	call SetEntityDataPointer

	ld de, CreditsScroll
	jp SetCallbackAndDispatch

CreditsInitSecondBanner:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $31bb
	ld de, $4000
	call InitEntityPositionAndVelocities
	ld de, $31d4
	call SetEntityDataPointer
	ld de, $3082
	jp SetCallbackAndDispatch

CreditsScroll:
	ld hl, wca80
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ldh a, [rSCX]
	cp $12
	jp c, CreditsBannerWaitForScroll

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $01
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

CreditsBannerWaitForScroll:
	ld de, $30a4
	jp SetCallbackAndDispatch

Func_30a4:
	ld a, [wca1c]
	or a
	jp z, AdvanceToNextCallback

	ld de, $30b1
	jp SetCallbackAndDispatch

CreditsBannerScroll:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, FreeEntityAndClearStruct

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
	call AddFixedPointToEntityY
	ld a, [wYCarry]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

CreditsSpawnText:
	ld a, [wca1b]
	or a
	jp z, AdvanceToNextCallback

	ld bc, $31dc
	call SpawnStageEnemy
	or a
	jp z, FreeEntitySlot

	ld de, $30f0
	jp SetCallbackAndDispatch


Func_30f0:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, $31dc
	ld de, $4012
	call InitEntityPositionAndVelocities
	ld de, $3103
	jp SetCallbackAndDispatch


CreditsTextCycleA:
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
	call SetEntityDataPointer
	jp AdvanceToNextCallback

jr_312c:
	xor a
	ld [bc], a
	ld de, $3134
	jp SetCallbackAndDispatch


CreditsTextCycleB:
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
	call SetEntityDataPointer
	jp AdvanceToNextCallback


jr_315b:
	xor a
	ld [bc], a
	inc a
	ld [wca1c], a
	ld de, $3167
	jp SetCallbackAndDispatch


CreditsTextScroll:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, CreditsTextFinish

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
	call AddFixedPointToEntityY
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
	ld de, CreditsTextAnimTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityDataPointer
	jp AdvanceToNextCallback

CreditsTextFinish:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, $2ef1
	call FindFreeCallbackSlot
	jp FreeEntityAndClearStruct

CreditsBannerDef:
	db $34, $14

CreditsBannerAnim:
	db $06, $00, $08, $00, $0a, $00, $0c, $00, $0e, $00, $10, $00, $12, $00
	db $14, $00, $16, $00, $18, $00, $1a, $00, $1c, $00, $1e, $00, $20, $00, $22, $00
	db $24, $00, $12, $eb, $31, $ef, $31, $f3, $31, $f7, $31, $fb, $31

CreditsTextAnimTable:
	db $ff, $31, $03
	db $32, $00, $00, $26, $00, $00, $00, $28, $00, $00, $00, $2a, $00, $00, $00, $2c
	db $00, $2e, $00, $30, $00
	db $32, $00
	db $34, $00
	db $36, $00
	db $38, $00

CreditsShowLines:
	ld hl, 4
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	xor a
	ld [wcad8], a
	ld de, CreditsNextLine
	jp SetCallbackAndDispatch

CreditsNextLine:
	call DisplayNextCreditLine
	ld a, $90
	ldh [rWX], a
	ld de, CreditsWaitLine
	jp SetCallbackAndDispatch

CreditsWaitLine:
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
	ld de, CreditsScrollWindow
	jp SetCallbackAndDispatch

CreditsScrollWindow:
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


CreditsCheckDone:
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
