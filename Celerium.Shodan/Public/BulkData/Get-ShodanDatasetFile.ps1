function Get-ShodanDatasetFile {
<#
    .SYNOPSIS
        Gets the list of files that are available for download from a dataset

    .DESCRIPTION
        The Get-ShodanDatasetFile cmdlet returns a list of the files that are available
        for download from the provided dataset

        This cmdlet is part of the Bulk Data (Enterprise) methods of the Shodan API

    .PARAMETER Dataset
        The name of the dataset

        Use Get-ShodanDataset for a list of the available datasets

    .EXAMPLE
        Get-ShodanDatasetFile -Dataset 'raw-daily'

        Returns the list of files that are available for download from the raw-daily dataset

    .EXAMPLE
        Get-ShodanDataset | Get-ShodanDatasetFile

        Returns the list of files of every available dataset

    .NOTES
        Endpoint : GET /shodan/data/{dataset}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/BulkData/Get-ShodanDatasetFile.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('name')]
        [ValidateNotNullOrEmpty()]
        [string]$Dataset
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/shodan/data/$([System.Uri]::EscapeDataString($Dataset))"

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
