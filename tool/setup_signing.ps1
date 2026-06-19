# One-time signing setup for Fusion Stack.
# Generates upload keystore + android/key.properties (both gitignored).
# Passwords are saved locally to android/signing-credentials.local.txt — keep that file safe.

$ErrorActionPreference = "Stop"

$AndroidDir = Join-Path $PSScriptRoot "..\android" | Resolve-Path
$KeystorePath = Join-Path $AndroidDir "upload-keystore.jks"
$KeyPropertiesPath = Join-Path $AndroidDir "key.properties"
$CredentialsPath = Join-Path $AndroidDir "signing-credentials.local.txt"

if (Test-Path $KeystorePath) {
    Write-Host "Keystore already exists: $KeystorePath"
    if (-not (Test-Path $KeyPropertiesPath)) {
        Write-Error "key.properties missing but keystore exists. Restore key.properties manually."
    }
    exit 0
}

$JavaHome = "C:\Program Files\Eclipse Adoptium\jdk-17.0.14.7-hotspot"
$Keytool = Join-Path $JavaHome "bin\keytool.exe"
if (-not (Test-Path $Keytool)) {
    $Keytool = "keytool"
}

function New-RandomPassword {
    param([int]$Length = 24)
    $chars = "abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    -join ((1..$Length) | ForEach-Object { $chars[(Get-Random -Maximum $chars.Length)] })
}

$storePassword = New-RandomPassword
$keyPassword = $storePassword
$alias = "upload"

Write-Host "Generating upload keystore..."
& $Keytool -genkeypair -v `
    -storetype JKS `
    -keyalg RSA `
    -keysize 2048 `
    -validity 10000 `
    -alias $alias `
    -keystore $KeystorePath `
    -storepass $storePassword `
    -keypass $keyPassword `
    -dname "CN=Fusion Stack, OU=Mobile, O=Patryk, L=Poland, ST=Poland, C=PL"

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$propsContent = @(
    "storePassword=$storePassword"
    "keyPassword=$keyPassword"
    "keyAlias=$alias"
    "storeFile=../upload-keystore.jks"
) -join "`n"
[System.IO.File]::WriteAllText($KeyPropertiesPath, "$propsContent`n", [System.Text.UTF8Encoding]::new($false))

@(
    "Fusion Stack - upload keystore credentials"
    "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    ""
    "Keystore: android/upload-keystore.jks"
    "Alias: $alias"
    "Store password: $storePassword"
    "Key password: $keyPassword"
    ""
    "BACK UP THIS FILE AND THE .jks FILE."
    "You need them for every Play Store update."
) | Set-Content -Path $CredentialsPath -Encoding UTF8

Write-Host ""
Write-Host "Done."
Write-Host "  Keystore:     $KeystorePath"
Write-Host "  Properties:   $KeyPropertiesPath"
Write-Host "  Credentials:  $CredentialsPath"
Write-Host ""
Write-Host "Save signing-credentials.local.txt to your password manager, then keep the .jks backup offline."
