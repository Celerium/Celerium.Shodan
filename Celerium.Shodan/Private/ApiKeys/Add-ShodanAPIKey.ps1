function Add-ShodanAPIKey {
<#
    .SYNOPSIS
        Sets the API key used to authenticate all API calls

    .DESCRIPTION
        The Add-ShodanAPIKey cmdlet sets the API key which is used to
        authenticate all API calls made to the Shodan REST API

        The API key is stored in memory as a SecureString

        The Shodan API key can be found on the Shodan account page
            https://account.shodan.io

        The Shodan REST API expects the API key as the key query parameter of every request.
        The key is redacted from the verbose messages, error messages, & debug variables of this module

        The Shodan InternetDB API does not use authentication & never receives the API key

    .PARAMETER ApiKey
        Defines your API key as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the API key which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the API key

    .EXAMPLE
        Add-ShodanAPIKey

        Prompts to enter in the API key which will be stored as a SecureString

    .EXAMPLE
        Add-ShodanAPIKey -ApiKey 'your-api-key'

        Converts the API key to a SecureString and stores it in a global variable

    .EXAMPLE
        'your-api-key' | Add-ShodanAPIKey

        The API key is passed in from the pipeline

    .EXAMPLE
        Add-ShodanAPIKey -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the API key

    .NOTES
        This function does not use an API endpoint

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Add-ShodanAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-ShodanAPIKey')]
    Param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'ShodanModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
