#!/usr/bin/env bash
# Gentoo Linux (Portage + GURU overlay) installer module

install_distro_packages() {
  local with_gaming="${1:-false}"

  log "Installing core packages on Gentoo via emerge..."
  warn "Ensure Wayland / PipeWire / PulseAudio USE flags are enabled in /etc/portage/make.conf."

  sudo emerge --ask=n --noreplace \
    dev-vcs/git net-misc/curl net-misc/wget app-misc/jq sys-devel/bc media-gfx/imagemagick \
    x11-terms/kitty app-shells/fish media-sound/cava gui-apps/waybar gui-apps/rofi-wayland \
    gui-apps/fuzzel gui-apps/hyprlock gui-apps/swaylock media-video/vlc media-video/obs-studio media-video/ffmpeg gui-apps/wf-recorder gui-apps/grim gui-apps/slurp gui-apps/wl-clipboard \
    media-sound/playerctl app-misc/brightnessctl media-sound/pavucontrol \
    media-video/pipewire media-video/wireplumber net-misc/networkmanager \
    net-wireless/blueman xfce-base/thunar x11-libs/libnotify gnome-extra/polkit-gnome \
    app-misc/fastfetch app-shells/starship sys-apps/eza sys-apps/bat app-shells/zoxide \
    app-shells/fzf sys-apps/ripgrep sys-apps/fd sys-process/btop app-editors/neovim \
    media-fonts/jetbrains-mono media-fonts/noto media-fonts/noto-emoji \
    x11-themes/papirus-icon-theme \
    sys-auth/seatd dev-libs/libinput media-libs/libdisplay-info x11-libs/libxkbcommon \
    dev-libs/wayland dev-libs/wayland-protocols \
    dev-qt/qtbase dev-qt/qtdeclarative dev-qt/qtsvg dev-qt/qtmultimedia dev-qt/qtwayland dev-qt/qt5compat || true

  # Optional GURU packages (SwayNC, cliphist, quickshell, matugen, swww) — fall back to source builds
  if command -v eselect >/dev/null 2>&1 && eselect repository list -i 2>/dev/null | grep -q guru; then
    log "GURU overlay detected — attempting to emerge gui-apps/swaync, cliphist, swww..."
    sudo emerge --ask=n --noreplace gui-apps/swaync app-misc/cliphist gui-apps/swww || true
  else
    warn "Tip: Enable the GURU overlay ('sudo eselect repository enable guru && sudo emaint sync -r guru') for SwayNC, Quickshell, and swww."
  fi

  build_driftwm_from_source
  build_matugen_cargo
  build_awww_cargo
  build_quickshell_from_source
  install_spicetify_cli

  if [ "$with_gaming" = "true" ]; then
    log "Installing Flatpak + Steam/Discord/Prism/Spotify on Gentoo..."
    sudo emerge --ask=n --noreplace sys-apps/flatpak games-util/gamemode || true
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
    flatpak install -y flathub com.valvesoftware.Steam com.discordapp.Discord org.prismlauncher.PrismLauncher com.spotify.Client || true
  fi
}
