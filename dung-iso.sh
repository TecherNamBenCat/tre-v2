#!/bin/bash
# =============================================================
#  Dựng ISO Tre
#  Chạy trong Debian 13 (máy chủ GitHub chạy sẵn trong một hộp Debian 13).
#  Dùng tay:  sudo ./dung-iso.sh
# =============================================================
set -euo pipefail

GOC="$(cd "$(dirname "$0")" && pwd)"
PHIEN_BAN="${PHIEN_BAN:-2.2}"
THU_MUC_DUNG="$GOC/dung"
KET_QUA="$GOC/ket-qua"
NHAT_KY="$KET_QUA/nhat-ky-dung.log"

if [[ $EUID -ne 0 ]]; then
    echo "LỖI: cần chạy bằng quyền root (sudo ./dung-iso.sh)"
    exit 1
fi

mkdir -p "$KET_QUA"
: > "$NHAT_KY"

echo "== Bước 1/4: Cài công cụ dựng =="
# Bật đủ các kho (main contrib non-free non-free-firmware) để kiểm tra tên phần mềm
if [[ -f /etc/apt/sources.list.d/debian.sources ]]; then
    sed -i 's/^Components:.*/Components: main contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources
fi
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq live-build debootstrap xorriso squashfs-tools \
    mtools dosfstools cpio curl ca-certificates >/dev/null
lb --version

echo "== Bước 2/4: Tạo cấu hình =="
rm -rf "$THU_MUC_DUNG"
mkdir -p "$THU_MUC_DUNG"
cd "$THU_MUC_DUNG"

lb config \
    --mode debian \
    --distribution trixie \
    --architectures amd64 \
    --archive-areas "main contrib non-free non-free-firmware" \
    --mirror-bootstrap "http://deb.debian.org/debian/" \
    --mirror-binary "http://deb.debian.org/debian/" \
    --security true \
    --updates true \
    --firmware-chroot true \
    --firmware-binary true \
    --debian-installer none \
    --binary-images iso-hybrid \
    --memtest none \
    --image-name "tre-$PHIEN_BAN" \
    --iso-application "Tre" \
    --iso-publisher "Tre - He dieu hanh hoc tap" \
    --iso-volume "TRE_${PHIEN_BAN//./_}" \
    --bootappend-live "boot=live components locales=vi_VN.UTF-8 keyboard-layouts=us timezone=Asia/Ho_Chi_Minh username=giaovien hostname=tre console=ttyS0,115200 console=tty0"

cp -a "$GOC/cau-hinh/." config/
chmod +x config/hooks/normal/*.hook.chroot

# TurboWarp (lập trình kéo thả, mở được tệp Scratch 3): tải bản chính thức, kiểm tra mã băm
TW_PB=1.17.1
TW_SHA=69272fc5e3ec64a07bdbe1d50686c9a027cf1e2279c8b2bca3191e7c9bd0496b
TW_DEB=config/includes.chroot_after_packages/root/tre-goi/turbowarp-desktop.deb
mkdir -p "$(dirname "$TW_DEB")"
if curl -fsSL --retry 3 -o "$TW_DEB" \
        "https://github.com/TurboWarp/desktop/releases/download/v$TW_PB/TurboWarp-linux-amd64-$TW_PB.deb" \
    && echo "$TW_SHA  $TW_DEB" | sha256sum -c --quiet; then
    echo "Đã tải TurboWarp $TW_PB"
else
    echo "CẢNH BÁO: không tải được TurboWarp, ISO sẽ không có TurboWarp" | tee -a "$NHAT_KY"
    rm -f "$TW_DEB"
fi

# Dịch thêm giao diện sang tiếng Việt (phần bản gốc chưa có): ban-dich/*.ts -> tệp .qm
if [[ -d "$GOC/ban-dich" ]]; then
    apt-get install -y -qq qt6-l10n-tools >/dev/null
    while IFS= read -r ts; do
        dich="${ts#"$GOC/ban-dich/"}"
        dich="config/includes.chroot_after_packages/${dich%.ts}.qm"
        mkdir -p "$(dirname "$dich")"
        /usr/lib/qt6/bin/lrelease -silent "$ts" -qm "$dich" \
            || echo "CẢNH BÁO: không dịch được $ts" | tee -a "$NHAT_KY"
    done < <(find "$GOC/ban-dich" -name '*.ts')
fi

echo "== Bước 3/4: Kiểm tra danh sách phần mềm =="
# Tên nào không có trong kho Debian 13 thì bỏ qua (ghi cảnh báo), không dừng giữa chừng.
for DS in config/package-lists/*.list.chroot; do
    TAM="$(mktemp)"
    while IFS= read -r dong; do
        goi="$(echo "$dong" | sed 's/#.*//' | xargs)"
        if [[ -z "$goi" ]]; then
            echo "$dong" >> "$TAM"
        elif apt-cache show "$goi" >/dev/null 2>&1; then
            echo "$goi" >> "$TAM"
        else
            echo "CẢNH BÁO: không có gói '$goi' trong Debian 13, bỏ qua" | tee -a "$NHAT_KY"
        fi
    done < "$DS"
    mv "$TAM" "$DS"
done

echo "== Bước 4/4: Dựng ISO (30-60 phút) =="
set +e
lb build 2>&1 | tee -a "$NHAT_KY"
MA_LOI=${PIPESTATUS[0]}
set -e

ISO="$(find "$THU_MUC_DUNG" -maxdepth 1 -name "*.iso" | head -1)"
if [[ $MA_LOI -ne 0 || -z "$ISO" ]]; then
    echo "LỖI: dựng không thành công (mã $MA_LOI). Xem $NHAT_KY" | tee -a "$NHAT_KY"
    exit 1
fi

TEN="tre-$PHIEN_BAN-amd64.iso"
mv -f "$ISO" "$KET_QUA/$TEN"
(cd "$KET_QUA" && sha256sum "$TEN" > "$TEN.sha256")
ls -lh "$KET_QUA"
echo "== XONG: $KET_QUA/$TEN =="
