param(
    [string]$TargetRepoPath = (Get-Location).Path,
    [switch]$SkipLegacyAlias
)

$ErrorActionPreference = "Stop"

# LDRAGO - SF Package Generator installer

function Set-ObjectProperty {
    param(
        [Parameter(Mandatory = $true)]
        [object]$Object,
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [Parameter(Mandatory = $true)]
        [object]$Value
    )

    $property = $Object.PSObject.Properties[$Name]
    if ($null -ne $property) {
        $property.Value = $Value
        return
    }

    $Object | Add-Member -NotePropertyName $Name -NotePropertyValue $Value
}

$sourceScriptPath = Join-Path $PSScriptRoot "build-package-from-commit.js"
if (-not (Test-Path -LiteralPath $sourceScriptPath)) {
    throw "File sorgente non trovato: $sourceScriptPath"
}

$resolvedRepoPath = [System.IO.Path]::GetFullPath($TargetRepoPath)
$packageJsonPath = Join-Path $resolvedRepoPath "package.json"
$sfdxProjectPath = Join-Path $resolvedRepoPath "sfdx-project.json"

if (-not (Test-Path -LiteralPath $packageJsonPath)) {
    throw "package.json non trovato nella cartella target: $resolvedRepoPath"
}

if (-not (Test-Path -LiteralPath $sfdxProjectPath)) {
    Write-Warning "sfdx-project.json non trovato in $resolvedRepoPath. Procedo comunque."
}

$targetScriptDir = Join-Path $resolvedRepoPath "scripts\manifest"
$targetScriptPath = Join-Path $targetScriptDir "build-package-from-commit.js"
$commandValue = "node .\\scripts\\manifest\\build-package-from-commit.js"

New-Item -ItemType Directory -Path $targetScriptDir -Force | Out-Null
Copy-Item -LiteralPath $sourceScriptPath -Destination $targetScriptPath -Force

$packageJsonRaw = Get-Content -LiteralPath $packageJsonPath -Raw -Encoding UTF8
$packageJson = $packageJsonRaw | ConvertFrom-Json

if ($null -eq $packageJson.scripts) {
    Set-ObjectProperty -Object $packageJson -Name "scripts" -Value ([pscustomobject]@{})
}

Set-ObjectProperty -Object $packageJson.scripts -Name "sf-pkg-gen" -Value $commandValue

if (-not $SkipLegacyAlias) {
    Set-ObjectProperty -Object $packageJson.scripts -Name "manifest:from-commit" -Value $commandValue
}

$legacyAliasProperty = $packageJson.scripts.PSObject.Properties["package-gen"]
if ($null -ne $legacyAliasProperty) {
    $packageJson.scripts.PSObject.Properties.Remove("package-gen")
}

$backupPath = "$packageJsonPath.sf-pkg-gen.bak"
Copy-Item -LiteralPath $packageJsonPath -Destination $backupPath -Force

$updatedJson = $packageJson | ConvertTo-Json -Depth 100
Set-Content -LiteralPath $packageJsonPath -Value ($updatedJson + [Environment]::NewLine) -Encoding UTF8

Write-Host "Installazione completata." -ForegroundColor Green
Write-Host "Repo target: $resolvedRepoPath"
Write-Host "Script copiato in: $targetScriptPath"
Write-Host "Backup package.json: $backupPath"
Write-Host ""
Write-Host "Comando disponibile:"
Write-Host "  npm run sf-pkg-gen -- <sha-o-ref>"

if (-not $SkipLegacyAlias) {
    Write-Host "Alias legacy disponibile:"
    Write-Host "  npm run manifest:from-commit -- <sha-o-ref>"
}
