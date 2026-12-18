$ErrorActionPreference = "Stop"

# Use local Pub Cache
$env:PUB_CACHE = "D:\Pub\Cache"

# Use Myket Pub mirror
$env:PUB_HOSTED_URL = "https://pub.myket.ir"
$env:FLUTTER_STORAGE_BASE_URL = "https://pub.myket.ir"

Write-Host "Running flutter pub get..." -ForegroundColor Cyan

flutter pub get

if ($LASTEXITCODE -ne 0) {
    throw "flutter pub get failed. AxiomText patch was not executed."
}

Write-Host "`nApplying local AxiomText patch..." -ForegroundColor Cyan

& "$PSScriptRoot\..\patches\Apply-AxiomTextPatch.ps1"

if ($LASTEXITCODE -ne 0) {
    throw "AxiomText patch execution failed."
}

Write-Host "`nDependencies and AxiomText patch are ready." -ForegroundColor Green
