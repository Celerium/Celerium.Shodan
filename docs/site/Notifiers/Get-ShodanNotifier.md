---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Notifiers
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifier.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanNotifier
---

# Get-ShodanNotifier

## SYNOPSIS

Gets the notifiers of the account

## SYNTAX

### List (Default)

```
Get-ShodanNotifier [<CommonParameters>]
```

### ById

```
Get-ShodanNotifier [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanNotifier cmdlet returns the notifiers that have been created by the
account.
Notifiers define how Shodan notifies you about the network alerts,
for example by email or by a chat service

By default all notifiers are returned.
Use the Id parameter to return a single notifier

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanNotifier
```

Returns all notifiers of the account

### EXAMPLE 2

```powershell
Get-ShodanNotifier -Id 'default'
```

Returns the notifier with the ID default

## PARAMETERS

### -Id

The ID of the notifier to return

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

Endpoint : GET /notifier
Endpoint : GET /notifier/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Notifiers/Get-ShodanNotifier.html)
