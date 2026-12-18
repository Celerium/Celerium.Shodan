function Search-ShodanHost {
<#
    .SYNOPSIS
        Searches Shodan using the same query syntax as the website

    .DESCRIPTION
        The Search-ShodanHost cmdlet searches Shodan using the same query syntax as the website
        and can use facets to get summary information for different properties

        This cmdlet may use API query credits. 1 query credit is deducted when:
            - The search query contains a filter
            - Results past the 1st page are requested using the Page parameter. For every 100
              results past the 1st page, 1 query credit is deducted

        Combining filters or quoted phrases with uppercase AND\OR & parentheses is only available
        to Corporate and Enterprise plans

        Use Get-ShodanHostCount to get the number of results without using query credits

    .PARAMETER Query
        The Shodan search query

        Filters can be provided inside the query using a "filter:value" format
        Example: 'apache country:DE'

    .PARAMETER Facets
        The properties to get summary information on

        A property can be in the format of "property:count", where count is the number of
        facets that are returned for the property. Example: 'country:100' returns the top 100 countries

    .PARAMETER Page
        The page number used to page through the results 100 at a time

        The default is 1. Past page 100, pages must be requested in order

    .EXAMPLE
        Search-ShodanHost -Query 'apache'

        Returns the first 100 results of the search for apache

    .EXAMPLE
        Search-ShodanHost -Query 'apache country:DE' -Facets 'port', 'org:10' -Page 2

        Returns the second page of Apache web servers located in Germany with facets for the ports & the top 10 organizations

    .NOTES
        Endpoint : GET /shodan/host/search

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Search-ShodanHost.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Query,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Facets,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Page
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = '/shodan/host/search'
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
