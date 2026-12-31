#!/usr/bin/env bash
# Void Linux (xbps + runit) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Syncing XBPS and installing core Void Linux packages..."
  sudo xbps-install -Syu
  sudo xbps-install -y \
    base-devel pkg-config git curl wget jq bc ImageMagick cmake ninja \
    kitty fish-shell cava Waybar rofi fuzzel SwayNotificationCenter swaylock vlc obs ffmpeg wf-recorder \
    grim slurp wl-clipboard cliphist playerctl brightnessctl \
    pavucontrol pipewire wireplumber NetworkManager network-manager-applet \
    blueman bluez polkit-gnome Thunar libnotify \
    fastfetch starship eza bat zoxide fzf ripgrep fd btop neovim \
    nerd-fonts-ttf noto-fonts-ttf noto-fonts-emoji papirus-icon-theme \
    seatd-devel libinput-devel libdisplay-info-devel libxkbcommon-devel \
    wayland-devel wayland-protocols MesaLib-devel libdrm-devel eudev-libudev-devel \
    qt6-base-devel qt6-declarative-devel qt6-svg-devel qt6-multimedia-devel \
    qt6-wayland-devel qt6-5compat-devel

  # Compile DriftWM, Matugen, awww, and Quickshell from source on Void
  build_driftwm_from_source
  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing gaming & media stack on Void (Flatpak + Steam + Discord + Prism + Spotify)..."
    sudo xbps-install -y void-repo-nonfree void-repo-multilib void-repo-multilib-nonfree || true
    sudo xbps-install -Sy flatpak steam gamemode MangoHud gamescope || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi

  warn "Void Linux uses runit — make sure dbus, seatd, NetworkManager, and bluetoothd services are linked in /var/service/."
}
