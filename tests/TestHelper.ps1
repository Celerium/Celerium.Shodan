# Shared helpers for the Celerium.Shodan Pester tests
# This file is dot-sourced by each test file & is not a test file itself

function Get-TestRootPath {
    # The tests folder lives directly under the repository root
    return (Split-Path -Path $PSScriptRoot -Parent)
}

function Get-TestModulePath {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $RootPath = Get-TestRootPath

    switch ($BuildTarget) {
        'built'     { return Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
        'notBuilt'  { return Join-Path -Path $RootPath -ChildPath $ModuleName }
    }
}

function Import-TestModule {
    <#
        Imports the module that is being tested

        Environment variables used to auto configure the module are removed during the import so that
        unit tests always start from a clean state, unless -KeepEnvironment is used (live tests)
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget,

        [switch]$KeepEnvironment
    )

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    $Saved = @{}
    if (-not $KeepEnvironment) {
        foreach ($Name in 'SHODAN_BASE_URI', 'SHODAN_INTERNETDB_BASE_URI', 'SHODAN_API_KEY') {
            $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name)
            [Environment]::SetEnvironmentVariable($Name, $null)
        }
    }

    try     { Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop *> $null }
    finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }
}

function Remove-TestModule {
    param ([string]$ModuleName)

    foreach ($Name in 'ShodanModuleApiKey', 'ShodanModuleBaseURI', 'ShodanModuleInternetDBBaseURI', 'ShodanModuleUserAgent', 'ShodanModuleJSONConversionDepth', 'Invoke_ShodanRequest_Parameters') {
        Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

function Add-FakeHttpException {
    # Windows PowerShell & PowerShell Core use different exception types, this type works for both
    if (-not ('FakeHttpException' -as [type])) {
        Add-Type -TypeDefinition @'
public class FakeHttpException : System.Exception
{
    public object Response { get; set; }
    public FakeHttpException(string message) : base(message) { }
}
'@
    }
}

function Get-TestEndpointData {
    # Reads the endpoints.csv tracking file used to generate the public functions & documentation
    $CsvPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -ChildPath 'endpoints.csv'
    $Rows    = @(Import-Csv -Path $CsvPath)

    $Implemented = @($Rows | Where-Object { $_.Category -ne 'Internal' -and $_.Function } | ForEach-Object {

        $IsWrite = $_.Notes -like '*Write*'

        # Pester only exposes the keys of hashtables as variables in -ForEach tests
        @{
            functionName    = $_.Function
            category        = $_.Category
            endpointUri     = $_.EndpointUri
            httpMethod      = $_.Method
            isWrite         = $IsWrite
            isInternetDB    = $_.Notes -like '*InternetDB*'
            parameterSet    = if ($_.Notes -match 'Parameter set (List|ById)') { $Matches[1] } else { '' }
            pathPattern     = '^' + ([regex]::Escape($_.EndpointUri) -replace '\\\{[^}]+\}', '[^/]+') + '$'
            pathParameters  = ([regex]::Matches($_.EndpointUri, '\{[^}]+\}')).Count
        }
    })

    [PSCustomObject]@{
        Implemented     = $Implemented
        NotImplemented  = @($Rows | Where-Object { $_.Category -ne 'Internal' -and -not $_.Function -and $_.Method -ne 'HEAD' })
        Head            = @($Rows | Where-Object { $_.Method -eq 'HEAD' })
        Internal        = @($Rows | Where-Object { $_.Category -eq 'Internal' })
        Rows            = $Rows
    }
}

function Get-TestSpecFile {
    # The newest (highest version) <Prefix>-<version>.json file in the docs folder or $null when there is none
    param (
        [Parameter(Mandatory = $true)]
        [string]$Prefix
    )

    $Files = @(Get-ChildItem -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -Filter "$Prefix-*.json" -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace "^$Prefix-v?", ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($Files.Count -eq 0) { return $null }
    return ($Files | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName
}

function Get-TestSpecPath {
    # The Shodan REST API spec (docs\Shodan-<version>.json) the functions are generated from, $null when it was not downloaded
    return Get-TestSpecFile -Prefix 'Shodan'
}

function Get-TestInternetDBSpecPath {
    # The Shodan InternetDB spec (docs\InternetDB-<version>.json), $null when it was not downloaded
    return Get-TestSpecFile -Prefix 'InternetDB'
}

function Test-IsWindowsPlatform {
    return ($PSEdition -eq 'Desktop' -or $IsWindows)
}

function Get-TestParameterValue {
    # Creates a value that is valid for a function parameter
    param (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ParameterMetadata]$Parameter
    )

    $ValidateSet    = $Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateSetAttribute] } | Select-Object -First 1
    $ValidateRange  = $Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateRangeAttribute] } | Select-Object -First 1
    $ValidatePattern= $Parameter.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidatePatternAttribute] } | Select-Object -First 1
    $Type           = $Parameter.ParameterType
    $ElementType    = if ($Type.IsArray) { $Type.GetElementType() } else { $Type }
    if ([System.Nullable]::GetUnderlyingType($ElementType)) { $ElementType = [System.Nullable]::GetUnderlyingType($ElementType) }

    # A pattern that does not match a plain string is an 'ip:port' pattern
    $IsIpPort = $ValidatePattern -and ('abc' -notmatch $ValidatePattern.RegexPattern) -and ('198.51.100.10:80' -match $ValidatePattern.RegexPattern)
    $IsIpAddress = $Parameter.Name -match 'IPAddress' -or $Parameter.Name -eq 'IP'

    $Value = if ($ValidateSet)                                      { $ValidateSet.ValidValues[0] }
             elseif ($IsIpPort)                                     { '198.51.100.10:80' }
             elseif ($IsIpAddress -and $ElementType -eq [string])   { '198.51.100.10' }
             elseif ($ElementType -eq [string])                     { 'abc' }
             elseif ($ElementType -eq [int] -or $ElementType -eq [int64]) { if ($ValidateRange) { $ValidateRange.MinRange } else { 5 } }
             elseif ($ElementType -eq [double])                     { 1.5 }
             elseif ($ElementType -eq [bool])                       { $true }
             elseif ($ElementType -eq [datetime])                   { [datetime]::new(2025, 1, 2, 3, 4, 5, [System.DateTimeKind]::Utc) }
             elseif ($ElementType -eq [hashtable])                  { @{ '198.51.100.10' = @(, @(80, 'http')) } }
             else                                                   { 'abc' }

    if ($Type.IsArray) { return , @($Value) }
    return $Value
}

