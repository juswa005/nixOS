{ config, pkgs, antigravity-nix, antigravity-usage-monitor, ... }:

{
  # ==========================================
  # Services and Daemons Configuration
  # ==========================================

  # Virtual Private Network
  services.tailscale.enable = true;
  
  # Containerization and Virtualization
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  virtualisation.docker.enable = true;
  users.groups.libvirtd.members = [ "amiel" ];
  virtualisation.spiceUSBRedirection.enable = true;
  
  # Power Profiles Daemon (needed for powermode.sh)
  services.power-profiles-daemon.enable = true;

  # Systemd logind lid-close policies (ignore lid close so WOL & remote access stay active)
  services.logind.settings = {
    Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };
  };

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Flatpak
  services.flatpak.enable = true;

  # GPU mode
  # services.supergfxd.enable = true;

  # Automounting USB
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Local AI Models (GPU-accelerated via pkgs.ollama-vulkan on NVIDIA RTX 3050 Ti + FlashAttention)
  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
    };
  };

  # Antigravity Usage Monitor (agmonitor) + 5-minute background refresh timer
  services.antigravity-usage-monitor = {
    enable = true;
    enableUserTimer = true;
    package = antigravity-usage-monitor.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        if ! grep -q "2 => meta.input_tokens = v," src/transcripts.rs; then
          sed -i 's/9 => meta.thinking_tokens = v,/2 => meta.input_tokens = v, 3 => meta.output_tokens = v, 5 => meta.cache_read_tokens = v, 9 => meta.thinking_tokens = v,/' src/transcripts.rs
        fi
      '';
    });
  };

  systemd.user.services.agmonitor-refresh.path = [
    pkgs.procps
    antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli
  ];
}
