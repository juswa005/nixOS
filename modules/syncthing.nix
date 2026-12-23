{ config, ... }:

{
  # ==========================================
  # Syncthing File Sync (laptop <-> server)
  # ==========================================
  # Host-agnostic: this same file is used on the T490 and the Acer.
  # ~/Shared is shared only with the always-on Debian server (hub);
  # the server relays changes between the laptops.
  # Web UI: http://127.0.0.1:8384

  services.syncthing = {
    enable = true;
    user = "amiel";
    group = "users";
    dataDir = "/home/amiel";
    openDefaultPorts = true; # TCP/UDP 22000, UDP 21027 (LAN sync + discovery)

    settings = {
      # Tailscale handles reachability from anywhere, so skip Syncthing's
      # public internet machinery: traffic stays on the home LAN or the tailnet
      options = {
        urAccepted = -1; # No anonymous usage reporting
        globalAnnounceEnabled = false; # Don't publish this device to public discovery servers
        relaysEnabled = false; # Never route data through public Syncthing relays
        natEnabled = false; # No UPnP port mapping on school/public routers
      };

      devices.debian-server = {
        id = "G5SYFQJ-OZ24NUZ-GSQI3Y4-LGCKXLJ-G3IBCR4-XXF7UB7-MOH3CAJ-ES6Q2QD";
        # Home LAN (preferred when present), Tailscale (anywhere), local discovery
        addresses = [
          "tcp://192.168.254.103:22000"
          "tcp://100.78.88.48:22000"
          "dynamic"
        ];
      };

      folders.shared = {
        id = "shared";
        label = "Shared";
        path = "/home/amiel/Shared";
        devices = [ "debian-server" ];
        # Regenerable build/dependency dirs; (?d) lets Syncthing delete them
        # when their parent directory is removed on another device
        ignorePatterns = [
          "(?d)node_modules"
          "(?d).venv"
          "(?d)venv"
          "(?d)__pycache__"
          "(?d).direnv"
          "(?d)result"
          "(?d)result-*"
          "(?d).pio"
          "(?d)target"
          "(?d).next"
          "(?d).gradle"
          "(?d).cache"
        ];
      };
    };
  };
}
