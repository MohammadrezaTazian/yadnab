
$ErrorActionPreference = "Stop"

$cacheRoot = if ($env:PUB_CACHE) {
    $env:PUB_CACHE
} else {
    Join-Path $env:LOCALAPPDATA "Pub\Cache"
}

$packagePath = Join-Path $cacheRoot "hosted\pub.myket.ir\axiomtext-0.2.1"
$packagePubspec = Join-Path $packagePath "pubspec.yaml"
$enginePath = Join-Path $packagePath "assets\editor\engine.js"
$themePath = Join-Path $packagePath "lib\src\theme.dart"
$editorPath = Join-Path $packagePath "lib\src\editor.dart"

# Validate package files
foreach ($file in @(
    $packagePubspec,
    $enginePath,
    $themePath,
    $editorPath
)) {
    if (!(Test-Path $file)) {
        throw "Required AxiomText file not found: $file"
    }
}

# Validate package version
$versionLine = Select-String `
    -Path $packagePubspec `
    -Pattern '^version:\s*0\.2\.1\s*$'

if (!$versionLine) {
    throw "Unexpected AxiomText package version. Patch was not applied."
}

# Patch 1: engine.js
$engineContent = [System.IO.File]::ReadAllText($enginePath)

$engineOriginal = 't.rows=2;let e=lo();'
$enginePatched = 't.rows=2;t.dir="ltr";t.style.textAlign="left";let e=lo();'

if ($engineContent.Contains($enginePatched)) {
    Write-Host "Engine patch already applied." -ForegroundColor Green
}
else {
    $count = ([regex]::Matches(
        $engineContent,
        [regex]::Escape($engineOriginal)
    )).Count

    if ($count -ne 1) {
        throw "Expected exactly one engine target, found $count."
    }

    $engineContent = $engineContent.Replace(
        $engineOriginal,
        $enginePatched
    )

    [System.IO.File]::WriteAllText(
        $enginePath,
        $engineContent,
        [System.Text.UTF8Encoding]::new($false)
    )

    Write-Host "Engine patch applied." -ForegroundColor Green
}

# Patch 2: migrate AxiomText imports to material_ui
$oldImportPattern = '(?m)^// Flutter 3\.47\+ prefers package:material_ui / cupertino_ui; kept for older Flutter\.\r?\n// ignore: deprecated_member_use\r?\nimport ''package:flutter/material\.dart'';$'

$newImport = "import 'package:material_ui/material_ui.dart';"

foreach ($file in @($themePath, $editorPath)) {
    $content = [System.IO.File]::ReadAllText($file)

    $oldCount = ([regex]::Matches(
        $content,
        $oldImportPattern
    )).Count

    if ($oldCount -eq 1) {
        $content = [regex]::Replace(
            $content,
            $oldImportPattern,
            $newImport
        )

        [System.IO.File]::WriteAllText(
            $file,
            $content,
            [System.Text.UTF8Encoding]::new($false)
        )

        Write-Host "Material import migrated: $file" -ForegroundColor Green
    }
    elseif ($oldCount -eq 0) {
        $newCount = ([regex]::Matches(
            $content,
            [regex]::Escape($newImport)
        )).Count

        if ($newCount -ne 1) {
            throw "Unexpected import state in $file. No further changes made."
        }

        Write-Host "Material import already migrated: $file" -ForegroundColor Green
    }
    else {
        throw "Expected exactly one old import in $file, found $oldCount."
    }
}

# Final verification
foreach ($file in @($themePath, $editorPath)) {
    $content = [System.IO.File]::ReadAllText($file)

    if ($content.Contains("package:flutter/material.dart")) {
        throw "Old Flutter Material import still exists in $file"
    }

    if (!$content.Contains($newImport)) {
        throw "New Material UI import verification failed in $file"
    }
}

$engineVerification = [System.IO.File]::ReadAllText($enginePath)

if (!$engineVerification.Contains($enginePatched)) {
    throw "Engine patch verification failed."
}

Write-Host "`nAll AxiomText patches applied and verified." -ForegroundColor Green
