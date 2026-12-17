# Chạy mọi script trong custom/scripts/*.ps1 (theo tên A→Z).
$XyTag = 'RdpFree:custom'
$ErrorActionPreference = 'Continue'

$root = $env:GITHUB_WORKSPACE
if (-not $root) { $root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path }

$customDir = Join-Path $root 'custom\scripts'
if (-not (Test-Path $customDir)) {
  Write-Host "[$XyTag] Không có thư mục custom/scripts — bỏ qua."
  exit 0
}

$files = Get-ChildItem -Path $customDir -Filter '*.ps1' -File | Sort-Object Name
if (-not $files -or $files.Count -eq 0) {
  Write-Host "[$XyTag] Không có file .ps1 trong custom/scripts — bỏ qua."
  exit 0
}

Write-Host "[$XyTag] Tìm thấy $($files.Count) script tùy chỉnh."
foreach ($f in $files) {
  Write-Host "[$XyTag] ▶ Chạy: $($f.Name)"
  try {
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $f.FullName
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
      Write-Warning "[$XyTag] $($f.Name) thoát với mã $LASTEXITCODE (tiếp tục)."
    } else {
      Write-Host "[$XyTag] ✔ $($f.Name) xong."
    }
  } catch {
    Write-Warning "[$XyTag] $($f.Name) lỗi: $($_.Exception.Message) (tiếp tục)."
  }
}
Write-Host "[$XyTag] Hoàn tất tất cả script tùy chỉnh."
