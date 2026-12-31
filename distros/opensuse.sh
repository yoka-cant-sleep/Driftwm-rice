#!/usr/bin/env bash
# openSUSE Tumbleweed / Slowroll installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Installing core packages on openSUSE via zypper..."
  sudo zypper --non-interactive refresh
  sudo zypper --non-interactive install --no-recommends \
    gcc gcc-c++ make cmake ninja pkg-config git curl wget jq bc ImageMagick \
    kitty fish cava waybar rofi-wayland fuzzel SwayNotificationCenter hyprlock swaylock vlc obs-studio ffmpeg wf-recorder \
    grim slurp wl-clipboard cliphist playerctl brightnessctl \
    pavucontrol pipewire wireplumber NetworkManager blueman bluez \
    polkit-gnome thunar libnotify-tools \
    fastfetch starship eza bat zoxide fzf ripgrep fd btop neovim \
    jetbrains-mono-fonts google-noto-sans-fonts google-noto-coloremoji-fonts \
    papirus-icon-theme adw-gtk3 \
    libseat-devel libinput-devel libdisplay-info-devel libxkbcommon-devel \
    wayland-devel wayland-protocols-devel Mesa-libGLESv2-devel libgbm-devel libudev-devel \
    qt6-base-devel qt6-declarative-devel qt6-svg-devel qt6-multimedia-devel \
    qt6-wayland-devel qt6-qt5compat-devel || true

  build_driftwm_from_source
  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing gaming & media stack on openSUSE (Steam, Flatpak, Discord, Prism, Spotify, GameMode)..."
    sudo zypper --non-interactive install flatpak steam gamemode mangohud gamescope || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi
}
