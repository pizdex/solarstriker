; Created with mgbdis v1.4 - Game Boy ROM disassembler by Matt Currie and contributors.
; https://github.com/mattcurrie/mgbdis

BackgroundBlockDefinitions_0::
	dr $c000, $c1b0

BackgroundMap_0::
	dr $c1b0, $c200

unkData_003_4200::
	dr $c200, $c2a0

BackgroundMap_1::
	dr $c2a0, $c390

BackgroundMap_2::
	dr $c390, $c480

BackgroundBlockDefinitions_1::
	dr $c480, $c530

BackgroundMap_3::
	dr $c530, $c620

BackgroundMap_4::
	dr $c620, $cb70

BackgroundBlockDefinitions_2::
	dr $cb70, $cd50

BackgroundMap_5::
	dr $cd50, $d2a0

BackgroundMap_6::
	dr $d2a0, $d7f0
BackgroundBlockDefinitions_4::
	dr $d7f0, $d820
BackgroundMap_8::
	dr $d820, $d8b0

TitleScreenBlockDefinitions::
	db $00, $00, $00, $00, $01, $02, $02, $01, $03, $03, $00, $00, $00, $04, $13, $14
	db $05, $06, $15, $16, $07, $08, $17, $18, $09, $0a, $19, $1a, $0b, $0c, $1b, $1c
	db $0d, $0e, $1d, $1e, $0f, $10, $1f, $20, $11, $12, $21, $22, $23, $24, $32, $33
	db $25, $26, $34, $35, $27, $28, $36, $37, $29, $2a, $38, $39, $2b, $2c, $3a, $3b
	db $2d, $2e, $3c, $3d, $2f, $30, $3e, $3f, $31, $00, $40, $41, $42, $43, $52, $53
	db $44, $45, $00, $54, $46, $47, $00, $55, $48, $49, $56, $57, $4a, $4b, $58, $59
	db $4c, $4d, $00, $00, $4e, $4f, $5a, $5b, $50, $51, $00, $00, $5c, $5d, $62, $62
	db $5e, $5f, $62, $62, $60, $61, $62, $62, $48, $09, $00, $04, $00, $00, $00, $00

TitleScreenBackgroundMap::
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $00, $00, $00, $1b, $1c, $1b, $1b, $1b, $1c, $1c
	db $1b, $1d, $1b, $00, $00, $00, $00, $00, $13, $14, $15, $16, $17, $18, $19, $1a
	db $00, $00, $00, $00, $00, $00, $0b, $0c, $0d, $0e, $0f, $10, $11, $12, $00, $00
	db $00, $00, $00, $00, $03, $04, $05, $06, $07, $08, $09, $0a, $00, $00, $00, $00
	db $00, $02, $02, $02, $02, $02, $02, $02, $02, $02, $02, $00, $00, $00, $00, $01
	db $01, $01, $01, $01, $01, $01, $01, $01, $01, $00, $00, $00, $ff, $50, $0a, $12

GameOverBlockDefinitions::
	dr $d9c0, $da20

GameOverBackgroundMap::
	dr $da20, $dab0

unkData_003_5ab0::
	dr $dab0, $dad0
BackgroundBlockDefinitions_3::
	dr $dad0, $db50
BackgroundMap_7::
	dr $db50, $dbc0

unkData_003_5bc0::
	dr $dbc0, $e000

Stage0EventStream::
	dr $e000, $e020

INCLUDE "data/data_003_6020.asm"

Stage2EventStream::
	dr $e420, $e820

Stage3EventStream::
	dr $e820, $ec20

Stage4EventStream::
	dr $ec20, $f020

Stage5EventStream::
	dr $f020, $f420

Stage6EventStream::
	dr $f420, $f820

Stage7EventStream::
	dr $f820, $f840

Stage8EventStream::
	dr $f840, $10000
