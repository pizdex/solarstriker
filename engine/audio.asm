InitSound::
	call ClearSound
	ld a, %10000000 ; all channels on (again)
	ldh [rNR52], a

	ld a, %01110111 ; max
	ldh [rNR50], a ; channel volume

	ld a, %11111111
	ldh [rNR51], a

; fill wAudioUpdateRunning to wcd86 with zero
	ld hl, wAudioUpdateRunning
	ld de, wCurrentPlaybackSlot
	ld bc, $186
	ld [hl], 0
	call AudioCopyMemorySetup
	ei
	ret

ClearSound:
	di
	ld a, 0
	ldh [rNR50], a ; channel volume

	ld a, %10000000 ; all channels on
	ldh [rNR52], a

	ld a, %00001000
	ldh [rNR12], a ; channel 1 volume
	ldh [rNR22], a ; channel 2 volume
	ldh [rNR42], a ; channel 4 volume

	ld a, %10000000 ; restart sound output
	ldh [rNR14], a ; channel 1 freq hi
	ldh [rNR24], a ; channel 2 freq hi
	ldh [rNR44], a ; channel 4 freq hi

	xor a ; mute
	ldh [rNR32], a ; channel 3 output level

	ld a, %10001111 ; all channels on (useless)
	ldh [rNR52], a

	ld a, %01110111 ; max
	ldh [rNR50], a ; channel volume
	ret

GetPlaybackSlotStatus:
	ld hl, wcc03
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	or a
	ret

SetupAudioPlayback::
; Play music
	or a
	jr nz, SaveAndCheckAudioInputs
	dec a

SaveAndCheckAudioInputs:
	ld [wRequestedPlaybackRepeatCount], a
	ld a, l
	ld [wRequestedAudioPlaybackPointer], a
	ld a, h
	ld [wcd82], a

	di
	call Call_001_49cf
	jr c, FinishAudioPlaybackSetup
	call FindFreePlaybackSlot
	jr c, FinishAudioPlaybackSetup

	call InitAudioSlot
	ld a, [wAllocatedPlaybackSlot]
	or a

FinishAudioPlaybackSetup:
	push af
	ei
	pop af
	ret

Call_001_49cf:
CheckAndReleaseAudioChannels:
	call CheckAudioChannelAvailability
	ret c

	ld e, $00
	ld d, $04
	ld a, [wRequestedAudioPlaybackPointer]
	ld l, a
	ld a, [wcd82]
	ld h, a
	inc hl
	inc hl

CheckAndReleaseAudioChannelsLoop:
	ld a, [hl]
	inc hl
	ld b, [hl]
	inc hl
	ld c, [hl]
	inc hl
	or b
	jr z, CheckAndReleaseAudioChannelsNext

	inc e
	push hl
	ld hl, wChannelPlaybackSlotOwnerTable
	ld b, 0
	add hl, bc
	ld a, [hl]
	pop hl
	or a
	jr z, CheckAndReleaseAudioChannelsNext

	call ReleasePlaybackSlot
	jr CheckAndReleaseAudioChannels

CheckAndReleaseAudioChannelsNext:
	dec d
	jr nz, CheckAndReleaseAudioChannelsLoop
	ld a, e
	or a
	scf
	ret z
	or a
	ret

CheckAudioChannelAvailability:
; SFX related
	ld a, [wRequestedAudioPlaybackPointer]
	ld l, a
	ld a, [wcd82]
	ld h, a
	inc hl
	ld e, [hl]
	ld a, e
	ld [wRequestedAudioPriority], a
	inc e
	inc hl
	ld d, $04

CheckAudioChannelAvailabilityLoop:
	ld a, [hl]
	inc hl
	ld b, [hl]
	inc hl
	ld c, [hl]
	inc hl
	or b
	jr z, CheckAudioChannelAvailabilityNext

	push hl
	ld hl, wChannelPlaybackSlotOwnerTable
	ld b, 0
	add hl, bc
	ld c, [hl]
	ld hl, wcc07
	add hl, bc
	ld a, [hl]
	pop hl
	cp e
	ccf
	ret c

CheckAudioChannelAvailabilityNext:
	dec d
	jr nz, CheckAudioChannelAvailabilityLoop
	or a
	ret

InitAudioSlot:
	ld a, [wAllocatedPlaybackSlot]
	ld e, a
	ld d, 0
	ld hl, wcc03
	add hl, de
	ld [hl], $ff
	ld hl, wcc07
	add hl, de
	ld a, [wRequestedAudioPriority]
	ld [hl], a
	ld a, e
	call GetAudioSlotRecord

	ld a, l
	ld [wCurrentAudioSlotRecordPointer], a
	ld a, h
	ld [wcc03], a
	ld hl, wCurrentPlaybackRecord
	ld de, wcc39
	ld bc, 2
	ld [hl], 0
	call AudioCopyMemorySetup

	ld a, [wRequestedPlaybackRepeatCount]
	ld [wCurrentPlaybackRecord], a
	ld a, [wRequestedAudioPlaybackPointer]
	ld l, a
	ld a, [wcd82]
	ld h, a
	ld a, [hli]
	inc a
	ld [wcc39], a
	ld a, $01
	ld [wcc3a], a
	inc hl
	call InitializeAudioEntries
	call CopyPlaybackRecord
	ret

