#!/bin/bash
# Khởi động thử ISO trong máy ảo QEMU (2 GB RAM, giống máy phòng tin học),
# chụp màn hình theo từng mốc thời gian và ghi lại nhật ký cổng nối tiếp.
# Dùng: kiem-tra/chay-thu.sh ket-qua/tre-2.0-amd64.iso
set -u

ISO="$1"
RA="anh-chup"
mkdir -p "$RA"
MON=/tmp/tre-qemu-monitor

TANG_TOC=()
if [[ -w /dev/kvm ]]; then
    TANG_TOC=(-enable-kvm -cpu host)
    MOC=(20 45 75 105 150 200)
else
    echo "Không có KVM, máy ảo sẽ chạy chậm"
    MOC=(60 150 240 360 480 600)
fi

qemu-system-x86_64 "${TANG_TOC[@]}" -m 2048 -smp 2 \
    -cdrom "$ISO" -boot d -vga std -display none \
    -nic user,model=e1000 \
    -serial "file:$RA/cong-noi-tiep.log" \
    -monitor "unix:$MON,server,nowait" &
PID=$!

lenh() { echo "$1" | socat - "UNIX-CONNECT:$MON" >/dev/null 2>&1; }

# Nhấn Enter ở menu khởi động (phòng khi menu không tự chạy)
sleep 8; lenh "sendkey ret"

DA_QUA=8
for t in "${MOC[@]}"; do
    sleep $((t - DA_QUA)); DA_QUA=$t
    lenh "screendump /tmp/tre-man-hinh.ppm"
    sleep 1
    convert /tmp/tre-man-hinh.ppm "$RA/sau-${t}-giay.png" 2>/dev/null || true
    echo "Đã chụp màn hình sau $t giây"
done

lenh "quit"; sleep 2; kill "$PID" 2>/dev/null || true

echo "--- 40 dòng cuối nhật ký cổng nối tiếp ---"
tail -40 "$RA/cong-noi-tiep.log" || true

if grep -qE "Kernel panic|/init: |Unable to find a medium" "$RA/cong-noi-tiep.log"; then
    echo "LỖI: hệ điều hành không khởi động được"
    exit 1
fi
echo "Khởi động thử: không thấy lỗi nghiêm trọng"
