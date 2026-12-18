---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Notifiers
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifierProvider.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanNotifierProvider
---

# Get-ShodanNotifierProvider

## SYNOPSIS

Gets the notifier providers that are available

## SYNTAX

### __AllParameterSets

```
Get-ShodanNotifierProvider [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanNotifierProvider cmdlet returns the providers that can be used to
create a notifier, for example email, & the arguments that each provider requires

The provider names are used by the Provider parameter of New-ShodanNotifier

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanNotifierProvider
```

Returns all notifier providers & the arguments that each provider requires

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /notifier/provider


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifierProvider.html)
