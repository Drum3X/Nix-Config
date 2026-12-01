{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  windowsEsp = config.my.boot.windowsEsp;
  windowsEspUnit = "${utils.escapeSystemdPath windowsEsp}.device";
in
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.efi.canTouchEfiVariables = true;

    # Secure Boot through lanzaboote, which replaces the systemd-boot module.
    # The signing keys live in /var/lib/sbctl, outside git and snapper.
    loader.systemd-boot.enable = lib.mkForce false;
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 10;
    };

    tmp.cleanOnBoot = true;

    # Tuned for swap in RAM (zram), not on disk: swapping out idle memory is
    # cheaper than dropping file cache, and reading ahead from zram only
    # decompresses pages nobody asked for. Values from Pop!_OS.
    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
    };
  };

  zramSwap.enable = true;

  environment.systemPackages = [ pkgs.sbctl ];

  # systemd-boot lists Windows only when its boot manager is on the same ESP,
  # and lanzaboote has no entries for another disk. So Windows' EFI/Microsoft
  # is mirrored here whenever its ESP appears; the copy is Microsoft-signed,
  # and refreshing it each boot follows Windows' own boot manager updates.
  systemd.services.windows-boot-files = lib.mkIf (windowsEsp != null) {
    description = "Copy the Windows boot manager to the NixOS ESP";
    wantedBy = [ windowsEspUnit ];
    after = [ windowsEspUnit ];
    unitConfig.RequiresMountsFor = config.boot.loader.efi.efiSysMountPoint;
    path = [
      pkgs.util-linux
      pkgs.rsync
    ];
    serviceConfig = {
      Type = "oneshot";
      PrivateMounts = true;
      PrivateTmp = true;
    };
    script = ''
      mkdir /tmp/windows-esp
      mount -o ro ${windowsEsp} /tmp/windows-esp
      rsync -r --times --modify-window=1 --delete \
        /tmp/windows-esp/EFI/Microsoft/ \
        ${config.boot.loader.efi.efiSysMountPoint}/EFI/Microsoft/
    '';
  };
}
