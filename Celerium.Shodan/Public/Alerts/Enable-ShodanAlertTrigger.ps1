function Enable-ShodanAlertTrigger {
<#
    .SYNOPSIS
        Enables one or more triggers on a network alert

    .DESCRIPTION
        The Enable-ShodanAlertTrigger cmdlet enables one or more triggers on a network alert

        Shodan notifies you when it finds a service on a monitored network that matches
        an enabled trigger. Use Get-ShodanAlertTrigger to list the trigger names

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert

    .PARAMETER Trigger
        The names of the triggers to enable

        The names are sent to Shodan as a comma separated list. Use Get-ShodanAlertTrigger to list the trigger names

    .EXAMPLE
        Enable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware'

        Enables the malware trigger on the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Enable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware', 'new_service' -WhatIf

        Shows the request that would enable the malware & new_service triggers on the network alert, nothing is sent

    .NOTES
        Endpoint : PUT /shodan/alert/{id}/trigger/{trigger}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Enable-ShodanAlertTrigger.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Trigger
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TriggerPath    = @($Trigger | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join ','
        $ResourceUri    = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))/trigger/$TriggerPath"

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
