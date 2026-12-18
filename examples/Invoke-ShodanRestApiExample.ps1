<#
.SYNOPSIS
    Shows how to use the Shodan REST API with the Celerium.Shodan module

.DESCRIPTION
    The Invoke-ShodanRestApiExample script shows how to use the Shodan REST API, which needs a Shodan API key

    The script has two modes that only use read-only requests that do not consume query or scan credits

        Host (default)
            - Returns one row for every service (port) that Shodan found on each IP address using Get-ShodanHost
            - The row has the product, version, Shodan module, vulnerabilities, & when the service was last seen

        Count
            - Returns a summary of a Shodan search query using Get-ShodanHostCount
            - The total number of results & the top values of every facet (such as country, org, & port) are returned
            - Get-ShodanHostCount does not return the hosts & does not consume query credits

    Before any request is made the API key is tested with Test-ShodanAPIKey & the plan & remaining credits
    of the API key are shown as verbose messages using Get-ShodanApiInfo

    Shodan limits the REST API to about 1 request per second, the script waits 1 second between requests

    The API key can be defined with the ApiKey parameter, the Add-ShodanAPIKey cmdlet, a saved
    configuration (Export-ShodanModuleSettings), or the SHODAN_API_KEY environment variable.
    The API key is never shown, it is redacted from the verbose & error messages of the module

.PARAMETER IPAddress
    One or more IP addresses to look up

    Accepts pipeline input & the ip_str or ip property of objects, such as the results of Get-ShodanInternetDBHost

.PARAMETER Query
    The Shodan search query to summarize, such as 'apache country:DE'

.PARAMETER Facets
    The properties to summarize the search query by

    A property can be defined as property:count to return more values, such as 'country:10'

    Default value: 'country', 'org', 'port'

.PARAMETER ApiKey
    The Shodan API key as a SecureString

    By default the API key that is already defined is used

.PARAMETER Path
    Saves the results to the defined CSV file

    Lists (such as hostnames & vulnerabilities) are saved as a semicolon separated value

.EXAMPLE
    .\Invoke-ShodanRestApiExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

    Returns one row for every service that Shodan found on 8.8.8.8 & 1.1.1.1

.EXAMPLE
    '8.8.8.8' | .\Invoke-ShodanRestApiExample.ps1 -ApiKey (Read-Host -AsSecureString) -Path .\ShodanServices.csv -Verbose

    Prompts for the API key, shows the plan & credits of the API key, returns the services of 8.8.8.8, & saves them to a CSV file

.EXAMPLE
    .\Invoke-ShodanRestApiExample.ps1 -Query 'apache' -Facets 'country:5', 'org:5'

    Returns the total number of Apache results & the top 5 countries & organizations without consuming query credits

.INPUTS
    System.String

.OUTPUTS
    PSCustomObject

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ShodanRestApiExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    Endpoints used (Shodan REST API, https://api.shodan.io, needs an API key):
        GET /api-info               - Test-ShodanAPIKey & Get-ShodanApiInfo
        GET /shodan/host/{ip}       - Get-ShodanHost, Host mode
        GET /shodan/host/count      - Get-ShodanHostCount, Count mode

.LINK
    https://github.com/Celerium/Celerium.Shodan

#>

#Requires -Version 5.1

#Region     [ Parameters ]

    [CmdletBinding(DefaultParameterSetName = 'Host')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Host')]
        [Alias('ip_str', 'ip')]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $true, ParameterSetName = 'Count')]
        [ValidateNotNullOrEmpty()]
        [string]$Query,

        [Parameter(Mandatory = $false, ParameterSetName = 'Count')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Facets = @('country', 'org', 'port'),

        [Parameter(Mandatory = $false)]
        [securestring]$ApiKey,

        [Parameter(Mandatory = $false)]
        [string]$Path
    )

#EndRegion  [ Parameters ]

