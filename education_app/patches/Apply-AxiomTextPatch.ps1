$ErrorActionPreference = "Stop"

$cacheRoot = if ($env:PUB_CACHE) {
    $env:PUB_CACHE
} else {
    Join-Path $env:LOCALAPPDATA "Pub\Cache"
}

$packagePath = Join-Path $cacheRoot "hosted\pub.myket.ir\axiomtext-0.2.1"
$packagePubspec = Join-Path $packagePath "pubspec.yaml"
$enginePath = Join-Path $packagePath "assets\editor\engine.js"

if (!(Test-Path $packagePubspec) -or !(Test-Path $enginePath)) {
    throw "AxiomText 0.2.1 was not found in the expected Pub Cache location: $packagePath"
}

$versionLine = Select-String -Path $packagePubspec -Pattern '^version:\s*0\.2\.1\s*$'
if (!$versionLine) {
    throw "Unexpected AxiomText package version. Patch was not applied."
}

$content = [System.IO.File]::ReadAllText($enginePath)

$original = 't.rows=2;let e=lo();'
$patched = 't.rows=2;t.dir="ltr";t.style.textAlign="left";let e=lo();'

if ($content.Contains($patched)) {
    Write-Host "AxiomText patch is already applied." -ForegroundColor Green
    exit 0
}

$count = ([regex]::Matches(
    $content,
    [regex]::Escape($original)
)).Count

if ($count -ne 1) {
    throw "Expected exactly one original target, found $count. No file was changed."
}

$content = $content.Replace($original, $patched)

[System.IO.File]::WriteAllText(
    $enginePath,
    $content,
    [System.Text.UTF8Encoding]::new($false)
)

$verification = [System.IO.File]::ReadAllText($enginePath)

if (!$verification.Contains($patched)) {
    throw "Patch verification failed."
}

Write-Host "AxiomText 0.2.1 patch applied and verified." -ForegroundColor Green
