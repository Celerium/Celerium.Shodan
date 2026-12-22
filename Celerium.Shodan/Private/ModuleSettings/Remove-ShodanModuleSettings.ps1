function Remove-ShodanModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Shodan configuration folder

    .DESCRIPTION
        The Remove-ShodanModuleSettings cmdlet removes the Shodan folder and its files
        This cmdlet also has the option to remove sensitive Shodan variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER ShodanConfigPath
        Define the location of the Shodan configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.Shodan

    .PARAMETER AndVariables
        Define if sensitive Shodan variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-ShodanModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the Shodan configuration folder is:
            $env:USERPROFILE\Celerium.Shodan

    .EXAMPLE
        Remove-ShodanModuleSettings -ShodanConfigPath C:\Celerium.Shodan -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive Shodan variables exist then they are removed as well

        The location of the Shodan configuration folder in this example is:
            C:\Celerium.Shodan

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [Alias('ShodanConfPath')]
        [string]$ShodanConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Shodan"}else{".Celerium.Shodan"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $ShodanConfigPath)  {

            if ($PSCmdlet.ShouldProcess($ShodanConfigPath, 'Remove the Celerium.Shodan configuration folder')) {

                try {
                    Remove-Item -Path $ShodanConfigPath -Recurse -Force -ErrorAction Stop
                }
                catch {
                    Write-Error "The Celerium.Shodan configuration folder could not be removed from [ $ShodanConfigPath ]: $($_.Exception.Message)"
                    return
                }

                if ($AndVariables) {
                    Remove-ShodanAPIKey
                    Remove-ShodanBaseURI -Api REST
                    Remove-ShodanBaseURI -Api InternetDB
                }

                if (!(Test-Path $ShodanConfigPath)) {
                    Write-Output "The Celerium.Shodan configuration folder has been removed successfully from [ $ShodanConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.Shodan configuration folder could not be removed from [ $ShodanConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $ShodanConfigPath ]"
        }

    }

    end {}

}
