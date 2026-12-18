---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Notifiers
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Notifiers/Set-ShodanNotifier.html
Locale: en-US
Module Name: Celerium.Shodan
parent: PUT
PlatyPS schema version: 2024-05-01
title: Set-ShodanNotifier
---

# Set-ShodanNotifier

## SYNOPSIS

Changes the arguments of a notifier

## SYNTAX

### __AllParameterSets

```
Set-ShodanNotifier [-Id] <string> [-To] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-ShodanNotifier cmdlet changes the arguments that are used by the provider of
a notifier, for example the email address of an email notifier

Use Get-ShodanNotifierProvider to list the arguments that each provider requires

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ShodanNotifier -Id 'default' -To 'security@example.com'
```

Changes the notifier default to send to security@example.com

### EXAMPLE 2

```powershell
Set-ShodanNotifier -Id 'default' -To 'security@example.com' -WhatIf
```

Shows the request that would change the notifier, nothing is sent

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

### -Id

The ID of the notifier to change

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
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -To

The arguments that are required by the provider

Example: 'email@example.com'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : PUT /notifier/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Notifiers/Set-ShodanNotifier.html)
