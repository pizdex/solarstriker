TitleScreenMusic::
	db $03, $00
	dwb TitleScreenMusicStream1, $00
	dwb TitleScreenMusicStream2, $01
	dwb TitleScreenMusicStream3, $02
	dw $0000

TitleScreenMusicStream1:
; switches left to right after each note
; loops forever
	baseVolume 6
	dutyCycle 0
	volumeSequencePointer 15
	volumeSequenceInterval 2
	pitchSequence 1
	pitchSequenceInterval 3
	pitchSequenceDelay 8
	volumeSequenceDuration 1
	alternateVolume 2
	panningMask 1
	baseVolume 10
	note 5, C_, 1
	baseVolume 6
	note 5, C_, 1
	panningMask 2
	baseVolume 3
	note 5, C_, 1
	baseVolume 1
	note 5, C_, 1
	baseVolume 10
	note 5, C_, 1
	baseVolume 6
	note 5, C_, 1
	panningMask 1
	baseVolume 3
	note 5, C_, 1
	baseVolume 1
	note 5, C_, 1
	countedJump 0, -19
	endStream

TitleScreenMusicStream2:
; loops forever
	baseVolume 8
	dutyCycle 0
	volumeSequencePointer 15
	volumeSequenceInterval 2
	volumeSequenceDuration 1
	alternateVolume 2
	panningMask 3
	note 3, D_, 32
	note 3, D#, 32
	note 3, E_, 32
	note 3, F_, 32
	countedJump 0, -4
	endStream

TitleScreenMusicStream3:
; also loops forever
	baseVolume 15
	waveform 1
	volumeSequencePointer 12
	volumeSequenceInterval 4
	volumeSequenceDuration 1
	alternateVolume 1
	panningMask 3
	note 2, C_, 8
	note 2, C_, 8
	note 2, C_, 8
	note 2, C_, 2
	note 2, C_, 2
	note 2, C_, 2
	rest 2
	countedJump 0, -7
	endStream
