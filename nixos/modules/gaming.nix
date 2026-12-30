{ config, pkgs, ... }:

{
  # Steam with Remote Play, LAN transfers, and Gamescope session
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    gamescopeSession.enable = true;
  };

  # Feral GameMode for automatic CPU/GPU performance optimizations while gaming
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    # Minecraft launcher (Java versions & Modrinth/CurseForge managed automatically)
    prismlauncher
    # Chat
    discord
    # Gaming utilities
    mangohud
    gamescope
    protonup-qt
  ];
}
