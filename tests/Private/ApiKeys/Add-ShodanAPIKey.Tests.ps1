<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Add-ShodanAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Add-ShodanAPIKey, Get-ShodanAPIKey, & Remove-ShodanAPIKey functions

.DESCRIPTION
    Pester tests for the Add-ShodanAPIKey, Get-ShodanAPIKey, & Remove-ShodanAPIKey functions

    Only mock credentials are used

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

Describe "Testing the API key functions with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Remove-ShodanAPIKey -WarningAction SilentlyContinue
    }

    Context "[ Add-ShodanAPIKey ] testing function" {

        It "Stores the API key as a SecureString in a global variable" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'

            $Variable = Get-Variable -Name 'ShodanModuleApiKey' -Scope Global
            $Variable.Value | Should -BeOfType [System.Security.SecureString]
        }

        It "Does not store the API key as plain text" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            (Get-Variable -Name 'ShodanModuleApiKey' -Scope Global).Value.ToString() | Should -Not -Match 'test-api-key'
        }

        It "Accepts the API key as the first positional parameter" {
            Add-ShodanAPIKey 'test-api-key'
            Get-ShodanAPIKey -AsPlainText | Should -Be 'test-api-key'
        }

        It "Accepts the API key from the pipeline" {
            'piped-api-key' | Add-ShodanAPIKey
            Get-ShodanAPIKey -AsPlainText | Should -Be 'piped-api-key'
        }

        It "Accepts a SecureString" {
            Add-ShodanAPIKey -ApiKeySecureString (ConvertTo-SecureString 'secure-api-key' -AsPlainText -Force)
            Get-ShodanAPIKey -AsPlainText | Should -Be 'secure-api-key'
        }

        It "Does not accept an empty SecureString parameter" {
            { Add-ShodanAPIKey -ApiKeySecureString $null } | Should -Throw
        }

        It "Prompts for the API key when it is not defined" {
            Mock Read-Host -ModuleName $ModuleName { ConvertTo-SecureString 'prompted-api-key' -AsPlainText -Force }

            Add-ShodanAPIKey

            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly
            Get-ShodanAPIKey -AsPlainText | Should -Be 'prompted-api-key'
        }

        It "Replaces an existing API key" {
            Add-ShodanAPIKey -ApiKey 'first-api-key'
            Add-ShodanAPIKey -ApiKey 'second-api-key'
            Get-ShodanAPIKey -AsPlainText | Should -Be 'second-api-key'
        }

        It "Has the Set-ShodanAPIKey alias" {
            (Get-Alias -Name 'Set-ShodanAPIKey').ResolvedCommand.Name | Should -Be 'Add-ShodanAPIKey'

            Set-ShodanAPIKey -ApiKey 'alias-api-key'
            Get-ShodanAPIKey -AsPlainText | Should -Be 'alias-api-key'
        }

    }

    Context "[ Get-ShodanAPIKey ] testing function" {

        It "Returns a SecureString by default" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Get-ShodanAPIKey | Should -BeOfType [System.Security.SecureString]
        }

        It "Returns plain text with -AsPlainText" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            $Result = Get-ShodanAPIKey -AsPlainText
            $Result | Should -BeOfType [string]
            $Result | Should -Be 'test-api-key'
        }

        It "Warns when the API key is not set" {
            $Result = Get-ShodanAPIKey -WarningVariable ApiKeyWarning -WarningAction SilentlyContinue
            $Result | Should -BeNullOrEmpty
            $ApiKeyWarning | Should -Not -BeNullOrEmpty
        }

    }

    Context "[ Remove-ShodanAPIKey ] testing function" {

        It "Removes the API key" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Remove-ShodanAPIKey
            Get-Variable -Name 'ShodanModuleApiKey' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Does not remove the API key with -WhatIf" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Remove-ShodanAPIKey -WhatIf
            Get-ShodanAPIKey -AsPlainText | Should -Be 'test-api-key'
        }

        It "Warns when there is no API key to remove" {
            Remove-ShodanAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}