begin {

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm) - [ $($PSCmdlet.ParameterSetName) ]"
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

    # The Shodan REST API needs an API key
    try {

        if ($ApiKey) { Add-ShodanAPIKey -ApiKeySecureString $ApiKey }

        if (-not (Get-ShodanAPIKey -WarningAction SilentlyContinue)) {
            throw "No Shodan API key is defined. Use the ApiKey parameter or run Add-ShodanAPIKey to set it"
        }

        $TestResult = Test-ShodanAPIKey -ErrorAction Stop
        if ($TestResult.StatusCode -ne 200) {
            throw "The Shodan API key was not accepted [ $($TestResult.StatusCode) ]. Run Add-ShodanAPIKey to set it"
        }

        Start-Sleep -Seconds 1

        $ApiInfo = Get-ShodanApiInfo -ErrorAction Stop
        Write-Verbose "API plan [ $($ApiInfo.plan) ] - Query credits [ $($ApiInfo.query_credits) ] - Scan credits [ $($ApiInfo.scan_credits) ]"

    }
    catch {
        Write-Error $_
        exit 1
    }

    $Results        = [System.Collections.Generic.List[object]]::new()
    $RequestCount   = 0

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Getting the [ $($PSCmdlet.ParameterSetName) ] results"

}

process {

#Region     [ Host ]

    if ($PSCmdlet.ParameterSetName -eq 'Host') {

        foreach ($Address in $IPAddress) {

            if (-not [System.Net.IPAddress]::TryParse($Address, [ref]$null)) {
                Write-Warning "[ $Address ] is not a valid IP address, skipping it"
                continue
            }

            # Shodan limits the REST API to about 1 request per second
            Start-Sleep -Seconds 1
            $RequestCount++

            Write-Verbose "Getting the services of [ $Address ]"

            try {
                $HostInfo = Get-ShodanHost -IPAddress $Address -ErrorAction Stop
            }
            catch {
                if ($_.Exception.Message -match '\[ 404 \]') {
                    Write-Warning "Shodan has no information about [ $Address ], skipping it"
                }
                else { Write-Error "Unable to get the services of [ $Address ] - $($_.Exception.Message)" }
                continue
            }

            foreach ($Service in @($HostInfo.data | Where-Object { $null -ne $_ })) {

                # The vulns property of a service is an object with one property per CVE
                $Vulnerabilities = if ($Service.vulns) { @($Service.vulns.PSObject.Properties.Name | Sort-Object) } else { @() }

                $Result = [PSCustomObject][ordered]@{
                    IPAddress       = $HostInfo.ip_str
                    Port            = $Service.port
                    Transport       = $Service.transport
                    Module          = $Service._shodan.module
                    Product         = $Service.product
                    Version         = $Service.version
                    Organization    = $HostInfo.org
                    Country         = $HostInfo.country_name
                    Hostnames       = @($Service.hostnames | Where-Object { $null -ne $_ })
                    Vulnerabilities = $Vulnerabilities
                    LastSeen        = $Service.timestamp
                }

                $Results.Add($Result)
                $Result

            }

        }

    }

#EndRegion  [ Host ]

#Region     [ Count ]

    if ($PSCmdlet.ParameterSetName -eq 'Count') {

        Start-Sleep -Seconds 1
        $RequestCount++

        Write-Verbose "Summarizing the query [ $Query ] by [ $($Facets -join ', ') ]"

        try {
            $Summary = Get-ShodanHostCount -Query $Query -Facets $Facets -ErrorAction Stop
        }
        catch {
            Write-Error "Unable to summarize the query [ $Query ] - $($_.Exception.Message)"
            exit 1
        }

        Write-Verbose "The query [ $Query ] has [ $($Summary.total) ] results"

        if ($Summary.facets) {

            foreach ($Facet in $Summary.facets.PSObject.Properties) {

                foreach ($Item in @($Facet.Value | Where-Object { $null -ne $_ })) {

                    $Result = [PSCustomObject][ordered]@{
                        Query       = $Query
                        Total       = $Summary.total
                        Facet       = $Facet.Name
                        Value       = $Item.value
                        Count       = $Item.count
                    }

                    $Results.Add($Result)
                    $Result

                }

            }

        }

    }

#EndRegion  [ Count ]

}

end {

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Done, [ $($Results.Count) ] rows from [ $RequestCount ] requests"

#Region     [ Output ]

    if ($Path -and $Results.Count -gt 0) {

        # Lists are saved as a single semicolon separated value
        $Columns = foreach ($Name in $Results[0].PSObject.Properties.Name) {
            if ($Name -in 'Hostnames', 'Vulnerabilities') {
                # A closure is not used because it copies the validated parameters of the script, which fails in Windows PowerShell
                @{ Name = $Name; Expression = [scriptblock]::Create("`$_.'$Name' -join '; '") }
            }
            else { $Name }
        }

        $Results | Select-Object -Property $Columns | Export-Csv -Path $Path -NoTypeInformation

        Write-Verbose "Saved the results to [ $Path ]"

    }

#EndRegion  [ Output ]

    Write-Verbose ''
    Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''

}
