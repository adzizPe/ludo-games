$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:USERPROFILE '.android\ludo-games-upload'
if ((Get-PSDrive C).Free -lt 7GB) { throw 'Insufficient system disk space' }
$secret = Get-Content -LiteralPath (Join-Path $dir 'password.dpapi') | ConvertTo-SecureString
Push-Location (Split-Path $PSScriptRoot)
try {
    $env:LUDO_UPLOAD_STORE = (Resolve-Path (Join-Path $dir 'upload.p12')).Path
    $env:LUDO_UPLOAD_PASSWORD = [Net.NetworkCredential]::new('', $secret).Password
    flutter build appbundle --release
    if ($LASTEXITCODE) { throw 'Bundle build failed' }
} finally {
    Remove-Item Env:LUDO_UPLOAD_PASSWORD, Env:LUDO_UPLOAD_STORE -ErrorAction SilentlyContinue
    Pop-Location
}
