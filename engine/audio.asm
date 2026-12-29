INCLUDE "data/audio_tables.asm"

InitSound::
	call ClearSound
	ld a, %10000000 ; all channels on (useless)
	ldh [rNR52], a

	ld a, %01110111 ; max
	ldh [rNR50], a ; channel volume

	ld a, %11111111
	ldh [rNR51], a

; Init audio area with zero
	ld hl, wAudio
	ld de, wAudio + 1
	ld bc, $186
	ld [hl], 0
	call CopyBytesAF
	ei
	ret

ClearSound:
	di
	ld a, 0
	ldh [rNR50], a ; channel volume

	ld a, %10000000 ; all channels on
	ldh [rNR52], a

	ld a, %00001000
	ldh [rNR12], a
	ldh [rNR22], a
	ldh [rNR42], a

	ld a, %10000000 ; restart sound output
	ldh [rNR14], a
	ldh [rNR24], a
	ldh [rNR44], a

	xor a ; mute
	ldh [rNR32], a

	ld a, %10001111 ; all channels on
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
	call CheckAndReleaseAudioChannels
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
	call CopyBytesAF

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
	call CopyBytesAF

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
	call CopyBytesAF_Decrement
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
	jp CopyBytesAF

CopyPlaybackRecord:
	ld hl, wCurrentPlaybackRecord
	ld a, [wCurrentAudioSlotRecordPointer]
	ld e, a
	ld a, [wcc03]
	ld d, a
	ld bc, $0003
	jp CopyBytesAF

LoadAudioChannelRecord:
	call GetAudioChannelRecord
	ld a, l
	ld [wCurrentAudioChannelRecordPointer], a
	ld a, h
	ld [wcc0e], a
	ld de, wCurrentAudioStreamStartPointer
	ld bc, $002b
	jp CopyBytesAF

CopyToAudioChannelWram:
	ld hl, wCurrentAudioStreamStartPointer
	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld bc, $002b
	jp CopyBytesAF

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
	call CopyBytesAF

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

	call GetFrequency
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

GetFrequency:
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
	ld de, FrequencyTable_Octave2
	add hl, de
	ret

InitializeRestVolume:
	ld hl, $0008
	add hl, bc
	ld a, [hl]
	ld [wAudioVolumeTemp], a
	ld hl, $000a
	add hl, bc
	ld [hl], $00
	ld a, $01
	ld hl, $000e
	add hl, bc
	ld [hl], a
	jr SetNoteVolumeAndDuration

SetNoiseNote:
	ld a, d
	and $ff
	jr z, InitializeRestVolume

	ld hl, unkData_001_492a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hl]
	cp $e0
	jr c, .setNoise
	xor a

.setNoise
	ld hl, $0029
	add hl, bc
	ld [hl], a
	ld hl, $0014
	add hl, bc
	ld [hl], $00
	ld hl, $0007
	add hl, bc
	ld a, [hl]
	ld [wAudioVolumeTemp], a

InitializeNoteSequences:
	ld hl, $0009
	add hl, bc
	ld h, [hl]
	ld a, [wAudioStreamArgument]
	sub h
	jr z, .setOne
	jr nc, .initializeSequences

.setOne
	ld a, $01

.initializeSequences
	ld hl, $000a
	add hl, bc
	ld [hl], a
	ld a, $01
	ld hl, $000e
	add hl, bc
	ld [hl], a
	ld hl, $0018
	add hl, bc
	ld [hl], a
	ld hl, $0015
	add hl, bc
	ld a, [hl]
	ld hl, $0016
	add hl, bc
	ld [hl], a
	xor a
	ld hl, $000f
	add hl, bc
	ld [hl], a
	ld hl, $0012
	add hl, bc
	ld [hl], a
	ld hl, $0014
	add hl, bc
	ld a, [hl]
	add a
	ld hl, AudioPitchSequenceTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld e, [hl]
	ld hl, $0019
	add hl, bc
	ld [hli], a
	ld [hl], e

SetNoteVolumeAndDuration:
	ld a, [wAudioStreamArgument]
	ld hl, $000b
	add hl, bc
	ld [hl], a
	push bc
	ld hl, $0004
	add hl, bc
	ld c, [hl]
	ld a, [wAudioVolumeTemp]
	call EncodeAudioVolume
	ld e, b
	pop bc
	ld hl, $000c
	add hl, bc
	ld a, [hl]
	or a
	ld a, e
	jr nz, .storeVolume

	ld hl, $0013
	add hl, bc
	ld a, [hl]
	or e

