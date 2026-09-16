{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    khal
    vdirsyncer
  ];

  # Convenience shell aliases
  environment.shellAliases = {
    cal = "khal -c /etc/xdg/khal/config interactive";
    agenda = "khal -c /etc/xdg/khal/config list today";
    cal-sync = "vdirsyncer -c /etc/xdg/vdirsyncer/config sync";
  };

  environment.variables = {
    VDIRSYNCER_CONFIG = "/etc/xdg/vdirsyncer/config";
  };

  # Declarative configuration for vdirsyncer and khal
  # using /etc/xdg which XDG compliant applications read by default.
  environment.etc = {
    "xdg/vdirsyncer/config".text = ''
      [general]
      status_path = "~/.local/share/vdirsyncer/status/"

      [pair google_calendar]
      a = "local_calendar"
      b = "google_calendar_remote"
      collections = ["from a", "from b"]
      metadata = ["displayname", "color"]

      [storage local_calendar]
      type = "filesystem"
      path = "~/.local/share/calendars/google/"
      fileext = ".ics"

      [storage google_calendar_remote]
      type = "google_calendar"
      token_file = "~/.config/vdirsyncer/google_token"
      client_id.fetch = ["command", "sh", "-c", "cat ~/.config/vdirsyncer/client_id"]
      client_secret.fetch = ["command", "sh", "-c", "cat ~/.config/vdirsyncer/client_secret"]
    '';

    "xdg/khal/config".text = ''
      [calendars]
      [[google_calendar]]
      path = ~/.local/share/calendars/google/*
      type = discover

      [locale]
      timeformat = %H:%M
      dateformat = %Y-%m-%d
      longdateformat = %Y-%m-%d
      datetimeformat = %Y-%m-%d %H:%M
      longdatetimeformat = %Y-%m-%d %H:%M
      firstweekday = 0

      [default]
      timedelta = 2d
      highlight_event_days = True

      [view]
      agenda_event_format = "{calendar-color}{cancelled}{start-end-time-style} {title} {description-separator} {description}{reset}"
      event_format = "{calendar-color}{cancelled}{start-end-time-style} {title} {description-separator} {description}{reset}"
    '';
  };

  # Systemd User Service and Timer for automatic background synchronization
  systemd.user.services.vdirsyncer-sync = {
    description = "Synchronize calendars with vdirsyncer";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.vdirsyncer}/bin/vdirsyncer sync";
      Environment = [
        "PATH=${pkgs.vdirsyncer}/bin:${pkgs.coreutils}/bin:${pkgs.bash}/bin"
        "VDIRSYNCER_CONFIG=/etc/xdg/vdirsyncer/config"
      ];
    };
  };

  systemd.user.timers.vdirsyncer-sync = {
    description = "Timer for vdirsyncer synchronization";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "5m";
      OnUnitActiveSec = "5m";
      Unit = "vdirsyncer-sync.service";
    };
  };
}
