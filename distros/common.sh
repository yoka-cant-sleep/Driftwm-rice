#!/usr/bin/env bash
# Shared installer helpers for multi-distro dotfiles

BLUE='\033[1;34m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
NC='\033[0m'

log()     { printf "${BLUE}==>${NC} %s\n" "$*"; }
success() { printf "${GREEN}✔${NC} %s\n" "$*"; }
warn()    { printf "${YELLOW}⚠${NC} %s\n" "$*"; }
die()     { printf "${RED}✖${NC} %s\n" "$*" >&2; exit 1; }

ensure_rust() {
  if ! command -v cargo >/dev/null 2>&1; then
    log "Installing Rust toolchain via rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
    export PATH="$HOME/.cargo/bin:$PATH"
  fi
}

build_driftwm_from_source() {
  if command -v driftwm >/dev/null 2>&1; then
    success "driftwm is already installed ($(command -v driftwm))"
    return
  fi
  ensure_rust
  local src_dir="${DRIFTWM_SRC:-$HOME/Projects/driftwm}"
  mkdir -p "$(dirname "$src_dir")"
  if [ -d "$src_dir/.git" ]; then
    log "Updating DriftWM source in $src_dir..."
    git -C "$src_dir" pull --ff-only || true
  else
    log "Cloning DriftWM from https://github.com/malbiruk/driftwm..."
    git clone https://github.com/malbiruk/driftwm.git "$src_dir"
  fi
  log "Compiling DriftWM from source (this may take a few minutes)..."
  (cd "$src_dir" && make build && sudo make install)
  success "DriftWM compiled and installed!"
}

build_matugen_cargo() {
  if command -v matugen >/dev/null 2>&1; then
    success "matugen is already installed"
    return
  fi
  ensure_rust
  log "Installing matugen via cargo..."
  cargo install matugen --locked
}

build_awww_cargo() {
  if command -v awww >/dev/null 2>&1 || command -v swww >/dev/null 2>&1; then
    success "awww/swww wallpaper daemon is already installed"
    return
  fi
  ensure_rust
  local tmp_dir="/tmp/awww-build-$$"
  log "Building awww (formerly swww) from source..."
  git clone --depth 1 https://codeberg.org/LGFae/awww.git "$tmp_dir" \
    || git clone --depth 1 https://github.com/LGFae/swww.git "$tmp_dir"
  (cd "$tmp_dir" && cargo build --release && \
    sudo install -Dm755 target/release/awww /usr/local/bin/awww 2>/dev/null || sudo install -Dm755 target/release/swww /usr/local/bin/swww; \
    sudo install -Dm755 target/release/awww-daemon /usr/local/bin/awww-daemon 2>/dev/null || sudo install -Dm755 target/release/swww-daemon /usr/local/bin/swww-daemon)
  rm -rf "$tmp_dir"
}

build_quickshell_from_source() {
  if command -v quickshell >/dev/null 2>&1 || command -v qs >/dev/null 2>&1; then
    success "quickshell is already installed"
    return
  fi
  local tmp_dir="/tmp/quickshell-build-$$"
  log "Building Quickshell from source (requires Qt6 + cmake + ninja)..."
  git clone --depth 1 https://github.com/quickshell-mirror/quickshell.git "$tmp_dir"
  if (cd "$tmp_dir" && cmake -GNinja -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_INSTALL_PREFIX=/usr/local && cmake --build build && sudo cmake --install build); then
    success "Quickshell compiled and installed!"
  else
    warn "Quickshell source build failed (missing Qt6 dev headers?). See https://quickshell.org/docs/ for your distro."
  fi
  rm -rf "$tmp_dir"
}

install_spicetify_cli() {
  if command -v spicetify >/dev/null 2>&1; then
    success "spicetify is already installed"
    return
  fi
  log "Installing Spicetify CLI..."
  curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh | sh || \
    warn "Spicetify CLI install failed — you can install it manually from https://spicetify.app"
  export PATH="$HOME/.spicetify:$PATH"
}

deploy_dotfiles() {
  local dot_dir="$1"
  local mode="$2"
  local backup_dir="$HOME/.config-backup-$(date +'%Y%m%d-%H%M%S')"
  local backed_up="false"

  mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"

  link_item() {
    local src="$1"
    local dst="$2"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      if [ "$mode" = "symlink" ] && [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        return
      fi
      mkdir -p "$backup_dir"
      mv "$dst" "$backup_dir/"
      backed_up="true"
    fi
    if [ "$mode" = "copy" ]; then
      cp -r "$src" "$dst"
    else
      ln -s "$src" "$dst"
    fi
  }

  log "Deploying ~/.config dotfiles ($mode)..."
  for item in "$dot_dir/config/"*; do
    local base
    base="$(basename "$item")"
    link_item "$item" "$HOME/.config/$base"
  done

  log "Deploying ~/.local/bin helper scripts..."
  for script in "$dot_dir/bin/"*; do
    local base
    base="$(basename "$script")"
    chmod +x "$script"
    link_item "$script" "$HOME/.local/bin/$base"
  done

  if [ -d "$dot_dir/applications" ]; then
    mkdir -p "$HOME/.local/share/applications"
    log "Deploying ~/.local/share/applications overrides..."
    for app in "$dot_dir/applications/"*.desktop; do
      [ -e "$app" ] || continue
      local base
      base="$(basename "$app")"
      link_item "$app" "$HOME/.local/share/applications/$base"
    done
  fi

  if [ "$backed_up" = "true" ]; then
    warn "Previous configs were safely backed up to: $backup_dir"
  fi
}

apply_distro_launcher_icon() {
  local distro="$1"
  local icon=""
  case "$distro" in
    nixos)    icon="" ;;
    arch)     icon="" ;;
    void)     icon="" ;;
    gentoo)   icon="" ;;
    alpine)   icon="" ;;
    fedora)   icon="" ;;
    debian)   icon="" ;;
    opensuse) icon="" ;;
    *)        icon="󰣇" ;;
  esac

  local wb_cfg="$HOME/.config/waybar/config.jsonc"
  if [ -f "$wb_cfg" ] && [ ! -L "$wb_cfg" ]; then
    sed -i "s/\"format\": \"[󰣇]\"/\"format\": \"$icon\"/" "$wb_cfg" || true
  fi
}
