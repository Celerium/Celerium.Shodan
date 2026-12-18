function Import-ShodanModuleSettings {
<#
    .SYNOPSIS
        Imports the Shodan base URIs, API key, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-ShodanModuleSettings cmdlet imports the Shodan base URIs, API key, & JSON configuration
        information stored in the Shodan configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Shodan

        The SHODAN_API_KEY, SHODAN_BASE_URI, & SHODAN_INTERNETDB_BASE_URI environment variables are also
        supported and take precedence over the values stored in the configuration file

        When no base URI is found the default base URIs are used
            REST        - https://api.shodan.io
            InternetDB  - https://internetdb.shodan.io

    .PARAMETER ShodanConfigPath
        Define the location to store the Shodan configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER ShodanConfigFile
        Define the name of the Shodan configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-ShodanModuleSettings

        Validates that the configuration file created with the Export-ShodanModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the Shodan configuration file is:
            $env:USERPROFILE\Celerium.Shodan\config.psd1

    .EXAMPLE
        Import-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -ShodanConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-ShodanModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the Shodan configuration file in this example is:
            C:\Celerium.Shodan\MyConfig.psd1

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Import-ShodanModuleSettings.html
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

    begin {

        $ShodanConfig = Join-Path -Path $ShodanConfigPath -ChildPath $ShodanConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '0.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.Shodan/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.Shodan/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.Shodan/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "ShodanModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "ShodanModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $ShodanConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ShodanConfig -ErrorAction Stop

                if ($TempConfig.ShodanModuleBaseURI) {
                    Add-ShodanBaseURI -BaseURI $TempConfig.ShodanModuleBaseURI -Api REST
                }

                if ($TempConfig.ShodanModuleInternetDBBaseURI) {
                    Add-ShodanBaseURI -BaseURI $TempConfig.ShodanModuleInternetDBBaseURI -Api InternetDB
                }

                if ($TempConfig.ShodanModuleJSONConversionDepth) {
                    Set-Variable -Name "ShodanModuleJSONConversionDepth" -Value ([int]$TempConfig.ShodanModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.ShodanModuleApiKey) {
                    $ApiKey = ConvertTo-SecureString $TempConfig.ShodanModuleApiKey
                    Set-Variable -Name "ShodanModuleApiKey" -Value $ApiKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.Shodan Module configuration loaded successfully from [ $ShodanConfig ]"
            }
            catch {
                Write-Warning "The Celerium.Shodan Module configuration at [ $ShodanConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ShodanConfig ] run Add-ShodanAPIKey to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:SHODAN_BASE_URI) {
            try { Add-ShodanBaseURI -BaseURI $env:SHODAN_BASE_URI -Api REST }
            catch { Write-Warning "The SHODAN_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:SHODAN_INTERNETDB_BASE_URI) {
            try { Add-ShodanBaseURI -BaseURI $env:SHODAN_INTERNETDB_BASE_URI -Api InternetDB }
            catch { Write-Warning "The SHODAN_INTERNETDB_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:SHODAN_API_KEY) {
            Add-ShodanAPIKey -ApiKey $env:SHODAN_API_KEY
        }

        # The default base URIs are used when no base URI was defined
        if (-not $ShodanModuleBaseURI)              { Add-ShodanBaseURI -Api REST }
        if (-not $ShodanModuleInternetDBBaseURI)    { Add-ShodanBaseURI -Api InternetDB }

    }

    end {}

}
