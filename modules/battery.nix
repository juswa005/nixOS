{ config, lib, pkgs, ... }:

let
  kernel = config.boot.kernelPackages.kernel;

  acerWmiBattery = config.boot.kernelPackages.acer-wmi-battery.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # Refresh live EC status from WMI on sysfs read instead of returning stale cached values
      substituteInPlace acer-wmi-battery.c \
        --replace-fail $'static ssize_t health_mode_show(struct device_driver *driver, char *buf)\n{' \
          $'static ssize_t health_mode_show(struct device_driver *driver, char *buf)\n{\n\tupdate_state();' \
        --replace-fail $'static ssize_t calibration_mode_show(struct device_driver *driver, char *buf)\n{' \
          $'static ssize_t calibration_mode_show(struct device_driver *driver, char *buf)\n{\n\tupdate_state();'
    '';

    installPhase = ''
      runHook preInstall
      find . -name '*.ko' -exec ${pkgs.xz}/bin/xz -f -C crc32 --lzma2=dict=1MiB {} \;
      install -Dm444 -t $out/lib/modules/${kernel.modDirVersion}/kernel/drivers/platform/x86 *.ko.xz
      runHook postInstall
    '';
  });

  enforceHealthMode = pkgs.writeShellScript "acer-battery-health-mode" ''
    SYSFS_NODE="/sys/bus/wmi/drivers/acer-wmi-battery/health_mode"
    if [ ! -e "$SYSFS_NODE" ]; then
      ${pkgs.kmod}/bin/modprobe acer-wmi-battery || true
    fi
    if [ -w "$SYSFS_NODE" ]; then
      echo 1 > "$SYSFS_NODE"
    fi
  '';
in
{
  # ==========================================
  # Acer Battery Health Mode (80% Charge Limit)
  # ==========================================

  boot.extraModulePackages = [ acerWmiBattery ];
  boot.kernelModules = [ "acer-wmi-battery" ];

  boot.extraModprobeConfig = ''
    softdep acer_wmi_battery pre: acer_wmi battery
    options acer_wmi_battery enable_health_mode=1
  '';

  # Re-apply 80% charge limit at boot and after waking from suspend/hibernate
  systemd.services.acer-battery-health-mode = {
    description = "Enforce Acer Battery Health Mode (80% charge limit)";
    wantedBy = [
      "multi-user.target"
      "post-resume.target"
      "sleep.target"
    ];
    after = [
      "systemd-modules-load.service"
      "post-resume.target"
      "sleep.target"
    ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = enforceHealthMode;
    };
  };

  # Re-apply 80% charge limit whenever AC power (ACAD) is plugged/unplugged
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", KERNEL=="ACAD", ACTION=="add|change", RUN+="${enforceHealthMode}"
  '';
}
