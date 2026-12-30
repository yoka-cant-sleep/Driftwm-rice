# DriftWM Rice

A cohesive, wallpaper-driven **Wayland** desktop rice built around **[DriftWM](https://github.com/malbiruk/driftwm)** (infinite-canvas Wayland compositor), **Waybar**, **Quickshell**, **Matugen**, **awww/swww**, **Rofi**, **Kitty**, **Fish + Fastfetch**, and **Cava** — with automated multi-distro support across **NixOS, Arch, Void, Gentoo, Alpine, Fedora, Debian/Ubuntu, and openSUSE**.

---

## Live 1080p 60 FPS Demo Video

> Click below to watch/download the full 3-minute 1080p 60 FPS showcase (Minecraft, Discord, infinite 2D canvas zooming/panning, Quickshell widgets & live wallpaper/theme switching):

[![Watch DriftWM Rice 1080p 60 FPS Demo](screenshots/demo-preview.png)](https://github.com/yoka-cant-sleep/Driftwm-rice/releases/download/demo/DriftWM-Rice-1080p60-Demo.mp4)

---

## Screenshots

### Clean Desktop
![DriftWM Rice Desktop Hero](screenshots/hero.png)

### Daily Use & Cluttered Infinite Canvas
| Active Daily Workspace (`nvim` + `btop` + notifications) | Zoomed-Out Infinite Canvas (`nvim` + `btop` + `thunar` + `fastfetch`) |
| :---: | :---: |
| ![Daily Use](screenshots/daily-use.png) | ![Cluttered Infinite Canvas Overview](screenshots/canvas-overview.png) |

### Dynamic Material You Themes Across Wallpapers
Every color across Waybar, Quickshell, DriftWM borders, Kitty, Rofi, SwayNC, Cava, and GTK adapts automatically when switching wallpapers:

| Magenta G5 Aurora + Quickshell Dashboard | Rem Sunlit Meadow + Dynamic Rofi |
| :---: | :---: |
| ![Magenta Aurora Theme](screenshots/theme-magenta-aurora.png) | ![Rem Anime Theme](screenshots/theme-rem-anime.png) |

| Dolomites Peaks + Quickshell Network Dropdown | Sunlit Botanical + Multi-Display Wallpaper Picker |
| :---: | :---: |
| ![Dolomites Network Theme](screenshots/theme-dolomites-network.png) | ![Wallpaper Picker](screenshots/wallpaper-picker.png) |

### Quickshell Widgets & Launcher
| Quickshell PipeWire Sound Dropdown | Quickshell Dashboard (Clock, Media, Vitals) | Dynamic Rofi Launcher |
| :---: | :---: | :---: |
| ![Sound Dropdown](screenshots/sound-dropdown.png) | ![Dashboard](screenshots/dashboard.png) | ![Rofi Launcher](screenshots/rofi.png) |

---

## Highlights

* **Dynamic Material You Theming (`matugen`)**: Picking any static **or live video** wallpaper smoothly updates the backdrop (`awww`/`swww` + `mpvpaper` with `ffmpeg` frame extraction) and live-recolors **Waybar**, **Quickshell**, **DriftWM** borders/titlebars, **Kitty**, **Rofi**, **Fuzzel**, **SwayNC**, **Hyprlock**, **Swaylock**, **Cava**, and **GTK 3/4**.
* **Custom Quickshell Widgets (`~/.config/quickshell`)**:
  * **Sound Dropdown** (PipeWire master & mic sliders, output device switcher, per-app volume streams)
  * **Network Dropdown** (Ethernet status, Wi-Fi toggle/rescan/connect with inline password input, Bluetooth shortcut)
  * **Multi-Display Wallpaper & Theme Picker** (set static or **live looping video wallpapers** per display or across all displays, optional *Sync Theme / Wallpaper Only* toggle, category tabs: `All`, `Live`, `Anime`, `Aurora`, `Mountains`, `Space`, `Cyber`)
  * **Dashboard** (Clock, MPRIS media player controls, live CPU / RAM / GPU temperature)
  * **Power Menu & Volume OSD** (works on `systemd`, `runit`, `OpenRC`, and `elogind`)
* **Gaming-Friendly Keybindings**: All window/mouse controls live on **Super** so `Alt` and `Alt + Mouse` stay 100% free in games; blur is automatically disabled on Steam & Minecraft windows.
* **Shell & Visuals**: **Fish** default shell with full-size **Fastfetch** greeting, **Starship** prompt, `eza`/`bat`/`zoxide`, and dynamic-gradient **Cava** visualizer.
* **Modular NixOS Pack (`nixos/`)**: Includes NVIDIA open kernel modules, Steam + GameMode + MangoHud + Prism Launcher + Discord + Flatpak, **Catppuccin Mocha GRUB** (with `os-prober`), and frosted-glass **SDDM Astronaut** theme.

---

## Supported Distros

| Distro Family | Package Manager | Support |
| :--- | :--- | :--- |
| **NixOS** | Modular NixOS config (`nixos/`) | Full system + DriftWM compiled from source |
| **Arch / CachyOS / EndeavourOS / Manjaro** | `pacman` + `paru`/`yay` (AUR) | Full automated install |
| **Void Linux** | `xbps-install` + source builds | Full install (`runit`/`elogind` ready) |
| **Gentoo Linux** | `emerge` + GURU / source builds | Full install (`systemd` & `OpenRC` ready) |
| **Alpine Linux** | `apk` + source builds | Full install (`seatd` & `OpenRC` ready) |
| **Fedora / Nobara** | `dnf` + Terra / source builds | Full automated install |
| **Debian / Ubuntu / Pop!_OS / Mint** | `apt` + source builds | Full automated install |
| **openSUSE Tumbleweed** | `zypper` + source builds | Full automated install |
| **Any Other Linux** | `./install.sh --no-packages` | Deploys all dotfiles & scripts safely |

---

## Quick Start

```bash
git clone https://github.com/yoka-cant-sleep/Driftwm-rice.git ~/Projects/Driftwm-rice
cd ~/Projects/Driftwm-rice

# Auto-detect distro, install packages, and symlink all dotfiles (existing configs are backed up)
./install.sh

# Include Steam, Discord, Prism Launcher (Minecraft), Flatpak & GameMode + 4K wallpapers:
./install.sh --with-gaming --with-wallpapers

# Also include the Wallhaven Rem/Ram/Re:Zero anime wallpaper pack:
./install.sh --with-gaming --with-anime

# Dotfiles only (skip package manager — safe on any distro):
./install.sh --no-packages

# Preview what the installer will do without making changes:
./install.sh --dry-run
```

### NixOS Users
Review `nixos/configuration.nix` (username, hostname, timezone) and `nixos/modules/nvidia.nix` (remove if using AMD/Intel), then run:
```bash
cd ~/Projects/Driftwm-rice/nixos
./apply.sh
```

### Wallpapers Pack (Standalone)
To keep this repository fast and lightweight, wallpapers are fetched on demand:
```bash
# 20 real 4K Wikimedia Commons Northern Lights & Mountain photos
./wallpapers/fetch-wallpapers.sh

# Curated 16:9 Rem / Ram / Re:Zero & luminous anime wallpapers
./wallpapers/fetch-wallpapers.sh --anime

# Both packs
./wallpapers/fetch-wallpapers.sh --all
```

---

## Keybindings (DriftWM)

| Shortcut | Action |
| :--- | :--- |
| `Super + Enter` | Open **Kitty** (Fish + Fastfetch) |
| `Super + D` | Open **Rofi** app launcher |
| `Super + Q` | Close focused window |
| `Super + W` | Canvas zoom-to-fit overview |
| `Super + Left Drag` | Move window (`+ Shift` for snapped cluster) |
| `Super + Right Drag` | Resize window (`+ Shift` solo) |
| `Super + Middle Click` | Maximize (`+ Shift` fill free space) |
| `Super + Ctrl + Left Drag` | Pan canvas (or `Left Drag` on empty canvas) |
| `Super + Scroll` | Zoom infinite canvas |
| `Super + Tab` | Cycle windows (`Alt` stays free for games!) |
| `Super + Shift + W` | Quickshell **Multi-Display Wallpaper & Theme Picker** |
| `Super + Shift + N` | Cycle next wallpaper + dynamic color theme |
| `Super + ~` | Quickshell **Dashboard** (Clock / Media / CPU / RAM / GPU) |
| `Super + N` | Notification Center (**SwayNC**) |
| `Super + V` | Clipboard history (**cliphist** + **Rofi**) |
| `Super + Shift + S` / `Shift + Print` | Region screenshot → `~/Pictures/Screenshots/` + clipboard |
| `Print` / `Ctrl + Print` | Fullscreen / Window screenshot → `~/Pictures/Screenshots/` + clipboard |
| `Super + E` / `Super + B` | Files (**Thunar**) / Browser (**Firefox**) |
| `Super + L` | Lock screen (**Hyprlock** with blurred wallpaper & dynamic Matugen colors) |
| `Super + Alt + R` | Toggle 1080p 60 FPS desktop-audio screen recording (`wf-recorder` → `~/Videos/DriftWM-Demos/`) |

---

## Structure

```text
Driftwm-rice/
├── install.sh                 # Universal auto-detecting multi-distro installer
├── distros/                   # Per-distro installers (nixos, arch, void, gentoo, alpine, fedora, debian, opensuse)
├── config/                    # ~/.config dotfiles (waybar, quickshell, matugen, kitty, rofi, fish, fastfetch, cava, swaync, ...)
├── bin/                       # ~/.local/bin helper scripts (set-wallpaper with static + live mpvpaper, screenshot)
├── nixos/                     # Modular NixOS configuration (NVIDIA, gaming, DriftWM, GRUB, SDDM)
├── screenshots/               # Showcase screenshots
└── wallpapers/                # Lightweight 4K Nature, Space, Cyberpunk, Anime & Live Video wallpaper fetcher
```

---

## Contact & Support

If you run into any issues, want another distro added, or just want to hang out (I don't check email), hit me up on Discord:

![Discord](https://img.shields.io/badge/Discord-Yoka__cant__sleep-5865F2?style=for-the-badge&logo=discord&logoColor=white) (`Yoka_cant_sleep`)
