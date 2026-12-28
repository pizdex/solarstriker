InitializeStageEventReader:
	xor a
	ld hl, wStageEventPointer
	ld [hli], a
	ld a, $d8
	ld [hl], a
	ld de, .scheduleStageEvents
	jp SetCallbackAndDispatch

.scheduleStageEvents:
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
	jp z, NextStage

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
.unpackStageEventParameters:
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
	jr nz, .unpackStageEventParameters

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

.increaseScrollSpeed:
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

.enableBackgroundScroll:
	xor a
	ld [wDisableBackgroundScroll], a
	jp RemoveCurrentCallback

SetAlternatePlayerExitFlag:
	ld a, $01
	ld [wcac8], a
	jp RemoveCurrentCallback

.activateBoss:
	ld a, $01
	ld [wBossActive], a
	jp RemoveCurrentCallback

.setStageReady:
	ld a, $01
	ld [wStageReady], a
	xor a
	ld [wBossEncounterEnding], a
	jp RemoveCurrentCallback

.startAlternateBossAudio:
	ld hl, wBossMusicMode
	inc [hl]
	ld hl, AlternateBossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	jp RemoveCurrentCallback

.startBossAudio:
	ld hl, BossMusic
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	ld a, $01
	ld [wBossMusicMode], a
	jp RemoveCurrentCallback

.stopStageAudio:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	jp RemoveCurrentCallback

NextStage:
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

INCLUDE "data/stage_tables.asm"
