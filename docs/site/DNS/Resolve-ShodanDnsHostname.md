---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: DNS
HelpUri: https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsHostname.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Resolve-ShodanDnsHostname
---

# Resolve-ShodanDnsHostname

## SYNOPSIS

Looks up the IP addresses of hostnames

## SYNTAX

### Index (Default)

```
Resolve-ShodanDnsHostname [-Hostname] <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Resolve-ShodanDnsHostname cmdlet looks up the IP address for the provided
list of hostnames

## EXAMPLES

### EXAMPLE 1

```powershell
Resolve-ShodanDnsHostname -Hostname 'google.com', 'bing.com'
```

Returns the IP addresses of google.com & bing.com

## PARAMETERS

### -Hostname

The hostnames to look up

Example: 'google.com', 'bing.com'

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

Endpoint : GET /dns/resolve


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/DNS/Resolve-ShodanDnsHostname.html)
