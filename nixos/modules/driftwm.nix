{ config, pkgs, ... }:

{
  imports = [
    /home/yoka/Projects/driftwm/nix/nixos-module.nix
  ];

  # Compile DriftWM directly from local source clone against system nixpkgs
  programs.driftwm = {
    enable = true;
    package = pkgs.callPackage /home/yoka/Projects/driftwm/nix/package.nix { };
  };

  # Allow Hyprlock to authenticate via PAM
  security.pam.services.hyprlock = { };
}
