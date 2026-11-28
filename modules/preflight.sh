# Checks the machine before anything is changed.
# shellcheck shell=bash

[[ -r /etc/os-release ]] && grep -qx 'ID=ubuntu' /etc/os-release || die "this script targets Ubuntu Desktop (26.04 LTS)"
[[ $EUID -ne 0 ]] || die "run as your normal user, not root (sudo is used where needed)"
sudo -v || die "sudo is required"

ver="$(ubuntu_version)"
info "Ubuntu $ver ($(ubuntu_codename))"
case "$ver" in
  26.04) ;;
  24.04) warn "24.04 works, but 26.04 is the target: it has a newer kernel and ROCm in the Ubuntu archive. On 24.04 the gpu module adds AMD's ROCm repository instead." ;;
  *) warn "untested Ubuntu release $ver; 26.04 LTS is the target" ;;
esac

if [[ "${XDG_CURRENT_DESKTOP:-}" != *GNOME* ]]; then
  warn "not running inside a GNOME session (XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-unset}). Run the installer from a terminal on the Ubuntu desktop so the desktop and theme settings apply."
fi

kver="$(uname -r)"
info "kernel: $kver"
kmaj="${kver%%.*}"; kmin="${kver#*.}"; kmin="${kmin%%.*}"
if (( kmaj < 6 || (kmaj == 6 && kmin < 15) )); then
  warn "kernel $kver is older than 6.15; Strix Halo support is much better on 6.15+."
  [[ "$ver" == 24.04 ]] && warn "on 24.04 install the HWE kernel: sudo apt install linux-generic-hwe-24.04"
fi

gpu="$(lspci -nn 2>/dev/null | grep -Ei 'vga|display' | grep -i '1002:' || true)"
if [[ -n "$gpu" ]]; then
  info "AMD GPU: ${gpu#*: }"
else
  warn "no AMD GPU found by lspci; the gpu module is tuned for Strix Halo"
fi

mem_gib=$(( $(awk '/MemTotal/ {print $2}' /proc/meminfo) / 1024 / 1024 ))
info "RAM visible to the OS: ${mem_gib} GiB"
if (( mem_gib < 64 )); then
  warn "under 64 GiB visible. If you have 128 GB, the BIOS UMA/VRAM carve-out is probably large; set it to the minimum (512 MB)"
fi

info "updating package lists and system"
run sudo apt-get update
run sudo DEBIAN_FRONTEND=noninteractive apt-get -y upgrade
