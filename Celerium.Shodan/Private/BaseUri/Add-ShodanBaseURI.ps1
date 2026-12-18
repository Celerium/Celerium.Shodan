function Add-ShodanBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Shodan REST API or the Shodan InternetDB API

    .DESCRIPTION
        The Add-ShodanBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        The Shodan REST API & the Shodan InternetDB API use different base URIs,
        the Api parameter defines which base URI is set

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseURI
        Sets the base URI for the Shodan API connection

        The URL must use https

        Default value:
            REST        - https://api.shodan.io
            InternetDB  - https://internetdb.shodan.io

    .PARAMETER Api
        Defines which Shodan API the base URI is used for

        Allowed values:
        'REST', 'InternetDB'

        Default value: REST

    .EXAMPLE
        Add-ShodanBaseURI

        The base URI of the Shodan REST API will use https://api.shodan.io

    .EXAMPLE
        Add-ShodanBaseURI -Api InternetDB

        The base URI of the Shodan InternetDB API will use https://internetdb.shodan.io

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-ShodanBaseURI

        The base URI is passed in from the pipeline and the Shodan REST API will use https://myapi.gateway.celerium.org

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Set-ShodanBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI,

        [Parameter(Mandatory = $false)]
        [ValidateSet('REST', 'InternetDB')]
        [string]$Api = 'REST'
    )

    begin {

        $DefaultUri = @{
            REST        = 'https://api.shodan.io'
            InternetDB  = 'https://internetdb.shodan.io'
        }

        $VariableName = @{
            REST        = 'ShodanModuleBaseURI'
            InternetDB  = 'ShodanModuleInternetDBBaseURI'
        }

    }

    process {

        if (-not $BaseURI) { $BaseURI = $DefaultUri[$Api] }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as [ $($DefaultUri[$Api]) ]"
        }

        # A gateway or proxy can use a path, the query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-Verbose "Using the [ $Api ] URI: [ $NormalizedUri ]"
        Set-Variable -Name $VariableName[$Api] -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
