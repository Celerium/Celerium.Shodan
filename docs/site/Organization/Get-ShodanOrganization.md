---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Organization
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Organization/Get-ShodanOrganization.html
Locale: en-US
Module Name: Celerium.Shodan
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ShodanOrganization
---

# Get-ShodanOrganization

## SYNOPSIS

Gets general information about the Shodan organization

## SYNTAX

### Index (Default)

```
Get-ShodanOrganization [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-ShodanOrganization cmdlet returns information about your organization such as
the list of its members, upgrades, authorized domains, & more

This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ShodanOrganization
```

Returns the general information of the organization linked to the API key

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /org


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Organization/Get-ShodanOrganization.html)
