{ ... }:
{
  # agentwm's settings; it reloads the file on its own when it changes.
  xdg.configFile."agentwm/config.toml".source = ./config.toml;

  # The same natural scrolling in the GNOME session.
  dconf.settings = {
    "org/gnome/desktop/peripherals/touchpad".natural-scroll = true;
    "org/gnome/desktop/peripherals/mouse".natural-scroll = true;
  };
}
