---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanModuleSettings.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanModuleSettings
---

# Remove-ShodanModuleSettings

## SYNOPSIS

Removes the stored Shodan configuration folder

## SYNTAX

### Destroy (Default)

```
Remove-ShodanModuleSettings [[-ShodanConfigPath] <string>] [-AndVariables] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanModuleSettings cmdlet removes the Shodan folder and its files
This cmdlet also has the option to remove sensitive Shodan variables as well

By default configuration files are stored in the following location and will be removed:
    $env:USERPROFILE\Celerium.Shodan

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanModuleSettings
```

Checks to see if the default configuration folder exists and removes it if it does

The default location of the Shodan configuration folder is:
    $env:USERPROFILE\Celerium.Shodan

### EXAMPLE 2

```powershell
Remove-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -AndVariables
```

Checks to see if the defined configuration folder exists and removes it if it does
If sensitive Shodan variables exist then they are removed as well

The location of the Shodan configuration folder in this example is:
    C:\Celerium.Shodan

## PARAMETERS

### -AndVariables

Define if sensitive Shodan variables should be removed as well

By default the variables are not removed

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -ShodanConfigPath

Define the location of the Shodan configuration folder

By default the configuration folder is located at:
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanModuleSettings.html)
