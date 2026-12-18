function Add-ShodanAlertNotifier {
<#
    .SYNOPSIS
        Adds a notifier to a network alert

    .DESCRIPTION
        The Add-ShodanAlertNotifier cmdlet adds a notifier to a network alert. Shodan
        sends the notifications of the network alert using the notifier

        Use Get-ShodanNotifier to list the notifiers of the account & New-ShodanNotifier to create one

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert

    .PARAMETER NotifierId
        The ID of the notifier to add to the network alert

    .EXAMPLE
        Add-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default'

        Adds the notifier default to the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Add-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default' -WhatIf

        Shows the request that would add the notifier to the network alert, nothing is sent

    .NOTES
        Endpoint : PUT /shodan/alert/{id}/notifier/{notifier_id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Add-ShodanAlertNotifier.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$NotifierId
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))/notifier/$([System.Uri]::EscapeDataString($NotifierId))"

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
