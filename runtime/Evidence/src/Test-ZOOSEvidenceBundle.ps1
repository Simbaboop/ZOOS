function Test-ZOOSEvidenceBundle {
    param([Parameter(Mandatory)]$Bundle,[switch]$AllowEmpty)
    $warnings=@()
    if(-not $AllowEmpty -and @($Bundle.evidence).Count -eq 0){throw 'Evidence bundle is empty'}
    foreach($e in @($Bundle.evidence)){
        if(-not $e.provenance -or -not $e.source_reference){
            if($e.reliability_label -eq 'HIGH'){throw "Material provenance missing for $($e.evidence_id)"}
            $warnings+="Provenance incomplete for $($e.evidence_id)"
        }
        if($e.source_type -eq 'ASSUMPTION'){throw 'Assumption stored as observation'}
    }
    $apps=@($Bundle.evidence|ForEach-Object{$_.application}|Where-Object{$_}|Select-Object -Unique)
    if($apps.Count -gt 1){$warnings+='Mixed application evidence requires explicit review'}
    $open=@($Bundle.contradictions|Where-Object{$_.materiality -eq 'MATERIAL' -and $_.resolution_status -ne 'RESOLVED'})
    if($open.Count){throw 'Unresolved material contradiction'}
    $Bundle.warnings=@($warnings);$Bundle.validation_status='VALID';$Bundle
}
