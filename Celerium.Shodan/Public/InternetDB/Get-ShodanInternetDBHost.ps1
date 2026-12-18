function Get-ShodanInternetDBHost {
<#
    .SYNOPSIS
        Gets the quick host information of an IP address from Shodan InternetDB

    .DESCRIPTION
        The Get-ShodanInternetDBHost cmdlet returns the open ports, hostnames, CPEs, tags, &
        vulnerabilities of an IP address using the Shodan InternetDB API

        InternetDB is free & does not need an API key

        A 404 error means that no information is available for the IP address

    .PARAMETER IPAddress
        The host IP address to look up

    .EXAMPLE
        Get-ShodanInternetDBHost -IPAddress '8.8.8.8'

        Returns the open ports, hostnames, CPEs, tags, & vulnerabilities of the host 8.8.8.8

    .EXAMPLE
        '8.8.8.8', '1.1.1.1' | Get-ShodanInternetDBHost

        Returns the InternetDB information of every host in the pipeline

    .NOTES
        Endpoint : GET /{ip} (InternetDB API)

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/InternetDB/Get-ShodanInternetDBHost.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('ip_str', 'ip')]
        [ValidateNotNullOrEmpty()]
        [ValidateScript({ if ([System.Net.IPAddress]::TryParse($_, [ref]$null)) { $true } else { throw "[ $_ ] is not a valid IP address" } })]
        [string]$IPAddress
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/$([System.Uri]::EscapeDataString($IPAddress))"

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            Api         = 'InternetDB'
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
