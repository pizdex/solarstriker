ScrollBackground:
; Map scroll?
	ld hl, wBackgroundScrollTimer
	inc [hl]
	ld a, [hl]
	cp 6
	ret nz

	xor a
	ld [hl], a
	ld hl, wStageTickCounter
	inc [hl]
	ld a, [hli]
	or a
	jr nz, .updateScroll
	inc [hl]

.updateScroll:
	ld a, $01
	ld [wBlockDrawIdle], a
	ld a, [wDisableBackgroundScroll]
	or a
	ret nz

	ld hl, rSCY
	dec [hl]
	ld de, wCurrentBlockId
	ld a, [de]
	cp $ff
	ret z

	inc de
	inc de
	ld a, [hl]
	and $0f
	jr nz, .nextMapBlock

	ld [de], a
	ld hl, wBackgroundDrawRowPosition
	ld bc, wBlockDrawDestination
	ld a, [hli]
	and $f0
	or $02
	ld [bc], a
	inc bc
	ld a, [hli]
	ld [bc], a
	ret

.nextMapBlock:
	ld a, [de]
	or a
	ret nz

	ld a, [wBlockDrawIdle]
	or a
	ret z

	call ReadNextMapBlock
	ld hl, wCurrentRowBlockCounter
	inc [hl]
	ld a, [hli]
	cp $0e
	ret nz

	inc a
	ld [hld], a
	xor a
	ld [hl], a
	jp MoveMapPositionUpOneBlockRow

DrawInitialBackground:
	ld de, wBackgroundRowPosition
	ld hl, wBackgroundDrawRowPosition
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hl], a

	ld hl, wMapReadPointer
	xor a
	ld [hli], a
	ld a, $d2
	ld [hl], a
	ld b, $0b

CopyBlockRow:
	ld hl, wBackgroundDrawRowPosition
	ld de, wBlockDrawDestination
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld c, $0e

ProcessBackgroundBlock:
	push bc
	call ReadNextMapBlock
	call DrawMapBlock
	pop bc
	dec c
	jr nz, ProcessBackgroundBlock

	push bc
	call MoveMapPositionUpOneBlockRow
	pop bc
	dec b
	jr nz, CopyBlockRow

	ld hl, wBackgroundDrawRowPosition
	ld de, wBlockDrawDestination
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	ld a, $01
	ld [wBlockDrawIdle], a
	xor a
	ld [wCurrentRowBlockCounter], a
	ret

ReadNextMapBlock:
	ld hl, wMapReadPointer
	ld a, [hli]
	ld e, a
	ld a, [hld]
	ld d, a
	ld bc, wCurrentBlockId
	ld a, [de]
	ld [bc], a
	cp $ff
	ret z

	inc de
	ld a, e
	ld [hli], a
	ld [hl], d
	ld a, [bc]
	ld h, 0
	ld l, a
	ld de, wd000
	add hl, hl
	add hl, hl
	add hl, de
	ld d, h
	ld a, l
	ld hl, wMapBlockPointer
	ld [hli], a
	ld [hl], d
	xor a
	ld [wBlockDrawIdle], a
	ret

DrawMapBlock:
	ld a, [wBlockDrawIdle]
	or a
	ret nz

	ld hl, wMapBlockPointer
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wBlockDrawDestination
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	inc de
	ld bc, $001e
	add hl, bc
	ld a, [de]
	ld [hli], a
	inc de
	ld a, [de]
	ld [hli], a
	ld hl, wBlockDrawDestination
	inc [hl]
	inc [hl]
	ld a, $01
	ld [wBlockDrawIdle], a
	ret

MoveMapPositionUpOneBlockRow:
	ld hl, wBackgroundRowPosition
	ld d, h
	ld e, l
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld bc, $ffc0
	add hl, bc
	ld a, l
	ld b, a
	ld [de], a
	ld a, h
	cp $97
	jr nz, StoreMapRowPosition
	ld a, $9b

StoreMapRowPosition:
	ld hl, wca8b
	inc de
	ld [de], a
	ld [hld], a
	ld [hl], b
	ret

ApplyScrollOffsetToNonPlayerEntities:
	ld a, [wPendingHorizontalScrollOffset]
	or a
	ret z

	ld c, a
	ld hl, wc790
	ld b, $27
