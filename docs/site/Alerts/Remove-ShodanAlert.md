---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlert.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanAlert
---

# Remove-ShodanAlert

## SYNOPSIS

Deletes a network alert

## SYNTAX

### __AllParameterSets

```
Remove-ShodanAlert [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanAlert cmdlet deletes a network alert.
Shodan stops monitoring
the IP addresses of the network alert & no longer sends notifications for it

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanAlert -Id 'ABCDEFGHIJKLMNOP'
```

Deletes the network alert ABCDEFGHIJKLMNOP

### EXAMPLE 2

```powershell
Get-ShodanAlert | Remove-ShodanAlert -WhatIf
```

Shows the requests that would delete every network alert of the account, nothing is sent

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

The ID of the network alert to delete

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

Endpoint : DELETE /shodan/alert/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Remove-ShodanAlert.html)
