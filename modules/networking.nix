{ config, pkgs, ... }:

let
  enforceWolEnp3s0 = pkgs.writeShellScript "enforce-wol-enp3s0" ''
    if [ -d /sys/class/net/enp3s0 ]; then
      ${pkgs.ethtool}/bin/ethtool -s enp3s0 wol g || true
    fi
    for dev in /sys/class/net/enp3s0/device /sys/bus/pci/devices/0000:03:00.0 /sys/bus/pci/devices/0000:00:02.1; do
      if [ -w "$dev/power/wakeup" ]; then
        echo enabled > "$dev/power/wakeup" || true
      fi
    done
    if [ -w /sys/class/net/enp3s0/device/power/control ]; then
      echo on > /sys/class/net/enp3s0/device/power/control || true
    fi
  '';
in
{
  # ==========================================
  # Networking and Firewall Configuration
  # ==========================================

  networking.hostName = "Amaia"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Use Realtek vendor r8168 driver with explicit S5 Shutdown Wake-on-LAN support
  boot.extraModulePackages = [ config.boot.kernelPackages.r8168 ];
  boot.blacklistedKernelModules = [ "r8169" ];
  boot.extraModprobeConfig = ''
    options r8168 s5wol=1 s5_keep_curr_mac=1
  '';

  # Enable networking
  networking.networkmanager = {
    enable = true;
    settings = {
      connection = {
        "wifi.wake-on-wlan" = "magic";
      };
    };
    dispatcherScripts = [
      {
        type = "basic";
        source = pkgs.writeText "10-wol-enp3s0" ''
          if [ "$1" = "enp3s0" ]; then
            case "$2" in
              up|down|dhcp4-change|dhcp6-change|connectivity-change)
                ${enforceWolEnp3s0}
                ;;
            esac
          fi
        '';
      }
    ];
  };

  # Wake-on-LAN (magic packet) on the wired port. Wake it with wake-amaia.sh in ~/Shared.
  networking.interfaces.enp3s0.wakeOnLan.enable = true;

  # Declarative systemd services to guarantee Wake-on: g across boot, sleep, resume, and poweroff
  systemd.services.wol-enp3s0 = {
    description = "Enable Wake-on-LAN (magic packet) on enp3s0 at boot";
    wantedBy = [ "multi-user.target" ];
    wants = [ "sys-subsystem-net-devices-enp3s0.device" ];
    after = [
      "network.target"
      "NetworkManager.service"
      "sys-subsystem-net-devices-enp3s0.device"
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = enforceWolEnp3s0;
    };
  };

  systemd.services.wol-enp3s0-presleep = {
    description = "Ensure Wake-on-LAN (magic packet) on enp3s0 before suspend/hibernate";
    wantedBy = [ "sleep.target" ];
    before = [ "sleep.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = enforceWolEnp3s0;
    };
  };

  systemd.services.wol-enp3s0-resume = {
    description = "Restore Wake-on-LAN (magic packet) on enp3s0 after resume";
    wantedBy = [
      "suspend.target"
      "hibernate.target"
      "hybrid-sleep.target"
      "suspend-then-hibernate.target"
    ];
    after = [
      "systemd-suspend.service"
      "systemd-hibernate.service"
      "systemd-hybrid-sleep.service"
      "systemd-suspend-then-hibernate.service"
    ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = enforceWolEnp3s0;
    };
  };

  systemd.services.wol-enp3s0-shutdown = {
    description = "Ensure Wake-on-LAN (magic packet) on enp3s0 after NetworkManager stops before poweroff";
    unitConfig.DefaultDependencies = false;
    wantedBy = [ "poweroff.target" "halt.target" ];
    after = [ "NetworkManager.service" "shutdown.target" ];
    before = [ "final.target" "systemd-poweroff.service" "systemd-halt.service" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = enforceWolEnp3s0;
    };
  };

  # Re-apply WOL whenever enp3s0 is initialized or reinitialized by udev
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="net", KERNEL=="enp3s0", RUN+="${enforceWolEnp3s0}"
  '';

  # Firewall configuration
  networking.firewall = {
    enable = true;
    # Allow the Tailscale UDP port through the firewall
    allowedUDPPorts = [ config.services.tailscale.port 53317 ]; # 53317 is for LocalSend
    allowedTCPPorts = [ 2234 53317 ]; # For Nicotine+ (Soulseek) and LocalSend
    # Optional: Trust the Tailscale interface for easier local networking
    trustedInterfaces = [ "tailscale0" ];
  };
}
