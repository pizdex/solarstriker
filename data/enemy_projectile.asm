
EnemyProjectileEntityTemplate:
	db $11, $08, $04, $06, $02, $0a, $06
EnemyProjectileGraphics:
	db $0a, $00
AlternateEnemyProjectileObjectTemplate:
	db $11, $08, $04, $00, $00, $10, $08
AlternateEnemyProjectileGraphics:
	db $10, $00

EnemyShotMovementIndexByPowerLevel:
	db $00, $01, $01, $02, $02, $03, $03, $03

EnemyShotMovementTablePointers:
	dw EnemyShotMovementTable0
	dw EnemyShotMovementTable1
	dw EnemyShotMovementTable2
	dw EnemyShotMovementTable3
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4
	dw EnemyShotMovementTable4

FiringSequenceSpawnCounts:
	db $01, $02, $02, $03, $03, $04, $05, $05, $05, $05, $05, $05, $05, $05, $05, $05
FiringSequenceDirectionTable:
	db $04, $04, $04, $04, $04, $04, $04, $04, $02, $06, $02, $06, $02, $06, $02, $06
	db $00, $04, $00, $04, $00, $04, $00, $04, $03, $04, $05, $03, $04, $05, $05, $07
	db $01, $03, $05, $07, $01, $03, $05, $07, $00, $02, $04, $06, $00, $02, $04, $06
	db $02, $03, $04, $05, $06, $04, $04, $04, $06, $07, $00, $01, $02, $03, $04, $05
	db $00, $01, $05, $09, $0a, $04, $04, $04, $02, $04, $05, $06, $08, $04, $04, $04
	db $01, $03, $05, $07, $09, $04, $04, $04, $03, $04, $05, $06, $07, $04, $04, $04
EnemyShotMovementTable0:
	db $dc, $00, $e7, $19, $00, $24, $19, $19, $24, $00, $19, $e7, $00, $dc, $e7, $e7
EnemyShotMovementTable1:
	db $d8, $00, $e4, $1c, $00, $28, $1c, $1c, $28, $00, $1c, $e4, $00, $d8, $e4, $e4
EnemyShotMovementTable2:
	db $d0, $00, $de, $22, $00, $30, $22, $22, $30, $00, $22, $de, $00, $d0, $de, $de
EnemyShotMovementTable3:
	db $c8, $00, $d8, $28, $00, $38, $28, $28, $38, $00, $28, $d8, $00, $c8, $d8, $d8
EnemyShotMovementTable4:
	db $c0, $00, $d3, $2d, $00, $40, $2d, $2d, $40, $00, $2d, $d3, $00, $c0, $d3, $d3
	db $b0, $00, $c7, $39, $00, $50, $39, $39, $50, $00, $39, $c7, $00, $b0, $c7, $c7
EnemyShotAlternateMovementTable:
	db $a0, $00, $bc, $44, $00, $60, $44, $44, $60, $00, $44, $bc, $00, $a0, $bc, $bc
EnemyShotAdditionalMovementTable:
	db $00, $40, $2d, $2d, $3b, $18, $3e, $0c, $3f, $06, $40, $00, $3f, $fa, $3e, $f4
	db $3b, $e8, $2d, $d3, $00, $c0
EnemyShotAdditionalAlternateMovementTable:
	db $00, $60, $44, $44, $59, $25, $5d, $13, $5f, $09
	db $60, $00, $5f, $f7, $5d, $ed, $59, $db, $44, $bc, $00, $a0
