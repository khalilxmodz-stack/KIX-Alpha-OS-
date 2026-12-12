#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
BUILDROOT_DIR="${BUILDROOT_DIR:-${ROOT_DIR}/.buildroot}"
OUTPUT_DIR="${OUTPUT_DIR:-${ROOT_DIR}/output}"
BUILDROOT_TAG="2026.11"
EXTERNAL_DIR="${ROOT_DIR}/br2-external"

if [ ! -d "${BUILDROOT_DIR}/.git" ]; then
    git clone --depth 1 --branch "${BUILDROOT_TAG}" https://github.com/buildroot/buildroot.git "${BUILDROOT_DIR}"
fi

# Compile the Java probe to Java 8 bytecode with the host JDK.
"${ROOT_DIR}/scripts/compile-java-probe.sh"

mkdir -p "${BUILDROOT_DIR}/board" "${BUILDROOT_DIR}/configs"
rm -rf "${BUILDROOT_DIR}/board/kix"
cp -R "${ROOT_DIR}/board/kix" "${BUILDROOT_DIR}/board/kix"
cp "${ROOT_DIR}/configs/kix_alpha_p4_defconfig" "${BUILDROOT_DIR}/configs/kix_alpha_p4_defconfig"

# Fetch and SHA-256 verify Azul's 32-bit Java 8 JRE before staging it.
mkdir -p "${BUILDROOT_DIR}/board/kix/runtime-overlay/opt/kix"
"${ROOT_DIR}/scripts/fetch-zulu8.sh" \
    "${BUILDROOT_DIR}/board/kix/runtime-overlay/opt/kix/java"

make -C "${BUILDROOT_DIR}" BR2_EXTERNAL="${EXTERNAL_DIR}" \
    O="${OUTPUT_DIR}" kix_alpha_p4_defconfig
make -C "${BUILDROOT_DIR}" BR2_EXTERNAL="${EXTERNAL_DIR}" \
    O="${OUTPUT_DIR}" -j"$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)"

IMAGE="${OUTPUT_DIR}/images/kix-alpha-os.img"
if [ ! -s "${IMAGE}" ]; then
    echo "KIX: build completed without the expected image: ${IMAGE}" >&2
    exit 1
fi

echo "KIX: build successful: ${IMAGE}"
