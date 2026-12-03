{ config, lib, ... }: {
  # warp-svc runs all the time but stays disconnected until asked: the
  # "Cloudflare WARP" app in the menu (a tray icon) or `warp-cli connect`.
  config = lib.mkIf config.my.network.warp.enable {
    services.cloudflare-warp.enable = true;
  };
}
