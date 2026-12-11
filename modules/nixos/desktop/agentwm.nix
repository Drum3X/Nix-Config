{
  config,
  inputs,
  lib,
  ...
}:
{
  # agentwm (github.com/Drum3X/agentwm), the main session; GNOME is the fallback.
  imports = [ inputs.agentwm.nixosModules.default ];

  config = lib.mkIf config.my.desktop.enable {
    programs.agentwm = {
      enable = true;
      # Chrome and Electron apps then keep their keys in GNOME Keyring, as
      # in the GNOME session, instead of an unencrypted store of their own.
      currentDesktop = "agentwm:GNOME";
    };
  };
}
