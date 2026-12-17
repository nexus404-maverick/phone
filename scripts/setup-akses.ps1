# RdpFree: access entrypoint — now RustDesk only (Tailscale removed).
# Kept filename for workflow / dashboard compatibility.
param([switch]$InstallOnly)

$scriptDir = $PSScriptRoot
$rustdeskScript = Join-Path $scriptDir 'setup-rustdesk.ps1'

if (-not (Test-Path $rustdeskScript)) {
  throw 'Không tìm thấy scripts/setup-rustdesk.ps1'
}

if ($InstallOnly) {
  & $rustdeskScript -InstallOnly
} else {
  & $rustdeskScript
}
