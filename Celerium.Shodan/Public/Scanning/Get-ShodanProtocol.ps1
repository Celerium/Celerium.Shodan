function Get-ShodanProtocol {
<#
    .SYNOPSIS
        Gets all the protocols that can be used when performing on-demand Internet scans

    .DESCRIPTION
        The Get-ShodanProtocol cmdlet returns an object containing all the protocols that
        can be used when launching an Internet scan with New-ShodanInternetScan

    .EXAMPLE
        Get-ShodanProtocol

        Returns all the protocols that can be used when performing on-demand Internet scans

    .NOTES
        Endpoint : GET /shodan/protocols

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanProtocol.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/protocols'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
