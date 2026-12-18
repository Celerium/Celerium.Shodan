function New-ShodanNotifier {
<#
    .SYNOPSIS
        Creates a notifier

    .DESCRIPTION
        The New-ShodanNotifier cmdlet creates a notifier. Notifiers define how Shodan
        notifies you about the network alerts, for example by email or by a chat service

        Use Get-ShodanNotifierProvider to list the providers & the arguments each provider requires.
        Use Add-ShodanAlertNotifier to add the notifier to a network alert

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Provider
        The name of the provider as returned by Get-ShodanNotifierProvider

        Example: 'email'

    .PARAMETER Description
        The description of the notifier

    .PARAMETER To
        The arguments that are required by the provider

        Get-ShodanNotifierProvider lists the arguments of each provider

        Example: 'email@example.com'

    .EXAMPLE
        New-ShodanNotifier -Provider 'email' -Description 'Security team' -To 'security@example.com'

        Creates an email notifier named Security team that sends to security@example.com

    .EXAMPLE
        New-ShodanNotifier -Provider 'email' -To 'security@example.com' -WhatIf

        Shows the request that would create an email notifier, nothing is sent

    .NOTES
        Endpoint : POST /notifier

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Notifiers/New-ShodanNotifier.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Provider,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$To
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/notifier'

        $RequestBody = [ordered]@{
            provider = $Provider
        }
        if ($PSBoundParameters.ContainsKey('Description')) { $RequestBody['description'] = $Description }
        if ($PSBoundParameters.ContainsKey('To')) { $RequestBody['to'] = $To }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            Body        = $RequestBody
            BodyType    = 'Form'
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
