# KIX Alpha OS

**A small, dedicated operating system whose only purpose is to boot directly into Minecraft Java Edition Alpha 1.2.6.**

KIX Alpha OS uses the Linux kernel internally, but it is not intended to look or behave like a general-purpose Linux distribution. The user-facing experience is a KIX boot screen and a minimal game launcher. There is no normal Linux desktop, package manager, browser, or internet service in the planned system.

## Project goal

Build a USB-bootable, offline game appliance for very old computers:

- **Game target:** Minecraft Java Edition Alpha 1.2.6.
- **CPU target:** Intel Pentium 4, 32-bit x86.
- **Memory target:** 2 GiB RAM.
- **Graphics target:** no dedicated 3D GPU; render with the CPU where possible.
- **Boot target:** legacy BIOS from USB.
- **Network:** no external network interfaces or TCP/IP services; local UNIX sockets remain enabled for X11/GLX IPC.
- **Java runtime:** Azul Zulu Community JRE 8, Linux i686 / 32-bit glibc.
- **Native interface:** JNI and 32-bit C libraries.
- **Graphics:** Xorg framebuffer, Mesa OpenGL/GLX, Gallium softpipe software rendering.
- **System base:** minimal Linux kernel and root filesystem assembled with Buildroot.

The project accepts very low frame rates as an engineering trade-off. Five FPS is an experimental target, **not a guaranteed performance claim**.

> **Important graphics limitation:** “No dedicated 3D GPU” is supported as a design goal, but a computer still needs a VGA-compatible display controller or framebuffer to send an image to a monitor. CPU software rendering replaces 3D acceleration; it cannot replace the physical display output hardware.

## Current status

**Milestone 0.2 — Java/JNI and software OpenGL integration is in progress.**

Integration code added in this milestone:

- Azul Zulu Community Java 8 x86 JRE is fetched during the build. The Metadata API selects the latest GA Java 8 Linux i686 glibc JRE and supplies the SHA-256 value, which is verified before extraction.
- A Buildroot external package cross-compiles a native 32-bit JNI library.
- A Java 8 test class loads the native library and calls a method implemented in C.
- Xorg is configured to use the VESA framebuffer and evdev input.
- Mesa is configured with Gallium softpipe and OpenGL GLX, without LLVM.
- A GLX test program creates an OpenGL context and reports the renderer.
- GitHub Actions builds the system and attempts Java/JNI and software-GL tests in QEMU.

**This stage is not yet declared complete.** The new source files must pass GitHub Actions, and the runtime must still be tested on a physical Pentium 4 system. Minecraft's original JAR, matching LWJGL native libraries, audio integration and final game launcher are still later work.

## Planned architecture

~~~text
KIX Alpha OS menu
       |
Minecraft Alpha 1.2.6 (user-supplied game files)
       |
Zulu Java 8 x86 JRE
       |
LWJGL 2 native libraries + JNI
       |
Xorg framebuffer + Mesa GLX
       |
Mesa Gallium softpipe (CPU software OpenGL)
       |
Minimal KIX userland + Linux x86 kernel
       |
Legacy BIOS / USB / VGA-compatible display hardware
~~~

The launcher and system services are KIX-specific. Linux is the underlying kernel and hardware layer, not the user-facing desktop. The kernel keeps AF_UNIX sockets for local X11 communication, but does not enable the IP networking stack or network-device drivers.

## Fast, cached build

The build is based on **Buildroot 2026.11** and the KIX Buildroot external tree. It uses Bootlin's prebuilt x86-i686 glibc toolchain instead of compiling GCC and glibc from source, and GitHub Actions caches Buildroot downloads, compiler outputs and the verified Java 8 runtime. Java/JNI and OpenGL checks run in one QEMU boot, only the bootable image is uploaded, and a new push cancels an older build on the same branch. The first clean build still compiles the full toolchain, Linux, Xorg and Mesa; later builds reuse the caches and should be noticeably faster. The exact duration depends on how much code and configuration changed.

### Requirements

