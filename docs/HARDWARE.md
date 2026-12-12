# KIX Alpha OS hardware target

## Target profile

| Component | Target |
|---|---|
| CPU | Intel Pentium 4, 32-bit x86 |
| RAM | 2 GiB |
| Boot firmware | Legacy BIOS |
| Boot media | USB mass storage |
| Display path | VGA-compatible controller with VESA framebuffer |
| 3D acceleration | Not required; render on the CPU |
| Network | External networking omitted; local AF_UNIX sockets enabled for X11/GLX |

## Java runtime

KIX stages Azul Zulu Community Java 8 for Linux i686 with glibc. The build queries Azul's Metadata API for the latest GA JRE in the Java 8 line for the Linux i686 architecture, retrieves its SHA-256 value and verifies the downloaded archive before staging it.

Minecraft Alpha 1.2.6 is an old Java game. Java 8 is selected as a later compatible runtime generation; compatibility still needs to be checked with the exact game client and its original LWJGL native libraries.

## JNI

The Buildroot external package cross-compiles libkixjni.so for the 32-bit target. A Java 8 classfile loads that shared library and invokes a native method. This tests JVM/native ABI compatibility separately from Minecraft's native libraries.

## Graphics without a dedicated 3D GPU

KIX uses the Linux VESA framebuffer, Xorg's fbdev driver, Mesa GLX and Gallium softpipe. Softpipe is a CPU software OpenGL renderer. LLVM is intentionally omitted, so the project avoids llvmpipe's larger compiler dependency.

A display controller is still required. A computer with literally no VGA-compatible display device cannot show an image on a monitor, regardless of whether rendering is done by software. The kernel retains only the local UNIX-domain socket layer needed by X11; IP networking and network-device drivers are not enabled.

The renderer may be extremely slow on Pentium 4. Five FPS is an acceptable experimental target, not a performance guarantee. Performance depends on the exact Pentium 4 model, memory bandwidth, framebuffer resolution, Mesa version, LWJGL version and game settings.

## Memory budget

The target has 2 GiB total RAM. The final Java heap must leave memory for:

- Linux kernel and initramfs services.
- Xorg and input devices.
- Mesa software-rendering buffers.
- Java VM and native LWJGL libraries.
- Minecraft world/chunk data, textures and audio buffers.

The JNI smoke test uses a small heap. The Minecraft heap limit will be selected only after measuring the combined game, runtime and renderer on a 2 GiB system.

## Physical test checklist

- [ ] Pentium 4 boots from legacy BIOS USB.
- [ ] USB keyboard and mouse are detected.
- [ ] VESA framebuffer is available as /dev/fb0.
- [ ] Xorg starts with the fbdev driver.
- [ ] Java reports a 32-bit x86 architecture and starts.
- [ ] JNI loads the 32-bit native library and returns the expected message.
- [ ] GLX creates an OpenGL context.
- [ ] OpenGL renderer reports Mesa softpipe.
- [ ] Audio device is detected and ALSA works.
- [ ] Minecraft Alpha 1.2.6 reaches the title screen.
- [ ] A world can be created, saved and loaded again.
