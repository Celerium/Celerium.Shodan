---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlertTrigger.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanAlertTrigger
---

# Get-ShodanAlertTrigger

## SYNOPSIS

Gets the triggers that are available for network alerts

## SYNTAX

### __AllParameterSets

```
Get-ShodanAlertTrigger [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanAlertTrigger cmdlet returns the list of triggers that can be
enabled on a network alert, including the name & a description of each trigger

The trigger names are used by Enable-ShodanAlertTrigger, Disable-ShodanAlertTrigger,
Add-ShodanAlertIgnoredService, & Remove-ShodanAlertIgnoredService

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanAlertTrigger
```

Returns all triggers that are available for network alerts

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /shodan/alert/triggers


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlertTrigger.html)
