# Tre 2.0

Hệ điều hành học tập miễn phí cho phòng tin học, dựng trên Debian 13. Giao diện quen tay như Windows 10 nhưng mang nhận diện riêng của Tre.

## Có gì trong Tre 2.1

- Giao diện LXQt nhẹ, hợp máy 2 GB RAM, thao tác giống Windows 10:
  - Menu Start có ô tìm kiếm, mở bằng phím Windows; thanh tác vụ ở dưới, đồng hồ và nút hiện màn hình nền ở góc phải.
  - Kéo cửa sổ sát cạnh trái/phải để chia đôi màn hình, kéo lên mép trên để phóng to.
  - Màn hình nền: nhấp đúp để mở; chuột phải → Tạo mới (thư mục, tài liệu, bảng tính, bản trình chiếu, tệp văn bản).
  - Phím tắt: Windows, Windows+E, Windows+D, Windows+L, Alt+Tab, Alt+F4, Ctrl+Shift+Esc, PrtScn, Windows+Shift+S.
- Gõ tiếng Việt bật sẵn (fcitx5 + Bamboo, kiểu Telex; Ctrl+Space để bật/tắt).
- Tài khoản **giaovien**: chạy thử từ USB thì tự vào (mật khẩu `live`); cài lên máy thì máy tự vào tài khoản này.
- Tre Soạn thảo, Tre Bảng tính, Tre Trình chiếu (dựa trên LibreOffice), mặc định lưu dạng .docx, .xlsx, .pptx; trình duyệt Firefox.
- Học lập trình: Code::Blocks (kèm g++, gdb). Sơ đồ tư duy: VYM.
- Hình nền lũy tre làng và 15 hình nền khác. Trình cài đặt "Cài đặt Tre".

Sẽ thêm ở Tre 2.2: TurboWarp (thay Scratch 3), Wine để thử chạy MindMaple Lite.

## Lấy file ISO

1. Vào tab **Actions** của kho này, chọn lần dựng mới nhất có dấu ✓ xanh.
2. Kéo xuống mục **Artifacts**, bấm **tre-iso** để tải về (cần đăng nhập GitHub).
3. Giải nén ra file `tre-2.1-amd64.iso`.

Muốn dựng lại: tab **Actions** → **Dựng ISO Tre** → **Run workflow**. Mỗi lần đưa mã mới lên nhánh `main`, GitHub cũng tự dựng lại.

Mỗi lần dựng, GitHub tự khởi động thử ISO trong máy ảo 2 GB RAM và chụp màn hình (mục **anh-chup-va-nhat-ky**).

## Cấu trúc

| Đường dẫn | Nội dung |
| --- | --- |
| `dung-iso.sh` | Lệnh dựng ISO |
| `cau-hinh/package-lists/` | Danh sách phần mềm |
| `cau-hinh/includes.chroot_after_packages/` | Tệp chép vào hệ thống: giao diện, hình nền, bộ gõ, trình cài |
| `cau-hinh/hooks/normal/` | Bước tùy chỉnh chạy bên trong hệ thống |
| `ban-dich/` | Bản dịch tiếng Việt Tre tự làm thêm (menu Start, Quản lý tệp) |
| `kiem-tra/chay-thu.sh` | Khởi động thử trong máy ảo |
| `.github/workflows/dung-iso.yml` | Quy trình dựng tự động trên GitHub |

## Giấy phép

Mã dựng của Tre theo giấy phép GPL-3.0. Phần mềm bên trong ISO giữ giấy phép gốc của từng dự án (Debian, LXQt, LibreOffice, Firefox, Calamares...). Mã nguồn của chúng có trong kho Debian: https://sources.debian.org

Tre không chứa mã, hình ảnh, phông chữ hay tên thương hiệu của Microsoft. Hình nền và biểu tượng Tre do dự án tự làm.
