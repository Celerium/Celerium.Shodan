<#
.SYNOPSIS
    Shows how to use the free Shodan InternetDB API with the Celerium.Shodan module

.DESCRIPTION
    The Invoke-ShodanInternetDBExample script shows how to use the Shodan InternetDB API, which is free,
    does not use authentication, & does not need a Shodan API key. The API key is never sent to InternetDB

    The script looks up one or more IP addresses, or every address of a small IPv4 network, with
    Get-ShodanInternetDBHost & returns the hosts that Shodan has information about, such as their open
    ports, hostnames, known vulnerabilities (CVEs), tags, & CPEs

    InternetDB returns a 404 error for an IP address that it has no information about. This is normal
    when a network is checked, these addresses are skipped & only shown as a verbose message

    A summary with the number of checked addresses, found hosts, open ports, & vulnerable hosts is
    shown as a verbose message at the end

.PARAMETER IPAddress
    One or more IP addresses to look up

    Accepts pipeline input & the ip_str or ip property of objects, such as the results of Get-ShodanHost

.PARAMETER Network
    An IPv4 network in CIDR notation, every address of the network is looked up

    The prefix length must be between 24 & 32 (at most 256 addresses), such as '203.0.113.0/24'

.PARAMETER VulnerableOnly
    Only returns the hosts that have at least one known vulnerability

.PARAMETER DelayMilliseconds
    The number of milliseconds to wait between requests

    Default value: 100

.PARAMETER Path
    Saves the results to the defined CSV file

    Lists (such as ports & hostnames) are saved as a semicolon separated value

.EXAMPLE
    .\Invoke-ShodanInternetDBExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

    Returns the open ports, hostnames, vulnerabilities, tags, & CPEs of 8.8.8.8 & 1.1.1.1 without an API key

.EXAMPLE
    .\Invoke-ShodanInternetDBExample.ps1 -Network '203.0.113.0/28' -Verbose

    Looks up the 16 addresses of 203.0.113.0/28, returns the hosts that Shodan has information about, & shows a summary

.EXAMPLE
    .\Invoke-ShodanInternetDBExample.ps1 -Network '203.0.113.0/24' -VulnerableOnly -Path .\VulnerableHosts.csv

    Looks up the 256 addresses of 203.0.113.0/24 & saves the hosts with known vulnerabilities to a CSV file

.INPUTS
    System.String

.OUTPUTS
    PSCustomObject

.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ShodanInternetDBExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    Endpoints used (Shodan InternetDB API, https://internetdb.shodan.io, free, no authentication):
        GET /{ip}   - Get-ShodanInternetDBHost

.LINK
    https://github.com/Celerium/Celerium.Shodan

#>

#Requires -Version 5.1

#Region     [ Parameters ]

    [CmdletBinding(DefaultParameterSetName = 'ByIPAddress')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ByIPAddress')]
        [Alias('ip_str', 'ip')]
        [ValidateNotNullOrEmpty()]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByNetwork')]
        [ValidatePattern('^\d{1,3}(\.\d{1,3}){3}/\d{1,2}$')]
        [string]$Network,

        [Parameter(Mandatory = $false)]
        [switch]$VulnerableOnly,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 5000)]
        [int]$DelayMilliseconds = 100,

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

    # InternetDB does not use authentication, no API key is needed
    Write-Verbose "Using the InternetDB base URI [ $(Get-ShodanBaseURI -Api InternetDB) ]"

    function Get-NetworkAddress {
        # Returns every IPv4 address of a network in CIDR notation
        param ([string]$Cidr)

        $Parts      = $Cidr -split '/'
        $Prefix     = [int]$Parts[1]
        $Parsed     = $null

        if (-not [System.Net.IPAddress]::TryParse($Parts[0], [ref]$Parsed) -or $Parsed.AddressFamily -ne [System.Net.Sockets.AddressFamily]::InterNetwork) {
            throw "[ $($Parts[0]) ] is not a valid IPv4 address"
        }
        if ($Prefix -lt 24 -or $Prefix -gt 32) {
            throw "The prefix length [ $Prefix ] of [ $Cidr ] must be between 24 & 32"
        }

        $Bytes = $Parsed.GetAddressBytes()
        [System.Array]::Reverse($Bytes)

        $Value      = [int64][System.BitConverter]::ToUInt32($Bytes, 0)
        $Count      = [int64][System.Math]::Pow(2, 32 - $Prefix)
        $FirstValue = $Value - ($Value % $Count)

        for ($Index = 0; $Index -lt $Count; $Index++) {
            $AddressBytes = [System.BitConverter]::GetBytes([uint32]($FirstValue + $Index))
            [System.Array]::Reverse($AddressBytes)
            ([System.Net.IPAddress]::new($AddressBytes)).ToString()
        }
    }

    $Results        = [System.Collections.Generic.List[object]]::new()
    $CheckedCount   = 0
    $FoundCount     = 0

