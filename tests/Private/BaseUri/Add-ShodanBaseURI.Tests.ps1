<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-ShodanBaseURI.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-ShodanBaseURI, Get-ShodanBaseURI, & Remove-ShodanBaseURI functions

.DESCRIPTION
    Pester tests for the Add-ShodanBaseURI, Get-ShodanBaseURI, & Remove-ShodanBaseURI functions

    The Shodan REST API & the Shodan InternetDB API have their own base URI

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
}

Describe "Testing the base URI functions with [ $PesterTestName ]" -Tag @('baseUri') {

    BeforeEach {
        Remove-ShodanBaseURI -Api REST -WarningAction SilentlyContinue
        Remove-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue
    }

    Context "[ Add-ShodanBaseURI ] default values" {

        It "Uses the Shodan REST API uri by default" {
            Add-ShodanBaseURI
            Get-ShodanBaseURI | Should -Be 'https://api.shodan.io'
            $ShodanModuleBaseURI | Should -Be 'https://api.shodan.io'
        }

        It "Uses the Shodan InternetDB API uri with -Api InternetDB" {
            Add-ShodanBaseURI -Api InternetDB
            Get-ShodanBaseURI -Api InternetDB | Should -Be 'https://internetdb.shodan.io'
            $ShodanModuleInternetDBBaseURI | Should -Be 'https://internetdb.shodan.io'
        }

        It "Uses the REST API with -Api REST" {
            Add-ShodanBaseURI -Api REST
            Get-ShodanBaseURI -Api REST | Should -Be 'https://api.shodan.io'
        }

        It "Does not change the InternetDB base uri when the REST base uri is set" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Get-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Does not change the REST base uri when the InternetDB base uri is set" {
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Get-ShodanBaseURI -Api REST -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Keeps both base uris separate" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB

            Get-ShodanBaseURI               | Should -Be 'https://rest.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://idb.example.org'
        }

    }

    Context "[ Add-ShodanBaseURI ] input" {

        It "Accepts a custom uri" {
            Add-ShodanBaseURI -BaseURI 'https://myapi.gateway.celerium.org'
            Get-ShodanBaseURI | Should -Be 'https://myapi.gateway.celerium.org'
        }

        It "Accepts the uri as the first positional parameter" {
            Add-ShodanBaseURI 'https://positional.example.org'
            Get-ShodanBaseURI | Should -Be 'https://positional.example.org'
        }

        It "Accepts the uri from the pipeline" {
            'https://piped.example.org' | Add-ShodanBaseURI
            Get-ShodanBaseURI | Should -Be 'https://piped.example.org'
        }

        It "Has the Set-ShodanBaseURI alias" {
            (Get-Alias -Name 'Set-ShodanBaseURI').ResolvedCommand.Name | Should -Be 'Add-ShodanBaseURI'

            Set-ShodanBaseURI -BaseURI 'https://alias.example.org'
            Get-ShodanBaseURI | Should -Be 'https://alias.example.org'
        }

        It "Does not accept an empty uri" {
            { Add-ShodanBaseURI -BaseURI '' } | Should -Throw
        }

        It "Only accepts the REST & InternetDB APIs" {
            { Add-ShodanBaseURI -Api 'Other' } | Should -Throw
        }

    }

    Context "[ Add-ShodanBaseURI ] https only" {

        It "Throws for [ <Uri> ]" -ForEach @(
            @{ Uri = 'http://api.example.org' }
            @{ Uri = 'ftp://api.example.org' }
            @{ Uri = 'api.example.org' }
            @{ Uri = '/api' }
            @{ Uri = 'not a uri' }
        ) {
            { Add-ShodanBaseURI -BaseURI $Uri } | Should -Throw '*not valid*'
            Get-ShodanBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Throws for a bad InternetDB uri" {
            { Add-ShodanBaseURI -BaseURI 'http://idb.example.org' -Api InternetDB } | Should -Throw '*not valid*'
            Get-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Keeps the current base uri when the new one is not valid" {
            Add-ShodanBaseURI -BaseURI 'https://api.example.org'
            { Add-ShodanBaseURI -BaseURI 'http://insecure.example.org' } | Should -Throw
            Get-ShodanBaseURI | Should -Be 'https://api.example.org'
        }

    }

    Context "[ Add-ShodanBaseURI ] normalization" {

        It "Normalizes [ <Uri> ] to [ <Expected> ]" -ForEach @(
            @{ Uri = 'https://api.example.org/';                    Expected = 'https://api.example.org' }
            @{ Uri = 'https://api.example.org///';                  Expected = 'https://api.example.org' }
            @{ Uri = '  https://api.example.org  ';                 Expected = 'https://api.example.org' }
            @{ Uri = 'HTTPS://API.Example.ORG';                     Expected = 'https://api.example.org' }
            @{ Uri = 'https://api.example.org:443';                 Expected = 'https://api.example.org' }
            @{ Uri = 'https://api.example.org:8443/';               Expected = 'https://api.example.org:8443' }
            @{ Uri = 'https://api.example.org?key=abc';             Expected = 'https://api.example.org' }
            @{ Uri = 'https://api.example.org/gateway/?a=1#top';    Expected = 'https://api.example.org/gateway' }
            @{ Uri = 'https://api.example.org/gateway/shodan/';     Expected = 'https://api.example.org/gateway/shodan' }
        ) {
            Add-ShodanBaseURI -BaseURI $Uri
            Get-ShodanBaseURI | Should -Be $Expected
        }

        It "Normalizes an InternetDB uri" {
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org/path/?x=1' -Api InternetDB
            Get-ShodanBaseURI -Api InternetDB | Should -Be 'https://idb.example.org/path'
        }

        It "Replaces the existing value" {
            Add-ShodanBaseURI -BaseURI 'https://first.example.org'
            Add-ShodanBaseURI -BaseURI 'https://second.example.org'
            Get-ShodanBaseURI | Should -Be 'https://second.example.org'
        }

    }

    Context "[ Get-ShodanBaseURI ] testing function" {

        It "Warns when the REST base uri is not set" {
            $Result = Get-ShodanBaseURI -WarningVariable BaseUriWarning -WarningAction SilentlyContinue
            $Result | Should -BeNullOrEmpty
            "$BaseUriWarning" | Should -Match 'REST'
            "$BaseUriWarning" | Should -Match 'Add-ShodanBaseURI'
        }

        It "Warns when the InternetDB base uri is not set" {
            $Result = Get-ShodanBaseURI -Api InternetDB -WarningVariable BaseUriWarning -WarningAction SilentlyContinue
            $Result | Should -BeNullOrEmpty
            "$BaseUriWarning" | Should -Match 'InternetDB'
            "$BaseUriWarning" | Should -Match 'Add-ShodanBaseURI -Api InternetDB'
        }

    }

    Context "[ Remove-ShodanBaseURI ] testing function" {

        BeforeEach {
            Add-ShodanBaseURI
            Add-ShodanBaseURI -Api InternetDB
        }

        It "Removes only the REST base uri by default" {
            Remove-ShodanBaseURI
            Get-ShodanBaseURI -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-ShodanBaseURI -Api InternetDB | Should -Be 'https://internetdb.shodan.io'
        }

        It "Removes only the InternetDB base uri with -Api InternetDB" {
            Remove-ShodanBaseURI -Api InternetDB
            Get-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            Get-ShodanBaseURI | Should -Be 'https://api.shodan.io'
        }

        It "Does not remove the base uri with -WhatIf" {
            Remove-ShodanBaseURI -WhatIf
            Remove-ShodanBaseURI -Api InternetDB -WhatIf
            Get-ShodanBaseURI | Should -Be 'https://api.shodan.io'
            Get-ShodanBaseURI -Api InternetDB | Should -Be 'https://internetdb.shodan.io'
        }

        It "Warns when there is no base uri to remove" {
            Remove-ShodanBaseURI -Api InternetDB
            Remove-ShodanBaseURI -Api InternetDB -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}
