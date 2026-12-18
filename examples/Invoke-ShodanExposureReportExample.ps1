<#
.SYNOPSIS
    Creates an exposure report of public IP addresses using the free Shodan InternetDB API

.DESCRIPTION
    The Invoke-ShodanExposureReportExample script creates a report with the open ports, hostnames,
    known vulnerabilities (CVEs), tags, & CPEs of every IP address that is passed to it

    The report is built from the Shodan InternetDB API (Get-ShodanInternetDBHost), which is free
    & does not use authentication or any query credits. The API key is never sent to InternetDB

    With -IncludeHostDetails the general host information (organization, ISP, country, & the date
    the host was last updated) is added with Get-ShodanHost -Minify, which uses the Shodan REST API. This
    needs an API key but does not use query credits

    Every request is a read-only GET request. An IP address that Shodan has no information about
    returns a 404 error, a warning is written for it & the script continues with the next IP address

    The API key can be defined with the ApiKey parameter, the Add-ShodanAPIKey cmdlet, a saved
    configuration (Export-ShodanModuleSettings), or the SHODAN_API_KEY environment variable

.PARAMETER IPAddress
    One or more IP addresses to report on

    Accepts pipeline input & the ip or ip_str property of objects, such as the results of Search-ShodanHost

.PARAMETER ApiKey
    The Shodan API key as a SecureString

    Only used with -IncludeHostDetails. By default the API key that is already defined is used

.PARAMETER IncludeHostDetails
    Adds the Organization, ISP, Country, & LastUpdate of every host using Get-ShodanHost -Minify

    Needs a Shodan API key

.PARAMETER Path
    Saves the report to the defined CSV file

    Lists (such as ports & hostnames) are saved as a semicolon separated value

.EXAMPLE
    .\Invoke-ShodanExposureReportExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

    Returns the ports, hostnames, vulnerabilities, tags, & CPEs of both IP addresses from the free InternetDB API

.EXAMPLE
    '8.8.8.8', '1.1.1.1' | .\Invoke-ShodanExposureReportExample.ps1 -IncludeHostDetails -ApiKey (Read-Host -AsSecureString) -Path .\ShodanExposureReport.csv -Verbose

    Returns the report with the organization, ISP, country, & last update of every host & saves it to a CSV file

.INPUTS
    System.String

.OUTPUTS
    PSCustomObject

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ShodanExposureReportExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    Endpoints used:
        GET /{ip}               - Shodan InternetDB API (Get-ShodanInternetDBHost), free, no authentication
        GET /shodan/host/{ip}   - Shodan REST API (Get-ShodanHost), only with -IncludeHostDetails

.LINK
    https://github.com/Celerium/Celerium.Shodan

#>

#Requires -Version 5.1

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('ip_str', 'ip')]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $false)]
        [securestring]$ApiKey,

        [Parameter(Mandatory = $false)]
        [switch]$IncludeHostDetails,

        [Parameter(Mandatory = $false)]
        [string]$Path
    )

#EndRegion  [ Parameters ]

begin {

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/2) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    if (-not (Get-Module -Name Celerium.Shodan)) {

        $RepositoryManifest = Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Celerium.Shodan') -ChildPath 'Celerium.Shodan.psd1'

        if (Test-Path -Path $RepositoryManifest -PathType Leaf) {
            Write-Verbose "Importing the module from the repository [ $RepositoryManifest ]"
            Import-Module -Name $RepositoryManifest -Force -Verbose:$false
        }
        else { Import-Module -Name Celerium.Shodan -Verbose:$false }

    }

    # InternetDB does not use authentication, the API key is only needed for the host details
    if ($IncludeHostDetails) {

        try {

            if ($ApiKey) { Add-ShodanAPIKey -ApiKeySecureString $ApiKey }

            if (-not (Get-ShodanAPIKey -WarningAction SilentlyContinue)) {
                throw "No Shodan API key is defined. Use the ApiKey parameter or run Add-ShodanAPIKey to set it"
            }

            if ((Test-ShodanAPIKey -ErrorAction Stop).StatusCode -ne 200) {
                throw "The Shodan API key is not correct. Run Add-ShodanAPIKey to set it"
            }

        }
        catch {
            Write-Error $_
            exit 1
        }

    }

    $Report = [System.Collections.Generic.List[object]]::new()

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Getting the exposure of each IP address"

}

process {

#Region     [ Report ]

    foreach ($Address in $IPAddress) {

        if (-not [System.Net.IPAddress]::TryParse($Address, [ref]$null)) {
            Write-Warning "[ $Address ] is not a valid IP address, skipping it"
            continue
        }

        Write-Verbose "Getting the InternetDB information of [ $Address ]"

        try {
            $InternetDB = Get-ShodanInternetDBHost -IPAddress $Address -ErrorAction Stop
        }
        catch {
            if ($_.Exception.Message -match '\[ 404 \]') {
                Write-Warning "Shodan InternetDB has no information about [ $Address ], skipping it"
            }
            else { Write-Error "Unable to get the InternetDB information of [ $Address ] - $($_.Exception.Message)" }
            continue
        }

        $Row = [ordered]@{
            IPAddress       = $Address
            Hostnames       = @($InternetDB.hostnames   | Where-Object { $null -ne $_ })
            Ports           = @($InternetDB.ports       | Where-Object { $null -ne $_ })
            Vulnerabilities = @($InternetDB.vulns       | Where-Object { $null -ne $_ })
            Tags            = @($InternetDB.tags        | Where-Object { $null -ne $_ })
            CPEs            = @($InternetDB.cpes        | Where-Object { $null -ne $_ })
        }

        if ($IncludeHostDetails) {

            $HostInfo = $null

            try {
                $HostInfo = Get-ShodanHost -IPAddress $Address -Minify -ErrorAction Stop
            }
            catch {
                if ($_.Exception.Message -match '\[ 404 \]') {
                    Write-Warning "Shodan has no host details about [ $Address ]"
                }
                else { Write-Error "Unable to get the host details of [ $Address ] - $($_.Exception.Message)" }
            }

            $Row['Organization']    = $HostInfo.org
            $Row['ISP']             = $HostInfo.isp
            $Row['Country']         = $HostInfo.country_name
            $Row['LastUpdate']      = $HostInfo.last_update

        }

        $Result = [PSCustomObject]$Row
        $Report.Add($Result)
        $Result

    }

#EndRegion  [ Report ]

}

end {

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Done, reported [ $($Report.Count) ] IP addresses"

#Region     [ Output ]

    if ($Path -and $Report.Count -gt 0) {

        # Lists are saved as a single semicolon separated value
        $Columns = [System.Collections.Generic.List[object]]::new()
        $Columns.Add('IPAddress')

        foreach ($Name in 'Hostnames', 'Ports', 'Vulnerabilities', 'Tags', 'CPEs') {
            $ListName = $Name
            $Columns.Add(@{ Name = $ListName; Expression = { $_.$ListName -join '; ' }.GetNewClosure() })
        }

        if ($IncludeHostDetails) { 'Organization', 'ISP', 'Country', 'LastUpdate' | ForEach-Object { $Columns.Add($_) } }

        $Report | Select-Object -Property $Columns | Export-Csv -Path $Path -NoTypeInformation

        Write-Verbose "Saved the report to [ $Path ]"

    }

#EndRegion  [ Output ]

    Write-Verbose ''
    Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''

}
