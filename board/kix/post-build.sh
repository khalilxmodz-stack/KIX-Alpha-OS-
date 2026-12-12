#!/bin/sh
set -eu

: "${TARGET_DIR:?TARGET_DIR must be set by Buildroot}"
: "${BINARIES_DIR:?BINARIES_DIR must be set by Buildroot}"

BOARD_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
INITTAB="${TARGET_DIR}/etc/inittab"
MENU="${TARGET_DIR}/usr/bin/kix-menu"
GRUB_BOOT="${TARGET_DIR}/lib/grub/i386-pc/boot.img"

if [ ! -f "${INITTAB}" ]; then
    echo "KIX: missing Buildroot inittab: ${INITTAB}" >&2
    exit 1
fi

if [ ! -x "${MENU}" ]; then
    echo "KIX: launcher is missing or not executable: ${MENU}" >&2
    exit 1
fi

if [ ! -s "${GRUB_BOOT}" ]; then
    echo "KIX: GRUB BIOS boot.img was not installed in the target rootfs." >&2
    exit 1
fi

mkdir -p "${TARGET_DIR}/boot/grub" "${TARGET_DIR}/var/lib/kix" "${TARGET_DIR}/mnt/usb"
cp "${BOARD_DIR}/grub.cfg" "${TARGET_DIR}/boot/grub/grub.cfg"
cp "${GRUB_BOOT}" "${BINARIES_DIR}/boot.img"

# Replace default login prompts with the KIX launcher on VGA and serial.
sed -i '/^tty1::/d; /^ttyS0::/d' "${INITTAB}"
cat >> "${INITTAB}" <<'EOF'

# KIX Alpha OS appliance interface
tty1::respawn:/usr/bin/kix-menu
ttyS0::respawn:/usr/bin/kix-menu
EOF
