---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Organization
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Organization/Add-ShodanOrganizationMember.html
Locale: en-US
Module Name: Celerium.Shodan
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-ShodanOrganizationMember
---

# Add-ShodanOrganizationMember

## SYNOPSIS

Adds a Shodan user to the organization

## SYNTAX

### Add (Default)

```
Add-ShodanOrganizationMember [-User] <string> [-Notify] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Add-ShodanOrganizationMember cmdlet adds a Shodan user to the organization
and upgrades them

This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Add-ShodanOrganizationMember -User 'user@example.com'
```

Adds the Shodan user user@example.com to the organization

### EXAMPLE 2

```powershell
Add-ShodanOrganizationMember -User 'user@example.com' -Notify -WhatIf
```

Shows the request that would add the user to the organization & send an email notification, nothing is sent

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

### -Notify

Sends an email notification to the user

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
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

### -User

The username or email of the Shodan user

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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

Endpoint : PUT /org/member/{user}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Organization/Add-ShodanOrganizationMember.html)
