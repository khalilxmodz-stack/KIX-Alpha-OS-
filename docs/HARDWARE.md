# KIX Alpha OS hardware target

## Required target profile

| Component | Target |
|---|---|
| CPU | Intel Pentium 4, 32-bit x86 |
| RAM | 2 GiB |
| Boot firmware | Legacy BIOS |
| Boot media | USB mass storage |
| Display | VGA-compatible output / framebuffer |
| 3D acceleration | Not required; CPU software rendering is the target |
| Network | Not required and intentionally omitted |

## Graphics without a dedicated GPU

KIX does not require a discrete 3D graphics card. The planned graphics stack will use Mesa software rendering (initially evaluating the Gallium softpipe driver) so that the CPU performs the 3D work.

A display controller is still required. The first boot stage uses the VESA framebuffer for console output. A computer with literally no VGA-compatible display device cannot show a picture on a monitor, regardless of whether rendering is done by software.

The software renderer may be extremely slow on a Pentium 4. Five FPS is acceptable as an experimental target, but performance depends on the exact CPU, memory bandwidth, BIOS, display mode, and Mesa/LWJGL compatibility.

## Memory budget

The target has 2 GiB total RAM. The final Java heap must not consume all of it. KIX will reserve memory for:

- Linux kernel and initramfs services.
- X11/display and Mesa software rendering.
- Java VM, native LWJGL libraries, and Minecraft.
- World/chunk data, textures, audio buffers, and file cache.

The active root filesystem is loaded from the compressed CPIO initramfs into RAM at boot. The USB ext4 partition stores the boot files and can later provide persistent game data.

## Physical test checklist

- [ ] Pentium 4 boots from legacy BIOS USB.
- [ ] USB keyboard and mouse are detected.
- [ ] USB mass storage is available.
- [ ] VESA console is visible at a supported resolution.
- [ ] Audio device is detected.
- [ ] 32-bit Java VM starts.
- [ ] JNI loads 32-bit native libraries.
- [ ] Mesa software OpenGL creates a context.
- [ ] Minecraft Alpha 1.2.6 reaches the title screen.
- [ ] A world can be created, saved, and loaded again.
