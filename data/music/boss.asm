BossMusic::
; Boss music
	db $03, $00
	dwb $0000, $02
	dwb BossMusicStream2, $00
	dwb BossMusicStream3, $01
	dw $0000

BossMusicStream2:
	baseVolume 12
	volumeSequenceDuration 1
	volumeSequencePointer 1
	volumeSequenceInterval 3
	dutyCycle 64
	alternateVolume 2
	panningMask 3
	note 2, F#, 4
	note 2, F#, 4
	note 2, G_, 4
	note 2, G_, 2
	note 2, G_, 2
	note 2, A_, 4
	note 2, A_, 2
	note 2, A_, 2
	note 2, A#, 2
	note 3, C_, 2
	note 3, E_, 2
	note 3, F#, 2
	loop 3, -12
	note 2, E_, 4
	note 2, E_, 4
	note 2, F#, 4
	note 2, F#, 2
	note 2, F#, 2
	note 2, G_, 4
	note 2, G_, 2
	note 2, G_, 2
	note 2, A_, 2
	note 2, A#, 2
	note 3, D_, 2
	note 3, E_, 2
	loop 3, -12
	countedJump 0, -26
	endStream

BossMusicStream3:
	baseVolume 15
	volumeSequenceDuration 1
	volumeSequencePointer 12
	volumeSequenceInterval 4
	waveform 1
	alternateVolume 2
	panningMask 3
	note 1, A_, 8
	note 1, A_, 8
	rest 16
	loop 3, -3
	note 1, G_, 8
	note 1, G_, 8
	rest 16
	loop 3, -3
	countedJump 0, -8
	endStream
