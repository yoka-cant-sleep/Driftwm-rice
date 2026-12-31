#!/usr/bin/env bash
# Debian / Ubuntu & derivatives (Pop!_OS, Mint, Zorin, Kali) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Updating apt and installing core desktop + build dependencies..."
  sudo apt-get update
  sudo apt-get install -y \
    build-essential cmake ninja-build pkg-config git curl wget jq bc imagemagick \
    kitty fish cava waybar rofi fuzzel sway-notification-center swaylock vlc obs-studio ffmpeg wf-recorder \
    grim slurp wl-clipboard playerctl brightnessctl \
    pavucontrol pipewire wireplumber network-manager network-manager-gnome \
    blueman bluez policykit-1-gnome thunar libnotify-bin \
    fastfetch bat zoxide fzf ripgrep fd-find btop neovim \
    fonts-noto fonts-noto-color-emoji fonts-jetbrains-mono papirus-icon-theme \
    libseat-dev libdisplay-info-dev libinput-dev libudev-dev libgbm-dev \
    libxkbcommon-dev libwayland-dev wayland-protocols \
    qt6-base-dev qt6-declarative-dev libqt6svg6-dev qt6-multimedia-dev \
    qt6-wayland-dev libqt6core5compat6-dev || true

  # Starship prompt if not in apt
  if ! command -v starship >/dev/null 2>&1; then
    curl -sS https://starship.rs/install.sh | sh -s -- -y || true
  fi

  build_driftwm_from_source
  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing gaming & media stack on Debian/Ubuntu (Flatpak + Steam + Discord + Prism + Spotify + GameMode)..."
    sudo apt-get install -y flatpak gamemode mangohud || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.valvesoftware.Steam com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi
}
