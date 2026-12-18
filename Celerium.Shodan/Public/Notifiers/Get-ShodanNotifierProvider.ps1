function Get-ShodanNotifierProvider {
<#
    .SYNOPSIS
        Gets the notifier providers that are available

    .DESCRIPTION
        The Get-ShodanNotifierProvider cmdlet returns the providers that can be used to
        create a notifier, for example email, & the arguments that each provider requires

        The provider names are used by the Provider parameter of New-ShodanNotifier

    .EXAMPLE
        Get-ShodanNotifierProvider

        Returns all notifier providers & the arguments that each provider requires

    .NOTES
        Endpoint : GET /notifier/provider

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifierProvider.html
#>

    [CmdletBinding()]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/notifier/provider'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
