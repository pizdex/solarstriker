Stage8Music::
; Credits song header
	db $04, $00
	dwb Stage8MusicStream1, $00
	dwb Stage8MusicStream2, $01
	dwb Stage8MusicStream3, $02
	dwb Stage8MusicStream4, $03

Stage8MusicStream1:
	db $f1, $77
	db $fe, $0e
	db $f5, $08
	db $f4, $40
	db $f8, $01
	db $fc, $0c
	db $fa, $06
	db $f0, $03
	db 0, 16

	db $fd, $02
	db $fc, $02
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 6
	note 3, E_, 4
	note 3, C_, 16
	note 3, D_, 16
	note 3, D_, 16
	note 3, D_, 8
	note 3, C#, 8
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 6
	note 3, E_, 4
	note 3, C_, 16
	note 3, D_, 16
	note 3, D_, 16
	note 3, D_, 8
	note 3, C#, 8
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 6
	note 3, E_, 4
	note 3, C_, 16
	note 3, D_, 16

	; loops 3 times
	db $fc, $0c
	note 3, E_, 8
	note 3, D_, 6
	note 3, D_, 18
	note 3, C#, 8
	note 2, B_, 6
	note 2, B_, 18

	db $92, $f9
	db $fc, $0e
	db $fd, $06
	db $f4, $40
	note 3, B_, 6
	note 4, C#, 6
	note 4, D_, 4
	note 4, E_, 6
	note 4, D_, 6
	note 4, C#, 4
	note 4, D_, 6
	note 4, C#, 6
	note 3, B_, 4
	note 4, C#, 4
	note 3, B_, 4
	note 3, A_, 2
	note 3, B_, 4
	note 3, A_, 2
	note 3, B_, 6
	note 4, C#, 6
	note 4, D_, 4
	note 4, C#, 6
	note 4, D_, 6
	note 4, C#, 4
	note 4, D_, 6
	note 4, C#, 6
	note 3, A_, 4
	note 4, E_, 4
	note 4, D_, 4
	note 4, C#, 2
	note 3, B_, 4
	note 3, A_, 2
	note 3, G#, 6
	note 3, A_, 6
	note 3, B_, 4
	note 3, G#, 6
	note 3, A_, 6
	note 3, B_, 4
	note 4, C#, 6
	note 3, B_, 6
	note 3, A_, 4
	note 4, C#, 4
	note 3, B_, 4
	note 3, A_, 2
	note 3, B_, 4
	note 3, A_, 2
	note 3, A_, 2
	note 3, G#, 2
	note 3, A_, 2
	note 3, B_, 4
	note 3, A_, 4
	note 3, G#, 2
	note 3, A_, 2
	note 3, G#, 2
	note 3, A_, 2
	note 3, B_, 4
	note 3, A_, 4
	note 3, G#, 2
	note 3, A_, 2
	note 3, G#, 2
	note 3, A_, 2
	note 3, B_, 4
	note 4, C#, 4
	note 4, D_, 2
	note 4, E_, 32

	db $fd, $02
	db $fc, $02
	db $a0, $02
	db $a0, $b5
	note 3, A_, 16
	note 3, B_, 16
	note 4, C#, 16
	note 4, D_, 6
	note 4, C#, 6
	note 3, A_, 4
	note 3, A_, 16
	note 3, B_, 16
	note 4, E_, 16
	note 3, G#, 6
	note 3, A_, 6
	note 3, B_, 4
	note 3, A_, 16
	note 3, B_, 16
	note 4, C#, 16
	note 4, E_, 6
	note 4, D_, 6
	note 4, C#, 4
	note 3, A_, 16
	note 3, B_, 16
	db $fa, $0c
	note 4, A_, 32
	db $fe, $0e
	db $fa, $06
	db $f8, $01
	db $a1, $e6
	db $fe, $0c
	db $f8, $00
	note 4, A_, 6
	note 4, A_, 6
	note 4, A_, 4
	note 4, A_, 6
	note 4, A_, 6
	note 4, A_, 4
	note 4, A_, 6
	note 4, A_, 6
	note 4, A_, 4
	db $f0, $03
	note 4, A_, 2
	db $f0, $01
	note 4, A_, 2
	db $f0, $03
	note 4, A_, 2
	db $f0, $02
	note 4, A_, 2
	db $f0, $03
	db 0, 2
	db $f0, $01
	note 4, A_, 2
	db $f0, $03
	note 4, A_, 2
	db $f0, $02
	note 4, A_, 2
	db $f0, $03
	db $93, $e4
	db $fe, $0e
	db $fa, $06
	db $f8, $01
	db $f0, $03
	db $fe, $0f
	db $fc, $0c
	db $fd, $05
	note 4, A_, 2
	note 4, A_, 2
	db 0, 2
	note 4, A_, 2
	note 4, A_, 2
	db 0, 2
	note 4, A_, 2
	note 4, A_, 2
	db 0, 2
	note 4, A_, 2
	note 4, A_, 2
	db 0, 2
	note 4, G_, 2
	note 4, G_, 2
	note 4, G_, 2
	db 0, 2
	note 4, A_, 4
	db 0, 2
	note 4, A_, 4
	db 0, 2
	note 4, A_, 4
	db $fe, $06
	note 4, A_, 4
	db $fe, $04
	note 4, A_, 4
	db $fe, $02
	note 4, A_, 4
	db $fe, $01
	note 4, A_, 4
	db $ff

