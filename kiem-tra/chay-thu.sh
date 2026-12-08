#!/bin/bash
# Khởi động thử ISO trong máy ảo QEMU (2 GB RAM, giống máy phòng tin học),
# rồi tự thao tác như người dùng và chụp màn hình từng bước:
#   1. màn hình nền   2. bấm phím Windows / bấm nút Start   3. chuột phải lên màn hình nền
#   4. Windows + E (Quản lý tệp)   5-6. tìm và mở Tre Soạn thảo từ menu Start   7. Windows + D   8. mở Cài đặt Tre
# Cuối cùng đăng nhập qua cổng nối tiếp để ghi thông tin kiểm tra vào nhật ký.
# Dùng: kiem-tra/chay-thu.sh ket-qua/tre-2.1-amd64.iso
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

# Windows + D: thu nhỏ hết cửa sổ, rồi chọn biểu tượng "Cài đặt Tre" và nhấn Enter để mở
phim meta_l-d; cho 3; chup 7-windows-d
bam 68 45 left; cho 1; phim ret; cho 20; chup 8-cai-dat-tre

# Đăng nhập qua cổng nối tiếp để ghi lại thông tin kiểm tra vào nhật ký
go_noi_tiep ""; sleep 2
go_noi_tiep giaovien; sleep 3
go_noi_tiep live; sleep 5
go_noi_tiep "echo ==TRE-KIEM-TRA==; cat ~/.config/lxqt/globalkeyshortcuts.conf; cat ~/.config/user-dirs.dirs; ls ~/Templates ~/Desktop; cat ~/.config/gtk-3.0/bookmarks; pgrep -a -f 'globalkeys|xfwm4|lxqt-panel'; grep -iE 'globalkey|shortcut|fancymenu' ~/.xsession-errors | tail -30; echo ==HET=="
sleep 8

lenh "quit"; sleep 2; kill "$PID" 2>/dev/null || true

echo "--- 40 dòng cuối nhật ký cổng nối tiếp ---"
tail -40 "$RA/cong-noi-tiep.log" || true

if grep -qE "Kernel panic|/init: |Unable to find a medium" "$RA/cong-noi-tiep.log"; then
    echo "LỖI: hệ điều hành không khởi động được"
    exit 1
fi
echo "Khởi động thử: không thấy lỗi nghiêm trọng"
