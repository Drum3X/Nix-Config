{
  config,
  lib,
  pkgs,
  ...
}:
{
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.efi.canTouchEfiVariables = true;

    # Secure Boot through lanzaboote, which replaces the systemd-boot module.
    # Secure Boot is on only because Vanguard needs it, so the keys enrolled in
    # the firmware sit in this public repo on purpose: a reinstall signs with
    # them and needs no re-enrollment. Windows, on another disk, starts from
    # the firmware's boot menu (F12).
    loader.systemd-boot.enable = lib.mkForce false;
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      # Interpolated, so the keys are copied to the store and kept with the
      # system; a bare path only names the flake source, which may not exist.
      publicKeyFile = "${config.my.secureBootKeys}/keys/db/db.pem";
      privateKeyFile = "${config.my.secureBootKeys}/keys/db/db.key";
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

  # sbctl itself (status, verify, enroll-keys) reads /var/lib/sbctl.
  systemd.tmpfiles.rules = [ "C /var/lib/sbctl - - - - ${config.my.secureBootKeys}" ];
}
