function Set-ShodanNotifier {
<#
    .SYNOPSIS
        Changes the arguments of a notifier

    .DESCRIPTION
        The Set-ShodanNotifier cmdlet changes the arguments that are used by the provider of
        a notifier, for example the email address of an email notifier

        Use Get-ShodanNotifierProvider to list the arguments that each provider requires

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the notifier to change

    .PARAMETER To
        The arguments that are required by the provider

        Example: 'email@example.com'

    .EXAMPLE
        Set-ShodanNotifier -Id 'default' -To 'security@example.com'

        Changes the notifier default to send to security@example.com

    .EXAMPLE
        Set-ShodanNotifier -Id 'default' -To 'security@example.com' -WhatIf

        Shows the request that would change the notifier, nothing is sent

    .NOTES
        Endpoint : PUT /notifier/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Notifiers/Set-ShodanNotifier.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$To
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/notifier/$([System.Uri]::EscapeDataString($Id))"

        $RequestBody = [ordered]@{
            to = $To
        }

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            Body        = $RequestBody
            BodyType    = 'Form'
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
