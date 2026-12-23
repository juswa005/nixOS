{ config, pkgs, ... }:

{
  fileSystems."/home/amiel/ServerGames" = {
    device = "192.168.254.103:/srv/media/SteamLibrary";
    fsType = "nfs";
    options = [ 
      "x-systemd.automount" 
      "noauto" 
      "x-systemd.idle-timeout=600" 
      "users" 
      "exec"
    ];
  };

  # Make sure NFS tools are available
  environment.systemPackages = [ pkgs.nfs-utils ];
}
