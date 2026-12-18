function Get-ShodanSavedQueryTag {
<#
    .SYNOPSIS
        Gets the most popular tags of the saved search queries

    .DESCRIPTION
        The Get-ShodanSavedQueryTag cmdlet returns a list of popular tags for the
        search queries that users have saved in Shodan

    .EXAMPLE
        Get-ShodanSavedQueryTag

        Returns the list of the most popular tags of the saved search queries

    .NOTES
        Endpoint : GET /shodan/query/tags

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Directory/Get-ShodanSavedQueryTag.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/query/tags'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
