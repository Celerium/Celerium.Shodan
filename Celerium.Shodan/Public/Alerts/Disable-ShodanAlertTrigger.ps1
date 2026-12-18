function Disable-ShodanAlertTrigger {
<#
    .SYNOPSIS
        Disables one or more triggers on a network alert

    .DESCRIPTION
        The Disable-ShodanAlertTrigger cmdlet disables one or more triggers on a network alert

        Shodan no longer notifies you when it finds a service on the monitored network that
        matches a disabled trigger. Use Get-ShodanAlertTrigger to list the trigger names

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert

    .PARAMETER Trigger
        The names of the triggers to disable

        The names are sent to Shodan as a comma separated list. Use Get-ShodanAlertTrigger to list the trigger names

    .EXAMPLE
        Disable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware'

        Disables the malware trigger on the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Disable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware', 'new_service' -WhatIf

        Shows the request that would disable the malware & new_service triggers on the network alert, nothing is sent

    .NOTES
        Endpoint : DELETE /shodan/alert/{id}/trigger/{trigger}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Disable-ShodanAlertTrigger.html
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
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
