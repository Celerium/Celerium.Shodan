---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertNotifier.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanAlertNotifier
---

# Remove-ShodanAlertNotifier

## SYNOPSIS

Removes a notifier from a network alert

## SYNTAX

### __AllParameterSets

```
Remove-ShodanAlertNotifier [-Id] <string> [-NotifierId] <string> [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanAlertNotifier cmdlet removes a notifier from a network alert.
Shodan
no longer sends the notifications of the network alert using the notifier

The notifier itself is not deleted.
Use Remove-ShodanNotifier to delete a notifier

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default'
```

Removes the notifier default from the network alert ABCDEFGHIJKLMNOP

### EXAMPLE 2

```powershell
Remove-ShodanAlertNotifier -Id 'ABCDEFGHIJKLMNOP' -NotifierId 'default' -WhatIf
```

Shows the request that would remove the notifier from the network alert, nothing is sent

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

### -NotifierId

The ID of the notifier to remove from the network alert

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

Endpoint : DELETE /shodan/alert/{id}/notifier/{notifier_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlertNotifier.html)
