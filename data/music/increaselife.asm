ExtraLifeSound::
; Increase life tune
	db $03, $02
	dwb ExtraLifeSoundStream1, 4
	dwb ExtraLifeSoundStream2, 5
	dwb NULL, 0
	dw NULL

ExtraLifeSoundStream1:
 ; right ear
	db $fe, $0f
	db $f5, $08
	db $f4, $40
	db $fc, $0e
	db $fa, $03
	db $f8, $01
	db $fd, $01
	db $f0, $01
	note 4, E_, 2
	note 4, C_, 2
	note 4, G_, 2
	note 4, B_, 2
	note 5, C_, 2
	note 5, D_, 2
	note 5, G_, 12
	db $ff

ExtraLifeSoundStream2:
; left ear
	db $fe, $0f
	db $f4, $40
	db $fc, $0e
	db $fa, $03
	db $f8, $01
	db $fd, $01
	db $f0, $02
	note 4, C_, 2
	note 3, G_, 2
	note 4, E_, 2
	note 4, G_, 2
	note 4, G_, 2
	note 4, B_, 2
	note 5, C_, 12
	db $ff
