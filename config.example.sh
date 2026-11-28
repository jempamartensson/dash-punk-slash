# Defaults for vfx-linux. To override, copy to config.sh and edit there
# (config.sh is git-ignored and loaded first, so its values win).
# shellcheck shell=bash

# GPU memory the iGPU may map from system RAM, in GiB.
# Strix Halo shares RAM between CPU and GPU. Set the BIOS UMA/"VRAM" size
# to its minimum (512 MB) and let the driver map memory dynamically up to
# this limit instead. 108 on a 128 GB machine leaves ~20 GB for the OS.
: "${VFX_GPU_MEM_GIB:=108}"

# ROCm release from AMD's repository, used on Ubuntu 24.04 only (26.04
# installs ROCm from the Ubuntu archive).
: "${VFX_ROCM_VERSION:=7.1.1}"

# Desktop fonts (GNOME settings). Terminus is a sharp bitmap-style
# terminal font, close to IRIX's screen fonts.
: "${VFX_UI_FONT:=Nimbus Sans 10}"
: "${VFX_MONO_FONT:=Terminus 12}"

# Colour scheme applied on first install: slate, teal, granite or lavender.
# Re-running the installer keeps whatever you picked later with vfx-theme.
: "${VFX_SCHEME:=slate}"

# Shared rez package repository for the VFX library stack.
: "${VFX_REZ_PACKAGES:=/opt/vfx/rez/packages}"
