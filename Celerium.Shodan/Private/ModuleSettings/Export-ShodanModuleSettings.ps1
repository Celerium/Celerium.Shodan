function Export-ShodanModuleSettings {
<#
    .SYNOPSIS
        Exports the Shodan base URIs, API key, & JSON configuration information to file

    .DESCRIPTION
        The Export-ShodanModuleSettings cmdlet exports the Shodan REST API base URI, the Shodan InternetDB
        base URI, the API key, & the JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the SHODAN_API_KEY
        environment variable or a secret store instead

    .PARAMETER ShodanConfigPath
        Define the location to store the Shodan configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER ShodanConfigFile
        Define the name of the Shodan configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-ShodanModuleSettings

        Validates that the base URI, API key, and JSON depth are set then exports their values
        to the current user's Shodan configuration file located at:
            $env:USERPROFILE\Celerium.Shodan\config.psd1

    .EXAMPLE
        Export-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -ShodanConfigFile MyConfig.psd1

        Validates that the base URI, API key, and JSON depth are set then exports their values
        to the current user's Shodan configuration file located at:
            C:\Celerium.Shodan\MyConfig.psd1

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Export-ShodanModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('ShodanConfPath')]
        [string]$ShodanConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Shodan"}else{".Celerium.Shodan"}) ),

        [Parameter()]
        [Alias('ShodanConfFile')]
        [string]$ShodanConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the SHODAN_API_KEY environment variable or a more secure & cross-platform storage method"
        }

        $ShodanConfig = Join-Path -Path $ShodanConfigPath -ChildPath $ShodanConfigFile

        $GlobalModuleVariables = @('ShodanModuleBaseURI', 'ShodanModuleApiKey', 'ShodanModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export Shodan Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $ShodanModuleApiKey | ConvertFrom-SecureString

        $InternetDBBaseURI = if ($ShodanModuleInternetDBBaseURI) { $ShodanModuleInternetDBBaseURI } else { 'https://internetdb.shodan.io' }

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $ShodanConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $ShodanConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    ShodanModuleBaseURI             = '$($ShodanModuleBaseURI -replace "'","''")'
    ShodanModuleInternetDBBaseURI   = '$($InternetDBBaseURI -replace "'","''")'
    ShodanModuleApiKey              = '$SecureString'
    ShodanModuleJSONConversionDepth = '$ShodanModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $ShodanConfig -Force

    }

    end {}

}
