# Thiệp cưới Minh Như và Chí Bảo

Thiệp tĩnh, thiết kế tách riêng khỏi dữ liệu khách mời. Mỗi khách có một trang sinh sẵn từ file dữ liệu; không dùng query string để đổi tên.

## Cấu trúc

- `src/invitation.template.html`: mẫu nội dung thiệp.
- `src/assets/css/`: giao diện và bố cục.
- `src/assets/js/`: tương tác mở/gấp thiệp.
- `data/guests.json`: danh sách khách riêng trên máy, đã được loại khỏi Git.
- `data/guests.example.json`: ví dụ cấu trúc dữ liệu.
- `scripts/build.ps1`: tạo trang tĩnh vào `docs/`.
- `docs/`: nội dung xuất bản GitHub Pages.

## Thêm hoặc sửa khách

Sửa `data/guests.json` theo mẫu `data/guests.example.json`. Mỗi khách cần một `id` riêng gồm 6–32 ký tự thường, số hoặc dấu gạch ngang. Tên được HTML-encode khi sinh trang.

Chạy trong PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1
```

Sau đó commit và push thư mục `docs/`. Cấu hình GitHub Pages lấy từ branch `main`, folder `/docs`.

## Riêng tư

GitHub Pages trên repo public là nội dung công khai với bất kỳ ai có đường dẫn; `noindex` không phải cơ chế bảo mật. File danh sách khách đầy đủ không được đưa lên GitHub. Chỉ đưa các trang thiệp đã sinh lên `docs/` và chia sẻ từng đường dẫn tương ứng.