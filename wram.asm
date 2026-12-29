INCLUDE "constants.asm"

INCLUDE "vram.asm"

SECTION "WRAM", WRAM0

SECTION "OAM Buffer", WRAM0[$c000]

wShadowOAM:: ds $100 ; c000
wCallbackState:: ds $600 ; c100

; TODO: Replace with struct
wCallbackTable:: ds $20 * 2 ; c700

	ds $40 ; c740 - c77f

; Sprite related
wEntityTable:: ds $10 ; c780
wc790:: ds $10 ; c790
wc7a0:: ds $10 ; c7a0
wc7b0:: ds $10 ; c7b0
wc7c0:: ds $10 ; c7c0 (c7cd = Boss health?)
wc7d0:: ds $10 ; c7d0
wc7e0:: ds $10 ; c7e0
wc7f0:: ds $10 ; c7f0
wc800:: ds $10 ; c800
wc810:: ds $10 ; c810
wc820:: ds $60 ; c820
wc880:: ds $10 ; c880
wc890:: ds $10 ; c890
wc8a0:: ds $10 ; c8a0
wc8b0:: ds $10 ; c8b0
wc8c0:: ds $10 ; c8c0
wc8d0:: ds $10 ; c8d0
wc8e0:: ds $10 ; c8e0
wc8f0:: ds $10 ; c8f0
wc900:: ds $110 ; c900
wCallbackIndex:: db ; ca10
wAllocatedEntityIndex:: db ; ca11
wCurrentCallbackStatePtr:: ds 2 ; ca12
wEntityStructPtr:: ds 2 ; ca14
wCalculatedYMovement:: db ; ca16
wCalculatedXMovement:: db ; ca17
wOAMReady:: db ; ca18
wCurrentStage:: db ; ca19
wGameStartRequested:: db ; ca1a
wCreditsEnded:: db ; ca1b
wMotherAtenaDeparture:: db ; ca1c
wScreenShakeRequested:: db ; ca1d
wScreenShakeOffset:: db ; ca1e

	ds 1 ; ca1f

wPlayerDeathRequested:: db ; ca20
wWeaponPowerLevel:: db ; ca21
wSecondStageEventParamMask:: db ; ca22
wPlayerInput:: db ; ca23 (Joypad)
wPlayerShotCooldown:: db ; ca24
wPlayerDirectionIndex:: db ; ca25

	ds 2 ; ca26 - ca27

wPendingHorizontalScrollOffset:: db ; ca28
wHorizontalScrollOffset:: db ; ca29
wca2a:: db ; ca2a

	ds 1 ; ca2b

wEnemyShotSpeedLevel:: db ; ca2c
wMotherAtenaSetup:: db ; ca2d
wGameMode:: db ; ca2e
wEnableAltProjectileMovement:: db ; ca2f
wCollisionPointY:: db ; ca30
wCollisionPointX:: db ; ca31

	ds 1 ; ca32

wPlayerShotDamage:: db ; ca33
wSmokeSpawnY:: db ; ca34
wSmokeSpawnX:: db ; ca35

	ds $1a ; ca36 - ca4f

wca50:: db ; ca50
wWeaponShotSlots:: ds 3 ; ca51
wPlayerShotAllocationIndex:: db ; ca54

	ds $b ; ca55 - ca5f

wEnemyShotSpawnY:: db ; ca60
wEnemyShotSpawnX:: db ; ca61

	ds 1 ; ca62

wEnemyFiringSequenceSpawnY:: db ; ca63
wEnemyFiringSequenceSpawnX:: db ; ca64
wFiringPatternIndex:: db ; ca65
wFiringDirectionSequenceIndex:: db ; ca66

	ds 1 ; ca67

wPlayerInvincibilityTimer:: db ; ca68
wPlayerInvincible:: db ; ca69
wFiringCadenceCounter:: db ; ca6a
wFiringSpawnAttemptsCounter:: db ; ca6b

	ds 4 ; ca6c - ca6f

wOAMWriteOffset:: db ; ca70
wEntitiesProcessed:: db ; ca71
wSpriteGridDimensions:: db ; ca72
wSpriteBaseY:: db ; ca73
wSpriteBaseX:: db ; ca74
wSpriteDataPointer:: dw ; ca75
wSpriteDrawY:: db ; ca77
wSpriteDrawX:: db ; ca78
wSpriteReadPointer:: dw ; ca79
wFirstEntityIndex:: db ; ca7b

	ds 4 ; ca7c - ca7f

