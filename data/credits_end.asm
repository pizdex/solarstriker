
CreditsEndEntityInitTemplate:
	db $13, $08, $08, $00, $00, $10, $10, $01
CreditsEndObjectGraphics:
	db $bc, $00, $ce, $00, $ba, $00
FinalBossCutsceneInitTemplate:
	db $13, $08
	db $08, $00, $00, $10, $10, $01
FinalBossCutsceneGraphics:
	db $80, $00, $82, $00, $84, $00, $00, $00, $00, $00
	db $00, $00
PlayerShipCutsceneInitTemplate:
	db $24, $08, $08, $00, $00, $10, $10, $01
PlayerShipCutsceneGraphics:
	db $5a, $00, $5c, $00, $00, $00
	db $00, $00, $00, $00, $00, $00, $5e, $00, $60, $00
FinalBossCutsceneDestructionSmokeOffsets:
	db $04, $04, $00, $04, $04, $00
	db $00, $fc, $fc, $00, $00, $00, $fc, $fc, $fc, $04, $00, $04, $04, $fc
FinalMissionText:
	db $be, $c4
	db $ce, $b4, $ca, $bf, $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf
IsOverText:
	db $bf, $bf, $bf, $c4
	db $d8, $bf, $d0, $de, $bc, $d6, $bf, $bf, $bf, $bf
FinalMissionTextDuplicate:
	db $be, $c4, $ce, $b4, $ca, $bf
	db $cc, $c4, $d8, $d8, $c4, $d0, $ce, $bf
IsOverTextLeftTrimmed:
	db $c4, $d8, $bf, $d0, $de, $bc, $d6, $bf
	db $bf, $bf, $bf, $bf, $bf, $bf

FinalScoreTextPrefix:
	db $d8, $b8, $d0, $d6, $bc, $bf
