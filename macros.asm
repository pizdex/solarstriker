INCLUDE "macros/audio.asm"
INCLUDE "macros/const.asm"
INCLUDE "macros/data.asm"

MACRO bankswitch
	ld a, (\1)
	ld [rROM2B], a
ENDM