Stage8MusicStream2:
	db $f4, $40
	db $f8, $01
	db $fc, $0c
	db $fa, $06
	db $f0, $03
	db 0, 16
	db $fd, $02
	db $fc, $02
	db $fe, $0d
	note 3, A_, 16
	note 3, B_, 16
	note 4, C#, 16
	note 4, E_, 6
	note 4, D_, 6
	note 4, C#, 4
	note 3, A_, 16
	note 3, B_, 16
	note 3, A_, 16
	note 3, A_, 16
	note 3, A_, 16
	note 3, B_, 16
	note 4, C#, 16
	note 3, B_, 6
	note 4, C#, 6
	note 4, D_, 4
	note 3, A_, 16
	note 3, B_, 16
	note 3, A_, 16
	note 3, A_, 16
	note 3, A_, 16
	note 3, B_, 16
	note 4, C#, 16
	note 4, D_, 6
	note 4, C#, 6
	note 3, A_, 4
	note 3, A_, 16
	note 3, B_, 16
	db $fc, $0c
	note 3, B_, 8
	note 3, A_, 6
	note 3, A_, 18
	note 3, A_, 8
	note 3, G#, 6
	note 3, G#, 18
	db $92, $f9
	db $fe, $0b
	db $fc, $0d
	db $fa, $0f
	db $fd, $02
	db $f4, $80
	note 3, E_, 12
	note 3, E_, 4
	note 3, D_, 12
	note 3, D_, 4
	note 3, C#, 12
	note 3, C#, 4
	note 2, A_, 4
	note 2, B_, 4
	note 3, C#, 4
	note 2, B_, 2
	note 2, A_, 2
	note 3, E_, 12
	note 3, E_, 4
	note 3, D_, 12
	note 3, D_, 4
	note 3, C#, 12
	note 3, C#, 4
	note 2, B_, 4
	note 2, A_, 4
	note 2, F#, 4
	note 2, E_, 4
	note 3, D_, 6
	note 3, D_, 6
	note 3, D_, 4
	note 3, C#, 6
	note 3, C#, 6
	note 3, C#, 4
	note 2, B_, 6
	note 2, B_, 6
	note 2, B_, 4
	note 2, G#, 6
	note 2, A_, 6
	note 2, B_, 4
	note 3, D_, 2
	note 3, D_, 2
	note 3, D_, 2
	note 3, D_, 4
	note 2, G#, 2
	note 2, A_, 2
	note 2, B_, 2
	note 3, C#, 2
	note 3, C#, 2
	note 3, C#, 2
	note 3, C#, 4
	note 2, G#, 2
	note 2, A_, 2
	note 2, B_, 2
	note 2, B_, 2
	note 2, B_, 2
	note 2, B_, 2
	note 2, B_, 4
	note 2, G#, 2
	note 2, A_, 2
	note 2, B_, 2
	note 3, E_, 2
	note 3, E_, 2
	note 3, E_, 2
	note 3, E_, 4
	note 3, E_, 2
	note 3, E_, 2
	note 3, E_, 2
	db $fe, $0b
	note 3, E_, 4
	note 3, D_, 4
	note 3, C#, 4
	note 2, A_, 2
	note 2, B_, 2
	db $fe, $0d
	db $fc, $02
	db $fa, $06
	db $f4, $40
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 4
	note 3, E_, 6
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 4
	note 3, E_, 6
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 4
	note 3, E_, 6
	note 3, C_, 16
	note 3, D_, 16
	note 3, D_, 16
	note 3, D_, 8
	note 3, C#, 8
	db $f0, $03
	db $a1, $94
	note 3, C_, 16
	note 3, D_, 16
	note 3, E_, 16
	note 3, E_, 6
	note 3, E_, 4
	note 3, E_, 6
	note 3, C_, 16
	note 3, D_, 16
	note 3, D_, 16
	note 3, D_, 8
	note 3, C#, 8
	db $91, $f5
	db $f0, $03
	db $fe, $0c
	db $fc, $0c
	db $fd, $05
	note 3, A_, 2
	note 3, A_, 2
	db 0, 2
	note 3, A_, 2
	note 3, A_, 2
	db 0, 2
	note 3, A_, 2
	note 3, A_, 2
	db 0, 2
	note 3, A_, 2
	note 3, A_, 2
	db 0, 2
	note 3, G_, 2
	note 3, G_, 2
	note 3, G_, 2
	db 0, 2
	note 3, A_, 2
	db 0, 4
	note 3, A_, 2
	db 0, 4
	note 3, A_, 4
	db $fe, $06
	note 3, A_, 4
	db $fe, $04
	note 3, A_, 4
	db $fe, $02
	note 3, A_, 4
	db $fe, $01
	note 3, A_, 4
	db $ff

