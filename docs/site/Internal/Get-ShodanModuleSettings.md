---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanModuleSettings.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanModuleSettings
---

# Get-ShodanModuleSettings

## SYNOPSIS

Gets the saved Shodan configuration settings

## SYNTAX

### Index (Default)

```
Get-ShodanModuleSettings [[-ShodanConfigPath] <string>] [[-ShodanConfigFile] <string>]
 [-OpenConfigFile] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanModuleSettings cmdlet gets the saved Shodan configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Shodan

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-ShodanModuleSettings

The default location of the Shodan configuration file is:
    $env:USERPROFILE\Celerium.Shodan\config.psd1

### EXAMPLE 2

```powershell
Get-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -ShodanConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

The location of the Shodan configuration file in this example is:
    C:\Celerium.Shodan\MyConfig.psd1

## PARAMETERS

### -OpenConfigFile

Opens the Shodan configuration file

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases:
- OpenConfFile
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ShodanConfigFile

Define the name of the Shodan configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- ShodanConfFile
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ShodanConfigPath

Define the location to store the Shodan configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Shodan

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Shodan"}else{".Celerium.Shodan"}) )
SupportsWildcards: false
Aliases:
- ShodanConfPath
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

This function does not use an API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanModuleSettings.html)
