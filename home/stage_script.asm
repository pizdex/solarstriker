InitializeStageEventReader:
	xor a
	ld hl, wStageEventPointer
	ld [hli], a
	ld a, $d8
	ld [hl], a
	ld de, ScheduleStageEvents
	jp SetCallbackAndDispatch

ScheduleStageEvents:
	ld hl, wStageEventPointer
	ld a, [hli]
	ld b, [hl]
	ld c, a
	ld hl, wStageTickCounter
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
	jp z, RemoveCurrentCallback
	dec a
	jp z, RequestNextStage

	inc a
	push bc
	add a
	ld l, a
	ld h, 0
	ld de, StageEventCallbackTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call FindFreeCallbackSlot

	pop bc
	ld hl, wScriptParamHighNibble
	inc bc
	ld e, $02
UnpackStageEventParameters:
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
	jr nz, UnpackStageEventParameters

	ld hl, wStageEventPointer
	ld a, c
	ld [hli], a
	ld [hl], b
	ld hl, wScriptParamLowNibble
	ld b, [hl]
	ld a, [wSecondStageEventParamMask]
	and b
	ld [hl], a
	jp AdvanceToNextCallback

IncreaseScrollSpeed:
	ld a, [wBossEncounterEnding]
	or a
	jp nz, RemoveCurrentCallback

	ld hl, rSCY
	dec [hl]
	jp AdvanceToNextCallback

DisableBackgroundScroll:
	ld a, $01
	ld [wDisableBackgroundScroll], a
	jp RemoveCurrentCallback

EnableBackgroundScroll:
	xor a
	ld [wDisableBackgroundScroll], a
	jp RemoveCurrentCallback

SetAlternatePlayerExitFlag:
	ld a, $01
	ld [wcac8], a
	jp RemoveCurrentCallback

ActivateBoss:
	ld a, $01
	ld [wBossActive], a
	jp RemoveCurrentCallback

SetStageReady:
	ld a, $01
	ld [wStageReady], a
	xor a
	ld [wBossEncounterEnding], a
	jp RemoveCurrentCallback

StartAlternateBossAudio:
	ld hl, wBossMusicMode
	inc [hl]
	ld hl, AlternateBossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	jp RemoveCurrentCallback

StartBossAudio:
	ld hl, BossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	ld a, $01
	ld [wBossMusicMode], a
	jp RemoveCurrentCallback

StopStageAudio:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	jp RemoveCurrentCallback

RequestNextStage:
	ld a, $01
	ld [wNextStageRequested], a
	ld hl, wCurrentStage
	inc [hl]
	ld hl, wcc40
	ld bc, $200
	call ZeroFill
	jp RemoveCurrentCallback

CopyStageTileGraphicsToVram:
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

LoadStageDataToWram:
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
	ld de, StageEventDataPointerTable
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

StageBackgroundDataTable:
; Stage 0
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_0
; Stage 1
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_1
; Stage 2
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_2
; Stage 3
	dw BackgroundBlockDefinitions_1
	dw BackgroundMap_3
; Stage 4
	dw BackgroundBlockDefinitions_1
	dw BackgroundMap_4
; Stage 5
	dw BackgroundBlockDefinitions_2
	dw BackgroundMap_5
; Stage 6
	dw BackgroundBlockDefinitions_2
	dw BackgroundMap_6
; Stage 7
	dw BackgroundBlockDefinitions_3
	dw BackgroundMap_7
; Stage 8
	dw BackgroundBlockDefinitions_4
	dw BackgroundMap_8

StageTileGraphicsTable:
; Length, Address
; Stage 0
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 1
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 2
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 3
	dw $640
	dw Stage3And4BackgroundTileGraphics
; Stage 4
	dw $640
	dw Stage3And4BackgroundTileGraphics
; Stage 5
	dw $6b0
	dw Stage5And6BackgroundTileGraphics
; Stage 6
	dw $6b0
	dw Stage5And6BackgroundTileGraphics
; Stage 7
	dw $510
	dw Stage7BackgroundTileGraphics
; Stage 8
	dw $1a0
	dw Stage8BackgroundTileGraphics

StageEventDataPointerTable:
; Stage 0
	dw Stage0EventStream
; Stage 1
	dw Stage1EventStream
; Stage 2
	dw Stage2EventStream
; Stage 3
	dw Stage3EventStream
; Stage 4
	dw Stage4EventStream
; Stage 5
	dw Stage5EventStream
; Stage 6
	dw Stage6EventStream
; Stage 7
	dw Stage7EventStream
; Stage 8
	dw Stage8EventStream
