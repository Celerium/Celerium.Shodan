function ConvertTo-ShodanQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a url encoded query string

    .DESCRIPTION
        The ConvertTo-ShodanQueryString cmdlet converts & formats a hashtable
        of parameters into a url encoded query string that is later appended to
        the resource uri of an API call

        The same format is used for application/x-www-form-urlencoded request bodies

        This is an internal helper function that is used by Invoke-ShodanRequest

        Conversion rules:
            - Keys are sorted so that the same parameters always create the same query string
            - $null values are skipped
            - Arrays are sent as comma separated lists, such as facets=country,org
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
            - Booleans & switches are sent as lowercase true\false
            - Hashtables & objects are sent as compressed JSON

    .PARAMETER UriFilter
        Hashtable of query string parameters

    .EXAMPLE
        ConvertTo-ShodanQueryString -UriFilter @{ query = 'apache country:DE'; facets = 'country', 'org' }

        Returns 'facets=country,org&query=apache%20country%3ADE'

    .EXAMPLE
        ConvertTo-ShodanQueryString -UriFilter @{ history = $true }

        Returns 'history=true'

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/ConvertTo-ShodanQueryString.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$UriFilter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }

            if ($Value -is [switch]) { return $Value.IsPresent.ToString().ToLowerInvariant() }

            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            if ($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
                return (ConvertTo-Json -InputObject $Value -Compress -Depth 10)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Keys = [string[]]@($UriFilter.Keys)
        [System.Array]::Sort($Keys, [System.StringComparer]::Ordinal)

        $Pairs = foreach ($Key in $Keys) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            $EncodedKey = [System.Uri]::EscapeDataString($Key)

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {

                $Items = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { [System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $_) ) })
                if ($Items.Count -eq 0) { continue }

                "$EncodedKey=$($Items -join ',')"

            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return ($Pairs -join '&')

    }

    end {}

}
