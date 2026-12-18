---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Scanning
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanPort.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanPort
---

# Get-ShodanPort

## SYNOPSIS

Gets all the ports that Shodan is crawling on the Internet

## SYNTAX

### Index (Default)

```
Get-ShodanPort [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanPort cmdlet returns a list of port numbers that the Shodan crawlers
are looking for

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanPort
```

Returns the list of all the ports that Shodan is crawling on the Internet

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/ports


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanPort.html)
