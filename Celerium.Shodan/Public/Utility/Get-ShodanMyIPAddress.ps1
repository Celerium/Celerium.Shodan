function Get-ShodanMyIPAddress {
<#
    .SYNOPSIS
        Gets your current IP address as seen from the Internet

    .DESCRIPTION
        The Get-ShodanMyIPAddress cmdlet returns your current public IP address
        as seen from the Internet

    .EXAMPLE
        Get-ShodanMyIPAddress

        Returns the current public IP address

    .NOTES
        Endpoint : GET /tools/myip

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Utility/Get-ShodanMyIPAddress.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/tools/myip'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
