function Get-ShodanPort {
<#
    .SYNOPSIS
        Gets all the ports that Shodan is crawling on the Internet

    .DESCRIPTION
        The Get-ShodanPort cmdlet returns a list of port numbers that the Shodan crawlers
        are looking for

    .EXAMPLE
        Get-ShodanPort

        Returns the list of all the ports that Shodan is crawling on the Internet

    .NOTES
        Endpoint : GET /shodan/ports

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanPort.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/ports'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
