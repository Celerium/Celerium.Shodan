---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Scanning
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanScan.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanScan
---

# Get-ShodanScan

## SYNOPSIS

Gets the on-demand scans that were created or the status of a scan

## SYNTAX

### List (Default)

```
Get-ShodanScan [<CommonParameters>]
```

### ById

```
Get-ShodanScan [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanScan cmdlet returns a listing of all the on-demand scans that are
currently active on the account, or the progress of a previously submitted scan

Possible values for the status of a scan are:
    - SUBMITTING
    - QUEUE
    - PROCESSING
    - DONE

Two parameter sets are available

    List (default)
        - Returns all the on-demand scans that are currently active on the account

    ById
        - Returns the status of the scan defined by the Id parameter

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanScan
```

Returns all the on-demand scans that are currently active on the account

### EXAMPLE 2

```powershell
Get-ShodanScan -Id 'V0LAUK4ZUPJAEWPC'
```

Returns the status of the scan with the ID V0LAUK4ZUPJAEWPC

### EXAMPLE 3

```powershell
(New-ShodanScan -IPAddress '198.51.100.1').id | Get-ShodanScan
```

Returns the status of the scan that was just created

## PARAMETERS

### -Id

The unique scan ID that was returned by New-ShodanScan

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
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

Endpoint : GET /shodan/scans
Endpoint : GET /shodan/scans/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Scanning/Get-ShodanScan.html)
