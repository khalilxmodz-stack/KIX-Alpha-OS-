#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DEFCONFIG="${ROOT_DIR}/configs/kix_alpha_p4_defconfig"
KERNEL_CONFIG="${ROOT_DIR}/board/kix/linux.config"

for required in \
    'BR2_i386=y' \
    'BR2_x86_pentium4=y' \
    'BR2_LINUX_KERNEL=y' \
    'BR2_TARGET_ROOTFS_CPIO=y' \
    'BR2_TARGET_ROOTFS_CPIO_GZIP=y' \
    'BR2_TARGET_ROOTFS_EXT2=y' \
    'BR2_TARGET_GRUB2=y' \
    'BR2_TARGET_GRUB2_I386_PC=y' \
    'BR2_PACKAGE_HOST_GENIMAGE=y'; do
    if ! grep -qx "${required}" "${DEFCONFIG}"; then
        echo "Missing defconfig option: ${required}" >&2
        exit 1
    fi
done

if grep -qx 'BR2_TARGET_ROOTFS_INITRAMFS=y' "${DEFCONFIG}"; then
    echo "Use an external initramfs archive, not an initramfs-linked kernel." >&2
    exit 1
fi

for required in \
    'CONFIG_MPENTIUM4=y' \
    'CONFIG_USB_UHCI_HCD=y' \
    'CONFIG_USB_EHCI_HCD=y' \
    'CONFIG_USB_STORAGE=y' \
    'CONFIG_FB_VESA=y' \
    'CONFIG_VGA_CONSOLE=y' \
    'CONFIG_BLK_DEV_SD=y' \
    '# CONFIG_NET is not set'; do
    if ! grep -qx "${required}" "${KERNEL_CONFIG}"; then
        echo "Missing kernel option: ${required}" >&2
        exit 1
    fi
done

sh -n "${ROOT_DIR}/board/kix/post-build.sh"
sh -n "${ROOT_DIR}/board/kix/prepare-image.sh"
sh -n "${ROOT_DIR}/board/kix/post-image.sh"
sh -n "${ROOT_DIR}/board/kix/rootfs-overlay/usr/bin/kix-menu"
sh -n "${ROOT_DIR}/scripts/build.sh"

echo "KIX source checks passed."
