---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Scanning
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanScan.html
Locale: en-US
Module Name: Celerium.Shodan
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ShodanScan
---

# New-ShodanScan

## SYNOPSIS

Requests Shodan to crawl an IP address or network range

## SYNTAX

### ByIPAddress (Default)

```
New-ShodanScan [-IPAddress] <string[]> [-WhatIf] [-Confirm] [<CommonParameters>]
```

### ByService

```
New-ShodanScan -Service <hashtable> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-ShodanScan cmdlet requests Shodan to crawl the defined IP addresses, network
ranges (CIDR notation), or services

This cmdlet uses API scan credits: 1 IP consumes 1 scan credit.
A paid API plan
(either one-time payment or subscription) is required to use this cmdlet

Two parameter sets are available

    ByIPAddress (default)
        - The IP addresses & network ranges are sent as a comma separated list

    ByService
        - A hashtable defines the services that should be scanned for every IP address or
          network range.
A service is defined as an array of a port & a protocol

Use Get-ShodanScan with the returned scan ID to check the progress of the scan

This is a write function.
It changes data in Shodan.
Use -WhatIf to see the request without sending it

## EXAMPLES

### EXAMPLE 1

```powershell
New-ShodanScan -IPAddress '198.51.100.1', '203.0.113.0/24'
```

Requests Shodan to crawl the IP address 198.51.100.1 & the network range 203.0.113.0/24

### EXAMPLE 2

```powershell
New-ShodanScan -Service @{ '198.51.100.1' = @( @(53, 'dns-udp'), @(443, 'https') ) }
```

Requests Shodan to scan the port 53 using dns-udp & the port 443 using https on the IP address 198.51.100.1

### EXAMPLE 3

```powershell
New-ShodanScan -IPAddress '198.51.100.1' -WhatIf
```

Shows the request that would request Shodan to crawl 198.51.100.1, nothing is sent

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

### -IPAddress

The IP addresses or network ranges (CIDR notation) that should get crawled

Example: '198.51.100.1', '203.0.113.0/24'

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByIPAddress
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Service

A hashtable of the services that should get scanned

The key is an IP address or network range (CIDR notation) & the value is an array of services,
where a service is an array of a port & a protocol.
The hashtable is sent as compressed JSON

Example: @{ '198.51.100.1' = @( @(53, 'dns-udp'), @(443, 'https') ) }

A single service must be wrapped in an array, such as @{ '198.51.100.1' = @( ,@(443, 'https') ) }

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByService
  Position: Named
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

Endpoint : POST /shodan/scan


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Scanning/New-ShodanScan.html)
