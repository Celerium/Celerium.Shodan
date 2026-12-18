function Get-ShodanDataset {
<#
    .SYNOPSIS
        Gets the list of datasets that are available for download

    .DESCRIPTION
        The Get-ShodanDataset cmdlet returns a list of the datasets that are available
        for download

        This cmdlet is part of the Bulk Data (Enterprise) methods of the Shodan API

    .EXAMPLE
        Get-ShodanDataset

        Returns the list of the datasets that are available for download

    .NOTES
        Endpoint : GET /shodan/data

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/BulkData/Get-ShodanDataset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/shodan/data'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
