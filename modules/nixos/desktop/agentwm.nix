{
  config,
  inputs,
  lib,
  ...
}:
{
  # agentwm (github.com/Drum3X/agentwm): adds the "agentwm" session to SDDM next to
  # Plasma, which stays as it is and is the fallback.
  imports = [ inputs.agentwm.nixosModules.default ];

  config = lib.mkIf config.my.desktop.enable {
    programs.agentwm.enable = true;
  };
}
