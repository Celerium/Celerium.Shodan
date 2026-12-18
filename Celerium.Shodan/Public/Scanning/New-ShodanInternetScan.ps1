function New-ShodanInternetScan {
<#
    .SYNOPSIS
        Requests Shodan to crawl the Internet for a specific port and protocol

    .DESCRIPTION
        The New-ShodanInternetScan cmdlet requests Shodan to crawl the Internet for a specific port

        This cmdlet is restricted to security researchers & companies with a Shodan Enterprise Data license.
        Access is restricted to prevent abuse

        Use Get-ShodanProtocol to get the list of supported protocols

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Port
        The port that Shodan should crawl the Internet for

        Allowed values: 1 - 65535

    .PARAMETER Protocol
        The name of the protocol that is used to interrogate the port

        Use Get-ShodanProtocol for a list of the supported protocols

    .EXAMPLE
        New-ShodanInternetScan -Port 80 -Protocol 'http'

        Requests Shodan to crawl the Internet for the port 80 using the http protocol

    .EXAMPLE
        New-ShodanInternetScan -Port 443 -Protocol 'https' -WhatIf

        Shows the request that would crawl the Internet for the port 443 using the https protocol, nothing is sent

    .NOTES
        Endpoint : POST /shodan/scan/internet

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanInternetScan.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(1, 65535)]
        [int]$Port,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$Protocol
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/scan/internet'

        $RequestBody = [ordered]@{
            port        = $Port
            protocol    = $Protocol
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
