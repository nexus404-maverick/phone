# Thư mục tùy chỉnh (custom)

Đặt script / tài nguyên riêng của bạn vào đây. Workflow sẽ tự chạy các script trong `custom/scripts/` **sau khi** setup chính (RDP + RustDesk) hoàn tất.

## Cấu trúc

```
custom/
├── README.md          ← file này
├── scripts/           ← PowerShell (.ps1) chạy trên runner Windows
│   └── example-hello.ps1
└── assets/            ← ảnh, wallpaper, file cấu hình tùy chọn
```

## Cách thêm script riêng

1. Tạo file `.ps1` trong `custom/scripts/` (ví dụ `cai-ung-dung-cua-toi.ps1`).
2. Commit / push lên repo template hoặc repo cá nhân của bạn.
3. Khi workflow chạy, mọi file `*.ps1` trong thư mục này sẽ được thực thi theo **thứ tự tên file** (A→Z).
4. Script lỗi **không làm fail** toàn bộ phiên (continue-on-error), trừ khi bạn tự `throw` và muốn dừng.

## Biến môi trường có sẵn

| Biến | Ý nghĩa |
|------|---------|
| `RDP_USER` | Tên user Windows (mặc định `xyadmin`) |
| `RDP_PASSWORD` | Mật khẩu Windows (secret) |
| `RUSTDESK_PASSWORD` | Mật khẩu RustDesk (secret) |
| `RUSTDESK_ID` | ID RustDesk (sau bước cài RustDesk) |
| `HOSTNAME` | Prefix hostname |
| `DUR` | Thời lượng phiên (phút) |
| `GITHUB_WORKSPACE` | Thư mục repo trên runner |

## Ví dụ tối thiểu

Xem `scripts/example-hello.ps1`.

## Lưu ý

- Chỉ dùng PowerShell 7 syntax an toàn; tránh phụ thuộc module lạ.
- Không in mật khẩu / secret ra log.
- Self-hosted runner: script của bạn giữ nguyên sau phiên — tự dọn nếu cần.
