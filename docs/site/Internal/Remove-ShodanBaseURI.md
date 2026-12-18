---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanBaseURI.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanBaseURI
---

# Remove-ShodanBaseURI

## SYNOPSIS

Removes the Shodan base URI global variable

## SYNTAX

### Destroy (Default)

```
Remove-ShodanBaseURI [[-Api] <string>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanBaseURI cmdlet removes the base URI of the Shodan REST API or
the Shodan InternetDB API from the global variable

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanBaseURI
```

Removes the base URI of the Shodan REST API from the global variable

### EXAMPLE 2

```powershell
Remove-ShodanBaseURI -Api InternetDB
```

Removes the base URI of the Shodan InternetDB API from the global variable

## PARAMETERS

### -Api

Defines which Shodan API base URI is removed

Allowed values:
'REST', 'InternetDB'

Default value: REST

```yaml
Type: System.String
DefaultValue: REST
SupportsWildcards: false
Aliases: []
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

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanBaseURI.html)