ApplyScrollOffsetLoop:
	ld a, [hli]
	or a
	jr z, SkipEntityBytes

	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	ld de, $04
	add hl, de
	ld a, [hl]
	add c
	ld [hli], a
	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	inc hl
	ld a, [hl]
	add c
	ld [hli], a
	jr MoveToNextEntity

SkipEntityBytes:
	ld de, $0b
	add hl, de

MoveToNextEntity:
	ld de, $04
	add hl, de
	dec b
	jr nz, ApplyScrollOffsetLoop

	ld a, b
	ld [wPendingHorizontalScrollOffset], a
	ret

BuildShadowOAM:
	ld a, [wFirstEntityIndex]
	swap a
	ld l, a
	and $0f
	ld h, a
	ld a, l
	and $f0
	ld l, a
	ld de, wEntityTable
	add hl, de
	xor a
	ld [wOAMWriteOffset], a
	ld [wEntitiesProcessed], a

.nextEntity:
	push hl
	ld a, [hl]
	or a
	jp z, .advanceEntity

	ld de, wSpriteGridDimensions
	ld bc, $0005
	call CopyBytes
	ld hl, wSpriteDataPointer
	ld a, [hli]
	or [hl]
	jp z, .advanceEntity

	ld de, wSpriteDrawY
	ld hl, wSpriteBaseY
	ld bc, 4
	call CopyBytes
	ld a, [wSpriteGridDimensions]
	ld c, a
	and $0f
	ld b, a
	swap c
	ld a, c
	and $0f
	ld c, a
	ld a, [wOAMWriteOffset]
	ld e, a
	ld d, $c0

.writeSprite:
	push bc
	ld hl, wSpriteDrawY
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, [bc]
	ld [de], a
	inc bc
	inc de
	ld a, [bc]
	ld [de], a
	inc bc
	inc de
	ld a, b
	ld [hld], a
	ld [hl], c
	ld hl, wSpriteDrawX
	ld a, [hl]
	add $08
	ld [hld], a
	pop bc
	dec b
	jp nz, .writeSprite

	ld a, [hl]
	add $10
	ld [hli], a
	ld a, [wSpriteBaseX]
	ld [hl], a
	ld a, [wSpriteGridDimensions]
	and $0f
	ld b, a
	dec c
	jp nz, .writeSprite

	ld a, e
	ld [wOAMWriteOffset], a

.advanceEntity:
	ld hl, wEntitiesProcessed
	ld a, [hl]
	inc a
	ld [hl], a
	cp $28
	jr z, .finishEntities

	pop hl
	ld de, $10
	add hl, de
	ld a, h
	cp $ca
	jp nz, .nextEntity

	ld hl, wEntityTable
	jp .nextEntity


.finishEntities:
	pop hl
	ld a, [wOAMWriteOffset]
	ld l, a
	ld h, $c0

.clearUnusedBuffer:
	xor a
	ld [hli], a
	ld a, l
	cp $f0
	jr c, .clearUnusedBuffer

	ld hl, wFirstEntityIndex
	ld a, [hl]
	inc a
	ld [hl], a
	cp $27
	jr nz, .setOAMFlag

	xor a
	ld [hl], a

.setOAMFlag:
	ld a, $01
	ld [wOAMReady], a
	ret

ScrollBackgroundHorizontal:
	ld a, [hl]
	and $03
	ret z

	ld a, [hli]
	cp $04
	jr c, AccumulateRightwardScroll

	ld a, [wCalculatedXMovement]
	cpl
	inc a
	add [hl]
	ld b, a
	and $03
	ld [hli], a
	srl b
	srl b
	xor a
	sub b
	ld b, a
	inc hl
	jr ApplyHorizontalScroll

AccumulateRightwardScroll:
	inc hl
	ld a, [wCalculatedXMovement]
	add [hl]
	ld b, a
	and $03
	ld [hli], a
	srl b
	srl b

ApplyHorizontalScroll:
	ldh a, [rSCX]
	add b
	ldh [rSCX], a
	xor a
	sub b
	ld [hli], a
	add [hl]
	ld [hl], a
	jp ApplyScrollOffsetToNonPlayerEntities
