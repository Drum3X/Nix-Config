{ ... }: {
  # GNOME turns on upower and power-profiles-daemon; its settings daemon
  # handles the lid and the power key inside the GNOME session, logind
  # everywhere else (agentwm, the login screen).
  services = {
    thermald.enable = true;

    logind.settings.Login.HandlePowerKey = "suspend";
  };
}
