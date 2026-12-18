---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanBaseURI.html
Locale: en-US
Module Name: Celerium.Shodan
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-ShodanBaseURI
---

# Add-ShodanBaseURI

## SYNOPSIS

Sets the base URI for the Shodan REST API or the Shodan InternetDB API

## SYNTAX

### Set (Default)

```
Add-ShodanBaseURI [[-BaseURI] <string>] [-Api <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-ShodanBaseURI

## DESCRIPTION

The Add-ShodanBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

The Shodan REST API & the Shodan InternetDB API use different base URIs,
the Api parameter defines which base URI is set

Only the scheme, host, & path of the URL are kept, a trailing slash is removed

## EXAMPLES

### EXAMPLE 1

```powershell
Add-ShodanBaseURI
```

The base URI of the Shodan REST API will use https://api.shodan.io

### EXAMPLE 2

```powershell
Add-ShodanBaseURI -Api InternetDB
```

The base URI of the Shodan InternetDB API will use https://internetdb.shodan.io

### EXAMPLE 3

```powershell
'https://myapi.gateway.celerium.org' | Add-ShodanBaseURI
```

The base URI is passed in from the pipeline and the Shodan REST API will use https://myapi.gateway.celerium.org

## PARAMETERS

### -Api

Defines which Shodan API the base URI is used for

Allowed values:
'REST', 'InternetDB'

Default value: REST

```yaml
Type: System.String
DefaultValue: REST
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

### -BaseURI

Sets the base URI for the Shodan API connection

The URL must use https

Default value:
    REST        - https://api.shodan.io
    InternetDB  - https://internetdb.shodan.io

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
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

This function does not use an API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanBaseURI.html)
