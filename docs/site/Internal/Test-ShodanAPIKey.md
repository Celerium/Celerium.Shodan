---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Test-ShodanAPIKey.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-ShodanAPIKey
---

# Test-ShodanAPIKey

## SYNOPSIS

Tests the Shodan API key

## SYNTAX

### Test (Default)

```
Test-ShodanAPIKey [[-BaseUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Test-ShodanAPIKey cmdlet tests the base URI & API key that
are defined by the Add-ShodanBaseURI & Add-ShodanAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test makes a single GET request to the /api-info endpoint of the
Shodan REST API, which does not use any query or scan credits

A 200 status code means the base URI & API key are valid.
A 401 status code means
the API key was not accepted

The API key is redacted from the returned URI

## EXAMPLES

### EXAMPLE 1

```powershell
Test-ShodanAPIKey
```

Tests the base URI & API key that are defined by the
Add-ShodanBaseURI & Add-ShodanAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-ShodanAPIKey -BaseUri https://myapi.gateway.celerium.org
```

Tests the defined base URI & the API key that was defined by
the Add-ShodanAPIKey cmdlet

The full test uri in this example is:
    https://myapi.gateway.celerium.org/api-info?key=********

## PARAMETERS

### -BaseUri

Define the base URI for the Shodan REST API connection
using Shodan's URI or a custom URI

By default the value used is the one defined by the
Add-ShodanBaseURI function

```yaml
Type: System.String
DefaultValue: $ShodanModuleBaseURI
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /api-info


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Test-ShodanAPIKey.html)
