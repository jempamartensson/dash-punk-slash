# vfx-linux

A post-install setup that turns a fresh Ubuntu Desktop install into a VFX
workstation. It's tuned for AMD Strix Halo (Radeon 8060S, gfx1151) with ROCm,
a toned-down GNOME desktop in the style of SGI IRIX (square bevelled
controls, isometric icons, a plain coloured desk), rez-managed VFX libraries
and a local AI assistant.

GNOME keeps its window snapping: drag a window to an edge or corner and
Tiling Assistant shows where it will land. (The earlier Arch + Hyprland
tiling version is kept on the `arch-hyprland` branch.)

## Status

| Step | What | State |
|---|---|---|
| 1 | Base system: AMD GPU + ROCm, unified memory, GNOME desktop | Ubuntu port written, needs a VM test |
| 1b | Colour schemes (`vfx-theme`) for GTK, GNOME Shell, terminal; icons; VFX file types | tested on Ubuntu 24.04 GNOME settings; needs a look on a real desktop |
| 2 | rez + VFX Reference Platform libraries + themed usdview | built and tested on Arch; same recipes on Ubuntu |
| 3 | VFX apps (Houdini, Nuke, Maya, Blender, Katana, Resolve) | planned |
| 4 | Local LLM assistant (llama.cpp + agent) | planned |
| 5 | Multi-user, docs, ISO | later |

## Install

Start from **Ubuntu Desktop 26.04 LTS** (24.04 also works, see below), with
your user logged in to the normal GNOME session. Before you begin, set the
BIOS UMA/VRAM size to its **minimum**, because the driver maps GPU memory
dynamically (see `VFX_GPU_MEM_GIB`). Then, in a terminal on the desktop:

```sh
sudo apt install git
git clone https://github.com/jempamartensson/dash-punk-slash.git ~/vfx-linux
cd ~/vfx-linux
./install.sh --dry-run   # see what it would do
./install.sh             # do it
```

Log out and back in (or reboot), so the shell extensions, groups and GPU
memory limit take effect, and then:

```sh
vfx-theme set slate      # applies the shell theme now that User Themes is on
vfx-gpu-check
vfx-rez-build            # build the VFX libraries (an hour or two)
```

Run a single part with `./install.sh gpu` or `./install.sh desktop theme`. Every
module can be re-run safely.

**Ubuntu 24.04:** its own ROCm is 5.7, which doesn't know Strix Halo, so the
gpu module adds AMD's ROCm repository (`VFX_ROCM_VERSION`) instead. Install
the HWE kernel first (`sudo apt install linux-generic-hwe-24.04`) for a
recent enough kernel.

## Modules

- **preflight** checks for Ubuntu, a 6.15+ kernel, the AMD GPU and visible RAM, then updates the system.
- **base** installs CLI tools.
- **gpu** installs Mesa tools and ROCm (from the Ubuntu archive on 26.04), adds you to the `render`/`video` groups, raises the GPU's share of system RAM (TTM/GTT limit) to `VFX_GPU_MEM_GIB` and installs `vfx-gpu-check`.
- **desktop** calms GNOME down: no animations or hot corner, square window buttons on the right, Nimbus Sans and Terminus fonts, a small auto-hiding dock at the bottom, and the User Themes and Tiling Assistant extensions. It adds Super+Enter for a terminal and Super+Shift+T to cycle colour schemes.
- **theme** installs `vfx-theme`, applies a colour scheme, links the
  `dash-punk` icon theme into `~/.local/share/icons`, and registers file types
  for `.usd .usda .usdc .usdz .vdb`.
- **rez** installs rez 3.5 into `/opt/rez`, the system libraries the VFX stack
  needs, and `vfx-rez-build`. It also creates the shared package repo
  `/opt/vfx/rez/packages`.

## Colour schemes

Four schemes live in `themes/*.toml`: **slate** (default), **teal**, **granite**
(dark) and **lavender**. Each one is a small set of named colours, modelled on
IRIX's scheme roles (basic background, text field, select fill, active window).

```sh
vfx-theme list          # * marks the current scheme
vfx-theme set granite   # apply one
vfx-theme next          # cycle (Super+Shift+T)
```

`vfx-theme` renders every file in `templates/` into `~/.config/vfx-theme/`
and applies it to GNOME:

- **GTK 3 apps:** the `DashPunk` theme in `~/.local/share/themes`, which is
  Adwaita with the scheme's colours and square, bevelled controls on top.
