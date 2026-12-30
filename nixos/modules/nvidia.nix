{ config, pkgs, ... }:

{
  # Hardware-accelerated graphics (32-bit enabled for Steam / Proton / Wine)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # NVIDIA RTX 3060 (Ampere) with official open kernel modules + Wayland modesetting
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Wayland & Electron / browser acceleration defaults
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    MOZ_ENABLE_WAYLAND = "1";
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "24";
  };
}
