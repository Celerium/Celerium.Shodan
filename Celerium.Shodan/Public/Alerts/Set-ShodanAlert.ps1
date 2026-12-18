function Set-ShodanAlert {
<#
    .SYNOPSIS
        Changes the monitored IP addresses of a network alert

    .DESCRIPTION
        The Set-ShodanAlert cmdlet replaces the IP addresses & network ranges that are
        monitored by an existing network alert

        The IP addresses that are provided replace the current list of monitored
        IP addresses. Use Get-ShodanAlert to review the current list

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Id
        The ID of the network alert to change

    .PARAMETER IPAddress
        The IP addresses or network ranges (CIDR notation) to monitor

        Example: '198.51.100.10', '203.0.113.0/24'

    .EXAMPLE
        Set-ShodanAlert -Id 'ABCDEFGHIJKLMNOP' -IPAddress '8.8.8.8', '1.1.1.1'

        Changes the network alert ABCDEFGHIJKLMNOP to monitor 8.8.8.8 & 1.1.1.1

    .EXAMPLE
        Set-ShodanAlert -Id 'ABCDEFGHIJKLMNOP' -IPAddress '203.0.113.0/24' -WhatIf

        Shows the request that would change the network alert to monitor 203.0.113.0/24, nothing is sent

    .NOTES
        Endpoint : POST /shodan/alert/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/Set-ShodanAlert.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/shodan/alert/$([System.Uri]::EscapeDataString($Id))"

        $RequestBody = @{
            filters = @{ ip = @($IPAddress) }
        }

        $InvokeParams = @{
            Method      = 'POST'
            ResourceURI = $ResourceUri
            Body        = $RequestBody
            BodyType    = 'Json'
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (POST)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
