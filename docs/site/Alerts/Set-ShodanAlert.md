---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/Set-ShodanAlert.html
Locale: en-US
Module Name: Celerium.Shodan
parent: POST
PlatyPS schema version: 2024-05-01
title: Set-ShodanAlert
---

# Set-ShodanAlert

## SYNOPSIS

Changes the monitored IP addresses of a network alert

## SYNTAX

### __AllParameterSets

```
Set-ShodanAlert [-Id] <string> [-IPAddress] <string[]> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-ShodanAlert cmdlet replaces the IP addresses & network ranges that are
monitored by an existing network alert

The IP addresses that are provided replace the current list of monitored
IP addresses.
Use Get-ShodanAlert to review the current list

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ShodanAlert -Id 'ABCDEFGHIJKLMNOP' -IPAddress '8.8.8.8', '1.1.1.1'
```

Changes the network alert ABCDEFGHIJKLMNOP to monitor 8.8.8.8 & 1.1.1.1

### EXAMPLE 2

```powershell
Set-ShodanAlert -Id 'ABCDEFGHIJKLMNOP' -IPAddress '203.0.113.0/24' -WhatIf
```

Shows the request that would change the network alert to monitor 203.0.113.0/24, nothing is sent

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

The ID of the network alert to change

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

### -IPAddress

The IP addresses or network ranges (CIDR notation) to monitor

Example: '198.51.100.10', '203.0.113.0/24'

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

Endpoint : POST /shodan/alert/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/Set-ShodanAlert.html)
