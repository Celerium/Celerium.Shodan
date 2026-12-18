function Get-ShodanApiInfo {
<#
    .SYNOPSIS
        Gets the API plan information of the API key

    .DESCRIPTION
        The Get-ShodanApiInfo cmdlet returns information about the API plan that
        belongs to the API key, such as the plan, the scan credits, & the query credits

    .EXAMPLE
        Get-ShodanApiInfo

        Returns the API plan information of the API key

    .NOTES
        Endpoint : GET /api-info

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/ApiStatus/Get-ShodanApiInfo.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/api-info'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