InitializeAudioEntries:
	ld b, 4
	push hl
	pop de

InitializeAudioEntriesLoop:
	ld a, [de]
	inc de
	ld l, a
	ld a, [de]
	inc de
	ld h, a
	ld a, [de]
	inc de
	ld c, a
	ld a, h
	or l
	jr z, InitializeAudioEntriesMoveNext

	ld a, 5
	sub b
	push de
	push bc
	call InitializeAudioChannel
	pop bc
	pop de
	jr c, InitializeAudioEntriesEnd

InitializeAudioEntriesMoveNext:
	dec b
	jr nz, InitializeAudioEntriesLoop
	or a

InitializeAudioEntriesEnd:
	ret

InitializeAudioChannel:
	ld [wRequestedPlaybackHardwareChannel], a
	ld a, c
	inc a
	ld [wCurrentPlaybackSoftwareChannel], a
	push hl
	call GetAudioChannelRecord
	ld a, l
	ld [wCurrentAudioChannelRecordPointer], a
	ld a, h
	ld [wcc0e], a

	ld hl, wCurrentAudioStreamStartPointer
	ld de, wcc48
	ld bc, 42
	ld [hl], 0
	call AudioCopyMemorySetup

	pop hl
	ld a, l
	ld [wCurrentAudioStreamStartPointer], a
	ld a, h
	ld [wcc48], a
	ld a, [wRequestedPlaybackHardwareChannel]
	ld [wCurrentPlaybackHardwareChannel], a
	ld a, [wCurrentPlaybackSoftwareChannel]
	ld e, a
	ld d, 0
	ld hl, wcc0e
	add hl, de
	ld a, [wAllocatedPlaybackSlot]
	ld [hl], a
	ld hl, wcc14
	add hl, de
	ld [hl], 0
	call PrependChannelToList
	call CopyToAudioChannelWram
	ld a, [wCurrentPlaybackSoftwareChannel]
	or a
	ret

PrependChannelToList:
	call GetChannelListAddress
	ld bc, $0003
	add hl, bc
	push hl
	pop de
	dec hl
	call CopyMemoryBackward
	ld a, [wCurrentPlaybackSoftwareChannel]
	ld [de], a
	ret

GetChannelListAddress:
	ld a, [wCurrentPlaybackHardwareChannel]
	add a
	ld hl, HardwareChannelListAddressTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

HardwareChannelListAddressTable:
	dw wHardwareChannel1List
	dw wHardwareChannel2List
	dw wHardwareChannel3List
	dw wHardwareChannel4List

GetAudioSlotRecord:
	add a
	ld hl, AudioSlotRecordAddressTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

AudioSlotRecordAddressTable:
	dw wcc3b
	dw wcc3e
	dw wcc41
	dw wcc44
	dw wCurrentAudioStreamStartPointer
	dw wcc4a
	dw wcc4d
	dw wcc50

GetAudioChannelRecord:
	add a
	ld hl, AudioChannelRecordAddressTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

AudioChannelRecordAddressTable:
	dw wChannel2_InitialMusicAddress
	dw wChannel3_InitialMusicAddress
	dw wChannel4_InitialMusicAddress

	dw wccf3
	dw wcd1e
	dw wcd49
	dw wSoftwareChannelBeingProcessed
	dw wcd9f

FindFreePlaybackSlot:
	ld b, 4
	ld hl, wPlaybackSlotActiveTable
FindFreePlaybackSlotLoop:
	ld a, [hli]
	or a
	jr z, StoreFreePlaybackSlotIndex
	dec b
	jr nz, FindFreePlaybackSlotLoop
	scf
	ret

StoreFreePlaybackSlotIndex:
	ld a, 5
	sub b
	ld [wAllocatedPlaybackSlot], a
	ret

unk_001_4b72:
	ld b, 6
	ld hl, wChannelPlaybackSlotOwnerTable
FindFreeAudioChannelLoop:
	ld a, [hli]
	or a
	jr z, StoreFreeAudioChannelIndex
	dec b
	jr nz, FindFreeAudioChannelLoop
	scf
	ret

StoreFreeAudioChannelIndex:
	ld a, 7
	sub b
	ld [wCurrentPlaybackSoftwareChannel], a
	ret

