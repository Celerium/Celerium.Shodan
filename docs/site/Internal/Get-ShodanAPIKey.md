---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanAPIKey.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanAPIKey
---

# Get-ShodanAPIKey

## SYNOPSIS

Gets the Shodan API key

## SYNTAX

### Index (Default)

```
Get-ShodanAPIKey [-AsPlainText] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanAPIKey cmdlet gets the Shodan API key from
the global variable and returns it

By default the API key is returned as a SecureString

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanAPIKey
```

Gets the API key and returns it as a SecureString

### EXAMPLE 2

```powershell
Get-ShodanAPIKey -AsPlainText
```

Gets the API key and returns it as plain text

## PARAMETERS

### -AsPlainText

Decrypt and return the API key in plain text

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

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanAPIKey.html)
