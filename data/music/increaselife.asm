ExtraLifeSound::
; Increase life tune
	db $03, $02
	dwb ExtraLifeSoundStream1, $04
	dwb ExtraLifeSoundStream2, $05
	dwb $0000, $00
	dw $0000

ExtraLifeSoundStream1:
	; right ear
	baseVolume 15
	sweep 8
	dutyCycle 64
	volumeSequencePointer 14
	volumeSequenceInterval 3
	volumeSequenceDuration 1
	alternateVolume 1
	panningMask 1
	note 4, E_, 2
	note 4, C_, 2
	note 4, G_, 2
	note 4, B_, 2
	note 5, C_, 2
	note 5, D_, 2
	note 5, G_, 12
	endStream

ExtraLifeSoundStream2:
; left ear
	baseVolume 15
	dutyCycle 64
	volumeSequencePointer 14
	volumeSequenceInterval 3
	volumeSequenceDuration 1
	alternateVolume 1
	panningMask 2
	note 4, C_, 2
	note 3, G_, 2
	note 4, E_, 2
	note 4, G_, 2
	note 4, G_, 2
	note 4, B_, 2
	note 5, C_, 12
	endStream
