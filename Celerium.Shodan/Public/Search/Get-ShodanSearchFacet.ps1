function Get-ShodanSearchFacet {
<#
    .SYNOPSIS
        Gets all the search facets that can be used when searching

    .DESCRIPTION
        The Get-ShodanSearchFacet cmdlet returns a list of facets that can be used to get a
        breakdown of the top values for a property

        The facet names can be used with the Facets parameter of Search-ShodanHost & Get-ShodanHostCount

    .EXAMPLE
        Get-ShodanSearchFacet

        Returns the list of all the facets that can be used when searching

    .NOTES
        Endpoint : GET /shodan/host/search/facets

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFacet.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/host/search/facets'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
