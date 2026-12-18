function Resolve-ShodanDnsHostname {
<#
    .SYNOPSIS
        Looks up the IP addresses of hostnames

    .DESCRIPTION
        The Resolve-ShodanDnsHostname cmdlet looks up the IP address for the provided
        list of hostnames

    .PARAMETER Hostname
        The hostnames to look up

        Example: 'google.com', 'bing.com'

    .EXAMPLE
        Resolve-ShodanDnsHostname -Hostname 'google.com', 'bing.com'

        Returns the IP addresses of google.com & bing.com

    .NOTES
        Endpoint : GET /dns/resolve

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsHostname.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Hostname
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = '/dns/resolve'
        $UriParameters  = Get-ShodanUriParameter -BoundParameter $PSBoundParameters -NameMap @{ Hostname = 'hostnames' }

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
