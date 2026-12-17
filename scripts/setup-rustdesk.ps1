# RdpFree: RustDesk remote access (replaces Tailscale).
# Credit pattern adapted from Layer7 Cloud PC workflow.
param([switch]$InstallOnly)

$XyTag = 'RdpFree:rustdesk'
. "$PSScriptRoot/lib-common.ps1"
$ErrorActionPreference = 'Stop'

$work = 'C:\ProgramData\RdpFree\access'
New-Item -ItemType Directory -Path $work -Force | Out-Null

# Password priority: RUSTDESK_PASSWORD -> RDP_PASSWORD
$rdPass = $env:RUSTDESK_PASSWORD
if ([string]::IsNullOrWhiteSpace($rdPass)) {
  $rdPass = $env:RDP_PASSWORD
}
if ([string]::IsNullOrWhiteSpace($rdPass)) {
  throw 'Thiếu secret RUSTDESK_PASSWORD (hoặc RDP_PASSWORD làm dự phòng).'
}

function Find-RustDeskExe {
  $candidates = @(
    "$env:ProgramFiles\RustDesk\rustdesk.exe",
    "${env:ProgramFiles(x86)}\RustDesk\rustdesk.exe",
    "$env:LOCALAPPDATA\Programs\RustDesk\rustdesk.exe"
  )
  foreach ($c in $candidates) {
    if (Test-Path $c) { return $c }
  }
  return $null
}

try {
  Log 'Bắt đầu cài đặt / cấu hình RustDesk...'

  $rustdeskExe = Find-RustDeskExe

  if (-not $rustdeskExe) {
    Log 'Đang tải RustDesk MSI...'
    $msiPath = Join-Path $work 'rustdesk.msi'
    # Prefer latest stable; fallback to known good version
    $urls = @(
      'https://github.com/rustdesk/rustdesk/releases/download/1.3.7/rustdesk-1.3.7-x86_64.msi',
      'https://github.com/rustdesk/rustdesk/releases/download/1.2.6/rustdesk-1.2.6-x86_64.msi'
    )
    $downloaded = $false
    foreach ($url in $urls) {
      try {
        Log "Thử tải: $url"
        curl.exe -L --fail --retry 3 --retry-delay 5 -o $msiPath $url
        if ($LASTEXITCODE -eq 0 -and (Test-Path $msiPath) -and ((Get-Item $msiPath).Length -gt 1MB)) {
          $downloaded = $true
          break
        }
      } catch {
        Log "Tải thất bại: $($_.Exception.Message)"
      }
    }
    if (-not $downloaded) {
      throw 'Không thể tải RustDesk MSI.'
    }

    Log 'Cài đặt RustDesk (silent)...'
    $install = Start-Process -FilePath 'msiexec.exe' `
      -ArgumentList "/i `"$msiPath`" /qn /norestart" `
      -Wait -PassThru -NoNewWindow
    if ($install.ExitCode -notin @(0, 3010)) {
      throw "Cài đặt RustDesk thất bại. Exit code: $($install.ExitCode)"
    }
    Start-Sleep -Seconds 12
    $rustdeskExe = Find-RustDeskExe
    if (-not $rustdeskExe) {
      throw 'Không tìm thấy rustdesk.exe sau khi cài đặt.'
    }
  } else {
    Log "RustDesk đã có sẵn: $rustdeskExe"
  }

  if ($InstallOnly) {
    Log 'InstallOnly: bỏ qua cấu hình password/service.'
    return
  }

  # Install / ensure service
  Log 'Cài service RustDesk...'
  try {
    & $rustdeskExe --install-service 2>&1 | Out-Null
  } catch {
    Log "Cảnh báo --install-service: $($_.Exception.Message)"
  }
  Start-Sleep -Seconds 8

  $service = Get-Service -Name 'RustDesk' -ErrorAction SilentlyContinue
  if ($service) {
    if ($service.Status -ne 'Running') {
      Start-Service -Name 'RustDesk' -ErrorAction SilentlyContinue
      Start-Sleep -Seconds 3
    }
    Log "Service RustDesk: $((Get-Service RustDesk).Status)"
  } else {
    Log 'Cảnh báo: service RustDesk chưa được đăng ký (sẽ chạy process thường).'
  }

  # Apply permanent password
  Log 'Đặt mật khẩu RustDesk...'
  & $rustdeskExe --password $rdPass 2>&1 | Out-Null
  if ($LASTEXITCODE -ne 0) {
    # Retry once
    Start-Sleep -Seconds 3
    & $rustdeskExe --password $rdPass 2>&1 | Out-Null
  }

  # Retrieve ID (retry loop)
  Log 'Lấy RustDesk ID...'
  $rustdeskId = $null
  for ($attempt = 1; $attempt -le 12; $attempt++) {
    try {
      $idOutput = & $rustdeskExe --get-id 2>&1 | Out-String
      if ($idOutput -match '(\d{9,10})') {
        $rustdeskId = $Matches[1]
        break
      }
      # Some builds print just the number
      $trimmed = ($idOutput -replace '\s', '').Trim()
      if ($trimmed -match '^\d{9,10}$') {
        $rustdeskId = $trimmed
        break
      }
    } catch {}
    Log "Chưa có ID (lần $attempt/12), đợi 5s..."
    Start-Sleep -Seconds 5
  }

  if (-not $rustdeskId) {
    Update-Status @{
      akses = @{
        mode     = 'rustdesk'
        rustdesk = @{ status = 'partial'; note = 'Cài đặt xong nhưng chưa lấy được ID. Kiểm tra mạng / firewall outbound.' }
      }
    } | Out-Null
    throw 'Không lấy được RustDesk ID sau nhiều lần thử.'
  }

  # Export for subsequent steps
  "RUSTDESK_ID=$rustdeskId" | Out-File -FilePath $env:GITHUB_ENV -Append -Encoding utf8
  Log "RustDesk ID: $rustdeskId"

  Update-Status @{
    akses = @{
      mode     = 'rustdesk'
      rustdesk = @{
        status   = 'ok'
        id       = "$rustdeskId"
        note     = 'Mở app RustDesk trên máy bạn, nhập ID + mật khẩu (secret RUSTDESK_PASSWORD hoặc RDP_PASSWORD).'
      }
      tunnel = @{
        status  = 'ok'
        host    = "$rustdeskId"
        port    = 0
        address = "rustdesk://$rustdeskId"
        outside = 'rustdesk'
      }
    }
  } | Out-Null

  Log "RustDesk sẵn sàng. ID=$rustdeskId"
}
catch {
  Update-Status @{
    akses = @{
      mode     = 'rustdesk'
      rustdesk = @{ status = 'failed'; note = $_.Exception.Message }
    }
  } | Out-Null
  throw
}
