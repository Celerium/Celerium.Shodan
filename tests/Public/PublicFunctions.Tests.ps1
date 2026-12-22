<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

.SYNOPSIS
    Pester tests for every public function

.DESCRIPTION
    Pester tests that verify every endpoint of the Shodan REST API & the Shodan InternetDB API spec is
    tracked in the endpoints.csv file, has a public function, & that each function sends the expected request

    Invoke-ShodanRequest is mocked in every test, & Invoke-WebRequest is mocked to throw, so
    no real API calls are ever made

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

BeforeDiscovery {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name

    $RestSpecPath       = Get-TestSpecPath
    $InternetDBSpecPath = Get-TestInternetDBSpecPath
    $RestSpec           = if ($RestSpecPath) { Get-Content -Path $RestSpecPath -Raw | ConvertFrom-Json } else { $null }
    $InternetDBSpec     = if ($InternetDBSpecPath) { Get-Content -Path $InternetDBSpecPath -Raw | ConvertFrom-Json } else { $null }

    $EndpointData       = Get-TestEndpointData

    # The query parameters of every endpoint come from the spec, they are $null when the spec is not available
    $Implemented = foreach ($Row in $EndpointData.Implemented) {
        $Spec = if ($Row.isInternetDB) { $InternetDBSpec } else { $RestSpec }
        $Row['expectedQuery'] = if ($Spec) { (Get-TestSpecQueryName -Spec $Spec -Path $Row.endpointUri -Method $Row.httpMethod) -join ',' } else { $null }
        $Row
    }

    $FunctionRows       = @($Implemented | Group-Object { $_.functionName } | ForEach-Object { @{ FunctionName = $_.Name; IsWrite = $_.Group[0].isWrite } })

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    Mock Invoke-ShodanRequest -ModuleName $ModuleName { }
    Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'Unexpected un-mocked request' }

    $EndpointData       = Get-TestEndpointData
    $RestSpecPath       = Get-TestSpecPath
    $InternetDBSpecPath = Get-TestInternetDBSpecPath

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] public functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('public') {

    Context "[ endpoints.csv ] tracking" {

        It "Has a function for every endpoint" {
            $EndpointData.NotImplemented.Count | Should -Be 0
        }

        It "Tracks 46 endpoints & 43 functions" {
            $EndpointData.Implemented.Count | Should -Be 46
            @($EndpointData.Implemented.functionName | Select-Object -Unique).Count | Should -Be 43
        }

        It "Tracks 45 REST endpoints & 1 InternetDB endpoint" {
            @($EndpointData.Implemented | Where-Object { -not $_.isInternetDB }).Count | Should -Be 45
            @($EndpointData.Implemented | Where-Object { $_.isInternetDB }).Count | Should -Be 1
        }

        It "Tracks the GET, POST, PUT, & DELETE methods" {
            ($EndpointData.Implemented.httpMethod | Select-Object -Unique | Sort-Object) | Should -Be @('DELETE', 'GET', 'POST', 'PUT')
        }

        It "Combines the list & single item endpoints into one function with the List & ById parameter sets" {
            $Combined = @($EndpointData.Implemented | Group-Object { $_.functionName } | Where-Object { $_.Count -gt 1 })
            ($Combined.Name | Sort-Object) | Should -Be @('Get-ShodanAlert', 'Get-ShodanNotifier', 'Get-ShodanScan')
            foreach ($Group in $Combined) { ($Group.Group.parameterSet | Sort-Object) | Should -Be @('ById', 'List') }
        }

        It "Exports a function for every tracked function" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in ($EndpointData.Implemented.functionName | Select-Object -Unique)) { $Exported | Should -Contain $Function }
        }

        It "Tracks every other exported function as Internal" {
            $Tracked = $EndpointData.Implemented.functionName
            $Other = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -notin $Tracked }
            @($Other).Count | Should -BeGreaterThan 0
            foreach ($Function in $Other) { $EndpointData.Internal.Function | Should -Contain $Function }
        }

        It "Does not track an Internal function that is not exported" {
            $Exported = (Get-Module -Name $ModuleName).ExportedFunctions.Keys
            foreach ($Function in $EndpointData.Internal.Function) { $Exported | Should -Contain $Function }
        }

        It "Marks every endpoint that is not a GET endpoint as a write endpoint" {
            $Bad = $EndpointData.Implemented | Where-Object { ($_.httpMethod -ne 'GET') -ne $_.isWrite }
            $Bad | Should -BeNullOrEmpty
        }

        It "Marks only the InternetDB endpoint with InternetDB" {
            @($EndpointData.Implemented | Where-Object { $_.isInternetDB }).functionName | Should -Be @('Get-ShodanInternetDBHost')
        }

        It "Uses a verb that matches the HTTP method" {
            $Bad = $EndpointData.Implemented | Where-Object { -not (
                ($_.httpMethod -eq 'GET' -and $_.functionName -match '^(Get|Search|Resolve)-') -or
                ($_.httpMethod -eq 'POST' -and $_.functionName -match '^(New|Set)-') -or
                ($_.httpMethod -eq 'PUT' -and $_.functionName -match '^(Add|Enable|Set)-') -or
                ($_.httpMethod -eq 'DELETE' -and $_.functionName -match '^(Remove|Disable)-')
            ) }
            $Bad | Should -BeNullOrEmpty
        }

        It "Tracks every endpoint of the Shodan REST API spec" -Skip:(-not $RestSpecPath) {
            $Spec     = Get-Content -Path $RestSpecPath -Raw | ConvertFrom-Json
            $Expected = @(Get-TestSpecEndpoint -Spec $Spec)
            $Tracked  = @($EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Notes -notlike '*InternetDB*' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" })

            $Expected.Count | Should -BeGreaterThan 0
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

        It "Tracks every endpoint of the Shodan InternetDB API spec" -Skip:(-not $InternetDBSpecPath) {
            $Spec     = Get-Content -Path $InternetDBSpecPath -Raw | ConvertFrom-Json
            $Expected = @(Get-TestSpecEndpoint -Spec $Spec)
            $Tracked  = @($EndpointData.Rows | Where-Object { $_.Notes -like '*InternetDB*' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" })

            $Expected.Count | Should -BeGreaterThan 0
            @($Expected | Sort-Object) | Should -Be @($Tracked | Sort-Object)
        }

        It "Does not track an endpoint that is in neither spec" -Skip:(-not ($RestSpecPath -and $InternetDBSpecPath)) {
            $Spec1 = Get-Content -Path $RestSpecPath -Raw | ConvertFrom-Json
            $Spec2 = Get-Content -Path $InternetDBSpecPath -Raw | ConvertFrom-Json
            $All   = @(Get-TestSpecEndpoint -Spec $Spec1) + @(Get-TestSpecEndpoint -Spec $Spec2)
            $Tracked = @($EndpointData.Rows | Where-Object { $_.Category -ne 'Internal' } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" })
            foreach ($Endpoint in $Tracked) { $All | Should -Contain $Endpoint }
        }

    }

    Context "[ <FunctionName> ] shouldProcess support" -ForEach $FunctionRows {

        It "[ <FunctionName> ] supports ShouldProcess with a High confirm impact" -Skip:(-not $IsWrite) {
            $Metadata = [System.Management.Automation.CommandMetadata]::new((Get-Command -Name $FunctionName -Module $ModuleName))
            $Metadata.SupportsShouldProcess | Should -BeTrue
            $Metadata.ConfirmImpact | Should -Be 'High'
        }

        It "[ <FunctionName> ] does not support ShouldProcess" -Skip:$IsWrite {
            $Metadata = [System.Management.Automation.CommandMetadata]::new((Get-Command -Name $FunctionName -Module $ModuleName))
            $Metadata.SupportsShouldProcess | Should -BeFalse
        }
        It "[ <FunctionName> ] does not have -Raw, -AllResults, or paging parameters" {
            $Parameters = (Get-Command -Name $FunctionName -Module $ModuleName).Parameters.Keys
            foreach ($Name in 'Raw', 'AllResults', 'PageNumber', 'PageSize', 'Headers', 'Data') { $Parameters | Should -Not -Contain $Name }
        }

    }

    Context "[ <FunctionName> ] <HttpMethod> <endpointUri>" -ForEach $Implemented {

        It "[ <FunctionName> ] is exported by the module" {
            Get-Command -Name $FunctionName -Module $ModuleName -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty
        }

        It "[ <FunctionName> ] sends a single [ <HttpMethod> ] request to the expected path" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -match $PathPattern -and $ResourceURI -notmatch '[{}]'
            }
        }

        It "[ <FunctionName> ] uses the expected API (InternetDB only for the InternetDB endpoint)" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            if ($IsInternetDB) {
                Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Api -eq 'InternetDB' }
            }
            else {
                Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { -not $Api -or $Api -eq 'REST' }
            }
        }

        It "[ <FunctionName> ] sends every query parameter of the spec & nothing else" -Skip:($null -eq $ExpectedQuery) {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet -All -IncludeSwitch
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                ((@($UriFilter.Keys) | Sort-Object) -join ',') -eq $ExpectedQuery
            }
        }

        It "[ <FunctionName> ] never sends the key query parameter" {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet -All -IncludeSwitch
            if ($IsWrite) { $Parameters.Confirm = $false }

            & $FunctionName @Parameters > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly -ParameterFilter { @($UriFilter.Keys) -contains 'key' }
        }

        It "[ <FunctionName> ] does not send anything with -WhatIf" -Skip:(-not $IsWrite) {
            $Command    = Get-Command -Name $FunctionName -Module $ModuleName
            $Parameters = Get-TestParameterSet -Command $Command -ParameterSetName $ParameterSet

            & $FunctionName @Parameters -WhatIf *> $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ Search ] functions" {

        It "Get-ShodanHost sends only the path without switches" {
            Get-ShodanHost -IPAddress '198.51.100.10' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $ResourceURI -eq '/shodan/host/198.51.100.10' -and $UriFilter.Count -eq 0
            }
        }

        It "Get-ShodanHost sends -History & -Minify" {
            Get-ShodanHost -IPAddress '198.51.100.10' -History -Minify > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter.Count -eq 2 -and [bool]$UriFilter['history'] -and [bool]$UriFilter['minify']
            }
        }

        It "Get-ShodanHost only sends the switch that is used" {
            Get-ShodanHost '198.51.100.10' -Minify > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter.Count -eq 1 -and [bool]$UriFilter['minify'] -and -not $UriFilter.ContainsKey('history')
            }
        }

        It "Get-ShodanHost sends an IPv6 address escaped" {
            Get-ShodanHost -IPAddress '2001:db8::1' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/2001%3Adb8%3A%3A1' }
        }

        It "Get-ShodanHost rejects the invalid IP address [ <_> ]" -ForEach 'abc', '999.1.1.1', '198.51.100.10/24', 'http://198.51.100.10', '../198.51.100.10' {
            { Get-ShodanHost -IPAddress $_ } | Should -Throw '*not a valid IP address*'
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Get-ShodanHost does not accept an empty IP address" {
            { Get-ShodanHost -IPAddress '' } | Should -Throw
        }

        It "Get-ShodanHost sends one request for every IP address from the pipeline" {
            '198.51.100.10', '198.51.100.11', '2001:db8::2' | Get-ShodanHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/198.51.100.10' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/198.51.100.11' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/2001%3Adb8%3A%3A2' }
        }

        It "Get-ShodanHost accepts the ip_str & ip properties from the pipeline" {
            [PSCustomObject]@{ ip_str = '198.51.100.10'; port = 80 }, [PSCustomObject]@{ ip = '198.51.100.11' }, [PSCustomObject]@{ IPAddress = '198.51.100.12' } | Get-ShodanHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/198.51.100.10' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/198.51.100.11' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/198.51.100.12' }
        }

        It "Get-ShodanHost binds ip_str of a Shodan banner object that also has a numeric ip" {
            [PSCustomObject]@{ ip = 134744072; ip_str = '8.8.8.8'; port = 53 } | Get-ShodanHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/8.8.8.8' }
        }

        It "Get-ShodanHost still binds an ip property that is an address" {
            [PSCustomObject]@{ ip = '1.1.1.1' } | Get-ShodanHost > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/host/1.1.1.1' }
        }

        It "Get-ShodanHost passes the switches for every piped item" {
            '198.51.100.10', '198.51.100.11' | Get-ShodanHost -Minify > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 2 -Exactly -ParameterFilter { [bool]$UriFilter['minify'] }
        }

        It "Get-ShodanHostCount sends the query & the facets" {
            Get-ShodanHostCount -Query 'apache country:DE' -Facets 'country', 'org' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/shodan/host/count' -and $UriFilter['query'] -eq 'apache country:DE' -and (@($UriFilter['facets']) -join ',') -eq 'country,org' -and $UriFilter.Count -eq 2
            }
        }

        It "Get-ShodanHostCount only sends the query when there are no facets" {
            Get-ShodanHostCount 'apache' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter['query'] -eq 'apache' -and $UriFilter.Count -eq 1 }
        }

        It "Get-ShodanHostCount requires a query" {
            { Get-ShodanHostCount -Query '' } | Should -Throw
        }

        It "Search-ShodanHost sends the query, the facets, & the page" {
            Search-ShodanHost -Query 'apache' -Facets 'country', 'org' -Page 2 > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/shodan/host/search' -and $UriFilter['query'] -eq 'apache' -and (@($UriFilter['facets']) -join ',') -eq 'country,org' -and $UriFilter['page'] -eq 2 -and $UriFilter.Count -eq 3
            }
        }

        It "Search-ShodanHost does not send a page that is not used" {
            Search-ShodanHost -Query 'apache' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $UriFilter.Count -eq 1 -and -not $UriFilter.ContainsKey('page') }
        }

        It "Search-ShodanHost rejects the page [ <_> ]" -ForEach 0, -1 {
            { Search-ShodanHost -Query 'apache' -Page $_ } | Should -Throw
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Get-ShodanSearchToken sends the query" {
            Get-ShodanSearchToken -Query 'apache country:DE' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/shodan/host/search/tokens' -and $UriFilter['query'] -eq 'apache country:DE' -and $UriFilter.Count -eq 1
            }
        }

    }

    Context "[ Scanning ] functions" {

        It "New-ShodanScan sends the IP addresses comma separated in a form body" {
            New-ShodanScan -IPAddress '198.51.100.10', '198.51.100.0/24' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/shodan/scan' -and $BodyType -eq 'Form' -and $Body['ips'] -eq '198.51.100.10,198.51.100.0/24' -and $Body.Count -eq 1
            }
        }

        It "New-ShodanScan sends one IP address" {
            New-ShodanScan '198.51.100.10' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body['ips'] -eq '198.51.100.10' }
        }

        It "New-ShodanScan sends the services as compressed JSON in the ips field of a form body" {
            New-ShodanScan -Service @{ '198.51.100.10' = @(, @(80, 'http')) } -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/shodan/scan' -and $BodyType -eq 'Form' -and $Body['ips'] -eq '{"198.51.100.10":[[80,"http"]]}' -and $Body.Count -eq 1
            }
        }

        It "New-ShodanScan sends many ports of a service" {
            New-ShodanScan -Service @{ '198.51.100.0/24' = @(@(80, 'http'), @(443, 'https')) } -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Body['ips'] -eq '{"198.51.100.0/24":[[80,"http"],[443,"https"]]}' }
        }

        It "New-ShodanScan does not allow -IPAddress & -Service together" {
            { New-ShodanScan -IPAddress '198.51.100.10' -Service @{ '198.51.100.10' = @(, @(80, 'http')) } -Confirm:$false } | Should -Throw
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "New-ShodanScan requires -IPAddress or -Service" {
            (Get-Command -Name New-ShodanScan).ParameterSets.Name | Should -Be @('ByIPAddress', 'ByService')
            (Get-Command -Name New-ShodanScan).DefaultParameterSet | Should -Be 'ByIPAddress'
        }

        It "New-ShodanInternetScan sends the port & the protocol in a form body" {
            New-ShodanInternetScan -Port 8080 -Protocol 'http-simple-new' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/shodan/scan/internet' -and $BodyType -eq 'Form' -and $Body['port'] -eq 8080 -and $Body['protocol'] -eq 'http-simple-new' -and $Body.Count -eq 2
            }
        }

        It "New-ShodanInternetScan rejects the port [ <_> ]" -ForEach 0, 65536, -1 {
            { New-ShodanInternetScan -Port $_ -Protocol 'http' -Confirm:$false } | Should -Throw
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Get-ShodanScan uses the list endpoint by default" {
            Get-ShodanScan > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/scans' }
        }

        It "Get-ShodanScan gets a scan by id & escapes the id" {
            Get-ShodanScan -Id 'abc/def' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/scans/abc%2Fdef' }
        }

        It "Get-ShodanScan accepts the id of a scan from the pipeline" {
            [PSCustomObject]@{ id = 'A1' }, [PSCustomObject]@{ id = 'B2' } | Get-ShodanScan > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/scans/A1' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/scans/B2' }
        }

    }

    Context "[ Alerts ] functions" {

        It "New-ShodanAlert sends the name & the IP addresses as JSON" {
            New-ShodanAlert -Name 'My alert' -IPAddress '198.51.100.10', '198.51.100.0/24' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/shodan/alert' -and $BodyType -eq 'Json' -and
                (ConvertTo-Json -InputObject $Body -Compress -Depth 5) -eq '{"name":"My alert","filters":{"ip":["198.51.100.10","198.51.100.0/24"]}}'
            }
        }

        It "New-ShodanAlert sends a single IP address as an array" {
            New-ShodanAlert -Name 'My alert' -IPAddress '198.51.100.10' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertTo-Json -InputObject $Body -Compress -Depth 5) -eq '{"name":"My alert","filters":{"ip":["198.51.100.10"]}}'
            }
        }

        It "New-ShodanAlert only sends expires when it is used" {
            New-ShodanAlert -Name 'My alert' -IPAddress '198.51.100.10' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { -not $Body.Contains('expires') }
        }

        It "New-ShodanAlert sends expires of [ <_> ]" -ForEach 0, 3600 {
            New-ShodanAlert -Name 'My alert' -IPAddress '198.51.100.10' -Expires $_ -Confirm:$false > $null
            $Expected = '{"name":"My alert","filters":{"ip":["198.51.100.10"]},"expires":' + $_ + '}'
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                (ConvertTo-Json -InputObject $Body -Compress -Depth 5) -eq $Expected
            }
        }

        It "New-ShodanAlert rejects a negative expires" {
            { New-ShodanAlert -Name 'My alert' -IPAddress '198.51.100.10' -Expires -1 -Confirm:$false } | Should -Throw
        }

        It "Set-ShodanAlert sends the IP addresses as JSON & escapes the id" {
            Set-ShodanAlert -Id 'a/b' -IPAddress '198.51.100.10', '198.51.100.11' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/shodan/alert/a%2Fb' -and $BodyType -eq 'Json' -and
                (ConvertTo-Json -InputObject $Body -Compress -Depth 5) -eq '{"filters":{"ip":["198.51.100.10","198.51.100.11"]}}'
            }
        }

        It "Get-ShodanAlert uses the list endpoint by default" {
            Get-ShodanAlert > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/info' }
        }

        It "Get-ShodanAlert gets an alert by id" {
            Get-ShodanAlert -Id 'ABC123' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/ABC123/info' }
        }

        It "Remove-ShodanAlert deletes an alert" {
            Remove-ShodanAlert -Id 'ABC123' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/shodan/alert/ABC123' }
        }

        It "Remove-ShodanAlert deletes every alert from the pipeline" {
            [PSCustomObject]@{ id = 'A1'; name = 'one' }, [PSCustomObject]@{ id = 'B2'; name = 'two' } | Remove-ShodanAlert -Confirm:$false > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/shodan/alert/A1' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/shodan/alert/B2' }
        }

        It "Remove-ShodanAlert does not delete the alerts from the pipeline with -WhatIf" {
            [PSCustomObject]@{ id = 'A1' }, [PSCustomObject]@{ id = 'B2' } | Remove-ShodanAlert -WhatIf *> $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "[ <Function> ] sends the triggers comma separated in the path with the [ <HttpMethod> ] method" -ForEach @(
            @{ Function = 'Enable-ShodanAlertTrigger';  HttpMethod = 'PUT' }
            @{ Function = 'Disable-ShodanAlertTrigger'; HttpMethod = 'DELETE' }
        ) {
            & $Function -Id 'ABC123' -Trigger 'malware', 'new_service' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -eq '/shodan/alert/ABC123/trigger/malware,new_service' -and -not $PesterBoundParameters.ContainsKey('Body') -and $UriFilter.Count -eq 0
            }
        }

        It "[ <Function> ] sends one trigger" -ForEach @(
            @{ Function = 'Enable-ShodanAlertTrigger' }
            @{ Function = 'Disable-ShodanAlertTrigger' }
        ) {
            & $Function 'ABC123' 'malware' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/ABC123/trigger/malware' }
        }

        It "[ <Function> ] escapes every trigger & the id but not the separator" -ForEach @(
            @{ Function = 'Enable-ShodanAlertTrigger' }
            @{ Function = 'Disable-ShodanAlertTrigger' }
        ) {
            & $Function -Id 'a/b' -Trigger 'a b', 'c,d', 'e?f' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/a%2Fb/trigger/a%20b,c%2Cd,e%3Ff' }
        }

        It "[ <Function> ] sends the ignored service escaped in the path with the [ <HttpMethod> ] method" -ForEach @(
            @{ Function = 'Add-ShodanAlertIgnoredService';    HttpMethod = 'PUT' }
            @{ Function = 'Remove-ShodanAlertIgnoredService'; HttpMethod = 'DELETE' }
        ) {
            & $Function -Id 'ABC123' -Trigger 'new_service' -Service '198.51.100.10:80' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -eq '/shodan/alert/ABC123/trigger/new_service/ignore/198.51.100.10%3A80'
            }
        }

        It "[ <Function> ] accepts an IPv6 ignored service" -ForEach @(
            @{ Function = 'Add-ShodanAlertIgnoredService' }
            @{ Function = 'Remove-ShodanAlertIgnoredService' }
        ) {
            & $Function -Id 'ABC123' -Trigger 'new_service' -Service '2001:db8::1:443' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/ABC123/trigger/new_service/ignore/2001%3Adb8%3A%3A1%3A443' }
        }

        It "[ <Function> ] rejects the service [ <Service> ] that is not an ip:port" -ForEach @(
            @{ Function = 'Add-ShodanAlertIgnoredService';    Service = 'abc' }
            @{ Function = 'Add-ShodanAlertIgnoredService';    Service = '198.51.100.10' }
            @{ Function = 'Add-ShodanAlertIgnoredService';    Service = '198.51.100.10:http' }
            @{ Function = 'Add-ShodanAlertIgnoredService';    Service = ':80' }
            @{ Function = 'Add-ShodanAlertIgnoredService';    Service = '198.51.100.10:123456' }
            @{ Function = 'Remove-ShodanAlertIgnoredService'; Service = 'abc' }
            @{ Function = 'Remove-ShodanAlertIgnoredService'; Service = '198.51.100.10' }
            @{ Function = 'Remove-ShodanAlertIgnoredService'; Service = '198.51.100.10:http' }
        ) {
            { & $Function -Id 'ABC123' -Trigger 'new_service' -Service $Service -Confirm:$false } | Should -Throw
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "[ <Function> ] sends the notifier escaped in the path with the [ <HttpMethod> ] method" -ForEach @(
            @{ Function = 'Add-ShodanAlertNotifier';    HttpMethod = 'PUT' }
            @{ Function = 'Remove-ShodanAlertNotifier'; HttpMethod = 'DELETE' }
        ) {
            & $Function -Id 'ABC123' -NotifierId 'default/1' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq $HttpMethod -and $ResourceURI -eq '/shodan/alert/ABC123/notifier/default%2F1'
            }
        }

        It "[ <Function> ] accepts the alert id from the pipeline" -ForEach @(
            @{ Function = 'Add-ShodanAlertNotifier' }
            @{ Function = 'Remove-ShodanAlertNotifier' }
        ) {
            [PSCustomObject]@{ id = 'A1' }, [PSCustomObject]@{ id = 'B2' } | & $Function -NotifierId 'N1' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/A1/notifier/N1' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/alert/B2/notifier/N1' }
        }

    }

    Context "[ Notifiers ] functions" {

        It "Get-ShodanNotifier uses the list endpoint by default" {
            Get-ShodanNotifier > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/notifier' }
        }

        It "Get-ShodanNotifier gets a notifier by id & escapes the id" {
            Get-ShodanNotifier -Id 'a b' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/notifier/a%20b' }
        }

        It "New-ShodanNotifier only sends the provider when nothing else is used" {
            New-ShodanNotifier -Provider 'email' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $ResourceURI -eq '/notifier' -and $BodyType -eq 'Form' -and $Body.Count -eq 1 -and $Body['provider'] -eq 'email'
            }
        }

        It "New-ShodanNotifier sends the provider, the description, & the recipient" {
            New-ShodanNotifier -Provider 'email' -Description 'On call' -To 'user@example.com' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $BodyType -eq 'Form' -and $Body.Count -eq 3 -and $Body['provider'] -eq 'email' -and $Body['description'] -eq 'On call' -and $Body['to'] -eq 'user@example.com'
            }
        }

        It "New-ShodanNotifier only sends the fields that are used" {
            New-ShodanNotifier -Provider 'slack' -To '#alerts' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Body.Count -eq 2 -and $Body['provider'] -eq 'slack' -and $Body['to'] -eq '#alerts' -and -not $Body.Contains('description')
            }
        }

        It "New-ShodanNotifier sends the description without the recipient" {
            New-ShodanNotifier -Provider 'email' -Description 'On call' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Body.Count -eq 2 -and $Body['description'] -eq 'On call' -and -not $Body.Contains('to')
            }
        }

        It "Set-ShodanNotifier sends the recipient in a form body" {
            Set-ShodanNotifier -Id 'N1' -To 'user@example.com' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/notifier/N1' -and $BodyType -eq 'Form' -and $Body.Count -eq 1 -and $Body['to'] -eq 'user@example.com'
            }
        }

        It "Remove-ShodanNotifier deletes the notifiers from the pipeline" {
            [PSCustomObject]@{ id = 'N1' }, [PSCustomObject]@{ id = 'N2' } | Remove-ShodanNotifier -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/notifier/N1' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/notifier/N2' }
        }

    }

    Context "[ Directory, BulkData, Organization, DNS ] functions" {

        It "Search-ShodanSavedQuery sends the query" {
            Search-ShodanSavedQuery -Query 'webcam' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/shodan/query/search' -and $UriFilter['query'] -eq 'webcam' -and $UriFilter.Count -eq 1
            }
        }

        It "Get-ShodanDatasetFile escapes the dataset" {
            Get-ShodanDatasetFile -Dataset 'raw daily/1' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/data/raw%20daily%2F1' }
        }

        It "Get-ShodanDatasetFile accepts the dataset name from the pipeline" {
            'raw-daily' | Get-ShodanDatasetFile > $null
            [PSCustomObject]@{ name = 'ports' ; scope = 'x' } | Get-ShodanDatasetFile > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/data/raw-daily' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/shodan/data/ports' }
        }

        It "Add-ShodanOrganizationMember escapes the user & does not send notify when it is not used" {
            Add-ShodanOrganizationMember -User 'user@example.com' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'PUT' -and $ResourceURI -eq '/org/member/user%40example.com' -and $UriFilter.Count -eq 0
            }
        }

        It "Add-ShodanOrganizationMember sends notify with -Notify" {
            Add-ShodanOrganizationMember -User 'user@example.com' -Notify -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter.Count -eq 1 -and $UriFilter.ContainsKey('notify') -and [bool]$UriFilter['notify']
            }
        }

        It "Add-ShodanOrganizationMember sends notify as false with -Notify:`$false" {
            Add-ShodanOrganizationMember -User 'user@example.com' -Notify:$false -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $UriFilter.Count -eq 1 -and $UriFilter.ContainsKey('notify') -and -not [bool]$UriFilter['notify']
            }
        }

        It "Add-ShodanOrganizationMember accepts users from the pipeline" {
            'a@example.com', [PSCustomObject]@{ user = 'b@example.com' } | Add-ShodanOrganizationMember -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/org/member/a%40example.com' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/org/member/b%40example.com' }
        }

        It "Remove-ShodanOrganizationMember escapes the user" {
            Remove-ShodanOrganizationMember -User 'user@example.com' -Confirm:$false > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'DELETE' -and $ResourceURI -eq '/org/member/user%40example.com' }
        }

        It "Get-ShodanDnsDomain escapes the domain" {
            Get-ShodanDnsDomain -Domain 'example.org' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/dns/domain/example.org' -and $UriFilter.Count -eq 0 }
        }

        It "Resolve-ShodanDnsHostname sends the hostnames as an array named hostnames" {
            Resolve-ShodanDnsHostname -Hostname 'google.com', 'example.org' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/dns/resolve' -and $UriFilter.Count -eq 1 -and (@($UriFilter['hostnames']) -join ',') -eq 'google.com,example.org' -and -not $UriFilter.ContainsKey('Hostname')
            }
        }

        It "Resolve-ShodanDnsHostname sends one hostname" {
            Resolve-ShodanDnsHostname 'google.com' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { (@($UriFilter['hostnames']) -join ',') -eq 'google.com' }
        }

        It "Resolve-ShodanDnsIPAddress sends the IP addresses as an array named ips" {
            Resolve-ShodanDnsIPAddress -IPAddress '198.51.100.10', '2001:db8::1' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -eq '/dns/reverse' -and $UriFilter.Count -eq 1 -and (@($UriFilter['ips']) -join ',') -eq '198.51.100.10,2001:db8::1'
            }
        }

        It "Resolve-ShodanDnsIPAddress rejects the invalid IP address [ <_> ]" -ForEach 'abc', '999.1.1.1', '198.51.100.10/24' {
            { Resolve-ShodanDnsIPAddress -IPAddress $_ } | Should -Throw '*not a valid IP address*'
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Resolve-ShodanDnsIPAddress rejects a list with an invalid IP address" {
            { Resolve-ShodanDnsIPAddress -IPAddress '198.51.100.10', 'abc' } | Should -Throw '*not a valid IP address*'
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ InternetDB ] functions" {

        It "Get-ShodanInternetDBHost sends a GET request to the InternetDB API without query parameters" {
            Get-ShodanInternetDBHost -IPAddress '198.51.100.10' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $ResourceURI -eq '/198.51.100.10' -and $Api -eq 'InternetDB' -and $UriFilter.Count -eq 0
            }
        }

        It "Get-ShodanInternetDBHost sends an IPv6 address escaped" {
            Get-ShodanInternetDBHost -IPAddress '2001:db8::1' > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/2001%3Adb8%3A%3A1' -and $Api -eq 'InternetDB' }
        }

        It "Get-ShodanInternetDBHost rejects the invalid IP address [ <_> ]" -ForEach 'abc', '999.1.1.1', '198.51.100.10/24', '../198.51.100.10' {
            { Get-ShodanInternetDBHost -IPAddress $_ } | Should -Throw '*not a valid IP address*'
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Get-ShodanInternetDBHost sends one request for every IP address from the pipeline" {
            '198.51.100.10', '198.51.100.11' | Get-ShodanInternetDBHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 2 -Exactly -ParameterFilter { $Api -eq 'InternetDB' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/198.51.100.10' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/198.51.100.11' }
        }

        It "Get-ShodanInternetDBHost accepts the ip_str & ip properties from the pipeline" {
            [PSCustomObject]@{ ip_str = '198.51.100.10' }, [PSCustomObject]@{ ip = '198.51.100.11' } | Get-ShodanInternetDBHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/198.51.100.10' }
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/198.51.100.11' }
        }

        It "Get-ShodanInternetDBHost binds ip_str of a Shodan banner object that also has a numeric ip" {
            [PSCustomObject]@{ ip = 134744072; ip_str = '8.8.8.8'; port = 53 } | Get-ShodanInternetDBHost > $null

            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/8.8.8.8' -and $Api -eq 'InternetDB' }
        }

        It "Get-ShodanInternetDBHost still binds an InternetDB style ip property" {
            [PSCustomObject]@{ ip = '1.1.1.1'; ports = @(80, 443); hostnames = @() } | Get-ShodanInternetDBHost > $null
            Should -Invoke Invoke-ShodanRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/1.1.1.1' -and $Api -eq 'InternetDB' }
        }

        It "Only Get-ShodanInternetDBHost uses the InternetDB API" {
            foreach ($Function in (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Where-Object { $_ -like '*-Shodan*' }) {
                $Definition = (Get-Command -Name $Function -Module $ModuleName).Definition
                if ($Function -in 'Get-ShodanInternetDBHost', 'Invoke-ShodanRequest') { continue }
                $Definition | Should -Not -Match "Api\s*=\s*'InternetDB'" -Because "[ $Function ] is a REST function"
            }
        }

    }

}
