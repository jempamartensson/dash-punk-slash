# AMD Strix Halo: Mesa, ROCm, and unified-memory limits.
# shellcheck shell=bash

install_pkgs gpu

if [[ "$(ubuntu_version)" == 24.04 ]]; then
  # 24.04's own ROCm is 5.7, too old for gfx1151: use AMD's repository.
  key=/etc/apt/keyrings/rocm.gpg
  if [[ ! -f "$key" ]]; then
    info "adding AMD's ROCm $VFX_ROCM_VERSION repository"
    run sudo mkdir -p /etc/apt/keyrings
    if [[ "$VFX_DRY_RUN" != 1 ]]; then
      curl -fsSL https://repo.radeon.com/rocm/rocm.gpg.key | gpg --dearmor | sudo tee "$key" >/dev/null
    fi
  fi
  list="deb [arch=amd64 signed-by=$key] https://repo.radeon.com/rocm/apt/$VFX_ROCM_VERSION noble main"
  pin="Package: *
Pin: release o=repo.radeon.com
Pin-Priority: 600"
  changed=0
  write_root_file /etc/apt/sources.list.d/rocm.list "$list" && changed=1
  write_root_file /etc/apt/preferences.d/rocm-pin-600 "$pin" && changed=1
  (( changed )) && run sudo apt-get update
  install_pkgs rocm-amd
else
  install_pkgs rocm
fi

# Device access for ROCm/OpenCL.
for g in render video; do
  if id -nG "$USER" | tr ' ' '\n' | grep -qx "$g"; then
    info "group $g: already a member"
  else
    run sudo usermod -aG "$g" "$USER"
    info "group $g: added (takes effect after re-login)"
  fi
done

# Let the GPU map up to VFX_GPU_MEM_GIB of system RAM (GTT) instead of the
# default ~half. 1 GiB = 262144 pages of 4 KiB.
pages=$(( VFX_GPU_MEM_GIB * 262144 ))
ttm_conf="# vfx-linux: allow the iGPU to map up to ${VFX_GPU_MEM_GIB} GiB of system RAM
options ttm pages_limit=${pages} page_pool_size=${pages}"
if write_root_file /etc/modprobe.d/vfx-ttm.conf "$ttm_conf"; then
  info "rebuilding initramfs so the limit applies at boot"
  run sudo update-initramfs -u
fi

run sudo install -Dm755 "$REPO_DIR/bin/vfx-gpu-check" /usr/local/bin/vfx-gpu-check
