<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Optional read-only integration tests against the real Shodan APIs

.DESCRIPTION
    Pester tests that make real GET requests against the Shodan REST API & the Shodan InternetDB API

    These tests are tagged with 'Live' and are excluded by default. They are skipped unless
    the following environment variables are set:

        SHODAN_API_KEY      A Shodan API key
        SHODAN_BASE_URI     Optional, by default https://api.shodan.io is used

    Every request is a read-only GET request, no write function is ever called & nothing that uses query
    or scan credits is called. A test is skipped when the API plan does not allow a function (403)

    Shodan limits requests to about 1 per second, every test waits before it runs

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    .\build\Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget notBuilt -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Shodan',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]$env:SHODAN_API_KEY
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    function Invoke-LiveRequest {
        # Returns Skipped = $true instead of throwing when the API plan does not allow the request (403)
        # or when Shodan reports that the service is temporarily unavailable (503)
        param ([Parameter(Mandatory = $true)][scriptblock]$ScriptBlock)

        try {
            $Output = & $ScriptBlock
            [PSCustomObject]@{ Skipped = $false; Reason = $null; Result = $Output }
        }
        catch {
            if ($_.Exception.Message -match '\[ 403 \]')     { [PSCustomObject]@{ Skipped = $true; Reason = 'the API plan does not allow'; Result = $null } }
            elseif ($_.Exception.Message -match '\[ 503 \]') { [PSCustomObject]@{ Skipped = $true; Reason = 'Shodan reports the service is temporarily unavailable for'; Result = $null } }
            else { throw }
        }
    }

    if ($env:SHODAN_API_KEY) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment

        # Used to check that the key never shows up in any output & to restore the key after the tests that change it
        $ApiKeyPlain    = Get-ShodanAPIKey -AsPlainText
        $ApiKeySecure   = Get-ShodanAPIKey

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    BeforeEach {
        # Shodan allows about 1 request per second
        Start-Sleep -Milliseconds 1100
    }

    Context "Authentication" {

        It "Test-ShodanAPIKey returns a 200 status code" {
            $Result = Test-ShodanAPIKey
            $Result.StatusCode  | Should -Be 200
            $Result.URI         | Should -Match 'key=\*{8}$'
        }

        It "Rejects an invalid API key with a 401 status code" {
            try {
                Add-ShodanAPIKey -ApiKey 'invalid-api-key-for-tests'
                $Thrown = $null
                try { Get-ShodanApiInfo -WarningAction SilentlyContinue } catch { $Thrown = $_ }

                $Thrown | Should -Not -BeNullOrEmpty
                $Thrown.Exception.Message | Should -Match '401'
                $Thrown.Exception.Message | Should -Not -Match 'invalid-api-key-for-tests'
            }
            finally { Add-ShodanAPIKey -ApiKeySecureString $ApiKeySecure }
        }

        It "Test-ShodanAPIKey reports a 401 status code for an invalid API key without the key" {
            try {
                Add-ShodanAPIKey -ApiKey 'invalid-api-key-for-tests'
                $Result = Test-ShodanAPIKey

                $Result.StatusCode | Should -Be 401
                ($Result | ConvertTo-Json -Compress) | Should -Not -Match 'invalid-api-key-for-tests'
            }
            finally { Add-ShodanAPIKey -ApiKeySecureString $ApiKeySecure }
        }

    }

    Context "Account & status" {

        It "Get-ShodanApiInfo returns the plan & the credits" {
            $Result = Get-ShodanApiInfo
            $Result.plan | Should -Not -BeNullOrEmpty
            $Result.PSObject.Properties.Name | Should -Contain 'query_credits'
            $Result.PSObject.Properties.Name | Should -Contain 'scan_credits'
        }

        It "Get-ShodanAccountProfile returns the account profile" {
            $Request = Invoke-LiveRequest { Get-ShodanAccountProfile }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanAccountProfile ]"; return }
            $Request.Result | Should -Not -BeNullOrEmpty
        }

    }

    Context "Utility" {

        It "Get-ShodanMyIPAddress returns a valid IP address string" {
            $Result = Get-ShodanMyIPAddress
            $Result | Should -BeOfType [string]
            [System.Net.IPAddress]::TryParse($Result, [ref]$null) | Should -BeTrue
        }

        It "Get-ShodanHttpHeader returns the headers of the request" {
            $Result = Get-ShodanHttpHeader
            $Result | Should -Not -BeNullOrEmpty
            @($Result.PSObject.Properties).Count | Should -BeGreaterThan 0
        }

    }

    Context "Search" {

        It "Get-ShodanSearchFacet returns the facets" {
            @(Get-ShodanSearchFacet).Count | Should -BeGreaterThan 0
        }

        It "Get-ShodanSearchFilter returns the filters" {
            @(Get-ShodanSearchFilter).Count | Should -BeGreaterThan 0
        }

        It "Get-ShodanHostCount returns the total & the facets without using query credits" {
            $Result = Get-ShodanHostCount -Query 'apache' -Facets 'country'
            $Result.total | Should -BeGreaterThan 0
            $Result.facets.country | Should -Not -BeNullOrEmpty
        }

        It "Get-ShodanSearchToken breaks the query into filters" {
            $Result = Get-ShodanSearchToken -Query 'apache country:DE'
            $Result | Should -Not -BeNullOrEmpty
            $Result.filters | Should -Contain 'country'
        }

        It "Get-ShodanHost returns the minified information of an IP address" {
            $Request = Invoke-LiveRequest { Get-ShodanHost -IPAddress '8.8.8.8' -Minify }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanHost ]"; return }
            $Request.Result.ip_str | Should -Be '8.8.8.8'
        }

        It "Get-ShodanHost accepts an IP address from the pipeline" {
            $Request = Invoke-LiveRequest { '8.8.8.8' | Get-ShodanHost -Minify }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanHost ]"; return }
            $Request.Result.ip_str | Should -Be '8.8.8.8'
        }

    }

    Context "Scanning" {

        It "Get-ShodanPort returns the ports that are crawled" {
            $Result = @(Get-ShodanPort)
            $Result.Count | Should -BeGreaterThan 0
            $Result | Should -Contain 80
        }

        It "Get-ShodanProtocol returns the protocols that are supported" {
            Get-ShodanProtocol | Should -Not -BeNullOrEmpty
        }

        It "Get-ShodanScan lists the scans" {
            $Request = Invoke-LiveRequest { Get-ShodanScan }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanScan ]"; return }
            $Request.Skipped | Should -BeFalse
        }

    }

    Context "Alerts & notifiers" {

        It "Get-ShodanAlert lists the alerts" {
            $Request = Invoke-LiveRequest { Get-ShodanAlert }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanAlert ]"; return }
            $Request.Skipped | Should -BeFalse
        }

        It "Get-ShodanAlertTrigger lists the triggers" {
            $Request = Invoke-LiveRequest { Get-ShodanAlertTrigger }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanAlertTrigger ]"; return }
            @($Request.Result).Count | Should -BeGreaterThan 0
        }

        It "Get-ShodanNotifier lists the notifiers" {
            $Request = Invoke-LiveRequest { Get-ShodanNotifier }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanNotifier ]"; return }
            $Request.Skipped | Should -BeFalse
        }

        It "Get-ShodanNotifierProvider lists the providers" {
            $Request = Invoke-LiveRequest { Get-ShodanNotifierProvider }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanNotifierProvider ]"; return }
            $Request.Result | Should -Not -BeNullOrEmpty
        }

    }

    Context "Directory" {

        It "Get-ShodanSavedQueryTag lists the tags" {
            $Request = Invoke-LiveRequest { Get-ShodanSavedQueryTag }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Get-ShodanSavedQueryTag ]"; return }
            $Request.Result | Should -Not -BeNullOrEmpty
        }

    }

    Context "DNS" {

        It "Resolve-ShodanDnsHostname resolves a hostname" {
            $Request = Invoke-LiveRequest { Resolve-ShodanDnsHostname -Hostname 'google.com' }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Resolve-ShodanDnsHostname ]"; return }
            $Request.Result.'google.com' | Should -Not -BeNullOrEmpty
        }

        It "Resolve-ShodanDnsIPAddress resolves an IP address" {
            $Request = Invoke-LiveRequest { Resolve-ShodanDnsIPAddress -IPAddress '8.8.8.8' }
            if ($Request.Skipped) { Set-ItResult -Skipped -Because "$($Request.Reason) [ Resolve-ShodanDnsIPAddress ]"; return }
            # The value can be null when Shodan has no hostnames for the IP, the response is keyed by the IP address
            $Request.Result.PSObject.Properties.Name | Should -Contain '8.8.8.8'
        }

    }

    Context "InternetDB" {

        It "Get-ShodanInternetDBHost returns the information of an IP address" {
            $Result = Get-ShodanInternetDBHost -IPAddress '8.8.8.8'
            $Result.ip | Should -Be '8.8.8.8'
            $Result.PSObject.Properties.Name | Should -Contain 'ports'
        }

        It "Get-ShodanInternetDBHost does not need an API key" {
            try {
                Remove-ShodanAPIKey
                $Result = Get-ShodanInternetDBHost -IPAddress '8.8.8.8'
                $Result.ip | Should -Be '8.8.8.8'
            }
            finally { Add-ShodanAPIKey -ApiKeySecureString $ApiKeySecure }
        }

        It "Get-ShodanInternetDBHost fails with a 404 or returns an empty result for an IP address without data" {
            $Thrown = $null
            $Result = $null
            try { $Result = Get-ShodanInternetDBHost -IPAddress '203.0.113.1' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            if ($Thrown) { $Thrown.Exception.Message | Should -Match '404' }
            else { $Result.ip | Should -Be '203.0.113.1' }
        }

        It "Get-ShodanInternetDBHost never sends the API key" {
            Get-ShodanInternetDBHost -IPAddress '8.8.8.8' > $null
            $Debug = Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly
            $Debug.Api | Should -Be 'InternetDB'
            $Debug.Uri | Should -Not -Match 'key='
        }

    }

    Context "Secret handling" {

        It "Never stores the API key in the debug variable" {
            Get-ShodanApiInfo > $null
            Get-ShodanHostCount -Query 'apache' > $null

            $Debug = Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly
            $Debug.Uri | Should -Match 'key=\*{8}'
            (ConvertTo-Json -InputObject $Debug -Depth 5) | Should -Not -Match ([regex]::Escape($ApiKeyPlain))
        }

        It "Never stores the API key in the debug variable of a public function" {
            Get-ShodanHostCount -Query 'apache' > $null
            (ConvertTo-Json -InputObject $global:Get_ShodanHostCount_Parameters -Depth 5) | Should -Not -Match ([regex]::Escape($ApiKeyPlain))
        }

        It "Never writes the API key to the verbose output" {
            $Verbose = Get-ShodanApiInfo -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }

            $Verbose | Should -Not -BeNullOrEmpty
            ($Verbose -join "`n") | Should -Not -Match ([regex]::Escape($ApiKeyPlain))
            ($Verbose -join "`n") | Should -Match 'key=\*{8}'
        }

        It "Test-ShodanAPIKey never writes the API key to the verbose output" {
            $Verbose = Test-ShodanAPIKey -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }
            ($Verbose -join "`n") | Should -Not -Match ([regex]::Escape($ApiKeyPlain))
        }

    }

}
