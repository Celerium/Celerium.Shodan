function Get-ShodanAPIKey {
<#
    .SYNOPSIS
        Gets the Shodan API key

    .DESCRIPTION
        The Get-ShodanAPIKey cmdlet gets the Shodan API key from
        the global variable and returns it

        By default the API key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API key in plain text

    .EXAMPLE
        Get-ShodanAPIKey

        Gets the API key and returns it as a SecureString

    .EXAMPLE
        Get-ShodanAPIKey -AsPlainText

        Gets the API key and returns it as plain text

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Get-ShodanAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        $BSTR = [IntPtr]::Zero

        try {

            if ($ShodanModuleApiKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ShodanModuleApiKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $ShodanModuleApiKey }

            }
            else { Write-Warning "The Shodan API key is not set. Run Add-ShodanAPIKey to set the API key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR -ne [IntPtr]::Zero) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
