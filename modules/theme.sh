# Colour schemes (vfx-theme), the dash-punk icon theme and VFX file types.
# vfx-theme writes the DashPunk GTK and Shell themes and applies them.
# shellcheck shell=bash

run sudo ln -sfn "$REPO_DIR/tools/vfx-theme" /usr/local/bin/vfx-theme
info "vfx-theme: /usr/local/bin/vfx-theme -> tools/vfx-theme"

# Icon theme
link_repo_path icons/dash-punk "$HOME/.local/share/icons/dash-punk"
command -v gtk-update-icon-cache >/dev/null && run gtk-update-icon-cache -qtf "$HOME/.local/share/icons/dash-punk" || true

# File types (.usd/.usda/.usdc/.usdz/.vdb)
link_repo_path packaging/mime/vfx-linux.xml "$HOME/.local/share/mime/packages/vfx-linux.xml"
if command -v update-mime-database >/dev/null; then
  run update-mime-database "$HOME/.local/share/mime"
else
  warn "update-mime-database not found; install shared-mime-info"
fi

# Apply a scheme. Keep the user's current choice if they've picked one.
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/vfx-theme"
scheme="$VFX_SCHEME"
[[ -f "$cfg/current" ]] && scheme="$(<"$cfg/current")"
run "$REPO_DIR/tools/vfx-theme" set "$scheme"
