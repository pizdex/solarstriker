PowerUpAwardSound::
	db $02, $02
	dwb PowerUpAwardSoundStream1, $05
	dwb PowerUpAwardSoundStream2, $04
	dwb $0000, $00
	dw $0000

PowerUpAwardSoundStream1:
	db $fe, $0a
	db $f5, $08
	db $f4, $00
	db $fc, $0b
	db $fa, $06
	db $f8, $01
	db $fd, $00
	db $f0, $03
	note 4, E_, 2
	db $f0, $02
	note 4, D_, 2
	db $f0, $01
	note 4, C_, 2
	db $f0, $03
	note 4, D_, 2
	db $f0, $01
	note 4, E_, 2
	db $f0, $02
	note 4, A_, 2
	db $f0, $03
	db $f8, $00
	note 4, G_, 12
	db $ff

PowerUpAwardSoundStream2:
	db $fe, $0a
	db $f4, $00
	db $fc, $0b
	db $fa, $06
	db $f8, $01
	db $f0, $03
	note 4, G_, 2
	note 4, F_, 2
	note 4, E_, 2
	note 4, F_, 2
	note 4, G_, 2
	note 4, D_, 2
	note 4, C_, 12
	db $ff
