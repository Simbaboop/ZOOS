function ConvertTo-GinzaAIproResponse {
    param([Parameter(Mandatory)]$Request,[Parameter(Mandatory)]$RuntimeResult)
    $d=$RuntimeResult.Decision
    [pscustomobject][ordered]@{
        request_id=$Request.request_id;zoos_run_id=$RuntimeResult.Manifest.run_id;normalized_manifest=$RuntimeResult.Manifest
        selected_engines=@($RuntimeResult.Engines);evidence_summary=@($RuntimeResult.EvidenceBundle.evidence|ForEach-Object{$_.observed_content})
        assumptions=@($RuntimeResult.EvidenceBundle.assumptions);contradictions=@($RuntimeResult.EvidenceBundle.contradictions)
        decision=$d.decision;rationale=$d.rationale;next_action=$d.test_or_next_action;falsification_criteria=$d.falsification_criteria
        owner=$d.owner;deadline=$d.deadline;expected_evidence=@($d.expected_evidence);confidence_state=$d.confidence_state
        calibration_status=$d.calibration_status;output_references=[ordered]@{canonical_json=$(Get-ZOOSProperty $RuntimeResult 'JsonPath' 'VALIDATION_ONLY');canonical_markdown=$(Get-ZOOSProperty $RuntimeResult 'MarkdownPath' 'VALIDATION_ONLY');prediction='DRAFT_NOT_APPENDED'}
    }
}
