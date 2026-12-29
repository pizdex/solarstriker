; Channel index at record offset $04 is 1-based.
AudioCommandTables:
	dw AudioCommandHandlers_1
	dw AudioCommandHandlers_2
	dw AudioCommandHandlers_3
	dw AudioCommandHandlers_4

AudioCommandHandlers_1:
	; One pointer per command, ordered $FF down to $ED; $0000 skips the command.
	dw AudioCmd_StopPlayback ; $FF
	dw AudioCmd_SetBaseVolume ; $FE
	dw AudioCmd_SetAlternateVolume ; $FD
	dw AudioCmd_SetVolumeSequencePointer ; $FC
	dw AudioCmd_SetVolumeLowBits ; $FB
	dw AudioCmd_SetVolumeSequenceInterval ; $FA
	dw AudioCmd_SetLengthPreserveDuty ; $F9
	dw AudioCmd_SetVolumeSequenceDurationShortening ; $F8
	dw AudioCmd_SetPitchSequenceIndex ; $F7
	dw AudioCmd_SetPitchSequenceStartDelay ; $F6
	dw AudioCmd_SetSweep ; $F5
	dw AudioCmd_SetDutyCycle ; $F4
	dw $0000 ; $F3
	dw $0000 ; $F2
	dw AudioCmd_SetMasterVolume ; $F1
	dw AudioCmd_SetPanningMask ; $F0
	dw AudioCmd_SetPitchSequenceStepInterval ; $EF
	dw AudioCmd_SetLengthMode ; $EE
	dw AudioCmd_SetNoteIndexOffset ; $ED

AudioCommandHandlers_2:
	; One pointer per command, ordered $FF down to $ED; $0000 skips the command.
	dw AudioCmd_StopPlayback ; $FF
	dw AudioCmd_SetBaseVolume ; $FE
	dw AudioCmd_SetAlternateVolume ; $FD
	dw AudioCmd_SetVolumeSequencePointer ; $FC
	dw AudioCmd_SetVolumeLowBits ; $FB
	dw AudioCmd_SetVolumeSequenceInterval ; $FA
	dw AudioCmd_SetLengthPreserveDuty ; $F9
	dw AudioCmd_SetVolumeSequenceDurationShortening ; $F8
	dw AudioCmd_SetPitchSequenceIndex ; $F7
	dw AudioCmd_SetPitchSequenceStartDelay ; $F6
	dw $0000 ; $F5
	dw AudioCmd_SetDutyCycle ; $F4
	dw $0000 ; $F3
	dw $0000 ; $F2
	dw AudioCmd_SetMasterVolume ; $F1
	dw AudioCmd_SetPanningMask ; $F0
	dw AudioCmd_SetPitchSequenceStepInterval ; $EF
	dw AudioCmd_SetLengthMode ; $EE
	dw AudioCmd_SetNoteIndexOffset ; $ED

AudioCommandHandlers_3:
	; One pointer per command, ordered $FF down to $ED; $0000 skips the command.
	dw AudioCmd_StopPlayback ; $FF
	dw AudioCmd_SetBaseVolume ; $FE
	dw AudioCmd_SetAlternateVolume ; $FD
	dw AudioCmd_SetVolumeSequencePointer ; $FC
	dw $0000 ; $FB
	dw AudioCmd_SetVolumeSequenceInterval ; $FA
	dw AudioCmd_SetLengthPreserveDuty ; $F9
	dw AudioCmd_SetVolumeSequenceDurationShortening ; $F8
	dw AudioCmd_SetPitchSequenceIndex ; $F7
	dw AudioCmd_SetPitchSequenceStartDelay ; $F6
	dw $0000 ; $F5
	dw $0000 ; $F4
	dw $0000 ; $F3
	dw AudioCmd_SetWaveform ; $F2
	dw AudioCmd_SetMasterVolume ; $F1
	dw AudioCmd_SetPanningMask ; $F0
	dw AudioCmd_SetPitchSequenceStepInterval ; $EF
	dw AudioCmd_SetLengthMode ; $EE
	dw AudioCmd_SetNoteIndexOffset ; $ED

AudioCommandHandlers_4:
	; One pointer per command, ordered $FF down to $ED; $0000 skips the command.
	dw AudioCmd_StopPlayback ; $FF
	dw AudioCmd_SetBaseVolume ; $FE
	dw AudioCmd_SetAlternateVolume ; $FD
	dw AudioCmd_SetVolumeSequencePointer ; $FC
	dw AudioCmd_SetVolumeLowBits ; $FB
	dw AudioCmd_SetVolumeSequenceInterval ; $FA
	dw AudioCmd_SetLengthPreserveDuty ; $F9
	dw AudioCmd_SetVolumeSequenceDurationShortening ; $F8
	dw $0000 ; $F7
	dw $0000 ; $F6
	dw $0000 ; $F5
	dw $0000 ; $F4
	dw $0000 ; $F3
	dw $0000 ; $F2
	dw AudioCmd_SetMasterVolume ; $F1
	dw AudioCmd_SetPanningMask ; $F0
	dw $0000 ; $EF
	dw AudioCmd_SetLengthMode ; $EE
	dw $0000 ; $ED
