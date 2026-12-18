<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-ShodanUriParameter.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Get-ShodanUriParameter function

.DESCRIPTION
    Pester tests for the Get-ShodanUriParameter function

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

    # Behaves like a public function: the bound parameters (including common parameters) are passed in
    function Test-UriParameterCaller {
        [CmdletBinding(SupportsShouldProcess = $true)]
        param (
            [string]$Query,
            [string[]]$Facets,
            [int]$Page,
            [switch]$History,
            [string]$IPAddress
        )
        Get-ShodanUriParameter -BoundParameter $PSBoundParameters -Exclude 'IPAddress'
    }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    Context "[ $CommandName ] testing function" {

        It "Returns a hashtable" {
            Get-ShodanUriParameter -BoundParameter @{ Query = 'apache' } | Should -BeOfType [hashtable]
        }

        It "Returns an empty hashtable when nothing is bound" {
            $Result = Get-ShodanUriParameter -BoundParameter @{}
            $Result | Should -BeOfType [hashtable]
            $Result.Count | Should -Be 0
        }

        It "Lowercases the first letter of the parameter name" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ Query = 'apache'; Facets = 'country'; Page = 2 }
            $Result.Keys | Sort-Object | Should -Be @('facets', 'page', 'query')
            $Result['query'] | Should -Be 'apache'
        }

        It "Keeps the value as is" {
            $Value = [string[]]('country', 'org')
            $Result = Get-ShodanUriParameter -BoundParameter @{ Facets = $Value }
            $Result['facets'] | Should -Be $Value
            $Result['facets'] | Should -BeOfType [string]
        }

        It "Does not change the bound parameters" {
            $Bound = @{ Query = 'apache'; Verbose = $true }
            $null = Get-ShodanUriParameter -BoundParameter $Bound -Exclude 'Query' -NameMap @{ Verbose = 'v' }
            $Bound.Keys | Sort-Object | Should -Be @('Query', 'Verbose')
        }

        It "Removes the common parameter [ <_> ]" -ForEach @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm'
        ) {
            $Result = Get-ShodanUriParameter -BoundParameter @{ Query = 'apache'; $_ = 'x' }
            $Result.Keys | Should -Be @('query')
        }

        It "Removes the excluded parameters" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ Query = 'apache'; IPAddress = '198.51.100.10'; Page = 1 } -Exclude 'IPAddress', 'Page'
            $Result.Keys | Should -Be @('query')
        }

        It "Excludes parameters without matching the case" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ Query = 'apache'; Page = 1 } -Exclude 'query'
            $Result.Keys | Should -Be @('page')
        }

        It "Maps a parameter name to the API name" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ Hostname = 'example.org'; Query = 'apache' } -NameMap @{ Hostname = 'hostnames' }
            $Result.Keys | Sort-Object | Should -Be @('hostnames', 'query')
            $Result['hostnames'] | Should -Be 'example.org'
        }

        It "Does not change the case of a mapped name" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ NotifierId = 'abc' } -NameMap @{ NotifierId = 'notifier_id' }
            $Result.Keys | Should -Be @('notifier_id')
        }

        It "Does not remove AllResults or Raw" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ AllResults = $true; Raw = $true }
            $Result.Keys | Sort-Object | Should -Be @('allResults', 'raw')
        }

        It "Does not convert JSON:API style names" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ 'page[number]' = 2 }
            $Result.Keys | Should -Be @('page[number]')
        }

        It "Keeps switches so that they are sent as true or false" {
            $Result = Get-ShodanUriParameter -BoundParameter @{ History = [switch]$true }
            ConvertTo-ShodanQueryString -UriFilter $Result | Should -Be 'history=true'
        }

        It "Only returns the query parameters of a calling function" {
            $Result = Test-UriParameterCaller -Query 'apache' -Facets 'country', 'org' -Page 2 -History -IPAddress '198.51.100.10' -Verbose -WhatIf 4> $null

            $Result.Keys | Sort-Object | Should -Be @('facets', 'history', 'page', 'query')
            ConvertTo-ShodanQueryString -UriFilter $Result | Should -Be 'facets=country,org&history=true&page=2&query=apache'
        }

        It "Only returns bound parameters of a calling function" {
            $Result = Test-UriParameterCaller -Query 'apache'
            $Result.Keys | Should -Be @('query')
        }

    }

}
