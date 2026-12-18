function Remove-ShodanBaseURI {
<#
    .SYNOPSIS
        Removes the Shodan base URI global variable

    .DESCRIPTION
        The Remove-ShodanBaseURI cmdlet removes the base URI of the Shodan REST API or
        the Shodan InternetDB API from the global variable

    .PARAMETER Api
        Defines which Shodan API base URI is removed

        Allowed values:
        'REST', 'InternetDB'

        Default value: REST

    .EXAMPLE
        Remove-ShodanBaseURI

        Removes the base URI of the Shodan REST API from the global variable

    .EXAMPLE
        Remove-ShodanBaseURI -Api InternetDB

        Removes the base URI of the Shodan InternetDB API from the global variable

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Remove-ShodanBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('REST', 'InternetDB')]
        [string]$Api = 'REST'
    )

    begin {}

    process {

        $VariableName = if ($Api -eq 'InternetDB') { 'ShodanModuleInternetDBBaseURI' } else { 'ShodanModuleBaseURI' }

        if (Get-Variable -Name $VariableName -Scope Global -ErrorAction SilentlyContinue) {
            if ($PSCmdlet.ShouldProcess($VariableName)) {
                Remove-Variable -Name $VariableName -Scope Global -Force
            }
        }
        else { Write-Warning "The Shodan [ $Api ] base URI variable is not set. Nothing to remove" }

    }

    end {}

}
