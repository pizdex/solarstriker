PauseScreenSound::
	db $02, $02
	dwb PauseScreenSoundStream1, $00
	dwb PauseScreenSoundStream2, $01
	dwb $0000, $02
	dw $0000

PauseScreenSoundStream1:
; right ear
	baseVolume 15
	sweep 8
	dutyCycle 128
	volumeSequencePointer 12
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	alternateVolume 3
	panningMask 1
	note 3, C_, 2
	note 3, E_, 2
	note 3, G_, 2
	note 3, G_, 2
	note 4, C_, 8
	rest 8
	alternateVolume 1
	rest 8
	panningMask 0
	endStream

PauseScreenSoundStream2:
; left ear
	baseVolume 15
	dutyCycle 128
	volumeSequencePointer 12
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	alternateVolume 3
	panningMask 2
	note 3, G_, 2
	note 4, C_, 2
	note 4, E_, 2
	note 4, E_, 2
	note 4, G_, 6
	rest 8
	alternateVolume 1
	rest 8
	panningMask 0
	endStream
