---
Module Name: Celerium.Shodan
online version: https://github.com/Celerium/Celerium.Shodan
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Shodan/refs/heads/main/.github/images/PoSHGallery_Celerium.Shodan.png" alt="Celerium.Shodan" width="200"></a>
  <br>
  Celerium.Shodan
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![GitHub_Release][GitHub_Release-shield]][GitHub_Release-url]
[![PowerShell][PowerShell-shield]][PowerShell-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.Shodan/refs/heads/main/.github/images/PoSHGitHub_Celerium.Shodan.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://github.com/Celerium/Celerium.Shodan/releases" target="_blank">Releases</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Shodan/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Shodan/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/celerium" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-blue.png" alt="Buy Me a Coffee" style="height: 60px !important;width: 217px !important;" ></a>

## About The Project

The [Celerium.Shodan](https://github.com/Celerium/Celerium.Shodan) PowerShell wrapper offers a way to search & query [Shodan](https://www.shodan.io), the search engine for internet-connected devices, and (with safeguards) to manage the alerts, notifiers, scans, & organization of a Shodan account. This module serves to abstract away the details of interacting with Shodan's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives system administrators, security teams, and PowerShell developers a convenient and familiar way of using Shodan to create exposure reports, automation, and integrations.

The module wraps two Shodan APIs:

|API                  |Base URI                       |Authentication                                          |Cost                                                        |
|---------------------|-------------------------------|--------------------------------------------------------|------------------------------------------------------------|
|Shodan REST API      |`https://api.shodan.io`        |API key, sent as the `key` query parameter of every request|Some calls use query or scan credits, some need a paid plan |
|Shodan InternetDB    |`https://internetdb.shodan.io` |**None** - the API key is never sent                    |Free                                                        |

- :book: **Celerium.Shodan** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Shodan/)
- :book: The Shodan REST API documentation can be found in the [Shodan developer guide](https://developer.shodan.io/api) & its [OpenAPI spec](https://developer.shodan.io/api/openapi.json)
- :book: The Shodan InternetDB API documentation can be found on [internetdb.shodan.io](https://internetdb.shodan.io) & its [OpenAPI spec](https://internetdb.shodan.io/openapi.json)

Every endpoint of both specs has a function and every endpoint is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.Shodan/blob/main/docs/endpoints.csv) file.

:warning: **Any function that is not a read-only `Get-`, `Search-`, or `Resolve-` function can change data.** See [Write functions](#write-functions).

In order to maintain PowerShell best practices, only approved verbs are used and PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `Shodan` in an attempt to prevent naming problems.

- GET -> `Get-Shodan*`, `Search-Shodan*`, & `Resolve-Shodan*`
- POST -> `New-Shodan*` & `Set-ShodanAlert`
- PUT -> `Set-Shodan*`, `Add-Shodan*`, & `Enable-Shodan*`
- DELETE -> `Remove-Shodan*` & `Disable-Shodan*`

For example, one might access the `/shodan/host/{ip}` endpoint by running the following PowerShell command:

```posh
Get-ShodanHost -IPAddress '8.8.8.8'
```

- Most responses are returned as they are sent by Shodan, nothing is unwrapped
- Some functions cover more than one endpoint with parameter sets. `Get-ShodanAlert` lists the alerts of the account & `Get-ShodanAlert -Id 'your-alert-id'` gets one alert
- Parameters that Shodan accepts as a comma separated list, such as `facets`, are `[string[]]` parameters: `-Facets 'country', 'org'`
- Boolean API parameters are switches, such as `-History` & `-Minify` of `Get-ShodanHost`

### Write functions

The `New-`, `Set-`, `Add-`, `Remove-`, `Enable-`, & `Disable-` functions change data in Shodan, such as network alerts, notifiers, on-demand scans, & organization members. Use them with care on a production account:

- Every write function supports `-WhatIf`, which shows what would be sent without sending anything
- Every write function has a `ConfirmImpact` of `High`, so PowerShell asks for confirmation before the request is sent unless `-Confirm:$false` is used
- A write request is never retried automatically
- `New-ShodanScan` uses scan credits & the unit tests, the live tests, & the examples never send a write request

```posh
# Shows the request that would be sent, nothing is sent
New-ShodanAlert -Name 'Office network' -IPAddress '203.0.113.0/24' -WhatIf

Remove-ShodanAlert -Id 'your-alert-id' -WhatIf
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

The module is published as a NuGet package to the GitHub Packages feed of the [Celerium](https://github.com/Celerium) organization & as a ZIP file on the [releases](https://github.com/Celerium/Celerium.Shodan/releases) page. It requires [Microsoft.PowerShell.PSResourceGet](https://learn.microsoft.com/powershell/gallery/powershellget/overview) (included with PowerShell 7.4+, for Windows PowerShell 5.1 run `Install-Module -Name Microsoft.PowerShell.PSResourceGet`).

### GitHub Packages

GitHub Packages needs authentication to download packages, even from public repositories. Create a GitHub personal access token (classic) with the `read:packages` scope & use it as the password of a credential:

```posh
# The user name is your GitHub user name, the password is the personal access token
$Credential = Get-Credential

Register-PSResourceRepository -Name Celerium -Uri 'https://nuget.pkg.github.com/Celerium/index.json' -Trusted

Install-PSResource -Name Celerium.Shodan -Repository Celerium -Credential $Credential
```

### Offline install from the release ZIP

1. Download `Celerium.Shodan-<version>.zip` from the [releases](https://github.com/Celerium/Celerium.Shodan/releases) page
2. Extract the `Celerium.Shodan` folder into a folder that is listed in `$env:PSModulePath`, so the manifest ends up at `<PSModulePath folder>\Celerium.Shodan\Celerium.Shodan.psd1`

```posh
# For the current user in PowerShell 7+ on Windows
Unblock-File -Path .\Celerium.Shodan-1.0.0.zip
Expand-Archive -Path .\Celerium.Shodan-1.0.0.zip -DestinationPath "$HOME\Documents\PowerShell\Modules"

Import-Module -Name Celerium.Shodan
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.Shodan/blob/main/.github/workflows/ci.yml).
- :information_source: For Windows PowerShell 5.1 extract the ZIP into `$HOME\Documents\WindowsPowerShell\Modules` instead. Run `$env:PSModulePath -split [System.IO.Path]::PathSeparator` to list the module folders of your session.

**Celerium.Shodan** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Shodan/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.Shodan`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-ShodanHost
Get-Help Search-ShodanHost -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure the *API key* that is used to talk with the Shodan REST API. The Shodan InternetDB functions (`Get-ShodanInternetDBHost`) do not need an API key.

1. Run `Add-ShodanAPIKey`
   - It will prompt you to enter your API key as a secure string, or use `Add-ShodanAPIKey -ApiKey 'your-api-key'`
   - Your API key can be found on the Shodan [account page](https://account.shodan.io)
   - The API key is sent as the `key` query parameter of every REST API request. It is redacted from the verbose messages, error messages, & debug variables of this module
   <br>

2. [**optional**] Run `Add-ShodanBaseURI`
   - By default, Shodan's `https://api.shodan.io` uri is used (this is also the default when the module is imported)
   - Use `Add-ShodanBaseURI -Api InternetDB` to set the base URI of InternetDB (`https://internetdb.shodan.io` by default)
   - If you have your own API gateway or proxy, you can use `Add-ShodanBaseURI -BaseURI https://myapi.gateway.example.org`, only `https` is supported
   <br>

3. [**optional**] Run `Test-ShodanAPIKey`
   - Makes a single GET request to the `/api-info` endpoint to validate the base uri & API key. This request does not use any query or scan credits
   <br>

4. [**optional**] Run `Export-ShodanModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.Shodan` that holds the *base URI* & *API key* information.
   - Next time you run `Import-Module -Name Celerium.Shodan`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your API key in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the API key is more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:SHODAN_API_KEY                 = 'your-api-key'
$env:SHODAN_BASE_URI                = 'https://api.shodan.io'            # Optional
$env:SHODAN_INTERNETDB_BASE_URI     = 'https://internetdb.shodan.io'     # Optional
Import-Module -Name Celerium.Shodan
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API endpoint is as simple as running its function.

```posh
# Get the services that were found on a host (the REST API)
Get-ShodanHost -IPAddress '8.8.8.8'

# Only the ports & the general host information, no banners
'8.8.8.8', '1.1.1.1' | Get-ShodanHost -Minify

# Search for hosts (100 results per page)
Search-ShodanHost -Query 'apache country:DE'
Search-ShodanHost -Query 'apache country:DE' -Page 2

# Count the results & get a summary of the top countries & organizations
Get-ShodanHostCount -Query 'apache' -Facets 'country:5', 'org'

# The free InternetDB API: ports, hostnames, CPEs, tags, & vulnerabilities of an IP address, no API key needed
Get-ShodanInternetDBHost -IPAddress '8.8.8.8'

# Resolve hostnames to IP addresses
Resolve-ShodanDnsHostname -Hostname 'google.com', 'bing.com'

# The plan, query credits, & scan credits of the API key
Get-ShodanApiInfo
```

- :warning: **Credits:** `Search-ShodanHost` uses 1 query credit when the query contains a filter (such as `country:DE`) or for results past the first page. `Get-ShodanHostCount` does not use query credits & `Get-ShodanInternetDBHost` is free. Check the credits that are left with `Get-ShodanApiInfo`. The help of every function (`Get-Help <command name>`) lists the credits it uses & the plan it needs
- The full list of endpoints & their functions is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.Shodan/blob/main/docs/endpoints.csv) file and on [Github Pages](https://celerium.github.io/Celerium.Shodan/).
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.Shodan/tree/main/examples) folder of this repository. They only use read-only requests.

### Supported functions

The module has **43** public functions in **12** categories that cover all **46** endpoints of the Shodan REST API & Shodan InternetDB API (30 GET, 5 POST, 5 PUT, & 6 DELETE). **27** functions are read-only (`Get-`, `Search-`, & `Resolve-`) & **16** are write functions. Every endpoint & its function is listed in the [endpoints.csv](https://github.com/Celerium/Celerium.Shodan/blob/main/docs/endpoints.csv) file.

|Category    |Functions                                                                                                                                                                                                                                                                                            |
|------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|Search      |Get-ShodanHost, Get-ShodanHostCount, Search-ShodanHost, Get-ShodanSearchFacet, Get-ShodanSearchFilter, Get-ShodanSearchToken                                                                                                                                                                         |
|Scanning    |Get-ShodanPort, Get-ShodanProtocol, Get-ShodanScan, New-ShodanScan, New-ShodanInternetScan                                                                                                                                                                                                           |
|Alerts      |Get-ShodanAlert, New-ShodanAlert, Set-ShodanAlert, Remove-ShodanAlert, Get-ShodanAlertTrigger, Enable-ShodanAlertTrigger, Disable-ShodanAlertTrigger, Add-ShodanAlertIgnoredService, Remove-ShodanAlertIgnoredService, Add-ShodanAlertNotifier, Remove-ShodanAlertNotifier                          |
|Notifiers   |Get-ShodanNotifier, New-ShodanNotifier, Set-ShodanNotifier, Remove-ShodanNotifier, Get-ShodanNotifierProvider                                                                                                                                                                                        |
|Directory   |Get-ShodanSavedQuery, Search-ShodanSavedQuery, Get-ShodanSavedQueryTag                                                                                                                                                                                                                               |
|BulkData    |Get-ShodanDataset, Get-ShodanDatasetFile (Enterprise)                                                                                                                                                                                                                                                |
|Organization|Get-ShodanOrganization, Add-ShodanOrganizationMember, Remove-ShodanOrganizationMember (Enterprise)                                                                                                                                                                                                   |
|Account     |Get-ShodanAccountProfile                                                                                                                                                                                                                                                                              |
|DNS         |Get-ShodanDnsDomain, Resolve-ShodanDnsHostname, Resolve-ShodanDnsIPAddress                                                                                                                                                                                                                           |
|Utility     |Get-ShodanHttpHeader, Get-ShodanMyIPAddress                                                                                                                                                                                                                                                          |
|ApiStatus   |Get-ShodanApiInfo                                                                                                                                                                                                                                                                                     |
|InternetDB  |Get-ShodanInternetDBHost (free, no API key)                                                                                                                                                                                                                                                          |

### Security notes

- The API key is sent as a query parameter, so it is part of the request URL. This module redacts the API key (`key=********`) from its verbose messages, debug variables (`Invoke_ShodanRequest_Parameters`), & error messages. Do not paste a full request URL or an unredacted trace into an issue or log
- The API key is stored in memory as a `SecureString`. Keep the API key out of scripts & source control: use `Add-ShodanAPIKey` with a prompt or a secret store, `Export-ShodanModuleSettings`, or the `SHODAN_API_KEY` environment variable
- Shodan InternetDB does not use authentication, so the API key is never sent to it
- Use a separate Shodan API key for automation so it can be rotated on its own & rotate the key if it was exposed
- The module only sends requests to the base URIs you define (`https` only)

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.Shodan/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.Shodan/tree/main/.github/workflows).

|Script                            |Description                                                                                       |
|----------------------------------|--------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1         |Installs the modules that are needed to build & test the project (Pester, PSScriptAnalyzer, etc.)|
|Get-ShodanSpec.ps1                |Downloads the official online Shodan OpenAPI specs to the `docs` folder                           |
|Compare-ShodanSpec.ps1            |Compares a local spec with the official online spec & reports the changes                         |
|Update-CeleriumModuleManifest.ps1 |Synchronizes the module manifest with the private & public function files                         |
|Invoke-ModuleBuild.ps1            |Builds the module into `build/Celerium.Shodan/<version>`                                          |
|Invoke-PesterTests.ps1            |Runs the Pester tests against the source or built module                                          |
|Invoke-HelpContent.ps1            |Regenerates the GitHub pages documentation in `docs`                                              |
|Publish-CeleriumModule.ps1        |Packages the built module as a ZIP file & a NuGet package & publishes the package                 |

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-ModuleBuild.ps1 -Version 1.0.0
./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget built
```

To support a newer version of the API, run `./build/Compare-ShodanSpec.ps1` to see what changed in the online specs compared with the local specs in `docs`, then run `./build/Get-ShodanSpec.ps1` to download them.

**Live tests** make real, read-only GET requests against the Shodan API. They are excluded unless the following environment variable is set and the `Live` tag is included:

```posh
$env:SHODAN_API_KEY = 'your-api-key'
./build/Invoke-PesterTests.ps1 -Version 1.0.0 -BuildTarget built -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Roadmap

- [x] Shodan REST API & Shodan InternetDB API support
- [x] Write functions with `-WhatIf` & confirmation
- [ ] Support new Shodan API endpoints when they are published (use `./build/Compare-ShodanSpec.ps1` to detect them)

See the [open issues](https://github.com/Celerium/Celerium.Shodan/issues) for a full list of proposed features (and known issues).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.Shodan/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.Shodan/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.Shodan/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.Shodan/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.Shodan/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.Shodan/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.Shodan?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.Shodan/blob/main/LICENSE

[GitHub_Release-shield]:            https://img.shields.io/github/v/release/Celerium/Celerium.Shodan?include_prereleases&style=for-the-badge&label=Release
[GitHub_Release-url]:               https://github.com/Celerium/Celerium.Shodan/releases

[PowerShell-shield]:                https://img.shields.io/badge/PowerShell-5.1%20%7C%207%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white
[PowerShell-url]:                   https://github.com/Celerium/Celerium.Shodan/blob/main/.github/workflows/ci.yml

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.Shodan?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.Shodan

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.Shodan?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.Shodan/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.Shodan?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.Shodan/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.Shodan?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.Shodan/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.Shodan?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.Shodan/issues
