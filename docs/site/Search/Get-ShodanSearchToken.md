---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchToken.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanSearchToken
---

# Get-ShodanSearchToken

## SYNOPSIS

Breaks a search query into tokens

## SYNTAX

### Index (Default)

```
Get-ShodanSearchToken [-Query] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanSearchToken cmdlet determines which filters are being used by the
query string & what parameters were provided to the filters

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanSearchToken -Query 'apache country:DE'
```

Returns the filters & the parameters that are used by the query apache country:DE

## PARAMETERS

### -Query

The Shodan search query to break into tokens

Filters can be provided inside the query using a "filter:value" format
Example: 'apache country:DE'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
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

Endpoint : GET /shodan/host/search/tokens


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchToken.html)
