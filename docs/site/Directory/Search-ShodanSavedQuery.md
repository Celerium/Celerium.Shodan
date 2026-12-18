---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Directory
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Directory/Search-ShodanSavedQuery.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Search-ShodanSavedQuery
---

# Search-ShodanSavedQuery

## SYNOPSIS

Searches the directory of search queries that users have saved in Shodan

## SYNTAX

### Index (Default)

```
Search-ShodanSavedQuery [-Query] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Search-ShodanSavedQuery cmdlet searches the directory of search queries
that users have saved in Shodan

## EXAMPLES

### EXAMPLE 1

```powershell
Search-ShodanSavedQuery -Query 'webcam'
```

Returns the saved search queries that match webcam

## PARAMETERS

### -Query

What to search for in the directory of saved search queries

```yaml
Type: System.String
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

Endpoint : GET /shodan/query/search


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Directory/Search-ShodanSavedQuery.html)
