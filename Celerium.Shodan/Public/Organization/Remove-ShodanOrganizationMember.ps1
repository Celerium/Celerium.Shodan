function Remove-ShodanOrganizationMember {
<#
    .SYNOPSIS
        Removes a member from the Shodan organization

    .DESCRIPTION
        The Remove-ShodanOrganizationMember cmdlet removes & downgrades the provided member
        from the organization

        This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER User
        The username or email of the Shodan user

    .EXAMPLE
        Remove-ShodanOrganizationMember -User 'user@example.com'

        Removes & downgrades the Shodan user user@example.com from the organization

    .EXAMPLE
        Remove-ShodanOrganizationMember -User 'user@example.com' -WhatIf

        Shows the request that would remove the user from the organization, nothing is sent

    .NOTES
        Endpoint : DELETE /org/member/{user}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Organization/Remove-ShodanOrganizationMember.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Remove', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$User
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/org/member/$([System.Uri]::EscapeDataString($User))"

        $InvokeParams = @{
            Method      = 'DELETE'
            ResourceURI = $ResourceUri
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (DELETE)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