- **GTK 4 / libadwaita apps:** `~/.config/gtk-4.0/gtk.css`, which recolours
  them and squares their controls. libadwaita has no real theme support, so
  this is as far as it goes.
- **GNOME Shell:** the `DashPunk` shell theme, loaded by the User Themes
  extension. It's Ubuntu's own shell stylesheet with `gnome-shell.css`
  appended: the top bar, menus, quick settings, notifications, dock, the
  overview and the snap preview take the scheme's colours.
- **Terminal:** a Ptyxis palette on 26.04, or the GNOME Terminal profile colours on 24.04.
- **Desktop:** the desk colour as a plain background, the `dash-punk` icon
  theme, and light or dark mode.
- **Qt:** `qt.qss` and `usdview.qss` for usdview and other PySide tools.

The scheme switches live. Apps that were already open pick up GTK 3 changes
straight away, while GTK 4 apps and terminals need reopening.

To add a scheme, copy a `.toml`, change the colours and run `vfx-theme set <name>`.

## Icons

`icons/dash-punk` is an isometric icon theme generated by
`tools/make-icons.py`. Every icon uses the same 2:1 projection, with black
outlines, three-tone shading and a base with a drop shadow. It covers USD,
USDZ, OpenVDB, OpenEXR, rez packages, the terminal, the assistant and
folders. Edit the drawing code and re-run `tools/make-icons.py` to regenerate.
`tools/make-icons.py --preview sheet.html` also writes a contact sheet that
shows the selected (yellow) and drop-target (blue) states.

The design study behind all this is `design/look-book.html`.

## VFX libraries (rez)

The libraries are built from source as rez packages, pinned to the
[VFX Reference Platform](https://vfxplatform.com) CY2026:

| Package | Version | | Package | Version |
|---|---|---|---|---|
| python | 3.13.18 | | ocio | 2.5.2 |
| PySide6 (Qt 6.8) | 6.8.3 (rez-pip) | | oiio | 3.1.19.0 |
| numpy | 2.3.x (rez-pip) | | ptex | 2.4.3 |
| tbb (oneTBB) | 2022.3.0 | | alembic | 1.8.12 |
| imath | 3.2.3 | | materialx | 1.39.5 |
| openexr | 3.4.18 | | opensubdiv | 3.7.0 |
| openvdb | 13.2.0 | | usd | 26.11.1 |

```sh
vfx-rez-build --list            # build order and what's installed
vfx-rez-build                   # build everything missing (about an hour)
rez env usd -- usdview shot.usda
```

Each recipe is `rez/packages/<name>/package.py` plus a `build.sh` that
downloads the pinned release and builds it with CMake/Ninja. Source
tarballs are cached in `~/.cache/vfx-src` and checked against
`rez/checksums.txt`. Your own packages go in `~/packages`, which rez
searches first.

**usdview** follows the colour scheme. The USD recipe patches usdview to read
`$VFX_USDVIEW_QSS`, and `vfx-theme` writes that stylesheet
(`~/.config/vfx-theme/usdview.qss`) for every scheme. usdview sets its prim
tree and attribute colours in code, so `rez/packages/usd/patch_usdview.py`
also makes it read `~/.config/vfx-theme/usdview-colors.ini`. Run
`vfx-theme set <scheme>` once after installing to write both files.

The usd package runs usdview through XWayland (`QT_QPA_PLATFORM=xcb`,
`PYOPENGL_PLATFORM=glx`), because PySide6 can't create a GL context on
native Wayland. In a VM it also sets `LIBGL_ALWAYS_SOFTWARE=1`, since Hydra
Storm needs OpenGL 4.5 and virtual GPUs only offer 4.3.

## Settings

Copy `config.example.sh` to `config.sh` and edit it. Your copy isn't
committed to git.

## Keys

GNOME's own keys all work (Super for the overview, Super+arrows to snap,
Super+PageUp/PageDown for workspaces). The installer adds:

| Key | Action |
|---|---|
| Super+Enter | terminal |
| Super+Shift+T | next colour scheme |

In a VM, your host desktop may take the Super key. Click into the VM window
first, or use the viewer's Send Key menu.

## Known open questions

- Does Ubuntu's ROCm 7.1 include gfx1151 kernels for rocBLAS and hipBLASLt?
  `vfx-gpu-check` reports this.
- Ptyxis user palettes: the palette file and the `palette-id` key are
  written as Ptyxis 47+ documents them, but haven't been checked on a real
  26.04 desktop yet.