.storeVolume:
	ld hl, $0028
	add hl, bc
	ld [hl], a
	ret

EncodeAudioVolume:
	swap a
	and $f0
	ld b, a
	ld a, c
	cp $03
	jr nz, .return

	ld a, b
	rlca
	rlca
	and $03
	push hl
	ld hl, WaveChannelVolumeTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld b, [hl]
	pop hl

.return
	ld a, b
	ret

WaveChannelVolumeTable:
	db $00, $60, $40, $20

HandleCountedAudioJump:
	and $0f
	jp z, .checkArgument

	ld e, a
	ld hl, $001c
	add hl, bc
	ld a, [hl]
	or a
	jr z, .setRepeatCounter
	dec [hl]
	jr nz, .checkArgument
	jp ReadNextAudioStreamEntry

.setRepeatCounter:
	ld [hl], e

.checkArgument:
	ld a, [wAudioStreamArgument]
	ld l, a
	ld h, 0
	cp $80
	jr c, .reposition
	dec h

.reposition:
	add hl, hl
	ld e, l
	ld d, h
	ld hl, $0002
	add hl, bc
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	dec hl
	dec hl
	add hl, de
	ld a, h
	ld e, l
	pop hl
	ld [hld], a
	ld [hl], e
	jp ReadNextAudioStreamEntry

HandleAudioLoop:
	and $0f
	jp z, Jump_001_4f64

	ld [wAudioLoopRepeatCountTemp], a
	ld hl, $0002
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, $001d
	add hl, bc
	ld c, $00

.checkEntry:
	ld a, [hli]
	cp e
	jr nz, .nextEntry

	ld a, [hl]
	cp d
	jr z, .decrementLoopCounter

.nextEntry:
	inc hl
	inc c
	ld a, c
	cp $03
	jr c, .checkEntry

	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld hl, $001d
	add hl, de
	ld c, $00

.findFreeLoopSlot:
	ld a, [hli]
	or [hl]
	jr z, .storePointer

	inc hl
	inc c
	ld a, c
	cp $03
	jr c, .findFreeLoopSlot
	jp ReadNextAudioStreamEntry

.storePointer:
	push hl
	ld hl, $0002
	add hl, de
	ld a, [hli]
	ld b, [hl]
	pop hl
	ld [hl], b
	dec hl
	ld [hl], a
	ld b, 0
	ld hl, $0023
	add hl, de
	add hl, bc
	ld a, [wAudioLoopRepeatCountTemp]
	ld [hl], a
	jr HandleAudioLoop.checkArgument

.decrementLoopCounter:
	ld b, 0
	ld a, [wCurrentAudioChannelRecordPointer]
	ld e, a
	ld a, [wcc0e]
	ld d, a
	ld hl, $0023
	add hl, de
	add hl, bc
	dec [hl]
	jr z, HandleAudioLoop.clearPointer

Jump_001_4f64:
HandleAudioLoop.checkArgument:
	ld a, [wAudioStreamArgument]
	ld l, a
	ld h, 0
	cp $80
	jr c, HandleAudioLoop.newPointer
	dec h

HandleAudioLoop.newPointer:
	ld a, [wCurrentAudioChannelRecordPointer]
	ld c, a
	ld a, [wcc0e]
	ld b, a
	add hl, hl
	ld e, l
	ld d, h
	ld hl, $0002
	add hl, bc
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	dec hl
	dec hl
	add hl, de
	ld a, h
	ld e, l
	pop hl
	ld [hld], a
	ld [hl], e
	jp ReadNextAudioStreamEntry

HandleAudioLoop.clearPointer:
	ld a, c
	add a
	ld c, a
	ld b, 0
	ld hl, $001d
	add hl, de
	add hl, bc
	ld [hl], 0
	inc hl
	ld [hl], 0
	jp ReadNextAudioStreamEntry

DispatchAudioCommand:
	ld hl, ReadNextAudioStreamEntry
	push hl

	cp $ed
	ret c

; Get index from table
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	add a
	ld hl, AudioCommandTables - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a

	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, d
	cpl
	add a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z

	ld a, [wAudioStreamArgument]
	ld d, a
	jp hl

INCLUDE "data/audio_command_tables.asm"

AudioCmd_StopPlayback:
	pop hl
	ld a, [wCurrentSoftwareChannelId]
	ld e, a
	ld d, 0
	ld hl, wcc14
	add hl, de
	ld [hl], 0
	ld hl, wcc20
	add hl, de
	ld [hl], 0
	call SilenceHardwareChannelFromRecord
	xor a
	ld hl, $0007
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetBaseVolume:
	and $0f
	ld hl, $0007
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetAlternateVolume:
	and $0f
	ld hl, $0008
	add hl, bc
	ld [hl], a
	ret

