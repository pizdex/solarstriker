AudioWaveformTable:
	db $01, $23, $45, $67, $89, $ab, $cd, $ef, $ed, $cb, $a9, $87, $65, $43, $21, $00
	db $9b, $e0, $ba, $98, $76, $54, $32, $10, $9b, $e0, $ba, $98, $76, $54, $32, $10
	db $fe, $dc, $ba, $98, $76, $54, $32, $10, $fe, $dc, $ba, $98, $76, $54, $32, $10
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $f0
	db $9b, $e0, $ba, $98, $76, $54, $32, $10, $9b, $e0, $ba, $98, $76, $54, $32, $10
	db $fd, $b9, $75, $31, $ec, $a8, $64, $20, $fd, $b9, $75, $31, $ec, $a8, $64, $20
	db $fe, $dc, $cd, $ed, $ca, $86, $42, $10, $fe, $dc, $cd, $ed, $ca, $86, $42, $10
	db $fd, $b9, $ab, $97, $65, $43, $21, $10, $fd, $b9, $ab, $97, $65, $43, $21, $10
	db $44, $44, $44, $46, $67, $8a, $cf, $b8, $44, $44, $44, $46, $67, $8a, $cf, $b8
	db $ff, $a8, $ff, $a8, $77, $66, $55, $42, $ff, $a8, $ff, $a8, $77, $66, $55, $42
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88
	db $ff, $aa, $88, $88, $88, $88, $88, $88, $ff, $aa, $88, $88, $88, $88, $88, $88

AudioVolumeSequenceTable:
	db $ff, $cc, $aa, $aa, $aa, $88, $88, $77, $ff, $55, $77, $99, $aa, $bb, $dd, $ff
	db $fe, $dc, $ba, $98, $89, $ab, $cd, $ef, $89, $ab, $cd, $ef, $fe, $dc, $ba, $98
	db $fd, $b9, $75, $31, $ec, $a8, $64

unkData_001_482a:
	db $20, $fe, $dc, $cd, $ed, $ca, $86, $42, $10, $fd, $b9, $ab, $97, $65, $43, $21
	db $10, $44, $44, $44, $46, $67, $8a, $cf, $b8, $ff, $a8, $ff, $a8, $77, $66, $55
	db $42, $ff, $11, $11, $11, $11, $11, $11, $11, $ff, $cc, $88, $88, $66, $44, $22
	db $11, $ff, $aa, $88, $88, $88, $77, $66, $66

AudioVolumeSequence0D:
	db $bb, $aa, $66, $66, $44, $44, $22, $22, $ff, $ff, $88, $aa, $88, $77, $66, $55
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

AudioPitchSequence01:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $01, $00, $80

AudioPitchSequence02:
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $80

AudioPitchSequence03:
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $80

AudioPitchSequence04:
	db $00, $ff, $00, $01, $00, $80

AudioPitchSequence05:
	db $00, $ff, $00, $01, $00, $ff, $80

AudioPitchSequence06:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence07:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence08:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence09:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0A:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0B:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0C:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0D:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0E:
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80, $00, $ff, $00, $00, $01, $00
	db $00, $ff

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
