function Add-ShodanOrganizationMember {
<#
    .SYNOPSIS
        Adds a Shodan user to the organization

    .DESCRIPTION
        The Add-ShodanOrganizationMember cmdlet adds a Shodan user to the organization
        and upgrades them

        This cmdlet is part of the Manage Organization (Enterprise) methods of the Shodan API

        This is a write function. It changes data in Shodan. Use -WhatIf to see the request without sending it

    .PARAMETER User
        The username or email of the Shodan user

    .PARAMETER Notify
        Sends an email notification to the user

    .EXAMPLE
        Add-ShodanOrganizationMember -User 'user@example.com'

        Adds the Shodan user user@example.com to the organization

    .EXAMPLE
        Add-ShodanOrganizationMember -User 'user@example.com' -Notify -WhatIf

        Shows the request that would add the user to the organization & send an email notification, nothing is sent

    .NOTES
        Endpoint : PUT /org/member/{user}

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Organization/Add-ShodanOrganizationMember.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Add', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$User,

        [Parameter(Mandatory = $false)]
        [switch]$Notify
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri    = "/org/member/$([System.Uri]::EscapeDataString($User))"
        $UriParameters  = Get-ShodanUriParameter -BoundParameter $PSBoundParameters -Exclude 'User'

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-ShodanRequest @InvokeParams
        }

    }

    end {}

}
