SetupMotherAtenaInitCallbacks:
	ld de, InitializeMotherAtenaBow
	call FindFreeCallbackSlot
	ld de, InitializeMotherAtenaThruster
	call FindFreeCallbackSlot
	ld a, $01
	ld [wMotherAtenaSetup], a
	ld de, .initializeMotherAtenaBody
	jp SetCallbackAndDispatch

.initializeMotherAtenaBody:
	ld bc, MotherAtenaBodyInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureMotherAtenaBody
	jp SetCallbackAndDispatch

InitializeMotherAtenaBow:
	ld bc, MotherAtenaBowInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, ConfigureMotherAtenaBow
	jp SetCallbackAndDispatch

ConfigureMotherAtenaBody:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, MotherAtenaBodyInitTemplate
	ld de, $30e1
	call ResetEntityAttributes
	ld de, MotherAtenaBodyGraphics
	call SetEntityGraphicsPointer

	ld de, MoveAtenaPartsRightDuringScroll
	jp SetCallbackAndDispatch

ConfigureMotherAtenaBow:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, MotherAtenaBowInitTemplate
	ld de, $4000
	call ResetEntityAttributes
	ld de, MotherAtenaBowGraphics
	call SetEntityGraphicsPointer
	ld de, MoveAtenaPartsRightDuringScroll
	jp SetCallbackAndDispatch

MoveAtenaPartsRightDuringScroll:
	ld hl, wBackgroundScrollTimer
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	ldh a, [rSCX]
	cp $12
	jp c, .setDepartureCallback

	ld a, [bc]
	call GetEntityStructPointer
	ld de, $01
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

.setDepartureCallback:
	ld de, .waitForMotherAtenaDeparture
	jp SetCallbackAndDispatch

.waitForMotherAtenaDeparture:
	ld a, [wMotherAtenaDeparture]
	or a
	jp z, AdvanceToNextCallback

	ld de, .updateMotherAtenaPartDeparture
	jp SetCallbackAndDispatch

.updateMotherAtenaPartDeparture:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, FreeEntityAndRemoveCallback

	ld hl, $0004
	add hl, bc
	ld a, [hl]
	inc [hl]
	inc hl
	and $07
	jr nz, .moveAtena

	inc [hl]

.moveAtena:
	ld a, [hl]
	call CalculateXMovement
	ld a, [wCalculatedXMovement]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	jp AdvanceToNextCallback

InitializeMotherAtenaThruster:
	ld a, [wCreditsEnded]
	or a
	jp z, AdvanceToNextCallback

	ld bc, MotherAtenaThrusterInitTemplate
	call TryInitializeEntityInFreeSlot
	or a
	jp z, RemoveCurrentCallback

	ld de, .configureMotherAtenaThruster
	jp SetCallbackAndDispatch


.configureMotherAtenaThruster:
	ld a, [bc]
	call GetEntityStructPointer
	ld bc, MotherAtenaThrusterInitTemplate
	ld de, $4012
	call ResetEntityAttributes
	ld de, .animateThrusterStartup
	jp SetCallbackAndDispatch


.animateThrusterStartup:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	inc [hl]
	cp $04
	jr z, .moveToNextPhase

	and $01
	add a
	ld l, a
	ld h, 0
	ld de, MotherAtenaThrusterStartupFrameTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	jp AdvanceToNextCallback

.moveToNextPhase:
	xor a
	ld [bc], a
	ld de, .animateThrusterSecondPhase
	jp SetCallbackAndDispatch


.animateThrusterSecondPhase:
	ld a, [bc]
	call GetEntityStructPointer
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	inc [hl]
	cp $03
	jr z, .movetoDeparture

	add a
	ld l, a
	ld h, 0
	ld de, MotherAtenaThrusterSecondPhaseFrameTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	jp AdvanceToNextCallback


.movetoDeparture:
	xor a
	ld [bc], a
	inc a
	ld [wMotherAtenaDeparture], a
	ld de, .updateMotherAtenaThrusterDeparture
	jp SetCallbackAndDispatch


.updateMotherAtenaThrusterDeparture:
	ld a, [bc]
	call GetEntityStructPointer
	inc hl
	inc hl
	ld a, [hl]
	cp $c0
	jp nc, .removeAtena

	ld hl, $0004
	add hl, bc
	ld a, [hl]
	inc [hl]
	inc hl
	and $07
	jr nz, .moveAtena

	inc [hl]

.moveAtena:
	ld a, [hl]
	call CalculateXMovement
	ld a, [wCalculatedXMovement]
	ld e, a
	ld d, 0
	call AddVelocityToEntityCoords
	inc bc
	ld a, [bc]
	inc a
	and $03
	ld [bc], a
	jp nz, AdvanceToNextCallback

	inc bc
	ld l, c
	ld h, b
	ld a, [hl]
	xor $01
	ld [hl], a
	add a
	ld l, a
	ld h, 0
	ld de, MotherAtenaThrusterDepartureFrameTable
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	call SetEntityGraphicsPointer
	jp AdvanceToNextCallback

