[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateNotNullOrEmpty()]
    [string]$SourceDirectory
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$target = Join-Path $repoRoot 'packs/RugrebBiomes'
if (-not $PSBoundParameters.ContainsKey('SourceDirectory')) {
    $SourceDirectory = Join-Path $repoRoot '.local/import/RugrebBiomes'
}
if (-not (Test-Path -LiteralPath $SourceDirectory -PathType Container)) {
    throw "Pack folder not found: $SourceDirectory. Set -SourceDirectory to the edited pack folder containing manifest.json. Extract ZIP exports first."
}
$source = (Resolve-Path -LiteralPath $SourceDirectory).ProviderPath
$target = (Resolve-Path -LiteralPath $target).ProviderPath
$separator = [System.IO.Path]::DirectorySeparatorChar
$sourcePrefix = $source.TrimEnd($separator) + $separator
$targetPrefix = $target.TrimEnd($separator) + $separator
if ($source.Equals($target, [StringComparison]::OrdinalIgnoreCase) -or
    $sourcePrefix.StartsWith($targetPrefix, [StringComparison]::OrdinalIgnoreCase) -or
    $targetPrefix.StartsWith($sourcePrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Source and target must be separate, non-overlapping folders.'
}

# Reject links/junctions before recursive traversal or writing.
function Assert-NoLinks([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Links/junctions are not supported: $Path"
    }
    if ($item.PSIsContainer) {
        foreach ($child in Get-ChildItem -LiteralPath $Path -Force) {
            Assert-NoLinks $child.FullName
        }
    }
}
Assert-NoLinks $source
Assert-NoLinks $target
$manifestPath = Join-Path $source 'manifest.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
if ($manifest.Name -ne 'RugrebBiomes' -or $manifest.Group -ne 'Rugreb') {
    throw 'Wrong pack identity: expected Group Rugreb, Name RugrebBiomes. Do not import unrelated examples into this pack.'
}

$files = @()
foreach ($folder in @('Server', 'Common')) {
    $path = Join-Path $source $folder
    if (Test-Path -LiteralPath $path -PathType Container) {
        $files += @(Get-ChildItem -LiteralPath $path -File -Recurse -Force |
            Where-Object { $_.Name -ne '.gitkeep' })
    }
}
if ($files.Count -eq 0) { throw 'The source pack contains no assets.' }
# Validate all JSON before applying any changes. BSON and binary assets stay byte-identical.
foreach ($file in $files) {
    if ($file.Extension -eq '.json') {
        Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json | Out-Null
    }
}
$changes = @()
foreach ($file in $files) {
    $relative = $file.FullName.Substring($sourcePrefix.Length)
    $destination = Join-Path $target $relative
    if (Test-Path -LiteralPath $destination -PathType Container) {
        throw "Target has a directory where a file is required: $relative"
    }
    $parent = Split-Path -Parent $destination
    while ($parent -ne $target) {
        if (Test-Path -LiteralPath $parent -PathType Leaf) {
            throw "Target has a file where a directory is required: $parent"
        }
        $parent = Split-Path -Parent $parent
    }
    if ((Test-Path -LiteralPath $destination -PathType Leaf) -and
        (Get-FileHash -LiteralPath $file.FullName).Hash -eq (Get-FileHash -LiteralPath $destination).Hash) {
        continue
    }
    $changes += [pscustomobject]@{ Source = $file.FullName; Destination = $destination; Relative = $relative }
}
Write-Output "Source: $source"
Write-Output "Changed/new assets: $($changes.Count)"
foreach ($change in $changes) { Write-Output $change.Relative }
Write-Output 'Manifest is preserved. Files missing in the source are NOT deleted; review removals in Git manually.'
if ($changes.Count -eq 0) { return }
if (-not $PSCmdlet.ShouldProcess($target, "Import $($changes.Count) assets with a full backup")) { return }

$backup = Join-Path $repoRoot ('.local/backups/import-' + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item -LiteralPath $target -Destination (Join-Path $backup 'RugrebBiomes') -Recurse -Force
Write-Output "Backup: $backup"
foreach ($change in $changes) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $change.Destination) -Force | Out-Null
    Copy-Item -LiteralPath $change.Source -Destination $change.Destination -Force
}
Write-Output 'Import complete. Review the diff in IntelliJ, then commit and push when ready.'