wBackgroundScrollTimer:: db ; ca80
wDisableBackgroundScroll:: db ; ca81
wStageTickCounter:: ds 2 ; ca82
wCurrentBlockId:: db ; ca84
wCurrentRowBlockCounter:: db ; ca85
wBackgroundRowComplete:: db ; ca86
wBlockDrawIdle:: db ; ca87
wBackgroundRowPosition:: db ; ca88

	ds 1 ; ca89

wBackgroundDrawRowPosition:: db ; ca8a
wca8b:: db ; ca8b
wMapBlockPointer:: dw ; ca8c
wMapReadPointer:: dw ; ca8e
wBlockDrawDestination:: db ; ca90

	ds $13 ; ca91 - caa3

wInitialObjCollisionFlag:: db ; caa4

	ds $d ; caa5 - cab1

wStageEventPointer:: ds 2 ; cab2

	ds 1 ; cab4

wScriptParamHighNibble:: db ; cab5
wScriptParamLowNibble:: db ; cab6

	ds 2 ; cab7 - cab8

wEnableQuickSoftReset:: db ; cab9

	ds 6 ; caba - cabf

wNextBossPartIndex:: db ; cac0
wBossEncounterEnding:: db ; cac1

	ds 1 ; cac2

wBossBackgroundHideTimer:: db ; cac3

	ds 1 ; cac4

wStageTransitionActive:: db ; cac5
wPlayerTransitionComplete:: db ; cac6
wPlayerExitPositionReached:: db ; cac7
wcac8:: db ; cac8
wStageReady:: db ; cac9
wBossActive:: db ; caca
wPlayerExitAllowed:: db ; cacb
wcacc:: db ; cacc

	ds 1 ; cacd

wNextDestructorOrbDirection:: db ; cace

	ds 1 ; cacf

wTextCopyPending:: db ; cad0
wCreditsWindowSlideCounter:: db ; cad1
wTextCopySourcePointer:: dw ; cad2
wTextCopyDestinationPointer:: dw ; cad4
wTextCopyLength:: db ; cad6

	ds 1 ; cad7

wNextCreditsEntryIndex:: db ; cad8
wCreditsGroupHoldTimer:: db ; cad9

	ds 6 ; cada - cadf

; "SCORE " or "PAUSE "
wHUDLabelTileBuffer:: ds 6 ; cae0

	ds $a ; cae6 - caef

; "SCORE 0000000"
wFinalScoreTextBuffer:: db ; caf0

	ds 5 ; caf1 - caf5

wcaf6:: db ; caf6

	ds $109 ; caf7 - cbff

SECTION "Audio RAM", WRAM0[$cc00]

; Sound engine variables
wAudio::
wAudioUpdateRunning:: db ; cc00
wCurrentPlaybackSlot:: db ; cc01
wCurrentAudioSlotRecordPointer:: db ; cc02
wcc03:: db ; cc03
wPlaybackSlotActiveTable:: db ; cc04

	ds 2 ; cc05 - cc06

wcc07:: db ; cc07
wPlaybackSlotPriorityTable:: db ; cc08

	ds 3 ; cc09 - cc0b

wCurrentSoftwareChannelId:: db ; cc0c
wCurrentAudioChannelRecordPointer:: db ; cc0d
wcc0e:: db ; cc0e
wChannelPlaybackSlotOwnerTable:: db ; cc0f

	ds 4 ; cc10 - cc13

wcc14:: db ; cc14
wSoftwareChannelActivity:: db ; cc15

	ds 4 ; cc16 - cc19

wcc1a:: db ; cc1a
wAudioPanningTable:: db ; cc1b

	ds 4 ; cc1c - cc1f

wcc20:: db ; cc20
wSoftwareChannelRegisterUpdatePending:: db ; cc21

	ds 5 ; cc22 - cc26

wHardwareChannel1List:: db ; cc27

	ds 3 ; cc28 - cc2a

wHardwareChannel2List:: db ; cc2b

	ds 3 ; cc2c - cc2e

wHardwareChannel3List:: db ; cc2f

	ds 3 ; cc30 - cc32

wHardwareChannel4List:: db ; cc33

	ds 3 ; cc34 - cc36

wAudioPanningAccumulator:: db ; cc37
wCurrentPlaybackRecord:: db ; cc38
wcc39:: db ; cc39
wcc3a:: db ; cc3a
wcc3b:: db ; cc3b

	ds 2 ; cc3c - cc3d

wcc3e:: db ; cc3e

	ds 1 ; cc3f

wcc40:: db ; cc40
wcc41:: db ; cc41

	ds 2 ; cc42 - cc43

wcc44:: db ; cc44

	ds 2 ; cc45 - cc46

