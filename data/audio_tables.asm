AudioWaveformTable:
	dr $4703, $4803

AudioVolumeSequenceTable:
	db $ff, $cc, $aa, $aa, $aa, $88, $88, $77, $ff, $55, $77, $99, $aa, $bb, $dd, $ff
	db $fe, $dc, $ba, $98, $89, $ab, $cd, $ef, $89, $ab, $cd, $ef, $fe, $dc, $ba, $98
	db $fd, $b9, $75, $31, $ec, $a8, $64

unkData_001_482a:
	dr $482a, $4863

AudioVolumeSequence0D:
	db $bb, $aa, $66, $66, $44, $44, $22, $22, $ff, $ff, $88, $aa, $88, $77, $66, $55
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

AudioPitchSequence01:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $01, $00, $80

AudioPitchSequence02:
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $80

AudioPitchSequence03:
	dr $4892, $489c

AudioPitchSequence04:
	dr $489c, $48a2

AudioPitchSequence05:
	dr $48a2, $48a9

AudioPitchSequence06:
	dr $48a9, $48b3

AudioPitchSequence07:
	dr $48b3, $48bd

AudioPitchSequence08:
	dr $48bd, $48c7

AudioPitchSequence09:
	dr $48c7, $48d1

AudioPitchSequence0A:
	dr $48d1, $48db

AudioPitchSequence0B:
	dr $48db, $48e5

AudioPitchSequence0C:
	dr $48e5, $48ef

AudioPitchSequence0D:
	dr $48ef, $48f9

AudioPitchSequence0E:
	dr $48f9, $490b

AudioPitchSequenceTable:
	db $00, $80
	dw AudioPitchSequence01
	dw AudioPitchSequence02
	dw AudioPitchSequence03
	dw AudioPitchSequence04
	dw AudioPitchSequence05
	dw AudioPitchSequence06
	dw AudioPitchSequence07
	dw AudioPitchSequence08
	dw AudioPitchSequence09
	dw AudioPitchSequence0A
	dw AudioPitchSequence0B
	dw AudioPitchSequence0C
	dw AudioPitchSequence0D
	dw AudioPitchSequence0E
	db $03

unkData_001_492a:
; Percussion?
	dw $6d49
	db $15, $04, $19, $00, $12, $37, $70, $65, $8a, $8f, $d0, $d4, $60, $64, $70, $73, $19, $5a, $45, $65, $67, $69, $6b, $6d, $6e, $60, $63, $d4, $d8, $df, $65, $6a, $02, $04, $07, $55, $0a, $4f, $80, $87, $8a, $8f, $d0, $d4, $d8, $df, $3a, $6d
