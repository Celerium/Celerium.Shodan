function Invoke-ShodanRequest {
<#
    .SYNOPSIS
        Makes an API request to the Shodan REST API or the Shodan InternetDB API

    .DESCRIPTION
        The Invoke-ShodanRequest cmdlet invokes an API request to either the Shodan REST API
        or the Shodan InternetDB API

        This is an internal function that is used by all public functions

        Shodan REST API (-Api REST)
            - The base URI is defined by Add-ShodanBaseURI (default https://api.shodan.io)
            - The API key defined by Add-ShodanAPIKey is sent as the key query parameter of every request

        Shodan InternetDB API (-Api InternetDB)
            - The base URI is defined by Add-ShodanBaseURI -Api InternetDB (default https://internetdb.shodan.io)
            - InternetDB does not use authentication, the API key is never sent

        The API key is redacted from the verbose messages, the error messages, & the
        Invoke_ShodanRequest_Parameters debug variable

        GET requests are read-only. Any request that is not a GET request is a write request.
        Write requests are never retried

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI of the API defined by the Api parameter

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri

        Arrays are sent as comma separated lists, dates are converted to UTC,
        and booleans are sent as lowercase true\false values

        A key parameter is ignored, the API key is always added by this function

    .PARAMETER Body
        Object to send as the request body

        With a BodyType of Json the object is converted to JSON, a string is sent as is & must already be JSON

        With a BodyType of Form the keys of the hashtable are sent as an
        application/x-www-form-urlencoded body, a string is sent as is & must already be url encoded

    .PARAMETER BodyType
        Defines how the request body is encoded

        Allowed values:
        'Json', 'Form'

    .PARAMETER Api
        Defines which Shodan API receives the request

        Allowed values:
        'REST', 'InternetDB'

        REST        = Shodan REST API, requires an API key
        InternetDB  = Shodan InternetDB API, does not use an API key

    .EXAMPLE
        Invoke-ShodanRequest -Method GET -ResourceURI '/shodan/host/count' -UriFilter @{ query = 'apache'; facets = 'country' }

        Sends a GET request to https://api.shodan.io/shodan/host/count?facets=country&query=apache&key=<API key>

    .EXAMPLE
        Invoke-ShodanRequest -Method POST -ResourceURI '/notifier' -Body @{ provider = 'email'; to = 'user@example.com' } -BodyType Form

        Sends a write request with an application/x-www-form-urlencoded body

    .EXAMPLE
        Invoke-ShodanRequest -ResourceURI '/203.0.113.10' -Api InternetDB

        Sends a GET request to https://internetdb.shodan.io/203.0.113.10 without an API key

    .NOTES
        This function does not call a specific endpoint, it is used by all public functions

    .LINK
        https://celerium.github.io/Celerium.Shodan/site/Internal/Invoke-ShodanRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('GET', 'POST', 'PUT', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter(Mandatory = $false)]
        [hashtable]$UriFilter,

        [Parameter(Mandatory = $false)]
        $Body,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Json', 'Form')]
        [string]$BodyType = 'Json',

        [Parameter(Mandatory = $false)]
        [ValidateSet('REST', 'InternetDB')]
        [string]$Api = 'REST'
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $Redacted       = '********'

        if ($Api -eq 'InternetDB') {
            $BaseUri    = Get-ShodanBaseURI -Api InternetDB -WarningAction SilentlyContinue
            $ApiKey     = $null
            if (-not $BaseUri) {
                throw "No InternetDB base URI found, please run Add-ShodanBaseURI -Api InternetDB to continue"
            }
        }
        else {
            $BaseUri    = Get-ShodanBaseURI -Api REST -WarningAction SilentlyContinue
            $ApiKey     = Get-ShodanAPIKey -AsPlainText -WarningAction SilentlyContinue
            if (-not $BaseUri -or -not $ApiKey) {
                throw "No API key or base URI found, please run Add-ShodanAPIKey & Add-ShodanBaseURI to continue"
            }
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $ResourceURI    = '/' + $ResourceURI.TrimStart('/')
        $JsonDepth      = if ($ShodanModuleJSONConversionDepth) { [int]$ShodanModuleJSONConversionDepth } else { 100 }

        # Removes the API key from any text that is shown to the user
        $HideApiKey = {
            param ([string]$Text)
            if (-not $Text) { return $Text }
            $Text = $Text -replace '(?i)([?&]key=)[^&\s"''#]*', "`$1$Redacted"
            if ($ApiKey) {
                $Text = $Text.Replace($ApiKey, $Redacted).Replace([System.Uri]::EscapeDataString($ApiKey), $Redacted)
            }
            return $Text
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Sending a [ $Method ] request to the [ $Api ] API"

        $Filter = @{}
        foreach ($Key in $UriFilter.Keys) {
            if ("$Key" -eq 'key') { continue }
            $Filter[$Key] = $UriFilter[$Key]
        }

        $QueryString    = ConvertTo-ShodanQueryString -UriFilter $Filter
        $SafeQuery      = $QueryString

        if ($Api -eq 'REST') {
            $KeyPair    = 'key=' + [System.Uri]::EscapeDataString($ApiKey)
            $QueryString= if ($QueryString) { "$QueryString&$KeyPair" } else { $KeyPair }
            $SafeQuery  = if ($SafeQuery) { "$SafeQuery&key=$Redacted" } else { "key=$Redacted" }
        }

        $TargetUri  = $BaseUri + $ResourceURI
        $SafeUri    = $TargetUri
        if ($QueryString)   { $TargetUri    = $TargetUri + '?' + $QueryString }
        if ($SafeQuery)     { $SafeUri      = $SafeUri + '?' + $SafeQuery }

        $RequestBody = $null
        $ContentType = $null

        if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body) {

            switch ($BodyType) {

                'Form' {
                    if ($Body -is [string]) { $RequestBody = $Body }
                    elseif ($Body -is [System.Collections.IDictionary]) {
                        $FormData = @{}
                        foreach ($Key in $Body.Keys) { $FormData["$Key"] = $Body[$Key] }
                        $RequestBody = ConvertTo-ShodanQueryString -UriFilter $FormData
                    }
                    else { throw "[ $FunctionName ] - A form body must be a hashtable or a url encoded string, not a [ $($Body.GetType().FullName) ]" }
                    $ContentType = 'application/x-www-form-urlencoded'
                }

                'Json' {
                    $RequestBody = if ($Body -is [string]) { $Body } else { ConvertTo-Json -InputObject $Body -Depth $JsonDepth -Compress }
                    $ContentType = 'application/json'
                }

            }

        }

        $InvokeParams = @{
            Method          = $Method
            Uri             = $TargetUri
            UserAgent       = $ShodanModuleUserAgent
            UseBasicParsing = $true
            ErrorAction     = 'Stop'
            # The verbose & debug messages of Invoke-WebRequest can contain the full url, which contains the API key
            Verbose         = $false
            Debug           = $false
        }

        if ($null -ne $RequestBody) {
            # The body is sent as UTF-8 bytes so that Windows PowerShell does not change the encoding
            $InvokeParams.Body          = [System.Text.Encoding]::UTF8.GetBytes($RequestBody)
            $InvokeParams.ContentType   = $ContentType
        }
        elseif ($Method -in 'POST', 'PUT') {
            # An empty body makes sure a Content-Length of 0 is sent
            $InvokeParams.Body = [byte[]]@()
        }

        # Keeps the API key out of the debug variable
        $DebugParams = @{
            Method      = $Method
            Uri         = $SafeUri
            Api         = $Api
            UserAgent   = $ShodanModuleUserAgent
        }
        if ($null -ne $RequestBody) {
            $DebugParams.Body           = $RequestBody
            $DebugParams.ContentType    = $ContentType
        }
        Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        Write-Verbose "[ $FunctionName ] - [ $Method ] [ $SafeUri ]"

        $RetryCount = 0
        $RetryMax   = 3
        $Response   = $null
        $HasResult  = $false

        while (-not $HasResult) {

            try {

                $WebResponse    = Invoke-WebRequest @InvokeParams
                $Bytes          = $WebResponse.RawContentStream.ToArray()
                $ResponseType   = "$($WebResponse.Headers['Content-Type'])"

                # Windows PowerShell decodes responses without a charset as ISO-8859-1
                $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

                if ($Content.Trim() -and ($ResponseType -match 'json' -or $Content.TrimStart() -match '^[\{\[]')) {
                    $Response = $Content | ConvertFrom-Json

                    # An array with zero or one item is not returned as an array when it is converted from JSON
                    if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }
                }
                elseif ($Content.Trim()) { $Response = $Content }
                else { $Response = [PSCustomObject]@{} }

                $HasResult = $true

            }
            catch {

                $ErrorRecord    = $_
                $StatusCode     = $null
                $RetryAfter     = $null

                # The original error is removed from $Error because its TargetObject contains the request url with the API key
                $StaleErrors = @($global:Error | Where-Object { $_ -is [System.Management.Automation.ErrorRecord] -and [object]::ReferenceEquals($_.Exception, $ErrorRecord.Exception) })
                foreach ($StaleError in $StaleErrors) { $global:Error.Remove($StaleError) }

                if ($ErrorRecord.Exception.Response) {
                    $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                    try {
                        $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                        if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                            if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                        }
                        elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                    }
                    catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                }

                # Prefer the error returned by the API
                #   REST        - { "error": "..." }
                #   InternetDB  - { "detail": "..." } or { "detail": [ { "msg": "..." } ] }
                $Detail = $ErrorRecord.Exception.Message
                $ErrorBody = $ErrorRecord.ErrorDetails.Message

                # Windows PowerShell does not always add the response body to the error details
                if (-not $ErrorBody -and $ErrorRecord.Exception.Response -and $ErrorRecord.Exception.Response.PSObject.Methods['GetResponseStream']) {
                    try {
                        $ErrorStream = $ErrorRecord.Exception.Response.GetResponseStream()
                        if ($ErrorStream.CanSeek) { $null = $ErrorStream.Seek(0, [System.IO.SeekOrigin]::Begin) }
                        $ErrorReader = [System.IO.StreamReader]::new($ErrorStream, [System.Text.Encoding]::UTF8)
                        $ErrorBody = $ErrorReader.ReadToEnd()
                        $ErrorReader.Dispose()
                    }
                    catch { Write-Verbose "[ $FunctionName ] - Unable to read the error response body" }
                }

                if ($ErrorBody) {
                    try {
                        $ApiError = $ErrorBody | ConvertFrom-Json -ErrorAction Stop
                        if ($ApiError.error)        { $Detail = "$($ApiError.error)" }
                        elseif ($ApiError.detail)   {
                            $Detail = if ($ApiError.detail -is [string]) { $ApiError.detail }
                                      else { (@($ApiError.detail) | ForEach-Object { if ($_.msg) { "$($_.msg) [ $(@($_.loc) -join '.') ]" } else { "$_" } }) -join '; ' }
                        }
                        elseif ($ApiError.message)  { $Detail = "$($ApiError.message)" }
                        else                        { $Detail = $ErrorBody }
                    }
                    catch { $Detail = $ErrorBody }
                }

                $Detail = & $HideApiKey ("$Detail".Trim())
                # Some errors are returned as an HTML page
                $Detail = (($Detail -replace '<[^>]+>', ' ') -replace '\s+', ' ').Trim()
                if ($Detail.Length -gt 500) { $Detail = $Detail.Substring(0, 500) + '...' }

                # A write request is never sent again because it could be applied twice
                $Retryable = (-not $IsWrite) -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 ) )

                if (-not $Retryable) {
                    Write-Warning 'The [ Invoke_ShodanRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                    switch ($StatusCode) {
                        401     { throw "Invoke-ShodanRequest : [ 401 ] Unauthorized, verify the API key - $Detail - [ $ResourceURI ]" }
                        403     { throw "Invoke-ShodanRequest : [ 403 ] Forbidden, the API key or plan is not allowed to access this resource - $Detail - [ $ResourceURI ]" }
                        404     { throw "Invoke-ShodanRequest : [ 404 ] Not found - $Detail - [ $ResourceURI ]" }
                        default { throw "Invoke-ShodanRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                    }
                }

                $RetryCount++
                if ($RetryCount -ge $RetryMax) {
                    throw "Invoke-ShodanRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                }

                $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                Write-Warning "Invoke-ShodanRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                Start-Sleep -Seconds $WaitTime

            }

        }

        return $Response

    }

    end {
        $ApiKey = $null
    }

}
