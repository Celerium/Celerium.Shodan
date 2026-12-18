---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Scanning
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanProtocol.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanProtocol
---

# Get-ShodanProtocol

## SYNOPSIS

Gets all the protocols that can be used when performing on-demand Internet scans

## SYNTAX

### Index (Default)

```
Get-ShodanProtocol [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanProtocol cmdlet returns an object containing all the protocols that
can be used when launching an Internet scan with New-ShodanInternetScan

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanProtocol
```

Returns all the protocols that can be used when performing on-demand Internet scans

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/protocols


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanProtocol.html)
