function Get-ShodanAlertTrigger {
<#
    .SYNOPSIS
        Gets the triggers that are available for network alerts

    .DESCRIPTION
        The Get-ShodanAlertTrigger cmdlet returns the list of triggers that can be
        enabled on a network alert, including the name & a description of each trigger

        The trigger names are used by Enable-ShodanAlertTrigger, Disable-ShodanAlertTrigger,
        Add-ShodanAlertIgnoredService, & Remove-ShodanAlertIgnoredService

    .EXAMPLE
        Get-ShodanAlertTrigger

        Returns all triggers that are available for network alerts

    .NOTES
        Endpoint : GET /shodan/alert/triggers

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlertTrigger.html
#>

    [CmdletBinding()]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/alert/triggers'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
