---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Invoke-ShodanRequest.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-ShodanRequest
---

# Invoke-ShodanRequest

## SYNOPSIS

Makes an API request to the Shodan REST API or the Shodan InternetDB API

## SYNTAX

### __AllParameterSets

```
Invoke-ShodanRequest [[-Method] <string>] [-ResourceURI] <string> [[-UriFilter] <hashtable>]
 [[-Body] <Object>] [[-BodyType] <string>] [[-Api] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Invoke-ShodanRequest cmdlet invokes an API request to either the Shodan REST API
or the Shodan InternetDB API

This is an internal function that is used by all public functions

Shodan REST API (-Api REST)
    - The base URI is defined by Add-ShodanBaseURI (default https://api.shodan.io)
    - The API key defined by Add-ShodanAPIKey is sent as the key query parameter of every request

Shodan InternetDB API (-Api InternetDB)
    - The base URI is defined by Add-ShodanBaseURI -Api InternetDB (default https://internetdb.shodan.io)
    - InternetDB does not use authentication, the API key is never sent

The API key is redacted from the verbose messages, the error messages, & the
Invoke_ShodanRequest_Parameters debug variable

GET requests are read-only.
Any request that is not a GET request is a write request.
Write requests are never retried

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-ShodanRequest -Method GET -ResourceURI '/shodan/host/count' -UriFilter @{ query = 'apache'; facets = 'country' }
```

Sends a GET request to https://api.shodan.io/shodan/host/count?facets=country&query=apache&key=<API key>

### EXAMPLE 2

```powershell
Invoke-ShodanRequest -Method POST -ResourceURI '/notifier' -Body @{ provider = 'email'; to = 'user@example.com' } -BodyType Form
```

Sends a write request with an application/x-www-form-urlencoded body

### EXAMPLE 3

```powershell
Invoke-ShodanRequest -ResourceURI '/203.0.113.10' -Api InternetDB
```

Sends a GET request to https://internetdb.shodan.io/203.0.113.10 without an API key

## PARAMETERS

### -Api

Defines which Shodan API receives the request

Allowed values:
'REST', 'InternetDB'

REST        = Shodan REST API, requires an API key
InternetDB  = Shodan InternetDB API, does not use an API key

```yaml
Type: System.String
DefaultValue: REST
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Body

Object to send as the request body

With a BodyType of Json the object is converted to JSON, a string is sent as is & must already be JSON

With a BodyType of Form the keys of the hashtable are sent as an
application/x-www-form-urlencoded body, a string is sent as is & must already be url encoded

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -BodyType

Defines how the request body is encoded

Allowed values:
'Json', 'Form'

```yaml
Type: System.String
DefaultValue: Json
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Method

Defines the type of API method to use

Allowed values:
'GET', 'POST', 'PUT', 'DELETE'

```yaml
Type: System.String
DefaultValue: GET
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResourceURI

Defines the resource uri (url) path to use when creating the API call

The path is appended to the base URI of the API defined by the Api parameter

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

### -UriFilter

Hashtable of query string parameters to append to the resource uri

Arrays are sent as comma separated lists, dates are converted to UTC,
and booleans are sent as lowercase true\false values

A key parameter is ignored, the API key is always added by this function

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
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

This function does not call a specific endpoint, it is used by all public functions


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Invoke-ShodanRequest.html)
