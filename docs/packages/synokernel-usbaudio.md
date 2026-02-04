---
title: SynoKernel USB Audio
description: USB audio device drivers for Synology NAS
tags:
  - kernel
  - drivers
  - usb
  - audio
---

# SynoKernel USB Audio

!!! warning "Experimental, at your own risk"
    The kernel modules of SynoCommunity packages are outside of what Synology
    supports: a module that does not suit the kernel can crash the NAS, and DSM
    updates may break them. Support is limited: read this documentation, and
    check the issues already open, before opening one. Do not use them on a NAS
    you cannot afford to restart or recover.

Provides the ALSA sound core and USB audio kernel modules for Synology NAS
devices.

## Package Information

| Property | Value |
|----------|-------|
| Package Name | synokernel-usbaudio |
| License | GPL |
| Dependencies | [SynoCli Kernel Tools](synocli-kernel.md) 2.1-14 or newer (module loading and device profiles) |

## Included Drivers

The ALSA sound core (`soundcore`, `snd`, `snd-timer`, `snd-pcm`, `snd-hwdep`,
`snd-seq-device` and `snd-rawmidi`) and the USB Audio Class drivers
(`snd-usbmidi-lib` and `snd-usb-audio`) for USB audio interfaces, headsets and
microphones.

## Usage

The modules are not loaded on installation: load them, as root, with `sudo -i`
in front (`sudo` alone does not find the commands of packages), with the
`synocli-kernelmodule` helper of [SynoCli Kernel Tools](synocli-kernel.md),
which holds the device profiles:

```bash
synocli-kernelmodule list
sudo -i synocli-kernelmodule --profile usb-audio start
sudo -i synocli-kernelmodule --profile usb-audio status
sudo -i synocli-kernelmodule --profile usb-audio stop
```

To load them at every startup, see
[Loading modules at boot](synocli-kernel.md#loading-modules-at-boot).

Load the profile before plugging the audio device, or unplug and plug it again
afterwards, so the udev rule that opens `/dev/snd/*` to every user applies.

## Troubleshooting

### Device Not Detected

1. Check kernel messages: `dmesg | tail -50`
2. Check the profile is loaded: `synocli-kernelmodule --profile usb-audio status`
3. Check the device appears with `usb-devices` from SynoCli Kernel Tools

### Permission Denied

Load the `usb-audio` profile: it installs the udev rule that opens
`/dev/snd/*` to every user.

## Related Packages

- [SynoCli Kernel Tools](synocli-kernel.md) - Kernel utilities
- SynoKernel USB Serial - USB serial device drivers
