function Get-ShodanHostCount {
<#
    .SYNOPSIS
        Searches Shodan and returns only the number of matching results

    .DESCRIPTION
        The Get-ShodanHostCount cmdlet behaves identical to Search-ShodanHost with the only
        difference that it does not return any host results. It only returns the total number
        of results that matched the query & any facet information that was requested

        This cmdlet does not consume query credits

        Combining filters or quoted phrases with uppercase AND\OR & parentheses is only available
        to Corporate and Enterprise plans

    .PARAMETER Query
        The Shodan search query

        Filters can be provided inside the query using a "filter:value" format
        Example: 'apache country:DE'

    .PARAMETER Facets
        The properties to get summary information on

        A property can be in the format of "property:count", where count is the number of
        facets that are returned for the property. Example: 'country:100' returns the top 100 countries

    .EXAMPLE
        Get-ShodanHostCount -Query 'apache country:DE'

        Returns the total number of Apache web servers located in Germany

    .EXAMPLE
        Get-ShodanHostCount -Query 'apache' -Facets 'country:5', 'org'

        Returns the total number of Apache web servers with the top 5 countries & the top organizations

    .NOTES
        Endpoint : GET /shodan/host/count

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHostCount.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Query,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Facets
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = '/shodan/host/count'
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
