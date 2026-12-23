# Dedicated NixOS module for Mochi — Local AI-Powered Terminal & Desktop Companion
# Location: /etc/nixos/modules/mochi.nix
{ config, lib, pkgs, ... }:

let
  mochiProjectDir = "/home/amiel/Projects/AI_PROJS/mochi";

  mochiPython = pkgs.python3.withPackages (ps: with ps; [
    textual
    rich
    typer
    httpx
    opencv4
    numpy
    sounddevice
    pytest
    pygobject3
    tkinter
  ]);

  mochiLauncher = pkgs.writeShellScriptBin "mochi" ''
    export PYTHONPATH="${mochiProjectDir}/src:''${PYTHONPATH:-}"
    export PATH="${pkgs.whisper-cpp}/bin:${pkgs.espeak-ng}/bin:${pkgs.pipewire}/bin:${pkgs.ffmpeg}/bin:''${PATH:-}"
    export GI_TYPELIB_PATH="${pkgs.gtk4}/lib/girepository-1.0:${pkgs.pango.out}/lib/girepository-1.0:${pkgs.gdk-pixbuf}/lib/girepository-1.0:${pkgs.graphene}/lib/girepository-1.0:${pkgs.harfbuzz}/lib/girepository-1.0:${pkgs.glib.out}/lib/girepository-1.0:''${GI_TYPELIB_PATH:-}"
    exec ${mochiPython}/bin/python3 -m mochi.cli "$@"
  '';
in
{
  # Install the `mochi` CLI launcher, audio/speech tools, and desktop notification helper
  environment.systemPackages = [
    mochiLauncher
    pkgs.libnotify
    pkgs.whisper-cpp
    pkgs.espeak-ng
  ];

  # Ensure user `amiel` has access to webcam (/dev/video*) and audio devices
  users.users."amiel".extraGroups = [ "video" "audio" ];

  # Ensure Ollama local AI service remains enabled (compatible with services.nix)
  services.ollama.enable = lib.mkDefault true;

  # Optional user-level systemd service for Mochi background companion.
  # Not started automatically on login unless explicitly enabled via `systemctl --user start mochi-companion`.
  systemd.user.services.mochi-companion = {
    description = "Mochi — Local AI Companion Background Service";
    serviceConfig = {
      Type = "simple";
      ExecStart = "${mochiLauncher}/bin/mochi service run";
      ExecStop = "${mochiLauncher}/bin/mochi service stop";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
}
