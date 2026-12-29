AudioCommandTables:
	dw AudioCommandCallbacks_1
	dw AudioCommandCallbacks_2
	dw AudioCommandCallbacks_3
	dw AudioCommandCallbacks_4

AudioCommandCallbacks_1:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw AudioCmd_SetVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw AudioCmd_SetSweep
	dw AudioCmd_SetDutyCycle
	dw $0000
	dw $0000
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_2:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw AudioCmd_SetVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw $0000
	dw AudioCmd_SetDutyCycle
	dw $0000
	dw $0000
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_3:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw AudioCmd_SetVolumeSequencePointer
	dw $0000
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw $0000
	dw $0000
	dw $0000
	dw AudioCmd_SetWaveform
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_4:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw AudioCmd_SetVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw $0000
	dw $0000
	dw $0000
	dw $0000
	dw $0000
	dw $0000
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw $0000
	dw AudioCmd_SetLengthMode
	dw $0000