Stage8MusicStream3:
	db $fe, $0f
	db $f2, $01
	db $fc, $0c
	db $fa, $05
	db $f8, $01
	db $fd, $01
	db $f0, $03
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	db $93, $f8
	db $94, $f7
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, E_, 6
	note 2, E_, 10
	db 0, 4
	note 2, E_, 6
	note 2, E_, 6
	note 1, E_, 16
	db 0, 4
	note 2, E_, 8
	note 2, E_, 4
	db $92, $f7
	note 2, E_, 2
	note 1, E_, 2
	note 1, E_, 2
	note 2, D_, 2
	note 1, E_, 2
	note 1, E_, 2
	note 2, E_, 2
	note 1, E_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, D_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, D_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, C#, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, C#, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 2, E_, 2
	note 1, E_, 2
	note 1, E_, 2
	note 2, D_, 2
	note 1, E_, 2
	note 1, E_, 2
	note 2, E_, 2
	note 1, E_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, D_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, D_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, C#, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, C#, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	db $a0, $02
	db $a0, $b5
	note 1, D_, 6
	note 2, D_, 6
	note 1, A_, 4
	note 1, C#, 6
	note 2, C#, 6
	note 1, A_, 4
	note 1, B_, 6
	note 1, B_, 6
	note 1, F#, 4
	note 1, E_, 4
	note 1, B_, 4
	note 1, C#, 4
	note 1, D_, 4
	note 2, D_, 2
	note 1, D_, 2
	note 1, A_, 2
	note 2, D_, 4
	note 1, D_, 2
	note 1, A_, 2
	note 2, D_, 2
	note 2, C#, 2
	note 1, C#, 2
	note 1, A_, 2
	note 2, C#, 4
	note 1, C#, 2
	note 1, A_, 2
	note 2, C#, 2
	note 1, B_, 2
	note 1, F#, 2
	note 1, B_, 2
	note 1, B_, 4
	note 1, F#, 2
	note 1, A_, 2
	note 1, B_, 2
	note 2, E_, 2
	note 1, E_, 2
	note 1, E_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, D_, 2
	note 2, C_, 2
	note 1, C_, 2
	note 1, C_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 1, B_, 2
	note 2, C_, 2
	note 1, C_, 2
	note 2, D_, 2
	note 1, D_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	db $93, $e0
	db $a1, $ac
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, F_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	note 1, A_, 2
	db $93, $e0
	note 1, A_, 2
	note 1, A_, 2
	db 0, 2
	note 1, A_, 2
	note 1, A_, 2
	db 0, 2
	note 1, A_, 2
	note 1, A_, 2
	db 0, 2
	note 1, A_, 2
	note 1, A_, 2
	db 0, 2
	note 1, G_, 2
	note 1, G_, 2
	note 1, G_, 2
	db 0, 2
	note 1, A_, 2
	db 0, 2
	db 0, 2
	note 1, A_, 2
	db 0, 2
	db 0, 2
	note 2, A_, 4
	db $fe, $06
	note 2, A_, 4
	db $fe, $04
	note 2, A_, 4
	db $fe, $02
	note 2, A_, 4
	db $fe, $01
	note 2, A_, 4
	db $ff

