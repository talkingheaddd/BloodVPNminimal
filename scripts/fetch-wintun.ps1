# Downloads and cryptographically verifies official WireGuard Wintun driver (wintun.dll, amd64).
param(
    [string]$Version = "0.14.1",
    [string]$OutDir = "."
)

$ErrorActionPreference = "Stop"
if ($Version -notmatch '^\d+\.\d+(\.\d+)?$') {
    throw "Invalid Wintun version string: $Version"
}

$PinnedSha256 = @{
    "0.14.1" = "E5DA8447DC2C320EDC0FC52FA01885C103DE8C118481F683643CACC3220DAFCE"
}

$url = "https://www.wintun.net/builds/wintun-$Version.zip"
$rand = [System.IO.Path]::GetRandomFileName()
$workDir = Join-Path $env:TEMP "bv-wintun-$rand"
New-Item -ItemType Directory -Path $workDir -Force | Out-Null
$tmpZip = Join-Path $workDir "wintun.zip"
$tmpDir = Join-Path $workDir "extract"

try {
    Write-Host "Downloading Wintun $Version from $url ..."
    Invoke-WebRequest -Uri $url -OutFile $tmpZip -UseBasicParsing
    Expand-Archive -Path $tmpZip -DestinationPath $tmpDir -Force

    $dllSrc = Join-Path $tmpDir "wintun\bin\amd64\wintun.dll"
    if (-not (Test-Path $dllSrc)) {
        throw "Expected $dllSrc inside archive, but it was not found."
    }

    $sig = Get-AuthenticodeSignature -FilePath $dllSrc
    if ($sig.Status -ne "Valid" -or ($sig.SignerCertificate.Subject -notlike "*WireGuard LLC*")) {
        throw "Refusing unsigned or untrusted wintun.dll (Status=$($sig.Status), Subject=$($sig.SignerCertificate.Subject))."
    }

    if ($PinnedSha256.ContainsKey($Version)) {
        $actualHash = (Get-FileHash -Path $dllSrc -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($actualHash -ne $PinnedSha256[$Version]) {
            throw "SHA-256 mismatch for wintun.dll! Expected $($PinnedSha256[$Version]), got $actualHash."
        }
    }

    $destPath = Join-Path (Resolve-Path $OutDir).Path "wintun.dll"
    Copy-Item -Path $dllSrc -Destination $destPath -Force
    Write-Host "Installed verified & signed Wintun $Version amd64 driver to: $destPath"
} finally {
    Remove-Item -Recurse -Force $workDir -ErrorAction SilentlyContinue
}
