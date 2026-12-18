---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFilter.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanSearchFilter
---

# Get-ShodanSearchFilter

## SYNOPSIS

Gets all the search filters that can be used when searching

## SYNTAX

### Index (Default)

```
Get-ShodanSearchFilter [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanSearchFilter cmdlet returns a list of search filters that can be used
in the search query of Search-ShodanHost & Get-ShodanHostCount

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanSearchFilter
```

Returns the list of all the filters that can be used in a search query

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/host/search/filters


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFilter.html)
