AudioWaveformTable:
	; $4703-$4802: 16 waveforms, 16 bytes each (32 packed 4-bit samples).
	; Waveforms $0A-$0F contain identical data.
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

; $4803-$487A: 15 volume sequences, 8 bytes (16 packed 4-bit steps) each.
; Indices $01-$0F select sequences; index $00 disables volume sequencing.
; Steps read the high nibble first, then the low nibble; step 15 is held.
AudioVolumeSequenceTable:
AudioVolumeSequence01: ; $01:$4803-$480A
	db $ff, $cc, $aa, $aa, $aa, $88, $88, $77

AudioVolumeSequence02: ; $01:$480B-$4812
	db $ff, $55, $77, $99, $aa, $bb, $dd, $ff

AudioVolumeSequence03: ; $01:$4813-$481A
	db $fe, $dc, $ba, $98, $89, $ab, $cd, $ef

AudioVolumeSequence04: ; $01:$481B-$4822
	db $89, $ab, $cd, $ef, $fe, $dc, $ba, $98

AudioVolumeSequence05: ; $01:$4823-$482A
	db $fd, $b9, $75, $31, $ec, $a8, $64, $20

AudioVolumeSequence06: ; $01:$482B-$4832
	db $fe, $dc, $cd, $ed, $ca, $86, $42, $10

AudioVolumeSequence07: ; $01:$4833-$483A
	db $fd, $b9, $ab, $97, $65, $43, $21, $10

AudioVolumeSequence08: ; $01:$483B-$4842
	db $44, $44, $44, $46, $67, $8a, $cf, $b8

AudioVolumeSequence09: ; $01:$4843-$484A
	db $ff, $a8, $ff, $a8, $77, $66, $55, $42

AudioVolumeSequence0A: ; $01:$484B-$4852
	db $ff, $11, $11, $11, $11, $11, $11, $11

AudioVolumeSequence0B: ; $01:$4853-$485A
	db $ff, $cc, $88, $88, $66, $44, $22, $11

AudioVolumeSequence0C: ; $01:$485B-$4862
	db $ff, $aa, $88, $88, $88, $77, $66, $66

AudioVolumeSequence0D: ; $01:$4863-$486A
	db $bb, $aa, $66, $66, $44, $44, $22, $22

AudioVolumeSequence0E: ; $01:$486B-$4872
	db $ff, $ff, $88, $aa, $88, $77, $66, $55

AudioVolumeSequence0F: ; $01:$4873-$487A
	db $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff

; Signed frequency deltas applied by UpdateChannelPitchSequence: $00 holds pitch,
; $01 adds 1, $FF subtracts 1, and $80 restarts the selected sequence.
; Index $00 disables pitch sequencing; its $8000 entry is not a ROM pointer.

AudioPitchSequence01: ; $01:$487B
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $01, $00, $80

AudioPitchSequence02: ; $01:$4887
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $ff, $80

AudioPitchSequence03: ; $01:$4892
	db $01, $ff, $01, $ff, $01, $ff, $01, $ff, $01, $80

AudioPitchSequence04: ; $01:$489C
	db $00, $ff, $00, $01, $00, $80

AudioPitchSequence05: ; $01:$48A2
	db $00, $ff, $00, $01, $00, $ff, $80

AudioPitchSequence06: ; $01:$48A9
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence07: ; $01:$48B3
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence08: ; $01:$48BD
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence09: ; $01:$48C7
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0A: ; $01:$48D1
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0B: ; $01:$48DB
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0C: ; $01:$48E5
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0D: ; $01:$48EF
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0E: ; $01:$48F9
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

AudioPitchSequence0F: ; $01:$4903
	db $00, $ff, $00, $00, $01, $00, $00, $ff, $00, $80

; $490D-$492A: 16 little-endian lookup entries.
AudioPitchSequenceTable:
	dw AudioPitchSequence01 ; index $01
	dw AudioPitchSequence02 ; index $02
	dw AudioPitchSequence03 ; index $03
	dw AudioPitchSequence04 ; index $04
	dw AudioPitchSequence05 ; index $05
	dw AudioPitchSequence06 ; index $06
	dw AudioPitchSequence07 ; index $07
	dw AudioPitchSequence08 ; index $08
	dw AudioPitchSequence09 ; index $09
	dw AudioPitchSequence0A ; index $0A
	dw AudioPitchSequence0B ; index $0B
	dw AudioPitchSequence0C ; index $0C
	dw AudioPitchSequence0D ; index $0D
	dw AudioPitchSequence0E ; index $0E
	dw AudioPitchSequence0F ; index $0F

; $492B-$495B: raw lookup data preceding InitAudio.
; Lookup uses a 1-based index with base $492A; valid index range is unconfirmed.
AudioNoiseSettingsTable:
	db $6d, $15, $04, $19, $00, $12, $37, $70
	db $65, $8a, $8f, $d0, $d4, $60, $64, $70
	db $73, $19, $5a, $45, $65, $67, $69, $6b
	db $6d, $6e, $60, $63, $d4, $d8, $df, $65
	db $6a, $02, $04, $07, $55, $0a, $4f, $80
	db $87, $8a, $8f, $d0, $d4, $d8, $df, $3a
	db $6d
