<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: ConvertTo-ShodanQueryString.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the ConvertTo-ShodanQueryString function

.DESCRIPTION
    Pester tests for the ConvertTo-ShodanQueryString function

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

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

BeforeAll {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] empty input" {

        It "Returns an empty string without a filter" {
            ConvertTo-ShodanQueryString | Should -Be ''
        }

        It "Returns an empty string for an empty hashtable" {
            ConvertTo-ShodanQueryString -UriFilter @{} | Should -Be ''
        }

        It "Skips null values" {
            ConvertTo-ShodanQueryString -UriFilter @{ query = 'apache'; page = $null } | Should -Be 'query=apache'
        }

        It "Returns an empty string when every value is null" {
            ConvertTo-ShodanQueryString -UriFilter @{ page = $null; query = $null } | Should -Be ''
        }

        It "Skips empty arrays & arrays that only contain null" {
            ConvertTo-ShodanQueryString -UriFilter @{ facets = @(); ips = @($null); query = 'x' } | Should -Be 'query=x'
        }

    }

    Context "[ $CommandName ] formatting" {

        It "Sorts the keys so the query string is always the same" {
            ConvertTo-ShodanQueryString -UriFilter @{ query = 'x'; facets = 'country'; page = 2; minify = $true } | Should -Be 'facets=country&minify=true&page=2&query=x'
        }

        It "Sorts the keys by ordinal order" {
            ConvertTo-ShodanQueryString -UriFilter @{ b = 1; a = 2; C = 3 } | Should -Be 'C=3&a=2&b=1'
        }

        It "Url encodes keys & values" {
            ConvertTo-ShodanQueryString -UriFilter @{ query = 'apache country:DE&x=y z' } | Should -Be 'query=apache%20country%3ADE%26x%3Dy%20z'
        }

        It "Url encodes non ASCII characters as UTF-8" {
            ConvertTo-ShodanQueryString -UriFilter @{ query = ('Z' + [char]0x00FC + 'rich') } | Should -Be 'query=Z%C3%BCrich'
        }

        It "Does not treat brackets as JSON:API parameters" {
            ConvertTo-ShodanQueryString -UriFilter @{ 'page[number]' = 2 } | Should -Be 'page%5Bnumber%5D=2'
        }

        It "Does not remove AllResults or Raw" {
            ConvertTo-ShodanQueryString -UriFilter @{ AllResults = $true; Raw = $true } | Should -Be 'AllResults=true&Raw=true'
        }

        It "Sends booleans as lowercase true or false" {
            ConvertTo-ShodanQueryString -UriFilter @{ history = $true; minify = $false } | Should -Be 'history=true&minify=false'
        }

        It "Sends switches as lowercase true or false" {
            ConvertTo-ShodanQueryString -UriFilter @{ history = [switch]$true; minify = [switch]$false } | Should -Be 'history=true&minify=false'
        }

        It "Sends numbers using the invariant culture" {
            $SavedCulture = [System.Threading.Thread]::CurrentThread.CurrentCulture
            try {
                [System.Threading.Thread]::CurrentThread.CurrentCulture = [System.Globalization.CultureInfo]::new('de-DE')
                ConvertTo-ShodanQueryString -UriFilter @{ ratio = 1.5; page = 2 } | Should -Be 'page=2&ratio=1.5'
            }
            finally { [System.Threading.Thread]::CurrentThread.CurrentCulture = $SavedCulture }
        }

        It "Converts UTC dates to the ISO 8601 format" {
            $Date = [datetime]::new(2025, 1, 2, 3, 4, 5, [System.DateTimeKind]::Utc)
            ConvertTo-ShodanQueryString -UriFilter @{ since = $Date } | Should -Be 'since=2025-01-02T03%3A04%3A05.000Z'
        }

        It "Converts local dates to UTC" {
            $Date = [datetime]::new(2025, 6, 2, 3, 4, 5, [System.DateTimeKind]::Local)
            $Expected = [System.Uri]::EscapeDataString($Date.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture))
            ConvertTo-ShodanQueryString -UriFilter @{ since = $Date } | Should -Be "since=$Expected"
        }

        It "Sends hashtables as compressed JSON" {
            ConvertTo-ShodanQueryString -UriFilter @{ filters = [ordered]@{ ip = '198.51.100.10' } } | Should -Be 'filters=%7B%22ip%22%3A%22198.51.100.10%22%7D'
        }

        It "Sends objects as compressed JSON" {
            ConvertTo-ShodanQueryString -UriFilter @{ filters = [PSCustomObject]@{ port = 80 } } | Should -Be 'filters=%7B%22port%22%3A80%7D'
        }

    }

    Context "[ $CommandName ] arrays" {

        It "Joins an array with commas" {
            ConvertTo-ShodanQueryString -UriFilter @{ facets = 'country', 'org', 'port' } | Should -Be 'facets=country,org,port'
        }

        It "Joins an array with one item" {
            ConvertTo-ShodanQueryString -UriFilter @{ facets = @('country') } | Should -Be 'facets=country'
        }

        It "Joins a number array" {
            ConvertTo-ShodanQueryString -UriFilter @{ ports = 80, 443 } | Should -Be 'ports=80,443'
        }

        It "Url encodes every array item but not the separators" {
            ConvertTo-ShodanQueryString -UriFilter @{ facets = 'country:5', 'a b' } | Should -Be 'facets=country%3A5,a%20b'
        }

        It "Skips null array items" {
            ConvertTo-ShodanQueryString -UriFilter @{ facets = @('country', $null, 'org') } | Should -Be 'facets=country,org'
        }

        It "Sends boolean array items as lowercase true or false" {
            ConvertTo-ShodanQueryString -UriFilter @{ flags = $true, $false } | Should -Be 'flags=true,false'
        }

        It "Sends a list as a comma separated value" {
            $List = [System.Collections.Generic.List[string]]::new()
            $List.Add('country'); $List.Add('org')
            ConvertTo-ShodanQueryString -UriFilter @{ facets = $List } | Should -Be 'facets=country,org'
        }

    }

    Context "[ $CommandName ] pipeline" {

        It "Accepts the filter from the pipeline" {
            @{ query = 'x'; page = 1 } | ConvertTo-ShodanQueryString | Should -Be 'page=1&query=x'
        }

    }

}
