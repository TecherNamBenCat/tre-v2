# Tre 2.0

Hệ điều hành học tập miễn phí cho phòng tin học, dựng trên Debian 13. Giao diện quen tay như Windows 10 nhưng mang nhận diện riêng của Tre.

## Có gì trong bản 2.0 (bản gọn)

- Giao diện LXQt nhẹ, hợp máy 2 GB RAM: thanh tác vụ ở dưới, nút menu hình cây tre ở góc trái, đồng hồ và nút hiện màn hình nền ở góc phải.
- Gõ tiếng Việt bật sẵn (fcitx5 + Bamboo, kiểu Telex).
- Tài khoản **giaovien**: chạy thử từ USB thì tự vào; cài lên máy thì máy tự vào tài khoản này.
- Hình nền lũy tre làng và 15 hình nền khác.
- Tre Soạn thảo, Tre Bảng tính, Tre Trình chiếu (dựa trên LibreOffice), trình duyệt Firefox.
- Trình cài đặt Calamares.

Sẽ thêm ở các bản sau, mỗi lần một phần: màn hình khởi động động, tự cập nhật, phần mềm học tập, chạy phần mềm Windows (Wine).

## Lấy file ISO

1. Vào tab **Actions** của kho này, chọn lần dựng mới nhất có dấu ✓ xanh.
2. Kéo xuống mục **Artifacts**, bấm **tre-iso** để tải về (cần đăng nhập GitHub).
3. Giải nén ra file `tre-2.0-amd64.iso`.

Muốn dựng lại: tab **Actions** → **Dựng ISO Tre** → **Run workflow**. Mỗi lần đưa mã mới lên nhánh `main`, GitHub cũng tự dựng lại.

Mỗi lần dựng, GitHub tự khởi động thử ISO trong máy ảo 2 GB RAM và chụp màn hình (mục **anh-chup-va-nhat-ky**).

## Cấu trúc

| Đường dẫn | Nội dung |
| --- | --- |
| `dung-iso.sh` | Lệnh dựng ISO |
| `cau-hinh/package-lists/` | Danh sách phần mềm |
| `cau-hinh/includes.chroot_after_packages/` | Tệp chép vào hệ thống: giao diện, hình nền, bộ gõ, trình cài |
| `cau-hinh/hooks/normal/` | Bước tùy chỉnh chạy bên trong hệ thống |
| `kiem-tra/chay-thu.sh` | Khởi động thử trong máy ảo |
| `.github/workflows/dung-iso.yml` | Quy trình dựng tự động trên GitHub |

## Giấy phép

Mã dựng của Tre theo giấy phép GPL-3.0. Phần mềm bên trong ISO giữ giấy phép gốc của từng dự án (Debian, LXQt, LibreOffice, Firefox, Calamares...). Mã nguồn của chúng có trong kho Debian: https://sources.debian.org

Tre không chứa mã, hình ảnh, phông chữ hay tên thương hiệu của Microsoft. Hình nền và biểu tượng Tre do dự án tự làm.
