<#
.SYNOPSIS
  Stages Bunker as a map package: build/package/{Mods/Bunker/mod.json, Mods/Bunker/CREDITS.md, Bunker_P.pak}.
.DESCRIPTION
  A map package holds only its mod.json (this repo's, byte for byte), its credits file and its pak (spec-map-mods-v1).
  The pak is cooked in the map workspace and never committed: pass its path with -Pak. Writes only build/package/
  (ignored by git), deleted first. Exit 0 on success; a missing file or a bad mod.json stops it (exit 1).
.EXAMPLE
  ./build.ps1 -Pak <path to Bunker_P.pak>
#>
param([Parameter(Mandatory)] [string] $Pak)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$manifest = Get-Content (Join-Path $here 'mod.json') -Raw | ConvertFrom-Json
$name = $manifest.name
if ($name -isnot [string] -or $name -cnotmatch '^[A-Za-z0-9][A-Za-z0-9_-]*\z') { throw "mod.json name '$name' is not a folder name" }
$credits = $manifest.map.credits
if (-not (Test-Path -LiteralPath (Join-Path $here $credits) -PathType Leaf)) { throw "missing $credits" }
if (-not (Test-Path -LiteralPath $Pak -PathType Leaf)) { throw "no pak at -Pak" }
if ((Split-Path $Pak -Leaf) -cne "${name}_P.pak") { throw "-Pak must be ${name}_P.pak" }

$pkgRoot = Join-Path $here 'build\package'
Remove-Item -LiteralPath $pkgRoot -Recurse -Force -ErrorAction SilentlyContinue
if (Test-Path -LiteralPath $pkgRoot) { throw "could not delete $pkgRoot" }
$modDir = Join-Path $pkgRoot "Mods\$name"
New-Item -ItemType Directory -Force $modDir | Out-Null
Copy-Item -LiteralPath (Join-Path $here 'mod.json') -Destination $modDir
Copy-Item -LiteralPath (Join-Path $here $credits) -Destination $modDir
Copy-Item -LiteralPath $Pak -Destination $pkgRoot

Write-Host "$name $($manifest.version) staged in build/package/:"
Get-ChildItem -LiteralPath $pkgRoot -Recurse -File | Sort-Object FullName | ForEach-Object {
    Write-Host ("  {0,-40} {1,12:N0} bytes" -f $_.FullName.Substring($pkgRoot.Length + 1).Replace('\', '/'), $_.Length)
}
exit 0
