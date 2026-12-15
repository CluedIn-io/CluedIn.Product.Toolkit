function Check-ImportResult {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)][Object]$Result,
        [string]$Type = $null
    )

    foreach ($importError in $Result.errors) {
        if ($importError.message -match '409') {
            if($Type -eq 'vocab') {
                Write-Host "Skipping vocab already exists or was unchanged" -ForegroundColor 'Cyan'
            } else {
                Write-Warning "An entry already exists"
            }
            continue
        }

        # The gateway reports a failed REST call as "<status>: <status text>" and puts the server's reason in the response body
        $reason = $importError.extensions.response.body
        if ($reason -and $reason -isnot [string]) { $reason = $reason | ConvertTo-Json -Compress -Depth 5 }

        if ($reason) {
            Write-Warning "Failed: $($importError.message) - $reason"
        } else {
            Write-Warning "Failed: $($importError.message)"
        }
    }
}
