function New-ShodanAlert {
<#
    .SYNOPSIS
        Creates a network alert to monitor a network range

    .DESCRIPTION
        The New-ShodanAlert cmdlet creates a network alert that monitors the defined
        IP addresses & network ranges

        Shodan notifies you when it finds a service on a monitored network that matches an
        enabled trigger. Use Enable-ShodanAlertTrigger to enable triggers & Add-ShodanAlertNotifier
        to define how you are notified

        The number of IP addresses that can be monitored depends on the API plan

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER Name
        The name to describe the network alert

    .PARAMETER IPAddress
        The IP addresses or network ranges (CIDR notation) to monitor

        Example: '198.51.100.10', '203.0.113.0/24'

    .PARAMETER Expires
        The number of seconds that the alert should be active

        By default the alert does not expire

    .EXAMPLE
        New-ShodanAlert -Name 'DNS Alert' -IPAddress '8.8.8.8', '1.1.1.1'

        Creates a network alert named DNS Alert that monitors 8.8.8.8 & 1.1.1.1

    .EXAMPLE
        New-ShodanAlert -Name 'Office' -IPAddress '203.0.113.0/24' -Expires 86400 -WhatIf

        Shows the request that would create a network alert that monitors 203.0.113.0/24 for one day, nothing is sent

    .NOTES
        Endpoint : POST /shodan/alert

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Alerts/New-ShodanAlert.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Expires
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/alert'

        $RequestBody = [ordered]@{
            name    = $Name
            filters = @{ ip = @($IPAddress) }
        }
        if ($PSBoundParameters.ContainsKey('Expires')) { $RequestBody['expires'] = $Expires }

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
