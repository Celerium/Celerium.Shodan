function Search-ShodanSavedQuery {
<#
    .SYNOPSIS
        Searches the directory of search queries that users have saved in Shodan

    .DESCRIPTION
        The Search-ShodanSavedQuery cmdlet searches the directory of search queries
        that users have saved in Shodan

    .PARAMETER Query
        What to search for in the directory of saved search queries

    .EXAMPLE
        Search-ShodanSavedQuery -Query 'webcam'

        Returns the saved search queries that match webcam

    .NOTES
        Endpoint : GET /shodan/query/search

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Directory/Search-ShodanSavedQuery.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Query
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = '/shodan/query/search'
        $UriParameters  = Get-ShodanUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
