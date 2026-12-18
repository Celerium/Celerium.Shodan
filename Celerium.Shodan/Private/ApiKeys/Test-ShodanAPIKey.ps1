function Test-ShodanAPIKey {
<#
    .SYNOPSIS
        Tests the Shodan API key

    .DESCRIPTION
        The Test-ShodanAPIKey cmdlet tests the base URI & API key that
        are defined by the Add-ShodanBaseURI & Add-ShodanAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /api-info endpoint of the
        Shodan REST API, which does not use any query or scan credits

        A 200 status code means the base URI & API key are valid. A 401 status code means
        the API key was not accepted

        The API key is redacted from the returned URI

    .PARAMETER BaseUri
        Define the base URI for the Shodan REST API connection
        using Shodan's URI or a custom URI

        By default the value used is the one defined by the
        Add-ShodanBaseURI function

    .EXAMPLE
        Test-ShodanAPIKey

        Tests the base URI & API key that are defined by the
        Add-ShodanBaseURI & Add-ShodanAPIKey cmdlets

    .EXAMPLE
        Test-ShodanAPIKey -BaseUri https://myapi.gateway.celerium.org

        Tests the defined base URI & the API key that was defined by
        the Add-ShodanAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/api-info?key=********

    .NOTES
        Endpoint : GET /api-info

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Test-ShodanAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $ShodanModuleBaseURI
    )

    begin { $ResourceUri = '/api-info' }

    process {

        $ApiKey = Get-ShodanAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API key are not set. Please run the Add-ShodanAPIKey & Add-ShodanBaseURI cmdlets before running this function"
            return
        }

        $TestUri    = $BaseUri.TrimEnd('/') + $ResourceUri
        $SafeUri    = $TestUri + '?key=********'
        Write-Verbose "Testing the API key against [ $SafeUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TestUri + '?key=' + [System.Uri]::EscapeDataString($ApiKey)
                'UserAgent'         = $ShodanModuleUserAgent
                'UseBasicParsing'   = $true
                # The verbose messages of Invoke-WebRequest can contain the full url, which contains the API key
                'Verbose'           = $false
                'Debug'             = $false
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            $ErrorRecord = $_

            # The original error is removed from $Error because its TargetObject contains the request url with the API key
            $StaleErrors = @($global:Error | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and [object]::ReferenceEquals($_.Exception, $ErrorRecord.Exception) })
            foreach ($StaleError in $StaleErrors) { $global:Error.Remove($StaleError) }

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $ErrorRecord.Exception.Response.StatusDescription } else { $ErrorRecord.Exception.Response.ReasonPhrase }

            $Message = "$($ErrorRecord.Exception.Message)" -replace '(?i)([?&]key=)[^&\s"'']*', '$1********'
            if ($ApiKey) { $Message = $Message.Replace($ApiKey, '********').Replace([System.Uri]::EscapeDataString($ApiKey), '********') }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $Message
                URI                 = $SafeUri
            }

        }
        finally {
            $Parameters = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $SafeUri
            }

        }

    }

    end {}

}
