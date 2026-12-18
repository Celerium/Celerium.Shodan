function Get-ShodanOrganization {
<#
    .SYNOPSIS
        Gets general information about the Shodan organization

    .DESCRIPTION
        The Get-ShodanOrganization cmdlet returns information about your organization such as
        the list of its members, upgrades, authorized domains, & more

        This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

    .EXAMPLE
        Get-ShodanOrganization

        Returns the general information of the organization linked to the API key

    .NOTES
        Endpoint : GET /org

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Organization/Get-ShodanOrganization.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    param ()

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/org'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-ShodanRequest @InvokeParams

    }

    end {}

}
