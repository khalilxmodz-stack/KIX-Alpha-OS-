# Development roadmap

## 0.1 — BIOS/USB boot foundation

- [x] Choose 32-bit x86 / Pentium 4 target.
- [x] Use Buildroot 2026.11 as the reproducible base.
- [x] Add a Linux kernel configuration for legacy PC, USB, VESA and audio.
- [x] Add a minimal KIX launcher and diagnostics.
- [x] Add BIOS GRUB MBR disk-image generation.
- [x] Add a USB-loaded CPIO initramfs.
- [ ] Confirm the full CI build and QEMU boot test pass.
- [ ] Boot on a physical Pentium 4 computer.

## 0.2 — Java 8, JNI and CPU OpenGL (integration code added; validation pending)

- [x] Add Azul Zulu Community Java 8 x86 JRE retrieval with SHA-256 verification.
- [x] Add a Buildroot external package for a 32-bit JNI native library.
- [x] Add a Java 8 bytecode smoke-test class.
- [x] Add Xorg framebuffer and evdev configuration.
- [x] Add Mesa GLX with Gallium softpipe, without LLVM.
- [x] Add a native GLX context and renderer probe.
- [ ] Pass the 32-bit Java/JNI test in QEMU.
- [ ] Pass the Mesa softpipe GLX test in QEMU.
- [ ] Verify Java, JNI, framebuffer, keyboard and mouse on a physical Pentium 4 / 2 GiB system.
- [ ] Measure actual memory use before selecting Minecraft heap limits.

## 0.3 — Minecraft Alpha 1.2.6 runtime

- Stage the original Alpha 1.2.6 client files supplied by the user.
- Identify and integrate the exact LWJGL generation and matching Linux x86 native libraries.
- Connect LWJGL to the X11/GLX stack.
- Integrate OpenAL/ALSA audio.
- Launch the original Java client from the KIX menu.
- Verify title screen, world creation, gameplay, save and reload.

## 0.4 — Dedicated game appliance

- Hide all non-KIX system details from the normal user path.
- Boot directly into the KIX menu and then the game.
- Provide display, memory, save, reboot and power controls.
- Profile frame time and memory on the Pentium 4 target.
- Publish a reproducible USB image with tested hardware notes.

A milestone is not complete merely because its source files exist. It must pass the relevant automated and physical-hardware tests.
