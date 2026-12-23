# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      
      # Custom modules
      ./modules/packages.nix
      ./modules/desktop.nix
      ./modules/networking.nix
      ./modules/services.nix
      ./modules/aliases.nix
      ./modules/overlays.nix
      ./modules/shell.nix
      ./modules/calendar.nix
      ./modules/syncthing.nix
      ./modules/gaming.nix
      ./modules/gpu-unlock.nix
      ./modules/battery.nix
      ./modules/minecraft.nix
      #./modules/mochi.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 0;

  # Plymouth, Early KMS, and Silent Boot
  boot.plymouth.enable = true;
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "rd.udev.log_level=3"
    "rd.systemd.show_status=auto"
    "btusb.enable_autosuspend=0"
  ];
  
  # Use the latest kernel available in nixpkgs
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Support Windows filesystems out of the box
  boot.supportedFilesystems = [ "ntfs" "exfat" ];

  # Set your time zone.
  time.timeZone = "Asia/Manila";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."amiel" = {
    isNormalUser = true;
    description = "Amiel Josh Basug";
    extraGroups = [ "networkmanager" "wheel" "docker" "dialout" "adbusers"];
    packages = with pkgs; [];
    shell = pkgs.fish;
  };





        # Add udev rules for PlatformIO/Arduino
      services.udev.packages = with pkgs; [ platformio-core.udev ];
      
      # Enable OpenSSH daemon
      services.openssh.enable = true;

      # Seamless sudo for wheel group to enable non-interactive rebuilds
      security.sudo.wheelNeedsPassword = false;
      


  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
