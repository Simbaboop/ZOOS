function ConvertTo-ZOOSLegacyInvocationView {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$ParsedInvocation)
    $validation=Test-ZOOSParsedInvocation $ParsedInvocation
    if($validation.validation_status-ne'VALID'){throw "ParsedInvocation contract invalid: $(@($validation.errors.code)-join',')"}
    $blocking=@($ParsedInvocation.parser_diagnostics|Where-Object blocking)
    if($blocking.Count){throw "$($blocking[0].code): $($blocking[0].message)"}
    $values=[ordered]@{}
    foreach($field in @($ParsedInvocation.explicit_fields|Sort-Object source_order)){
        if(-not$values.Contains($field.field_name)){$values[$field.field_name]=$field.value}
    }
    $request=if($values.Contains('request')){"$($values['request'])"}else{''}
    $level=if($values.Contains('level')){"$($values['level'])"}else{''}
    $geography=if($values.Contains('geography')){"$($values['geography'])"}else{''}
    $domain=if($values.Contains('domain')){"$($values['domain'])"}else{''}
    $direction=if($values.Contains('direction')){"$($values['direction'])"}else{''}
    $council=if($values.Contains('council_preference')){"$($values['council_preference'])"}else{''}
    $output=if($values.Contains('output_preference')){"$($values['output_preference'])"}else{''}
    $engines=if($values.Contains('explicit_engines')){@($values.explicit_engines)}else{@()}
    $explicit=[ordered]@{};$inferred=@();$unresolved=@();$assumptions=@();$ambiguity=@();$warnings=@()
    foreach($name in @('level','geography','domain','opportunity_type','direction','depth','council_preference','output_preference')){
        if($values.Contains($name)-and-not[string]::IsNullOrWhiteSpace("$($values[$name])")){$explicit[$name]=[ordered]@{value=$values[$name];label='EXPLICIT'}}
    }
    $named=[ordered]@{'ginzaaipro'='GinzaAIpro';'chisimbiso'='Chisimbiso Core';'simyle'='SIMYLE'}
    $application=$null
    foreach($key in $named.Keys){if($request-match"\b$([regex]::Escape($key))\b"){$application=$named[$key];break}}
    if(-not$application-and$request-match'\bGeneric\s+(runtime|application|ZOOS)\b'){$application='Generic'}
    $domainApplication=$null
    if($domain){foreach($key in $named.Keys){if($domain-match$key){$domainApplication=$named[$key];break}};if(-not$domainApplication-and$domain-match'\bGeneric\b'){$domainApplication='Generic'}}
    if($application-and$domainApplication-and$application-ne$domainApplication){throw 'Conflicting explicit application fields'}
    if(-not$application-and$domainApplication){$application=$domainApplication}
    if($application){$inferred+=[pscustomobject]@{field='application';value=$application;basis='Named application in request or domain';confidence_state='INFERRED_STRONG';confirmation_required=$false}}
    else{$application='Generic';$inferred+=[pscustomobject]@{field='application';value='Generic';basis='No named application; retain application-neutral route';confidence_state='INFERRED_WEAK';confirmation_required=$false}}
    $resolvedGeo=$geography
    if(-not$resolvedGeo-and$request-match'\b(Georgia|Zimbabwe|United States|USA|UK|United Kingdom|Africa)\b'){$resolvedGeo=$Matches[1];$inferred+=[pscustomobject]@{field='geography';value=$resolvedGeo;basis='Geography phrase in request';confidence_state='INFERRED_STRONG';confirmation_required=$false}}
    elseif(-not$resolvedGeo){$unresolved+='geography'}
    $resolvedLevel=$level
    if(-not$resolvedLevel){
        $complexityText="$request $direction"
        $resolvedLevel=if($complexityText-match'\b(regulated|irreversible|constitutional)\b'){'L4'}elseif($complexityText-match'\b(compare|comparative|cross-sector)\b'){'L3'}else{'L2'}
        $inferred+=[pscustomobject]@{field='level';value=$resolvedLevel;basis='Minimum sufficient level from request complexity';confidence_state=$(if($resolvedLevel-eq'L2'){'INFERRED_WEAK'}else{'INFERRED_STRONG'});confirmation_required=($request-match'\b(regulated|irreversible)\b')}
    }
    $decision=if($request-match'\b(test|validate|experiment)\b'){'TEST'}elseif($request-match'\b(reject|decline)\b'){'REJECT'}elseif($request-match'\b(route|refer)\b'){'ROUTE'}elseif($request-match'\b(monitor|watch)\b'){'MONITOR'}else{$null}
    if($decision){$inferred+=[pscustomobject]@{field='decision_requested';value=$decision;basis='Decision-oriented verb in request';confidence_state='INFERRED_STRONG';confirmation_required=$false}}else{$unresolved+='decision_requested'}
    $resolvedCouncil=if($council){$council}elseif($resolvedLevel-in@('L4','L5')-and"$request $direction"-match'\b(regulated|irreversible|constitutional)\b'){'required'}else{'optional'}
    if(-not$council-and$resolvedCouncil-eq'required'){$inferred+=[pscustomobject]@{field='council_preference';value='required';basis='Higher-risk regulated context';confidence_state='INFERRED_STRONG';confirmation_required=$true}}
    [pscustomobject]@{
        request=$request;explicit_fields=$explicit;inferred_fields=$inferred;unresolved_fields=@($unresolved)
        assumptions=@($assumptions);ambiguity_notices=@($ambiguity);normalization_warnings=@($warnings)
        normalized_request=$ParsedInvocation.parse_metadata.normalized_request;selected_level=$resolvedLevel
        geography=$resolvedGeo;application=$application;decision_requested=$decision;candidate_route=$application
        requested_output_contract=$(if($output){$output}else{$resolvedLevel});council_preference=$resolvedCouncil
        explicit_engines=@($engines);allowed_labels=@('EXPLICIT','INFERRED_STRONG','INFERRED_WEAK','UNRESOLVED')
    }
}
