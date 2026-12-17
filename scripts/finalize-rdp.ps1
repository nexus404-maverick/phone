# RdpFree: end session — stop RustDesk service (Tailscale removed).
$XyTag = 'RdpFree:finalize'
. "$PSScriptRoot/lib-common.ps1"

$ErrorActionPreference = 'Continue'

# Stop RustDesk service cleanly
$service = Get-Service -Name 'RustDesk' -ErrorAction SilentlyContinue
if ($service) {
  try {
    if ($service.Status -eq 'Running') {
      Stop-Service -Name 'RustDesk' -Force -ErrorAction SilentlyContinue
      Log 'RustDesk service stopped.'
    }
  } catch {
    Log "Không dừng được service RustDesk: $($_.Exception.Message)"
  }
}

# Optional: kill lingering process
Get-Process -Name 'rustdesk' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

Log 'Sesi dihentikan. Mesin self-hosted tidak dihapus otomatis.'
Log 'RustDesk đã dừng; cấu hình local không bị xóa.'
