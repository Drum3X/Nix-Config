{
  networking.networkmanager.enable = true;

  # The MT7921 card drops off the phone hotspot with power save on
  # ("Connection to AP lost"), and the hotspot then needs a restart.
  networking.networkmanager.wifi.powersave = false;

  # The ISP's IPv6 route to GitHub Pages (Fastly) stalls mid-transfer, so
  # Prism Launcher's version lists and other downloads hang until they time
  # out. Prefer IPv4; IPv6 still works when a host has no IPv4 address. Setting
  # any precedence replaces glibc's whole table, so this is RFC 6724's with
  # IPv4-mapped addresses moved first.
  networking.getaddrinfo.precedence = {
    "::1/128" = 50;
    "::/0" = 40;
    "2002::/16" = 30;
    "::/96" = 20;
    "::ffff:0:0/96" = 100;
  };
}
