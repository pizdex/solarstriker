Stage6Music::
	db $04, $00
	dwb $0000, $03
	dwb Stage6MusicStream2, $00
	dwb Stage6MusicStream3, $01
	dw $0000

Stage6MusicStream2:
	panningMask 3
	baseVolume 13
	dutyCycle 128
	volumeSequenceDuration 0
	volumeSequencePointer 14
	volumeSequenceInterval 5
	noteIndexOffset 1
	rest 32
	rest 14
	alternateVolume 3
	note 3, A_, 8
	rest 10
	rest 14
	note 3, B_, 8
	rest 8
	note 3, D_, 4
	rest 4
	note 3, E_, 2
	rest 2
	note 3, F_, 20
	rest 32
	rest 14
	note 3, A_, 8
	rest 10
	rest 14
	note 4, C_, 8
	rest 8
	note 3, D_, 2
	rest 2
	note 3, E_, 2
	rest 2
	note 3, F_, 2
	note 3, G_, 2
	rest 2
	note 3, D_, 8
	rest 26
	rest 32
	rest 14
	note 3, A_, 8
	rest 10
	rest 14
	note 3, B_, 8
	rest 8
	note 3, D_, 4
	rest 4
	note 3, E_, 2
	rest 2
	note 3, F_, 20
	rest 32
	rest 14
	note 3, A_, 8
	rest 10
	rest 14
	note 4, C_, 8
	rest 8
	note 3, D_, 2
	rest 2
	note 3, E_, 2
	rest 2
	note 3, F_, 2
	note 3, G_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 4
	rest 34
	countedJump 0, 2
	countedJump 0, -64
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 3, B_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 5, C_, 2
	rest 2
	note 4, B_, 4
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 3, B_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 5, C_, 2
	rest 2
	note 4, B_, 4
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 3, B_, 2
	rest 2
	note 4, G_, 8
	rest 8
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	countedJump 0, 2
	countedJump 0, -95
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 3, B_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 5, C_, 2
	rest 2
	note 4, B_, 4
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, C_, 2
	rest 2
	note 3, B_, 2
	rest 2
	note 4, G_, 8
	rest 8
	note 3, A_, 2
	note 3, B_, 2
	note 4, C_, 2
	note 3, A_, 2
	rest 2
	note 4, D_, 2
	rest 2
	note 4, E_, 2
	rest 2
	note 4, G_, 2
	rest 2
	note 4, A_, 8
	rest 4
	countedJump 0, -53
	endStream

Stage6MusicStream3:
	panningMask 3
	waveform 1
	volumeSequenceDuration 1
	volumeSequencePointer 11
	volumeSequenceInterval 4
	baseVolume 15
	noteIndexOffset 1
	note 1, A_, 2
	countedJump 0, -1
	endStream
