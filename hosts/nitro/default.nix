{ ... }: {
  imports = [
    ./disko.nix
    ./hardware.nix
  ];

  my = {
    user = "drum3x";
    flakePath = "/home/drum3x/Config";
    secureBootKeys = ./secureboot;

    desktop.enable = true;
    gaming.enable = true;

    hardware.nvidia = {
      enable = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };

    network = {
      f-dpi.enable = true;
      warp.enable = true;
    };
  };

  # Set once at install time; do not bump it on upgrades.
  system.stateVersion = "26.05";
}
