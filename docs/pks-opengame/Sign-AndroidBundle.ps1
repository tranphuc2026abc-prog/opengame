param(
    [Parameter(Mandatory = $true)]
    [string]$Bundle,
    [string]$KeyStore = (Join-Path $env:LOCALAPPDATA 'PKS\Android\pks-upload.p12')
)
$ErrorActionPreference = 'Stop'
$source = Get-Item -LiteralPath $Bundle
if ($source.Extension -ne '.aab') { throw 'Select a release .aab file.' }
$key = [IO.Path]::GetFullPath($KeyStore)
$signed = Join-Path $source.DirectoryName ($source.BaseName + '-signed.aab')
if (Test-Path -LiteralPath $signed) { throw 'The signed output already exists.' }
$keytool = (Get-Command keytool.exe).Source
$jarsigner = (Get-Command jarsigner.exe).Source
$secret = Read-Host 'Enter the upload keystore password (use 16+ characters for a new store)' -AsSecureString
$handle = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try {
    $env:PKS_SIGNING_SESSION_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($handle)
    if (!(Test-Path -LiteralPath $key)) {
        if ($secret.Length -lt 16) { throw 'Choose a password with at least 16 characters.' }
        New-Item -ItemType Directory -Path (Split-Path -Parent $key) -Force | Out-Null
        & $keytool -genkeypair -keystore $key -storetype PKCS12 -storepass:env PKS_SIGNING_SESSION_PASSWORD -alias pks-upload -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=PKS Mini Games Upload'
        if ($LASTEXITCODE -ne 0) { throw 'Upload key creation failed.' }
    }
    & $jarsigner -keystore $key -storepass:env PKS_SIGNING_SESSION_PASSWORD -signedjar $signed $source.FullName pks-upload
    if ($LASTEXITCODE -ne 0) { throw 'Android bundle signing failed.' }
    & $jarsigner -verify $signed
    if ($LASTEXITCODE -ne 0) { throw 'Android bundle signature verification failed.' }
    Write-Output "Signed AAB: $signed"
} finally {
    Remove-Item Env:PKS_SIGNING_SESSION_PASSWORD -ErrorAction SilentlyContinue
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($handle)
    $secret.Dispose()
}
