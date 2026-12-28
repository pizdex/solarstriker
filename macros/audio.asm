MACRO note
	dn (\1), (\2) ; pitch
	db (\3) ; length
ENDM

MACRO rest
	note 0, 0, \1 ; length
ENDM
