PowerUpAwardSound::
	db $02, $02
	dwb PowerUpAwardSoundStream1, $05
	dwb PowerUpAwardSoundStream2, $04
	dwb $0000, $00
	dw $0000

PowerUpAwardSoundStream1:
	baseVolume 10
	sweep 8
	dutyCycle 0
	volumeSequencePointer 11
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	alternateVolume 0
	panningMask 3
	note 4, E_, 2
	panningMask 2
	note 4, D_, 2
	panningMask 1
	note 4, C_, 2
	panningMask 3
	note 4, D_, 2
	panningMask 1
	note 4, E_, 2
	panningMask 2
	note 4, A_, 2
	panningMask 3
	volumeSequenceDuration 0
	note 4, G_, 12
	endStream

PowerUpAwardSoundStream2:
	baseVolume 10
	dutyCycle 0
	volumeSequencePointer 11
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	panningMask 3
	note 4, G_, 2
	note 4, F_, 2
	note 4, E_, 2
	note 4, F_, 2
	note 4, G_, 2
	note 4, D_, 2
	note 4, C_, 12
	endStream
