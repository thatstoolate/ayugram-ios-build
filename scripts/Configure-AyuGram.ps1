$ErrorActionPreference = "Stop"

$apiId = Read-Host "Your Telegram API ID"
if ($apiId -notmatch '^\d+$') {
    throw "API ID must contain digits only."
}

$secureHash = Read-Host "Your Telegram API Hash (input is hidden)" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureHash)
try {
    $apiHash = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}

if ($apiHash -notmatch '^[0-9a-fA-F]{32}$') {
    throw "API Hash must be 32 hexadecimal characters."
}

$teamId = Read-Host "Apple Developer Team ID (leave blank for simulator-only work)"
if ($teamId -and $teamId -notmatch '^[A-Za-z0-9]{10}$') {
    throw "Team ID should contain 10 letters or digits."
}

$config = [ordered]@{
    bundle_id = "app.ayugram.ios"
    api_id = $apiId
    api_hash = $apiHash
    team_id = $teamId
    is_internal_build = "true"
    is_appstore_build = "false"
    appstore_id = "0"
    app_specific_url_scheme = "ayugram"
    premium_iap_product_id = ""
    enable_siri = $false
    enable_icloud = $false
}

$root = Split-Path -Parent $PSScriptRoot
$target = Join-Path $root "build-system\ayugram-dev-configuration.json"
$json = $config | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText($target, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))

$apiHash = $null
$secureHash.Dispose()
Write-Host "Local AyuGram configuration saved. Credentials were not printed."
Write-Host "File: $target"