wCurrentAudioStreamStartPointer:: db ; cc47
wcc48:: db ; cc48
wcc49:: db ; cc49
wcc4a:: db ; cc4a
wCurrentPlaybackHardwareChannel:: db ; cc4b
wcc4c:: db ; cc4c
wcc4d:: db ; cc4d
wcc4e:: db ; cc4e

	ds 1 ; cc4f

wcc50:: db ; cc50

	ds 1 ; cc51

wcc52:: db ; cc52

	ds 1 ; cc53

wcc54:: db ; cc54
wcc55:: db ; cc55

	ds 6 ; cc56 - cc5b

wcc5c:: db ; cc5c

	ds 1 ; cc5d

wcc5e:: db ; cc5e

	ds $e ; cc5f - cc6c

wcc6d:: db ; cc6d

	ds 4 ; cc6e - cc71

; Channel 2
wChannel2_InitialMusicAddress:: ds 2 ; cc72
wChannel2_MusicAddress:: ds 2 ; cc74

	ds 8 ; cc76 - cc7d

wcc7e:: db ; cc7e

	ds 7 ; cc7f - cc85

wcc86:: db ; cc86

	ds $14 ; cc87 - cc9a

wNoteFrequency:: ds 2 ; cc9b

; Channel 3
wChannel3_InitialMusicAddress:: ds 2 ; cc9d
wChannel3_MusicAddress:: ds 2 ; cc9f

	ds $27 ; cca1 - ccc7

; Channel 4
wChannel4_InitialMusicAddress:: ds 2 ; ccc8
wChannel4_MusicAddress:: ds 2 ; ccca

	ds $27 ; cccc - ccf2

wccf3:: db ; ccf3

	ds $2a ; ccf4 - cd1d

; SFX?
wcd1e:: ds 2 ; cd1e

	ds $29 ; cd20 - cd48

wcd49:: db ; cd49

	ds $2a ; cd4a - cd73

wSoftwareChannelBeingProcessed:: db ; cd74
wHardwareChannelBeingSearched:: db ; cd75
wAudioLoopRepeatCountTemp:: db ; cd76
wAudioVolumeTemp:: db ; cd77

	ds 6 ; cd78 - cd7d

wRequestedPlaybackHardwareChannel:: db ; cd7e
wRequestedPlaybackRepeatCount:: db ; cd7f
wRequestedAudioPriority:: db ; cd80

; Music header
wRequestedAudioPlaybackPointer:: db ; cd81
wcd82:: db ; cd82
wAllocatedPlaybackSlot:: db ; cd83
wCurrentPlaybackSoftwareChannel:: db ; cd84
wAudioStreamArgument:: db ; cd85
wcd86:: db ; cd86
wAudioEnd::

; Sound engine end

	ds $18 ; cd87 - cd9e

wcd9f:: db ; cd9f

	ds $1e0 ; cda0 - cf7f

wJoypadHeld:: db ; cf80
wJoypadPressed:: db ; cf81

	ds 4 ; cf82 - cf85

wVBlankOccurred:: db ; cf86
wcf87:: db ; cf87
wPlayerScore:: ds 7 ; cf88
wcf8f:: db ; cf8f

	ds 5 ; cf90 - cf94

wPlayerLives:: db ; cf95
wScoreExtraLifeReady:: db ; cf96
wGameOverFadeTimer:: db ; cf97
wGameOverExitTimer:: db ; cf98
wBossFiringSequenceIndex:: db ; cf99
wCurrentMusicPlaybackSlot:: db ; cf9a
wNextStageRequested:: db ; cf9b
wGameOverRequested:: db ; cf9c
wPauseRequested:: db ; cf9d

	ds 2 ; cf9e - cf9f

wSoundSuppressionTimer:: db ; cfa0
wBossMusicMode:: db ; cfa1
wcfa2:: db ; cfa2
wcfa3:: db ; cfa3
wBossAlternateFiringPositionCounter:: db ; cfa4

	ds $4b ; cfa5 - cfef

wcff0:: db ; cff0
wHighScore:: ds 7 ; cff1

	ds 2 ; cff8 - cff9

wStartAlreadyHeld:: db ; cffa
wSelectAlreadyHeld:: db ; cffb
wHardModeUnlocked:: db ; cffc

	ds 3 ; cffd - cfff

SECTION "WRAM 1", WRAMX

wd000:: ds $200 ; d000
wd200:: ds $550 ; d200

	ds $b0 ; d750 - d7ff

wd800:: ds $400 ; d800

	ds $400 ; dc00 - dfff
