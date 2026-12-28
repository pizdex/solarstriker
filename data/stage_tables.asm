
StageBackgroundDataTable:
; Stage 0
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_0
; Stage 1
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_1
; Stage 2
	dw BackgroundBlockDefinitions_0
	dw BackgroundMap_2
; Stage 3
	dw BackgroundBlockDefinitions_1
	dw BackgroundMap_3
; Stage 4
	dw BackgroundBlockDefinitions_1
	dw BackgroundMap_4
; Stage 5
	dw BackgroundBlockDefinitions_2
	dw BackgroundMap_5
; Stage 6
	dw BackgroundBlockDefinitions_2
	dw BackgroundMap_6
; Stage 7
	dw BackgroundBlockDefinitions_3
	dw BackgroundMap_7
; Stage 8
	dw BackgroundBlockDefinitions_4
	dw BackgroundMap_8

StageTileGraphicsTable:
; Length, Address
; Stage 0
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 1
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 2
	dw $350
	dw Stage0To2BackgroundTileGraphics
; Stage 3
	dw $640
	dw Stage3And4BackgroundTileGraphics
; Stage 4
	dw $640
	dw Stage3And4BackgroundTileGraphics
; Stage 5
	dw $6b0
	dw Stage5And6BackgroundTileGraphics
; Stage 6
	dw $6b0
	dw Stage5And6BackgroundTileGraphics
; Stage 7
	dw $510
	dw Stage7BackgroundTileGraphics
; Stage 8
	dw $1a0
	dw Stage8BackgroundTileGraphics

StageEventDataPointerTable:
; Stage 0
	dw Stage0EventStream
; Stage 1
	dw Stage1EventStream
; Stage 2
	dw Stage2EventStream
; Stage 3
	dw Stage3EventStream
; Stage 4
	dw Stage4EventStream
; Stage 5
	dw Stage5EventStream
; Stage 6
	dw Stage6EventStream
; Stage 7
	dw Stage7EventStream
; Stage 8
	dw Stage8EventStream
