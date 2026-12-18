function Get-ShodanSavedQuery {
<#
    .SYNOPSIS
        Gets the search queries that users have saved in Shodan

    .DESCRIPTION
        The Get-ShodanSavedQuery cmdlet returns a list of search queries that users have
        saved in the Shodan directory

    .EXAMPLE
        Get-ShodanSavedQuery

        Returns the list of the saved search queries

    .NOTES
        Endpoint : GET /shodan/query

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Directory/Get-ShodanSavedQuery.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/query'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
