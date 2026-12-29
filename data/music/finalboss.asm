AlternateBossMusic::
	db $03, $00
	dwb $0000, $00
	dwb AlternateBossMusicStream2, $01
	dwb AlternateBossMusicStream3, $02
	dwb AlternateBossMusicStream4, $03

AlternateBossMusicStream2:
	baseVolume 10
	sweep 8
	dutyCycle 0
	volumeSequencePointer 1
	volumeSequenceInterval 3
	masterVolume 119
	volumeSequenceDuration 1
	alternateVolume 1
	panningMask 3
	noteIndexOffset 0
	note 2, E_, 4
	note 2, E_, 4
	note 2, G_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A#, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, G_, 4
	note 2, E_, 4
	loop 1, -17
	noteIndexOffset 5
	note 2, E_, 4
	note 2, E_, 4
	note 2, G_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A#, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, A_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, G_, 4
	note 2, E_, 4
	loop 1, -16
	countedJump 0, -36
	endStream

AlternateBossMusicStream3:
	baseVolume 11
	volumeSequencePointer 15
	volumeSequenceInterval 3
	waveform 1
	volumeSequenceDuration 1
	alternateVolume 1
	panningMask 3
	noteIndexOffset 0
	note 1, E_, 4
	note 1, E_, 4
	note 1, G_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A#, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, G_, 4
	note 1, E_, 4
	loop 1, -17
	noteIndexOffset 5
	note 1, E_, 4
	note 1, E_, 4
	note 1, G_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A#, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, A_, 4
	note 1, E_, 4
	note 1, E_, 4
	note 1, G_, 4
	note 1, E_, 4
	loop 1, -16
	countedJump 0, -36
	endStream

AlternateBossMusicStream4:
	baseVolume 8
	volumeSequenceDuration 1
	panningMask 3
	baseVolume 7
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	noise 3, 2
	noise 3, 2
	loop 6, -6
	baseVolume 10
	panningMask 2
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 4
	panningMask 1
	noise 2, 4
	panningMask 3
	countedJump 0, -15
	endStream
