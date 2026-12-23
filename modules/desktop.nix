{ pkgs, ... }:

{
  # ==========================================
  # Desktop Environment and Graphics Configuration
  # ==========================================

  # Display Manager and Window Manager
  services.xserver.enable = true;
  services.displayManager.ly.enable = true;
  programs.hyprland.enable = true;
  programs.gpu-screen-recorder.enable = true;
  
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Dconf for GNOME apps and theming
  programs.dconf.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "*";
  };

  environment.sessionVariables = {
    GTK_USE_PORTAL = "1";
    XCURSOR_THEME = "NixIconCursorGoldilocks";
    XCURSOR_SIZE = "24";
  };

  xdg.mime.defaultApplications = {
    "inode/directory" = "org.gnome.Nautilus.desktop";
    "x-scheme-handler/http" = "brave-browser.desktop";
    "x-scheme-handler/https" = "brave-browser.desktop";
    "text/html" = "brave-browser.desktop";
  };
  # SSHASKPASS shit
  programs.ssh.askPassword = "";

  # Fonts configuration
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" ];
      sansSerif = [ "JetBrainsMono Nerd Font" ];
      serif = [ "JetBrainsMono Nerd Font" ];
    };
  };

  # GPU Drivers
  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];

  # Nvidia GPU Configuration
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    open = false;
    nvidiaSettings = true;

    # Keep suspend/resume powerManagement enabled, but disable Runtime D3 finegrained sleep
    # so gpu-unlock is not reset when the laptop dGPU idles
    powerManagement.enable = true;
    powerManagement.finegrained = false;

    # Enable PRIME Offload and define your hardware IDs
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
