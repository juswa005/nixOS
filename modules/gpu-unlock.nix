{ config, lib, pkgs, ... }:

let
  version = "2.0.0";
  nvidiaVersion = "610.43.03";

  src = pkgs.fetchFromGitHub {
    owner = "Zagitta";
    repo = "gpu-unlock";
    rev = "7eb51bccae0a0b7e599e084d971170e9a1e82d0c";
    hash = "sha256-1KD/J1S1uyI5GGoTwQ1cU/sXeEKlG54exSvi6U+j73M=";
  };

  nvidiaSource = pkgs.fetchurl {
    url = "https://download.nvidia.com/XFree86/NVIDIA-kernel-module-source/NVIDIA-kernel-module-source-${nvidiaVersion}.tar.xz";
    sha256 = "7e118923c7a23edc36114d63273a46e3e04e9af98695a42203e7ac2dfe9fc1dc";
  };

  nvidiaInstaller = pkgs.fetchurl {
    url = "https://download.nvidia.com/XFree86/Linux-x86_64/${nvidiaVersion}/NVIDIA-Linux-x86_64-${nvidiaVersion}-no-compat32.run";
    sha256 = "e084451db730a6df29d3d74f655749c4d236e3c945f7d94b5205e84318fe2f90";
  };

  gpuUnlockFirmware = pkgs.stdenv.mkDerivation {
    pname = "gpu-unlock-firmware";
    inherit version src;

    nativeBuildInputs = [ pkgs.python3 pkgs.zstd ];

    buildPhase = ''
      runHook preBuild
      mkdir -p inputs
      ln -s ${nvidiaSource} inputs/NVIDIA-kernel-module-source-${nvidiaVersion}.tar.xz
      ln -s ${nvidiaInstaller} inputs/NVIDIA-Linux-x86_64-${nvidiaVersion}-no-compat32.run
      make firmware INPUTS=$PWD/inputs ASSETS=$PWD/assets
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      make install-firmware ASSETS=$PWD/assets DESTDIR=$out \
        FWDIR=/lib/firmware/gpu-unlock/${nvidiaVersion} LICENSEDIR=/share/licenses
      runHook postInstall
    '';

    dontFixup = true;
  };

  kernel = config.boot.kernelPackages.kernel;
  kernelBuild = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
  kbuildFlags = lib.escapeShellArgs config.boot.kernelPackages.kernelModuleMakeFlags;

  gpuUnlockModule = pkgs.stdenv.mkDerivation {
    pname = "gpu-unlock";
    version = "${version}-${kernel.version}";
    inherit src;

    nativeBuildInputs = kernel.moduleBuildDependencies ++ [ pkgs.xz ];
    hardeningDisable = [ "pic" ];

    # Add GA107 (0x177) and RTX 3050 / 3050 Ti Mobile PCI device IDs (PR #231)
    postPatch = ''
      substituteInPlace kernel/gpu_unlock/recipes.c \
        --replace-fail '#define GA106(id) { id, 0x176, &ga10x }' \
          $'#define GA106(id) { id, 0x176, &ga10x }\n#define GA107(id) { id, 0x177, &ga10x }' \
        --replace-fail 'GA106(0x2544),' \
          $'GA106(0x2544),\n\n\t/* GA107: RTX 3050 / RTX 3050 Ti Mobile (PR #231) */\n\tGA107(0x2582), GA107(0x2584),\n\tGA107(0x25a0), GA107(0x25a2), GA107(0x25a4), GA107(0x25a5),\n\tGA107(0x25a6), GA107(0x25a7), GA107(0x25a9), GA107(0x25aa),\n\tGA107(0x25ab), GA107(0x25ac), GA107(0x25ad), GA107(0x25af),\n\tGA107(0x25b6), GA107(0x25b8), GA107(0x25b9), GA107(0x25ba),\n\tGA107(0x25bb), GA107(0x25bc), GA107(0x25bd), GA107(0x25be),\n\tGA107(0x25bf), GA107(0x25e0), GA107(0x25e2), GA107(0x25e5),\n\tGA107(0x25ec), GA107(0x25f9), GA107(0x25fa), GA107(0x25fb),'
    '';

    buildPhase = ''
      runHook preBuild
      make -C ${kernelBuild} M=$PWD/kernel/gpu_unlock ${kbuildFlags} modules
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      make -C ${kernelBuild} M=$PWD/kernel/gpu_unlock ${kbuildFlags} \
        INSTALL_MOD_PATH=$out INSTALL_MOD_DIR=extra DEPMOD=true modules_install

      # Ensure any xz-compressed module uses CRC32 and 1MiB dict for in-kernel XZ decompressor
      for ko_xz in $out/lib/modules/${kernel.modDirVersion}/extra/*.ko.xz; do
        if [ -f "$ko_xz" ]; then
          ${pkgs.xz}/bin/xz -d "$ko_xz"
          ${pkgs.xz}/bin/xz -C crc32 --lzma2=dict=1MiB "''${ko_xz%.xz}"
        fi
      done
      runHook postInstall
    '';

    dontFixup = true;
  };
in
{
  # ==========================================
  # NVIDIA Tensor Core Unlock (gpu-unlock)
  # ==========================================

  boot.extraModulePackages = [ gpuUnlockModule ];
  hardware.firmware = [ gpuUnlockFirmware ];

  # Load gpu_unlock in initrd before nvidia can bind the card
  boot.initrd.kernelModules = lib.mkBefore [ "gpu_unlock" ];

  boot.initrd.systemd.services.gpu-unlock = {
    description = "Unlock NVIDIA GeForce Tensor core throughput before driver binds";
    wantedBy = [ "sysinit.target" ];
    before = [
      "systemd-modules-load.service"
      "systemd-udevd.service"
      "systemd-udev-trigger.service"
    ];
    unitConfig.DefaultDependencies = false;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.kmod}/bin/modprobe gpu_unlock";
    };
  };
  boot.initrd.systemd.storePaths = [ "${pkgs.kmod}/bin/modprobe" ];

  # Opt-in to unlocking all supported GPUs (0000:01:00.0 GA107M RTX 3050 Ti Mobile)
  # and disable runtime D3 power-off so the unlock persists across idle periods
  boot.kernelParams = [
    "gpu_unlock.targets=all"
    "nvidia.NVreg_DynamicPowerManagement=0x00"
  ];

  boot.extraModprobeConfig = ''
    options nvidia NVreg_DynamicPowerManagement=0x00
  '';
}