#EndRegion  [ Prerequisites ]

    Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Looking up the IP addresses"

}

process {

#Region     [ Lookup ]

    $Addresses = if ($PSCmdlet.ParameterSetName -eq 'ByNetwork') {
        try { @(Get-NetworkAddress -Cidr $Network) }
        catch {
            Write-Error $_
            exit 1
        }
    }
    else { $IPAddress }

    foreach ($Address in $Addresses) {

        if (-not [System.Net.IPAddress]::TryParse($Address, [ref]$null)) {
            Write-Warning "[ $Address ] is not a valid IP address, skipping it"
            continue
        }

        if ($CheckedCount -gt 0 -and $DelayMilliseconds -gt 0) { Start-Sleep -Milliseconds $DelayMilliseconds }
        $CheckedCount++

        try {
            $HostInfo = Get-ShodanInternetDBHost -IPAddress $Address -ErrorAction Stop -WarningAction SilentlyContinue
        }
        catch {
            # A 404 only means that InternetDB has no information about the address
            if ($_.Exception.Message -match '\[ 404 \]') { Write-Verbose "No information about [ $Address ]" }
            else { Write-Error "Unable to look up [ $Address ] - $($_.Exception.Message)" }
            continue
        }

        $FoundCount++

        $Vulnerabilities = @($HostInfo.vulns | Where-Object { $null -ne $_ } | Sort-Object)
        if ($VulnerableOnly -and $Vulnerabilities.Count -eq 0) { continue }

        $Result = [PSCustomObject][ordered]@{
            IPAddress           = $HostInfo.ip
            Ports               = @($HostInfo.ports     | Where-Object { $null -ne $_ } | Sort-Object)
            Hostnames           = @($HostInfo.hostnames | Where-Object { $null -ne $_ })
            VulnerabilityCount  = $Vulnerabilities.Count
            Vulnerabilities     = $Vulnerabilities
            Tags                = @($HostInfo.tags      | Where-Object { $null -ne $_ })
            CPEs                = @($HostInfo.cpes      | Where-Object { $null -ne $_ })
        }

        $Results.Add($Result)
        $Result

    }

#EndRegion  [ Lookup ]

}

end {

    $PortCount          = ($Results | ForEach-Object { $_.Ports.Count } | Measure-Object -Sum).Sum
    $VulnerableCount    = @($Results | Where-Object { $_.VulnerabilityCount -gt 0 }).Count

    Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Checked [ $CheckedCount ] addresses, found [ $FoundCount ] hosts, returned [ $($Results.Count) ] hosts with [ $PortCount ] open ports & [ $VulnerableCount ] vulnerable hosts"

#Region     [ Output ]

    if ($Path -and $Results.Count -gt 0) {

        # Lists are saved as a single semicolon separated value
        $Columns = foreach ($Name in $Results[0].PSObject.Properties.Name) {
            if ($Name -in 'Ports', 'Hostnames', 'Vulnerabilities', 'Tags', 'CPEs') {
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