.removeAtena:
	ld a, [bc]
	call GetEntityStructPointer
	ld de, InitializeCreditsEndEntity
	call FindFreeCallbackSlot
	jp FreeEntityAndRemoveCallback

MotherAtenaBodyInitTemplate:
	db $34
MotherAtenaBowInitTemplate:
	db $14

MotherAtenaBodyGraphics:
	db $06, $00, $08, $00, $0a, $00, $0c, $00, $0e, $00, $10, $00, $12, $00
	db $14, $00, $16, $00, $18, $00, $1a, $00, $1c, $00
MotherAtenaBowGraphics:
	db $1e, $00, $20, $00, $22, $00
	db $24, $00
MotherAtenaThrusterInitTemplate:
	db $12
MotherAtenaThrusterStartupFrameTable:
	db $eb, $31, $ef, $31
MotherAtenaThrusterSecondPhaseFrameTable:
	db $f3, $31, $f7, $31, $fb, $31

MotherAtenaThrusterDepartureFrameTable:
	db $ff, $31, $03
	db $32, $00, $00, $26, $00, $00, $00, $28, $00, $00, $00, $2a, $00, $00, $00, $2c
	db $00, $2e, $00, $30, $00
	db $32, $00
	db $34, $00
	db $36, $00
	db $38, $00

WaitAndClearCreditIndex:
	ld hl, 4
	add hl, bc
	inc [hl]
	ld a, [hl]
	or a
	jp nz, AdvanceToNextCallback

	xor a
	ld [wNextCreditsEntryIndex], a
	ld de, StartNextCreditsGroup
	jp SetCallbackAndDispatch

StartNextCreditsGroup:
	call .queueNextCreditsEntryDisplay
	ld a, $90
	ldh [rWX], a
	ld de, .waitAndQueueNextCredits
	jp SetCallbackAndDispatch

.waitAndQueueNextCredits:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	call .queueNextCreditsEntryDisplay
	ld a, [wNextCreditsEntryIndex]
	cp 2 ; +2
	jr z, .setSlideCreditsLeft
	cp 5 ; +3
	jr z, .setSlideCreditsLeft
	cp 8 ; +3
	jr z, .setSlideCreditsLeft
	cp 10 ; +2
	jr z, .setSlideCreditsLeft
	cp 13 ; +3
	jr z, .setSlideCreditsLeft
	cp 15 ; +2
	jr z, .setSlideCreditsLeft
	cp 18 ; +3
	jr z, .setSlideCreditsLeft
	cp 20 ; +2
	jr z, .setSlideCreditsLeft
	cp 22 ; +2
	jr z, .setSlideCreditsLeft
	cp 24 ; +2
	jr z, .setSlideCreditsLeft
	cp 28 ; +4
	jr z, .setSlideCreditsLeft

	jp AdvanceToNextCallback

.setSlideCreditsLeft
	ld de, .slideCreditsWindowLeft
	jp SetCallbackAndDispatch

.slideCreditsWindowLeft:
	ld a, [wTextCopyPending]
	or a
	jp nz, AdvanceToNextCallback

	ld hl, wCreditsWindowSlideCounter
	ld a, [hl]
	inc a
	ld [hl], a
	and $03
	jp nz, AdvanceToNextCallback

	ld hl, rWX
	dec [hl]
	ld a, [hl]
	cp $08
	jp nc, AdvanceToNextCallback

	ld de, .checkCreditsEnd
	jp SetCallbackAndDispatch


.checkCreditsEnd:
	ld hl, wNextCreditsEntryIndex
	ld a, [hli]
	cp $1c
	jr nz, .waitAndMoveToNextCreditsGroup

	ld a, $01
	ld [wCreditsEnded], a
	jp RemoveCurrentCallback


.waitAndMoveToNextCreditsGroup:
	inc [hl]
	ld a, [hl]
	cp $e0
	jp nz, AdvanceToNextCallback

	xor a
	ld [hl], a
	ld de, StartNextCreditsGroup
	jp SetCallbackAndDispatch

.queueNextCreditsEntryDisplay:
	ld a, [wNextCreditsEntryIndex]
	ld b, a
	ld a, $11
	ld [wTextCopyLength], a
	ld a, b
	add a
	ld l, a
	ld h, 0
	ld de, CreditsTextPointerTable
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, wTextCopySourcePointer
	ld [hli], a
	ld [hl], e
	ld a, b
	add a
	ld l, a
	ld h, 0
	ld de, CreditsWindowDestinationTable
	add hl, de
	ld a, [hli]
	ld e, [hl]
	ld hl, wTextCopyDestinationPointer
	ld [hli], a
	ld [hl], e
	ld a, b
	inc a
	ld [wTextCopyPending], a
	ld [wNextCreditsEntryIndex], a
	ret

INCLUDE "data/credits.asm"
