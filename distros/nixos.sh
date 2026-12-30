#!/usr/bin/env bash
# NixOS installer module

install_distro_packages() {
  local with_gaming="${1:-false}"
  local dot_dir="${DOTFILES_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

  log "NixOS detected!"
  if [ ! -d "$HOME/Projects/driftwm/.git" ]; then
    mkdir -p "$HOME/Projects"
    log "Cloning DriftWM source for NixOS build..."
    if command -v git >/dev/null 2>&1; then
      git clone https://github.com/malbiruk/driftwm.git "$HOME/Projects/driftwm"
    else
      nix-shell -p git --run "git clone https://github.com/malbiruk/driftwm.git $HOME/Projects/driftwm"
    fi
  fi

  warn "NixOS system configuration is located in: $dot_dir/nixos/"
  warn "Review username/hostname/GPU settings in $dot_dir/nixos/configuration.nix and modules/ before switching."
  log "To apply the full NixOS config (DriftWM, NVIDIA, Gaming, GRUB, SDDM, Fish, Cava, Waybar, Quickshell):"
  echo "    cd $dot_dir/nixos && ./apply.sh"
  if [ "$with_gaming" = "true" ]; then
    log "Gaming module (Steam, Discord, Prism Launcher, GameMode, MangoHud, Gamescope) is enabled by default in nixos/modules/gaming.nix."
  fi
}
