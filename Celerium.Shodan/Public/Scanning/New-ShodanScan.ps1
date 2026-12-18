function New-ShodanScan {
<#
    .SYNOPSIS
        Requests Shodan to crawl an IP address or network range

    .DESCRIPTION
        The New-ShodanScan cmdlet requests Shodan to crawl the defined IP addresses, network
        ranges (CIDR notation), or services

        This cmdlet uses API scan credits: 1 IP consumes 1 scan credit. A paid API plan
        (either one-time payment or subscription) is required to use this cmdlet

        Two parameter sets are available

            ByIPAddress (default)
                - The IP addresses & network ranges are sent as a comma separated list

            ByService
                - A hashtable defines the services that should be scanned for every IP address or
                  network range. A service is defined as an array of a port & a protocol

        Use Get-ShodanScan with the returned scan ID to check the progress of the scan

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER IPAddress
        The IP addresses or network ranges (CIDR notation) that should get crawled

        Example: '198.51.100.1', '203.0.113.0/24'

    .PARAMETER Service
        A hashtable of the services that should get scanned

        The key is an IP address or network range (CIDR notation) & the value is an array of services,
        where a service is an array of a port & a protocol. The hashtable is sent as compressed JSON

        Example: @{ '198.51.100.1' = @( @(53, 'dns-udp'), @(443, 'https') ) }

        A single service must be wrapped in an array, such as @{ '198.51.100.1' = @( ,@(443, 'https') ) }

    .EXAMPLE
        New-ShodanScan -IPAddress '198.51.100.1', '203.0.113.0/24'

        Requests Shodan to crawl the IP address 198.51.100.1 & the network range 203.0.113.0/24

    .EXAMPLE
        New-ShodanScan -Service @{ '198.51.100.1' = @( @(53, 'dns-udp'), @(443, 'https') ) }

        Requests Shodan to scan the port 53 using dns-udp & the port 443 using https on the IP address 198.51.100.1

    .EXAMPLE
        New-ShodanScan -IPAddress '198.51.100.1' -WhatIf

        Shows the request that would request Shodan to crawl 198.51.100.1, nothing is sent

    .NOTES
        Endpoint : POST /shodan/scan

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanScan.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByIPAddress', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ParameterSetName = 'ByIPAddress')]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByService')]
        [ValidateNotNullOrEmpty()]
        [hashtable]$Service
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/scan'

        $RequestBody = switch ($PSCmdlet.ParameterSetName) {
            'ByIPAddress'   { @{ ips = ($IPAddress -join ',') } }
            'ByService'     { @{ ips = (ConvertTo-Json -InputObject $Service -Compress -Depth 5) } }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            Body        = $RequestBody
            BodyType    = 'Form'
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
