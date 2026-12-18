function Get-ShodanModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Shodan configuration settings

    .DESCRIPTION
        The Get-ShodanModuleSettings cmdlet gets the saved Shodan configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER ShodanConfigPath
        Define the location to store the Shodan configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER ShodanConfigFile
        Define the name of the Shodan configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Shodan configuration file

    .EXAMPLE
        Get-ShodanModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-ShodanModuleSettings

        The default location of the Shodan configuration file is:
            $env:USERPROFILE\Celerium.Shodan\config.psd1

    .EXAMPLE
        Get-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -ShodanConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the Shodan configuration file in this example is:
            C:\Celerium.Shodan\MyConfig.psd1

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [Alias('ShodanConfPath')]
        [string]$ShodanConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Shodan"}else{".Celerium.Shodan"}) ),

        [Parameter()]
        [Alias('ShodanConfFile')]
        [string]$ShodanConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $ShodanConfig = Join-Path -Path $ShodanConfigPath -ChildPath $ShodanConfigFile
    }

    process {

        if (Test-Path -Path $ShodanConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $ShodanConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $ShodanConfigPath -Filename $ShodanConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $ShodanConfig ]"
        }

    }

    end {}

}
