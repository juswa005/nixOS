{ pkgs, ... }:

{
  # ==========================================
  # Gaming and Steam Configuration
  # ==========================================

  # Enable Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in firewall for Steam Remote Play
    dedicatedServer.openFirewall = false;
    localNetworkGameTransfers.openFirewall = true; # Open ports in firewall for Steam Local Network Game Transfers
  };

  # Enable GameMode to optimize system performance on demand
  programs.gamemode.enable = true;

  # Enable udev rules for controllers (Steam Controller, generic USB gamepads, etc.)
  hardware.steam-hardware.enable = true;
}
