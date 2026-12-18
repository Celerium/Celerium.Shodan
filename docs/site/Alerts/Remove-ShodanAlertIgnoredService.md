---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertIgnoredService.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanAlertIgnoredService
---

# Remove-ShodanAlertIgnoredService

## SYNOPSIS

Stops ignoring a service for a trigger of a network alert

## SYNTAX

### __AllParameterSets

```
Remove-ShodanAlertIgnoredService [-Id] <string> [-Trigger] <string> [-Service] <string> [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanAlertIgnoredService cmdlet removes a service from the ignore list of a
trigger on a network alert.
Shodan sends notifications again when the trigger
matches the service

The service is defined by an IP address & a port.
Use Get-ShodanAlertTrigger to list the trigger names

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanAlertIgnoredService -Id 'ABCDEFGHIJKLMNOP' -Trigger 'open_database' -Service '1.1.1.1:80'
```

Stops ignoring the service 1.1.1.1:80 for the open_database trigger of the network alert ABCDEFGHIJKLMNOP

### EXAMPLE 2

```powershell
Remove-ShodanAlertIgnoredService -Id 'ABCDEFGHIJKLMNOP' -Trigger 'open_database' -Service '1.1.1.1:80' -WhatIf
```

Shows the request that would stop ignoring the service, nothing is sent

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

### -Service

The service to stop ignoring in the format ip:port

Example: '1.1.1.1:80'

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Trigger

The name of the trigger that ignores the service

Use Get-ShodanAlertTrigger to list the trigger names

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

Endpoint : DELETE /shodan/alert/{id}/trigger/{trigger}/ignore/{service}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertIgnoredService.html)
