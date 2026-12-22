<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Export-ShodanModuleSettings.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Export, Get, Import, & Remove module settings functions

.DESCRIPTION
    Pester tests for the Export-ShodanModuleSettings, Get-ShodanModuleSettings, Import-ShodanModuleSettings,
    & Remove-ShodanModuleSettings functions

    Every test uses a path in TestDrive, the configuration of the real user profile is never changed
    The SHODAN_API_KEY, SHODAN_BASE_URI, & SHODAN_INTERNETDB_BASE_URI environment variables are cleared
    for the tests & restored afterwards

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

    $EnvironmentNames = 'SHODAN_API_KEY', 'SHODAN_BASE_URI', 'SHODAN_INTERNETDB_BASE_URI'
    $SavedEnvironment = @{}
    foreach ($Name in $EnvironmentNames) { $SavedEnvironment[$Name] = [Environment]::GetEnvironmentVariable($Name) }

    function Clear-TestEnvironment {
        foreach ($Name in $EnvironmentNames) { [Environment]::SetEnvironmentVariable($Name, $null) }
    }

    function Clear-TestVariable {
        Remove-ShodanAPIKey -WarningAction SilentlyContinue
        Remove-ShodanBaseURI -Api REST -WarningAction SilentlyContinue
        Remove-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue
    }
}

