$root=Split-Path (Split-Path $PSScriptRoot)
& "$root\10_Calibration\scripts\Test-CalibrationSchemas.ps1"
& "$root\10_Calibration\scripts\Test-CalibrationLinks.ps1"
& "$root\10_Calibration\scripts\Test-ProspectivePredictionFormation.ps1"
& "$root\10_Calibration\scripts\Test-TemporalEvidenceOutcomeIntegrity.ps1"
& "$root\10_Calibration\scripts\Test-HistoricalRevisionIntegrity.ps1"
& "$root\10_Calibration\scripts\Test-HistoricalReconstruction.ps1"
& "$root\10_Calibration\scripts\Test-AppendHistoryTamperFeasibility.ps1"
