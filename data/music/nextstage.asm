StageTransitionMusic::
; "Next stage" music
	db $03, $03
	dwb StageTransitionMusicStream1, $00
	dwb StageTransitionMusicStream2, $01
	dwb StageTransitionMusicStream3, $02
	dwb StageTransitionMusicStream4, $05

StageTransitionMusicStream1:
	baseVolume 8
	sweep 0
	dutyCycle 64
	volumeSequencePointer 14
	volumeSequenceInterval 6
	alternateVolume 0
	volumeSequenceDuration 1
	panningMask 3
	note 4, G_, 16
	note 4, F_, 16
	note 4, E_, 16
	note 4, D_, 8
	note 4, E_, 4
	note 4, F_, 4
	note 4, G_, 4
	rest 2
	note 4, G_, 4
	rest 2
	note 4, G_, 16
	alternateVolume 3
	rest 8
	endStream

StageTransitionMusicStream2:
	baseVolume 8
	panningMask 3
	dutyCycle 64
	volumeSequencePointer 14
	volumeSequenceInterval 6
	alternateVolume 0
	volumeSequenceDuration 1
	note 4, D_, 16
	note 4, C_, 16
	note 3, B_, 16
	note 3, A_, 8
	note 3, B_, 4
	note 4, C_, 4
	note 4, D_, 4
	rest 2
	note 4, D_, 4
	rest 2
	note 4, D_, 16
	alternateVolume 3
	rest 8
	endStream

StageTransitionMusicStream3:
	baseVolume 15
	panningMask 3
	volumeSequencePointer 13
	waveform 1
	volumeSequenceInterval 4
	volumeSequenceDuration 1
	panningMask 1
	note 1, G_, 2
	panningMask 2
	note 1, G_, 2
	loop 3, -4
	panningMask 1
	note 1, F_, 2
	panningMask 2
	note 1, F_, 2
	loop 3, -4
	panningMask 1
	note 1, E_, 2
	panningMask 2
	note 1, E_, 2
	loop 3, -4
	panningMask 1
	note 1, D_, 2
	panningMask 2
	note 1, D_, 2
	loop 1, -4
	panningMask 1
	note 1, E_, 2
	panningMask 2
	note 1, E_, 2
	panningMask 1
	note 1, F_, 2
	panningMask 2
	note 1, F_, 2
	panningMask 1
	note 1, G_, 2
	panningMask 2
	rest 2
	panningMask 1
	rest 2
	panningMask 2
	note 1, G_, 2
	panningMask 1
	rest 2
	panningMask 2
	rest 2
	note 1, G_, 16
	alternateVolume 3
	rest 8
	endStream

StageTransitionMusicStream4:
	volumeSequenceDuration 1
	baseVolume 8
	alternateVolume 0
	panningMask 3
	volumeSequencePointer 0
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	panningMask 1
	baseVolume 9
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	baseVolume 6
	panningMask 3
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	panningMask 2
	baseVolume 9
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	baseVolume 6
	panningMask 3
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 9
	panningMask 1
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 9
	panningMask 2
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 9
	panningMask 1
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	panningMask 2
	baseVolume 9
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	panningMask 1
	baseVolume 9
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	baseVolume 6
	panningMask 3
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 9
	panningMask 2
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	baseVolume 6
	panningMask 3
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 9
	panningMask 1
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	panningMask 2
	baseVolume 9
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	baseVolume 9
	panningMask 1
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	baseVolume 6
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	baseVolume 9
	panningMask 2
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	panningMask 3
	noise 2, 2
	baseVolume 12
	panningMask 1
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	panningMask 2
	noise 3, 2
	baseVolume 9
	panningMask 3
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 2
	baseVolume 12
	panningMask 1
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	panningMask 2
	noise 3, 2
	baseVolume 12
	panningMask 3
	volumeLowBits 2
	lengthPreserveDuty 80
	noise 2, 4
	endStream
