{
  config,
  inputs,
  lib,
  ...
}:
{
  # kwm (github.com/Drum3X/kwm): the owner's tiling compositor for Plasma. Adds
  # "Plasma (kwm)" to SDDM next to the normal session, which stays as it is.
  imports = [ inputs.kwm.nixosModules.default ];

  config = lib.mkIf config.my.desktop.enable {
    programs.kwm.enable = true;
  };
}
