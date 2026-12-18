# Cổng ứng dụng T&T

Trang tổng hợp các ứng dụng của T&T Logistics: lưới biểu tượng chia theo nhóm, có ô tìm kiếm.

- `index.html`: toàn bộ trang (một file).
- `supabase.sql`: tạo bảng `cong_apps` và `cong_admins` trên Supabase. Ai cũng xem được danh sách; chỉ email trong `cong_admins` được thêm/sửa/xóa.

Nếu chưa có bảng trên Supabase, trang tự dùng danh sách có sẵn trong code (bản ngoại tuyến).

## Kho tài khoản (`kho/`)

- `kho/index.html`: lưu tài khoản và mật khẩu các hệ thống. Đăng nhập bằng tài khoản quản trị của Cổng ứng dụng, sau đó mở kho bằng **mật khẩu chủ** riêng.
- Mật khẩu được mã hóa ngay trên trình duyệt (AES-GCM 256, khóa sinh từ mật khẩu chủ bằng PBKDF2 310.000 vòng). Supabase chỉ giữ dữ liệu đã mã hóa trong bảng `kho_meta` và `kho_items`; chỉ chủ sở hữu có quyền quản trị mới đọc/ghi được.
- Quên mật khẩu chủ thì không khôi phục được dữ liệu.
