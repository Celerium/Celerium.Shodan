---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Alerts
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Alerts/New-ShodanAlert.html
Locale: en-US
Module Name: Celerium.Shodan
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ShodanAlert
---

# New-ShodanAlert

## SYNOPSIS

Creates a network alert to monitor a network range

## SYNTAX

### Create (Default)

```
New-ShodanAlert [-Name] <string> [-IPAddress] <string[]> [-Expires <int>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-ShodanAlert cmdlet creates a network alert that monitors the defined
IP addresses & network ranges

Shodan notifies you when it finds a service on a monitored network that matches an
enabled trigger.
Use Enable-ShodanAlertTrigger to enable triggers & Add-ShodanAlertNotifier
to define how you are notified

The number of IP addresses that can be monitored depends on the API plan

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ShodanAlert -Name 'DNS Alert' -IPAddress '8.8.8.8', '1.1.1.1'
```

Creates a network alert named DNS Alert that monitors 8.8.8.8 & 1.1.1.1

### EXAMPLE 2

```powershell
New-ShodanAlert -Name 'Office' -IPAddress '203.0.113.0/24' -Expires 86400 -WhatIf
```

Shows the request that would create a network alert that monitors 203.0.113.0/24 for one day, nothing is sent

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

### -Expires

The number of seconds that the alert should be active

By default the alert does not expire

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Name

The name to describe the network alert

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

Endpoint : POST /shodan/alert


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Alerts/New-ShodanAlert.html)
