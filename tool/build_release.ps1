# Build a signed release Android App Bundle for Google Play.
# Requires android/key.properties and upload keystore - see RELEASE_GUIDE.md.

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$Flutter = "C:\Users\Patryk\development\flutter\bin\flutter.bat"
if (-not (Test-Path $Flutter)) {
    $Flutter = "flutter"
}

$JavaHome = "C:\Program Files\Eclipse Adoptium\jdk-17.0.14.7-hotspot"
if (Test-Path $JavaHome) {
    $env:JAVA_HOME = $JavaHome
} else {
    Write-Warning "JDK not found at $JavaHome - set JAVA_HOME manually if the build fails."
}

$KeyProperties = Join-Path $ProjectRoot "android\key.properties"
if (-not (Test-Path $KeyProperties)) {
    Write-Warning "android/key.properties not found. Run tool/setup_signing.ps1 first."
}

Write-Host "Running flutter pub get..."
& $Flutter pub get
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Building release app bundle..."
& $Flutter build appbundle --release
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$AabPath = Join-Path $ProjectRoot "build\app\outputs\bundle\release\app-release.aab"
Write-Host ""
Write-Host "Done. Upload this file to Google Play Console:"
Write-Host "  $AabPath"
