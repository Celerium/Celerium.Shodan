function Get-ShodanNotifier {
<#
    .SYNOPSIS
        Gets the notifiers of the account

    .DESCRIPTION
        The Get-ShodanNotifier cmdlet returns the notifiers that have been created by the
        account. Notifiers define how Shodan notifies you about the network alerts,
        for example by email or by a chat service

        By default all notifiers are returned. Use the Id parameter to return a single notifier

    .PARAMETER Id
        The ID of the notifier to return

    .EXAMPLE
        Get-ShodanNotifier

        Returns all notifiers of the account

    .EXAMPLE
        Get-ShodanNotifier -Id 'default'

        Returns the notifier with the ID default

    .NOTES
        Endpoint : GET /notifier
        Endpoint : GET /notifier/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifier.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ParameterSetName = 'ById', ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'List' { $ResourceUri = '/notifier' }
            'ById' { $ResourceUri = "/notifier/$([System.Uri]::EscapeDataString($Id))" }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