StoreVolumeSequencePointer:
	and $0f
	ld hl, $000c
	add hl, bc
	ld [hl], a
	ret z

	add a
	add a
	add a
	ld de, $47fb
	add e
	ld e, a
	ld a, $00
	adc d
	ld d, a
	ld hl, $0010
	add hl, bc
	ld [hl], e
	inc hl
	ld [hl], d
	ret

AudioCmd_SetVolumeLowBits:
	and $0f
	ld hl, $0013
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetVolumeSequenceInterval:
	ld hl, $000d
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetLengthPreserveDuty:
	ld hl, $0004
	add hl, bc
	ld a, [hl]
	cp $03
	ld a, d
	jr z, .return

	and $3f
	ld d, a
	ld hl, $0027
	add hl, bc
	ld a, [hl]
	and $c0
	or d

.return:
	ld [hl], a
	ret

AudioCmd_SetVolumeSequenceDurationShortening:
	ld hl, $0009
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceIndex:
	and $0f
	ld hl, $0014
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceStepInterval:
	and $0f
	ld hl, $0017
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetPitchSequenceStartDelay:
	ld hl, $0015
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetSweep:
	ld hl, $0026
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetDutyCycle:
	and $c0
	ld d, a
	ld hl, $0027
	add hl, bc
	ld a, [hl]
	and $3f
	or d
	ld [hl], a
	ret

StoreWaveformIndexThenLoad:
	and $0f
	ld hl, $0006
	add hl, bc
	ld [hl], a

LoadWaveformToWaveRam:
	swap a
	ld hl, AudioWaveformTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld de, AUD3WAVERAM
	ld bc, $10
	jp CopyBytesAF

AudioCmd_SetMasterVolume:
	ldh [rNR50], a
	ret

AudioCmd_SetPanningMask:
	ld hl, $0004
	add hl, bc
	ld e, [hl]
	jp StoreAudioPanningMask

AudioCmd_SetLengthMode:
	ld hl, $001b
	add hl, bc
	ld [hl], a
	ret

AudioCmd_SetNoteIndexOffset:
	ld hl, $0005
	add hl, bc
	ld [hl], a
	ret

UpdateChannelVolumeSequences:
	ld c, 0
	ld hl, wcc7e
	ld de, wSoftwareChannelActivity
.checkChannel:
	push de
	push hl
	ld a, [de]
	or a
	jr z, .nextChannel

	ld a, [hli]
	or a
	jr z, .nextChannel

	ld b, a
	ld a, [hli]
	dec [hl]
	jr nz, .nextChannel

	ld [hl], a
	push bc
	ld a, c
	ld [wSoftwareChannelBeingProcessed], a
	call UpdateChannelVolumeSequence
	pop bc

.nextChannel:
	pop hl
	ld de, $002b
	add hl, de
	pop de
	inc de
	inc c
	ld a, c
	cp 6
	jr c, .checkChannel
	ret

UpdateChannelVolumeSequence:
	ld e, l
	ld d, h
	ld hl, $fffa
	add hl, de
	ld c, [hl]
	ld hl, $fffc
	add hl, de
	ld a, [hl]
	or a
	ld a, c
	jr z, .checkBaseVolume

	ld hl, $0001
	add hl, de
	ld a, [hl]
	cp $10
	jr c, .getPointer

	ld a, $0f

.getPointer:
	ld c, a
	inc a
	ld [hl], a
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, c
	srl a
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [hl]
	bit 0, c
	jr nz, .clearTopNibble

	swap a

.clearTopNibble:
	and $0f

.checkBaseVolume:
	ld c, a
	ld hl, $fff9
	add hl, de
	ld a, [hl]
	and $0f
	add c
	sub $0f
	ld b, 0
	jr c, .storeVolume

	ld hl, $fff6
	add hl, de
	ld c, [hl]
	call EncodeAudioVolume

.storeVolume:
	ld hl, $001a
	add hl, de
	ld a, [hl]
	and $0f
	or b
	push hl
	ld hl, $001a
	add hl, de
	cp [hl]
	ld [hl], a
	pop hl
	ret z

	ld [hl], a
	inc hl
	inc hl
	set 7, [hl]
	ld a, [wSoftwareChannelBeingProcessed]
	ld c, a
	ld b, 0
	ld hl, wSoftwareChannelRegisterUpdatePending
	add hl, bc
	ld [hl], $ff
	ret

UnidentifiedData_51D7:
	cp $fd
	ei
	rst $30

