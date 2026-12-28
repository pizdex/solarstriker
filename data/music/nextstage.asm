StageTransitionMusic::
; "Next stage" music
	db $03, $03
	dwb StageTransitionMusicStream1, $00
	dwb StageTransitionMusicStream2, $01
	dwb StageTransitionMusicStream3, $02
	dwb StageTransitionMusicStream4, $05

StageTransitionMusicStream1:
	db $fe, $08
	db $f5, $00
	db $f4, $40
	db $fc, $0e
	db $fa, $06
	db $fd, $00
	db $f8, $01
	db $f0, $03
	note 4, G_, 16
	note 4, F_, 16
	note 4, E_, 16
	note 4, D_, 8
	note 4, E_, 4
	note 4, F_, 4
	note 4, G_, 4
	db 0, 2
	note 4, G_, 4
	db 0, 2
	note 4, G_, 16
	db $fd, $03
	db 0, 8
	db $ff

StageTransitionMusicStream2:
	db $fe, $08
	db $f0, $03
	db $f4, $40
	db $fc, $0e
	db $fa, $06
	db $fd, $00
	db $f8, $01
	note 4, D_, 16
	note 4, C_, 16
	note 3, B_, 16
	note 3, A_, 8
	note 3, B_, 4
	note 4, C_, 4
	note 4, D_, 4
	db 0, 2
	note 4, D_, 4
	db 0, 2
	note 4, D_, 16
	db $fd, $03
	db 0, 8
	db $ff

StageTransitionMusicStream3:
	db $fe, $0f
	db $f0, $03
	db $fc, $0d
	db $f2, $01
	db $fa, $04
	db $f8, $01
	db $f0, $01
	note 1, G_, 2
	db $f0, $02
	note 1, G_, 2
	db $93, $fc
	db $f0, $01
	note 1, F_, 2
	db $f0, $02
	note 1, F_, 2
	db $93, $fc
	db $f0, $01
	note 1, E_, 2
	db $f0, $02
	note 1, E_, 2
	db $93, $fc
	db $f0, $01
	note 1, D_, 2
	db $f0, $02
	note 1, D_, 2
	db $91, $fc
	db $f0, $01
	note 1, E_, 2
	db $f0, $02
	note 1, E_, 2
	db $f0, $01
	note 1, F_, 2
	db $f0, $02
	note 1, F_, 2
	db $f0, $01
	note 1, G_, 2
	db $f0, $02
	db 0, 2
	db $f0, $01
	db 0, 2
	db $f0, $02
	note 1, G_, 2
	db $f0, $01
	db 0, 2
	db $f0, $02
	db 0, 2
	note 1, G_, 16
	db $fd, $03
	db 0, 8
	db $ff

StageTransitionMusicStream4:
	db $f8, $01, $fe, $08, $fd, $00, $f0, $03, $fc, $00, $fe
	db $06, $fb, $01, $f9, $38, $03, $02, $03, $02, $f0, $01, $fe, $09, $fb, $02, $f9
	db $50, $02, $02, $fe, $06, $f0, $03, $fb, $01, $f9, $38, $03, $02, $f0, $02, $fe
	db $09, $fb, $02, $f9, $50, $02, $02, $fe, $06, $f0, $03, $fb, $01, $f9, $38, $03
	db $02, $03, $02, $fe, $09, $f0, $01, $fb, $02, $f9, $50, $02, $02, $f0, $03, $fe
	db $06, $fb, $01, $f9, $38, $03, $02, $03, $02, $fe, $09, $f0, $02, $fb, $02, $f9
	db $50, $02, $02, $f0, $03, $fe, $06, $fb, $01, $f9, $38, $03, $02, $fe, $09, $f0
	db $01, $fb, $02, $f9, $50, $02, $02, $f0, $03, $fe, $06, $fb, $01, $f9, $38, $03
	db $02, $03, $02, $f0, $02, $fe, $09, $fb, $02, $f9, $50, $02, $02, $f0, $03, $fe
	db $06, $fb, $01, $f9, $38, $03, $02, $03, $02, $f0, $01, $fe, $09, $fb, $02, $f9
	db $50, $02, $02, $fe, $06, $f0, $03, $fb, $01, $f9, $38, $03, $02, $fe, $09, $f0
	db $02, $fb, $02, $f9, $50, $02, $02, $fe, $06, $f0, $03, $fb, $01, $f9, $38, $03
	db $02, $03, $02, $fe, $09, $f0, $01, $fb, $02, $f9, $50, $02, $02, $f0, $03, $fe
	db $06, $fb, $01, $f9, $38, $03, $02, $03, $02, $f0, $02, $fe, $09, $fb, $02, $f9
	db $50, $02, $02, $f0, $03, $fe, $06, $fb, $01, $f9, $38, $03, $02, $fe, $09, $f0
	db $01, $fb, $02, $f9, $50, $02, $02, $f0, $03, $fe, $06, $fb, $01, $f9, $38, $03
	db $02, $03, $02, $fe, $09, $f0, $02, $fb, $02, $f9, $50, $02, $02, $f0, $03, $02
	db $02, $fe, $0c, $f0, $01, $fb, $01, $f9, $38, $03, $02, $f0, $02, $03, $02, $fe
	db $09, $f0, $03, $fb, $02, $f9, $50, $02, $02, $fe, $0c, $f0, $01, $fb, $01, $f9
	db $38, $03, $02, $f0, $02, $03, $02, $fe, $0c, $f0, $03, $fb, $02, $f9, $50, $02
	db $04
	db $ff
