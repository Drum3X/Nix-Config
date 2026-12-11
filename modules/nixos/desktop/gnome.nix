{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.desktop.enable {
    # GNOME, the fallback next to agentwm, and GDM as the login screen. GNOME
    # also brings GNOME Keyring, unlocked by the login password in both
    # sessions, and the GTK portal agentwm uses.
    services.desktopManager.gnome.enable = true;
    services.displayManager.gdm.enable = true;
    # No screen reader or text-to-speech here. Speech Dispatcher pulls in the
    # MBROLA voices, a 550 MB download whenever nixpkgs rebuilds them.
    services.orca.enable = false;
    services.speechd.enable = false;

    # Mail is Thunderbird, the browser Chrome, the terminal Ptyxis.
    environment.gnome.excludePackages = with pkgs; [
      epiphany
      geary
      gnome-console
      gnome-tour
    ];
    environment.systemPackages = [
      pkgs.ptyxis
      pkgs.bibata-cursors
    ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