UpdateChannelPitchSequences:
	ld c, $00
	ld hl, wcc86
	ld de, wSoftwareChannelActivity

.checkChannel:
	push de
	push hl
	ld a, [de]
	or a
	jr z, .nextChannel

	ld a, [hli]
	or a
	jr z, .nextChannel

	inc hl
	ld a, [hl]
	or a
	jr z, .tickStepCountdown

	dec [hl]
	jr .nextChannel

.tickStepCountdown:
	inc hl
	ld a, [hli]
	dec [hl]
	jr nz, .nextChannel

	ld [hl], a
	push bc
	ld a, c
	ld [wSoftwareChannelBeingProcessed], a
	call UpdateChannelPitchSequence
	pop bc

.nextChannel:
	pop hl
	ld de, $002b
	add hl, de
	pop de
	inc de
	inc c
	ld a, c
	cp $06
	jr c, .checkChannel
	ret

UpdateChannelPitchSequence:
	inc hl
	ld e, l
	ld d, h
	ld l, e
	ld h, d
	ld c, [hl]
	inc hl
	ld b, [hl]

.readDelta:
	ld a, [bc]
	inc bc
	ld [hl], b
	dec hl
	ld [hl], c
	cp $80
	jr nz, .applyDelta

	push hl
	ld hl, $fffb
	add hl, de
	ld a, [hl]
	add a
	ld hl, AudioPitchSequenceTable
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop hl
	inc hl
	jr .readDelta

.applyDelta:
	or a
	ret z

	ld hl, $0010
	add hl, de
	ld b, 0
	cp $80
	jr c, .addDelta

	dec b

.addDelta:
	add [hl]
	ld [hl], a
	inc hl
	ld a, b
	adc [hl]
	and $07
	ld b, a
	ld a, [hl]
	and $c0
	or b
	ld [hl], a
	dec hl
	push hl
	ld a, [wSoftwareChannelBeingProcessed]
	add a
	ld hl, $526e
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld c, [hl]
	inc hl
	ld b, [hl]
	pop hl
	ld a, [hl]
	ld [bc], a
	inc bc
	inc hl
	ld a, [hl]
	ld [bc], a
	ret


	inc de
	rst $38
	jr @+$01

	dec e
	rst $38
	ld [hli], a
	rst $38

WritePendingAudioRegisters:
	ld a, $80
	xor a
	ld [wAudioPanningAccumulator], a
	ld c, $00
	ld hl, wHardwareChannel1List

.checkChannel:
	ld a, [hl]
	or a
	jr z, .nextChannel

	ld b, a
	push hl
	ld hl, wcc1a
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [wAudioPanningAccumulator]
	or [hl]
	ld [wAudioPanningAccumulator], a
	ld a, b
	ld hl, wcc20
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld a, [hl]
	or a
	jr z, .restoreThenNext

	ld [hl], $00
	push bc
	ld a, b
	call GetAudioChannelRecord
	push hl
	ld de, $0026
	add hl, de
	ld a, c
	call UpdateHardwareChannelRegisters
	pop hl
	ld de, $002a
	add hl, de
	res 7, [hl]
	pop bc

.restoreThenNext:
	pop hl

.nextChannel:
	ld de, $0004
	add hl, de
	inc c
	ld a, c
	cp $04
	jr c, .checkChannel

	ld a, [wAudioPanningAccumulator]
	ldh [rNR51], a
	ret

UpdateHardwareChannelRegisters:
	push bc
	push af
	ld e, l
	ld d, h
	inc de
	inc de
	ld c, a
	ld a, [de]
	push af
	ld a, c
	cp $02
	jr nz, .getAddress

	push af
	ldh a, [rNR30]
	and $7f
	ldh [rNR30], a
	pop af

.getAddress:
	push hl
	and $03
	ld c, a
	add a
	add c
	ld hl, $5320
	add l
	ld l, a
	ld a, $00
	adc h
	ld h, a
	ld e, [hl]
	inc hl
	ld d, [hl]
	inc hl
	ld c, [hl]
	ld b, 0
	pop hl
	ld a, c
	cp $04
	jr nz, .update

	inc hl

.update:
	pop af
	and $f0
	jr nz, .copy

.copy:
	call CopyBytesAF
	ld a, $77
	ldh [rNR50], a
	pop af
	cp $02
	jr nz, .return

	ldh a, [rNR52]
	or $04
	ld a, $80
	ldh [rNR30], a
	ld a, $77
	ldh [rNR50], a

.return:
	pop bc
	ret

