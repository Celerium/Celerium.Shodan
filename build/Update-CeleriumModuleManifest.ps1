<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Update-CeleriumModuleManifest.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@celerium.org

    TODO:

.SYNOPSIS
    Synchronizes the module manifest with the private & public function files

.DESCRIPTION
    The Update-CeleriumModuleManifest script synchronizes the NestedModules, FunctionsToExport,
    & AliasesToExport values of the source module manifest (<ModuleName>\<ModuleName>.psd1)
    with the .ps1 files in the Private & Public folders of the module.

        NestedModules       - Every .ps1 file as a relative path with forward slashes
                              (Private/<Folder>/<File>.ps1 & Public/<Folder>/<File>.ps1)
                              Scripts without a function such as Initialize-ShodanModuleSettings.ps1 are included
        FunctionsToExport   - Every function defined in the .ps1 files (found by parsing the files, nothing is run)
        AliasesToExport     - Every alias defined with a function level [Alias()] attribute

    All lists are sorted (ordinal). Only those three blocks of the manifest are replaced, the rest
    of the file (comments, formatting, & other values) is left as is. The manifest is only written
    when something changed.

.PARAMETER ModuleName
    The name of the module to update

    Default value: Celerium.Shodan

.PARAMETER ModulePath
    The folder of the module source (the folder that contains the Private & Public folders)

    Default value: the <ModuleName> folder in the root of the repository

.EXAMPLE
    ./build/Update-CeleriumModuleManifest.ps1 -Verbose

    Updates NestedModules, FunctionsToExport, & AliasesToExport in Celerium.Shodan\Celerium.Shodan.psd1

.EXAMPLE
    ./build/Update-CeleriumModuleManifest.ps1 -WhatIf

    Shows if the manifest would be changed without writing the file

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

    Path, Changed, & the number of NestedModules, FunctionsToExport, & AliasesToExport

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
        [string]$ModulePath
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Helper Functions ]