LoadPlaybackRecord:
	call GetAudioSlotRecord
	ld a, l
	ld [wCurrentAudioSlotRecordPointer], a
	ld a, h
	ld [wcc03], a
	ld de, wCurrentPlaybackRecord
	ld bc, $0003
	jp AudioCopyMemorySetup

CopyPlaybackRecord:
	ld hl, wCurrentPlaybackRecord
	ld a, [wCurrentAudioSlotRecordPointer]
	ld e, a
	ld a, [wcc03]
	ld d, a
	ld bc, $0003
	jp AudioCopyMemorySetup

LoadAudioChannelRecord:
	call GetAudioChannelRecord
	ld a, l
	ld [wCurrentAudioChannelRecordPointer], a
	ld a, h
	ld [wcc0e], a
	ld de, wCurrentAudioStreamStartPointer
	ld bc, $002b
	jp AudioCopyMemorySetup

CopyToAudioChannelWram:
	ld hl, wCurrentAudioStreamStartPointer
	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld bc, $002b
	jp AudioCopyMemorySetup

StopAudioPlayback::
	or a
	jr nz, ReleasePlaybackSlotWithInterruptsDisabled

ReleaseAllPlaybackSlotsLoop:
	inc a
	cp $05
	ret nc

	push af
	call ReleasePlaybackSlotWithInterruptsDisabled
	pop af
	jr ReleaseAllPlaybackSlotsLoop

ReleasePlaybackSlotWithInterruptsDisabled:
	di
	call ReleasePlaybackSlot
	ei
	ret

ReleasePlaybackSlot:
	or a
	ret z

	cp 5
	ret nc

	ld c, a
	ld b, 0
	ld hl, wcc03
	add hl, bc
	ld [hl], 0
	ld hl, wcc07
	add hl, bc
	ld [hl], 0

	ld b, 6
	ld hl, wChannelPlaybackSlotOwnerTable
	ld de, wSoftwareChannelActivity

ReleasePlaybackSlotChannelsLoop:
	ld a, [hl]
	cp c
	jr nz, ReleasePlaybackSlotChannelsNext

	xor a
	ld [hl], a
	ld [de], a
	ld a, 7
	sub b
	push hl
	push de
	push bc
	call RemoveSoftwareChannelFromHardwareLists
	pop bc
	pop de
	pop hl

ReleasePlaybackSlotChannelsNext:
	inc hl
	inc de
	dec b
	jr nz, ReleasePlaybackSlotChannelsLoop
	ret

RemoveSoftwareChannelFromHardwareLists:
	ld hl, wHardwareChannelBeingSearched
	ld [hl], 1
	ld hl, wHardwareChannel1List
	call RemoveSoftwareChannelFromList
	jr nc, .checkAndReturn

	ld hl, wHardwareChannelBeingSearched
	ld [hl], 2
	ld hl, wHardwareChannel2List
	call RemoveSoftwareChannelFromList
	jr nc, .checkAndReturn

	ld hl, wHardwareChannelBeingSearched
	ld [hl], 4
	ld hl, wHardwareChannel4List
	call RemoveSoftwareChannelFromList
	jr nc, .checkAndReturn

	ld hl, wHardwareChannelBeingSearched
	ld [hl], 3
	ld hl, wHardwareChannel3List
	call RemoveSoftwareChannelFromList
	ret c

	ld a, [hl]
	or a
	ret z

	push af
	call GetAudioChannelRecord

	ld de, 6
	add hl, de
	ld a, [hl]
	call LoadWaveformToWaveRam
	pop af
	jr .return

.checkAndReturn
	ld a, [hl]
	or a
	ret z

.return
	ret

RemoveSoftwareChannelFromList:
	push hl
	ld bc, 3
	ld d, 4
.findChannel
	cp [hl]
	jr z, .silence
	inc hl
	dec bc
	dec d
	jr nz, .findChannel
	scf
	jr .return

.silence:
	call SilenceHardwareChannelIfRemovingHead
	ld e, l
	ld d, h
	inc hl
	ld a, b
	or c
	jr z, .zero
	call AudioCopyMemorySetup

.zero
	xor a
	ld [de], a

.return
	pop hl
	ret

SilenceHardwareChannelIfRemovingHead:
	push bc
	push de
	push hl
	ld a, c
	cp 3
	jr nz, .return
	ld a, [wHardwareChannelBeingSearched]
	call SilenceHardwareChannel

.return
	pop hl
	pop de
	pop bc
	ret

UpdateAudio::
	push af
	ld a, [wAudioUpdateRunning]
	or a
	jr nz, .return

	dec a
	ld [wAudioUpdateRunning], a
	push hl
	push de
	push bc
	call UpdateAudioPlayback
	pop bc
	pop de
	pop hl
	xor a
	ld [wAudioUpdateRunning], a

.return
	pop af
	reti

