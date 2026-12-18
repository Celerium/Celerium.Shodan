function Remove-ShodanAlertIgnoredService {
<#
    .SYNOPSIS
        Stops ignoring a service for a trigger of a network alert

    .DESCRIPTION
        The Remove-ShodanAlertIgnoredService cmdlet removes a service from the ignore list of a
        trigger on a network alert. Shodan sends notifications again when the trigger
        matches the service

        The service is defined by an IP address & a port. Use Get-ShodanAlertTrigger to list the trigger names

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert

    .PARAMETER Trigger
        The name of the trigger that ignores the service

        Use Get-ShodanAlertTrigger to list the trigger names

    .PARAMETER Service
        The service to stop ignoring in the format ip:port

        Example: '1.1.1.1:80'

    .EXAMPLE
        Remove-ShodanAlertIgnoredService -Id 'ABCDEFGHIJKLMNOP' -Trigger 'open_database' -Service '1.1.1.1:80'

        Stops ignoring the service 1.1.1.1:80 for the open_database trigger of the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Remove-ShodanAlertIgnoredService -Id 'ABCDEFGHIJKLMNOP' -Trigger 'open_database' -Service '1.1.1.1:80' -WhatIf

        Shows the request that would stop ignoring the service, nothing is sent

    .NOTES
        Endpoint : DELETE /shodan/alert/{id}/trigger/{trigger}/ignore/{service}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertIgnoredService.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$Trigger,

        [Parameter(Mandatory = $true, Position = 2)]
        [ValidatePattern('^.+:\d{1,5}$')]
        [string]$Service
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))/trigger/$([System.Uri]::EscapeDataString($Trigger))/ignore/$([System.Uri]::EscapeDataString($Service))"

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
