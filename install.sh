#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$DOTFILES_DIR/distros/common.sh"

DISTRO=""
INSTALL_PACKAGES="true"
INSTALL_GAMING="false"
FETCH_WALLS="false"
FETCH_ANIME="false"
LINK_MODE="symlink"
DRY_RUN="false"

usage() {
  cat <<EOF
DriftWM Dynamic Material You Dotfiles — Universal Multi-Distro Installer

Usage: ./install.sh [OPTIONS]

Options:
  --distro <name>     Override OS detection: nixos, arch, void, gentoo, alpine, fedora, debian, opensuse
  --no-packages       Skip package installation (only install dotfiles & scripts — works on any distro)
  --copy              Copy config files instead of symlinking
  --with-gaming       Also install Steam, Discord, Prism Launcher (Minecraft), Flatpak & GameMode
  --with-wallpapers   Download 20 real 4K Northern Lights & Mountain wallpapers
  --with-anime        Also download Wallhaven Rem/Ram/Re:Zero anime wallpapers
  --dry-run           Show detected distro and actions without making changes
  -h, --help          Show this help message
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --distro)         DISTRO="${2:-}"; shift 2 ;;
    --no-packages)    INSTALL_PACKAGES="false"; shift ;;
    --copy)           LINK_MODE="copy"; shift ;;
    --with-gaming)    INSTALL_GAMING="true"; shift ;;
    --with-wallpapers) FETCH_WALLS="true"; shift ;;
    --with-anime)     FETCH_WALLS="true"; FETCH_ANIME="true"; shift ;;
    --dry-run)        DRY_RUN="true"; shift ;;
    -h|--help)        usage; exit 0 ;;
    *)                die "Unknown option: $1 (use --help)" ;;
  esac
done

detect_distro() {
  if [ -n "$DISTRO" ]; then
    echo "$DISTRO"
    return
  fi
  if [ -f /etc/NIXOS ]; then
    echo "nixos"
    return
  fi
  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    local id_l="${ID,,}"
    local like_l="${ID_LIKE,,}"
    case "$id_l" in
      nixos) echo "nixos"; return ;;
      arch|endeavouros|cachyos|manjaro|garuda|artix|arcolinux) echo "arch"; return ;;
      void) echo "void"; return ;;
      gentoo|funtoo|calculate) echo "gentoo"; return ;;
      alpine|postmarketos) echo "alpine"; return ;;
      fedora|nobara|ultramarine) echo "fedora"; return ;;
      debian|ubuntu|pop|linuxmint|elementary|zorin|kali|mx) echo "debian"; return ;;
      opensuse*|suse*) echo "opensuse"; return ;;
    esac
    case "$like_l" in
      *arch*) echo "arch"; return ;;
      *fedora*|*rhel*) echo "fedora"; return ;;
      *debian*|*ubuntu*) echo "debian"; return ;;
      *suse*) echo "opensuse"; return ;;
      *gentoo*) echo "gentoo"; return ;;
    esac
  fi
  echo "generic"
}

TARGET_DISTRO="$(detect_distro)"

log "Detected distro family: $TARGET_DISTRO"
log "Dotfiles directory:     $DOTFILES_DIR"
log "Install mode:           $LINK_MODE (packages=$INSTALL_PACKAGES, gaming=$INSTALL_GAMING)"

if [ "$DRY_RUN" = "true" ]; then
  log "[dry-run] Would run distro module: distros/${TARGET_DISTRO}.sh"
  log "[dry-run] Would link/copy configs from $DOTFILES_DIR/config -> ~/.config and $DOTFILES_DIR/bin -> ~/.local/bin"
  [ "$FETCH_WALLS" = "true" ] && log "[dry-run] Would fetch wallpapers (anime=$FETCH_ANIME)"
  exit 0
fi

# 1. Install system packages (unless --no-packages)
if [ "$INSTALL_PACKAGES" = "true" ]; then
  if [ -f "$DOTFILES_DIR/distros/${TARGET_DISTRO}.sh" ]; then
    log "Running package installer for $TARGET_DISTRO..."
    # shellcheck disable=SC1090
    source "$DOTFILES_DIR/distros/${TARGET_DISTRO}.sh"
    install_distro_packages "$INSTALL_GAMING"
  else
    warn "No dedicated package module for '$TARGET_DISTRO'."
    warn "Install Wayland deps manually or build driftwm from source, then re-run with --no-packages."
  fi
fi

# 2. Deploy dotfiles (~/.config and ~/.local/bin)
deploy_dotfiles "$DOTFILES_DIR" "$LINK_MODE"

# 3. Match Waybar top-left launcher icon to distro (when copying or writing local override)
apply_distro_launcher_icon "$TARGET_DISTRO"

# 4. Optional wallpapers download
if [ "$FETCH_WALLS" = "true" ]; then
  if [ "$FETCH_ANIME" = "true" ]; then
    "$DOTFILES_DIR/wallpapers/fetch-wallpapers.sh" --all
  else
    "$DOTFILES_DIR/wallpapers/fetch-wallpapers.sh"
  fi
fi

# 5. Initialize dynamic Material You theme if wallpapers exist
if [ -x "$HOME/.local/bin/set-wallpaper" ] && [ -d "$HOME/Pictures/Wallpapers" ] && \
   [ -n "$(find "$HOME/Pictures/Wallpapers" -maxdepth 2 -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.webp' \) | head -n1)" ]; then
  log "Generating initial dynamic Material You color scheme..."
  "$HOME/.local/bin/set-wallpaper" --init-only || true
fi

# 5b. Patch Spotify with Spicetify (DriftWM dynamic theme + Adblockify) if installed
if [ -x "$HOME/.local/bin/spicetify-setup" ] && command -v spicetify >/dev/null 2>&1; then
  log "Patching Spotify with Spicetify (DriftWM theme + Adblockify)..."
  "$HOME/.local/bin/spicetify-setup" || true
fi

# 6. Offer Fish as default shell on non-NixOS systems
if [ "$TARGET_DISTRO" != "nixos" ] && command -v fish >/dev/null 2>&1; then
  FISH_BIN="$(command -v fish)"
  if [ "${SHELL:-}" != "$FISH_BIN" ]; then
    log "Tip: Set Fish as your default shell with:  chsh -s $FISH_BIN"
  fi
fi

echo ""
success "Dotfiles installation complete!"
echo "  • Select 'driftwm' at your display manager (or run 'driftwm-session' from a TTY)."
echo "  • Press Super+D for Rofi, Super+Enter for Kitty (Fish + Fastfetch), Super+Shift+W for Wallpapers."
echo "  • Run '$DOTFILES_DIR/wallpapers/fetch-wallpapers.sh' anytime to pull 4K Northern Lights & Mountains."
