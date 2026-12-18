---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: BulkData
HelpUri: https://celerium.github.io/Celerium.Shodan/site/BulkData/Get-ShodanDatasetFile.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanDatasetFile
---

# Get-ShodanDatasetFile

## SYNOPSIS

Gets the list of files that are available for download from a dataset

## SYNTAX

### Index (Default)

```
Get-ShodanDatasetFile [-Dataset] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanDatasetFile cmdlet returns a list of the files that are available
for download from the provided dataset

This cmdlet is part of the Bulk Data (Enterprise) methods of the Shodan API

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanDatasetFile -Dataset 'raw-daily'
```

Returns the list of files that are available for download from the raw-daily dataset

### EXAMPLE 2

```powershell
Get-ShodanDataset | Get-ShodanDatasetFile
```

Returns the list of files of every available dataset

## PARAMETERS

### -Dataset

The name of the dataset

Use Get-ShodanDataset for a list of the available datasets

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- name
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

Endpoint : GET /shodan/data/{dataset}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/BulkData/Get-ShodanDatasetFile.html)
