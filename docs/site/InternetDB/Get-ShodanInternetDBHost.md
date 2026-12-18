---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: InternetDB
HelpUri: https://celerium.github.io/Celerium.Shodan/site/InternetDB/Get-ShodanInternetDBHost.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanInternetDBHost
---

# Get-ShodanInternetDBHost

## SYNOPSIS

Gets the quick host information of an IP address from Shodan InternetDB

## SYNTAX

### Index (Default)

```
Get-ShodanInternetDBHost [-IPAddress] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanInternetDBHost cmdlet returns the open ports, hostnames, CPEs, tags, &
vulnerabilities of an IP address using the Shodan InternetDB API

InternetDB is free & does not need an API key

A 404 error means that no information is available for the IP address

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanInternetDBHost -IPAddress '8.8.8.8'
```

Returns the open ports, hostnames, CPEs, tags, & vulnerabilities of the host 8.8.8.8

### EXAMPLE 2

```powershell
'8.8.8.8', '1.1.1.1' | Get-ShodanInternetDBHost
```

Returns the InternetDB information of every host in the pipeline

## PARAMETERS

### -IPAddress

The host IP address to look up

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- ip_str
- ip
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

Endpoint : GET /{ip} (InternetDB API)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/InternetDB/Get-ShodanInternetDBHost.html)
