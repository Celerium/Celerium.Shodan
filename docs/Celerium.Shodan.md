---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c122753e-dc28-4a04-8460-a79b8c340ff2
Module Name: Celerium.Shodan
PlatyPS schema version: 2024-05-01
title: Celerium.Shodan Module
parent: Home
---

# Celerium.Shodan Module

## Description

This module provides a PowerShell wrapper for the Shodan REST API & the Shodan InternetDB API. Search Shodan, look up hosts, get search summaries, manage network alerts, notifiers, & on-demand scans, & use the free InternetDB API for fast IP lookups. Read (GET) requests work as normal. Write (POST, PUT, DELETE) functions support -WhatIf & ask for confirmation before a request is sent

## Celerium.Shodan

### [Add-ShodanAlertIgnoredService](site/Alerts/Add-ShodanAlertIgnoredService.md)

Ignores a service for a trigger of a network alert

### [Add-ShodanAlertNotifier](site/Alerts/Add-ShodanAlertNotifier.md)

Adds a notifier to a network alert

### [Add-ShodanAPIKey](site/Internal/Add-ShodanAPIKey.md)

Sets the API key used to authenticate all API calls

### [Add-ShodanBaseURI](site/Internal/Add-ShodanBaseURI.md)

Sets the base URI for the Shodan REST API or the Shodan InternetDB API

### [Add-ShodanOrganizationMember](site/Organization/Add-ShodanOrganizationMember.md)

Adds a Shodan user to the organization

### [ConvertTo-ShodanQueryString](site/Internal/ConvertTo-ShodanQueryString.md)

Converts uri filter parameters into a url encoded query string

### [Disable-ShodanAlertTrigger](site/Alerts/Disable-ShodanAlertTrigger.md)

Disables one or more triggers on a network alert

### [Enable-ShodanAlertTrigger](site/Alerts/Enable-ShodanAlertTrigger.md)

Enables one or more triggers on a network alert

### [Export-ShodanModuleSettings](site/Internal/Export-ShodanModuleSettings.md)

Exports the Shodan base URIs, API key, & JSON configuration information to file

### [Get-ShodanAccountProfile](site/Account/Get-ShodanAccountProfile.md)

Gets the information about the Shodan account linked to the API key

### [Get-ShodanAlert](site/Alerts/Get-ShodanAlert.md)

Gets the network alerts of the account

### [Get-ShodanAlertTrigger](site/Alerts/Get-ShodanAlertTrigger.md)

Gets the triggers that are available for network alerts

### [Get-ShodanApiInfo](site/ApiStatus/Get-ShodanApiInfo.md)

Gets the API plan information of the API key

### [Get-ShodanAPIKey](site/Internal/Get-ShodanAPIKey.md)

Gets the Shodan API key

### [Get-ShodanBaseURI](site/Internal/Get-ShodanBaseURI.md)

Shows the base URI of the Shodan REST API or the Shodan InternetDB API

### [Get-ShodanDataset](site/BulkData/Get-ShodanDataset.md)

Gets the list of datasets that are available for download

### [Get-ShodanDatasetFile](site/BulkData/Get-ShodanDatasetFile.md)

Gets the list of files that are available for download from a dataset

### [Get-ShodanDnsDomain](site/DNS/Get-ShodanDnsDomain.md)

Gets all the subdomains and other DNS entries of a domain

### [Get-ShodanHost](site/Search/Get-ShodanHost.md)

Gets all services that have been found on a host IP address

### [Get-ShodanHostCount](site/Search/Get-ShodanHostCount.md)

Searches Shodan and returns only the number of matching results

### [Get-ShodanHttpHeader](site/Utility/Get-ShodanHttpHeader.md)

Gets the HTTP headers that your client sends when connecting to a webserver

### [Get-ShodanInternetDBHost](site/InternetDB/Get-ShodanInternetDBHost.md)

Gets the quick host information of an IP address from Shodan InternetDB

### [Get-ShodanModuleSettings](site/Internal/Get-ShodanModuleSettings.md)

Gets the saved Shodan configuration settings

### [Get-ShodanMyIPAddress](site/Utility/Get-ShodanMyIPAddress.md)

Gets your current IP address as seen from the Internet

### [Get-ShodanNotifier](site/Notifiers/Get-ShodanNotifier.md)

Gets the notifiers of the account

