---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Organization
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Organization/Remove-ShodanOrganizationMember.html
Locale: en-US
Module Name: Celerium.Shodan
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ShodanOrganizationMember
---

# Remove-ShodanOrganizationMember

## SYNOPSIS

Removes a member from the Shodan organization

## SYNTAX

### Remove (Default)

```
Remove-ShodanOrganizationMember [-User] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-ShodanOrganizationMember cmdlet removes & downgrades the provided member
from the organization

This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ShodanOrganizationMember -User 'user@example.com'
```

Removes & downgrades the Shodan user user@example.com from the organization

### EXAMPLE 2

```powershell
Remove-ShodanOrganizationMember -User 'user@example.com' -WhatIf
```

Shows the request that would remove the user from the organization, nothing is sent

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

Endpoint : DELETE /org/member/{user}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Organization/Remove-ShodanOrganizationMember.html)
