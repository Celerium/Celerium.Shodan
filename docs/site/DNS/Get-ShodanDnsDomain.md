---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: DNS
HelpUri: https://celerium.github.io/Celerium.Shodan/site/DNS/Get-ShodanDnsDomain.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanDnsDomain
---

# Get-ShodanDnsDomain

## SYNOPSIS

Gets all the subdomains and other DNS entries of a domain

## SYNTAX

### Index (Default)

```
Get-ShodanDnsDomain [-Domain] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanDnsDomain cmdlet returns all the subdomains & other DNS entries
for the given domain

This cmdlet uses 1 query credit per lookup

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanDnsDomain -Domain 'cnn.com'
```

Returns the subdomains & the DNS entries of cnn.com

## PARAMETERS

### -Domain

The domain name to look up

Example: 'cnn.com'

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

Endpoint : GET /dns/domain/{domain}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/DNS/Get-ShodanDnsDomain.html)
