---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Enable-ShodanAlertTrigger.html
Locale: en-US
Module Name: Celerium.Shodan
parent: PUT
PlatyPS schema version: 2024-05-01
title: Enable-ShodanAlertTrigger
---

# Enable-ShodanAlertTrigger

## SYNOPSIS

Enables one or more triggers on a network alert

## SYNTAX

### __AllParameterSets

```
Enable-ShodanAlertTrigger [-Id] <string> [-Trigger] <string[]> [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Enable-ShodanAlertTrigger cmdlet enables one or more triggers on a network alert

Shodan notifies you when it finds a service on a monitored network that matches
an enabled trigger.
Use Get-ShodanAlertTrigger to list the trigger names

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Enable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware'
```

Enables the malware trigger on the network alert ABCDEFGHIJKLMNOP

### EXAMPLE 2

```powershell
Enable-ShodanAlertTrigger -Id 'ABCDEFGHIJKLMNOP' -Trigger 'malware', 'new_service' -WhatIf
```

Shows the request that would enable the malware & new_service triggers on the network alert, nothing is sent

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

The ID of the network alert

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

### -Trigger

The names of the triggers to enable

The names are sent to Shodan as a comma separated list.
Use Get-ShodanAlertTrigger to list the trigger names

```yaml
Type: System.String[]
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

Endpoint : PUT /shodan/alert/{id}/trigger/{trigger}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Enable-ShodanAlertTrigger.html)
