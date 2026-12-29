Stage3Music::
	db $03, $00
	dwb $0000, $03
	dwb Stage3MusicStream2, $00
	dwb Stage3MusicStream3, $01
	dwb Stage3MusicStream4, $02

Stage3MusicStream2:
	panningMask 3
	dutyCycle 128
	volumeSequencePointer 14
	volumeSequenceInterval 7
	alternateVolume 3
	baseVolume 10
	rest 32
	alternateVolume 0
	rest 32
	alternateVolume 5
	note 3, A_, 28
	note 3, B_, 4
	note 4, C_, 28
	note 4, E_, 4
	note 4, D_, 24
	note 3, B_, 8
	note 3, G_, 32
	note 3, A_, 28
	note 3, B_, 4
	note 4, C_, 28
	note 4, E_, 4
	note 4, D_, 24
	note 3, B_, 8
	note 3, G_, 28
	note 3, B_, 4
	note 4, D_, 4
	rest 2
	note 4, C_, 4
	rest 2
	note 4, E_, 6
	note 4, D_, 6
	note 3, B_, 4
	note 3, G_, 4
	note 4, D_, 4
	rest 2
	note 4, C_, 4
	rest 2
	note 4, E_, 6
	note 4, D_, 6
	note 3, B_, 4
	note 4, C_, 2
	note 4, D_, 2
	note 4, D_, 4
	rest 2
	note 4, C_, 4
	rest 2
	note 4, E_, 6
	note 4, D_, 6
	note 3, B_, 4
	note 4, C_, 4
	note 4, D_, 4
	note 4, E_, 4
	note 4, G_, 4
	note 4, A_, 32
	countedJump 0, -47
	endStream

Stage3MusicStream3:
	panningMask 3
	baseVolume 15
	waveform 1
	volumeSequencePointer 13
	volumeSequenceInterval 5
	volumeSequenceDuration 1
	alternateVolume 5
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	loop 3, -15
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	rest 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	rest 2
	note 1, A_, 2
	note 1, A_, 2
	rest 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, F_, 2
	note 1, F_, 2
	rest 2
	rest 2
	note 1, F_, 2
	note 1, F_, 2
	rest 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	rest 2
	rest 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	note 1, G_, 2
	note 1, G_, 2
	rest 2
	loop 1, -64
	note 2, D_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, C_, 2
	note 2, C_, 2
	note 2, C_, 2
	note 2, E_, 2
	note 2, E_, 2
	note 2, E_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, C_, 2
	note 2, C_, 2
	note 2, C_, 2
	note 2, E_, 2
	note 2, E_, 2
	note 2, E_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 2, C_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, D_, 2
	rest 2
	note 2, C_, 2
	note 2, C_, 2
	rest 2
	note 2, E_, 2
	note 2, E_, 2
	rest 2
	note 2, D_, 2
	note 2, D_, 2
	rest 2
	note 1, B_, 2
	note 1, B_, 2
	note 2, C_, 2
	note 2, C_, 2
	note 2, D_, 2
	note 2, D_, 2
	note 2, E_, 2
	note 2, E_, 2
	note 2, G_, 2
	note 2, G_, 2
	countedJump 0, -128
	endStream

Stage3MusicStream4:
	panningMask 3
	volumeSequenceDuration 1
	baseVolume 6
	alternateVolume 0
	volumeSequencePointer 0
	rest 28
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	rest 4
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
	noise 2, 4
	rest 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	countedJump 0, 2
	countedJump 0, -77
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	rest 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	countedJump 0, 2
	countedJump 0, -116
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	rest 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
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
	noise 2, 4
	countedJump 0, 2
	countedJump 0, -116
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	rest 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 5
	noise 3, 2
	noise 3, 2
	rest 4
	baseVolume 8
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	baseVolume 5
	countedJump 0, -49
	endStream
