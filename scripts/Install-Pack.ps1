[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateNotNullOrEmpty()]
    [string]$ModsDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $PSBoundParameters.ContainsKey('ModsDirectory')) {
    if ([string]::IsNullOrWhiteSpace($env:APPDATA)) {
        throw 'APPDATA is not set. Specify -ModsDirectory explicitly.'
    }
    $ModsDirectory = Join-Path $env:APPDATA 'Hytale\UserData\Mods'
}

# Compatible with Windows PowerShell 5.1 and PowerShell 7.
$repoRoot = Split-Path -Parent $PSScriptRoot
$packRoot = Join-Path $repoRoot 'packs/RugrebBiomes'
$manifestPath = Join-Path $packRoot 'manifest.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
if ($manifest.Name -ne 'RugrebBiomes' -or $manifest.IncludesAssetPack -ne $true) {
    throw 'Expected the RugrebBiomes asset-pack manifest.'
}
$assets = @(Get-ChildItem -LiteralPath (Join-Path $packRoot 'Server') -File -Recurse |
    Where-Object { $_.Name -ne '.gitkeep' })
if ($assets.Count -eq 0) {
    throw 'No server assets yet. Add real Worldgen V2 assets before installing this scaffold.'
}
if (-not (Test-Path -LiteralPath $ModsDirectory -PathType Container)) {
    throw 'ModsDirectory must be an existing Hytale test-installation mod directory.'
}
$destinationRoot = (Resolve-Path -LiteralPath $ModsDirectory).ProviderPath
$destination = Join-Path $destinationRoot 'Rugreb.RugrebBiomes.zip'
if (-not $PSCmdlet.ShouldProcess($destination, 'Build and install RugrebBiomes ZIP (replace previous version)')) {
    return
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$staging = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
$zipPath = "$staging.zip"
try {
    New-Item -ItemType Directory -Path $staging | Out-Null
    Copy-Item -LiteralPath $manifestPath -Destination $staging
    foreach ($folder in @('Server', 'Common')) {
        $source = Join-Path $packRoot $folder
        if (Test-Path -LiteralPath $source -PathType Container) {
            Copy-Item -LiteralPath $source -Destination $staging -Recurse
        }
    }
    Get-ChildItem -LiteralPath $staging -Filter '.gitkeep' -Recurse -Force |
        Remove-Item -Force
    [System.IO.Compression.ZipFile]::CreateFromDirectory($staging, $zipPath)

    # Preserve the previous installation outside the game's mod directory.
    if (Test-Path -LiteralPath $destination) {
        $backups = Join-Path $repoRoot '.local/backups'
        New-Item -ItemType Directory -Path $backups -Force | Out-Null
        $backupName = 'RugrebBiomes-{0}.zip' -f [guid]::NewGuid()
        Copy-Item -LiteralPath $destination -Destination (Join-Path $backups $backupName)
    }
    Copy-Item -LiteralPath $zipPath -Destination $destination -Force
    Write-Output "Installed: $destination"
    Write-Output 'Reload/restart your test world as required; inspect Hytale logs for asset errors.'
}
finally {
    if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
}
