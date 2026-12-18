function Get-ShodanHttpHeader {
<#
    .SYNOPSIS
        Gets the HTTP headers that your client sends when connecting to a webserver

    .DESCRIPTION
        The Get-ShodanHttpHeader cmdlet shows the HTTP headers that your client
        sends when connecting to a webserver

    .EXAMPLE
        Get-ShodanHttpHeader

        Returns the HTTP headers that are sent by the client

    .NOTES
        Endpoint : GET /tools/httpheaders

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Utility/Get-ShodanHttpHeader.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/tools/httpheaders'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
