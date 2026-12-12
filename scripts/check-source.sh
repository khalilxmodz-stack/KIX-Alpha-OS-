#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DEFCONFIG="${ROOT_DIR}/configs/kix_alpha_p4_defconfig"
KERNEL_CONFIG="${ROOT_DIR}/board/kix/linux.config"

for required in \
    'BR2_i386=y' \
    'BR2_x86_pentium4=y' \
    'BR2_CCACHE=y' \
    'BR2_CCACHE_USE_BASEDIR=y' \
    'BR2_TOOLCHAIN_EXTERNAL=y' \
    'BR2_TOOLCHAIN_EXTERNAL_DOWNLOAD=y' \
    'BR2_TOOLCHAIN_EXTERNAL_BOOTLIN=y' \
    'BR2_TOOLCHAIN_EXTERNAL_BOOTLIN_X86_I686_GLIBC_STABLE=y' \
    'BR2_LINUX_KERNEL=y' \
    'BR2_PACKAGE_EUDEV=y' \
    'BR2_PACKAGE_XORG7=y' \
    'BR2_PACKAGE_XSERVER_XORG_SERVER=y' \
    'BR2_PACKAGE_XSERVER_XORG_SERVER_MODULAR=y' \
    'BR2_PACKAGE_XDRIVER_XF86_VIDEO_FBDEV=y' \
    'BR2_PACKAGE_XDRIVER_XF86_INPUT_EVDEV=y' \
    'BR2_PACKAGE_MESA3D=y' \
    'BR2_PACKAGE_MESA3D_GALLIUM_DRIVER_SOFTPIPE=y' \
    'BR2_PACKAGE_MESA3D_OPENGL_GLX=y' \
    'BR2_PACKAGE_KIX_JNI=y' \
    'BR2_PACKAGE_KIX_GLX_PROBE=y' \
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

for required in \
    'CONFIG_MPENTIUM4=y' \
    'CONFIG_USB_UHCI_HCD=y' \
    'CONFIG_USB_EHCI_HCD=y' \
    'CONFIG_USB_STORAGE=y' \
    'CONFIG_FB_VESA=y' \
    'CONFIG_VGA_CONSOLE=y' \
    'CONFIG_BLK_DEV_SD=y' \
    'CONFIG_NET=y' \
    'CONFIG_UNIX=y' \
    '# CONFIG_INET is not set' \
    '# CONFIG_PACKET is not set'; do
    if ! grep -qx "${required}" "${KERNEL_CONFIG}"; then
        echo "Missing kernel option: ${required}" >&2
        exit 1
    fi
done

for script in \
    scripts/build.sh \
    scripts/compile-java-probe.sh \
    scripts/fetch-zulu8.sh \
    board/kix/post-build.sh \
    board/kix/prepare-image.sh \
    board/kix/post-image.sh \
    board/kix/rootfs-overlay/usr/bin/kix-menu \
    board/kix/rootfs-overlay/usr/bin/kix-runtime-check \
    board/kix/rootfs-overlay/usr/bin/kix-glx-test \
    board/kix/rootfs-overlay/usr/bin/kix-start-x; do
    sh -n "${ROOT_DIR}/${script}"
done

grep -q 'JNI_OnLoad' "${ROOT_DIR}/br2-external/package/kix-jni/src/kixjni.c"
grep -q 'glXCreateContext' "${ROOT_DIR}/br2-external/package/kix-glx-probe/src/main.c"
grep -q 'kix-zulu8-i686-jre-8u514-v1' "${ROOT_DIR}/.github/workflows/build.yml"
grep -q 'actions/cache/restore@v4' "${ROOT_DIR}/.github/workflows/build.yml"
grep -q 'concurrency:' "${ROOT_DIR}/.github/workflows/build.yml"
echo "KIX source checks passed."
