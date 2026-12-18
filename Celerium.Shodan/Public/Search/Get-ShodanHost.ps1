function Get-ShodanHost {
<#
    .SYNOPSIS
        Gets all services that have been found on a host IP address

    .DESCRIPTION
        The Get-ShodanHost cmdlet returns all services that have been found on the
        given host IP address, such as the open ports, banners, hostnames, location,
        & vulnerabilities

        By default only the most recent banner of every service is returned

    .PARAMETER IPAddress
        The host IP address to look up

    .PARAMETER History
        Returns all historical banners of the host

    .PARAMETER Minify
        Only returns the list of ports and the general host information, no banners

    .EXAMPLE
        Get-ShodanHost -IPAddress '8.8.8.8'

        Returns all services that have been found on the host 8.8.8.8

    .EXAMPLE
        '8.8.8.8', '1.1.1.1' | Get-ShodanHost -Minify

        Returns the list of ports and the general host information of every host in the pipeline

    .EXAMPLE
        Get-ShodanHost -IPAddress '8.8.8.8' -History

        Returns all historical banners of the host 8.8.8.8

    .NOTES
        Endpoint : GET /shodan/host/{ip}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHost.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('ip_str', 'ip')]
        [ValidateNotNullOrEmpty()]
        [ValidateScript({ if ([System.Net.IPAddress]::TryParse($_, [ref]$null)) { $true } else { throw "[ $_ ] is not a valid IP address" } })]
        [string]$IPAddress,

        [Parameter(Mandatory = $false)]
        [switch]$History,

        [Parameter(Mandatory = $false)]
        [switch]$Minify
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = "/shodan/host/$([System.Uri]::EscapeDataString($IPAddress))"
        $UriParameters  = Get-ShodanUriParameter -BoundParameter $PSBoundParameters -Exclude 'IPAddress'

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
