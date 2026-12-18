---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanBaseURI.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanBaseURI
---

# Get-ShodanBaseURI

## SYNOPSIS

Shows the base URI of the Shodan REST API or the Shodan InternetDB API

## SYNTAX

### Index (Default)

```
Get-ShodanBaseURI [[-Api] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanBaseURI cmdlet shows the base URI of the Shodan REST API or
the Shodan InternetDB API from the global variable

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanBaseURI
```

Shows the base URI of the Shodan REST API

### EXAMPLE 2

```powershell
Get-ShodanBaseURI -Api InternetDB
```

Shows the base URI of the Shodan InternetDB API

## PARAMETERS

### -Api

Defines which Shodan API base URI is returned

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

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanBaseURI.html)
