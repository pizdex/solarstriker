Stage1Music::
; Stage 1 and 2 track
	db $02, $00
	dwb $0000, $03
	dwb Stage1MusicStream2, $00
	dwb Stage1MusicStream3, $01
	dwb Stage1MusicStream4, $02

Stage1MusicStream2:
; channel 2 tone
	panningMask 3
	baseVolume 9
	dutyCycle 128
	volumeSequenceDuration 1
	volumeSequencePointer 14
	volumeSequenceInterval 5
	alternateVolume 5
	alternateVolume 0
	rest 64
	alternateVolume 5
	note 3, A_, 4  ; 06d6 (A4)
	note 4, C_, 4  ; 0706 (C5)
	note 4, E_, 4  ; 0739 (E5)
	note 4, G_, 36  ; 0759 (G5)
	note 4, F#, 6  ; 074f (F#5)
	note 4, G_, 6  ; 0759 (G5)
	note 4, F#, 4  ; 074f (F#5)
	note 4, E_, 12  ; 0739 (E5)
	note 4, C_, 16
	note 3, G_, 36
	note 3, A_, 4
	note 4, C_, 4
	note 4, E_, 4
	note 4, G_, 36
	note 4, F#, 6
	note 4, G_, 6
	note 4, A_, 4
	note 4, A_, 12
	note 4, G_, 12
	note 4, F#, 4
	note 4, D_, 36
	note 3, A_, 12
	note 4, C_, 12
	note 4, F_, 12
	note 3, A_, 4
	note 4, C_, 4
	note 4, F_, 4
	note 3, A_, 4
	note 4, C_, 8
	note 4, F_, 4
	note 4, G_, 12
	note 4, D_, 12
	note 3, B_, 4
	note 3, G_, 36
	note 5, C_, 4
	note 5, D_, 4
	note 0, 0, 4  ; 0790
	note 4, G_, 4
	note 4, A_, 4
	note 0, 0, 4
	note 4, D_, 4
	note 4, E_, 4
	note 0, 0, 4
	note 4, C_, 4
	note 4, D_, 4
	note 0, 0, 4
	note 3, G_, 8
	note 3, G#, 8
	countedJump 0, -51
	endStream

Stage1MusicStream3:
; channel 3 wave
	panningMask 3
	waveform 1
	baseVolume 15
	volumeSequenceDuration 1
	volumeSequencePointer 13
	volumeSequenceInterval 5
	alternateVolume 5
	note 3, C_, 4
	note 3, D_, 4
	note 0, 0, 4
	note 2, G_, 4
	note 2, A_, 4
	note 0, 0, 4
	note 2, D_, 4
	note 2, E_, 4
	note 0, 0, 4
	note 2, C_, 4
	note 2, D_, 4
	note 0, 0, 4
	note 1, G_, 8
	note 1, G#, 8
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	loop 1, -8
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, G_, 20
	note 1, G_, 8
	note 1, G#, 8
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	loop 1, -8
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, A_, 4
	note 1, G_, 20
	note 1, G_, 4
	note 1, B_, 8
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, F_, 4
	note 1, E_, 4
	note 1, F_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 4
	note 1, G_, 8
	note 1, G#, 8
	note 3, C_, 4
	note 3, D_, 4
	note 0, 0, 4
	note 2, G_, 4
	note 2, A_, 4
	note 0, 0, 4
	note 2, D_, 4
	note 2, E_, 4
	note 0, 0, 4
	note 2, C_, 4
	note 2, D_, 4
	note 0, 0, 4
	note 1, G_, 8
	note 1, G#, 8
	countedJump 0, 2
	countedJump 0, -98
	countedJump 0, -1
	endStream

Stage1MusicStream4:
; channel 4 percussion track
	panningMask 3
	baseVolume 7
	volumeSequenceDuration 1
	alternateVolume 0
	volumeSequencePointer 0
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 4
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	countedJump 0, 2
	countedJump 0, -63
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	loop 3, -52
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	countedJump 0, 2
	countedJump 0, -73
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 2
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	noise 3, 2
	loop 1, -78
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	noise 2, 4
	volumeLowBits 1
	lengthPreserveDuty 56
	noise 3, 2
	rest 2
	volumeLowBits 2
	lengthPreserveDuty 48
	noise 2, 4
	rest 4
	noise 2, 4
	rest 4
	countedJump 0, -74
	endStream
