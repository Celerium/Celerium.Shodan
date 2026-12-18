function Resolve-ShodanDnsIPAddress {
<#
    .SYNOPSIS
        Looks up the hostnames that are defined for IP addresses

    .DESCRIPTION
        The Resolve-ShodanDnsIPAddress cmdlet looks up the hostnames that have been
        defined for the given list of IP addresses (reverse DNS lookup)

    .PARAMETER IPAddress
        The IP addresses to look up

        Example: '74.125.227.230', '204.79.197.200'

    .EXAMPLE
        Resolve-ShodanDnsIPAddress -IPAddress '74.125.227.230', '204.79.197.200'

        Returns the hostnames that are defined for the IP addresses 74.125.227.230 & 204.79.197.200

    .NOTES
        Endpoint : GET /dns/reverse

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsIPAddress.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [ValidateScript({ if ([System.Net.IPAddress]::TryParse($_, [ref]$null)) { $true } else { throw "[ $_ ] is not a valid IP address" } })]
        [string[]]$IPAddress
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = '/dns/reverse'
        $UriParameters  = Get-ShodanUriParameter -BoundParameter $PSBoundParameters -NameMap @{ IPAddress = 'ips' }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
