{ pkgs, ... }:

{
  # ==========================================
  # System Packages and Programs Configuration
  # ==========================================

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # nh (Nix helper): nicer rebuilds/garbage collection; used by the nrs and ngc aliases
  programs.nh = {
    enable = true;
    flake = "/etc/nixos#nixos";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # Core & CLI Utilities
    wget
    git
    vim
    neovim
    curl
    htop
    btop
    fastfetch
    tmux
    starship
    zoxide
    fzf
    dysk
    tree
    ncdu
    yazi
    lazygit
    qbittorrent-cli
    zoxide
    wifitui
    pulsemixer
    nvtopPackages.amd
    bat
    tmux
    ffmpeg
    slurp
    unzip
    file-roller
    ngrok
    mpd
    ncmpcpp
    mpc
    cava
    pipes
    killall
    lowfi
    eza
    gnumake
    claude-code
    gimp


    # Hyprland & Wayland Environment
    waybar
    dunst
    wofi
    hyprpaper
    swaybg
    wl-clipboard
    cliphist
    grim
    hyprshot
    hyprsunset
    hypridle
    hyprlock
    hyprpicker
    hyprpolkitagent
    hyprsysteminfo
    hyprcursor
    libnotify

    # System & Networking
    brightnessctl
    playerctl
    pavucontrol
    networkmanagerapplet
    overskride
    tailscale
    qbittorrent
    udiskie
    wakeonlan
    ethtool
    lm_sensors
    pciutils

    # Applications
    appimage-run
    kitty
    gnome-calculator
    mpv
    onlyoffice-desktopeditors
    feh
    nicotine-plus
    supersonic
    brave
    obsidian
    nautilus
    anki
    firefox

    # Theming & Appearance
    glib
    adwaita-icon-theme
    papirus-icon-theme
    gnome-themes-extra
    nwg-look
    libsForQt5.qt5ct
    kdePackages.qt6ct

    # Development & Virtualization
    vscodium
    nodejs
    distrobox

    # Minecraft
    mcpelauncher-client
    mcpelauncher-ui-qt

    # PlatformIO
    platformio
    platformio-core
    platformio-chrootenv
    
    # EDA Softwares
    librepcb
    fritzing

    
    kdePackages.kdenlive
    (python3.withPackages (ps: with ps; [
      jupyter
      pandas
      numpy
      matplotlib
      scipy
      scikit-learn
      requests
    ]))
    uv

    # Filesystem tools for NTFS and exFAT
    ntfs3g
    exfatprogs
    gparted
    parted
    efibootmgr
  ];

}
