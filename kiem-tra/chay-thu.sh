#!/bin/bash
# Khởi động thử ISO trong máy ảo QEMU (2 GB RAM, giống máy phòng tin học),
# rồi tự thao tác như người dùng và chụp màn hình từng bước:
#   1. màn hình nền   2. bấm phím Windows / bấm nút Start   3. chuột phải lên màn hình nền
#   4. Windows + E (Quản lý tệp)   5-6. tìm và mở Tre Soạn thảo từ menu Start
#   7. Windows + D, có lối tắt mới đặt ra màn hình nền   7b. chuột phải lên lối tắt
#   8. mở Cài đặt Tre   9. tìm và mở TurboWarp
# Giữa chừng đăng nhập qua cổng nối tiếp để tạo lối tắt (như "Thêm vào màn hình nền")
# và ghi thông tin kiểm tra vào nhật ký.
# Dùng: kiem-tra/chay-thu.sh ket-qua/tre-2.2-amd64.iso
set -u

ISO="$1"
RA="anh-chup"
mkdir -p "$RA"
MON=/tmp/tre-qemu-monitor
QMP=/tmp/tre-qemu-qmp
SER=/tmp/tre-qemu-serial

TANG_TOC=()
HE_SO=1
if [[ -w /dev/kvm ]]; then
    TANG_TOC=(-enable-kvm -cpu host)
else
    echo "Không có KVM, máy ảo sẽ chạy chậm"
    HE_SO=3
fi

qemu-system-x86_64 "${TANG_TOC[@]}" -m 2048 -smp 2 \
    -cdrom "$ISO" -boot d -vga std -display none \
    -usb -device usb-tablet \
    -nic user,model=e1000 \
    -chardev "socket,id=noitiep,path=$SER,server=on,wait=off,logfile=$RA/cong-noi-tiep.log" \
    -serial chardev:noitiep \
    -monitor "unix:$MON,server,nowait" \
    -qmp "unix:$QMP,server,nowait" &
PID=$!

# Gửi lệnh cho máy ảo
lenh() { (echo "$1"; sleep 1) | socat - "UNIX-CONNECT:$MON" >/dev/null 2>&1; }
qmp() { (echo '{"execute":"qmp_capabilities"}'; echo "$1"; sleep 1) | socat - "UNIX-CONNECT:$QMP" >/dev/null 2>&1; }
go_noi_tiep() { (printf '%s\r' "$1"; sleep 1) | socat - "UNIX-CONNECT:$SER" >/dev/null 2>&1; }
cho() { sleep $(( $1 * HE_SO )); }
chup() {
    lenh "screendump /tmp/tre-man-hinh.ppm"
    convert /tmp/tre-man-hinh.ppm "$RA/$1.png" 2>/dev/null || true
    echo "Đã chụp: $1"
}
phim() { lenh "sendkey $1"; sleep 1; }
# Bấm chuột (left hoặc right) tại điểm (x, y) trên màn hình 1280x800
bam() {
    local x=$(( $1 * 32767 / 1280 )) y=$(( $2 * 32767 / 800 ))
    qmp "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"abs\",\"data\":{\"axis\":\"x\",\"value\":$x}},{\"type\":\"abs\",\"data\":{\"axis\":\"y\",\"value\":$y}}]}}"
    qmp "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":true,\"button\":\"$3\"}}]}}"
    qmp "{\"execute\":\"input-send-event\",\"arguments\":{\"events\":[{\"type\":\"btn\",\"data\":{\"down\":false,\"button\":\"$3\"}}]}}"
}

# Nhấn Enter ở menu khởi động (phòng khi menu không tự chạy)
sleep 8; phim ret

cho 70;  chup 1-man-hinh-nen

phim meta_l; cho 3; chup 2-phim-windows
phim esc; cho 2

bam 14 780 left; cho 3; chup 2b-bam-nut-start
phim esc; cho 2

bam 640 300 right; cho 3; chup 3-chuot-phai-man-hinh-nen
phim esc; cho 2

phim meta_l-e; cho 6; chup 4-quan-ly-tep
phim alt-f4; cho 2

bam 14 780 left; cho 3
for k in s o a n; do phim "$k"; done
cho 2; chup 5-tim-trong-menu
phim ret; cho 25; chup 6-tre-soan-thao

# Đăng nhập qua cổng nối tiếp (cùng tài khoản giaovien):
# - chép TurboWarp ra màn hình nền, giống "Thêm vào màn hình nền" trong menu Start
# - tạo lối tắt cho một tệp, giống "Tạo lối tắt trên màn hình nền" trong Quản lý tệp
go_noi_tiep ""; sleep 2
go_noi_tiep giaovien; sleep 3
go_noi_tiep live; sleep 5
go_noi_tiep 'TL="$(xdg-user-dir DOCUMENTS)"; echo "Bài tập" > "$TL/Bài tập 1.txt"; cp /usr/share/applications/turbowarp-desktop.desktop "$(xdg-user-dir DESKTOP)/"; tre-tao-loi-tat "$TL/Bài tập 1.txt"'
sleep 6

# Windows + D: thu nhỏ hết cửa sổ để xem màn hình nền và hai lối tắt mới
phim meta_l-d; cho 4; chup 7-windows-d
# Lối tắt TurboWarp nằm ở ô thứ 5 cột đầu: bấm chuột phải để xem menu
bam 69 535 right; cho 3; chup 7b-chuot-phai-loi-tat
phim esc; cho 2

# Chọn biểu tượng "Cài đặt Tre" và nhấn Enter để mở
bam 68 45 left; cho 1; phim ret; cho 20; chup 8-cai-dat-tre

# Tìm "turbo" trong menu Start rồi mở TurboWarp
bam 14 780 left; cho 3
for k in t u r b o; do phim "$k"; done
cho 2; phim ret; cho 35; chup 9-turbowarp

go_noi_tiep "echo ==TRE-KIEM-TRA==; cat /etc/tre-release; ls -la ~/Desktop; for f in ~/Desktop/*.desktop; do gio info -a metadata::trust \"\$f\" | tail -1; done; dpkg --print-foreign-architectures; wine --version; dpkg -l turbowarp-desktop wine32 | tail -2; grep icon_theme ~/.config/lxqt/lxqt.conf; ls /usr/share/file-manager/actions; pgrep -a -f 'tre-tin-cay|inotifywait|turbowarp' | head; echo ==HET=="
sleep 10

lenh "quit"; sleep 2; kill "$PID" 2>/dev/null || true

echo "--- 60 dòng cuối nhật ký cổng nối tiếp ---"
tail -60 "$RA/cong-noi-tiep.log" || true

if grep -qE "Kernel panic|/init: |Unable to find a medium" "$RA/cong-noi-tiep.log"; then
    echo "LỖI: hệ điều hành không khởi động được"
    exit 1
fi
echo "Khởi động thử: không thấy lỗi nghiêm trọng"
