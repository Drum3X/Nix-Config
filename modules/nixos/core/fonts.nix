{ pkgs, ... }: {
  # GNOME brings its own UI fonts; these only add scripts and emoji they do
  # not cover.
  fonts = {
    packages = with pkgs; [
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

    # causes more issues than it solves
    enableDefaultPackages = false;
  };
}
