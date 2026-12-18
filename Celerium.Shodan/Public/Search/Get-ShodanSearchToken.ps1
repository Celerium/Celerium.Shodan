function Get-ShodanSearchToken {
<#
    .SYNOPSIS
        Breaks a search query into tokens

    .DESCRIPTION
        The Get-ShodanSearchToken cmdlet determines which filters are being used by the
        query string & what parameters were provided to the filters

    .PARAMETER Query
        The Shodan search query to break into tokens

        Filters can be provided inside the query using a "filter:value" format
        Example: 'apache country:DE'

    .EXAMPLE
        Get-ShodanSearchToken -Query 'apache country:DE'

        Returns the filters & the parameters that are used by the query apache country:DE

    .NOTES
        Endpoint : GET /shodan/host/search/tokens

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchToken.html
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

        $ResourceUri    = '/shodan/host/search/tokens'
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
