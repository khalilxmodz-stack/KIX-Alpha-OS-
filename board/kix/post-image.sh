#!/bin/sh
set -eu

: "${BINARIES_DIR:?BINARIES_DIR must be set by Buildroot}"

IMAGE="${BINARIES_DIR}/kix-alpha-os.img"
for required in \
    "${IMAGE}" \
    "${BINARIES_DIR}/bzImage" \
    "${BINARIES_DIR}/rootfs.cpio.gz" \
    "${BINARIES_DIR}/rootfs.ext4"; do
    if [ ! -s "${required}" ]; then
        echo "KIX: expected build output is missing: ${required}" >&2
        exit 1
    fi
done

echo "KIX: created BIOS USB image: ${IMAGE}"
