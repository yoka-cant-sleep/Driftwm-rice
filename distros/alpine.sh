#!/usr/bin/env bash
# Alpine Linux (apk + OpenRC / musl) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Updating Alpine APK repositories and installing core Wayland + build packages..."
  warn "Make sure the 'community' (and 'testing' for extra Wayland tools) repositories are enabled in /etc/apk/repositories."

  sudo apk update
  sudo apk add \
    build-base clang cmake ninja pkgconf git curl wget jq bc imagemagick bash \
    kitty fish cava waybar rofi fuzzel hyprlock swaylock vlc obs-studio ffmpeg wf-recorder grim slurp wl-clipboard \
    playerctl brightnessctl pavucontrol pipewire wireplumber \
    networkmanager networkmanager-cli network-manager-applet blueman bluez \
    polkit-gnome thunar libnotify \
    fastfetch starship eza bat zoxide fzf ripgrep fd btop neovim \
    font-jetbrains-mono-nerd font-noto font-noto-emoji papirus-icon-theme \
    seatd seatd-dev libinput-dev libdisplay-info-dev libxkbcommon-dev \
    wayland-dev wayland-protocols mesa-dev libdrm-dev eudev-dev \
    qt6-qtbase-dev qt6-qtdeclarative-dev qt6-qtsvg-dev qt6-qtmultimedia-dev \
    qt6-qtwayland-dev qt6-qt5compat-dev || true

  # Optional community/testing packages (may not exist on every Alpine branch)
  sudo apk add swaync cliphist awww swww quickshell matugen 2>/dev/null || true

  # Build DriftWM, Matugen, awww, and Quickshell from source if not installed via apk
  build_driftwm_from_source
  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing Flatpak + Steam/Discord/Prism/Spotify on Alpine..."
    sudo apk add flatpak || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.valvesoftware.Steam com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi

  # Enable OpenRC services where present
  if command -v rc-update >/dev/null 2>&1; then
    sudo rc-update add seatd default 2>/dev/null || true
    sudo rc-update add dbus default 2>/dev/null || true
    sudo rc-update add networkmanager default 2>/dev/null || true
    sudo rc-update add bluetooth default 2>/dev/null || true
  fi
  warn "Alpine Linux uses seatd + OpenRC — ensure your user is in the 'seat', 'video', and 'input' groups (sudo addgroup $USER seat)."
}
