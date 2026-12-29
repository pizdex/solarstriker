AudioCommandTables:
	dw AudioCommandCallbacks_1
	dw AudioCommandCallbacks_2
	dw AudioCommandCallbacks_3
	dw AudioCommandCallbacks_4

AudioCommandCallbacks_1:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw AudioCmd_SetSweep
	dw AudioCmd_SetDutyCycle
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_2:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw NULL
	dw AudioCmd_SetDutyCycle
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_3:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw NULL
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw AudioCmd_SetPitchSequenceIndex
	dw AudioCmd_SetPitchSequenceStartDelay
	dw NULL
	dw NULL
	dw NULL
	dw StoreWaveformIndexThenLoad
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw AudioCmd_SetPitchSequenceStepInterval
	dw AudioCmd_SetLengthMode
	dw AudioCmd_SetNoteIndexOffset

AudioCommandCallbacks_4:
	dw AudioCmd_StopPlayback
	dw AudioCmd_SetBaseVolume
	dw AudioCmd_SetAlternateVolume
	dw StoreVolumeSequencePointer
	dw AudioCmd_SetVolumeLowBits
	dw AudioCmd_SetVolumeSequenceInterval
	dw AudioCmd_SetLengthPreserveDuty
	dw AudioCmd_SetVolumeSequenceDurationShortening
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw NULL
	dw AudioCmd_SetMasterVolume
	dw AudioCmd_SetPanningMask
	dw NULL
	dw AudioCmd_SetLengthMode
	dw NULL
