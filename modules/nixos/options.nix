{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkOption types;
in
{
  # Everything host-specific is set through these, in hosts/<name>/default.nix.
  # Home Manager modules read them back through `osConfig.my`.
  options.my = {
    user = mkOption {
      type = types.str;
      description = "The single desktop user of this machine.";
    };

    flakePath = mkOption {
      type = types.str;
      default = "/home/${config.my.user}/Config";
      description = "Where this repository is checked out on the machine.";
    };

    boot.windowsEsp = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/dev/disk/by-partuuid/22522146-a55f-4e18-8abf-b1476a0a09ce";
      description = "Windows' ESP on another disk, mirrored into the NixOS ESP so systemd-boot lists Windows.";
    };

    desktop.enable = mkEnableOption "the KDE Plasma desktop and SDDM";

    gaming.enable = mkEnableOption "Steam, GameMode, Prism Launcher and Lunar Client";

    hardware.nvidia = {
      enable = mkEnableOption "NVIDIA PRIME offload (Intel iGPU + NVIDIA dGPU)";

      intelBusId = mkOption {
        type = types.str;
        example = "PCI:0:2:0";
      };

      nvidiaBusId = mkOption {
        type = types.str;
        example = "PCI:1:0:0";
      };
    };

    network = {
      f-dpi.enable = mkEnableOption "F-Dpi, the sing-box proxy and zapret DPI bypass app";
    };
  };
}
