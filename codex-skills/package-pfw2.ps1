param([string]$Archive, [switch]$Check)
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '../examples/simulation/plant.st'
$package = Join-Path $PSScriptRoot 'pfw2-development'
$copy = Join-Path $package 'references/plant.st'
if (-not $Check) {
    Copy-Item -LiteralPath $source -Destination $copy
}
if ((Get-FileHash -LiteralPath $source).Hash -ne (Get-FileHash -LiteralPath $copy).Hash) {
    throw 'Bundled plant.st differs from examples/simulation/plant.st'
}
if ($Archive) {
    Compress-Archive -LiteralPath $package -DestinationPath $Archive
}
