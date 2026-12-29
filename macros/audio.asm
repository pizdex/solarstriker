; Music stream entries (see engine/audio.asm: ReadNextAudioStreamEntry).
; Every entry is two bytes: a first byte selecting the entry kind and
; an argument byte. The note macro packs octave and pitch into the
; first byte (hi/lo nibble); rest is the first byte 0.

MACRO note
	dn (\1), (\2) ; pitch
	db (\3) ; length
ENDM

MACRO rest
	note 0, 0, \1 ; length
ENDM

; Noise channel (hardware channel 4) only: first byte is an index
; into NoiseNoteTable - 1 (i.e. index + 1), not a packed note.
; First byte 0 is a rest, so use rest for that instead.
MACRO noise
	db (\1), (\2) ; noise index, length
ENDM

; Loop ($90-$9f): first byte low nibble is the repeat count
; (0 = jump only), argument is a signed offset in entries
; (2-byte units) relative to this entry minus 2.
MACRO loop
	db $90 + (\1), (\2) ; repeat count, offset
ENDM

; Counted jump ($a0-$af): first byte low nibble is the repeat
; count (0 = unconditional), argument is a signed offset in
; entries relative to this entry minus 2.
MACRO countedJump
	db $a0 + (\1), (\2) ; repeat count, offset
ENDM

; Commands ($ed-$ff), dispatched on hardware channel type.
; Each takes the entry's argument byte. DispatchAudioCommand
; indexes AudioCommandCallbacks_* in reverse: $ed selects entry
; 18 and $ff selects entry 0, so the macro names below are the
; handler actually reached, not the table position. Some
; handlers are null slots on particular channel types; in the
; current data each of those opcodes appears on an active
; channel, except one `sweep 8` on channel type 2 in
; finalboss.asm, which is a no-op there (preserved as-is).
MACRO noteIndexOffset
	db $ed, (\1)
ENDM

MACRO lengthMode
	db $ee, (\1)
ENDM

MACRO pitchSequenceInterval
	db $ef, (\1)
ENDM

MACRO panningMask
	db $f0, (\1)
ENDM

MACRO masterVolume
	db $f1, (\1)
ENDM

; Wave channel (type 3) only; null on types 1, 2 and 4.
MACRO waveform
	db $f2, (\1)
ENDM

; Null on all channel types.
MACRO noop
	db $f3, (\1)
ENDM

; Pulse channels (types 1 and 2) only; null on types 3 and 4.
MACRO dutyCycle
	db $f4, (\1)
ENDM

; Pulse channel type 1 only; null on types 2, 3 and 4.
MACRO sweep
	db $f5, (\1)
ENDM

; Types 1-3 only; null on type 4.
MACRO pitchSequenceDelay
	db $f6, (\1)
ENDM

MACRO pitchSequence
	db $f7, (\1)
ENDM

MACRO volumeSequenceDuration
	db $f8, (\1)
ENDM

MACRO lengthPreserveDuty
	db $f9, (\1)
ENDM

MACRO volumeSequenceInterval
	db $fa, (\1)
ENDM

MACRO volumeLowBits
	db $fb, (\1)
ENDM

MACRO volumeSequencePointer
	db $fc, (\1)
ENDM

MACRO alternateVolume
	db $fd, (\1)
ENDM

MACRO baseVolume
	db $fe, (\1)
ENDM

MACRO stopPlayback
	db $ff, (\1)
ENDM

; Lone stream terminator: StopPlayback with no argument byte.
MACRO endStream
	db $ff
ENDM
