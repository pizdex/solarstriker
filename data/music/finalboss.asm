AlternateBossMusic::
	db $03, $00
	dwb $0000, $00
	dwb AlternateBossMusicStream2, $01
	dwb AlternateBossMusicStream3, $02
	dwb AlternateBossMusicStream4, $03

AlternateBossMusicStream2:
	db $fe, $0a
	db $f5, $08
	db $f4, $00
	db $fc, $01
	db $fa, $03
	db $f1, $77
	db $f8, $01
	db $fd, $01
	db $f0, $03
	db $ed, $00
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
	db $91, $ef
	db $ed, $05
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
	db $91, $f0
	db $a0, $dc
	db $ff

AlternateBossMusicStream3:
	db $fe, $0b
	db $fc, $0f
	db $fa, $03
	db $f2, $01
	db $f8, $01
	db $fd, $01
	db $f0, $03
	db $ed, $00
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
	db $91, $ef
	db $ed, $05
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
	db $91, $f0
	db $a0, $dc
	db $ff

AlternateBossMusicStream4:
	db $fe, $08, $f8, $01, $f0, $03, $fe, $07, $fb, $01, $f9, $38, $03, $04, $03, $02
	db $03, $02, $96, $fa, $fe, $0a, $f0, $02, $fb, $02, $f9, $50, $02, $04, $f0, $01
	db $02, $04, $f0, $03, $a0, $f1, $ff
