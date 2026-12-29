GameOverMusic::
; Game over music
	db $06, $00
	dwb GameOverMusicStream1, $00
	dwb GameOverMusicStream2, $01
	dwb GameOverMusicStream3, $02
	dw $0000

GameOverMusicStream1:
	baseVolume 10
	sweep 8
	volumeSequencePointer 0
	volumeLowBits 5
	dutyCycle 128
	alternateVolume 3
	panningMask 1
	note 5, C_, 4
	note 4, E_, 4
	note 5, C_, 4
	note 4, B_, 8
	note 4, D_, 4
	note 4, G_, 4
	note 4, B_, 4
	note 4, A_, 32
	note 5, C_, 4
	note 4, E_, 4
	note 5, C_, 4
	note 4, B_, 8
	note 4, D_, 4
	note 4, G_, 4
	note 4, B_, 4
	note 4, A_, 32
	countedJump 1, -16
	panningMask 0
	note 5, C_, 64
	countedJump 0, -1
	endStream

GameOverMusicStream2:
	baseVolume 10
	dutyCycle 128
	volumeSequencePointer 0
	volumeLowBits 5
	alternateVolume 3
	panningMask 2
	note 3, A_, 4
	note 4, C_, 4
	note 4, E_, 4
	note 3, G_, 8
	note 3, B_, 4
	note 4, D_, 4
	note 4, B_, 4
	note 4, A_, 4
	volumeLowBits 6
	panningMask 3
	note 4, C_, 4
	note 4, E_, 4
	note 3, A_, 4
	note 4, C_, 4
	note 3, E_, 4
	note 3, A_, 4
	note 3, C_, 4
	panningMask 2
	volumeLowBits 4
	note 3, A_, 4
	note 4, C_, 4
	note 4, E_, 4
	note 3, G_, 8
	note 3, B_, 4
	note 4, D_, 4
	note 4, B_, 4
	panningMask 3
	note 3, A_, 2
	note 4, C_, 2
	note 4, F_, 2
	note 4, A_, 2
	note 4, C_, 2
	note 4, F_, 2
	note 4, A_, 2
	note 5, C_, 2
	note 5, F_, 16
	countedJump 1, -36
	panningMask 0
	note 5, C_, 64
	countedJump 0, -1
	endStream

GameOverMusicStream3:
	baseVolume 7
	waveform 1
	volumeSequencePointer 15
	volumeSequenceInterval 6
	volumeSequenceDuration 1
	alternateVolume 0
	panningMask 3
	alternateVolume 3
	note 2, F_, 12
	note 2, E_, 20
	note 2, D_, 32
	note 2, F_, 12
	note 2, E_, 20
	note 2, D_, 32
	countedJump 1, -7
	rest 8
	endStream
