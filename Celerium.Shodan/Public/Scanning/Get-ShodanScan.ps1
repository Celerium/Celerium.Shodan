function Get-ShodanScan {
<#
    .SYNOPSIS
        Gets the on-demand scans that were created or the status of a scan

    .DESCRIPTION
        The Get-ShodanScan cmdlet returns a listing of all the on-demand scans that are
        currently active on the account, or the progress of a previously submitted scan

        Possible values for the status of a scan are:
            - SUBMITTING
            - QUEUE
            - PROCESSING
            - DONE

        Two parameter sets are available

            List (default)
                - Returns all the on-demand scans that are currently active on the account

            ById
                - Returns the status of the scan defined by the Id parameter

    .PARAMETER Id
        The unique scan ID that was returned by New-ShodanScan

    .EXAMPLE
        Get-ShodanScan

        Returns all the on-demand scans that are currently active on the account

    .EXAMPLE
        Get-ShodanScan -Id 'V0LAUK4ZUPJAEWPC'

        Returns the status of the scan with the ID V0LAUK4ZUPJAEWPC

    .EXAMPLE
        (New-ShodanScan -IPAddress '198.51.100.1').id | Get-ShodanScan

        Returns the status of the scan that was just created

    .NOTES
        Endpoint : GET /shodan/scans
        Endpoint : GET /shodan/scans/{id}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanScan.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'List'  { $ResourceUri = '/shodan/scans' }
            'ById'  { $ResourceUri = "/shodan/scans/$([System.Uri]::EscapeDataString($Id))" }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
