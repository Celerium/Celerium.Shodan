---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: ApiStatus
HelpUri: https://celerium.github.io/Celerium.Shodan/site/ApiStatus/Get-ShodanApiInfo.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanApiInfo
---

# Get-ShodanApiInfo

## SYNOPSIS

Gets the API plan information of the API key

## SYNTAX

### Index (Default)

```
Get-ShodanApiInfo [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanApiInfo cmdlet returns information about the API plan that
belongs to the API key, such as the plan, the scan credits, & the query credits

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanApiInfo
```

Returns the API plan information of the API key

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /api-info


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/ApiStatus/Get-ShodanApiInfo.html)
