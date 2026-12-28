
StageAnnouncementEntityTemplate:
	db $27, $08, $08, $00, $00, $10, $10, $01

StageAnnouncementGraphicsTable:
	dw Stage1AnnouncementGraphics
	dw Stage2AnnouncementGraphics
	dw Stage3AnnouncementGraphics
	dw Stage4AnnouncementGraphics
	dw Stage5AnnouncementGraphics
	dw Stage6AnnouncementGraphics

Stage1AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a2, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage2AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a4, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage3AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a6, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage4AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00
	db $bc, $00, $00, $00, $a8, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00
	db $e4, $00, $00, $00

Stage5AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $aa, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00

Stage6AnnouncementGraphics:
	db $d8, $00, $da, $00, $b4, $00, $c0, $00, $bc, $00, $00, $00, $ac, $00, $00, $00
	db $d6, $00, $bc, $00, $b4, $00, $ba, $00, $e4, $00, $00, $00
Stage8PlayerGraphics:
	db $02, $00, $04, $00
