# RdpFree (XyRDP)

Dashboard: **https://rdpfree.projectkal.my.id** · Credit: **KallAncrit**

Windows Cloud PC qua **RustDesk**, kèm dashboard Next.js/Cloudflare và API native XyDesk Remote.
**Tailscale đã được gỡ bỏ hoàn toàn.** Không dùng ngrok, Pinggy, bore hay relay công khai.

> Giao diện mặc định: **tiếng Việt** (có thể chuyển VI / ID / EN trên dashboard).

## Bắt đầu nhanh

1. Đăng nhập GitHub tại `/login` (scope `read:user`). Đăng nhập **không** cấp quyền repo.
2. Cài GitHub App riêng tại `/dashboard/connection`, chọn repository được phép. Chủ dịch vụ đăng ký App trước tại `/admin/github-app`.
3. Tạo repository từ template với tên bạn chọn.
4. Điền `RDP_PASSWORD` và (khuyến nghị) `RUSTDESK_PASSWORD` trong Setup.
5. Cài [RustDesk](https://rustdesk.com/) trên máy bạn → sau khi workflow xong, nhập **RustDesk ID** + mật khẩu.

User mặc định: `xyadmin`. Workflow chỉnh chính sách Windows (UAC, admin). Chỉ dùng máy dùng một lần / disposable — **không** dùng máy làm việc chính. Job tối đa **360 phút**.

## Secret cần có

| Secret | Bắt buộc | Mô tả |
|--------|----------|--------|
| `RDP_PASSWORD` | Có | Mật khẩu Windows RDP |
| `RUSTDESK_PASSWORD` | Không* | Mật khẩu RustDesk (*fallback sang `RDP_PASSWORD`) |

## Games & media

Trang `/dashboard/games` lưu lựa chọn chuẩn bị SA-MP, Roblox, Minecraft… Áp dụng cho lần chạy sau.
Khởi động/dừng hiện tại là **phiên workflow**, không phải process game trên desktop.
Chuẩn bị game chỉ chạy trên runner self-hosted nhãn `self-hosted`, `Windows`, `X64`, `rdpfree`.

## Thư mục tùy chỉnh (`custom/`)

Muốn tự thêm phần mềm / registry / shortcut?

```
custom/
├── scripts/     ← đặt file .ps1 của bạn vào đây
└── assets/      ← wallpaper, file cấu hình…
```

Workflow tự chạy mọi `custom/scripts/*.ps1` (thứ tự tên A→Z) **sau** khi RDP + RustDesk sẵn sàng.
Xem `custom/README.md` và `custom/scripts/example-hello.ps1`.

## Cấu trúc nguồn

| Đường dẫn | Nội dung |
|-----------|----------|
| `.github/workflows/rdp-6h.yml` | Phiên Windows + chuẩn bị host |
| `scripts/` | Script PowerShell hệ thống |
| `scripts/run-custom.ps1` | Chạy script người dùng |
| `custom/` | **Vùng của bạn** — script & asset riêng |
| `assets/` | Wallpaper, cấu hình mặc định |
| `web-next/` | Dashboard Next.js → Cloudflare Workers |

## Truy cập (RustDesk)

1. Workflow cài RustDesk, đặt mật khẩu, lấy ID.
2. Dashboard / job summary hiện **RustDesk ID**.
3. Mở app RustDesk trên điện thoại/PC → nhập ID + mật khẩu.
4. Không cần cùng tailnet, không mở port công khai.

## Lưu ý an toàn

- Không chia sẻ `RDP_PASSWORD` / `RUSTDESK_PASSWORD`.
- GitHub Actions dùng làm máy remote dài giờ có thể vi phạm ToS → rủi ro suspend.
- Self-hosted: tự bảo mật runner; finalize chỉ dừng RustDesk, không xóa máy.

## Việt hóa

- Locale mặc định: **`vi`**
- Chuyển ngôn ngữ: nút **VI / ID / EN / Auto** trên dashboard
- File dịch: `web-next/src/lib/i18n/vi.json`

## Giấy phép / fork

Xem `PANDUAN-FORK.md`. Cập nhật workflow/scripts/assets từ template khi có bản mới.
