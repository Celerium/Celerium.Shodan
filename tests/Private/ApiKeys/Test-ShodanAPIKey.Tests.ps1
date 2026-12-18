<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Test-ShodanAPIKey.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Test-ShodanAPIKey function

.DESCRIPTION
    Pester tests for the Test-ShodanAPIKey function

    No real API calls are made, Invoke-WebRequest is mocked in every test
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
    Add-FakeHttpException

    $ApiKey = 'test-api-key'

    # Safety net so that a test without its own mock can never make a real request
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }
}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiKeys') {

    BeforeEach {
        Add-ShodanBaseURI -BaseURI 'https://api.example.org'
        Add-ShodanAPIKey -ApiKey $ApiKey
    }

    Context "[ $CommandName ] prerequisites" {

        It "Writes an error when the API key is not set" {
            Remove-ShodanAPIKey -WarningAction SilentlyContinue
            Test-ShodanAPIKey -ErrorVariable TestError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Writes an error when the base uri is not set" {
            Remove-ShodanBaseURI -WarningAction SilentlyContinue
            Test-ShodanAPIKey -ErrorVariable TestError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not allow an empty base uri" {
            { Test-ShodanAPIKey -BaseUri '' } | Should -Throw
        }

    }

    Context "[ $CommandName ] successful request" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }
        }

        It "Makes a single GET request to the /api-info endpoint with the key query parameter" {
            Test-ShodanAPIKey > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri.OriginalString -eq 'https://api.example.org/api-info?key=test-api-key' -and $UserAgent -match '^Celerium.Shodan/'
            }
        }

        It "Returns the status code with a redacted uri" {
            $Result = Test-ShodanAPIKey

            $Result.StatusCode          | Should -Be 200
            $Result.StatusDescription   | Should -Be 'OK'
            $Result.URI                 | Should -Be 'https://api.example.org/api-info?key=********'
        }

        It "Does not return the API key" {
            $Result = Test-ShodanAPIKey
            ($Result | ConvertTo-Json -Compress) | Should -Not -Match $ApiKey
        }

        It "Does not send an authentication header" {
            Test-ShodanAPIKey > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { -not $PesterBoundParameters.ContainsKey('Headers') }
        }

        It "Calls Invoke-WebRequest with -Verbose:`$false & -Debug:`$false" {
            Test-ShodanAPIKey -Verbose 4> $null > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $PesterBoundParameters.ContainsKey('Verbose') -and -not $PesterBoundParameters['Verbose'] -and
                $PesterBoundParameters.ContainsKey('Debug') -and -not $PesterBoundParameters['Debug']
            }
        }

        It "Never writes the API key to the verbose stream" {
            $VerboseText = Test-ShodanAPIKey -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }

            $VerboseText | Should -Not -BeNullOrEmpty
            ($VerboseText -join "`n") | Should -Not -Match $ApiKey
            ($VerboseText -join "`n") | Should -Match 'key=\*{8}'
        }

        It "Allows a custom base uri" {
            $Result = Test-ShodanAPIKey -BaseUri 'https://custom.example.org/'

            $Result.URI | Should -Be 'https://custom.example.org/api-info?key=********'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://custom.example.org/api-info?key=test-api-key' }
        }

        It "Url encodes the API key" {
            Add-ShodanAPIKey -ApiKey 'a+b/c=d'
            Test-ShodanAPIKey > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://api.example.org/api-info?key=a%2Bb%2Fc%3Dd' }
        }

    }

    Context "[ $CommandName ] failed request" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('Response status code does not indicate success: 401 (Unauthorized) for https://api.example.org/api-info?key=test-api-key')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw $Ex
            }
        }

        It "Returns the status code when the API key is not accepted" {
            $Result = Test-ShodanAPIKey

            $Result.StatusCode          | Should -Be 401
            $Result.StatusDescription   | Should -Be 'Unauthorized'
            $Result.Method              | Should -Be 'GET'
            $Result.URI                 | Should -Be 'https://api.example.org/api-info?key=********'
        }

        It "Does not return the API key" {
            $Result = Test-ShodanAPIKey

            $Result.Message | Should -Not -Match $ApiKey
            ($Result | ConvertTo-Json -Compress) | Should -Not -Match $ApiKey
        }

        It "Never writes the API key to the verbose stream" {
            $VerboseText = Test-ShodanAPIKey -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }
            ($VerboseText -join "`n") | Should -Not -Match $ApiKey
        }

        It "Does not throw" {
            { Test-ShodanAPIKey } | Should -Not -Throw
        }

        It "Does not retry the request" {
            Test-ShodanAPIKey > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Removes the original error with the request url from `$Error" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw [System.Management.Automation.ErrorRecord]::new($Ex, 'WebCmdletWebResponseException', 'InvalidOperation', [uri]'https://api.example.org/api-info?key=test-api-key')
            }
            $global:Error.Clear()

            $Result = Test-ShodanAPIKey

            $Result.StatusCode | Should -Be 401
            $ErrorText = @($global:Error | ForEach-Object { "$($_.TargetObject) | $($_.Exception.Message) | $($_.CategoryInfo.TargetName)" }) -join "`n"
            $ErrorText | Should -Not -Match $ApiKey
            @($global:Error | Where-Object { $_.Exception -is [FakeHttpException] }).Count | Should -Be 0
        }

    }

    Context "[ $CommandName ] key redaction in the message" {

        It "Redacts the [ <Name> ] key in the message" -ForEach @(
            @{ Name = 'plain text';      Key = 'a+b/c=d';  Text = 'failed for a+b/c=d' }
            @{ Name = 'url encoded';     Key = 'a+b/c=d';  Text = 'failed for a%2Bb%2Fc%3Dd' }
            @{ Name = 'key= parameter';  Key = 'a+b/c=d';  Text = 'failed for https://api.example.org/api-info?minify=true&key=another-key&page=1' }
            @{ Name = 'KEY= parameter';  Key = 'test-api-key'; Text = 'failed for https://api.example.org/api-info?KEY=another-key' }
        ) {
            Add-ShodanAPIKey -ApiKey $Key
            $ErrorText = $Text
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new($ErrorText)
                $Ex.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
                throw $Ex
            }

            $Result = Test-ShodanAPIKey

            $Result.StatusCode | Should -Be 401
            $Result.Message | Should -Match 'failed for'
            $Result.Message | Should -Match '\*{8}'
            $Result.Message | Should -Not -Match ([regex]::Escape($Key))
            $Result.Message | Should -Not -Match ([regex]::Escape([System.Uri]::EscapeDataString($Key)))
            $Result.Message | Should -Not -Match 'another-key'
        }

        It "Keeps the rest of a url when the key parameter is in the middle" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('failed https://api.example.org/api-info?a=1&key=secret-value&b=2 done')
                $Ex.Response = [PSCustomObject]@{ StatusCode = 400; StatusDescription = 'Bad Request'; ReasonPhrase = 'Bad Request' }
                throw $Ex
            }

            (Test-ShodanAPIKey).Message | Should -Be 'failed https://api.example.org/api-info?a=1&key=********&b=2 done'
        }

    }

}
