---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

The tracking CSV lists every endpoint of the Shodan REST API & the Shodan InternetDB API that this module supports, the function that calls it, the example script that uses it, & whether it is complete. It also organizes the generated markdown documents of this project. Any new function or endpoint should be added to the tracking CSV when publishing an updated module or documentation version

The `Internal` rows are the private helper functions of the module, they do not call an endpoint

The table below is regenerated from the CSV by the `./build/Invoke-HelpContent.ps1` script, do not edit it by hand

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below

[Tracking CSV](https://github.com/Celerium/Celerium.Shodan/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|ConvertTo-ShodanQueryString|N/A|Yes||
|Internal||GET|Get-ShodanUriParameter|N/A|Yes||
|Internal||GET|Invoke-ShodanRequest|N/A|Yes||
|Internal||PUT|Add-ShodanAPIKey|N/A|Yes||
|Internal||GET|Get-ShodanAPIKey|N/A|Yes||
|Internal||DELETE|Remove-ShodanAPIKey|N/A|Yes||
|Internal||GET|Test-ShodanAPIKey|N/A|Yes||
|Internal||PUT|Add-ShodanBaseURI|N/A|Yes||
|Internal||GET|Get-ShodanBaseURI|N/A|Yes||
|Internal||DELETE|Remove-ShodanBaseURI|N/A|Yes||
|Internal||PUT|Export-ShodanModuleSettings|N/A|Yes||
|Internal||GET|Get-ShodanModuleSettings|N/A|Yes||
|Internal||GET|Import-ShodanModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-ShodanModuleSettings|N/A|Yes||
|Search|/shodan/host/{ip}|GET|Get-ShodanHost|Invoke-ShodanExposureReportExample; Invoke-ShodanRestApiExample|Yes||
|Search|/shodan/host/count|GET|Get-ShodanHostCount|Invoke-ShodanRestApiExample|Yes||
|Search|/shodan/host/search|GET|Search-ShodanHost||Yes||
|Search|/shodan/host/search/facets|GET|Get-ShodanSearchFacet||Yes||
|Search|/shodan/host/search/filters|GET|Get-ShodanSearchFilter||Yes||
|Search|/shodan/host/search/tokens|GET|Get-ShodanSearchToken||Yes||
|Scanning|/shodan/ports|GET|Get-ShodanPort||Yes||
|Scanning|/shodan/protocols|GET|Get-ShodanProtocol||Yes||
|Scanning|/shodan/scan|POST|New-ShodanScan||Yes|Write|
|Scanning|/shodan/scan/internet|POST|New-ShodanInternetScan||Yes|Write|
|Scanning|/shodan/scans|GET|Get-ShodanScan||Yes|Parameter set List|
|Scanning|/shodan/scans/{id}|GET|Get-ShodanScan||Yes|Parameter set ById|
|Alerts|/shodan/alert|POST|New-ShodanAlert||Yes|Write|
|Alerts|/shodan/alert/{id}/info|GET|Get-ShodanAlert||Yes|Parameter set ById|
|Alerts|/shodan/alert/{id}|DELETE|Remove-ShodanAlert||Yes|Write|
|Alerts|/shodan/alert/{id}|POST|Set-ShodanAlert||Yes|Write|
|Alerts|/shodan/alert/info|GET|Get-ShodanAlert||Yes|Parameter set List|
|Alerts|/shodan/alert/triggers|GET|Get-ShodanAlertTrigger||Yes||
|Alerts|/shodan/alert/{id}/trigger/{trigger}|PUT|Enable-ShodanAlertTrigger||Yes|Write|
|Alerts|/shodan/alert/{id}/trigger/{trigger}|DELETE|Disable-ShodanAlertTrigger||Yes|Write|
|Alerts|/shodan/alert/{id}/trigger/{trigger}/ignore/{service}|PUT|Add-ShodanAlertIgnoredService||Yes|Write|
|Alerts|/shodan/alert/{id}/trigger/{trigger}/ignore/{service}|DELETE|Remove-ShodanAlertIgnoredService||Yes|Write|
|Alerts|/shodan/alert/{id}/notifier/{notifier_id}|PUT|Add-ShodanAlertNotifier||Yes|Write|
|Alerts|/shodan/alert/{id}/notifier/{notifier_id}|DELETE|Remove-ShodanAlertNotifier||Yes|Write|
|Notifiers|/notifier|GET|Get-ShodanNotifier||Yes|Parameter set List|
|Notifiers|/notifier|POST|New-ShodanNotifier||Yes|Write|
|Notifiers|/notifier/provider|GET|Get-ShodanNotifierProvider||Yes||
|Notifiers|/notifier/{id}|DELETE|Remove-ShodanNotifier||Yes|Write|
|Notifiers|/notifier/{id}|GET|Get-ShodanNotifier||Yes|Parameter set ById|
|Notifiers|/notifier/{id}|PUT|Set-ShodanNotifier||Yes|Write|
|Directory|/shodan/query|GET|Get-ShodanSavedQuery||Yes||
|Directory|/shodan/query/search|GET|Search-ShodanSavedQuery||Yes||
|Directory|/shodan/query/tags|GET|Get-ShodanSavedQueryTag||Yes||
|BulkData|/shodan/data|GET|Get-ShodanDataset||Yes||
|BulkData|/shodan/data/{dataset}|GET|Get-ShodanDatasetFile||Yes||
|Organization|/org|GET|Get-ShodanOrganization||Yes||
|Organization|/org/member/{user}|PUT|Add-ShodanOrganizationMember||Yes|Write|
|Organization|/org/member/{user}|DELETE|Remove-ShodanOrganizationMember||Yes|Write|
|Account|/account/profile|GET|Get-ShodanAccountProfile||Yes||
|DNS|/dns/domain/{domain}|GET|Get-ShodanDnsDomain||Yes||
|DNS|/dns/resolve|GET|Resolve-ShodanDnsHostname||Yes||
|DNS|/dns/reverse|GET|Resolve-ShodanDnsIPAddress||Yes||
|Utility|/tools/httpheaders|GET|Get-ShodanHttpHeader||Yes||
|Utility|/tools/myip|GET|Get-ShodanMyIPAddress||Yes||
|ApiStatus|/api-info|GET|Get-ShodanApiInfo|Invoke-ShodanRestApiExample|Yes||
|InternetDB|/{ip}|GET|Get-ShodanInternetDBHost|Invoke-ShodanExposureReportExample; Invoke-ShodanInternetDBExample|Yes|InternetDB|
