# Join split dotos ISO parts on Windows and verify the SHA-256 checksum.
# Usage (in the download folder):  powershell -ExecutionPolicy Bypass -File .\join-iso.ps1
$ErrorActionPreference = "Stop"
$firstParts = Get-ChildItem -Filter "*.iso.part000"
if (-not $firstParts) { Write-Error "No *.iso.part000 files in $(Get-Location)" }
foreach ($first in $firstParts) {
    $iso = $first.Name -replace '\.part000$', ''
    Write-Host "==> Joining $iso"
    $out = [System.IO.File]::Create((Join-Path (Get-Location) $iso))
    try {
        Get-ChildItem -Filter "$iso.part*" | Where-Object { $_.Name -match '\.part\d{3}$' } | Sort-Object Name | ForEach-Object {
            $in = [System.IO.File]::OpenRead($_.FullName)
            try { $in.CopyTo($out) } finally { $in.Close() }
        }
    } finally { $out.Close() }
    if (Test-Path "$iso.sha256") {
        $expected = ((Get-Content "$iso.sha256") -split '\s+')[0].ToLower()
        $actual = (Get-FileHash -Algorithm SHA256 $iso).Hash.ToLower()
        if ($expected -eq $actual) { Write-Host "OK  $iso" } else { Write-Error "CHECKSUM MISMATCH for $iso" }
    }
}
