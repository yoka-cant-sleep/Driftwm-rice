#!/usr/bin/env bash
# Fedora & derivatives (Nobara, Ultramarine) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Installing core desktop packages on Fedora via dnf..."
  sudo dnf install -y \
    gcc gcc-c++ make cmake ninja-build pkg-config git curl wget jq bc ImageMagick \
    kitty fish cava waybar rofi-wayland fuzzel SwayNotificationCenter hyprlock swaylock-effects vlc obs-studio ffmpeg wf-recorder \
    grim slurp wl-clipboard cliphist playerctl brightnessctl \
    pavucontrol pipewire wireplumber NetworkManager network-manager-applet \
    blueman bluez polkit-gnome thunar libnotify \
    fastfetch starship eza bat zoxide fzf ripgrep fd-find btop neovim \
    google-noto-sans-fonts google-noto-emoji-fonts jetbrains-mono-fonts \
    papirus-icon-theme adw-gtk3-theme \
    libseat-devel libinput-devel libdisplay-info-devel libxkbcommon-devel \
    wayland-devel wayland-protocols-devel mesa-libgbm-devel systemd-devel \
    qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtsvg-devel \
    qt6-qtmultimedia-devel qt6-qtwayland-devel qt6-qt5compat-devel || true

  # Install DriftWM from Terra repo if available, else build from source
  if ! command -v driftwm >/dev/null 2>&1; then
    log "Trying Terra repository for driftwm (falls back to source build)..."
    sudo dnf install -y --nogpgcheck \
      --repofrompath "terra,https://repos.fyralabs.com/terra\$releasever" \
      terra-release terra-gpg-keys driftwm || build_driftwm_from_source
  fi

  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing gaming & media stack on Fedora (Flatpak + Steam + Discord + Prism + Spotify + GameMode)..."
    sudo dnf install -y flatpak gamemode mangohud gamescope || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.valvesoftware.Steam com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi
}
