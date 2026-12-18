---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFacet.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanSearchFacet
---

# Get-ShodanSearchFacet

## SYNOPSIS

Gets all the search facets that can be used when searching

## SYNTAX

### Index (Default)

```
Get-ShodanSearchFacet [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanSearchFacet cmdlet returns a list of facets that can be used to get a
breakdown of the top values for a property

The facet names can be used with the Facets parameter of Search-ShodanHost & Get-ShodanHostCount

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanSearchFacet
```

Returns the list of all the facets that can be used when searching

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/host/search/facets


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanSearchFacet.html)
