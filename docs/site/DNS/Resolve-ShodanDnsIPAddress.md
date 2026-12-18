---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: DNS
HelpUri: https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsIPAddress.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Resolve-ShodanDnsIPAddress
---

# Resolve-ShodanDnsIPAddress

## SYNOPSIS

Looks up the hostnames that are defined for IP addresses

## SYNTAX

### Index (Default)

```
Resolve-ShodanDnsIPAddress [-IPAddress] <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Resolve-ShodanDnsIPAddress cmdlet looks up the hostnames that have been
defined for the given list of IP addresses (reverse DNS lookup)

## EXAMPLES

### EXAMPLE 1

```powershell
Resolve-ShodanDnsIPAddress -IPAddress '74.125.227.230', '204.79.197.200'
```

Returns the hostnames that are defined for the IP addresses 74.125.227.230 & 204.79.197.200

## PARAMETERS

### -IPAddress

The IP addresses to look up

Example: '74.125.227.230', '204.79.197.200'

```yaml
Type: System.String[]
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /dns/reverse


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsIPAddress.html)
