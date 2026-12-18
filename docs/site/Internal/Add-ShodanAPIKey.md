---
document type: cmdlet
external help file: Celerium.Shodan-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanAPIKey.html
Locale: en-US
Module Name: Celerium.Shodan
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-ShodanAPIKey
---

# Add-ShodanAPIKey

## SYNOPSIS

Sets the API key used to authenticate all API calls

## SYNTAX

### AsPlainText (Default)

```
Add-ShodanAPIKey [[-ApiKey] <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-ShodanAPIKey -ApiKeySecureString <securestring> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-ShodanAPIKey

## DESCRIPTION

The Add-ShodanAPIKey cmdlet sets the API key which is used to
authenticate all API calls made to the Shodan REST API

The API key is stored in memory as a SecureString

The Shodan API key can be found on the Shodan account page
    https://account.shodan.io

The Shodan REST API expects the API key as the key query parameter of every request.
The key is redacted from the verbose messages, error messages, & debug variables of this module

The Shodan InternetDB API does not use authentication & never receives the API key

## EXAMPLES

### EXAMPLE 1

```powershell
Add-ShodanAPIKey
```

Prompts to enter in the API key which will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-ShodanAPIKey -ApiKey 'your-api-key'
```

Converts the API key to a SecureString and stores it in a global variable

### EXAMPLE 3

```powershell
'your-api-key' | Add-ShodanAPIKey
```

The API key is passed in from the pipeline

### EXAMPLE 4

```powershell
Add-ShodanAPIKey -ApiKeySecureString (Read-Host -AsSecureString)
```

Stores an existing SecureString object as the API key

## PARAMETERS

### -ApiKey

Defines your API key as plain text

If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
you to enter the API key which will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecureString

Input a SecureString object containing the API key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
  Position: Named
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

This function does not use an API endpoint


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanAPIKey.html)