Stage8MusicStream4:
	db $fe, $08, $f8, $01, $f0, $03, $00, $10, $00, $40, $94, $ff, $00, $20, $f0, $02
	db $fb, $04, $f9, $10, $06, $08, $f0, $01, $06, $06, $f0, $03, $06, $0e, $fe, $0a
	db $f0, $03, $fb, $02, $f9, $50, $02, $04, $fe, $08, $95, $f2, $fb, $01, $f9, $38
	db $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $fb, $01, $f9, $38, $03, $02
	db $fb, $02, $f9, $50, $02, $02, $fb, $01, $f9, $38, $03, $02, $03, $02, $fb, $02
	db $f9, $50, $02, $02, $92, $ec, $fb, $01, $f9, $38, $03, $02, $03, $02, $fb, $02
	db $f9, $50, $02, $02, $fb, $01, $f9, $38, $03, $02, $fb, $02, $f9, $50, $02, $02
	db $02, $02, $02, $02, $02, $02, $91, $db, $fb, $01, $f9, $38, $03, $02, $03, $02
	db $03, $02, $03, $02, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $fb, $01
	db $f9, $38, $03, $02, $92, $f2, $a0, $02, $a0, $bb, $03, $02, $03, $02, $03, $02
	db $03, $02, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $02, $02, $f0, $03
	db $02, $02, $fb, $01, $f9, $38, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02
	db $fb, $01, $f9, $38, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $fb, $01
	db $f9, $38, $03, $02, $93, $ee, $f0, $01, $fb, $02, $f9, $50, $02, $02, $f0, $02
	db $02, $02, $f0, $01, $02, $02, $f0, $02, $02, $02, $f0, $01, $02, $02, $f0, $02
	db $02, $02, $f0, $01, $02, $02, $f0, $02, $02, $02, $f0, $03, $fb, $01, $f9, $38
	db $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $fb, $01, $f9, $38, $03, $02
	db $03, $02, $03, $02, $f0, $02, $fb, $02, $f9, $50, $02, $02, $f0, $01, $02, $02
	db $f0, $03, $92, $ed, $a0, $02, $a0, $b9, $f0, $03, $fb, $01, $f9, $38, $03, $02
	db $03, $02, $03, $02, $f0, $02, $fb, $02, $f9, $50, $02, $02, $f0, $01, $02, $02
	db $f0, $02, $02, $02, $f0, $01, $02, $02, $f0, $02, $02, $02, $f0, $03, $93, $d7
	db $a1, $eb, $fe, $0a, $fe, $0d, $f0, $02, $fb, $03, $f9, $30, $04, $02, $f0, $01
	db $04, $02, $f0, $03, $fe, $09, $fb, $02, $f9, $50, $02, $02, $fe, $0d, $f0, $02
	db $fb, $03, $f9, $30, $04, $02, $f0, $01, $04, $02, $f0, $03, $04, $02, $fe, $0a
	db $fb, $02, $f9, $50, $02, $02, $02, $02, $92, $e5, $fe, $0d, $f0, $02, $fb, $03
	db $f9, $30, $04, $02, $f0, $01, $04, $02, $fe, $09, $fb, $02, $f9, $50, $02, $02
	db $fe, $0d, $f0, $01, $fb, $03, $f9, $30, $04, $02, $f0, $02, $04, $02, $fe, $0a
	db $f0, $01, $fb, $02, $f9, $50, $02, $02, $f0, $02, $02, $02, $f0, $01, $02, $02
	db $f0, $03, $93, $c8, $f0, $03, $fe, $09, $02, $02, $02, $02, $fb, $01, $f9, $38
	db $03, $02, $93, $fb, $fb, $02, $f9, $50, $02, $02, $02, $02, $02, $02, $02, $02
	db $fb, $01, $f9, $38, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $fb, $01
	db $f9, $38, $03, $02, $03, $02, $fb, $02, $f9, $50, $02, $02, $ff
