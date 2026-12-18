function Get-ShodanBaseURI {
<#
    .SYNOPSIS
        Shows the base URI of the Shodan REST API or the Shodan InternetDB API

    .DESCRIPTION
        The Get-ShodanBaseURI cmdlet shows the base URI of the Shodan REST API or
        the Shodan InternetDB API from the global variable

    .PARAMETER Api
        Defines which Shodan API base URI is returned

        Allowed values:
        'REST', 'InternetDB'

        Default value: REST

    .EXAMPLE
        Get-ShodanBaseURI

        Shows the base URI of the Shodan REST API

    .EXAMPLE
        Get-ShodanBaseURI -Api InternetDB

        Shows the base URI of the Shodan InternetDB API

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('REST', 'InternetDB')]
        [string]$Api = 'REST'
    )

    begin {}

    process {

        $BaseUri = switch ($Api) {
            'InternetDB'    { $ShodanModuleInternetDBBaseURI }
            default         { $ShodanModuleBaseURI }
        }

        if ([bool]$BaseUri) { $BaseUri }
        else {
            $Hint = if ($Api -eq 'InternetDB') { 'Add-ShodanBaseURI -Api InternetDB' } else { 'Add-ShodanBaseURI' }
            Write-Warning "The Shodan [ $Api ] base URI is not set. Run [ $Hint ] to set the base URI."
        }

    }

    end {}

}