AfterAll {
    foreach ($Name in $EnvironmentNames) { [Environment]::SetEnvironmentVariable($Name, $SavedEnvironment[$Name]) }
    Remove-TestModule -ModuleName $ModuleName
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

Describe "Testing the module settings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeEach {
        Clear-TestEnvironment
        Clear-TestVariable

        $ConfigPath = Join-Path -Path $TestDrive -ChildPath 'Celerium.Shodan'
        $ConfigFile = Join-Path -Path $ConfigPath -ChildPath 'config.psd1'

        Mock ConvertFrom-SecureString -ModuleName $ModuleName { 'ENCRYPTEDVALUE' }
        Mock ConvertTo-SecureString -ModuleName $ModuleName { Microsoft.PowerShell.Security\ConvertTo-SecureString @PesterBoundParameters }
        Mock ConvertTo-SecureString -ModuleName $ModuleName -ParameterFilter { -not $AsPlainText } {
            Microsoft.PowerShell.Security\ConvertTo-SecureString -String 'restored-api-key' -AsPlainText -Force
        }
    }

    AfterEach {
        if (Test-Path -Path $ConfigPath) { Remove-Item -Path $ConfigPath -Recurse -Force }
        Clear-TestEnvironment
    }

    Context "[ Export-ShodanModuleSettings ] testing function" {

        It "Throws when the API key is not set" {
            Add-ShodanBaseURI
            { Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue } | Should -Throw '*ShodanModuleApiKey*'
            Test-Path -Path $ConfigPath | Should -BeFalse
        }

        It "Throws when the REST base uri is not set" {
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            { Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue } | Should -Throw '*ShodanModuleBaseURI*'
            Test-Path -Path $ConfigPath | Should -BeFalse
        }

        It "Exports the configuration file" {
            Add-ShodanBaseURI
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
            $ConfigFile | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-ShodanBaseURI
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
            (Get-Item -Path $ConfigPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Exports both base uris, the encrypted API key, & the JSON depth" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'plain-text-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

            $Config = Import-PowerShellDataFile -Path $ConfigFile
            $Config.ShodanModuleBaseURI             | Should -Be 'https://rest.example.org'
            $Config.ShodanModuleInternetDBBaseURI   | Should -Be 'https://idb.example.org'
            $Config.ShodanModuleApiKey              | Should -Be 'ENCRYPTEDVALUE'
            $Config.ShodanModuleJSONConversionDepth | Should -Be '100'

            Get-Content -Path $ConfigFile -Raw | Should -Not -Match 'plain-text-api-key'
        }

        It "Exports the default InternetDB base uri when it is not set" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

            (Import-PowerShellDataFile -Path $ConfigFile).ShodanModuleInternetDBBaseURI | Should -Be 'https://internetdb.shodan.io'
        }

        It "Escapes single quotes in a base uri" {
            Add-ShodanBaseURI -BaseURI "https://rest.example.org/o'brien"
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

            (Import-PowerShellDataFile -Path $ConfigFile).ShodanModuleBaseURI | Should -Be "https://rest.example.org/o'brien"
        }

        It "Uses a custom configuration file name" {
            Add-ShodanBaseURI
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -ShodanConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue
            Join-Path -Path $ConfigPath -ChildPath 'MyConfig.psd1' | Should -Exist
            $ConfigFile | Should -Not -Exist
        }

    }

    Context "[ Get-ShodanModuleSettings ] testing function" {

        It "Returns nothing when there is no configuration file" {
            Get-ShodanModuleSettings -ShodanConfigPath $ConfigPath | Should -BeNullOrEmpty
        }

        It "Returns the stored configuration" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

            $Result = Get-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            $Result.ShodanModuleBaseURI             | Should -Be 'https://rest.example.org'
            $Result.ShodanModuleInternetDBBaseURI   | Should -Be 'https://idb.example.org'
        }

        It "Opens the configuration file with -OpenConfigFile" {
            Add-ShodanBaseURI
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
            Mock Invoke-Item -ModuleName $ModuleName {}

            Get-ShodanModuleSettings -ShodanConfigPath $ConfigPath -OpenConfigFile
            Should -Invoke Invoke-Item -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Path -eq $ConfigFile }
        }

    }

    Context "[ Import-ShodanModuleSettings ] without a configuration file" {

        It "Sets the user agent & the JSON depth" {
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            $ShodanModuleUserAgent | Should -Match '^Celerium.Shodan/'
            $ShodanModuleJSONConversionDepth | Should -Be 100
        }

        It "Uses the default base uris" {
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            Get-ShodanBaseURI               | Should -Be 'https://api.shodan.io'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://internetdb.shodan.io'
        }

        It "Does not set an API key" {
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            Get-ShodanAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

    Context "[ Import-ShodanModuleSettings ] with a configuration file" {

        It "Imports the exported settings" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

            Clear-TestVariable
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

            Get-ShodanBaseURI               | Should -Be 'https://rest.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://idb.example.org'
            Get-ShodanAPIKey -AsPlainText   | Should -Be 'restored-api-key'
        }

        It "Imports the JSON depth" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path $ConfigFile -Value "@{ ShodanModuleJSONConversionDepth = '50' }"

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            $ShodanModuleJSONConversionDepth | Should -Be 50
        }

        It "Uses the default InternetDB base uri when the file only has the REST base uri" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path $ConfigFile -Value "@{ ShodanModuleBaseURI = 'https://rest.example.org' }"

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            Get-ShodanBaseURI               | Should -Be 'https://rest.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://internetdb.shodan.io'
        }

        It "Uses the default REST base uri when the file only has the InternetDB base uri" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path $ConfigFile -Value "@{ ShodanModuleInternetDBBaseURI = 'https://idb.example.org' }"

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            Get-ShodanBaseURI               | Should -Be 'https://api.shodan.io'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://idb.example.org'
        }

        It "Uses a custom configuration file name" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -ShodanConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue

            Clear-TestVariable
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath -ShodanConfigFile 'MyConfig.psd1'
            Get-ShodanBaseURI | Should -Be 'https://rest.example.org'
        }

        It "Warns instead of failing when the configuration file is corrupt" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path $ConfigFile -Value 'this is not a data file'

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningVariable ImportWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
            Get-ShodanBaseURI | Should -Be 'https://api.shodan.io'
        }

        It "Warns instead of failing when the configuration file has an invalid base uri" {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
            Set-Content -Path $ConfigFile -Value "@{ ShodanModuleBaseURI = 'http://insecure.example.org' }"

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningVariable ImportWarning -WarningAction SilentlyContinue
            $ImportWarning | Should -Not -BeNullOrEmpty
            Get-ShodanBaseURI | Should -Be 'https://api.shodan.io'
        }

    }

    Context "[ Import-ShodanModuleSettings ] environment variables" {

        It "Uses SHODAN_BASE_URI without a configuration file" {
            $env:SHODAN_BASE_URI = 'https://env.example.org/'
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

            Get-ShodanBaseURI               | Should -Be 'https://env.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://internetdb.shodan.io'
        }

        It "Uses SHODAN_INTERNETDB_BASE_URI without a configuration file" {
            $env:SHODAN_INTERNETDB_BASE_URI = 'https://env-idb.example.org/'
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

            Get-ShodanBaseURI               | Should -Be 'https://api.shodan.io'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://env-idb.example.org'
        }

        It "Uses SHODAN_API_KEY without a configuration file" {
            $env:SHODAN_API_KEY = 'env-api-key'
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath
            Get-ShodanAPIKey -AsPlainText | Should -Be 'env-api-key'
        }

        It "Gives the environment variables precedence over the configuration file" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
            Clear-TestVariable

            $env:SHODAN_BASE_URI            = 'https://env.example.org'
            $env:SHODAN_INTERNETDB_BASE_URI = 'https://env-idb.example.org'
            $env:SHODAN_API_KEY             = 'env-api-key'
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

            Get-ShodanBaseURI               | Should -Be 'https://env.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://env-idb.example.org'
            Get-ShodanAPIKey -AsPlainText   | Should -Be 'env-api-key'
        }

        It "Only replaces the values that have an environment variable" {
            Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
            Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
            Clear-TestVariable

            $env:SHODAN_INTERNETDB_BASE_URI = 'https://env-idb.example.org'
            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

            Get-ShodanBaseURI               | Should -Be 'https://rest.example.org'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://env-idb.example.org'
            Get-ShodanAPIKey -AsPlainText   | Should -Be 'restored-api-key'
        }

        It "Warns & keeps the current base uri when [ <Name> ] is not a valid https uri" -ForEach @(
            @{ Name = 'SHODAN_BASE_URI';            Api = 'REST';       Default = 'https://api.shodan.io' }
            @{ Name = 'SHODAN_INTERNETDB_BASE_URI'; Api = 'InternetDB'; Default = 'https://internetdb.shodan.io' }
        ) {
            [Environment]::SetEnvironmentVariable($Name, 'http://insecure.example.org')

            Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningVariable ImportWarning -WarningAction SilentlyContinue

            "$ImportWarning" | Should -Match $Name
            Get-ShodanBaseURI -Api $Api | Should -Be $Default
        }

    }

    Context "[ Remove-ShodanModuleSettings ] testing function" {

        BeforeEach {
            Add-ShodanBaseURI
            Add-ShodanBaseURI -Api InternetDB
            Add-ShodanAPIKey -ApiKey 'test-api-key'
            Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue
        }

        It "Removes the configuration folder but keeps the variables" {
            Remove-ShodanModuleSettings -ShodanConfigPath $ConfigPath > $null

            Test-Path -Path $ConfigPath | Should -BeFalse
            Get-ShodanBaseURI               | Should -Be 'https://api.shodan.io'
            Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://internetdb.shodan.io'
            Get-ShodanAPIKey -AsPlainText   | Should -Be 'test-api-key'
        }

        It "Removes the API key & both base uris with -AndVariables" {
            Remove-ShodanModuleSettings -ShodanConfigPath $ConfigPath -AndVariables > $null

            Test-Path -Path $ConfigPath | Should -BeFalse
            Get-ShodanAPIKey -WarningAction SilentlyContinue            | Should -BeNullOrEmpty
            Get-ShodanBaseURI -WarningAction SilentlyContinue           | Should -BeNullOrEmpty
            Get-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue   | Should -BeNullOrEmpty
        }

        It "Does not remove anything with -WhatIf" {
            Remove-ShodanModuleSettings -ShodanConfigPath $ConfigPath -AndVariables -WhatIf *> $null

            $ConfigFile | Should -Exist
            Get-ShodanAPIKey -AsPlainText   | Should -Be 'test-api-key'
            Get-ShodanBaseURI               | Should -Be 'https://api.shodan.io'
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-ShodanAPIKey -ModuleName $ModuleName { }
            Mock Remove-ShodanBaseURI -ModuleName $ModuleName { }

            Remove-ShodanModuleSettings -ShodanConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-ShodanAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-ShodanBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-ShodanAPIKey -ModuleName $ModuleName { }
            Mock Remove-ShodanBaseURI -ModuleName $ModuleName { }

            Remove-ShodanModuleSettings -ShodanConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-ShodanAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-ShodanBaseURI -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Warns when there is no configuration folder" {
            Remove-ShodanModuleSettings -ShodanConfigPath $ConfigPath > $null
            Remove-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}

Describe "Testing the module settings round trip using the Windows Data Protection API with [ $PesterTestName ]" -Tag @('moduleSettings') -Skip:(-not $IsWindowsPlatform) {

    BeforeEach {
        Clear-TestEnvironment
        Clear-TestVariable
        $ConfigPath = Join-Path -Path $TestDrive -ChildPath 'Celerium.Shodan.DPAPI'
    }

    AfterEach {
        if (Test-Path -Path $ConfigPath) { Remove-Item -Path $ConfigPath -Recurse -Force }
    }

    It "Restores the exported API key & base uris" {
        Add-ShodanBaseURI -BaseURI 'https://rest.example.org'
        Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
        Add-ShodanAPIKey -ApiKey 'dpapi-test-api-key'
        Export-ShodanModuleSettings -ShodanConfigPath $ConfigPath -WarningAction SilentlyContinue

        Get-Content -Path (Join-Path -Path $ConfigPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'dpapi-test-api-key'

        Clear-TestVariable
        Import-ShodanModuleSettings -ShodanConfigPath $ConfigPath

        Get-ShodanAPIKey -AsPlainText   | Should -Be 'dpapi-test-api-key'
        Get-ShodanBaseURI               | Should -Be 'https://rest.example.org'
        Get-ShodanBaseURI -Api InternetDB   | Should -Be 'https://idb.example.org'
    }

}
