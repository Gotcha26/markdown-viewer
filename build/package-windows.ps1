<#
.SYNOPSIS
  Construit le paquet de l'extension sous Windows.

.DESCRIPTION
  build/package.sh se termine par `zip -r`, or Git for Windows ne fournit pas
  `zip`. Ce script rejoue le build puis produit l'archive avec .NET.

  Nuance importante : Firefox exige que manifest.json soit a la RACINE de
  l'archive, alors que Chrome attend un dossier `markdown-viewer/` englobant.
  CreateFromDirectory(..., includeBaseDirectory: $false) donne la forme Firefox.

.EXAMPLE
  pwsh -File build/package-windows.ps1 -Browser firefox
#>
[CmdletBinding()]
param(
  [ValidateSet('firefox', 'chrome')]
  [string] $Browser = 'firefox'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root  = Split-Path $PSScriptRoot -Parent
$stage = Join-Path $PSScriptRoot 'tmp\markdown-viewer'
$zip   = Join-Path $root 'markdown-viewer.zip'

# package.sh echoue sur l'etape `zip` (attendu) mais laisse build/tmp/ rempli.
Write-Host "==> build/package.sh $Browser" -ForegroundColor Cyan
& bash -c "cd '$($root -replace '\\','/')' && sh build/package.sh $Browser"

if (-not (Test-Path $stage)) {
  throw "Le build n'a pas produit $stage - le probleme est en amont de l'archivage."
}

if (Test-Path $zip) { Remove-Item $zip -Force }

if ($Browser -eq 'firefox') {
  # contenu a la racine de l'archive
  [System.IO.Compression.ZipFile]::CreateFromDirectory(
    $stage, $zip, [System.IO.Compression.CompressionLevel]::Optimal, $false)
}
else {
  # dossier markdown-viewer/ englobant
  [System.IO.Compression.ZipFile]::CreateFromDirectory(
    (Split-Path $stage -Parent), $zip,
    [System.IO.Compression.CompressionLevel]::Optimal, $false)
}

Remove-Item (Join-Path $PSScriptRoot 'tmp') -Recurse -Force

$size = [math]::Round((Get-Item $zip).Length / 1MB, 2)
Write-Host "==> $zip  ($size Mo)" -ForegroundColor Green
