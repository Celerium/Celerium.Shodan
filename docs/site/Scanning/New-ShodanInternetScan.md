---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Scanning
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanInternetScan.html
Locale: en-US
Module Name: Celerium.Shodan
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ShodanInternetScan
---

# New-ShodanInternetScan

## SYNOPSIS

Requests Shodan to crawl the Internet for a specific port and protocol

## SYNTAX

### Create (Default)

```
New-ShodanInternetScan [-Port] <int> [-Protocol] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-ShodanInternetScan cmdlet requests Shodan to crawl the Internet for a specific port

This cmdlet is restricted to security researchers & companies with a Shodan Enterprise Data license.
Access is restricted to prevent abuse

Use Get-ShodanProtocol to get the list of supported protocols

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ShodanInternetScan -Port 80 -Protocol 'http'
```

Requests Shodan to crawl the Internet for the port 80 using the http protocol

### EXAMPLE 2

```powershell
New-ShodanInternetScan -Port 443 -Protocol 'https' -WhatIf
```

Shows the request that would crawl the Internet for the port 443 using the https protocol, nothing is sent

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

### -Port

The port that Shodan should crawl the Internet for

Allowed values: 1 - 65535

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Protocol

The name of the protocol that is used to interrogate the port

Use Get-ShodanProtocol for a list of the supported protocols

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

## OUTPUTS

## NOTES

Endpoint : POST /shodan/scan/internet


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanInternetScan.html)
