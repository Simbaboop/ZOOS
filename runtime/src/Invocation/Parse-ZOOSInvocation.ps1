. (Join-Path $PSScriptRoot '..\Common\ZOOS.Common.ps1')

function Parse-ZOOSInvocation {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Request,
        [string]$Level,[string]$Geography,[string]$Domain,[string]$OpportunityType,
        [string]$Direction,[string]$Depth,[string]$CouncilPreference,
        [string[]]$ExplicitEngines,[string]$OutputPreference
    )
    $labels=@('EXPLICIT','INFERRED_STRONG','INFERRED_WEAK','UNRESOLVED')
    $explicit=[ordered]@{}; $inferred=@(); $unresolved=@(); $assumptions=@(); $ambiguity=@(); $warnings=@()
    foreach($pair in @(@('level',$Level),@('geography',$Geography),@('domain',$Domain),@('opportunity_type',$OpportunityType),@('direction',$Direction),@('depth',$Depth),@('council_preference',$CouncilPreference),@('output_preference',$OutputPreference))) {
        if ($pair[1]) { $explicit[$pair[0]]=[ordered]@{value=$pair[1];label='EXPLICIT'} }
    }
    if ($Level -and $Level -notin @('L1','L2','L3','L4','L5')) { throw "Malformed level: $Level" }
    $named=[ordered]@{'ginzaaipro'='GinzaAIpro';'chisimbiso'='Chisimbiso Core';'simyle'='SIMYLE'}
    $application=$null
    foreach($key in $named.Keys){if($Request -match "\b$([regex]::Escape($key))\b"){$application=$named[$key];break}}
    if(-not $application -and $Request -match '\bGeneric\s+(runtime|application|ZOOS)\b'){$application='Generic'}
    $domainApplication=$null
    if($Domain){foreach($key in $named.Keys){if($Domain -match $key){$domainApplication=$named[$key];break}};if(-not$domainApplication -and $Domain -match '\bGeneric\b'){$domainApplication='Generic'}}
    if($application -and $domainApplication -and $application -ne $domainApplication){throw "Conflicting explicit application fields: request names $application but domain names $domainApplication"}
    if(-not $application -and $domainApplication){$application=$domainApplication}
    if($application){$inferred += [pscustomobject]@{field='application';value=$application;basis='Named application in request or domain';confidence_state='INFERRED_STRONG';confirmation_required=$false}}
    else{$application='Generic';$inferred += [pscustomobject]@{field='application';value='Generic';basis='No named application; retain application-neutral route';confidence_state='INFERRED_WEAK';confirmation_required=$false}}
    $resolvedGeo=$Geography
    if(-not $resolvedGeo -and $Request -match '\b(Georgia|Zimbabwe|United States|USA|UK|United Kingdom|Africa)\b'){$resolvedGeo=$Matches[1];$inferred += [pscustomobject]@{field='geography';value=$resolvedGeo;basis='Geography phrase in request';confidence_state='INFERRED_STRONG';confirmation_required=$false}}
    elseif(-not $resolvedGeo){$unresolved+='geography'}
    $resolvedLevel=$Level
    if(-not $resolvedLevel){
        $complexityText="$Request $Direction"
        $resolvedLevel=if($complexityText -match '\b(regulated|irreversible|constitutional)\b'){'L4'}elseif($complexityText -match '\b(compare|comparative|cross-sector)\b'){'L3'}else{'L2'}
        $inferred += [pscustomobject]@{field='level';value=$resolvedLevel;basis='Minimum sufficient level from request complexity';confidence_state=$(if($resolvedLevel -eq 'L2'){'INFERRED_WEAK'}else{'INFERRED_STRONG'});confirmation_required=($Request -match '\b(regulated|irreversible)\b')}
    }
    $decisionVerb=if($Request -match '\b(test|validate|experiment)\b'){'TEST'}elseif($Request -match '\b(reject|decline)\b'){'REJECT'}elseif($Request -match '\b(route|refer)\b'){'ROUTE'}elseif($Request -match '\b(monitor|watch)\b'){'MONITOR'}else{$null}
    if($decisionVerb){$inferred += [pscustomobject]@{field='decision_requested';value=$decisionVerb;basis='Decision-oriented verb in request';confidence_state='INFERRED_STRONG';confirmation_required=$false}}
    else{$unresolved+='decision_requested'}
    if($CouncilPreference -and $CouncilPreference -notin @('required','optional','off')){throw "Invalid council preference: $CouncilPreference"}
    $resolvedCouncil=if($CouncilPreference){$CouncilPreference}elseif($resolvedLevel -in @('L4','L5') -and "$Request $Direction" -match '\b(regulated|irreversible|constitutional)\b'){'required'}else{'optional'}
    if(-not$CouncilPreference -and $resolvedCouncil -eq 'required'){$inferred += [pscustomobject]@{field='council_preference';value='required';basis='Higher-risk regulated context';confidence_state='INFERRED_STRONG';confirmation_required=$true}}
    [pscustomobject]@{
        request=$Request; explicit_fields=$explicit; inferred_fields=$inferred; unresolved_fields=@($unresolved)
        assumptions=@($assumptions); ambiguity_notices=@($ambiguity); normalization_warnings=@($warnings)
        normalized_request=($Request.Trim() -replace '\s+',' '); selected_level=$resolvedLevel
        geography=$resolvedGeo; application=$application; decision_requested=$decisionVerb
        candidate_route=$application; requested_output_contract=$(if($OutputPreference){$OutputPreference}else{$resolvedLevel})
        council_preference=$resolvedCouncil
        explicit_engines=@($ExplicitEngines); allowed_labels=$labels
    }
}
