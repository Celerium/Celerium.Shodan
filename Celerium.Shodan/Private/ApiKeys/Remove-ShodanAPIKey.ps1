function Remove-ShodanAPIKey {
<#
    .SYNOPSIS
        Removes the Shodan API key from the global variable

    .DESCRIPTION
        The Remove-ShodanAPIKey cmdlet removes the Shodan API key
        from the global variable

    .EXAMPLE
        Remove-ShodanAPIKey

        Removes the Shodan API key from the global variable

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$ShodanModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('ShodanModuleApiKey')) {
                Remove-Variable -Name 'ShodanModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Shodan API key is not set. Nothing to remove" }

    }

    end {}

}
