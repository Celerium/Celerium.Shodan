function Get-ShodanUriParameter {
<#
    .SYNOPSIS
        Gets the query string parameters from a public function

    .DESCRIPTION
        The Get-ShodanUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as query string parameters

        PowerShell common parameters & any parameter used elsewhere in the request
        (path & body parameters) are removed

        This is an internal helper function that is used by the public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Exclude
        Names of parameters that are not query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to the API parameter name

        Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (Query = query)

    .EXAMPLE
        Get-ShodanUriParameter -BoundParameter $PSBoundParameters -Exclude 'IPAddress'

        Returns a hashtable of all bound parameters except common parameters & IPAddress

    .EXAMPLE
        Get-ShodanUriParameter -BoundParameter $PSBoundParameters -NameMap @{ Hostname = 'hostnames' }

        Returns a hashtable of all bound parameters except common parameters, Hostname is sent as hostnames

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm'
        ) + $Exclude

    }

    process {

        $UriFilter = @{}

        foreach ($Key in $BoundParameter.Keys) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] } else { $Key.Substring(0,1).ToLowerInvariant() + $Key.Substring(1) }
            $UriFilter[$ApiName] = $BoundParameter[$Key]

        }

        return $UriFilter

    }

    end {}

}
