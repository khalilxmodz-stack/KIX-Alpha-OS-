#!/bin/sh
set -eu

: "${BINARIES_DIR:?BINARIES_DIR must be set by Buildroot}"
: "${HOST_DIR:?HOST_DIR must be set by Buildroot}"

ROOTFS="${BINARIES_DIR}/rootfs.ext4"
INITRAMFS="${BINARIES_DIR}/rootfs.cpio.gz"
DEBUGFS="${HOST_DIR}/sbin/debugfs"

if [ ! -s "${ROOTFS}" ]; then
    echo "KIX: root filesystem image is missing: ${ROOTFS}" >&2
    exit 1
fi

if [ ! -s "${INITRAMFS}" ]; then
    echo "KIX: cpio initramfs image is missing: ${INITRAMFS}" >&2
    exit 1
fi

if [ ! -x "${DEBUGFS}" ]; then
    DEBUGFS="$(command -v debugfs || true)"
fi

if [ -z "${DEBUGFS}" ] || [ ! -x "${DEBUGFS}" ]; then
    echo "KIX: host debugfs is required to place the initramfs on the USB boot partition." >&2
    exit 1
fi

# The final kernel and compressed initramfs are copied to the ext4 boot
# partition after every Buildroot rootfs image has been generated.
"${DEBUGFS}" -R "stat /boot" "${ROOTFS}" >/dev/null 2>&1
"${DEBUGFS}" -w -R "write ${INITRAMFS} /boot/rootfs.cpio.gz" "${ROOTFS}" >/dev/null
"${DEBUGFS}" -R "stat /boot/rootfs.cpio.gz" "${ROOTFS}" >/dev/null

echo "KIX: installed external initramfs into the USB boot partition."
