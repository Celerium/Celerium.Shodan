---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Search-ShodanHost.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Search-ShodanHost
---

# Search-ShodanHost

## SYNOPSIS

Searches Shodan using the same query syntax as the website

## SYNTAX

### Index (Default)

```
Search-ShodanHost [-Query] <string> [-Facets <string[]>] [-Page <int>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Search-ShodanHost cmdlet searches Shodan using the same query syntax as the website
and can use facets to get summary information for different properties

This cmdlet may use API query credits.
1 query credit is deducted when:
    - The search query contains a filter
    - Results past the 1st page are requested using the Page parameter.
For every 100
      results past the 1st page, 1 query credit is deducted

Combining filters or quoted phrases with uppercase AND\OR & parentheses is only available
to Corporate and Enterprise plans

Use Get-ShodanHostCount to get the number of results without using query credits

## EXAMPLES

### EXAMPLE 1

```powershell
Search-ShodanHost -Query 'apache'
```

Returns the first 100 results of the search for apache

### EXAMPLE 2

```powershell
Search-ShodanHost -Query 'apache country:DE' -Facets 'port', 'org:10' -Page 2
```

Returns the second page of Apache web servers located in Germany with facets for the ports & the top 10 organizations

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

### -Page

The page number used to page through the results 100 at a time

The default is 1.
Past page 100, pages must be requested in order

```yaml
Type: System.Int32
DefaultValue: 0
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

Endpoint : GET /shodan/host/search


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Search-ShodanHost.html)
