{ config, pkgs, ... }:

{
  # Needed for GTK theme & dark-mode settings
  programs.dconf.enable = true;

  # OBS Studio with Wayland capture, PipeWire per-app audio, Vulkan game capture & Virtual Camera
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
      obs-vkcapture
      obs-vaapi
    ];
  };

  # Fonts for a crisp modern desktop & terminal
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      inter
      font-awesome
      material-symbols
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Inter" "Noto Sans" ];
        monospace = [ "JetBrainsMono Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    # Terminal & Wayland Rice
    kitty
    fish
    cava
    waybar
    quickshell
    awww
    mpvpaper
    ffmpeg
    matugen
    rofi
    fuzzel
    swaynotificationcenter
    hyprlock
    swaylock-effects
    vlc
    spotify
    spicetify-cli
    grim
    slurp
    wf-recorder
    wl-clipboard
    cliphist
    playerctl
    brightnessctl
    pavucontrol
    wireplumber
    libnotify
    polkit_gnome
    networkmanagerapplet
    thunar
    nwg-look

    # Qt6 modules for Quickshell widgets
    qt6.qt5compat
    qt6.qtsvg
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtwayland

    # Themes, icons, and cursors
    adw-gtk3
    papirus-icon-theme
    bibata-cursors

    # Everyday CLI & System Utilities
    git
    gh
    neovim
    pciutils
    usbutils
    unzip
    p7zip
    ripgrep
    fd
    fzf
    eza
    bat
    zoxide
    starship
    btop
    fastfetch
    curl
    wget
    jq
    bc
    imagemagick
    tree
    file
    zlib
    openssl
    stdenv.cc.cc.lib
  ];
}
