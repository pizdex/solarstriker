INCLUDE "constants.asm"

SECTION "bank1", ROMX, BANK[1]

INCLUDE "mgbdis/bank_001.asm"


SECTION "bank2", ROMX, BANK[2]

INCLUDE "gfx/gfx.asm"


SECTION "bank3", ROMX, BANK[3]

INCLUDE "mgbdis/bank_003.asm"
