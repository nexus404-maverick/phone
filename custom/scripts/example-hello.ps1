# Ví dụ script tùy chỉnh — chạy sau setup chính.
# Đổi tên / thêm file .ps1 khác trong thư mục này để mở rộng.

$ErrorActionPreference = 'Continue'
Write-Host "[custom] Xin chào từ script tùy chỉnh của bạn."
Write-Host "[custom] User RDP: $env:RDP_USER"
Write-Host "[custom] Hostname: $env:HOSTNAME"
Write-Host "[custom] Thời lượng: $env:DUR phút"
if ($env:RUSTDESK_ID) {
  Write-Host "[custom] RustDesk ID: $env:RUSTDESK_ID"
}
Write-Host "[custom] Xong. Thêm logic cài app / registry / shortcut tại đây."
