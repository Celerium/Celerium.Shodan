function Get-ShodanAccountProfile {
<#
    .SYNOPSIS
        Gets the information about the Shodan account linked to the API key

    .DESCRIPTION
        The Get-ShodanAccountProfile cmdlet returns information about the Shodan
        account that is linked to the API key

    .EXAMPLE
        Get-ShodanAccountProfile

        Returns the profile of the Shodan account linked to the API key

    .NOTES
        Endpoint : GET /account/profile

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Account/Get-ShodanAccountProfile.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/account/profile'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
