function Get-ShodanSearchFilter {
<#
    .SYNOPSIS
        Gets all the search filters that can be used when searching

    .DESCRIPTION
        The Get-ShodanSearchFilter cmdlet returns a list of search filters that can be used
        in the search query of Search-ShodanHost & Get-ShodanHostCount

    .EXAMPLE
        Get-ShodanSearchFilter

        Returns the list of all the filters that can be used in a search query

    .NOTES
        Endpoint : GET /shodan/host/search/filters

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFilter.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/host/search/filters'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
