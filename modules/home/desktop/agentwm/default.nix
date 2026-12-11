{ ... }:
{
  # agentwm's settings; it reloads the file on its own when it changes.
  xdg.configFile."agentwm/config.toml".source = ./config.toml;

  # The same natural scrolling on the touchpad in the GNOME session.
  dconf.settings = {
    "org/gnome/desktop/peripherals/touchpad".natural-scroll = true;
  };
}
