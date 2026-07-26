function ConvertTo-ZOOSDeterministicContractView {
    [CmdletBinding()]
    param([Parameter(Mandatory)]$ContractObject)
    function Convert-Value($Value,[string]$ContractName){
        if($null-eq$Value){return $null}
        if($Value-is[string]-or$Value-is[bool]-or$Value-is[ValueType]){return $Value}
        if($Value-is[System.Collections.IDictionary]){
            $map=[ordered]@{}
            foreach($key in @($Value.Keys|ForEach-Object{"$_"}|Sort-Object)){$map[$key]=Convert-Value $Value[$key] $ContractName}
            return [pscustomobject]$map
        }
        if($Value-is[System.Collections.IEnumerable]-and$Value-isnot[string]){
            return @($Value|ForEach-Object{Convert-Value $_ $ContractName})
        }
        $map=[ordered]@{}
        foreach($property in $Value.PSObject.Properties){
            if($property.Name-in@('invocation_id','received_at','parsed_at')){continue}
            if($property.Name-in@('raw_invocation_reference')-and$ContractName-eq'ParsedInvocation'){continue}
            $map[$property.Name]=Convert-Value $property.Value $ContractName
        }
        [pscustomobject]$map
    }
    Convert-Value $ContractObject "$($ContractObject.contract_name)"
}
