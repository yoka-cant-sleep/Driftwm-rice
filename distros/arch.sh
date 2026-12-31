#!/usr/bin/env bash
# Arch Linux & derivatives (EndeavourOS, CachyOS, Manjaro, Garuda) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Updating pacman database and installing core desktop packages..."
  sudo pacman -Syu --needed --noconfirm \
    base-devel git curl wget jq bc imagemagick \
    kitty fish cava waybar rofi fuzzel swaync hyprlock vlc obs-studio mpvpaper ffmpeg wf-recorder \
    grim slurp wl-clipboard cliphist playerctl brightnessctl \
    pavucontrol pipewire pipewire-pulse wireplumber \
    networkmanager network-manager-applet blueman bluez bluez-utils \
    polkit-gnome thunar nwg-look libnotify \
    fastfetch starship eza bat zoxide fzf ripgrep fd btop neovim \
    ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji \
    papirus-icon-theme adw-gtk-theme \
    xwayland-satellite seatd libdisplay-info libinput libxkbcommon \
    qt6-base qt6-declarative qt6-svg qt6-multimedia qt6-wayland qt6-5compat

  # Ensure an AUR helper (paru or yay) is available for driftwm, quickshell, matugen, awww, swaylock-effects, bibata
  local aur=""
  if command -v paru >/dev/null 2>&1; then
    aur="paru"
  elif command -v yay >/dev/null 2>&1; then
    aur="yay"
  else
    log "Installing yay-bin AUR helper..."
    local tmp="/tmp/yay-bin-$$"
    git clone https://aur.archlinux.org/yay-bin.git "$tmp"
    (cd "$tmp" && makepkg -si --noconfirm)
    rm -rf "$tmp"
    aur="yay"
  fi

  log "Installing AUR rice packages with $aur (driftwm, quickshell, matugen, awww/swww, swaylock-effects, bibata, spotify, spicetify)..."
  "$aur" -S --needed --noconfirm \
    driftwm quickshell matugen-bin swww swaylock-effects bibata-cursor-theme spotify spicetify-cli || {
      warn "Some AUR packages failed — falling back to source builds where needed..."
      build_driftwm_from_source
      build_matugen_cargo
      build_awww_cargo
      install_spicetify_cli
    }

  if [ "$with_gaming" = "true" ]; then
    log "Installing gaming stack (Steam, Discord, Prism Launcher, Flatpak, GameMode, MangoHud)..."
    sudo pacman -S --needed --noconfirm steam discord flatpak gamemode mangohud gamescope || true
    "$aur" -S --needed --noconfirm prismlauncher || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
  fi

  sudo systemctl enable --now NetworkManager bluetooth 2>/dev/null || true
}
