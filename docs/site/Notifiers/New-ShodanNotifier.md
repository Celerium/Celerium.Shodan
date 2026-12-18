---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Notifiers
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Notifiers/New-ShodanNotifier.html
Locale: en-US
Module Name: Celerium.Shodan
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ShodanNotifier
---

# New-ShodanNotifier

## SYNOPSIS

Creates a notifier

## SYNTAX

### __AllParameterSets

```
New-ShodanNotifier [-Provider] <string> [-Description <string>] [-To <string>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-ShodanNotifier cmdlet creates a notifier.
Notifiers define how Shodan
notifies you about the network alerts, for example by email or by a chat service

Use Get-ShodanNotifierProvider to list the providers & the arguments each provider requires.
Use Add-ShodanAlertNotifier to add the notifier to a network alert

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ShodanNotifier -Provider 'email' -Description 'Security team' -To 'security@example.com'
```

Creates an email notifier named Security team that sends to security@example.com

### EXAMPLE 2

```powershell
New-ShodanNotifier -Provider 'email' -To 'security@example.com' -WhatIf
```

Shows the request that would create an email notifier, nothing is sent

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Description

The description of the notifier

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Provider

The name of the provider as returned by Get-ShodanNotifierProvider

Example: 'email'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -To

The arguments that are required by the provider

Get-ShodanNotifierProvider lists the arguments of each provider

Example: 'email@example.com'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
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

## OUTPUTS

## NOTES

Endpoint : POST /notifier


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Notifiers/New-ShodanNotifier.html)
