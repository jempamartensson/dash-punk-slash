# Core CLI tools.
# shellcheck shell=bash

install_pkgs base

# Ubuntu enables weekly TRIM by default; make sure it stays on.
if systemctl is-enabled fstrim.timer &>/dev/null; then
  info "fstrim.timer: enabled"
else
  run sudo systemctl enable --now fstrim.timer
fi
