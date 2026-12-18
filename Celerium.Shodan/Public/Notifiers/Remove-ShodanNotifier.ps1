function Remove-ShodanNotifier {
<#
    .SYNOPSIS
        Deletes a notifier

    .DESCRIPTION
        The Remove-ShodanNotifier cmdlet deletes a notifier. Shodan no longer sends
        notifications using the notifier

        Use Get-ShodanNotifier to list the notifiers of the account

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the notifier to delete

    .EXAMPLE
        Remove-ShodanNotifier -Id 'ABCDEFGHIJKLMNOP'

        Deletes the notifier ABCDEFGHIJKLMNOP

    .EXAMPLE
        Get-ShodanNotifier | Remove-ShodanNotifier -WhatIf

        Shows the requests that would delete every notifier of the account, nothing is sent

    .NOTES
        Endpoint : DELETE /notifier/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Notifiers/Remove-ShodanNotifier.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/notifier/$([System.Uri]::EscapeDataString($Id))"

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
