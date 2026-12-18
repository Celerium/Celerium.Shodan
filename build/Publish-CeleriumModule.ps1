<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Publish-CeleriumModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@celerium.org
        Updated: 2026-12-18

    TODO:

.SYNOPSIS
    Packages a built PowerShell module as a zip file and/or a NuGet package & publishes the package

.DESCRIPTION
    The Publish-CeleriumModule script packages a module built by Invoke-ModuleBuild.ps1
    (build\<ModuleName>\<Version>) & optionally publishes it to the PowerShell Gallery.

    The built module is validated with Test-ModuleManifest, then one or more targets are created
    in the output folder (build\Release by default):

        Zip     - <ModuleName>-<Version>.zip
                  The root of the zip contains a <ModuleName> folder with the .psd1 & .psm1 files,
                  so the zip can be extracted directly into a PowerShell Modules folder

        Package - <ModuleName>.<Version>.nupkg
                  Created with Compress-PSResource (Microsoft.PowerShell.PSResourceGet 1.1.0 or newer)
                  & published to the PowerShell Gallery with Publish-PSResource unless -SkipPublish
                  is used. When the Repository parameter is a feed URI instead of a repository name, a
                  temporary PSResource repository is registered for the feed & always removed afterwards

    The Zip & Package targets are built from a staged copy of the module that only contains the
    .psd1 & .psm1 files

    The ApiKey is never written to the console, logs, or files

    One object is returned for every artifact that was created

.PARAMETER ModuleName
    The name of the module to package

    Default value: Celerium.Shodan

.PARAMETER Version
    The built version to package (build\<ModuleName>\<Version>)

    Default value: The ModuleVersion of the source module manifest (<ModuleName>\<ModuleName>.psd1)

.PARAMETER Target
    The artifacts to create

    Default value: Zip, Package

    Allowed values:
        'Zip', 'Package'

.PARAMETER SkipPublish
    Creates the package but does not publish it to the repository

.PARAMETER Repository
    The name of a registered PSResource repository, or the URI of a NuGet feed, to publish the package to

    Default value: PSGallery

.PARAMETER ApiKey
    The PowerShell Gallery API key used to publish the package.
    Only required when a package is published.

    Default value: $env:PSGALLERY_API_KEY

.PARAMETER OutputPath
    The folder where the zip & nupkg files are created

    Default value: build\Release

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Version 1.0.0 -Target Zip

    Creates build\Release\Celerium.Shodan-1.0.0.zip from the built module in build\Celerium.Shodan\1.0.0

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Version 1.0.0 -Target Package -SkipPublish -Verbose

    Creates build\Release\Celerium.Shodan.1.0.0.nupkg without publishing it

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Version 1.0.0 -WhatIf

    Shows what would be created & published, the API key is read from the PSGALLERY_API_KEY environment variable

.EXAMPLE
    ./build/Publish-CeleriumModule.ps1 -Version 1.0.0 -Target Package -ApiKey $GalleryApiKey

    Creates the nupkg & publishes it to the PowerShell Gallery

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

    Target, Path, & Published properties for every artifact

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region     [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.Shodan',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Version,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Zip', 'Package')]
        [string[]]$Target = @('Zip', 'Package'),

        [Parameter(Mandatory = $false)]
        [switch]$SkipPublish,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Repository = 'PSGallery',

        [Parameter(Mandatory = $false)]
        [string]$ApiKey = $env:PSGALLERY_API_KEY,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

$StagePath      = $null
$RepositoryName = $null

