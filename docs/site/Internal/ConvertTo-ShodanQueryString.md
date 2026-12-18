---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/ConvertTo-ShodanQueryString.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-ShodanQueryString
---

# ConvertTo-ShodanQueryString

## SYNOPSIS

Converts uri filter parameters into a url encoded query string

## SYNTAX

### __AllParameterSets

```
ConvertTo-ShodanQueryString [[-UriFilter] <hashtable>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The ConvertTo-ShodanQueryString cmdlet converts & formats a hashtable
of parameters into a url encoded query string that is later appended to
the resource uri of an API call

The same format is used for application/x-www-form-urlencoded request bodies

This is an internal helper function that is used by Invoke-ShodanRequest

Conversion rules:
    - Keys are sorted so that the same parameters always create the same query string
    - $null values are skipped
    - Arrays are sent as comma separated lists, such as facets=country,org
    - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
    - Booleans & switches are sent as lowercase true\false
    - Hashtables & objects are sent as compressed JSON

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-ShodanQueryString -UriFilter @{ query = 'apache country:DE'; facets = 'country', 'org' }
```

Returns 'facets=country,org&query=apache%20country%3ADE'

### EXAMPLE 2

```powershell
ConvertTo-ShodanQueryString -UriFilter @{ history = $true }
```

Returns 'history=true'

## PARAMETERS

### -UriFilter

Hashtable of query string parameters

```yaml
Type: System.Collections.Hashtable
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

### System.Collections.Hashtable

{{ Fill in the Description }}

## OUTPUTS

### System.String

{{ Fill in the Description }}

## NOTES

This function does not use an API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/ConvertTo-ShodanQueryString.html)
