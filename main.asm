INCLUDE "constants.asm"

SECTION "bank1", ROMX, BANK[1]

INCLUDE "engine/boss_destructor.asm"
INCLUDE "engine/boss_ultra_crusher.asm"
INCLUDE "engine/boss_epikhan.asm"
INCLUDE "engine/boss_omniquad.asm"
INCLUDE "engine/boss_xenocrypt.asm"
INCLUDE "engine/boss_quasi_obiterator.asm"
INCLUDE "engine/boss_common.asm"

INCLUDE "engine/audio.asm"
INCLUDE "data/notes.asm"
INCLUDE "engine/copy.asm"
INCLUDE "data/music.asm"
INCLUDE "data/sound_effects.asm"
INCLUDE "data/unidentified_bank1_tail_data.asm"


SECTION "bank2", ROMX, BANK[2]

INCLUDE "gfx/gfx.asm"


SECTION "bank3", ROMX, BANK[3]

INCLUDE "data/stage_backgrounds.asm"
INCLUDE "data/stage_event_streams.asm"
