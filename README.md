# KIX Alpha OS

**A small, dedicated operating system whose only purpose is to boot directly into Minecraft Java Edition Alpha 1.2.6.**

KIX Alpha OS uses the Linux kernel internally, but it is not intended to look or behave like a general-purpose Linux distribution. The user-facing experience is a KIX boot screen and a minimal game launcher. There is no normal Linux desktop, package manager, browser, or internet service in the planned system.

## Project goal

Build a USB-bootable, offline game appliance for very old computers:

- **Game target:** Minecraft Java Edition Alpha 1.2.6.
- **CPU target:** Intel Pentium 4, 32-bit x86.
- **Memory target:** 2 GiB RAM.
- **Graphics target:** no dedicated GPU; use CPU software rendering where possible.
- **Boot target:** legacy BIOS from USB.
- **Network:** intentionally omitted from the product design.
- **Runtime plan:** a 32-bit Java virtual machine, JNI, the matching legacy LWJGL native libraries, and a software OpenGL implementation.
- **System base:** a minimal Linux kernel and root filesystem assembled with Buildroot.

The project accepts very low frame rates as an engineering trade-off. Five FPS is an acceptable experiment target, **not a guaranteed performance claim**.

> **Important graphics limitation:** “No dedicated GPU” is supported as a design goal, but a computer still needs some VGA-compatible display controller or framebuffer to send an image to a monitor. CPU software rendering replaces 3D acceleration; it cannot replace the physical display output hardware.

## Current status

**Development milestone 0.1 — boot foundation.**

This repository prepares the first minimal bootable system:

- 32-bit x86 Buildroot configuration tuned for Pentium 4.
- Linux kernel configuration for legacy PC, USB input/storage, audio, and VESA framebuffer.
- GRUB 2 BIOS MBR boot layout and a raw USB disk image.
- A compressed CPIO initramfs loaded by GRUB from the USB drive into RAM at boot.
- An ext4 USB partition containing the kernel, GRUB configuration, and initramfs file.
- A small KIX text launcher with diagnostics and power controls.
- GitHub Actions build and QEMU BIOS boot smoke test.

**Minecraft is not running in milestone 0.1 yet.** The Java runtime, JNI bridge, LWJGL compatibility, audio integration, and Mesa software OpenGL are later milestones. The repository and CI must not be described as a playable Minecraft OS until those parts have been integrated and tested.

## Planned architecture

~~~text
KIX Alpha OS interface / launcher
              |
Minecraft Alpha 1.2.6 (original Java game files)
              |
32-bit Java runtime
              |
JNI + legacy LWJGL native libraries
              |
Mesa software OpenGL + audio/input services
              |
Minimal KIX userland (loaded into RAM)
              |
Linux kernel + BIOS / USB / VGA-compatible hardware
~~~

The launcher and system services will be KIX-specific. Linux is the underlying kernel and hardware layer, not the user-facing desktop.

## Build

The build is based on the **Buildroot 2026.11** release.

### Requirements

A Linux build host with Git, GCC/G++, GNU Make, bc, cpio, rsync, unzip, file, wget, patch, python3, perl, libncurses-dev, libssl-dev, libelf-dev, and qemu-system-x86.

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

GitHub Actions also builds the image on pushes to main and publishes it as a workflow artifact when the build and QEMU smoke test pass.

### Write to USB

The image is a raw MBR disk image for legacy BIOS. Use a USB imaging tool such as balenaEtcher, or Rufus in DD mode. Writing an image **erases the selected USB drive**. Select the correct USB device and back up its contents first.

## Hardware notes

- This is a 32-bit BIOS target, not a UEFI-first target.
- Pentium 4 is selected explicitly in both the Buildroot toolchain and Linux kernel configuration.
- The first milestone uses the VESA framebuffer for a basic display and software-only console UI.
- The Minecraft graphics milestone will evaluate Mesa's CPU software rasterizers. A software renderer can be very slow on Pentium 4; no FPS is promised.
- A 2 GiB machine needs careful memory budgeting. The future launcher will use a conservative Java heap limit and leave memory for the kernel, graphics stack, and game.
- The core system is loaded from a compressed initramfs into RAM, so root boot does not depend on the USB device being assigned a particular Linux disk name.

See docs/HARDWARE.md and docs/ROADMAP.md.

## Game files and licensing

Minecraft game JARs, assets, sounds, Java distributions, and third-party native libraries are not bundled in this repository. The user must provide game files they are entitled to use. Each third-party component will retain its own license and notices. KIX Alpha OS is an independent community project and is not affiliated with or endorsed by Mojang or Microsoft.

## العربية

**KIX Alpha OS هو نظام تشغيل مخصص لغرض واحد: الإقلاع مباشرة إلى Minecraft Java Alpha 1.2.6.**

سيستخدم Linux في الخلفية لتشغيل النواة وتعريفات العتاد، لكن المستخدم لن يرى سطح مكتب Linux أو أدواته المعتادة. ستظهر له واجهة KIX خفيفة ومشغل اللعبة فقط.

نستهدف جهازاً قديماً بمعالج Intel Pentium 4 ‏32-bit وذاكرة RAM بحجم 2GB، مع الإقلاع من USB باستخدام BIOS Legacy. لا نعتمد على بطاقة رسومية منفصلة؛ الهدف هو تنفيذ الرسم ثلاثي الأبعاد على المعالج باستخدام Software Rendering، حتى لو كان الأداء منخفضاً جداً. يجب مع ذلك وجود مخرج عرض VGA أو framebuffer فعلي.

سيحمّل GRUB النواة وملف initramfs مضغوطاً من USB، ثم يعمل نظام KIX الأساسي من الذاكرة، دون الاعتماد على تسمية القرص مثل /dev/sda.

**الحالة الحالية:** نعمل على أساس الإقلاع الأول. لم يتم دمج Java وJNI وLWJGL أو تشغيل Minecraft بعد. لن نعلن أن اللعبة تعمل إلا بعد نجاح اختبارات البناء والإقلاع والتشغيل على العتاد المستهدف.