try {

    #Region     [ Prerequisites ]

    Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Validating the built module"

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    if (-not $Version) {
        $SourceManifest = Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
        if (-not (Test-Path -Path $SourceManifest -PathType Leaf)) { throw "The source module manifest was not found at [ $SourceManifest ], use the Version parameter" }

        $Version = [string](Import-PowerShellDataFile -Path $SourceManifest).ModuleVersion
        if (-not $Version) { throw "The source module manifest [ $SourceManifest ] does not have a ModuleVersion" }
        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Using the source manifest version [ $Version ]"
    }

    if (-not $OutputPath) { $OutputPath = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Release' }

    $BuiltPath      = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version
    $BuiltManifest  = Join-Path -Path $BuiltPath -ChildPath "$ModuleName.psd1"
    $BuiltModule    = Join-Path -Path $BuiltPath -ChildPath "$ModuleName.psm1"

    foreach ($File in $BuiltManifest, $BuiltModule) {
        if (-not (Test-Path -Path $File -PathType Leaf)) { throw "The built module file [ $File ] was not found, run ./build/Invoke-ModuleBuild.ps1 -Version $Version first" }
    }

    try { $Manifest = Test-ModuleManifest -Path $BuiltManifest -ErrorAction Stop -WarningAction SilentlyContinue }
    catch { throw "The [ $ModuleName ] module failed Test-ModuleManifest - $($_.Exception.Message)" }

    if ([string]$Manifest.Version -ne ([System.Version]$Version).ToString()) {
        throw "The built manifest version [ $($Manifest.Version) ] does not match the requested version [ $Version ]"
    }

    $PublishPackage = ($Target -contains 'Package') -and -not $SkipPublish
    if ($PublishPackage -and -not $ApiKey -and -not $WhatIfPreference) {
        throw 'An ApiKey is required to publish the package, use the ApiKey parameter, set the PSGALLERY_API_KEY environment variable, or use -SkipPublish'
    }

    # A feed URI gets a temporary repository, otherwise the name of a registered repository (PSGallery) is used
    $RepositoryUri = $null
    if (-not [System.Uri]::TryCreate($Repository, [System.UriKind]::Absolute, [ref]$RepositoryUri) -or $RepositoryUri.Scheme -notin 'http', 'https') {
        $RepositoryUri = $null
    }

    if ($Target -contains 'Package') {
        try { Import-Module -Name Microsoft.PowerShell.PSResourceGet -MinimumVersion 1.1.0 -Verbose:$false -ErrorAction Stop }
        catch { throw "The Microsoft.PowerShell.PSResourceGet module (1.1.0 or newer) is required to create the package, run ./build/Install-Prerequisites.ps1 - $($_.Exception.Message)" }
    }

    #EndRegion  [ Prerequisites ]

    #Region     [ Stage ]

    Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Staging the module in [ $OutputPath ]"

    if (-not (Test-Path -Path $OutputPath -PathType Container)) {
        if ($PSCmdlet.ShouldProcess($OutputPath, 'Create the output folder')) { New-Item -Path $OutputPath -ItemType Directory -Force > $null }
    }

    # Only the psd1 & psm1 are packaged, the staged folder name has to match the module name
    $StagePath      = Join-Path -Path $OutputPath -ChildPath ".stage-$([guid]::NewGuid().ToString('N'))"
    $StageModule    = Join-Path -Path $StagePath -ChildPath $ModuleName

    if (-not $WhatIfPreference -and (Test-Path -Path $OutputPath -PathType Container)) {
        New-Item -Path $StageModule -ItemType Directory -Force > $null
        Copy-Item -Path $BuiltManifest, $BuiltModule -Destination $StageModule -Force
    }

    #EndRegion  [ Stage ]

    #Region     [ Targets ]

    Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Creating [ $($Target -join ' | ') ]"

    foreach ($Item in $Target) {

        if ($Item -eq 'Zip') {

            $ZipPath = Join-Path -Path $OutputPath -ChildPath "$ModuleName-$Version.zip"

            if ($PSCmdlet.ShouldProcess($ZipPath, 'Create the zip')) {

                Add-Type -AssemblyName System.IO.Compression.FileSystem
                if (Test-Path -Path $ZipPath -PathType Leaf) { Remove-Item -Path $ZipPath -Force }

                # Entries are added manually so the paths use forward slashes on every platform & PowerShell version
                $Zip = [System.IO.Compression.ZipFile]::Open($ZipPath, [System.IO.Compression.ZipArchiveMode]::Create)
                try {
                    foreach ($File in Get-ChildItem -Path $StageModule -File) {
                        $null = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($Zip, $File.FullName, "$ModuleName/$($File.Name)", [System.IO.Compression.CompressionLevel]::Optimal)
                    }
                }
                finally { $Zip.Dispose() }

                Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Created [ $ZipPath ]"

                [PSCustomObject]@{
                    Target      = 'Zip'
                    Path        = $ZipPath
                    Published   = $false
                }

            }

        }

        if ($Item -eq 'Package') {

            $NupkgPath  = $null
            $Published  = $false

            if ($PSCmdlet.ShouldProcess($OutputPath, 'Create the nupkg')) {

                Get-ChildItem -Path $OutputPath -Filter "$ModuleName.$Version*.nupkg" -File -ErrorAction SilentlyContinue | Remove-Item -Force

                $CompressParams = @{
                    Path            = $StageModule
                    DestinationPath = $OutputPath
                    PassThru        = $true
                    ErrorAction     = 'Stop'
                }
                $Nupkg = Compress-PSResource @CompressParams | Select-Object -First 1

                if (-not $Nupkg) { $Nupkg = Get-ChildItem -Path $OutputPath -Filter "$ModuleName.*.nupkg" -File | Sort-Object -Property LastWriteTime -Descending | Select-Object -First 1 }
                if (-not $Nupkg) { throw "Compress-PSResource did not create a nupkg in [ $OutputPath ]" }

                $NupkgPath = $Nupkg.FullName
                Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Created [ $NupkgPath ]"

                if (-not $SkipPublish) {

                    if ($PSCmdlet.ShouldProcess($Repository, "Publish [ $ModuleName | $Version ]")) {

                        $PublishRepository = $Repository

                        if ($RepositoryUri) {
                            $RepositoryName = "Celerium-Publish-$([guid]::NewGuid().ToString('N'))"
                            Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Registering the temporary repository [ $RepositoryName ] for [ $($RepositoryUri.AbsoluteUri) ]"
                            Register-PSResourceRepository -Name $RepositoryName -Uri $RepositoryUri.AbsoluteUri -Trusted -ErrorAction Stop
                            $PublishRepository = $RepositoryName
                        }
                        elseif (-not (Get-PSResourceRepository -Name $Repository -ErrorAction SilentlyContinue)) {
                            throw "The repository [ $Repository ] is not registered, run Register-PSResourceRepository -PSGallery or use a feed URI"
                        }

                        Publish-PSResource -NupkgPath $NupkgPath -Repository $PublishRepository -ApiKey $ApiKey -ErrorAction Stop

                        $Published = $true
                        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Published [ $ModuleName | $Version ] to [ $Repository ]"

                    }

                }

                [PSCustomObject]@{
                    Target      = 'Package'
                    Path        = $NupkgPath
                    Published   = $Published
                }

            }

        }

    }

    #EndRegion  [ Targets ]

}
catch {
    $Message = if ($ApiKey) { $_.Exception.Message.Replace($ApiKey, '[ REDACTED ]') } else { $_.Exception.Message }
    Write-Error $Message
    exit 1
}
finally {

    if ($RepositoryName) {
        Unregister-PSResourceRepository -Name $RepositoryName -ErrorAction SilentlyContinue
        Write-Verbose "Removed the temporary repository [ $RepositoryName ]"
    }

    if ($StagePath -and (Test-Path -Path $StagePath)) { Remove-Item -Path $StagePath -Recurse -Force -ErrorAction SilentlyContinue }

}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)
