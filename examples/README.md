<h1 align="center">
  <br>
  <a href="http://Celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Shodan/refs/heads/main/.github/images/PoSHGallery_Celerium.Shodan.png" alt="_CeleriumDemo" width="200"></a>
  <br>
  Celerium.Shodan_Examples
  <br>
</h1>

---

## Examples

- :book: Project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Shodan/)
- :book: The Shodan REST API documentation can be found in the [Shodan developer guide](https://developer.shodan.io/api) & the Shodan InternetDB API documentation on [internetdb.shodan.io](https://internetdb.shodan.io)

Every example in this folder only uses read-only (GET) requests.

|Script                                                                          |API                   |Description                                                                                                                         |
|--------------------------------------------------------------------------------|----------------------|------------------------------------------------------------------------------------------------------------------------------------|
|[Invoke-ShodanRestApiExample.ps1](Invoke-ShodanRestApiExample.ps1)              |REST (API key)        |Returns every service Shodan found on IP addresses, or summarizes a search query by facets (country, org, port), without using query credits|
|[Invoke-ShodanInternetDBExample.ps1](Invoke-ShodanInternetDBExample.ps1)        |InternetDB (free)     |Looks up IP addresses or every address of a small IPv4 network (/24 or smaller) & returns the hosts with open ports & vulnerabilities|
|[Invoke-ShodanExposureReportExample.ps1](Invoke-ShodanExposureReportExample.ps1)|InternetDB & REST     |Returns the open ports, hostnames, vulnerabilities, tags, & CPEs of IP addresses from the free InternetDB API, & optionally the host details|

The scripts import the module from this repository when it is not already loaded. The API key can come from the `-ApiKey` parameter, `Add-ShodanAPIKey`, `Export-ShodanModuleSettings`, or the `SHODAN_API_KEY` environment variable. The API key is never shown.

### Shodan REST API

`Invoke-ShodanRestApiExample.ps1` needs an API key. It tests the key with `Test-ShodanAPIKey` & shows the plan & remaining credits of the key (`Get-ShodanApiInfo`) as verbose messages. It only uses requests that do not consume query or scan credits & waits 1 second between requests because Shodan limits the REST API to about 1 request per second.

```posh
# Host mode (default) - one row for every service (port) of each IP address
.\Invoke-ShodanRestApiExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

# Prompt for the API key, show the plan & credits, & save the services to a CSV file
'8.8.8.8' | .\Invoke-ShodanRestApiExample.ps1 -ApiKey (Read-Host -AsSecureString) -Path .\ShodanServices.csv -Verbose

# Count mode - the total number of results & the top 5 countries & organizations of a search query
.\Invoke-ShodanRestApiExample.ps1 -Query 'apache' -Facets 'country:5', 'org:5'
```

### Shodan InternetDB API

`Invoke-ShodanInternetDBExample.ps1` does not need an API key, InternetDB is free & the API key is never sent to it. An address that InternetDB has no information about returns a 404 error, which is normal when a network is checked: the address is skipped & only shown as a verbose message. A summary is shown at the end with `-Verbose`.

```posh
# Look up IP addresses
.\Invoke-ShodanInternetDBExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

# Look up the 16 addresses of a network & show a summary
.\Invoke-ShodanInternetDBExample.ps1 -Network '203.0.113.0/28' -Verbose

# Save the hosts of a /24 network that have known vulnerabilities to a CSV file
.\Invoke-ShodanInternetDBExample.ps1 -Network '203.0.113.0/24' -VulnerableOnly -Path .\VulnerableHosts.csv
```

### Both APIs

`Invoke-ShodanExposureReportExample.ps1` uses the free InternetDB API. The `-IncludeHostDetails` switch also uses the Shodan REST API (`Get-ShodanHost -Minify`), which needs an API key but does not use query credits.

```posh
# Free, no API key needed
.\Invoke-ShodanExposureReportExample.ps1 -IPAddress '8.8.8.8', '1.1.1.1'

# Pipeline input, host details, & a CSV export
'8.8.8.8', '1.1.1.1' | .\Invoke-ShodanExposureReportExample.ps1 -IncludeHostDetails -ApiKey (Read-Host -AsSecureString) -Path .\ShodanExposureReport.csv -Verbose
```

An IP address that Shodan has no information about returns a 404 error. The script writes a warning for it & continues with the next IP address.

:warning: Please note that the following examples are provided **"AS IS"** and only serve as a proof of concept to show possible uses of the [Celerium.Shodan](https://github.com/Celerium/Celerium.Shodan) PowerShell wrapper

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>