function Format-ManifestList {
    # Returns the value of a manifest array such as @( 'A', 'B' ) using the existing indentation
    param ([string[]]$Item, [string]$HeadIndent, [string]$ItemIndent, [string]$NewLine)

    if (@($Item).Count -eq 0) { return '@()' }

    $Lines = foreach ($Entry in $Item) { "$ItemIndent'$($Entry.Replace("'", "''"))'" }
    return "@($NewLine$($Lines -join ",$NewLine")$NewLine$HeadIndent)"
}

function Format-ManifestText {
    # Replaces the array of an uncommented manifest key & keeps everything else in the text
    param ([string]$Text, [string]$Key, [string[]]$Item, [string]$NewLine)

    $Pattern = "(?m)^(?<Indent>[ \t]*)$([regex]::Escape($Key))[ \t]*=[ \t]*@\((?<Body>(?:[^)'""]|'[^']*'|""[^""]*"")*)\)"
    $Matched = [regex]::Match($Text, $Pattern)
    if (-not $Matched.Success) { throw "The manifest does not have an uncommented [ $Key ] array" }

    $HeadIndent = $Matched.Groups['Indent'].Value
    $ItemIndent = $HeadIndent + '    '
    $FirstItem  = [regex]::Match($Matched.Groups['Body'].Value, "(?m)^([ \t]+)['""]")
    if ($FirstItem.Success) { $ItemIndent = $FirstItem.Groups[1].Value }

    $Value = Format-ManifestList -Item $Item -HeadIndent $HeadIndent -ItemIndent $ItemIndent -NewLine $NewLine
    $Block = "$HeadIndent$Key = $Value"

    return $Text.Substring(0, $Matched.Index) + $Block + $Text.Substring($Matched.Index + $Matched.Length)
}

function ConvertTo-OrdinalSorted {
    param ([string[]]$Item)

    $Set    = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
    foreach ($Entry in $Item) { $null = $Set.Add($Entry) }

    $Sorted = [string[]]::new($Set.Count)
    $Set.CopyTo($Sorted)
    [System.Array]::Sort($Sorted, [System.StringComparer]::Ordinal)

    return , $Sorted
}

#EndRegion  [ Helper Functions ]

try {

    #Region     [ Prerequisites ]

    Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Finding the module files"

    $RootPath = Split-Path -Path $PSScriptRoot -Parent
    if (-not $ModulePath) { $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName }

    $ModuleFullPath = (Resolve-Path -Path $ModulePath -ErrorAction Stop).Path.TrimEnd('\', '/')

    $ManifestPath = Join-Path -Path $ModuleFullPath -ChildPath "$ModuleName.psd1"
    if (-not (Test-Path -Path $ManifestPath -PathType Leaf)) { throw "The module manifest was not found at [ $ManifestPath ]" }

    $Files = foreach ($Folder in 'Private', 'Public') {
        $FolderPath = Join-Path -Path $ModuleFullPath -ChildPath $Folder
        if (Test-Path -Path $FolderPath -PathType Container) { Get-ChildItem -Path $FolderPath -Filter '*.ps1' -File -Recurse }
    }

    #EndRegion  [ Prerequisites ]

    #Region     [ Parse ]

    Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Parsing [ $(@($Files).Count) ] files"

    $NestedModules  = [System.Collections.Generic.List[string]]::new()
    $Functions      = [System.Collections.Generic.List[string]]::new()
    $Aliases        = [System.Collections.Generic.List[string]]::new()

    foreach ($File in $Files) {

        $RelativePath = $File.FullName.Substring($ModuleFullPath.Length).TrimStart('\', '/').Replace('\', '/')
        $NestedModules.Add($RelativePath)

        $Tokens = $null
        $Errors = $null
        $Ast    = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$Tokens, [ref]$Errors)
        if ($Errors -and @($Errors).Count -gt 0) { throw "[ $RelativePath ] has a parse error - $($Errors[0].Message)" }

        # Only functions at the file level are exported, nested functions are not
        $FunctionAsts = $Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)

        foreach ($FunctionAst in $FunctionAsts) {

            if ($Functions.Contains($FunctionAst.Name)) { Write-Warning "The function [ $($FunctionAst.Name) ] is defined more than once, found again in [ $RelativePath ]" }
            $Functions.Add($FunctionAst.Name)

            if ($FunctionAst.Body.ParamBlock) {
                foreach ($Attribute in $FunctionAst.Body.ParamBlock.Attributes) {
                    if ($Attribute.TypeName.Name -ne 'Alias') { continue }
                    foreach ($Argument in $Attribute.PositionalArguments) {
                        if ($Argument -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $Aliases.Add($Argument.Value) }
                    }
                }
            }

        }

    }

    $NestedModules  = ConvertTo-OrdinalSorted -Item $NestedModules
    $Functions      = ConvertTo-OrdinalSorted -Item $Functions
    $Aliases        = ConvertTo-OrdinalSorted -Item $Aliases

    #EndRegion  [ Parse ]

    #Region     [ Update ]

    Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Updating [ $ManifestPath ]"

    $Bytes      = [System.IO.File]::ReadAllBytes($ManifestPath)
    $HasBom     = $Bytes.Length -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF
    $Original   = [System.IO.File]::ReadAllText($ManifestPath)
    $FirstLineFeed = $Original.IndexOf("`n")
    $NewLine    = if ($FirstLineFeed -gt 0 -and $Original[$FirstLineFeed - 1] -eq "`r") { "`r`n" } else { "`n" }

    $Updated = Format-ManifestText -Text $Original -Key 'NestedModules'     -Item $NestedModules -NewLine $NewLine
    $Updated = Format-ManifestText -Text $Updated  -Key 'FunctionsToExport' -Item $Functions     -NewLine $NewLine
    $Updated = Format-ManifestText -Text $Updated  -Key 'AliasesToExport'   -Item $Aliases       -NewLine $NewLine

    $Changed = $Updated -cne $Original

    if ($Changed) {
        if ($PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {
            [System.IO.File]::WriteAllText($ManifestPath, $Updated, [System.Text.UTF8Encoding]::new($HasBom))
        }
    }
    else { Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $ManifestPath ] is already up to date" }

    #EndRegion  [ Update ]

}
catch {
    Write-Error $_
    exit 1
}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

[PSCustomObject]@{
    Path                = $ManifestPath
    Changed             = $Changed
    NestedModules       = @($NestedModules).Count
    FunctionsToExport   = @($Functions).Count
    AliasesToExport     = @($Aliases).Count
}
