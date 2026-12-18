---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Import-ShodanModuleSettings.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-ShodanModuleSettings
---

# Import-ShodanModuleSettings

## SYNOPSIS

Imports the Shodan base URIs, API key, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-ShodanModuleSettings [[-ShodanConfigPath] <string>] [[-ShodanConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-ShodanModuleSettings cmdlet imports the Shodan base URIs, API key, & JSON configuration
information stored in the Shodan configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Shodan

The SHODAN_API_KEY, SHODAN_BASE_URI, & SHODAN_INTERNETDB_BASE_URI environment variables are also
supported and take precedence over the values stored in the configuration file

When no base URI is found the default base URIs are used
    REST        - https://api.shodan.io
    InternetDB  - https://internetdb.shodan.io

## EXAMPLES

### EXAMPLE 1

```powershell
Import-ShodanModuleSettings
```

Validates that the configuration file created with the Export-ShodanModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the Shodan configuration file is:
    $env:USERPROFILE\Celerium.Shodan\config.psd1

### EXAMPLE 2

```powershell
Import-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -ShodanConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-ShodanModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the Shodan configuration file in this example is:
    C:\Celerium.Shodan\MyConfig.psd1

## PARAMETERS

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

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Import-ShodanModuleSettings.html)
