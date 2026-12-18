function Get-ShodanAlert {
<#
    .SYNOPSIS
        Gets the network alerts of the account

    .DESCRIPTION
        The Get-ShodanAlert cmdlet returns the network alerts that have been created
        by the account, including the monitored IP addresses, the enabled triggers,
        & the notifiers

        By default all network alerts are returned. Use the Id parameter to return a
        single network alert

    .PARAMETER Id
        The ID of the network alert to return

        The ID is returned by New-ShodanAlert & by Get-ShodanAlert without an Id

    .EXAMPLE
        Get-ShodanAlert

        Returns all network alerts of the account

    .EXAMPLE
        Get-ShodanAlert -Id 'ABCDEFGHIJKLMNOP'

        Returns the network alert with the ID ABCDEFGHIJKLMNOP

    .EXAMPLE
        Get-ShodanAlert | Get-ShodanAlert

        Returns the details of every network alert by passing the ID of each network alert in the pipeline

    .NOTES
        Endpoint : GET /shodan/alert/info
        Endpoint : GET /shodan/alert/{id}/info

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlert.html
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
            'List' { $ResourceUri = '/shodan/alert/info' }
            'ById' { $ResourceUri = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))/info" }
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
