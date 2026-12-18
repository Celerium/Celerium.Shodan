---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Directory
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Directory/Get-ShodanSavedQueryTag.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanSavedQueryTag
---

# Get-ShodanSavedQueryTag

## SYNOPSIS

Gets the most popular tags of the saved search queries

## SYNTAX

### Index (Default)

```
Get-ShodanSavedQueryTag [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanSavedQueryTag cmdlet returns a list of popular tags for the
search queries that users have saved in Shodan

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanSavedQueryTag
```

Returns the list of the most popular tags of the saved search queries

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/query/tags


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Directory/Get-ShodanSavedQueryTag.html)