UpdateAudioPlayback:
	call ProcessPlaybackSlots
	call UpdateChannelVolumeSequences
	call WritePendingAudioRegisters
	ret

ProcessPlaybackSlots:
	ld b, 4
	ld hl, wPlaybackSlotActiveTable
.checkSlot:
	ld a, [hli]
	or a
	jr z, .nextSlot

	ld a, 5
	sub b
	ld [wCurrentPlaybackSlot], a
	push bc
	push hl
	call LoadPlaybackRecord
	call UpdatePlaybackSlot
	call CopyPlaybackRecord
	pop hl
	pop bc

.nextSlot
	dec b
	jr nz, .checkSlot
	ret

UpdatePlaybackSlot:
	ld hl, wcc3a
	dec [hl]
	ret nz

	ld a, [wcc39]
	ld [hl], a
	call CheckPlaybackCompletion
	ret c

	ld a, [wCurrentPlaybackSlot]
	ld c, a
	ld b, $06
	ld hl, wChannelPlaybackSlotOwnerTable
	ld de, wSoftwareChannelActivity

.checkSlot:
	ld a, [hl]
	cp c
	jr nz, .nextSlot

	ld a, [de]
	or a
	jr z, .nextSlot

	push hl
	push de
	push bc
	ld a, $07
	sub b
	ld [wCurrentSoftwareChannelId], a
	call GetAudioChannelRecord
	ld c, l
	ld b, h
	ld a, l
	ld [wCurrentAudioChannelRecordPointer], a
	ld a, h
	ld [wcc0e], a
	call TickAudioChannelStream
	pop bc
	pop de
	pop hl

.nextSlot:
	inc hl
	inc de
	dec b
	jr nz, .checkSlot
	ret

TickAudioChannelStream:
	ld a, [wCurrentSoftwareChannelId]
	dec a
	ld e, a
	ld d, 0
	ld hl, $001b
	add hl, bc
	ld a, [hl]
	or a
	jr nz, .checkStreamTimer

	ld hl, $000a
	add hl, bc
	ld a, [hl]
	or a
	jr z, .checkStreamTimer

	dec [hl]
	jr nz, .checkStreamTimer

	ld hl, $000e
	add hl, bc
	ld [hl], a

.checkStreamTimer:
	ld hl, $000b
	add hl, bc
	dec [hl]
	ret nz

	ld hl, wSoftwareChannelRegisterUpdatePending
	add hl, de
	ld [hl], $ff

ReadNextAudioStreamEntry:
; Get music byte
	ld a, [wCurrentAudioChannelRecordPointer]
	ld c, a
	ld a, [wcc0e]
	ld b, a
	ld hl, $0002
	add hl, bc
	ld a, [hl]
	inc hl
	push hl
	ld h, [hl]
	ld l, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld [wAudioStreamArgument], a
	ld a, h
	ld e, l
	pop hl
	ld [hld], a
	ld [hl], e
	ld a, d
; music commands?
	cp $b0
	jp nc, DispatchAudioCommand
	cp $a0
	jp nc, HandleCountedAudioJump
	cp $90
	jp nc, HandleAudioLoop

	ld e, $80
	ld hl, $001b
	add hl, bc
	ld a, [hl]
	or a
	jr z, .setPeriodHigh
	ld e, $c0

.setPeriodHigh:
	ld hl, $002a
	add hl, bc
	ld a, [hl]
	and $07
	or e
	ld [hl], a
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	cp $04
	jr z, SetNoiseNote

	ld a, d
	and $f0
	jr z, InitializeRestVolume

	call GetAudioFrequencyEntry
	ld a, [hli]
	push hl
	ld hl, $0029
	add hl, bc
	ld [hli], a
	ld a, [hl]
	and $f8
	pop hl
	or [hl]
	ld hl, $002a
	add hl, bc
	ld [hl], a
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	ld [wAudioVolumeTemp], a
	call WriteWaveChannelPitch
	jr InitializeNoteSequences

WriteWaveChannelPitch:
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	cp $03
	ret nz

	ld hl, $0029
	add hl, bc
	ld a, [hli]
	ldh [rNR33], a
	ld a, [hl]
	and %01111111
	ldh [rNR34], a
	ret

GetAudioFrequencyEntry:
; Calculates frequency table address based off of note.
; d = note

	; keep hi nybble
	ld a, d
	swap a
	and $0f
	; multiply (a - 1) by 12
	dec a
	add a
	add a
	ld e, a
	add a
	add e
	ld e, a

	; keep lo nybble
	ld a, d
	and $0f
	add e
	ld e, a
	ld hl, 5
	add hl, bc
	ld a, [hl]
	add e
	ld l, a
	ld h, 0
	add hl, hl ; each frequency is 2 bytes
	ld de, AudioFrequencyTable
	add hl, de
	ret