### [Get-ShodanNotifierProvider](site/Notifiers/Get-ShodanNotifierProvider.md)

Gets the notifier providers that are available

### [Get-ShodanOrganization](site/Organization/Get-ShodanOrganization.md)

Gets general information about the Shodan organization

### [Get-ShodanPort](site/Scanning/Get-ShodanPort.md)

Gets all the ports that Shodan is crawling on the Internet

### [Get-ShodanProtocol](site/Scanning/Get-ShodanProtocol.md)

Gets all the protocols that can be used when performing on-demand Internet scans

### [Get-ShodanSavedQuery](site/Directory/Get-ShodanSavedQuery.md)

Gets the search queries that users have saved in Shodan

### [Get-ShodanSavedQueryTag](site/Directory/Get-ShodanSavedQueryTag.md)

Gets the most popular tags of the saved search queries

### [Get-ShodanScan](site/Scanning/Get-ShodanScan.md)

Gets the on-demand scans that were created or the status of a scan

### [Get-ShodanSearchFacet](site/Search/Get-ShodanSearchFacet.md)

Gets all the search facets that can be used when searching

### [Get-ShodanSearchFilter](site/Search/Get-ShodanSearchFilter.md)

Gets all the search filters that can be used when searching

### [Get-ShodanSearchToken](site/Search/Get-ShodanSearchToken.md)

Breaks a search query into tokens

### [Get-ShodanUriParameter](site/Internal/Get-ShodanUriParameter.md)

Gets the query string parameters from a public function

### [Import-ShodanModuleSettings](site/Internal/Import-ShodanModuleSettings.md)

Imports the Shodan base URIs, API key, & JSON configuration information to the current session

### [Invoke-ShodanRequest](site/Internal/Invoke-ShodanRequest.md)

Makes an API request to the Shodan REST API or the Shodan InternetDB API

### [New-ShodanAlert](site/Alerts/New-ShodanAlert.md)

Creates a network alert to monitor a network range

### [New-ShodanInternetScan](site/Scanning/New-ShodanInternetScan.md)

Requests Shodan to crawl the Internet for a specific port and protocol

### [New-ShodanNotifier](site/Notifiers/New-ShodanNotifier.md)

Creates a notifier

### [New-ShodanScan](site/Scanning/New-ShodanScan.md)

Requests Shodan to crawl an IP address or network range

### [Remove-ShodanAlert](site/Alerts/Remove-ShodanAlert.md)

Deletes a network alert

### [Remove-ShodanAlertIgnoredService](site/Alerts/Remove-ShodanAlertIgnoredService.md)

Stops ignoring a service for a trigger of a network alert

### [Remove-ShodanAlertNotifier](site/Alerts/Remove-ShodanAlertNotifier.md)

Removes a notifier from a network alert

### [Remove-ShodanAPIKey](site/Internal/Remove-ShodanAPIKey.md)

Removes the Shodan API key from the global variable

### [Remove-ShodanBaseURI](site/Internal/Remove-ShodanBaseURI.md)

Removes the Shodan base URI global variable

### [Remove-ShodanModuleSettings](site/Internal/Remove-ShodanModuleSettings.md)

Removes the stored Shodan configuration folder

### [Remove-ShodanNotifier](site/Notifiers/Remove-ShodanNotifier.md)

Deletes a notifier

### [Remove-ShodanOrganizationMember](site/Organization/Remove-ShodanOrganizationMember.md)

Removes a member from the Shodan organization

### [Resolve-ShodanDnsHostname](site/DNS/Resolve-ShodanDnsHostname.md)

Looks up the IP addresses of hostnames

### [Resolve-ShodanDnsIPAddress](site/DNS/Resolve-ShodanDnsIPAddress.md)

Looks up the hostnames that are defined for IP addresses

### [Search-ShodanHost](site/Search/Search-ShodanHost.md)

Searches Shodan using the same query syntax as the website

### [Search-ShodanSavedQuery](site/Directory/Search-ShodanSavedQuery.md)

Searches the directory of search queries that users have saved in Shodan

### [Set-ShodanAlert](site/Alerts/Set-ShodanAlert.md)

Changes the monitored IP addresses of a network alert

### [Set-ShodanNotifier](site/Notifiers/Set-ShodanNotifier.md)

Changes the arguments of a notifier

### [Test-ShodanAPIKey](site/Internal/Test-ShodanAPIKey.md)

Tests the Shodan API key