A Linux build host with Git, GCC/G++, GNU Make, bc, cpio, curl, jq, rsync, unzip, file, wget, patch, Python, Perl, libncurses-dev, libssl-dev, libelf-dev, OpenJDK 21 JDK, and qemu-system-x86.

The build downloads the pinned Azul Zulu Java 8u514 x86 runtime only when it is not already cached. Minecraft game files are not downloaded or included.

### Build the USB image

Run:

~~~sh
git clone https://github.com/khalilxmodz-stack/KIX-Alpha-OS-.git
cd KIX-Alpha-OS-
./scripts/build.sh
~~~

The output image is:

~~~text
output/images/kix-alpha-os.img
~~~

The build compiles the Java smoke-test class to Java 8 bytecode, fetches and verifies the 32-bit Zulu JRE, configures Buildroot with the external KIX packages, and builds the USB image.

GitHub Actions runs Java/JNI and Mesa softpipe checks during one QEMU boot. An image artifact is published only if all workflow steps pass.

### Write to USB

The image is a raw MBR disk image for legacy BIOS. Use a USB imaging tool such as balenaEtcher, or Rufus in DD mode. Writing an image **erases the selected USB drive**. Select the correct USB device and back up its contents first.

## Java and native libraries

The build stages Azul Zulu Community Java 8 for Linux i686 with glibc. The Metadata API selects the latest GA JRE package for Java 8 and the target architecture, returns its direct download URL and SHA-256 value, and the build verifies that checksum before extraction. The runtime itself is not committed as a large binary.

The JNI smoke test verifies that:

1. Java starts and reports a 32-bit x86 architecture.
2. The JVM loads the native shared library.
3. A Java native method enters the C library and returns a test string.

The JNI headers originate from OpenJDK 8u source files and retain their original copyright and license notices. Azul Zulu and its bundled components retain their respective licenses. See Azul's licensing information at https://docs.azul.com/core/tpls/.

## Software OpenGL

The planned LWJGL window path uses Xorg with the fbdev driver, Mesa OpenGL/GLX and Gallium softpipe. Softpipe performs rendering on the CPU. LLVM is intentionally omitted to avoid llvmpipe's larger compiler dependency on the Pentium 4 target.

The GLX probe creates a context and must report Mesa softpipe. A successful compile by itself does not prove OpenGL works; the QEMU and physical-hardware tests must pass.

## Hardware notes

- 32-bit BIOS target; not UEFI-first.
- Pentium 4 is selected in both the Buildroot toolchain and Linux kernel.
- The compressed initramfs is loaded from USB into RAM.
- A 2 GiB machine needs a conservative Java heap, leaving memory for Xorg, Mesa, the kernel, and the game.
- Software rendering still needs a working VGA-compatible display controller or framebuffer.

See docs/HARDWARE.md and docs/ROADMAP.md.

## Game files and licensing

Minecraft game JARs, assets, sounds and LWJGL native libraries are not bundled in this repository. The user must provide game files they are entitled to use. Each third-party component retains its own license and notices. KIX Alpha OS is an independent community project and is not affiliated with or endorsed by Mojang or Microsoft.

## العربية

**KIX Alpha OS نظام تشغيل مخصص لتشغيل Minecraft Java Alpha 1.2.6 فقط.**

يستخدم النظام Linux في الخلفية، لكن المستخدم يتعامل مع واجهة KIX فقط. نستهدف معالج Intel Pentium 4 بمعمارية x86 ‏32-bit وذاكرة RAM بحجم 2GB والإقلاع من USB عبر BIOS Legacy.

أضفنا الآن مسار Java 8 ‏32-bit، واختبار JNI بين Java وC، وXorg عبر framebuffer، وMesa GLX مع softpipe للرسم على المعالج دون بطاقة 3D منفصلة. ما زلنا نحتاج نجاح CI واختبار النظام على جهاز Pentium 4 حقيقي قبل اعتبار هذه المرحلة مكتملة.

لا يحتوي المستودع على ملفات Minecraft أو مكتبات LWJGL الأصلية. ستتم إضافتها في مرحلة لاحقة بعد التأكد من عمل Java وJNI وOpenGL فعلياً.
