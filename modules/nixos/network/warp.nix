{ config, lib, ... }: {
  # warp-svc runs all the time but stays disconnected until asked: the
  # "Cloudflare WARP" app in the menu (a tray icon) or `warp-cli connect`.
  config = lib.mkIf config.my.network.warp.enable {
    services.cloudflare-warp.enable = true;

    # warp-svc cannot parse systemd's version ("262", no "-"), so it skips
    # systemd-resolved and writes its DNS proxy (127.0.2.2) to resolv.conf.
    # glibc asked resolved directly through nss-resolve, never read that file,
    # and WARP's connectivity check failed with DNSLookupFailed. Without
    # nss-resolve, lookups follow resolv.conf: resolved's stub (127.0.0.53,
    # F-Dpi's DNS) normally, WARP's proxy while it is connected.
    system.nssDatabases.hosts = lib.mkForce [
      "mymachines"
      "files"
      "myhostname"
      "dns"
    ];
  };
}
