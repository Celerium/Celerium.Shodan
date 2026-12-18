---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Search
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHost.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanHost
---

# Get-ShodanHost

## SYNOPSIS

Gets all services that have been found on a host IP address

## SYNTAX

### Index (Default)

```
Get-ShodanHost [-IPAddress] <string> [-History] [-Minify] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanHost cmdlet returns all services that have been found on the
given host IP address, such as the open ports, banners, hostnames, location,
& vulnerabilities

By default only the most recent banner of every service is returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanHost -IPAddress '8.8.8.8'
```

Returns all services that have been found on the host 8.8.8.8

### EXAMPLE 2

```powershell
'8.8.8.8', '1.1.1.1' | Get-ShodanHost -Minify
```

Returns the list of ports and the general host information of every host in the pipeline

### EXAMPLE 3

```powershell
Get-ShodanHost -IPAddress '8.8.8.8' -History
```

Returns all historical banners of the host 8.8.8.8

## PARAMETERS

### -History

Returns all historical banners of the host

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

### -Minify

Only returns the list of ports and the general host information, no banners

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

Endpoint : GET /shodan/host/{ip}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Search/Get-ShodanHost.html)
