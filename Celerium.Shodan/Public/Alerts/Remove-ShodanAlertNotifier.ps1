function Remove-ShodanAlertNotifier {
<#
    .SYNOPSIS
        Removes a notifier from a network alert

    .DESCRIPTION
        The Remove-ShodanAlertNotifier cmdlet removes a notifier from a network alert. Shodan
        no longer sends the notifications of the network alert using the notifier

        The notifier itself is not deleted. Use Remove-ShodanNotifier to delete a notifier

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert

    .PARAMETER NotifierId
        The ID of the notifier to remove from the network alert

    .EXAMPLE
        Remove-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default'

        Removes the notifier default from the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Remove-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default' -WhatIf

        Shows the request that would remove the notifier from the network alert, nothing is sent

    .NOTES
        Endpoint : DELETE /shodan/alert/{id}/notifier/{notifier_id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertNotifier.html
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