HardwareChannelRegisterCopyTable:
	db $10, $ff, $05, $16, $ff, $04, $1a, $ff, $05, $20, $ff, $04

CheckPlaybackCompletion:
	ld a, [wCurrentPlaybackSlot]
	ld c, a
	ld b, $06
	ld hl, wChannelPlaybackSlotOwnerTable
	ld de, wSoftwareChannelActivity

.checkSlot:
	ld a, [hli]
	cp c
	jr nz, .nextSlot

	ld a, [de]
	or a
	ret nz

.nextSlot:
	inc de
	dec b
	jr nz, .checkSlot

	ld a, [wCurrentPlaybackRecord]
	or a
	jr z, CheckPlaybackCompletion.endPlayback

	cp $ff
	jr z, .repeatPlayback

	dec a
	ld [wCurrentPlaybackRecord], a

.repeatPlayback:
	call RestartPlaybackSlotChannels

Call_001_5354:
	or a
	ret

CheckPlaybackCompletion.endPlayback:
	ld a, [wCurrentPlaybackSlot]
	call ReleasePlaybackSlot
	scf
	ret

RestartPlaybackSlotChannels:
	ld a, [wCurrentPlaybackSlot]
	ld c, a
	ld b, 6
	ld hl, wChannelPlaybackSlotOwnerTable
.checkChannel:
	ld a, [hl]
	cp c
	jr nz, .nextChannel

	ld a, 7
	sub b
	push hl
	push bc
	call RestartSoftwareChannelPlayback
	pop bc
	pop hl

.nextChannel
	inc hl
	dec b
	jr nz, .checkChannel
	ret

RestartSoftwareChannelPlayback:
	ld [wCurrentSoftwareChannelId], a
	call LoadAudioChannelRecord

	ld a, [wCurrentAudioStreamStartPointer]
	ld [wcc49], a
	ld a, [wcc48]
	ld [wcc4a], a

	ld hl, wcc4c
	ld de, wcc4d
	ld bc, $25
	ld [hl], 0
	call CopyBytesAF

	ld a, 0
	ld [wcc50], a

	ld a, 2
	ld [wcc54], a
	ld a, 2
	ld [wcc5e], a

	ld a, 40
	ld [wcc5c], a

	ld a, 15
	ld [wcc4e], a

	ld a, 1
	ld [wcc52], a
	ld [wcc55], a

	ld a, [wCurrentPlaybackHardwareChannel]
	ld e, a
	ld a, 3
	call StoreAudioPanningMask

	xor a
	call StoreVolumeSequencePointer

	ld a, 8
	ld [wcc6d], a
	ld a, [wCurrentPlaybackHardwareChannel]
	cp 3
	jr nz, .setVolume

	ld a, $80
	ld [wcc6d], a
	xor a
	call StoreWaveformIndexThenLoad

.setVolume:
	ld a, [wCurrentPlaybackHardwareChannel]
	add a
	ld hl, AudioChannelVolumeRegisterTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld a, [hli]
	ld h, [hl]
	ld l, a

	ld a, 0
	ldh [rNR50], a
	ld [hl], %00001000
	ld a, %01110111
	ldh [rNR50], a

	ld a, [wCurrentSoftwareChannelId]
	ld hl, wcc14
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld [hl], $ff
	call CopyToAudioChannelWram
	ret

AudioChannelVolumeRegisterTable:
	dw rNR12
	dw rNR22
	dw rNR32
	dw rNR42

StoreAudioPanningMask:
	and $03
	ld d, a
	rrca
	swap a
	or d
	and $11
	ld d, a
	ld a, e

.loop:
	dec a
	jr z, .storeMask

	rlc d
	jr .loop

.storeMask:
	ld a, [wCurrentSoftwareChannelId]
	ld hl, wcc1a
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	ld [hl], d
	ret

SilenceHardwareChannelFromRecord:
	ld hl, 4
	add hl, bc
	ld a, [hl]
; fallthrough

SilenceHardwareChannel:
	add a
	ld hl, AudioChannelControlRegisterTable - 2
	add l
	ld l, a
	ld a, 0
	adc h
	ld h, a
	push hl

; Channel volume
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, 0 ; Mute
	ldh [rNR50], a
	ld [hl], %00001000
	ld a, %01110111
	ldh [rNR50], a

; Channel freq hi
	pop de
	ld hl, 8
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld [hl], %10000000
	ret

AudioChannelControlRegisterTable:
	dw rNR12
	dw rNR22
	dw rNR32
	dw rNR42

	dw rNR14
	dw rNR24
	dw rNR34
	dw rNR44
