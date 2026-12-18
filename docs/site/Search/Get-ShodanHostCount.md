---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHostCount.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanHostCount
---

# Get-ShodanHostCount

## SYNOPSIS

Searches Shodan and returns only the number of matching results

## SYNTAX

### Index (Default)

```
Get-ShodanHostCount [-Query] <string> [-Facets <string[]>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanHostCount cmdlet behaves identical to Search-ShodanHost with the only
difference that it does not return any host results.
It only returns the total number
of results that matched the query & any facet information that was requested

This cmdlet does not consume query credits

Combining filters or quoted phrases with uppercase AND\OR & parentheses is only available
to Corporate and Enterprise plans

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanHostCount -Query 'apache country:DE'
```

Returns the total number of Apache web servers located in Germany

### EXAMPLE 2

```powershell
Get-ShodanHostCount -Query 'apache' -Facets 'country:5', 'org'
```

Returns the total number of Apache web servers with the top 5 countries & the top organizations

## PARAMETERS

### -Facets

The properties to get summary information on

A property can be in the format of "property:count", where count is the number of
facets that are returned for the property.
Example: 'country:100' returns the top 100 countries

```yaml
Type: System.String[]
DefaultValue: ''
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

### -Query

The Shodan search query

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

Endpoint : GET /shodan/host/count


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHostCount.html)
