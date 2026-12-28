SetupPauseScreen:
	ld a, [wCurrentMusicPlaybackSlot]
	call StopAudioPlayback
	ld a, $01
	ld hl, PauseScreenSound
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	xor a
	ld [wPauseRequested], a
	call CopyPauseTilesToBuffer

PauseScreenLoop:
	ld a, [wVBlankOccurred]
	or a
	jr z, PauseScreenLoop

	xor a
	ld [wOAMReady], a
	call UpdateHUDTilemap
	call ReadJoypad
	call BuildShadowOAM
	call UpdateAudio
	call GetCurrentPlaybackStatus
	or a
	jp nz, .nextLoop

	call CheckForSoftReset
	or a
	jp nz, SoftReset

	ld hl, wPauseRequested
	ld a, [hli]
	or a
	jr z, .waitForInitialStartRelease
	ld a, [hli]
	or a
	jr z, .waitForResumePress
	ld a, [hli]
	or a
	jr z, .waitForResumeRelease

	ld a, [wJoypadHeld]
	and $08
	jr z, .resumeGame

	jr .nextLoop

.waitForInitialStartRelease:
	ld a, [wJoypadHeld]
	and $08
	jr nz, .nextLoop

	inc a
	dec hl
	ld [hl], a
	jr .nextLoop

.waitForResumePress:
	ld a, [wJoypadHeld]
	and $08
	jr z, .nextLoop

	dec hl
	ld [hl], a
	jr .nextLoop

.waitForResumeRelease:
	ld a, [wJoypadHeld]
	and $08
	jr nz, .nextLoop

	inc a
	dec hl
	ld [hl], a

.nextLoop:
	xor a
	ld [wVBlankOccurred], a
	jr PauseScreenLoop

.resumeGame:
	ld hl, wPauseRequested
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld [wVBlankOccurred], a
	ld [wcfa2], a
	call CopyScoreTilesToBuffer

	ld a, [wBossMusicMode]
	or a
	jr z, .selectStageMusic

	ld hl, BossMusic
	ld a, [wBossMusicMode]
	dec a
	jr z, .startMusicAndResume

	ld hl, AlternateBossMusic
	jr .startMusicAndResume

.selectStageMusic:
	ld a, [wCurrentStage]
	add a
	ld l, a
	ld h, 0
	ld de, StageMusicPointerTable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

.startMusicAndResume:
	xor a
	call SetupAudioPlayback
	ld [wCurrentMusicPlaybackSlot], a
	jp MainLoop

CopyPauseTilesToBuffer:
	ld de, PauseLabelTiles
	ld hl, wHUDLabelTileBuffer
	ld b, 4
TileBufferLoop:
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, TileBufferLoop
	ret

CopyScoreTilesToBuffer:
	ld hl, wHUDLabelTileBuffer
	ld de, ScoreLabelTiles
	ld b, 6
	ld a, [de]
	ld [hli], a
	inc de
	dec b
	jr nz, TileBufferLoop
	ret