function Get-TestParameterSet {
    # Creates a hashtable of values for either the mandatory parameters or every parameter that is not a switch
    # of one parameter set of a command
    param (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.CommandInfo]$Command,

        [string]$ParameterSetName,

        [switch]$All,

        [switch]$IncludeSwitch
    )

    $Common = [System.Management.Automation.PSCmdlet]::CommonParameters + [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
    $Set    = @{}

    $SetInfo = if ($ParameterSetName -and $Command.ParameterSets.Count -gt 1) { $Command.ParameterSets | Where-Object { $_.Name -eq $ParameterSetName } | Select-Object -First 1 }
               elseif ($Command.DefaultParameterSet) { $Command.ParameterSets | Where-Object { $_.Name -eq $Command.DefaultParameterSet } | Select-Object -First 1 }
               else { $Command.ParameterSets | Select-Object -First 1 }

    foreach ($Parameter in $SetInfo.Parameters) {

        if ($Parameter.Name -in $Common) { continue }

        if ($Parameter.ParameterType -eq [switch]) {
            if ($IncludeSwitch) { $Set[$Parameter.Name] = $true }
            continue
        }

        if ($All -or $Parameter.IsMandatory) { $Set[$Parameter.Name] = Get-TestParameterValue -Parameter $Command.Parameters[$Parameter.Name] }

    }

    return $Set
}

function Get-TestSpecQueryName {
    # Returns the sorted query parameter names (without the key authentication parameter) of an endpoint in an OpenAPI spec file
    param (
        [Parameter(Mandatory = $true)]
        $Spec,

        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$Method
    )

    $Operation = $Spec.paths.$Path.($Method.ToLowerInvariant())
    $Names = foreach ($Parameter in @($Operation.parameters)) {
        if ($Parameter.'$ref') {
            $Name = $Parameter.'$ref' -replace '^#/components/parameters/', ''
            $Parameter = $Spec.components.parameters.$Name
        }
        if ($Parameter.in -eq 'query' -and $Parameter.name -ne 'key') { $Parameter.name }
    }

    return @($Names | Sort-Object)
}

function Get-TestSpecEndpoint {
    # Returns 'METHOD /path' for every GET, POST, PUT, & DELETE operation of an OpenAPI spec file
    param (
        [Parameter(Mandatory = $true)]
        $Spec
    )

    foreach ($Path in $Spec.paths.PSObject.Properties) {
        foreach ($Method in $Path.Value.PSObject.Properties.Name) {
            if ($Method -in 'get', 'post', 'put', 'delete') { "$($Method.ToUpper()) $($Path.Name)" }
        }
    }
}
