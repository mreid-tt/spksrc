SPK_NAME = synokernel-usbaudio
SPK_VERS = 1.0
SPK_REV = 1
SPK_ICON = src/synokernel-usbaudio.png

DEPENDS =

REQUIRE_KERNEL ?= 1
# Enable the sound menus and USB audio support on kernels built without them
REQUIRE_KERNEL_OPTION  = CONFIG_SOUND=y
REQUIRE_KERNEL_OPTION += CONFIG_SND=y
REQUIRE_KERNEL_OPTION += CONFIG_SND_USB=y
# Base sound/ALSA core modules (required dependencies for USB audio)
REQUIRE_KERNEL_MODULE  = CONFIG_SOUND:sound:soundcore
REQUIRE_KERNEL_MODULE += CONFIG_SND:sound/core:snd
REQUIRE_KERNEL_MODULE += CONFIG_SND_TIMER:sound/core:snd-timer
REQUIRE_KERNEL_MODULE += CONFIG_SND_PCM:sound/core:snd-pcm
REQUIRE_KERNEL_MODULE += CONFIG_SND_HWDEP:sound/core:snd-hwdep
# snd-seq-device moved from sound/core/seq to sound/core in 5.x kernels
ifeq ($(call version_lt,$(TC_KERNEL),5.0),1)
REQUIRE_KERNEL_MODULE += CONFIG_SND_SEQUENCER:sound/core/seq:snd-seq-device
else
REQUIRE_KERNEL_MODULE += CONFIG_SND_SEQ_DEVICE:sound/core:snd-seq-device
endif
REQUIRE_KERNEL_MODULE += CONFIG_SND_RAWMIDI:sound/core:snd-rawmidi
# USB Audio driver (also builds the MIDI helper module)
REQUIRE_KERNEL_MODULE += CONFIG_SND_USB_AUDIO:sound/usb:snd-usbmidi-lib
REQUIRE_KERNEL_MODULE += CONFIG_SND_USB_AUDIO:sound/usb:snd-usb-audio

MAINTAINER = mreid-tt
DESCRIPTION = "Provides USB audio drivers for DSM 7+ including ALSA core and USB audio modules."
CHANGELOG = "1. Initial release with USB audio support for DSM 7.x."

# USB audio kernel modules only available for DSM 7+
REQUIRED_MIN_DSM = 7.0
# SRM 1.2 kernel build fails with yylloc multiple definition error
REQUIRED_MIN_SRM = 1.3

STARTABLE = no
WIZARDS_DIR = src/wizard/
DISPLAY_NAME = SynoKernel USB Audio drivers

HOMEPAGE = https://www.kernel.org/
LICENSE  = GPLv2

# The device profiles moved to synocli-kernel 2.0
SPK_DEPENDS = "synocli-kernel>=2.1-14"

include ../../mk/spksrc.spk.mk
