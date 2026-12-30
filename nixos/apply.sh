#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Backing up existing /etc/nixos/configuration.nix (if present)..."
if [ -f /etc/nixos/configuration.nix ] && [ ! -f /etc/nixos/configuration.nix.pre-rice.bak ]; then
  sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.pre-rice.bak
fi

echo "==> Syncing modular NixOS configuration to /etc/nixos/..."
sudo mkdir -p /etc/nixos/modules /etc/nixos/assets
sudo cp "$SCRIPT_DIR/configuration.nix" /etc/nixos/configuration.nix
sudo cp "$SCRIPT_DIR/modules/"*.nix /etc/nixos/modules/
sudo cp "$SCRIPT_DIR/assets/"* /etc/nixos/assets/

echo "==> Switching NixOS configuration (and installing GRUB bootloader)..."
if command -v git >/dev/null 2>&1; then
  sudo nixos-rebuild switch --install-bootloader
else
  sudo nix-shell -p git --run "nixos-rebuild switch --install-bootloader"
fi

echo "==> Configuring Flathub remote for Flatpak..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true

echo "==> Applying initial dynamic wallpaper color scheme..."
if [ -x "$HOME/.local/bin/set-wallpaper" ]; then
  "$HOME/.local/bin/set-wallpaper" --init-only || true
fi

echo "==> Configuring Spotify & Spicetify (DriftWM theme + Adblockify)..."
if [ -x "$HOME/.local/bin/spicetify-setup" ] && command -v spicetify >/dev/null 2>&1; then
  "$HOME/.local/bin/spicetify-setup" || true
fi

echo ""
echo "Done! Reboot (recommended for the NVIDIA RTX 3060 driver) and select 'driftwm' at the SDDM login screen."
