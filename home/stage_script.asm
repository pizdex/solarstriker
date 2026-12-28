StartStageScript:
	xor a
	ld hl, wcab2
	ld [hli], a
	ld a, $d8
	ld [hl], a
	ld de, RunStageScript
	jp SetCallbackAndDispatch

RunStageScript:
	ld hl, wcab2
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld hl, wca82
	ld a, [bc]
	cp [hl]
	jp nz, AdvanceToNextCallback

	inc hl
	inc bc
	ld a, [bc]
	cp [hl]
	jp nz, AdvanceToNextCallback

	inc bc
	ld a, [bc]
	or a
	jp z, FreeEntitySlot
	dec a
	jp z, NextStage

	inc a
	push bc
	add a
	ld l, a
	ld h, 0
	ld de, StageScriptCommandTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call FindFreeCallbackSlot

	pop bc
	ld hl, wScriptParamHighNibble
	inc bc
	ld e, $02
.asm_0d60:
	ld a, [bc]
	ld d, a
	swap a
	and $0f
	ld [hli], a
	ld a, d
	and $0f
	ld [hli], a
	inc bc
	dec e
	jr nz, .asm_0d60

	ld hl, wcab2
	ld a, c
	ld [hli], a
	ld [hl], b
	ld hl, wScriptParamLowNibble
	ld b, [hl]
	ld a, [wca22]
	and b
	ld [hl], a
	jp AdvanceToNextCallback

ScrollUpWhileNotBossDead:
	ld a, [wcac1]
	or a
	jp nz, FreeEntitySlot

	ld hl, rSCY
	dec [hl]
	jp AdvanceToNextCallback

Func_0d8f:
	ld a, $01
	ld [wca81], a
	jp FreeEntitySlot

Func_0d97:
	xor a
	ld [wca81], a
	jp FreeEntitySlot

Func_0d9e:
	ld a, $01
	ld [wcac8], a
	jp FreeEntitySlot

Func_0da6:
	ld a, $01
	ld [wcaca], a
	jp FreeEntitySlot

Func_0dae:
	ld a, $01
	ld [wcac9], a
	xor a
	ld [wcac1], a
	jp FreeEntitySlot

PlayStageMusic:
	ld hl, wBossMusicPlaying
	inc [hl]
	ld hl, unkHeader_001_5f23
	xor a
	call Call_001_49aa
	ld [wCurrentMusic], a
	jp FreeEntitySlot

PlayBossMusic:
	ld hl, unkHeader_001_5eb0
	xor a
	call Call_001_49aa
	ld [wCurrentMusic], a
	ld a, $01
	ld [wBossMusicPlaying], a
	jp FreeEntitySlot

StopCurrentMusic:
	ld a, [wCurrentMusic]
	call unk_001_4bd1
	jp FreeEntitySlot

NextStage:
	ld a, $01
	ld [wNextStageFlag], a
	ld hl, wCurrentStage
	inc [hl]
	ld hl, wcc40
	ld bc, $200
	call ZeroFill
	jp FreeEntitySlot

LoadStageTileset:
	bankswitch BANK("bank2")
	ld a, [wCurrentStage]
	add a
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, vTiles2
	jp CopyBytes

LoadStageMaps:
	bankswitch BANK("bank3")
	ld a, [wCurrentStage]
	add a
	add a
	ld l, a
	ld h, 0
	add hl, de
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd000
	ld bc, $200
	call CopyBytes

	pop hl
	inc hl
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd200
	ld bc, $550
	call CopyBytes

	ld a, [wCurrentStage]
	ld de, StageTilemapPointers
	add a
	ld l, a
	ld h, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, wd800
	ld bc, $400
	call CopyBytes

	bankswitch $01
	ret

StageMapPointers:
; Stage 0
	dw unkData_003_4000
	dw unkData_003_41b0
; Stage 1
	dw unkData_003_4000
	dw unkData_003_42a0
; Stage 2
	dw unkData_003_4000
	dw unkData_003_4390
; Stage 3
	dw unkData_003_4480
	dw unkData_003_4530
; Stage 4
	dw unkData_003_4480
	dw unkData_003_4620
; Stage 5
	dw unkData_003_4b70
	dw unkData_003_4d50
; Stage 6
	dw unkData_003_4b70
	dw unkData_003_52a0
; Stage 7
	dw $5ad0
	dw $5b50
; Stage 8
	dw $57f0
	dw $5820

StageTilePointers:
; Length, Address
; Stage 0
	dw $350
	dw unkImage_002_5000
; Stage 1
	dw $350
	dw unkImage_002_5000
; Stage 2
	dw $350
	dw unkImage_002_5000
; Stage 3
	dw $640
	dw unkImage_002_5400
; Stage 4
	dw $640
	dw unkImage_002_5400
; Stage 5
	dw $6b0
	dw unkImage_002_5a40
; Stage 6
	dw $6b0
	dw unkImage_002_5a40
; Stage 7
	dw $510
	dw unkImage_002_6d70
; Stage 8
	dw $1a0
	dw unkImage_002_6590

StageTilemapPointers:
; Stage 0
	dw unkData_003_6000
; Stage 1
	dw unkData_003_6020
; Stage 2
	dw unkData_003_6420
; Stage 3
	dw unkData_003_6820
; Stage 4
	dw unkData_003_6c20
; Stage 5
	dw unkData_003_7020
; Stage 6
	dw unkData_003_7420
; Stage 7
	dw unkData_003_7820
; Stage 8
	dw unkData_003_7840
