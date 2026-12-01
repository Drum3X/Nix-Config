{ lib, pkgs, ... }: {
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;

    loader.efi.canTouchEfiVariables = true;

    # Secure Boot through lanzaboote, which replaces the systemd-boot module.
    # The signing keys live only in /var/lib/sbctl; a reinstall makes new ones
    # and enrolls them again. Windows, on another disk, starts from the
    # firmware's boot menu (F12).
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
}
