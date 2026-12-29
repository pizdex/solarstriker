Stage4Music::
	db $04, $00
	dwb $0000, $03
	dwb Stage4MusicStream2, $00
	dwb Stage4MusicStream3, $01
	dwb Stage4MusicStream4, $02

Stage4MusicStream2:
	panningMask 3
	baseVolume 10
	dutyCycle 128
	volumeSequenceDuration 1
	volumeSequencePointer 14
	volumeSequenceInterval 6
	alternateVolume 0
	noteIndexOffset 2
	rest 64
	rest 64
	rest 32
	rest 12
	alternateVolume 5
	note 3, A_, 2
	note 4, C_, 2
	note 4, E_, 4
	note 4, D_, 4
	note 3, B_, 6
	note 3, G_, 2
	note 3, E_, 12
	note 3, C_, 2
	note 3, E_, 2
	note 3, G_, 4
	note 3, F_, 4
	note 3, E_, 4
	note 3, C_, 4
	note 3, D_, 12
	note 4, C_, 4
	note 3, B_, 12
	note 3, G_, 4
	note 3, A_, 12
	note 3, A_, 2
	note 4, C_, 2
	note 4, E_, 4
	note 4, D_, 4
	note 3, B_, 6
	note 3, G_, 2
	note 3, E_, 12
	note 3, C_, 2
	note 3, E_, 2
	note 3, G_, 4
	note 3, F_, 4
	note 3, E_, 6
	note 3, C_, 2
	note 3, D_, 6
	note 3, E_, 2
	note 2, A_, 2
	note 2, B_, 2
	note 3, C_, 2
	note 3, D_, 2
	note 3, E_, 4
	note 3, D_, 4
	note 2, B_, 4
	note 2, G_, 4
	note 4, E_, 12
	note 4, G_, 4
	note 4, D_, 12
	note 4, D_, 2
	note 4, E_, 2
	note 4, F_, 8
	note 4, E_, 4
	note 4, C_, 4
	note 4, E_, 6
	note 4, D_, 10
	note 4, E_, 12
	note 4, G_, 4
	note 4, D_, 12
	note 4, D_, 2
	note 4, E_, 2
	note 4, F_, 8
	note 4, G_, 8
	note 4, A_, 16
	rest 16
	countedJump 0, -73
	endStream

Stage4MusicStream3:
	panningMask 3
	baseVolume 15
	waveform 1
	volumeSequencePointer 13
	volumeSequenceInterval 4
	volumeSequenceDuration 1
	alternateVolume 1
	noteIndexOffset 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 2
	note 2, D_, 2
	rest 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 1, G_, 2
	note 1, G_, 2
	rest 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 2
	note 2, D_, 2
	rest 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 1, G_, 2
	note 1, G_, 2
	rest 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, D_, 4
	note 1, B_, 4
	note 1, G_, 4
	countedJump 0, 2
	countedJump 0, -53
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 2
	note 2, D_, 2
	rest 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, G_, 2
	note 2, G_, 2
	rest 4
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, E_, 4
	note 2, D_, 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 2
	note 2, D_, 2
	rest 4
	note 1, A_, 2
	note 1, A_, 2
	note 1, G_, 2
	note 1, A_, 2
	rest 8
	note 2, G_, 2
	note 2, G_, 2
	rest 4
	note 2, C_, 2
	note 2, C_, 2
	rest 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, D_, 4
	note 2, G_, 4
	note 2, G_, 4
	note 2, G_, 4
	note 2, G_, 4
	note 2, C_, 6
	note 2, C_, 2
	note 2, C_, 8
	note 2, D_, 6
	note 2, D_, 2
	note 2, D_, 8
	note 2, E_, 6
	note 2, E_, 2
	note 2, E_, 8
	note 2, E_, 4
	note 2, D_, 4
	note 1, B_, 4
	note 1, G_, 4
	note 2, C_, 6
	note 2, C_, 2
	note 2, C_, 8
	note 2, D_, 6
	note 2, D_, 2
	note 2, D_, 8
	note 2, F_, 4
	rest 1
	note 2, C_, 1
	note 2, D_, 1
	note 2, F_, 1
	note 2, G_, 4
	rest 1
	note 1, B_, 1
	note 2, D_, 1
	note 2, G_, 1
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	note 2, A_, 2
	rest 16
	countedJump 0, -99
	endStream

Stage4MusicStream4:
	baseVolume 8
	volumeSequenceDuration 1
	alternateVolume 0
	volumeSequencePointer 0
	panningMask 3
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	countedJump 0, 2
	countedJump 0, -84
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	noise 3, 4
	noise 3, 4
	noise 3, 4
	baseVolume 6
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	countedJump 0, 2
	countedJump 0, -88
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	countedJump 0, 2
	countedJump 0, -68
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	noise 2, 2
	rest 2
	noise 2, 2
	noise 2, 2
	rest 2
	noise 2, 2
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	noise 3, 2
	countedJump 0, 2
	countedJump 0, -74
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	noise 2, 2
	rest 2
	noise 2, 2
	noise 2, 2
	rest 2
	noise 2, 2
	noise 2, 2
	countedJump 0, 2
	countedJump 0, -40
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	noise 2, 2
	countedJump 0, 2
	countedJump 0, -45
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	noise 2, 2
	noise 2, 2
	noise 2, 2
	rest 4
	noise 2, 2
	noise 2, 2
	rest 4
	countedJump 0, 2
	countedJump 0, -105
	baseVolume 8
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	rest 2
	noise 2, 2
	noise 2, 2
	countedJump 0, -48
	endStream
