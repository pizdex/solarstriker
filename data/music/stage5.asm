Stage5Music::
	db $03, $00
	dwb $0000, $03
	dwb Stage5MusicStream2, $00
	dwb Stage5MusicStream3, $01
	dwb Stage5MusicStream4, $02

Stage5MusicStream2:
	panningMask 3
	baseVolume 8
	dutyCycle 128
	alternateVolume 5
	volumeSequencePointer 14
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	noteIndexOffset 1
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 24
	note 2, A_, 32
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 24
	note 2, A_, 32
	note 3, D_, 28
	note 3, E_, 20
	note 3, F_, 24
	note 3, E_, 24
	note 3, D_, 16
	note 2, B_, 8
	note 2, G_, 8
	note 3, D_, 28
	note 3, E_, 20
	note 3, F_, 24
	note 3, E_, 24
	note 3, D_, 16
	note 2, G_, 8
	note 2, B_, 8
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 24
	note 2, A_, 32
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 24
	note 2, A_, 32
	note 3, D_, 28
	note 3, E_, 20
	note 3, F_, 24
	note 3, E_, 24
	note 3, D_, 16
	note 2, B_, 8
	note 2, G_, 8
	note 3, D_, 28
	note 3, E_, 20
	note 3, F_, 24
	note 3, E_, 24
	note 3, D_, 16
	note 2, G_, 8
	note 2, B_, 8
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 12
	note 3, E_, 4
	note 2, A_, 40
	note 3, E_, 28
	note 3, F_, 20
	note 3, C_, 24
	note 3, D_, 12
	note 3, E_, 4
	note 3, G_, 16
	note 3, F_, 24
	note 3, D_, 28
	note 3, G_, 20
	note 3, D_, 12
	note 2, B_, 12
	note 3, E_, 12
	note 3, D_, 36
	note 3, G_, 12
	note 3, F_, 12
	note 3, E_, 12
	note 3, G_, 24
	note 3, B_, 20
	note 4, C_, 24
	note 4, D_, 24
	note 4, E_, 28
	note 4, F_, 20
	note 4, C_, 24
	note 4, D_, 24
	note 3, A_, 32
	note 4, E_, 28
	note 4, F_, 20
	note 4, C_, 24
	note 4, D_, 24
	note 3, A_, 32
	note 4, D_, 28
	note 4, E_, 20
	note 4, F_, 24
	note 4, E_, 24
	note 4, D_, 16
	note 3, B_, 8
	note 3, G_, 8
	note 4, D_, 28
	note 4, E_, 20
	note 4, F_, 24
	note 4, E_, 24
	note 4, D_, 16
	note 3, G_, 8
	note 3, B_, 8
	countedJump 0, -98
	endStream

Stage5MusicStream3:
	panningMask 3
	waveform 1
	volumeSequencePointer 13
	volumeSequenceInterval 7
	volumeSequenceDuration 1
	baseVolume 15
	noteIndexOffset 1
	note 1, A_, 4
	note 1, A_, 4
	note 0, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	loop 15, -6
	note 1, G_, 4
	note 1, G_, 4
	note 0, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	loop 15, -6
	countedJump 0, -14
	endStream

Stage5MusicStream4:
	volumeSequenceDuration 1
	baseVolume 6
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	rest 2
	noise 2, 2
	noise 2, 2
	noise 2, 2
	countedJump 0, -8
	endStream
