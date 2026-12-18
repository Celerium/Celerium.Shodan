---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlert.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanAlert
---

# Get-ShodanAlert

## SYNOPSIS

Gets the network alerts of the account

## SYNTAX

### List (Default)

```
Get-ShodanAlert [<CommonParameters>]
```

### ById

```
Get-ShodanAlert [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanAlert cmdlet returns the network alerts that have been created
by the account, including the monitored IP addresses, the enabled triggers,
& the notifiers

By default all network alerts are returned.
Use the Id parameter to return a
single network alert

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanAlert
```

Returns all network alerts of the account

### EXAMPLE 2

```powershell
Get-ShodanAlert -Id 'ABCDEFGHIJKLMNOP'
```

Returns the network alert with the ID ABCDEFGHIJKLMNOP

### EXAMPLE 3

```powershell
Get-ShodanAlert | Get-ShodanAlert
```

Returns the details of every network alert by passing the ID of each network alert in the pipeline

## PARAMETERS

### -Id

The ID of the network alert to return

The ID is returned by New-ShodanAlert & by Get-ShodanAlert without an Id

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /shodan/alert/info
Endpoint : GET /shodan/alert/{id}/info


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Get-ShodanAlert.html)
