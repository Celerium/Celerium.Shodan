function Get-ShodanDnsDomain {
<#
    .SYNOPSIS
        Gets all the subdomains and other DNS entries of a domain

    .DESCRIPTION
        The Get-ShodanDnsDomain cmdlet returns all the subdomains & other DNS entries
        for the given domain

        This cmdlet uses 1 query credit per lookup

    .PARAMETER Domain
        The domain name to look up

        Example: 'cnn.com'

    .EXAMPLE
        Get-ShodanDnsDomain -Domain 'cnn.com'

        Returns the subdomains & the DNS entries of cnn.com

    .NOTES
        Endpoint : GET /dns/domain/{domain}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/DNS/Get-ShodanDnsDomain.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Domain
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/dns/domain/$([System.Uri]::EscapeDataString($Domain))"

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
