function Remove-ShodanAlert {
<#
    .SYNOPSIS
        Deletes a network alert

    .DESCRIPTION
        The Remove-ShodanAlert cmdlet deletes a network alert. Shodan stops monitoring
        the IP addresses of the network alert & no longer sends notifications for it

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert to delete

    .EXAMPLE
        Remove-ShodanAlert -Id 'ABCDEFGHIJKLMNOP'

        Deletes the network alert ABCDEFGHIJKLMNOP

    .EXAMPLE
        Get-ShodanAlert | Remove-ShodanAlert -WhatIf

        Shows the requests that would delete every network alert of the account, nothing is sent

    .NOTES
        Endpoint : DELETE /shodan/alert/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlert.html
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

        $ResourceUri = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))"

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
