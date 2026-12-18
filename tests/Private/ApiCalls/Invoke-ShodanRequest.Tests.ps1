<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ShodanRequest.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for the Invoke-ShodanRequest function

.DESCRIPTION
    Pester tests for the Invoke-ShodanRequest function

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

    function Set-TestConnection {
        Add-ShodanBaseURI -BaseURI 'https://api.example.org'
        Add-ShodanBaseURI -BaseURI 'https://idb.example.org' -Api InternetDB
        Add-ShodanAPIKey -ApiKey $ApiKey
    }

    function New-FakeResponse {
        param ([string]$Content, [string]$ContentType = 'application/json')
        [PSCustomObject]@{
            StatusCode          = 200
            Headers             = @{ 'Content-Type' = $ContentType }
            RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
        }
    }

    function New-FakeError {
        # Creates the error record Invoke-WebRequest writes, StatusCode $null is an error without a response (no network)
        param ([object]$StatusCode, [string]$Message = 'The remote server returned an error', [string]$Body, $Headers = @{}, $TargetObject = $null)
        $Ex = [FakeHttpException]::new($Message)
        if ($null -ne $StatusCode) { $Ex.Response = [PSCustomObject]@{ StatusCode = $StatusCode; Headers = $Headers } }
        $Record = [System.Management.Automation.ErrorRecord]::new($Ex, 'WebCmdletWebResponseException', 'InvalidOperation', $TargetObject)
        if ($Body) { $Record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($Body) }
        return $Record
    }

    function ConvertFrom-Body {
        param ($Body)
        if ($Body -is [byte[]]) { return [System.Text.Encoding]::UTF8.GetString($Body) }
        return "$Body"
    }

    Set-TestConnection

    Mock Start-Sleep -ModuleName $ModuleName {}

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

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('apiCalls') {

    BeforeEach {
        Set-TestConnection
        Remove-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -Force -ErrorAction SilentlyContinue
    }

    Context "[ $CommandName ] parameters & prerequisites" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{}' }
        }

        It "Only allows the GET, POST, PUT, & DELETE methods" {
            $Attribute = (Get-Command Invoke-ShodanRequest).Parameters['Method'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('GET', 'POST', 'PUT', 'DELETE')
        }

        It "Only allows the REST & InternetDB APIs" {
            $Attribute = (Get-Command Invoke-ShodanRequest).Parameters['Api'].Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] }
            $Attribute.ValidValues | Should -Be @('REST', 'InternetDB')
        }

        It "Does not have JSON:API, paging, or raw response parameters" {
            $Parameters = (Get-Command Invoke-ShodanRequest).Parameters.Keys
            $Parameters | Should -Not -Contain 'AllResults'
            $Parameters | Should -Not -Contain 'Raw'
            $Parameters | Should -Not -Contain 'Headers'
            $Parameters | Should -Not -Contain 'Data'
        }

        It "Throws when the REST API key is not set" {
            Remove-ShodanAPIKey
            { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } | Should -Throw '*Add-ShodanAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Throws when the REST base uri is not set" {
            Remove-ShodanBaseURI
            { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } | Should -Throw '*Add-ShodanBaseURI*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Throws when the InternetDB base uri is not set" {
            Remove-ShodanBaseURI -Api InternetDB
            { Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB -WarningAction SilentlyContinue } | Should -Throw '*InternetDB*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not need an API key for the InternetDB API" {
            Remove-ShodanAPIKey
            { Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB -WarningAction SilentlyContinue } | Should -Not -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Does not need the REST base uri for the InternetDB API" {
            Remove-ShodanBaseURI
            { Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB -WarningAction SilentlyContinue } | Should -Not -Throw
        }

    }

    Context "[ $CommandName ] REST request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{}' }
        }

        It "Sends a GET request with only the key query parameter" {
            Invoke-ShodanRequest -ResourceURI '/api-info' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri.OriginalString -eq 'https://api.example.org/api-info?key=test-api-key' -and $UserAgent -match '^Celerium.Shodan/'
            }
        }

        It "Adds the key as the last query parameter after the sorted parameters" {
            Invoke-ShodanRequest -ResourceURI '/shodan/host/search' -UriFilter @{ query = 'apache country:DE'; page = 2; facets = 'country', 'org'; minify = $true } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri.OriginalString -eq 'https://api.example.org/shodan/host/search?facets=country,org&minify=true&page=2&query=apache%20country%3ADE&key=test-api-key'
            }
        }

        It "Url encodes the API key" {
            Add-ShodanAPIKey -ApiKey 'a+b/c=d'
            Invoke-ShodanRequest -ResourceURI '/api-info' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://api.example.org/api-info?key=a%2Bb%2Fc%3Dd' }
        }

        It "Ignores a key entry in the uri filter" -ForEach @(
            @{ KeyName = 'key' }
            @{ KeyName = 'KEY' }
        ) {
            Invoke-ShodanRequest -ResourceURI '/api-info' -UriFilter @{ $KeyName = 'attacker-key'; query = 'x' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri.OriginalString -eq 'https://api.example.org/api-info?query=x&key=test-api-key'
            }
        }

        It "Adds a missing leading slash to the resource uri" {
            Invoke-ShodanRequest -ResourceURI 'api-info' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://api.example.org/api-info?key=test-api-key' }
        }

        It "Keeps the path of a base uri" {
            Add-ShodanBaseURI -BaseURI 'https://gateway.example.org/shodan/'
            Invoke-ShodanRequest -ResourceURI '/api-info' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri.OriginalString -eq 'https://gateway.example.org/shodan/api-info?key=test-api-key' }
        }

        It "Does not send an authentication header" {
            Invoke-ShodanRequest -ResourceURI '/api-info' > $null
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { -not $PesterBoundParameters.ContainsKey('Headers') }
        }

        It "Calls Invoke-WebRequest with -Verbose:`$false & -Debug:`$false" {
            Invoke-ShodanRequest -ResourceURI '/api-info' -Verbose 4> $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $PesterBoundParameters.ContainsKey('Verbose') -and -not $PesterBoundParameters['Verbose'] -and
                $PesterBoundParameters.ContainsKey('Debug') -and -not $PesterBoundParameters['Debug']
            }
        }

        It "Never writes the API key to the verbose stream" {
            $VerboseText = Invoke-ShodanRequest -ResourceURI '/api-info' -UriFilter @{ query = 'x' } -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }

            $VerboseText | Should -Not -BeNullOrEmpty
            ($VerboseText -join "`n") | Should -Not -Match $ApiKey
            ($VerboseText -join "`n") | Should -Match 'key=\*{8}'
        }

        It "Stores a redacted request in the debug variable" {
            Invoke-ShodanRequest -ResourceURI '/shodan/host/count' -UriFilter @{ query = 'apache' } > $null

            $DebugValue = Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Uri     | Should -Be 'https://api.example.org/shodan/host/count?query=apache&key=********'
            $DebugValue.Method  | Should -Be 'GET'
            $DebugValue.Api     | Should -Be 'REST'
            ($DebugValue.Values | ForEach-Object { "$_" }) -join ' ' | Should -Not -Match $ApiKey
        }

        It "Stores a redacted request in the debug variable when the key is the only parameter" {
            Invoke-ShodanRequest -ResourceURI '/api-info' > $null
            (Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly).Uri | Should -Be 'https://api.example.org/api-info?key=********'
        }

    }

    Context "[ $CommandName ] InternetDB request building" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{}' }
        }

        It "Sends a GET request to the InternetDB base uri without the API key" {
            Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Uri.OriginalString -eq 'https://idb.example.org/198.51.100.10'
            }
        }

        It "Never sends the key query parameter" {
            Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -UriFilter @{ key = 'attacker-key'; other = 'x' } -Api InternetDB > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri.OriginalString -eq 'https://idb.example.org/198.51.100.10?other=x'
            }
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly -ParameterFilter { $Uri.OriginalString -match 'key=' }
        }

        It "Does not store a key in the debug variable" {
            Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB > $null

            $DebugValue = Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Uri | Should -Be 'https://idb.example.org/198.51.100.10'
            $DebugValue.Api | Should -Be 'InternetDB'
        }

    }

    Context "[ $CommandName ] request body" {

        BeforeEach {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"ok":true}' }
        }

        It "Sends a [ <HttpMethod> ] hashtable body as JSON in UTF-8 bytes" -ForEach @(
            @{ HttpMethod = 'POST' }
            @{ HttpMethod = 'PUT' }
            @{ HttpMethod = 'DELETE' }
        ) {
            Invoke-ShodanRequest -Method $HttpMethod -ResourceURI '/shodan/alert' -Body @{ name = 'test' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $Body -is [byte[]] -and (ConvertFrom-Body $Body) -eq '{"name":"test"}' -and $ContentType -eq 'application/json' -and
                $Uri.OriginalString -eq 'https://api.example.org/shodan/alert?key=test-api-key'
            }
        }

        It "Keeps the order & the nesting of an ordered body" {
            $RequestBody = [ordered]@{ name = 'Alert'; filters = [ordered]@{ ip = @('198.51.100.10', '198.51.100.0/24') }; expires = 3600 }
            Invoke-ShodanRequest -Method POST -ResourceURI '/shodan/alert' -Body $RequestBody > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertFrom-Body $Body) -eq '{"name":"Alert","filters":{"ip":["198.51.100.10","198.51.100.0/24"]},"expires":3600}'
            }
        }

        It "Sends non ASCII characters as UTF-8" {
            Invoke-ShodanRequest -Method POST -ResourceURI '/shodan/alert' -Body @{ name = ('Caf' + [char]0x00E9) } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Body -is [byte[]] -and (ConvertFrom-Body $Body) -eq ('{"name":"Caf' + [char]0x00E9 + '"}')
            }
        }

        It "Sends a JSON string body as is" {
            Invoke-ShodanRequest -Method POST -ResourceURI '/shodan/alert' -Body '{"filters":{"ip":["198.51.100.10"]}}' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertFrom-Body $Body) -eq '{"filters":{"ip":["198.51.100.10"]}}' -and $ContentType -eq 'application/json'
            }
        }

        It "Sends a form body url encoded" {
            Invoke-ShodanRequest -Method POST -ResourceURI '/notifier' -BodyType Form -Body @{ to = 'user@example.com'; provider = 'email'; description = 'a b&c' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertFrom-Body $Body) -eq 'description=a%20b%26c&provider=email&to=user%40example.com' -and $ContentType -eq 'application/x-www-form-urlencoded'
            }
        }

        It "Sends form body arrays comma separated" {
            Invoke-ShodanRequest -Method POST -ResourceURI '/shodan/scan' -BodyType Form -Body @{ ips = '198.51.100.10', '198.51.100.0/24' } > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertFrom-Body $Body) -eq 'ips=198.51.100.10,198.51.100.0%2F24' -and $ContentType -eq 'application/x-www-form-urlencoded'
            }
        }

        It "Sends a form string body as is" {
            Invoke-ShodanRequest -Method PUT -ResourceURI '/notifier/abc' -BodyType Form -Body 'to=a%40b.com' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertFrom-Body $Body) -eq 'to=a%40b.com' -and $ContentType -eq 'application/x-www-form-urlencoded'
            }
        }

        It "Throws when a form body is not a hashtable or a string" {
            { Invoke-ShodanRequest -Method POST -ResourceURI '/notifier' -BodyType Form -Body 5 } | Should -Throw '*form body*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Sends an empty byte body for a [ <HttpMethod> ] request without a body" -ForEach @(
            @{ HttpMethod = 'POST' }
            @{ HttpMethod = 'PUT' }
        ) {
            Invoke-ShodanRequest -Method $HttpMethod -ResourceURI '/shodan/alert/abc/trigger/malware' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $PesterBoundParameters.ContainsKey('Body') -and $Body -is [byte[]] -and $Body.Length -eq 0 -and
                -not $PesterBoundParameters.ContainsKey('ContentType')
            }
        }

        It "Does not send a body for a [ <HttpMethod> ] request without a body" -ForEach @(
            @{ HttpMethod = 'GET' }
            @{ HttpMethod = 'DELETE' }
        ) {
            Invoke-ShodanRequest -Method $HttpMethod -ResourceURI '/shodan/alert/abc' > $null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and -not $PesterBoundParameters.ContainsKey('Body') -and -not $PesterBoundParameters.ContainsKey('ContentType')
            }
        }

        It "Stores the body without the API key in the debug variable" {
            Invoke-ShodanRequest -Method POST -ResourceURI '/shodan/alert' -Body @{ name = 'test' } > $null

            $DebugValue = Get-Variable -Name 'Invoke_ShodanRequest_Parameters' -Scope Global -ValueOnly
            $DebugValue.Method      | Should -Be 'POST'
            $DebugValue.Body        | Should -Be '{"name":"test"}'
            $DebugValue.ContentType | Should -Be 'application/json'
            $DebugValue.Uri         | Should -Be 'https://api.example.org/shodan/alert?key=********'
        }

    }

    Context "[ $CommandName ] response handling" {

        It "Returns a parsed JSON object" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"ip_str":"198.51.100.10","ports":[80,443],"data":[{"port":80}]}' }

            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/host/198.51.100.10'
            $Result.ip_str      | Should -Be '198.51.100.10'
            @($Result.ports)    | Should -Be @(80, 443)
            $Result.data[0].port| Should -Be 80
        }

        It "Returns the response as is without unwrapping a property" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"matches":[{"ip_str":"198.51.100.10"}],"total":1}' }

            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/host/search' -UriFilter @{ query = 'x' }
            $Result.total               | Should -Be 1
            $Result.matches[0].ip_str   | Should -Be '198.51.100.10'
        }

        It "Returns nothing for a JSON array with no items" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[]' }
            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/scans'
            @($Result).Count | Should -Be 0
        }

        It "Returns the item of a JSON array with one item" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[{"id":"abc"}]' }
            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/alert/info'
            @($Result).Count    | Should -Be 1
            $Result[0].id       | Should -Be 'abc'
        }

        It "Returns the number of a JSON array with one number" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[80]' }
            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/ports'
            @($Result).Count    | Should -Be 1
            $Result[0]          | Should -Be 80
        }

        It "Returns every item of a JSON array with many items" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '[21,22,80]' }
            $Result = Invoke-ShodanRequest -ResourceURI '/shodan/ports'
            @($Result).Count | Should -Be 3
            @($Result) | Should -Be @(21, 22, 80)
        }

        It "Returns a JSON array that does not have a json content type" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '["http","ftp"]' -ContentType 'text/html' }
            @(Invoke-ShodanRequest -ResourceURI '/shodan/protocols') | Should -Be @('http', 'ftp')
        }

        It "Returns a plain text response as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content 'OK' -ContentType 'text/plain' }
            $Result = Invoke-ShodanRequest -ResourceURI '/example'
            $Result | Should -BeOfType [string]
            $Result | Should -Be 'OK'
        }

        It "Returns a JSON string response as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '"203.0.113.7"' -ContentType 'application/json' }
            $Result = Invoke-ShodanRequest -ResourceURI '/tools/myip'
            $Result | Should -BeOfType [string]
            $Result | Should -Be '203.0.113.7'
        }

        It "Returns an empty object for an empty response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '' }
            $Result = Invoke-ShodanRequest -Method DELETE -ResourceURI '/shodan/alert/abc'
            $Result | Should -BeOfType [System.Management.Automation.PSCustomObject]
            @($Result.PSObject.Properties).Count | Should -Be 0
        }

        It "Decodes non ASCII characters as UTF-8" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content ('{"city":"Z' + [char]0x00FC + 'rich"}') -ContentType 'application/json' }
            (Invoke-ShodanRequest -ResourceURI '/shodan/host/198.51.100.10').city | Should -Be ('Z' + [char]0x00FC + 'rich')
        }

        It "Returns the response of an InternetDB request" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeResponse -Content '{"ip":"198.51.100.10","ports":[80],"cpes":[],"hostnames":[],"tags":[],"vulns":[]}' }
            $Result = Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB
            $Result.ip | Should -Be '198.51.100.10'
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Does not retry a [ <Status> ] response" -ForEach @(
            @{ Status = 400; Message = '*400*' }
            @{ Status = 401; Message = '*401*Unauthorized*' }
            @{ Status = 403; Message = '*403*Forbidden*' }
            @{ Status = 404; Message = '*404*Not found*' }
            @{ Status = 422; Message = '*422*' }
            @{ Status = 500; Message = '*500*' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode $Status) }
            { Invoke-ShodanRequest -ResourceURI '/shodan/host/198.51.100.10' -WarningAction SilentlyContinue } | Should -Throw $Message
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Includes the REST API error in the [ <Status> ] message" -ForEach @(
            @{ Status = 401; ApiError = 'Invalid API key' }
            @{ Status = 403; ApiError = 'Access denied (403 Forbidden)' }
            @{ Status = 404; ApiError = 'No information available for that IP.' }
            @{ Status = 400; ApiError = 'Invalid IP' }
            @{ Status = 500; ApiError = 'Internal error' }
        ) {
            $ErrorBody = @{ error = $ApiError } | ConvertTo-Json -Compress
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode $Status -Body $ErrorBody) }
            { Invoke-ShodanRequest -ResourceURI '/shodan/host/198.51.100.10' -WarningAction SilentlyContinue } | Should -Throw "*$ApiError*"
        }

        It "Includes the InternetDB detail string in the message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 404 -Body '{"detail":"No information available"}') }
            { Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB -WarningAction SilentlyContinue } | Should -Throw '*404*No information available*'
        }

        It "Includes the InternetDB validation messages in the message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                throw (New-FakeError -StatusCode 422 -Body '{"detail":[{"loc":["path","ip"],"msg":"value is not a valid IPv4 address","type":"value_error"},{"loc":["path","ip"],"msg":"second problem","type":"value_error"}]}')
            }
            { Invoke-ShodanRequest -ResourceURI '/abc' -Api InternetDB -WarningAction SilentlyContinue } | Should -Throw '*422*value is not a valid IPv4 address*path.ip*second problem*'
        }

        It "Uses the exception message when the API does not return an error body" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 400 -Message 'Bad request from server') }
            { Invoke-ShodanRequest -ResourceURI '/x' -WarningAction SilentlyContinue } | Should -Throw '*Bad request from server*'
        }

        It "Reads the error from the response stream when the error details are empty" {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $Ex = [FakeHttpException]::new('The remote server returned an error: (403) Forbidden.')
                $Response = [PSCustomObject]@{ StatusCode = 403; Headers = @{} }
                $Response | Add-Member -MemberType ScriptMethod -Name GetResponseStream -Value {
                    [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes('{"error":"Requires membership or higher to access"}'))
                }
                $Ex.Response = $Response
                throw [System.Management.Automation.ErrorRecord]::new($Ex, 'WebCmdletWebResponseException', 'InvalidOperation', $null)
            }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/org' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Match '403'
            $Thrown.Exception.Message | Should -Match 'Requires membership or higher to access'
            $Thrown.Exception.Message | Should -Not -Match 'remote server returned'
        }

        It "Removes the original error with the request url from `$Error" -ForEach @(
            @{ Status = 401 }
            @{ Status = 503 }
            @{ Status = $null }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                throw (New-FakeError -StatusCode $Status -Message 'failed' -TargetObject ([uri]'https://api.example.org/api-info?key=test-api-key'))
            }
            $global:Error.Clear()

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown | Should -Not -BeNullOrEmpty
            $ErrorText = @($global:Error | ForEach-Object { "$($_.TargetObject) | $($_.Exception.Message) | $($_.FullyQualifiedErrorId) | $($_.CategoryInfo.TargetName)" }) -join "`n"
            $ErrorText | Should -Not -Match $ApiKey
            @($global:Error | Where-Object { $_.Exception -is [FakeHttpException] }).Count | Should -Be 0
        }

        It "Would leave the key in `$Error if the original error was not removed (the check above can fail)" {
            $global:Error.Clear()
            try { throw (New-FakeError -StatusCode 401 -Message 'failed' -TargetObject ([uri]'https://api.example.org/api-info?key=test-api-key')) } catch { $null = $_ }

            (@($global:Error | ForEach-Object { "$($_.TargetObject)" }) -join "`n") | Should -Match $ApiKey
            $global:Error.Clear()
        }

        It "Includes the resource uri without the query string in the message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 404 -Body '{"error":"Not found"}') }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/shodan/host/198.51.100.10' -UriFilter @{ minify = $true } -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Match ([regex]::Escape('[ /shodan/host/198.51.100.10 ]') + '$')
        }

        It "Never includes the API key when the [ <Name> ] echoes it" -ForEach @(
            @{ Name = 'exception message'; ErrMessage = 'Response status code does not indicate success: 401 for https://api.example.org/api-info?key=test-api-key'; ErrBody = $null }
            @{ Name = 'error body';        ErrMessage = 'failed'; ErrBody = '{"error":"Invalid key at https://api.example.org/api-info?minify=true&key=test-api-key&page=1"}' }
            @{ Name = 'raw error body';    ErrMessage = 'failed'; ErrBody = 'GET /api-info?key=test-api-key HTTP/1.1' }
            @{ Name = 'error text';        ErrMessage = 'failed'; ErrBody = '{"error":"The key test-api-key is not valid"}' }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 401 -Message $ErrMessage -Body $ErrBody) }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown | Should -Not -BeNullOrEmpty
            $Thrown.Exception.Message | Should -Not -Match $ApiKey
            $Thrown.Exception.Message | Should -Match '401'
        }

        It "Redacts the key query parameter in an echoed url" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 401 -Message 'error for https://api.example.org/api-info?key=test-api-key') }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Match 'api-info\?key=\*{8}'
        }

        It "Never includes a url encoded API key in a message" {
            Add-ShodanAPIKey -ApiKey 'a+b/c=d'
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 400 -Message 'bad value a%2Bb%2Fc%3Dd and a+b/c=d') }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Not -Match ([regex]::Escape('a%2Bb%2Fc%3Dd'))
            $Thrown.Exception.Message | Should -Not -Match ([regex]::Escape('a+b/c=d'))
            $Thrown.Exception.Message | Should -Match 'bad value'
        }

        It "Never includes the API key in the retry messages" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 503 -Message 'unavailable https://api.example.org/api-info?key=test-api-key') }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningVariable Warnings -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Not -Match $ApiKey
            @($Warnings).Count | Should -BeGreaterThan 0
            ($Warnings | ForEach-Object { "$_" }) -join ' ' | Should -Not -Match $ApiKey
        }

        It "Redacts an echoed key query parameter in an InternetDB message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 422 -Body '{"detail":"see https://idb.example.org/abc?key=test-api-key"}') }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/abc' -Api InternetDB -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Not -Match $ApiKey
            $Thrown.Exception.Message | Should -Match 'key=\*{8}'
        }

        It "Removes HTML from an error page" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 400 -Body "<html>`n<head><title>400 Bad Request</title></head>`n<body><center><h1>400 Bad Request</h1></center></body>`n</html>") }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Not -Match '[<>]'
            $Thrown.Exception.Message | Should -Match '400 Bad Request 400 Bad Request'
        }

        It "Shortens a long error message" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 400 -Body ('x' * 800)) }

            $Thrown = $null
            try { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } catch { $Thrown = $_ }

            $Thrown.Exception.Message | Should -Match 'x{500}\.\.\.'
            $Thrown.Exception.Message | Should -Not -Match 'x{501}'
        }

    }

    Context "[ $CommandName ] retries" {

        It "Retries a GET request on a [ <Status> ] response & then succeeds" -ForEach 429, 502, 503, 504 {
            $State = @{ Attempt = 0 }
            $Status = $_
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode $Status) }
                New-FakeResponse -Content '{"id":"5"}'
            }

            (Invoke-ShodanRequest -ResourceURI '/shodan/alert/5/info' -WarningAction SilentlyContinue).id | Should -Be '5'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Retries a GET request without a response status" {
            $State = @{ Attempt = 0 }
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 3) { throw (New-FakeError -StatusCode $null -Message 'Unable to connect to the remote server') }
                New-FakeResponse -Content '{"id":"5"}'
            }

            (Invoke-ShodanRequest -ResourceURI '/shodan/alert/5/info' -WarningAction SilentlyContinue).id | Should -Be '5'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Retries an InternetDB GET request" {
            $State = @{ Attempt = 0 }
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode 503) }
                New-FakeResponse -Content '{"ip":"198.51.100.10"}'
            }

            (Invoke-ShodanRequest -ResourceURI '/198.51.100.10' -Api InternetDB -WarningAction SilentlyContinue).ip | Should -Be '198.51.100.10'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Stops after 3 attempts" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode 503 -Body '{"error":"Service unavailable"}') }

            { Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*3/3*503*Service unavailable*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Honors the Retry-After header" {
            $State = @{ Attempt = 0 }
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode 429 -Headers @{ 'Retry-After' = '7' }) }
                New-FakeResponse -Content '{}'
            }

            Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It "Honors the Retry-After header of an HTTP response" {
            Add-Type -AssemblyName System.Net.Http -ErrorAction SilentlyContinue
            $Message = [System.Net.Http.HttpResponseMessage]::new()
            $Message.Headers.RetryAfter = [System.Net.Http.Headers.RetryConditionHeaderValue]::new([TimeSpan]::FromSeconds(9))
            $HttpHeaders = $Message.Headers
            $State = @{ Attempt = 0 }

            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode 429 -Headers $HttpHeaders) }
                New-FakeResponse -Content '{}'
            }

            Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 9 }
        }

        It "Limits the Retry-After wait to 120 seconds" {
            $State = @{ Attempt = 0 }
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode 429 -Headers @{ 'Retry-After' = '3600' }) }
                New-FakeResponse -Content '{}'
            }

            Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 120 }
        }

        It "Uses a backoff wait when the Retry-After header is not a number" {
            $State = @{ Attempt = 0 }
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $State.Attempt++
                if ($State.Attempt -lt 2) { throw (New-FakeError -StatusCode 429 -Headers @{ 'Retry-After' = 'Wed, 21 Oct 2026 07:28:00 GMT' }) }
                New-FakeResponse -Content '{}'
            }

            Invoke-ShodanRequest -ResourceURI '/api-info' -WarningAction SilentlyContinue > $null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -ge 2 -and $Seconds -le 6 }
        }

        It "Never retries a [ <HttpMethod> ] write request that failed with [ <Status> ]" -ForEach @(
            @{ HttpMethod = 'POST';   Status = 503 }
            @{ HttpMethod = 'PUT';    Status = 429 }
            @{ HttpMethod = 'DELETE'; Status = 502 }
            @{ HttpMethod = 'POST';   Status = $null }
            @{ HttpMethod = 'DELETE'; Status = $null }
        ) {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw (New-FakeError -StatusCode $Status -Message 'unavailable') }

            { Invoke-ShodanRequest -Method $HttpMethod -ResourceURI '/shodan/alert/abc' -WarningAction SilentlyContinue } | Should -Throw '*unavailable*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

}
