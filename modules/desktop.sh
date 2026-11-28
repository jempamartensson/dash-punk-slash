# GNOME on Ubuntu, toned down: no animations, square IRIX-like chrome, a
# small dock, and window snapping with highlighted zones (Tiling Assistant).
# Colours, icons and the shell theme are the theme module's job.
# shellcheck shell=bash

install_pkgs desktop

if ! command -v gsettings >/dev/null || ! gsettings list-schemas | grep -qx org.gnome.desktop.interface; then
  warn "GNOME settings not found; is this Ubuntu Desktop? Skipping desktop settings."
  return 0
fi

# Turn GNOME Shell extensions on by id. Works with the shell running or not;
# extensions installed just now are picked up at the next login.
enable_extension() {
  local id="$1" cur
  cur="$(gsettings get org.gnome.shell enabled-extensions)"
  if [[ "$cur" == *"'$id'"* ]]; then
    info "extension on: $id"
    return
  fi
  run gsettings set org.gnome.shell enabled-extensions "$(python3 -c '
import ast, sys
cur = sys.argv[1].removeprefix("@as ")
print(sorted(set(ast.literal_eval(cur)) | {sys.argv[2]}))' "$cur" "$id")"
  info "extension enabled: $id"
}
enable_extension user-theme@gnome-shell-extensions.gcampax.github.com
enable_extension tiling-assistant@ubuntu.com

# Behaviour: calm, fast, nothing moving on its own.
gset org.gnome.desktop.interface enable-animations false
gset org.gnome.desktop.interface enable-hot-corners false
gset org.gnome.desktop.interface clock-show-weekday true
gset org.gnome.mutter edge-tiling true
gset org.gnome.mutter center-new-windows true
gset org.gnome.desktop.wm.preferences button-layout "'appmenu:minimize,maximize,close'"

# Fonts: Nimbus Sans for the UI (IRIX used Helvetica), Terminus in terminals.
gset org.gnome.desktop.interface font-name "'$VFX_UI_FONT'"
gset org.gnome.desktop.interface document-font-name "'$VFX_UI_FONT'"
gset org.gnome.desktop.wm.preferences titlebar-font "'$VFX_UI_FONT Bold'"
gset org.gnome.desktop.interface monospace-font-name "'$VFX_MONO_FONT'"

# Ubuntu Dock: a small toolchest at the bottom that hides behind windows.
dock=org.gnome.shell.extensions.dash-to-dock
if gsettings list-schemas | grep -qx "$dock"; then
  gset "$dock" dock-position "'BOTTOM'"
  gset "$dock" extend-height false
  gset "$dock" dock-fixed false
  gset "$dock" intellihide true
  gset "$dock" dash-max-icon-size 32
  gset "$dock" show-trash false
fi

# Keys: Super+Return opens a terminal, Super+Shift+T cycles colour schemes.
term="gnome-terminal"
command -v ptyxis >/dev/null && term="ptyxis --new-window"
keys=org.gnome.settings-daemon.plugins.media-keys
kpath=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings
add_key() {   # add_key ID NAME BINDING COMMAND
  local p="$kpath/$1/" s="$keys.custom-keybinding:$kpath/$1/" cur
  gset "$s" name "'$2'"
  gset "$s" binding "'$3'"
  gset "$s" command "'$4'"
  cur="$(gsettings get "$keys" custom-keybindings)"
  [[ "$cur" == *"'$p'"* ]] && return
  run gsettings set "$keys" custom-keybindings "$(python3 -c '
import ast, sys
cur = sys.argv[1].removeprefix("@as ")
print(ast.literal_eval(cur) + [sys.argv[2]])' "$cur" "$p")"
}
add_key vfx-terminal "Terminal" "<Super>Return" "$term"
add_key vfx-theme-next "Next colour scheme" "<Super><Shift>t" "vfx-theme next"
info "keys: Super+Return terminal, Super+Shift+T next colour scheme"
