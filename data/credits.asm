CreditsWindowDestinationTable:
; CreditsProducerText
	dw $9c02
	dw $9c02 + $20

; CreditsDirectorText
	dw $9c02
	dw $9c02 + $20
	dw $9c02 + $40

; CreditsProgrammerText
	dw $9c02
	dw $9c02 + $20
	dw $9c02 + $40

; CreditsMusicSoundText
	dw $9c02
	dw $9c02 + $20

; CreditsDesignText
	dw $9c02
	dw $9c02 + $20
	dw $9c02 + $40

	dw $9c02 + $20
	dw $9c02 + $40

; CreditsSpecialThanksText
	dw $9c02
	dw $9c02 + $20
	dw $9c02 + $40

	dw $9c02 + $20
	dw $9c02 + $40

	dw $9c02 + $20
	dw $9c02 + $40

	dw $9c02 + $20
	dw $9c02 + $40

; CreditsSolarStrikerText
	dw $9c02
	dw $9c02 + $20
	dw $9c02 + $40
	dw $9c02 + $60

CreditsTextPointerTable:
	dw CreditsProducerText
	dw CreditsGYokoiText
	dw CreditsDirectorText
	dw CreditsSOkadaText
	dw CreditsKTerasakiText
	dw CreditsProgrammerText
	dw CreditsKSugimotoText
	dw CreditsProgrammerBlankText
	dw CreditsMusicSoundText
	dw CreditsTOsadaText
	dw CreditsDesignText
	dw CreditsAHigashiyaText
	dw CreditsKYamagamiText
	dw CreditsKKatsuyamaText
	dw CreditsKHayashiText
	dw CreditsSpecialThanksText
	dw CreditsHHirayamaText
	dw CreditsYFujiiText
	dw CreditsKTakeuchiText
	dw CreditsHAyrtonWadaText
	dw CreditsYKawakamiText
	dw CreditsMNakataniText
	dw CreditsHNakazawaText
	dw CreditsYArashibaText
	dw CreditsSolarStrikerText
	dw CreditsCopyrightBlankText0
	dw CreditsCopyrightBlankText1
	dw CreditsCopyrightText

CreditsProducerText:		db "PRODUCER@@@@@@@@@"
CreditsGYokoiText:		db "G.YOKOI@@@@@@@@@@"


CreditsDirectorText:		db "DIRECTOR@@@@@@@@@"
CreditsSOkadaText:		db "S.OKADA@@@@@@@@@@"
CreditsKTerasakiText:	db "K.TERASAKI@@@@@@@"


CreditsProgrammerText:		db "PROGRAMMER@@@@@@@"
CreditsKSugimotoText:		db "K.SUGIMOTO@@@@@@@"
CreditsProgrammerBlankText:			db "@@@@@@@@@@@@@@@@@"


CreditsMusicSoundText:		db "MUSIC@SOUND@@@@@@"
CreditsTOsadaText:		db "T.OSADA@@@@@@@@@@"


CreditsDesignText:			db "DESIGN@@@@@@@@@@@"
CreditsAHigashiyaText:		db "A.HIGASHIYA@@@@@@"
CreditsKYamagamiText:		db "K.YAMAGAMI@@@@@@@"

CreditsKKatsuyamaText:		db "K.KATSUYAMA@@@@@@"
CreditsKHayashiText:		db "K.HAYASHI@@@@@@@@"


CreditsSpecialThanksText:		db "SPECIAL THANKS TO"
CreditsHHirayamaText:		db "H.HIRAYAMA@@@@@@@"
CreditsYFujiiText:			db "Y.FUJII@@@@@@@@@@"

CreditsKTakeuchiText:		db "K.TAKEUCHI@@@@@@@"
CreditsHAyrtonWadaText:		db "H.AYRTON.WADA@@@@"

CreditsYKawakamiText:		db "Y.KAWAKAMI@@@@@@@"
CreditsMNakataniText:		db "M.NAKATANI@@@@@@@"

CreditsHNakazawaText:		db "H.NAKAZAWA@@@@@@@"
CreditsYArashibaText:		db "Y.ARASHIBA@@@@@@@"


CreditsSolarStrikerText:		db "@SOLARSTRIKER@@@@"
CreditsCopyrightBlankText0:			db "@@@@@@@@@@@@@@@@@"
CreditsCopyrightBlankText1:			db "@@@@@@@@@@@@@@@@@"
CreditsCopyrightText:
	;	     (©)  1    9    8    9           N  i  n  t  e  n  d  o
	db	$bf, $fc, $a2, $b2, $b0, $b2, $bf, $ea, $eb, $ec, $ed, $ee, $ef, $bf, $bf, $bf, $bf
