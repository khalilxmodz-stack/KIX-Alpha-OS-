# Development roadmap

## 0.1 — Boot foundation (current)

- [x] Choose 32-bit x86 / Pentium 4 target.
- [x] Use Buildroot 2026.11 as the reproducible base.
- [x] Add a Linux kernel configuration for legacy PC, USB, VESA, and audio.
- [x] Add a minimal KIX launcher and diagnostics.
- [x] Add BIOS GRUB MBR disk-image generation.
- [x] Embed the minimal root filesystem into the kernel as initramfs.
- [x] Add GitHub Actions build and QEMU boot smoke test.
- [ ] Confirm the full CI build and QEMU test pass.
- [ ] Boot on a physical Pentium 4 computer.

## 0.2 — Hardware and display

- Verify USB keyboard, mouse, and storage on physical hardware.
- Verify VGA/VESA output and supported display modes.
- Validate ALSA audio on common AC'97 and HDA devices.
- Add removable-storage save handling.
- Keep networking disabled.

## 0.3 — Java and JNI runtime

- Select and build/test a 32-bit Java runtime on Pentium 4.
- Verify Java bytecode compatibility with Alpha 1.2.6.
- Add JNI loading and native-library search paths.
- Package only runtime components required by the game.
- Measure real memory use on a 2 GiB machine.

## 0.4 — Legacy graphics and input

- Add the X11 display stack needed by the legacy LWJGL generation.
- Build Mesa with a CPU-only software renderer.
- Integrate the matching 32-bit LWJGL native libraries.
- Verify OpenGL compatibility, keyboard, mouse, and audio.
- Profile frame time and memory; accept very low FPS.

## 0.5 — Minecraft Alpha 1.2.6

- Allow the user to supply game files they are entitled to use.
- Launch the original Java client from the KIX interface.
- Verify title screen, world creation, gameplay, save, and reload.
- Add safe shutdown and persistent saves on USB.

## 1.0 — Dedicated game appliance

- Hide all non-KIX system details from the normal user path.
- Boot directly into the game launcher.
- Provide only game, display, memory, save, reboot, and power controls.
- Publish a reproducible USB image with tested hardware notes.

A milestone is not considered complete merely because its source files exist. It must pass the relevant automated and physical-hardware tests.
